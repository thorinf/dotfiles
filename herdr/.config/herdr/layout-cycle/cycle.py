"""Rearrange existing Herdr panes. layout.apply replaces running terminals."""

import fcntl
import json
import math
import os
import socket
import sys
from pathlib import Path


def request(method, **params):
    with socket.socket(socket.AF_UNIX) as client:
        client.settimeout(3)
        client.connect(os.environ["HERDR_SOCKET_PATH"])
        data = {"id": "cycle", "method": method, "params": params}
        client.sendall((json.dumps(data) + "\n").encode())
        with client.makefile() as stream:
            response = json.loads(stream.readline())
    if "error" in response:
        raise RuntimeError(response["error"])
    return response["result"]


def line(items, direction):
    if len(items) == 1:
        return items[0]
    return direction, 1 / len(items), items[0], line(items[1:], direction)


def layouts(panes):
    yield line(panes, "right")
    yield line(panes, "down")
    if len(panes) > 2:
        yield "down", 0.6, panes[0], line(panes[1:], "right")
        yield "right", 0.6, panes[0], line(panes[1:], "down")
        width = math.ceil(math.sqrt(len(panes)))
        rows = [line(panes[i : i + width], "right") for i in range(0, len(panes), width)]
        yield line(rows, "down")


def read_tree(node, panes):
    if node["type"] == "pane":
        panes.append(node["pane_id"])
        return node["pane_id"]
    return node["direction"], node["ratio"], read_tree(node["first"], panes), read_tree(node["second"], panes)


def shape(tree):
    if isinstance(tree, str):
        return None
    direction, _, first, second = tree
    return direction, shape(first), shape(second)


def first_pane(tree):
    while not isinstance(tree, str):
        tree = tree[2]
    return tree


def arrange(tree, tab, focused):
    if isinstance(tree, str):
        return
    direction, ratio, first, second = tree
    pane = first_pane(second)
    # Same-tab moves are ignored. Park just one pane at a time in a temporary tab.
    move = request("pane.move", pane_id=pane, destination={"type": "new_tab"})["move_result"]
    if not move["changed"]:
        raise RuntimeError(move.get("reason"))
    destination = dict(type="tab", tab_id=tab, target_pane_id=first_pane(first), split=direction, ratio=ratio)
    move = request("pane.move", pane_id=pane, destination=destination, focus=pane == focused)["move_result"]
    if not move["changed"]:
        raise RuntimeError(move.get("reason"))
    arrange(first, tab, focused)
    arrange(second, tab, focused)


def cycle(step):
    layout = request("layout.export", pane_id=os.environ["HERDR_PANE_ID"])["layout"]
    panes = []
    current = read_tree(layout["root"], panes)
    if len(panes) < 2:
        return
    options = list(layouts(panes))
    index = next((i for i, tree in enumerate(options) if shape(tree) == shape(current)), -1 if step > 0 else 0)
    if layout["zoomed"]:
        request("pane.zoom", pane_id=layout["focused_pane_id"], mode="off")
    arrange(options[(index + step) % len(options)], layout["tab_id"], layout["focused_pane_id"])


if __name__ == "__main__":
    with (Path(os.environ["HERDR_PLUGIN_STATE_DIR"]) / "cycle.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        cycle(int(sys.argv[1]))
