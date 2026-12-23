"""Run Dream Model in private scratch, then document the example's public API.

Add application-specific usage examples and the names used by these controllers.
Keep SQL, row decoding, boot checks and schema fingerprints entirely generated.
The checked mode compares complete files before writing to the source tree.
"""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile


def render(source, docs):
    # Replace the generic generated examples with the application examples.
    source = re.sub(r"(?m)^  /// One row returned by .*\n", "", source)
    source = re.sub(r"(?ms)^///\n/// ```gleam\n.*?^/// ```\n(?=pub fn )", "", source)

    def row(match):
        name = match[1]
        return "  /// " + docs["rows"][name] + "\n" + match[0]

    def function(match):
        name = docs["names"].get(match[1], match[1])
        example = docs["examples"][name]
        comment = "\n".join(("/// " + line).rstrip() for line in
                            ["", "```gleam", *example, "```"])
        args = match[2].splitlines(keepends=True)
        args.sort(key=lambda line: line.strip() == "connection: Connection,")
        return comment + "\npub fn " + name + "(" + "".join(args) + ") ->"

    source = re.sub(r"(?m)^  (\w+)\(", lambda m: row(m) if m[1] in docs["rows"] else m[0], source)
    source = re.sub(r"(?m)^pub fn (\w+)\(([\s\S]*?)\) ->", function, source)
    # Put private row readers after the public query checks.
    readers = re.findall(r"(?ms)^fn \w+_row\(\).*?^\}\n", source)
    for reader in readers:
        source = source.replace(reader, "")
    return source.rstrip() + "\n\n" + "\n".join(readers)


def generate(work, check):
    subprocess.run(["gleam", "build"], check=True)
    root = Path.cwd()
    shutil.copyfile("gleam.toml", work / "gleam.toml")
    for sql in Path("src").rglob("*.sql"):
        (work / sql.parent).mkdir(parents=True, exist_ok=True)
        shutil.copyfile(sql, work / sql)
    package = re.search(r'(?m)^name = "(\w+)"', Path("gleam.toml").read_text())[1]
    paths = sorted((root / "build/dev/erlang").glob("*/ebin"))
    # Use the same entry point as gleam run, with the SQL copy as its cwd.
    run = ["erl", "-noshell", "-pa", *paths, "-eval",
           f"'{package}@@main':run(dream_model)"]
    subprocess.run(run, cwd=work, check=True)
    subprocess.run([*run, "-extra", "--check"], cwd=work, check=True)
    docs = json.loads(Path("model-docs.json").read_text())
    modules = sorted(work.glob("src/**/*.gleam"))
    if sorted(docs) != [str(p.relative_to(work)) for p in modules]:
        raise SystemExit("Update model-docs.json for the generated SQL modules")
    for module in modules:
        filename = str(module.relative_to(work))
        module.write_text(render(module.read_text(), docs[filename]))
    subprocess.run(["gleam", "format", *modules], check=True)
    for module in modules:
        dest = module.relative_to(work)
        if check:
            if not dest.exists() or dest.read_bytes() != module.read_bytes():
                raise SystemExit(f"{dest} is stale. Run make models")
        else:
            shutil.copyfile(module, dest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    with tempfile.TemporaryDirectory() as temp:
        generate(Path(temp), parser.parse_args().check)
