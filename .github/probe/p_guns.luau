local AS=game:GetService("AssetService")
local CP=game:GetService("ContentProvider")
local function search(q,lo,hi)
  local ok,e=pcall(function()
    local a=Instance.new("AudioSearchParams") a.SearchKeyword=q pcall(function() a.AudioSubType=Enum.AudioSubType.SoundEffect end) if lo then a.MinDuration=lo end if hi then a.MaxDuration=hi end
    local n=0 for _,t in ipairs(AS:SearchAudioAsync(a):GetCurrentPage()) do if t.Artist=="Pro Sound Effects" or t.Artist=="Roblox" then n+=1 if n<=6 then print("AUDIO",q,"|",t.Id,"|",t.Title,"|",t.Duration) end end end
    print("pse",q,n)
  end) if not ok then print("search failed",q,e) end task.wait(.75)
end
for _,q in ipairs({"Ammo Magazine (SFX)","Gun Bolt (SFX)","Shotgun Pump (SFX)","Rifle Bolt (SFX)","Gun Handling (SFX)","Pistol Cock (SFX)","Bullet Flyby (SFX)","Burglar Alarm (SFX)","Cash Register (SFX)","Gun Trigger (SFX)","Punch Impact (SFX)","Coins (SFX)","Whoosh (SFX)","Weapon Reload (SFX)"}) do search(q,0,8) end
-- do the candidates load here?
for _,id in ipairs({9113104176,9113105142,9113105344,9113728049,9116321026,9113631067}) do
  local s=Instance.new("Sound") s.SoundId="rbxassetid://"..id s.Parent=workspace pcall(function() CP:PreloadAsync({s}) end) local t=os.clock() while not s.IsLoaded and os.clock()-t<4 do task.wait(.1) end print("LOAD",id,s.IsLoaded,s.TimeLength)
end
-- which built-in sounds exist
for _,n in ipairs({"electronicpingshort.wav","clickfast.wav","switch.wav","snap.mp3","button.wav","hit.wav","ouch.ogg","volume_slider.ogg","impact_water.mp3","action_jump.mp3","action_get_up.mp3"}) do
  local s=Instance.new("Sound") s.SoundId="rbxasset://sounds/"..n s.Parent=workspace pcall(function() CP:PreloadAsync({s}) end) local t=os.clock() while not s.IsLoaded and os.clock()-t<1.5 do task.wait(.1) end print("BUILTIN",n,s.IsLoaded,s.TimeLength)
end
return "ok"
