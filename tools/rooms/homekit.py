"""Furniture of the game's homes (r53c_home.glb) as things for baked rooms, and pieces built for homes"""
from props import *
HOME = '/home/claude/assets-wt/assets/upload/models/r53c_home.glb'
def piece(n, **k): return skin(HOME, only=f'F_{n}_', **k)
if __name__ == '__main__':
    r = Room('t', eye=(0, 6, 0)); names = 'sofaL tableW art1 bed night lounge art2 stool kitchen dining pendant board coffee tv sofaD sofaC armR tree1 tree2 piano sculpt sphere desk'.split(); ims = []
    r.flat(UP(Frame()), 150, 90, 'poly', '8a8680'); 
    for i, n in enumerate(names):
        s = piece(n); q = s.T.reshape(-1, 3); print(n, len(s.T), q.min(0).round(1), q.max(0).round(1)); r.thing(s, Frame((-60+(i % 6)*24, 0, -30+(i//6)*20)), 3500)
    for x in (-40, 0, 40): r.globe((x, 40, 20), 'ffffff', 900, 4.)
    r.sky = (.8, .85, .9); r.bake(dens=9, pages=4, rays=16, bounces=1); cv2.imwrite('out/home.png', r.view((0, 60, 72), (0, 0, 0), 60, 1800, 1000)[..., ::-1])
