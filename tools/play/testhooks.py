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


def stream_index(source):
    # The published code has no audit/profiling branches. Time only real selection/mutations;
    # the complete original-order state oracle runs outside that measured interval.
    hybrid = 'local function nearbyCells(x,z,ax,az,range)' in source
    if hybrid:
        source = replace_once(source, '    local function gather(x0,z0', '    local streamVisits=0\n    local function gather(x0,z0')
        source = replace_once(source, '                    if bin then for _,b in ipairs(bin) do', '                    if bin then for _,b in ipairs(bin) do\n                        streamVisits+=1')
        source = replace_once(source, '        table.clear(selected) table.clear(selectedSet)', '        streamVisits=0\n        table.clear(selected) table.clear(selectedSet)')
        source = replace_once(source, '        for b in pairs(active) do if not selectedSet[b] then selected[#selected+1]=b end end', '        for b in pairs(active) do streamVisits+=1 if not selectedSet[b] then selected[#selected+1]=b end end')
        old = '        local refresh=initial and 80 or 3\n        -- LOW/MEDIUM benefit from the narrower index; on HIGH/ULTRA the broad\n        -- query/sort costs more than the original linear walk. Keep that path exact.\n        local relevant=q<=2 and nearbyCells(x,z,ax,az,range) or cells\n        for _,b in ipairs(relevant) do'
    else:
        old = '        local refresh=initial and 80 or 3\n        for _,b in ipairs(cells) do'
    selection = 'q<=2 and nearbyCells(x,z,ax,az,range) or cells' if hybrid else 'cells'
    count = 'indexed and streamVisits+#src or #cells' if hybrid else '#cells'
    active = 'assert((active[b]==true)==(b.m~=nil),"active cell index mismatch")' if hybrid else ''
    parity = 'if indexed then assert(#src==#expected,"indexed selection count changed") for i,b in ipairs(expected) do assert(src[i]==b,"indexed selection order/identity changed") end else assert(src==cells,"HIGH/ULTRA no longer original full scan") end' if hybrid else ''
    indexed = 'q<=2' if hybrid else 'false'
    new = f'''        local refresh=initial and 80 or 3
        local t0=os.clock()
        local indexed={indexed}
        local src={selection}
        local visited={count}
        local selectCost=(os.clock()-t0)*1000
        local expected,expectedQueue,models,expectedDist={{}},{{}},{{}},{{}}
        local oldActive,removed,refreshOracle=0,0,initial and 80 or 3
        if G._stream64 then
            for _,b in ipairs(cells) do
                {active}
                local dist=math.min((x-b.x)^2+(z-b.z)^2,(ax-b.x)^2+(az-b.z)^2)
                local radius=b.range*range
                local old=b.m
                if old then oldActive+=1 end
                if old or dist<radius^2 then
                    expected[#expected+1]=b
                    local model=old
                    if model and kit and not b.kit and q>=3 and dist<radius^2 and refreshOracle>0 and
                        (b.lots or b.range==870 or b.range==727 or b.range==980 or b.range==550 or b.range==625) then
                        model=nil refreshOracle-=1
                    end
                    if model and (b.q~=q or b.level~=level or b.spray~=(G.leafMesh~=nil)) then model=nil end
                    if dist<radius^2 and not model then expectedQueue[#expectedQueue+1]=b expectedDist[b]=dist
                    elseif model and dist>(radius+160)^2 then model=nil end
                    if old and not model then removed+=1 end
                    models[b]=model or false
                end
            end
            {parity}
        end
        t0=os.clock()
        for _,b in ipairs(src) do'''
    source = replace_once(source, old, new)
    old = '        if initial then\n            table.sort(candidates,function(a,b)return a.distance<b.distance end)'
    new = '''        local elapsed=selectCost+(os.clock()-t0)*1000
        if G._stream64 then
            assert(refresh==refreshOracle and #candidates==#expectedQueue,"refresh cap or queue count changed")
            for i,b in ipairs(expectedQueue) do assert(candidates[i]==b and b.distance==expectedDist[b],"candidate identity/order/distance changed") end
            for _,b in ipairs(expected) do assert((b.m or false)==models[b],"active retain/unload changed") end
            G._stream64(elapsed,visited,#expected,oldActive,#candidates,removed,initial,#cells,indexed,'''+str(hybrid).lower()+''')
        end
'''+old
    return replace_once(source, old, new)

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
    if module == 'Midtown' and enabled('streamindex64'):
        return stream_index(source)
    return source
