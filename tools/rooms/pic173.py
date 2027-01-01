"""Picture of R173: both homes in their streets, the garden, the roof, two rooms. python3 pic173.py out.jpg LOOK"""
import sys; OUT_, LOOK_ = sys.argv[1:3]; sys.argv = ['x', '/dev/null', LOOK_]
src = open('/home/claude/ai-startup-sit/tools/rooms/pic172.py').read(); exec(src[:src.index("s, r = baked('r172_town_s')")]) # its tools
a, l = baked('r173_house_alden'), baked('r173_house_larkin'); g = lambda w: [box((w, 5.2, 22), (16.5, 10.4, .4), '3a4048')]
def scene(h, near, leaf): # the street runs at z=58
    S = [put(h, (0, .17, 0)), box((0, 6.3, 0), (54.4, 11.9, 42.3), '1b242c', 1), box((0, 20.4, 0), (54.4, 11.8, 42.3), '1b242c', 1), box((-16, 12.7, 23.7), (5.4, 2.3, .24), '14181e'), box((-16, 5.4, 22.1), (16.4, 10.4, .3), '3f454d'), *[box((-16, .9+i*2.05, 22.3), (16.2, 1.8, .12), '4a515a') for i in range(5)], box((8.6, 5.2, 22.1), (5.1, 9.9, .3), leaf), box((8.6, .0, 21), (5, .2, 2), '6b6a66')]
    S += [put(baked(n), (x, .16, z), RY(t*pi/2)) for n, x, z, t in near]+[box((0, -.3, 58), (900, .6, 30), '4a4d51'), *[box((0, .0, 58+s*21.5), (900, .32, 13), 'a5a198') for s in (-1, 1)], *[box((x, .02, 58), (7, .04, .5), 'd9d4c0') for x in np.arange(-400, 400, 18)], box((0, -.7, 0), (1400, .6, 1400), '7c8a6a')]; return S
A = scene(a, (('r149_walk_tan', 74, 0, 0), ('r158_town_a', -96, 0, 0), ('r153_slab', 140, -6, 1)), '1f3a30'); B = scene(l, (('r153_deco', -104, 8, 1), ('r153_brick', 104, 8, 3), ('r172_town_s', 210, 0, 0)), '5a1f24')
im1 = shot(A, (30, 11, 84), (-3, 15, 10), 58, 1280, 720, 120, 0, 10); im2 = shot(B, (-36, 13, 80), (2, 14, 8), 58, 1280, 660, 120, 0, 10); im3 = np.hstack([shot(A, (27, 44, -62), (-4, 14, -18), 62, 640, 420, 90, 0, -20), shot(B, (-25, 36.4, 20), (5, 29, -6), 74, 640, 420, 60, 0, 0)])
C = [cv2.imread(f'/home/claude/rooms/out/{k}_in.png') for k in ('alden', 'larkin')]; cell = lambda q, r_, c: q[r_*560:(r_+1)*560, c*960:(c+1)*960]; im4 = np.hstack([cv2.resize(cell(C[0], 2, 1), (640, 373)), cv2.resize(cell(C[1], 3, 0), (640, 373))])
cv2.imwrite(OUT_, np.vstack([im1, im2, im3, im4]), [1, 90])
