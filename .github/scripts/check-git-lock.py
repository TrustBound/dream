"""Verify the root lock before downloading any Git dependency.

Dream Quality checks the target branch and manifest syntax. The lock must
also select the exact repository and commit named by each declaration.
"""
from pathlib import Path
import tomllib


def read(name):
    with Path(name).open("rb") as source:
        return tomllib.load(source)


project = read("gleam.toml")
lock = read("manifest.toml")
pins = {}
for section in ("dependencies", "dev-dependencies", "dev_dependencies"):
    for name, requirement in project.get(section, {}).items():
        if isinstance(requirement, dict) and "git" in requirement:
            pins[name] = (requirement["git"], requirement["ref"])

resolved = {
    dep["name"]: (dep["repo"], dep["commit"])
    for dep in lock["packages"]
    if dep["source"] == "git"
}
for name in sorted(pins.keys() | resolved.keys()):
    if pins.get(name) != resolved.get(name):
        raise SystemExit(f"{name} Git source or commit differs from manifest.toml")
