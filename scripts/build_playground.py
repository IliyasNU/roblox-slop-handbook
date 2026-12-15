"""Build a new local place only. Never sync this tree into a live game."""
from pathlib import Path
import json
import re
import argparse
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--prepare-only", action="store_true", help="stage the Rojo tree for analysis")
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
build = root / "build"
staging = build / "lab-tests"
staging.mkdir(parents=True, exist_ok=True)

# Only rewrite our two relative import forms in disposable copies.
specs = {"$className": "Folder"}
for file in sorted((root / "tests").glob("*.luau")):
    source = file.read_text(encoding="utf-8")
    source = re.sub(r'require\("\./([\w.]+)"\)', r'require(script.Parent["\1"])', source)
    source = re.sub(r'require\("\.\./modules/(\w+)/\1"\)',
                    r'require(game.ReplicatedStorage.Modules.\1.\1)', source)
    if 'require(".' in source:
        raise ValueError(f"Unmapped import in {file}")
    if file.stem == "run":
        source += "\nreturn true\n"
    (staging / file.name).write_text(source, encoding="utf-8")
    specs[file.stem] = {"$path": "lab-tests/" + file.name}

tree = {
    "$className": "DataModel",
    "Workspace": {"$className": "Workspace", "HandbookAuditOnly": {"$className": "Folder"}},
    "ReplicatedStorage": {"$className": "ReplicatedStorage", "Modules": {"$path": "../modules"}},
    "ServerScriptService": {"$className": "ServerScriptService", "Specs": specs,
                            "Audit": {"$path": "../examples/star-lab/Audit.server.luau"}},
    "StarterPlayer": {"$className": "StarterPlayer", "StarterPlayerScripts": {
        "$className": "StarterPlayerScripts", "Lab": {"$path": "../examples/star-lab/Lab.client.luau"}}},
}
project = build / "lab.project.json"
project.write_text(json.dumps({"name": "HandbookLab", "tree": tree}, indent=2), encoding="utf-8")
if not args.prepare_only:
    subprocess.run(["rojo", "build", project.name, "-o", "HandbookLab.rbxlx"], cwd=build, check=True)
