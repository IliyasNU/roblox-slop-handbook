"""Inspect Rojo output for the two beginner builds. Run from the repository root."""
from pathlib import Path
import xml.etree.ElementTree as ET


def child(node, name, kind):
    matches = [obj for obj in node.findall("Item")
               if obj.findtext("Properties/string[@name='Name']") == name]
    if len(matches) != 1 or matches[0].get("class") != kind:
        raise ValueError(f"Expected one {kind} named {name}")
    return matches[0]


def verify_script(parent, name, kind, filename):
    script = child(parent, name, kind)
    source = script.findtext("Properties/string[@name='Source']")
    expected = Path("examples/beginner-coin-loop/src", filename).read_text(encoding="utf-8")
    if source is None or source.replace("\r\n", "\n") != expected:
        raise ValueError(f"Built {name} differs from {filename}")


def verify_place(place):
    world = child(place, "Workspace", "Workspace")
    for name, kind in [("Floor", "Part"), ("Coin", "Part"), ("SpawnLocation", "SpawnLocation")]:
        obj = child(world, name, kind)
        if obj.findtext("Properties/bool[@name='Anchored']") != "true":
            raise ValueError(f"{name} must be anchored")
        frame = obj.find("Properties/CoordinateFrame[@name='CFrame']")
        if frame is None:
            raise ValueError(f"Missing {name} transform. Use CFrame in the Rojo project.")
        x, y, z = (float(frame.findtext(axis)) for axis in "XYZ")
        if name == "Coin":
            if obj.findtext("Properties/bool[@name='CanTouch']") != "true" or (
                obj.findtext("Properties/bool[@name='CanCollide']") != "false"
            ):
                raise ValueError("Coin should allow touches and let players walk through")
            if not (1 <= y <= 4 and z < 0):
                raise ValueError("Coin should be reachable above the far end of the path")
        if name == "SpawnLocation" and not (x >= 3 and z > 0):
            raise ValueError("Offset the spawn so the avatar does not obscure the coin")


for filename in ("CoinScripts", "BeginnerCoinLoop"):
    place = ET.parse(Path("build", filename + ".rbxlx")).getroot()
    server = child(place, "ServerScriptService", "ServerScriptService")
    starter = child(place, "StarterPlayer", "StarterPlayer")
    client = child(starter, "StarterPlayerScripts", "StarterPlayerScripts")
    verify_script(child(server, "CoinLoopServer", "Folder"), "CoinService", "Script",
                  "server/CoinService.server.luau")
    verify_script(child(client, "CoinLoopClient", "Folder"), "CoinHud", "LocalScript",
                  "client/CoinHud.client.luau")
    if filename == "BeginnerCoinLoop":
        verify_place(place)
    print(f"{filename} build checks passed")
