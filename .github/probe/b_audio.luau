-- Which of our sound banks load in a real server of this experience?
local ids={93932483925239,71830233465767,126947639420129,115280935025532,85936139521844,80754729768320}
local out={}
for _,id in ipairs(ids) do
    local s=Instance.new("Sound")
    s.SoundId="rbxassetid://"..id
    s.Parent=workspace
    local t0=os.clock()
    while not s.IsLoaded and os.clock()-t0<12 do task.wait(.25) end
    local line=string.format("%d loaded=%s length=%.1f",id,tostring(s.IsLoaded),s.TimeLength)
    print(line) table.insert(out,line)
    s:Destroy()
end
return table.concat(out," | ")
