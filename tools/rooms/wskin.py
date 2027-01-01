"""the watches of CORONEX as things for the rooms (R167: the new line of the house, tools/fashion/watches.py --show --file)"""
from props import *
_r = {}
def ref(nm, h, full=False): return _r.setdefault((nm, h), Skin('/home/claude/watch/r167_watch_show.glb', turn=np.array([[0, -1, 0], [1, 0, 0], [0, 0, 1.]]), height=h, only=nm+'__'))
