%% Exercise an executable in its own VM. A CLI halt or a blocking listener
%% must never interrupt the matcher or other tests in the parent VM.
-module(contract_boot).
-export([probe/4, missing_database/1]).

probe(Package, Module, Port, Path) ->
    case gen_tcp:listen(Port, [inet, {ip, {127,0,0,1}}, {reuseaddr,true}]) of
        {ok, Check} ->
            ok = gen_tcp:close(Check),
            Child = launch(Package, Module, []),
            try
                await_response(Child, Port, Path, 150, <<>>)
            after
                stop(Child)
            end;
        {error, Reason} -> {error, atom_to_binary(Reason)}
    end.

missing_database(Package) ->
    Child = launch(Package, <<"migrate">>, [{"DATABASE_URL",false}]),
    try
        collect(Child, <<>>)
    after
        stop(Child)
    end.

launch(Package, Module, Environment) ->
    Paths = [filename:absname(Path) || Path <- code:get_path(),
                                       string:find(Path, "build/dev/erlang") =/= nomatch],
    Runner = binary_to_atom(<<Package/binary, "@@main">>),
    Entry = binary_to_atom(Module),
    Run = lists:flatten(io_lib:format("~p:run(~p)", [Runner, Entry])),
    open_port({spawn_executable, os:find_executable("erl")},
              [{args, ["+S", "2:2", "-noshell", "-pa" | Paths] ++ ["-eval", Run]},
               {env, Environment}, exit_status, stderr_to_stdout, binary, use_stdio]).

collect(Child, Output) ->
    receive
        {Child, {data, Bytes}} -> collect(Child, <<Output/binary, Bytes/binary>>);
        {Child, {exit_status, Code}} -> {Code, string:trim(Output)}
    after 10000 ->
        error(command_timeout)
    end.

await_response(_Child, _Port, _Path, 0, Output) -> {error, Output};
await_response(Child, Port, Path, Attempts, Output) ->
    receive
        {Child, {data, Bytes}} ->
            await_response(Child, Port, Path, Attempts, <<Output/binary, Bytes/binary>>);
        {Child, {exit_status, _}} -> {error, Output}
    after 50 ->
        case gen_tcp:connect({127,0,0,1}, Port, [binary, {active,false}, {packet,http_bin}], 200) of
            {ok, Socket} ->
                try
                    ok = gen_tcp:send(Socket, ["GET ", Path, " HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n"]),
                    response_status(gen_tcp:recv(Socket, 0, 5000))
                after
                    gen_tcp:close(Socket)
                end;
            {error, econnrefused} -> await_response(Child, Port, Path, Attempts-1, Output);
            {error, Reason} -> {error, atom_to_binary(Reason)}
        end
    end.

response_status({ok, {http_response, _, Status, _}}) -> {ok, Status};
response_status(Other) -> {error, iolist_to_binary(io_lib:format("~p", [Other]))}.

stop(Child) ->
    case erlang:port_info(Child, os_pid) of
        undefined -> ok;
        {os_pid, Pid} ->
            os:cmd("kill -TERM " ++ integer_to_list(Pid)),
            receive {Child, {exit_status, _}} -> ok
            after 10000 -> error(child_did_not_stop)
            end
    end.
