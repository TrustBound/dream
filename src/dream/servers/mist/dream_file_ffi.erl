-module(dream_file_ffi).
-export([run_file_transfer/2]).

%% Run inside the chunk actor. It owns the raw descriptor until the response
%% ends or the client goes away. Wait for each send before reading again.
run_file_transfer(Path, Write) ->
    try
        {ok, File} = file:open(Path, [read, binary, raw]),
        try
            {ok, Size} = file:position(File, eof),
            send_blocks(File, 0, Size, Write)
        after
            ok = file:close(File)
        end
    catch
        error:{badmatch, Reason} ->
            {error, unicode:characters_to_binary(io_lib:format("File transfer failed: ~p", [Reason]))}
    end.

send_blocks(_, _, 0, _) -> {ok, nil};
send_blocks(File, Offset, Remaining, Write) ->
    {ok, Data} = file:pread(File, Offset, min(Remaining, 65536)),
    {ok, nil} = Write(Data),
    Length = byte_size(Data),
    send_blocks(File, Offset + Length, Remaining - Length, Write).
