"""Build the six Coin Loop continuations from the original map. Verify each XML export."""
from copy import deepcopy
import json
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
EXAMPLE = ROOT / "examples/beginner-coin-loop"
BUILD = ROOT / "build"
LESSONS = BUILD / "lessons"
FILES = {
    2: ["Pickups.server"],
    3: ["Shop.server", "Status.client"],
    4: ["Rounds.server"],
    5: ["Best.server"],
    6: [],  # The blue shop and coins activate code from steps 2 and 3.
    7: ["Measure.server"],
}


def place(template, x, z, color=None):
    part = deepcopy(template)
    props = part["$properties"]
    props["CFrame"][0] = x
    props["CFrame"][2] = z
    if color:
        props["Color"] = color
    return part


def project_for(stage):
    tree = json.loads((EXAMPLE / "play.project.json").read_text(encoding="utf-8"))["tree"]
    world = tree["Workspace"]
    coin = world.pop("Coin")
    # Rojo keys are unique. $className Part and distinct names keep the coins editable.
    for i, (x, z) in enumerate([(0, -4), (-10, -7), (10, -7), (0, -14), (-9, 6)], 1):
        world[f"Coin{i}"] = place(coin, x, z)
    if stage >= 3:
        shop = place(world["Floor"], 12, 6, [1, 0.22, 0.53])
        shop["$properties"].update(Size=[3, 3, 3])
        shop["$properties"]["CFrame"][1] = 1.5
        world["SpeedShop"] = shop
    if stage >= 6:
        blue = [0.15, 0.60, 1]
        world["IslandShop"] = place(shop, 5, -17, blue)
        world["Island"] = place(world["Floor"], 0, -40, [0.12, 0.24, 0.56])
        for i, x in enumerate([-9, 0, 9], 1):
            world[f"BlueCoin{i}"] = place(coin, x, -34, blue)

    server = tree["ServerScriptService"]
    del server["CoinLoopServer"]
    client = tree["StarterPlayer"]["StarterPlayerScripts"]
    client["CoinLoopClient"]["$path"] = "../examples/beginner-coin-loop/src/client"
    for level in range(2, stage + 1):
        for script in FILES[level]:
            name, side = script.split(".")
            parent = server if side == "server" else client
            parent[name] = {"$path": "../examples/beginner-coin-loop/lessons/" + script + ".luau"}
    return {"name": f"CoinRush{stage}", "tree": tree}


def verify(output, stage):
    root = ET.parse(output).getroot()
    expected = {"CoinHud": EXAMPLE / "src/client/CoinHud.client.luau"}
    for level in range(2, stage + 1):
        for script in FILES[level]:
            expected[script.split(".")[0]] = EXAMPLE / "lessons" / (script + ".luau")
    names = []
    for item in root.iter("Item"):
        name = item.findtext("Properties/string[@name='Name']", "")
        names.append(name)
        if item.get("class") in ("LocalScript", "Script"):
            path = expected.pop(name)
            source = item.findtext("Properties/string[@name='Source']", "").replace("\r\n", "\n")
            side = "LocalScript" if ".client." in path.name else "Script"
            if source != path.read_text(encoding="utf-8") or side != item.get("class"):
                raise ValueError(f"Wrong code or execution side for {name}")
    if expected or sum(n.startswith("Coin") and n[4:].isdigit() for n in names) != 5:
        raise ValueError(f"Incomplete lesson {stage}")
    if ("SpeedShop" in names) != (stage >= 3) or ("IslandShop" in names) != (stage >= 6):
        raise ValueError(f"Incorrect shop in lesson {stage}")
    if sum(n.startswith("BlueCoin") for n in names) != (3 if stage >= 6 else 0):
        raise ValueError(f"Incorrect island coins in lesson {stage}")


if __name__ == "__main__":
    LESSONS.mkdir(parents=True, exist_ok=True)
    for stage in FILES:
        project = BUILD / f"coin{stage}.project.json"
        project.write_text(json.dumps(project_for(stage), indent=2), encoding="utf-8")
        output = LESSONS / f"0{stage}-CoinRush.rbxlx"
        subprocess.run(["rojo", "build", project.name, "-o", str(output.relative_to(BUILD))],
                       cwd=BUILD, check=True)
        verify(output, stage)
        print(f"{output.name} build checks passed")
