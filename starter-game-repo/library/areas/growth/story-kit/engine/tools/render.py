"""Headless shot renderer for a studio video.
blender -b --factory-startup -P tools/render.py -- <slug> <mode> [ids] [samples]
  mode: preview  middle frame of each shot, 25% res  -> videos/<slug>/preview/shot_XX.png
        still:T   one frame at time T, 50% res       -> videos/<slug>/preview/still_XX_T.png
        final     every frame, full res              -> videos/<slug>/frames/####.png (+ blend/shot_XX.blend)
        cues      build every shot, collect sfx() cues -> videos/<slug>/audio/cues.json (no rendering)
  ids : "all" (default), "1-20", "3,5,9-12"."""
import importlib.util, json, os, sys, time, traceback
import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import shotkit
from rbx.core import F, CUES

argv = sys.argv[sys.argv.index("--") + 1:]
slug, mode = argv[0], argv[1]
sel = argv[2] if len(argv) > 2 else "all"
samples = int(argv[3]) if len(argv) > 3 else None
vdir = os.path.join(shotkit.STUDIO, "videos", slug)
spec = importlib.util.spec_from_file_location("video_shots", os.path.join(vdir, "shots.py"))
mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
V = mod.V
ids = sorted(V.shots)
if sel != "all":
    ids = []
    for part in sel.split(","):
        if "-" in part:
            a, b = part.split("-"); ids += [i for i in range(int(a), int(b) + 1) if i in V.shots]
        else:
            ids.append(int(part))
for d in ("preview", "frames", "blend", "audio"):
    os.makedirs(os.path.join(vdir, d), exist_ok=True)
log = open(os.path.join(vdir, f"render_log_{mode.split(':')[0]}.txt"), "a", encoding="utf-8")


def say(*a):
    m = " ".join(str(x) for x in a); print(m, flush=True); log.write(m + "\n"); log.flush()


probs = V.check()
for p in probs:
    say("TIMELINE:", p)
all_cues = []


def facecheck(S):
    """Every cat, customer and kit character: does it face where it moves, and is its face to the camera when still?"""
    import math as _m
    from mathutils import Vector as _V
    sc = bpy.context.scene
    roots = [o for o in sc.objects if o.type == "EMPTY" and (
        o.name.startswith("_r_") or o.name.endswith("_root"))]   # _r_ = models placed from the game (see rbx/zone.py)
    out = []
    f0, f1 = F(S["t0"]), F(S["t1"]) - 1
    step = max(1, (f1 - f0) // 12)
    for r in roots:
        bad, back, moving, seen = 0, 0, 0, 0
        prev = None
        for f in range(f0, f1 + 1, step):
            sc.frame_set(f)
            mw = r.matrix_world
            pos = mw.translation.copy()
            fwd = (mw.to_3x3() @ _V((0, -1, 0))); fwd.z = 0
            if fwd.length < 1e-6:
                continue
            fwd.normalize()
            if r.hide_render and all(c.hide_render for c in r.children):
                prev = None; continue
            seen += 1
            if prev is not None:
                v = pos - prev; v.z = 0
                spd = v.length / (step / 30.0)
                if spd > 1.5:
                    moving += 1
                    if fwd.dot(v.normalized()) < 0.5:
                        bad += 1
                        if os.environ.get("FACE_DEBUG"):
                            out.append(f"   {r.name} f{f} pos {tuple(round(x, 2) for x in pos)} v {tuple(round(x, 2) for x in v)} fwd {tuple(round(x, 2) for x in fwd)}")
            cam = sc.camera
            if cam:
                to_cam = cam.matrix_world.translation - pos; to_cam.z = 0
                if to_cam.length > 1e-3 and fwd.dot(to_cam.normalized()) < -0.5:
                    back += 1
            prev = pos
        if bad:
            out.append(f"WRONG WAY {r.name}: {bad} of {moving} moving samples not facing travel")
        elif moving:
            out.append(f"ok moving {r.name}")
        if back and not moving and seen and back >= seen * 0.6:
            out.append(f"back to camera (check it is meant) {r.name}")
    return out
for i in ids:
    t0 = time.time()
    try:
        if mode == "preview":
            S = V.build(i, samples=samples or 8, pct=25)
            sc = bpy.context.scene; sc.render.use_motion_blur = False
            sc.frame_set((F(S["t0"]) + F(S["t1"]) - 1) // 2)
            sc.render.filepath = os.path.join(vdir, "preview", f"shot_{i:02d}.png")
            bpy.ops.render.render(write_still=True)
        elif mode.startswith("still"):
            t = float(mode.split(":")[1])
            S = V.build(i, samples=samples or 16, pct=int(os.environ.get("STORY_PCT","50")))
            sc = bpy.context.scene; sc.frame_set(F(t))
            sc.render.filepath = os.path.join(vdir, "preview", f"still_{i:02d}_{t:.2f}.png")
            bpy.ops.render.render(write_still=True)
        elif mode == "final":
            S = V.build(i, samples=samples or 24, pct=int(os.environ.get("STORY_PCT","100")))
            sc = bpy.context.scene
            sc.render.filepath = os.path.join(vdir, "frames", "")
            sc.render.use_overwrite = False; sc.render.use_placeholder = True
            bpy.ops.wm.save_as_mainfile(filepath=os.path.join(vdir, "blend", f"shot_{i:02d}.blend"), copy=True)
            bpy.ops.render.render(animation=True)
        elif mode == "facecheck":
            S = V.build(i, samples=1, pct=10)
            for line in facecheck(S):
                say(f"shot {i:02d} FACE", line)
        elif mode == "cues":
            S = V.build(i, samples=1, pct=10)
            all_cues += [dict(c, shot=i) for c in CUES]
        say(f"shot {i:02d} ok {time.time() - t0:.1f}s")
    except Exception:
        say(f"shot {i:02d} FAILED\n" + traceback.format_exc())
if mode == "cues":
    all_cues.sort(key=lambda c: c["t"])
    json.dump(all_cues, open(os.path.join(vdir, "audio", "cues.json"), "w"), indent=1)
    say(f"cues: {len(all_cues)} -> audio/cues.json")
log.close()
