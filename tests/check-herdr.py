"""Run with python3 tests/check-herdr.py. No live Herdr session required."""

import runpy
from pathlib import Path

plugin = Path(__file__).resolve().parents[1] / "herdr/.config/herdr/layout-cycle/cycle.py"
cycle = runpy.run_path(str(plugin))


def leaves(tree):
    if isinstance(tree, str):
        return [tree]
    direction, ratio, first, second = tree
    assert direction in {"right", "down"} and 0 < ratio < 1
    return leaves(first) + leaves(second)


for count in range(2, 17):
    panes = [f"w1:p{i}" for i in range(count)]
    layouts = list(cycle["layouts"](panes))
    assert len(layouts) == (2 if count == 2 else 5)
    assert len({cycle["shape"](tree) for tree in layouts}) == len(layouts)
    assert all(leaves(tree) == panes for tree in layouts)
