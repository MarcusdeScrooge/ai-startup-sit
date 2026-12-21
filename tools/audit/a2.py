from audit import *
# building overlaps
def quad(i):
    r=A['R'][i];w,d=S[i][0]/2,S[i][2]/2
    return A['pos'][i][[0,2]]-[X,0],r[[0,2]][:,[0,2]],w,d
import itertools
main=[i for i in M if abs(A['pos'][i][0]-X)<3000]
pairs=[]
for a,b_ in itertools.combinations(main,2):
    if (lo[a][0]>=hi[b_][0]-1) or (lo[b_][0]>=hi[a][0]-1) or (lo[a][2]>=hi[b_][2]-1) or (lo[b_][2]>=hi[a][2]-1): continue
    ox=min(hi[a][0],hi[b_][0])-max(lo[a][0],lo[b_][0]); oz=min(hi[a][2],hi[b_][2])-max(lo[a][2],lo[b_][2])
    pairs.append((ox*oz,ox,oz,a,b_))
pairs.sort(reverse=True)
cnt=collections.Counter()
seen=0
for ar,ox,oz,a,b_ in pairs:
    la,lb=sorted([A['line'][a],A['line'][b_]]); cnt[(la,lb)]+=1
    # contained (podium+tower) is fine: same centre and same line
    if np.hypot(*(A['pos'][a]-A['pos'][b_])[[0,2]])<25 and la==lb: continue
    if seen<45: print('%-6s %-6s overlap %4.0fx%-4.0f'%(A['line'][a],A['line'][b_],ox,oz),[round(v) for v in A['pos'][a]-[X,0,0]],[round(v) for v in S[a]],'|',[round(v) for v in A['pos'][b_]-[X,0,0]],[round(v) for v in S[b_]])
    seen+=1
print(seen,cnt.most_common(12))
