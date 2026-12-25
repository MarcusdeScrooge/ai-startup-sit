# Fifth Avenue facade finish review
The two real walk-in boutiques already have their own premium ground-floor signage. Previously `Midtown.avenues` also placed the generic full-width branded fascia centered at local y16.9 (4.7×4 studs), overlapping the custom roof trim and projecting much further than it. For lots 47 and 48, replace that single generic Part with a 3.6-stud-high neutral marble cornice whose front is behind the original custom silver/champagne fascia. Preserve the existing custom signs; remove the two duplicate SurfaceGuis. Other shop and bank signs retain their original geometry and behavior.

The existing `AvenueBays.png` is an authored 512×512 alpha atlas (most common nonzero alpha 248/255). Its opacity over native glass previously concealed most of the real material; the revised street-level avenue glass finish exposes more of the native glass substrate by modestly blending the same texture. The mid-range transparency changes from .11 to .20; closed ordinary glass arcades use .14 instead of .00. Masonry facade transparency remains .04–.18. Other skyline surfaces, custom boutique glass, all night lights and global grading are unchanged. No new geometry, texture requests, lights or shadows are added.

Offline verification uses the exact plan transforms and the original RGBA image, not a Roblox screenshot or simulated reflections:
```
lune run tools/visual/facade_finish_values.luau . /tmp/facade-finish.json
python tools/visual/facade_finish_preview.py /tmp/facade-finish.json assets/upload/textures/AvenueBays.png /tmp/facade-finish.jpg
```
The actual engine `facadefinish` guard checks one real custom street sign per shop, matching cornices and unobstructed door, unchanged ordinary store/bank signage, actual source texture/alpha and native material on glass versus masonry across all four game graphics levels.
