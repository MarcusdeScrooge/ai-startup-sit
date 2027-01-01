"""R167: the case of a collector: walnut and brass, sixteen cushions, a lid with a velvet lining, two drawers. python3 watchcase.py -> rooms/out/watchcase.glb. Middle of the floor of the box = 0, +z to the viewer.
Cushions: x = -5.25+1.5*i (i 0..7), z = -0.95 / 0.95, top of a cushion y = CUSH"""
import sys; sys.argv = ['x']+sys.argv[1:]; sys.path[:0] = ['/home/claude/ai-startup-sit/tools/rooms', '/home/claude/rooms', '/home/claude/view_cabin']
from props import *
r = Room('watchcase', eye=(0, 9, 9)); pi = math.pi; O = Frame(); WN, BR, VL, CU = '7a4a2c', 'd2a556', '4a1420', 'e2d3b6'; wd = 'ph:Wood066:6:0:.1'; W, D, H = 12.6, 4.6, 1.5
for z, d in ((D/2+.2, .4), (-D/2-.2, .4)): r.box(O.at(0, H/2-.1, z), W+.8, H, d, .08, 'wood', WN, tex=wd, dens=1.2)
for x in (-W/2-.2, W/2+.2): r.box(O.at(x, H/2-.1, 0), .4, H, D, .08, 'wood', WN, tex=wd, dens=1.2)
r.flat(UP(O), W, D, 'poly', VL, tex='ph:Carpet012:3:0:.0', dens=1.); r.ring(Frame((0, H-.1, 0), RX(-pi/2)), W+.02, D+.02, .05, [(0, 0), (.09, .05), (.18, 0)], 'steel', BR, q=2, dens=1.5)
for x in np.arange(-4.5, 5, 1.5): r.block(O.at(x, .36, 0), .07, .72, D, 'wood', WN, tex=wd, skip='b', dens=1.)
r.block(O.at(0, .36, 0), W, .72, .07, 'wood', WN, tex=wd, skip='b', dens=1.)
for i in range(8):
    for z in (-1.15, 1.15): r.box(O.at(-5.25+1.5*i, .46, z), .98, .84, .94, .30, 'poly', CU, q=4, tex='ph:Leather026:1:0:0', dens=1.5)
L = Frame((0, H-.1, -D/2-.3), RX(-1.18)); r.box(L.at(0, D/2+.25, -.18), W+.8, D+.6, .42, .08, 'wood', WN, tex=wd, dens=1.); r.flat(L.at(0, D/2+.25, .04), W-.2, D-.3, 'poly', VL, tex='ph:Carpet012:3:0:.0', dens=1.); r.ring(L.at(0, D/2+.25, .03), W-.2, D-.3, .05, [(0, 0), (.08, .06), (.16, 0)], 'steel', BR, q=2, dens=1.4); r.letters(L.at(0, D/2+.05, .06), 'CORONEX', 'Cinzel:Bold', .78, .05, 'steel', BR, track=.18, dens=2.2); r.letters(L.at(0, D/2-.75, .06), 'NEW YORK', 'Jost:SemiBold', .22, .03, 'steel', BR, track=.12, dens=2.2)
B = O.at(0, -1.5, 0); r.box(B, W+.8, 2.6, D+.8, .1, 'wood', WN, tex=wd, dens=1., skip='t')
for x in (-3.2, 3.2): r.box(B.at(x, .05, D/2+.42), 5.9, 1.9, .16, .05, 'wood', '8a5734', tex=wd, dens=1.3); r.box(B.at(x, .05, D/2+.62), 1.7, .16, .16, .06, 'steel', BR, dens=1.4); [r.block(B.at(x+e*.75, .05, D/2+.55), .14, .14, .2, 'steel', BR, dens=1.) for e in (-1, 1)]
r.flat(UP(O.at(0, -2.8, 0)), 60, 40, 'wood', '3a2a20', tex='ph:Wood066:9:0:.1', dens=.35)
r.sky = (.05, .055, .07); r.panel(Frame((-3, 9, 5), look((0, 0, 0), unit(np.array([.3, -1, -.45]))).R), 9, 3, 'ffe6c4', 7.5, show=False); r.panel(Frame((9, 6, 4), look((0, 0, 0), unit(np.array([-1, -.7, -.4]))).R), 3, 4, 'cfe0ff', 2.2, show=False); r.bake(dens=70, pages=2, rays=80, bounces=3, expo=1.05); r.out(); im = r.view((0, 9.6, 9.2), (0, .2, .1), 52, 1100, 620); cv2.imwrite('/tmp/see.jpg', im[..., ::-1])
