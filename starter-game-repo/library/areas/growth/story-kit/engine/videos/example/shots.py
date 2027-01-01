"""example: a three-shot test of the engine. Copy this folder to start a new story.
Every shot: a bright day world (rbx/zone.py), the narrator (chars.cozy_me), a face that changes with the
line, and a camera that is never still. Times are word indexes into audio/words.json (V.w / V.find)."""
from shotkit import *
from rbx import story, zone
from rbx.story import *

V = Video(__file__)
story.bind(V)


def me(t0, t1, expr="neutral"):
    return story._live(chars.cozy_me(), t0, t1, expr)


@S(1, 0, V.find("so"), "In this town, everyone has a pet except me: Me in the street, townies about")
def s01(t0, t1):
    zone.day(); zone.stand_in_town(); zone.townsfolk(t0, t1)
    M = me(t0, t1, "bored")
    M.pose(t0, loc=(0, 0, 0), rot=0)
    cam = Cam()
    cam.push(t0, t1, (0, 0, 4.4), 9, 7, yaw=-12, pitch=4, lens=30, yaw1=0)
    cam.handheld(0.7)


@S(2, V.find("so"), V.find("and"), "So I went looking for one: Me walks off, determined")
def s02(t0, t1):
    zone.day(); zone.stand_in_town()
    M = me(t0, t1, "determined")
    M.walk(t0, t1, (-4, 0, 0), (4, 0, 0))
    cam = Cam()
    cam.push(t0, t1, (0, 0, 3), 12, 10, yaw=0, pitch=6, lens=26)
    cam.handheld(0.6)


@S(3, V.find("and"), None, "And something was looking back: Me gasps, close up")
def s03(t0, t1):
    zone.day(); zone.stand_in_town()
    M = me(t0, t1, "gasp")
    M.pose(t0, loc=(0, 0, 0), rot=0)
    cam = Cam()
    cam.push(t0, t1, (0, 0, 4.6), 7, 5.5, yaw=0, pitch=2, lens=30)
    cam.crash(t0 + 0.05, 30, 36, 0.1)
    cam.handheld(0.7)
