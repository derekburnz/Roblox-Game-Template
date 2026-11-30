"""Bright day worlds that set the tone (the look of the "In this town" trend videos: deep blue sky, big
clouds, a busy town, people standing about). Use it at the top of every outdoor shot:

    from rbx import zone
    zone.day()                                  # sky, sun, fill, punchy colour, clouds
    zone.townsfolk(t0, t1)                      # a few idle townies around the stage
    zone.clear_stage(objs)                      # hide small props that would block the action

Best of all, film inside the game's own maps: write a small bridge that builds one of the game's
set generators in Blender and returns its objects, place it so the spot you want is at (0, 0), then
call clear_stage on its objects. The first game did that with its zone sets (Castle, Desert, Ruins)
and it was the single biggest step up in how the videos looked.
"""
import random
import bpy
from mathutils import Vector
from . import world as W
from .core import light

SKY_TOP, SKY_LOW = (0.02, 0.13, 0.78), (0.16, 0.46, 1.0)


def day(sun=4.3, clouds=12, seed=7):
    """Deep blue gradient sky, warm key sun, a shadowless fill so clothes keep their colour, AgX Punchy."""
    W.sky(1.0, SKY_TOP, SKY_LOW)
    W.sun(sun, rot=(48, 0, 32))
    f = light("fill", "SUN", (0, 0, 50), 1.1, (0.85, 0.9, 1.0), 2, rot=(60, 0, 210))
    f.data.use_shadow = False
    vs = bpy.context.scene.view_settings
    try:
        vs.look = "AgX - Punchy"
        vs.exposure = 0.4
    except TypeError:
        pass
    if clouds:
        W.cloud_field("cl", (0, 0, 85), (260, 260, 10), n=clouds, seed=seed, scale=(4, 8))


def townsfolk(t0, t1, spots=None, first_id=2):
    """Idle townies at the sides of the stage, so the town feels lived in. Keep them out of close-ups."""
    from . import story
    spots = spots or [(-11, 17, 160), (-14, 22, 200), (12, 19, 200), (15, 24, 150), (-12, -16, 20), (13, -18, -20)]
    out = []
    for i, (x, y, r) in enumerate(spots):
        k = story.townie(i + first_id, t0, t1, "smile" if i % 2 else "neutral")
        k.pose(t0, loc=(x, y, 0), rot=r)
        k.idle(0.8)
        out.append(k)
    return out


def clear_stage(objs, half_x=8, half_y=10, max_h=9, max_span=14):
    """Hide small props near (0, 0) that would sit in front of the characters."""
    bpy.context.view_layer.update()
    for c in objs:
        if c.type != "MESH":
            continue
        bb = [c.matrix_world @ Vector(v) for v in c.bound_box]
        cx = sum(p.x for p in bb) / 8
        cy = sum(p.y for p in bb) / 8
        h = max(p.z for p in bb)
        span = max(max(p.x for p in bb) - min(p.x for p in bb), max(p.y for p in bb) - min(p.y for p in bb))
        if abs(cx) < half_x and abs(cy) < half_y and 0.3 < h < max_h and span < max_span:
            c.hide_render = True


PASTELS = ["#f6a5c0", "#9fd3f5", "#ffd77a", "#b9e6a0", "#c9b6f2", "#ffb38a", "#f2f2f2"]


def stand_in_town(seed=3, rows=2):
    """A plain stand-in town for before the game has maps: grass, a road, pastel blocky buildings with
    window grids, round trees and lamp posts around a stage at (0, 0). Swap it for the game's own map."""
    from .core import box, cyl, sphere, mat, hexc
    rnd = random.Random(seed)
    box("grass", (400, 400, 0.4), (0, 0, -0.2), mat("grass", hexc("#7cc46a"), 0.9), 0)
    box("road", (400, 9, 0.42), (0, -9, -0.19), mat("road", hexc("#5d6170"), 0.8), 0)
    box("walk", (400, 3, 0.5), (0, -3.2, -0.15), mat("walk", hexc("#e8e2d4"), 0.9), 0)
    Mw = mat("win", hexc("#cfe9ff"), 0.15, emit=hexc("#cfe9ff"), estr=0.15)
    for r in range(rows):
        y = 34 + r * 28
        x = -90
        k = 0
        while x < 90:
            w = rnd.choice((10, 12, 14)); h = rnd.choice((14, 20, 28, 38)) + r * 10
            M = mat(f"bld{r}_{k}", hexc(rnd.choice(PASTELS)), 0.7)
            box(f"bld{r}_{k}", (w, 10, h), (x + w / 2, y, h / 2), M, 0.2)
            for wz in range(3, int(h) - 2, 4):
                for wx in range(2, w - 1, 3):
                    box(f"w{r}_{k}_{wz}_{wx}", (1.4, 0.2, 1.8), (x + wx, y - 5.05, wz), Mw, 0.05)
            x += w + rnd.uniform(1, 3); k += 1
    Mt, Ml = mat("trunk", hexc("#8a5a3a"), 0.8), mat("leaf", hexc("#5fbf5a"), 0.8)
    Mp = mat("pole", hexc("#2b2f3a"), 0.5)
    for i, x in enumerate(range(-60, 61, 15)):
        if abs(x) < 9:
            continue
        cyl(f"trunk{i}", 0.4, 3, (x, 6, 1.5), Mt, 12)
        sphere(f"leaf{i}", 2.2, (x, 6, 4.2), Ml, seg=16)
        cyl(f"lamp{i}", 0.15, 6, (x + 7, -4.8, 3), Mp, 10)
        sphere(f"bulb{i}", 0.45, (x + 7, -4.8, 6.2), mat("bulb", hexc("#fff3c4"), 0.2, emit=hexc("#fff3c4"), estr=2), seg=12)
