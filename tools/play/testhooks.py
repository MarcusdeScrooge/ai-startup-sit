"""Probe-only instrumentation. Never inserted into the published place or normal game modules."""


def replace_once(source, old, new):
    if source.count(old) != 1:
        raise AssertionError(f"probe hook expected exactly one matching source site: {old[:80]!r}")
    return source.replace(old, new, 1)


def peds(source):
    # Time the exact selection and sort; the independent original-order oracle runs afterwards.
    if 'local function localTracks(v,r)' in source:
        source = replace_once(source,
            '            table.clear(near)\n            local radius=150+q*63\n            for _,t in ipairs(localTracks(v,radius)) do',
            '            local stamp=os.clock()\n            table.clear(near)\n            local radius=150+q*63\n            local selectedTracks=localTracks(v,radius) local visited=#selectedTracks\n            for _,t in ipairs(selectedTracks) do')
    else:
        source = replace_once(source,
            '            local near={}\n            for i,t in ipairs(tracks) do',
            '            local stamp=os.clock()\n            local visited=#tracks\n            local near={}\n            for i,t in ipairs(tracks) do')
    return replace_once(source, '            table.sort(near,function(a,b)return a.weight<b.weight end)', '''            table.sort(near,function(a,b)return a.weight<b.weight end)
            if G._peds64 then
                local elapsed=(os.clock()-stamp)*1000
                local oracle={}
                for _,t in ipairs(tracks) do
                    local p=t.center or t.cf.Position
                    local d=(p.X-v.x)^2+(p.Z-v.z)^2
                    if d<(150+q*63)^2 and (t.ready or 0)<clock then
                        oracle[#oracle+1]={track=t,weight=d*(t.model and .78 or 1)*(t.zebra and .6 or t.seat and .53 or t.shop and .42 or t.chat and .75 or 1)}
                    end
                end
                table.sort(oracle,function(a,b) return a.weight<b.weight end)
                assert(#oracle==#near,"crowd candidate count changed")
                for i,t in ipairs(near) do assert(oracle[i].track==t and oracle[i].weight==t.weight,"crowd original rank/weight or tie order changed") end
                G._peds64(#tracks,visited,elapsed,math.min(#near,budget),budget)
            end''')


def wheel(source):
    # Duplicate only the current rollWheels function for the oracle. The measured
    # 600 calls use the untouched original function, with no instrumentation branch.
    start = source.index('function G.rollWheels(x,z,dt)')
    end = source.index('-- Traffic body', start)
    code = source[start:end]
    code = replace_once(code, '    for m,w in pairs(rolling) do', '    local groups,fixed=0,0\n    for m,w in pairs(rolling) do')
    if 'local lastCorner,lastFixed,pose' in code:
        code = replace_once(code, '                                    pose=cf*q.hub*motion', '                                    pose=cf*q.hub*motion\n                                    if G._wheel64Audit then groups+=1 end')
        code = replace_once(code, '                                n+=1 parts[n]=q.part cfs[n]=pose*q.rel', '''                                n+=1 parts[n]=q.part cfs[n]=pose*q.rel
                                if G._wheel64Audit then
                                    local original=q.fixed and (q.front and yaw or CFrame.identity) or (q.front and turn or roll)
                                    assert(cfs[n]==cf*q.hub*original*q.rel,"wheel CFrame changed vs original exact sequence")
                                    if q.fixed then fixed+=1 end
                                end''')
    else:
        code = replace_once(code, 'if q.part.Parent==m then n+=1 parts[n]=q.part cfs[n]=cf*q.hub*motion*q.rel end', '''if q.part.Parent==m then
                                n+=1 parts[n]=q.part cfs[n]=cf*q.hub*motion*q.rel
                                if G._wheel64Audit then groups+=1 if q.fixed then fixed+=1 end end
                            end''')
    code = replace_once(code, '    if n>0 then', '    if G._wheel64Probe then G._wheel64Probe(n,groups,fixed,#parts,#cfs) end\n    if n>0 then')
    code = replace_once(code, 'function G.rollWheels(x,z,dt)', 'function G._wheelAuditRun(x,z,dt)')
    return source[:end] + code + source[end:]


def traffic_profile(source):
    old = 'function flow:profile(w) show=w("t.show",show) detach=w("t.detach",detach) plan=w("t.plan",plan) parking=w("t.park",parking) position=w("t.pos",position) end'
    return replace_once(source, old, old[:-4] + ' path=w("t.path",path) clear=w("t.clear",clear) crossing=w("t.cross",crossing) end')


def instrument(module, source, requested):
    # `None` means all guards are included, as in mkplay.py's default behavior.
    def enabled(part):
        return requested is None or part in requested
    if module == 'Peds' and enabled('pedsindex64'):
        return peds(source)
    if module == 'Geometry' and enabled('wheelperf64'):
        return wheel(source)
    if module == 'Traffic' and enabled('trafficprofile64'):
        return traffic_profile(source)
    return source
