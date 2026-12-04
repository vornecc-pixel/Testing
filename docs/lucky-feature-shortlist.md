# Best of the best — gameplay features across the three uploaded Lucky artifacts

The three uploaded artifacts (backtrack.tech v1.7c, Pin.Reta, Tomboy Hook) repeat the same gameplay ideas with different depth. This document folds them into **128 canonical gameplay features**, says which artifact does each one best, and what the merged version should look like.

Menu chrome is excluded on purpose: theme, accent, contrast, watermark, profiles, keybind list, player list, sidebar, cursor, tooltips, notification preferences, search, undo/redo and the copy buttons are interface, not gameplay.

* Gameplay controls read from the three artifacts: **819**
* Assigned to a canonical feature: **819**
* Left over: **0**
* OverTonight gameplay rows: **283** — they implement **128** of the 128 canonical features.

| # | Canonical feature | backtrack.tech | Pin.Reta | Tomboy Hook | Best of the three | OverTonight |
| --: | --- | --- | --- | --- | --- | --- |
| 1 | **Silent aim**<br><sub>Aim</sub> | Silent Aim | silent aim | Silent Aim | Tomboy Hook — Tomboy hooks the bullet creation itself, so the shot lands where the target already is; the other two only steer the camera and then fight the server. | silent aim, hit part, random hit part, fov check and 8 more |
| 2 | **Hit part selection**<br><sub>Aim</sub> | Hitboxes | `silentaim_hitreg` | Aim Part | Tomboy Hook — Tomboy lists 19 real hitboxes (Head, FaceHitBox, HeadTopHitbox, UpperTorso, LowerTorso, every limb), Pin.Reta offers one dropdown, backtrack a plain hitbox list. | hit part, random hit part |
| 3 | **Randomize hit part**<br><sub>Aim</sub> | — | randomize hit part | Randomize Hit Part | Pin.Reta and Tomboy Hook — Both offer it; it only makes sense next to the hit part dropdown. | random hit part |
| 4 | **Instant / force hit**<br><sub>Aim</sub> | Force Hit | instant hit | Instant Hit | Tomboy Hook — Tomboy sends the hit through the same bullet path as a real shot; backtrack forces the damage event instead, which is louder. | instant hit |
| 5 | **Wallbang / wall check**<br><sub>Aim</sub> | Wall Check | wallbang | Wallbang, Hitscan Walls | Tomboy Hook — Tomboy has both a wallbang and a separate through-wall hitscan switch, backtrack only has a wall check, Pin.Reta only a wallbang. | wall check, wallbang |
| 6 | **Manipulation (corner shot)**<br><sub>Aim</sub> | — | manipulation, manipulation distance | Manipulation, Manipulation Distance | Pin.Reta and Tomboy Hook — Both place the shot on the corner of the hitbox with a distance slider; backtrack does not have it at all. | corner shot, corner distance |
| 7 | **Lift enemy hitboxes**<br><sub>Aim</sub> | — | lift enemy hitboxes, lift height | — | Pin.Reta — Only Pin.Reta raises the target hitboxes, with a height slider and its own bind. | lift enemy hitboxes, lift height |
| 8 | **FOV gating and FOV circle**<br><sub>Aim</sub> | Use FOV, FOV Radius, Enable FOV, Outline, FOV Fill, Glow and 6 more | use fov, show fov, fov outline, target fov, glow intensity | Use FOV, Show FOV Circle, FOV Outline Glow, FOV Size, FOV Glow Intensity, `sa_fov_color` | Tomboy Hook — Tomboy draws the circle with an outline, a glow intensity and its own colour; backtrack adds a spin and a two colour gradient, Pin.Reta the plain circle. | fov check, fov radius |
| 9 | **Hit chance**<br><sub>Aim</sub> | Hitchance | — | — | backtrack.tech — Only backtrack lets you set the chance that a shot is actually taken. | hit chance |
| 10 | **Dead and distance check**<br><sub>Aim</sub> | Dead Check, Distance Check, Maximum Distance | — | — | backtrack.tech — Only backtrack refuses dead targets and caps the engagement distance. | dead check, maximum distance |
| 11 | **Target filters and sorting**<br><sub>Aim</sub> | Target Friendlies, Prioritize Enemies, Target Sorting Type, Target Players | — | — | backtrack.tech — Only backtrack can target friendlies, prioritise enemies, sort targets and be limited to players, each with its own bind. | target friendlies, prioritise enemies, target sorting |
| 12 | **Target AI and helicopter**<br><sub>Aim</sub> | Target AI, Target MI24V Helicopter | target AI, target heli | Target AI, Target Heli | backtrack.tech — All three can aim at NPCs; only backtrack also binds the helicopter separately. | target ai, target helicopter |
| 13 | **Aim assist**<br><sub>Aim</sub> | Aim Assist, Method, Smoothing | — | — | backtrack.tech — Only backtrack has a real aim assist with a method dropdown and a smoothing slider. | aim assist, aim assist method, aim assist smoothing, aim assist bind |
| 14 | **Auto shoot / triggerbot**<br><sub>Aim</sub> | Auto Shoot, Delay, Scan Rate | enabled, shoot on manipulated | Enabled, Shoot On Manipulated, Auto Shoot Packet | Tomboy Hook — Tomboy fires the shot itself and can be told to shoot only manipulated targets; backtrack drives a mouse-like auto shoot with delay and scan rate; Pin.Reta only has a triggerbot. | auto shoot, auto shoot delay, shoot on corner shot |
| 15 | **Packet prediction, hitscan and shoot speed**<br><sub>Aim</sub> | — | — | Packet Prediction, Hitscan, Shoot Speed Mult | Tomboy Hook — Only Tomboy predicts the target position on the packet level, can turn a shot into a hitscan and scales the shoot speed, which is the difference between a hit and a miss on a moving target. | packet prediction, hitscan, shoot speed |
| 16 | **Instant equip**<br><sub>Aim</sub> | Instant Equip | instant equip | Instant Equip | all three — All three fast forward the equip animation; it is a small quality of life feature. | instant equip |
| 17 | **Target indicator and target line**<br><sub>Aim</sub> | Target Indicator, Animate, `indicator_time`, Easing Style, Direction, High and 2 more | target info panel, panel transparency, panel X, panel Y, target line | Crosshair Status | Pin.Reta — Pin.Reta draws a movable info panel with its own transparency and a target line; backtrack animates the indicator, Tomboy only marks the target on the crosshair. | target indicator, target line, indicator colour |
| 18 | **Crosshair target status**<br><sub>Aim</sub> | — | crosshair target status, status bar width, status bar height, status bar offset | — | Pin.Reta and Tomboy Hook — Both write the target state onto the crosshair; Pin.Reta also lets the panel be sized and offset. | crosshair target status, status bar width, status bar height, status bar offset |
| 19 | **Bullet tracer**<br><sub>Aim</sub> | Bullet Tracers, Texture, Texture Speed, Randomize Curve, Curve Close, Curve Far and 5 more | bullet tracer, `silentaim_tracer_style`, tracer thickness, tracer lifetime | Bullet Tracer, Tracer Style, Tracer Thickness, Tracer Lifetime, `sa_tracer_color`, Tracer Pulse and 1 more | backtrack.tech — backtrack draws a real curve with texture, speed, randomisation, close and far distance, segment count, width, lifetime and two colours; the other two are straight lines with a style and a lifetime. | bullet tracer, tracer style, tracer thickness, tracer lifetime and 2 more |
| 20 | **Snapline**<br><sub>Aim</sub> | Enable Snapline, Outline, Outline Color, Thickness, Gradient Color Mouse, Gradient Color Target | — | — | backtrack.tech — Only backtrack draws a line from the mouse to the target, with an outline, a thickness and a gradient that fades from the mouse to the target. | snapline, snapline thickness, snapline colour, snapline colour 2 |
| 21 | **Inventory viewer**<br><sub>Aim</sub> | Inventory Viewer, Inventory Sections, Colors, Section Title Color, Delay, Attachment Color and 3 more | Inventory Checker, Show Full Inventory, Show Inventory Value, Inventory Check Corpse, Enable Dragging, X Position and 6 more | Inventory Checker, Show Full Inventory, Show Value, Check Corpse, Enable Dragging, Size | Pin.Reta — Pin.Reta shows the full inventory, the item value, the corpse inventory, lets it be dragged, scales the icons and can colour every part; backtrack renders it inside the aim column, Tomboy only shows the icons. | inventory viewer |
| 22 | **Item finder**<br><sub>Aim</sub> | — | Items to Find, Enable Item Finder, neon glow size, Finder X Position, Finder Y Position | Items To Find, Enable Item Finder, Glow Size, Finder X Position, Finder Y Position, `inv_finder_col` | Pin.Reta — Pin.Reta highlights the wanted item with a glow and a movable finder box; Tomboy has the same idea with fewer knobs. | item finder, item finder glow |
| 23 | **No recoil**<br><sub>Gun mods</sub> | No Recoil | no recoil | No Recoil | all three — Present everywhere and identical in effect. | no recoil |
| 24 | **No spread**<br><sub>Gun mods</sub> | Remove Spread | no spread | No Spread | all three — Present everywhere and identical in effect. | no spread |
| 25 | **No gun bob**<br><sub>Gun mods</sub> | No Bobbing, No Sway | no gun bob | No Gun Bob | all three — Present everywhere; backtrack also removes the sway. | no gun bob |
| 26 | **Instant aim**<br><sub>Gun mods</sub> | Instant Aim | instant aim | Instant Aim | all three — Present everywhere. | instant aim |
| 27 | **Instant bullet**<br><sub>Gun mods</sub> | Instant Bullet | — | — | backtrack.tech — Only backtrack removes the travel time of the bullet itself. | instant bullet |
| 28 | **Instant lean**<br><sub>Gun mods</sub> | Instant Lean | — | — | backtrack.tech — Only backtrack skips the lean animation. | instant lean |
| 29 | **Remove muzzle effects**<br><sub>Gun mods</sub> | Remove Muzzle Effects | custom muzzle flash, remove muzzle flash | Remove Muzzle Flash | backtrack.tech — Only backtrack strips the muzzle effect from the weapon; the other two remove the screen flash only. | remove muzzle flash |
| 30 | **Remove obstructions**<br><sub>Gun mods</sub> | Remove Obstructions | — | — | backtrack.tech — Only backtrack hides the geometry that covers the weapon. | remove obstructions |
| 31 | **Remove sprinting animation**<br><sub>Gun mods</sub> | Remove Sprinting Animation | — | — | backtrack.tech — Only backtrack drops the sprint animation while the weapon is up. | remove sprint animation |
| 32 | **Unlock firemodes**<br><sub>Gun mods</sub> | Unlock Firemodes | unlock firemodes | Force Auto | all three — Present everywhere. | unlock fire modes |
| 33 | **Rapid fire**<br><sub>Gun mods</sub> | Rapid Fire, Fire Rate | rapid fire, rapid fire delay | Rapid Fire, Rapid Fire Delay | all three — Present everywhere with a delay or fire rate slider. | rapid fire, shots per second |
| 34 | **Rapid knife**<br><sub>Gun mods</sub> | Rapid Knife, Swing Rate | — | — | backtrack.tech — Only backtrack speeds the knife swing, with a swing rate slider. | rapid knife, swing rate |
| 35 | **Double tap**<br><sub>Gun mods</sub> | Double Tap | — | — | backtrack.tech — Only backtrack can fire two rounds with one trigger pull. | double tap |
| 36 | **Instant Mosin (R7)**<br><sub>Gun mods</sub> | — | — | Instant Mosin (R7) | Tomboy Hook — Only Tomboy removes the bolt delay of the R7 Mosin. | instant mosin (r7) |
| 37 | **Anti aim**<br><sub>Desync</sub> | — | anti aim enabled, anti aim mode, yaw offset, direction look changer (tilt) | Enabled, Mode, Yaw Offset, Pitch Tilt | all three — All three ship a mode dropdown with yaw and pitch control; the modes are the same set. | anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 38 | **Fake lag / desync**<br><sub>Desync</sub> | — | fake lag desync, fake lag interval | Fake Lag, Fake Lag Interval | all three — All three hide the real position by stalling the packets, with an interval. | fake lag, lag interval |
| 39 | **Resolve desync**<br><sub>Desync</sub> | — | resolve desync | Resolve Desync | Pin.Reta and Tomboy Hook — Both undo the desync for the local player; backtrack replaces it with dedicated resolvers. | resolve desync |
| 40 | **Visualise server position**<br><sub>Desync</sub> | Visualize Server Position, Type, Instance Color, Glow Intensity, Third Person Only, Tween Position and 1 more | visualize server pos, visualize transparency | Visualize Server Pos, Visualize Transparency, `vis_server_color` | backtrack.tech — backtrack renders a ghost of where the server thinks you are, with glow, material, colour, a third person only mode, tweening and animation; the other two only fade a box in and out. | server position, ghost glow, ghost transparency |
| 41 | **Custom position offset**<br><sub>Desync</sub> | — | custom position offset, offset radius | Custom Offset, Offset Radius | Pin.Reta and Tomboy Hook — Both push the reported position away from the real one by a radius. | custom position offset, offset radius |
| 42 | **Floor clip**<br><sub>Desync</sub> | — | floor clip, floor clip depth | Floor Clip, Floor Clip Depth | Pin.Reta and Tomboy Hook — Both push the reported position through the floor by a depth. | floor clip |
| 43 | **Underground resolver**<br><sub>Desync</sub> | — | ug resolver (hold X), ug resolver depth | UG Resolver (Hold X), UG Resolver Depth | Pin.Reta and Tomboy Hook — Both resolve the target under the map with a depth; backtrack adds a timeout and a method instead. | underground bind resolver, bind resolver depth, underground bind |
| 44 | **Server desync resolver**<br><sub>Desync</sub> | Server Desync Resolver | — | — | backtrack.tech — Only backtrack resolves the desync the server itself applied. | server desync resolver |
| 45 | **Stream sync / stream async**<br><sub>Desync</sub> | Stream Sync | — | — | backtrack.tech — Only backtrack can pull every player position in one go instead of waiting for the stream. | stream sync |
| 46 | **Sit on resolve**<br><sub>Desync</sub> | Sit on Resolve | — | — | backtrack.tech — Only backtrack can sit down while a resolver is running. | sit on resolve |
| 47 | **Underground resolver (depth, timeout, method)**<br><sub>Desync</sub> | Underground Resolver, Method, Depth, Timeout | — | — | backtrack.tech — Only backtrack lets the resolver time out and pick between a classic and a CFrame method. | underground resolver, resolver depth, resolver timeout |
| 48 | **Sky peek**<br><sub>Desync</sub> | Sky Peek, Method, Height, Timeout | — | — | backtrack.tech — Only backtrack can peek from a height above the map, with a timeout and a method. | sky peek, sky peek height, sky peek timeout |
| 49 | **TP peek**<br><sub>Desync</sub> | TP Peek, Method, Height, Timeout | — | — | backtrack.tech — Only backtrack teleports to a peek position with a timeout and a method. | tp peek, tp peek height, tp peek timeout |
| 50 | **Player ESP master, distance and range**<br><sub>ESP</sub> | ESP Enabled, Render Distance, Bounding Type, Dynamic Padding, Static Width, Static Height and 5 more | enable esp, infinite range, `espfont`, esp font size | Enable ESP, Infinite Range, Font, Font Size, Force Render All | backtrack.tech — backtrack has a render distance, a bounding type, a dynamic padding, a static size, a measurement unit, a font case, an update rate and a test button; the others only have a switch and an infinite range toggle. | player esp, render distance, font |
| 51 | **Box ESP**<br><sub>ESP</sub> | Bounding Box, Color, Gradient Top, Gradient Bottom, `Players|ESP|#1`, Render Outline and 4 more | box esp, box fill, box outline, box outline (visible), box transparency, box outline transparency and 1 more | Box ESP, Box Fill, `esp_boxcol`, `esp_boxfillcol` | backtrack.tech — backtrack draws a gradient filled box with an outline and a glow, the other two have a plain box with an optional fill. | box, box outline, box fill, box colour |
| 52 | **Name label**<br><sub>ESP</sub> | Name, Font, Render Outline, Outline Color, Text Color | name esp, name transparency, name outline, name outline (visible), display name esp, display name transparency and 2 more | Name ESP, `esp_namecol` | Pin.Reta — Pin.Reta separates the real name and the display name and gives both their own transparency and outline; the other two have a single name. | name, name colour |
| 53 | **Health bar**<br><sub>ESP</sub> | Health Bar, Color, Color 1, Color 2, Color 3, Render Outline and 15 more | health esp, health bar thickness, health glow size | Health Bar, Health Bar Thickness, Health Glow Size, Health Top, Health Bottom, `esp_htop#2` and 1 more | backtrack.tech — backtrack has a three colour gradient, a background, a separate health flag with a position and a damaged only mode, gradient layers, thickness and an animation; the others have a bar with a thickness and a glow. | health bar, bar thickness, health colour |
| 54 | **Distance label**<br><sub>ESP</sub> | Distance, Font, Render Outline, Outline Color, Text Color | distance esp, distance transparency, distance outline, distance outline (visible) | Distance, Text Outline, `esp_distcol`, `esp_dist_outcol` | all three — Present everywhere; backtrack and Tomboy also let the font be picked. | distance |
| 55 | **Weapon label and icon**<br><sub>ESP</sub> | Weapon, Icon, Image Color, Size, Sampling, Font and 3 more | weapon esp, weapon transparency, weapon outline, weapon outline (visible) | Weapon ESP, `esp_wpcol` | backtrack.tech — backtrack draws the weapon icon with an image colour, a size and a sampling mode; the other two only write the weapon name. | weapon |
| 56 | **Skeleton ESP**<br><sub>ESP</sub> | KD, Render Outline, Outline Color, Text Color | skeleton esp, skeleton transparency | Skeleton, `esp_skelcol` | all three — Present everywhere with a transparency or a colour. | skeleton |
| 57 | **Kill / death ratio label**<br><sub>ESP</sub> | — | — | — | backtrack.tech — Only backtrack shows the KD ratio next to the player. | kill / death ratio |
| 58 | **Invisible marker**<br><sub>ESP</sub> | Invisible, Render Outline, Outline Color, Text Color | — | — | backtrack.tech — Only backtrack marks a player that is invisible. | invisible marker |
| 59 | **Desyncing marker**<br><sub>ESP</sub> | Desyncing, Threshold, Render Outline, Outline Color, Text Color | — | — | backtrack.tech — Only backtrack marks a player that is desyncing, with a threshold. | desyncing marker, desyncing threshold, desyncing colour, desyncing outline |
| 60 | **Visible marker**<br><sub>ESP</sub> | Visible, Render Outline, Outline Color, Text Color | — | — | backtrack.tech — Only backtrack marks a player whose root part is visible. | visible marker |
| 61 | **Chams**<br><sub>ESP</sub> | Chams, Cham Color, Glow Chams, Type, Intensity, Highlight Chams and 2 more | chams, chams visible check, chams transparency, chams material | Chams, Chams Outline, Chams Visible Only, Chams Material, Rainbow Chams, Pulse Chams and 10 more | Tomboy Hook — Tomboy has eight chams styles (rainbow, pulse, visible split, health colour, outline pulse, strobe, team colour) plus intensity and saturation; backtrack has glow and highlight types, Pin.Reta a material and a visible check. | chams, chams style, chams colour, chams intensity and 1 more |
| 62 | **Corpse ESP**<br><sub>ESP</sub> | Corpses, Render Outline, Outline Color, Icon, Image Color, Distance and 3 more | enable esp, show name, show distance, outline (name + distance) | Enable, Show Name, Show Distance, Outline, `cesp_col`, `cesp_outcol` | all three — Present everywhere with name, distance and an outline. | corpse esp, corpse name, corpse distance, corpse outline and 4 more |
| 63 | **High KD marker**<br><sub>ESP</sub> | — | highlight high kd (>5) | — | Pin.Reta — Only Pin.Reta highlights a player whose kill death ratio is above five. | high kd marker |
| 64 | **Object ESP (exits, vehicles, dropped items, helicopter)**<br><sub>ESP</sub> | Exits, Render Outline, Outline Color, Icon, Image Color, Distance and 5 more | — | — | backtrack.tech — Only backtrack draws exits, vehicles, dropped items and the MI24V helicopter, each with an icon, a distance, a font and an outline colour. | object esp |
| 65 | **Other ESP preview**<br><sub>ESP</sub> | ESP Enabled, Render Distance | — | — | backtrack.tech — Only backtrack can preview a second ESP pass on the bots. | other player esp, other esp distance |
| 66 | **Time of day**<br><sub>World</sub> | Override Clock Time, Clock Time | enable time changer, time changer | Time Changer, Time | all three — All three move the clock; backtrack calls it an override and also has a brightness override. | time of day, clock time |
| 67 | **Ambient override**<br><sub>World</sub> | Override Ambient, Ambient Color, Outdoor Ambient Color | enable ambient | Ambient, `w_ambcol1` | backtrack.tech — backtrack can override the ambient and the outdoor ambient separately with two colours; the other two only switch the ambient on. | ambient, ambient colour |
| 68 | **Fog override**<br><sub>World</sub> | Override Fog, Override Fog Colors, Color, Decay, Density, Offset | no fog | No Fog | backtrack.tech — backtrack overrides the fog with a density, an offset and its own colour and decay; the other two only remove the fog. | fog, fog density, fog colour |
| 69 | **Remove grass**<br><sub>World</sub> | Remove Grass | no grass | No Grass | all three — Present everywhere. | remove grass |
| 70 | **Remove foliage and leaves**<br><sub>World</sub> | Remove Foliage, Remove Trees | — | No Leafs | backtrack.tech — backtrack removes foliage and trees separately; Pin.Reta and Tomboy only remove the leaves. | remove foliage |
| 71 | **Remove clouds**<br><sub>World</sub> | — | — | No Clouds | Tomboy Hook — Only Tomboy clears the clouds. | remove clouds |
| 72 | **Remove shadows**<br><sub>World</sub> | — | no shadows | No Shadows | Pin.Reta and Tomboy Hook — Both switch the shadows off; backtrack does not have that switch. | remove shadows |
| 73 | **Custom skybox**<br><sub>World</sub> | — | — | Custom Skybox | Tomboy Hook — Only Tomboy can swap the skybox. | skybox |
| 74 | **Extreme potato mode**<br><sub>World</sub> | — | — | Extreme Potato Mode | Tomboy Hook — Only Tomboy can strip the scene down to the bare minimum. | extreme potato mode |
| 75 | **Brightness override**<br><sub>World</sub> | Override Brightness, Brightness | — | — | backtrack.tech — Only backtrack overrides the brightness of the scene. | brightness, brightness value |
| 76 | **Glare override**<br><sub>World</sub> | Override Glare, Glare | — | — | backtrack.tech — Only backtrack overrides the glare effect. | override glare, glare |
| 77 | **Haze override**<br><sub>World</sub> | Override Haze, Haze | — | — | backtrack.tech — Only backtrack overrides the haze. | override haze, haze |
| 78 | **Bloom override**<br><sub>World</sub> | Override Bloom, Intensity, Size, Threshold | — | — | backtrack.tech — Only backtrack overrides the bloom and can retune its intensity, size and threshold. | bloom, bloom intensity, bloom size, bloom threshold |
| 79 | **Terrain colours**<br><sub>World</sub> | `Visuals|World|`, `Visuals||` | — | — | backtrack.tech — Only backtrack can recolour the terrain itself, grass, ground, leafy grass, rock and sand each with its own switch and colour; the other two can only hide the grass. | terrain colours, grass colour, ground colour, leafy grass colour and 2 more |
| 80 | **Show extractions and cars**<br><sub>World</sub> | — | — | Show Extractions, Show Cars | Tomboy Hook — Only Tomboy marks the extraction points and the cars on the map. | show extractions, show cars |
| 81 | **Fly hack**<br><sub>Movement</sub> | Flyhack, Horizontal Speed, Vertical Speed, Speed Multiplier | flyhack enabled, speed, y speed | Fly Hack, Speed, Y Speed | backtrack.tech — backtrack separates horizontal speed, vertical speed and a speed multiplier and has its own bind; the others only have a speed and a vertical speed. | fly hack, fly speed, fly vertical speed, fly multiplier |
| 82 | **Speed hack**<br><sub>Movement</sub> | Speedhack, Speed | speedhack enabled, speed | Speedhack, Speed | all three — Present everywhere with a speed slider and a bind. | speed hack, speed |
| 83 | **Bunny hop**<br><sub>Movement</sub> | Bunnyhop | bunny hop, jump power | — | all three — Present everywhere; Pin.Reta also exposes the jump power. | bunny hop |
| 84 | **Third person**<br><sub>Movement</sub> | Third Person, Distance | third person, distance | Third Person, 3P Distance | all three — Present everywhere with a distance slider. | third person, third person distance |
| 85 | **No fall damage**<br><sub>Movement</sub> | Remove Fall Damage | no fall damage | No Fall Damage | all three — Present everywhere. | no fall damage |
| 86 | **Walk on water**<br><sub>Movement</sub> | Jesus | Jesus (walk on water) | Run On Water | all three — Present everywhere as Jesus or run on water. | walk on water |
| 87 | **Long jump**<br><sub>Movement</sub> | Long Jump, Forward Force, Upward Force, Cooldown | — | — | backtrack.tech — Only backtrack adds a forward force, an upward force and a cooldown. | long jump, forward force, upward force, cooldown |
| 88 | **Jump hack**<br><sub>Movement</sub> | Jumphack, Height | — | — | backtrack.tech — Only backtrack can set the jump height on its own. | jump hack, jump height |
| 89 | **Gravity and slope angle**<br><sub>Movement</sub> | Gravity, Max Slope Angle, Slope Angle | — | — | backtrack.tech — Only backtrack can change the gravity and the maximum slope the character can walk up. | gravity, gravity value |
| 90 | **No drowning**<br><sub>Movement</sub> | No Drown | — | — | backtrack.tech — Only backtrack keeps the character alive under water. | no drowning |
| 91 | **No water physics**<br><sub>Movement</sub> | No Water Physics | — | — | backtrack.tech — Only backtrack drops the water physics entirely. | no water physics |
| 92 | **Multi use**<br><sub>Movement</sub> | Multi Use, Times | — | — | backtrack.tech — Only backtrack can use an item several times in a row. | multi use, use times |
| 93 | **Pickup aura**<br><sub>Movement</sub> | Pickup Aura, Scan Interval, Range | — | — | backtrack.tech — Only backtrack pulls the items in with a scan interval and a range. | pickup aura, aura range |
| 94 | **Remove mines**<br><sub>Movement</sub> | — | — | Remove Mines | Tomboy Hook — Only Tomboy removes the landmines from the map. | remove mines |
| 95 | **FOV override**<br><sub>View</sub> | Override FOV, FOV Value | fov enabled, fov size | FOV Override, FOV Size | all three — Present everywhere with a size slider. | fov override, fov value |
| 96 | **Zoom**<br><sub>View</sub> | — | zoom enabled, zoom size | Zoom, Zoom Size | Pin.Reta and Tomboy Hook — Both zoom the camera with a size slider and a bind; backtrack does not have it. | zoom, zoom value |
| 97 | **Aspect ratio**<br><sub>View</sub> | Aspect Ratio, Vertical, Horizontal | — | — | backtrack.tech — Only backtrack can stretch the picture vertically or horizontally. | aspect ratio, vertical ratio, horizontal ratio |
| 98 | **Screen effect removal**<br><sub>View</sub> | Enable Removals, Removals | no screen effects | No Screen Effects | backtrack.tech — backtrack can strip the flashbang and the parallax by name; the other two only remove the screen effects as a whole. | screen effect removal, removals |
| 99 | **Whiz volume override**<br><sub>View</sub> | Override Whiz Volume, `whiz_volume` | — | — | backtrack.tech — Only backtrack can silence the whiz effect. | override whiz volume, whiz volume |
| 100 | **Viewmodel offset**<br><sub>View</sub> | Override Viewmodel Offset, X Offset, Y Offset, Z Offset | X, Y, Z | X Offset, Y Offset, Z Offset | all three — Present everywhere with an X, Y and Z offset. | viewmodel offset, offset x, offset y, offset z |
| 101 | **Viewmodel override**<br><sub>View</sub> | Override Viewmodel, Remove Clothing, Apply Highlight, Instance Fill Color, Instance Outline Color, Fill Transparency Multiplier and 6 more | arm chams, arm chams material, gun chams, gun chams material, remove arms (viewmodel) | Arm Chams, Arm Material, Gun Chams, Gun Material, `vm_armcol`, `vm_guncol` | backtrack.tech — backtrack can strip the clothing, apply a highlight with its own fill and outline, replace the weapon and the arms with a material, and tint both; the other two only tint the arms and the gun. | viewmodel override, weapon colour, highlight weapon |
| 102 | **Self chams**<br><sub>View</sub> | Self Chams, Material, Remove Clothing, Instance Color | — | — | backtrack.tech — Only backtrack can make the local player invisible and chams the own model. | self chams, self chams colour |
| 103 | **Crosshair**<br><sub>View</sub> | Enable Crosshair, Outline, Outline Color, Position, Outer Gradient Color, Inner Gradient Color and 11 more | `cursorfont`, enable crosshair, speed, radius, thickness, gap and 9 more | Enable, Speed, Radius, Thickness, Gap, `ch_col` | backtrack.tech — backtrack has position, rotation, a spin with a speed, a resize, an animated length and gap, a two colour gradient and an outline; Pin.Reta has the most styles (dot, rainbow, text, logo, sussy), Tomboy the plain one. | crosshair, crosshair style, crosshair size, crosshair thickness and 1 more |
| 104 | **Look indicator**<br><sub>View</sub> | Look Indicator, Text Color, Outline Color, Threshold | — | — | backtrack.tech — Only backtrack shows where the camera is pointing with a threshold and its own colours. | look indicator, look threshold, look text colour, look outline colour |
| 105 | **Visualise pitch**<br><sub>View</sub> | Visualize Pitch | — | — | backtrack.tech — Only backtrack draws the pitch angle of the camera. | visualise pitch |
| 106 | **Hit and kill effect**<br><sub>View</sub> | — | hit / kill effect (stars), hit effect stars amount | Hit/Kill Effect, Hit Effect Stars | Pin.Reta and Tomboy Hook — Both throw a burst of stars on a hit with an amount slider. | hit and kill effect, sparkle amount |
| 107 | **Hit logs**<br><sub>HUD</sub> | — | Hit Logs, Hit Logs Font, Hit Logs Text Size, Hit Logs Y Position | Hit Logs, Font, Text Size, Y Position, `hl_valcol`, Invalid Color and 1 more | Pin.Reta and Tomboy Hook — Both write a scrolling log of the hits with a font, a size and a position. | hit logs |
| 108 | **Hitmarker**<br><sub>HUD</sub> | Hitmarkers, Outline, Outline Color, Image, Instance Color, Lifetime | — | — | backtrack.tech — backtrack can pick the hitmarker image, outline it and time its life. | hitmarker, hitmarker colour, hitmarker size |
| 109 | **Bullet impact effect**<br><sub>HUD</sub> | Bullet Impacts, Material, Instance Color, Lifetime | — | — | backtrack.tech — Only backtrack draws an impact effect with a material and a lifetime. | bullet impacts, impact material, impact colour, impact lifetime |
| 110 | **Hit VFX**<br><sub>HUD</sub> | Hit VFX, Particles, VFX Color, Rate, Lifetime | — | — | backtrack.tech — Only backtrack spawns particles on a hit with a rate, a lifetime and a colour. | hit vfx, particles, vfx colour, vfx rate and 1 more |
| 111 | **Custom hit and gun sounds**<br><sub>HUD</sub> | Override Headshot Hitsound, Sound, Volume, Pitch, Override Body Hitsound, Override Killsound and 2 more | custom hit sound, hit sound, hit sound volume, custom gun sound, gun sound, gun sound volume and 1 more | Custom Hit Sound, Hit Sound, Hit Volume, Test Hit Sound, Custom Gun Sound, Gun Sound and 2 more | Tomboy Hook — Tomboy can replace the head, body, kill and shoot sounds and has a test button for each; Pin.Reta has the same sounds without the test buttons; backtrack has the sounds but no test buttons either. | hit sound, hit sound volume |
| 112 | **Report, join, leave, flare and supply notifications**<br><sub>HUD</sub> | Report Notifications, Sound, Flashing, Volume, Duration, Enable Join Notifications and 10 more | — | — | backtrack.tech — Only backtrack listens to the game events and tells you about reports, joins, leaves, flare calls and supply drops, with sound, flashing and a duration. | notifiers |
| 113 | **Session data and client data spoofing**<br><sub>HUD</sub> | Session Data, Data Elements, Spoof Client Data, Server Info Elements, Removals, Hide UI and 1 more | — | — | backtrack.tech — Only backtrack can show a separate session panel and hide or fake the client info the game reads. | session data, data elements, spoof client data, server info elements and 3 more |
| 114 | **Unlock all skins**<br><sub>Items</sub> | — | unlock all skins (client) | Unlock All Skins | Pin.Reta and Tomboy Hook — Both unlock every skin on the client. | unlock all skins |
| 115 | **Sort inventory and vault**<br><sub>Items</sub> | Sort Inventory, Sort Vault | — | — | backtrack.tech — Only backtrack can sort the inventory and the vault by category and value. | sort inventory |
| 116 | **Traders**<br><sub>Items</sub> | Traders, Teleport Traders, Unlock Traders | — | — | backtrack.tech — Only backtrack can teleport to a trader and unlock the locked ones. | traders, teleport traders, unlock traders |
| 117 | **TP kill**<br><sub>Utility</sub> | — | neon glow size, show charge bar, auto look at target, auto triggerbot | TP Kill, Show Charge Bar, Height Offset, Auto Look At Target, Auto Triggerbot | Pin.Reta — Pin.Reta has the neon glow, the charge bar, the auto look and the auto triggerbot together with a bind; Tomboy has the same set without the glow size. | tp kill, tp kill charge, tp kill auto look |
| 118 | **Freecam**<br><sub>Utility</sub> | — | show distance esp, Vis-Check From Real Character, freecam speed | Freecam, Speed | Pin.Reta — Pin.Reta adds the distance readout and the vis check against the real character, backtrack only has a speed. | freecam, freecam speed |
| 119 | **Mod and cheater detector**<br><sub>Utility</sub> | — | mod detector, cheater detector (requires mod detector) | Mod Detector, Cheater Detector | Pin.Reta and Tomboy Hook — Both flag the moderators and then the players that look like cheaters; backtrack does not have it. | mod detector, cheater detector |
| 120 | **Force render all players**<br><sub>Utility</sub> | — | force render all players (3k max) | — | Pin.Reta and Tomboy Hook — Both force the game to render every player, Pin.Reta up to three thousand at once. | force render |
| 121 | **Position spoofer**<br><sub>Utility</sub> | Position Spoofer, X Offset, Y Offset, Z Offset | — | — | backtrack.tech — Only backtrack reports a position that differs from the real one on every axis. | position spoofer, offset x, offset y, offset z |
| 122 | **Rotation spoofer**<br><sub>Utility</sub> | Rotation Spoofer, Spin Roll, Spin Pitch, Spin Yaw, `spin_roll_speed`, `spin_pitch_speed` and 4 more | — | — | backtrack.tech — Only backtrack can spin the reported rotation on roll, pitch and yaw, each with a speed and a bind. | rotation spoofer, roll, pitch, yaw and 2 more |
| 123 | **Play animation**<br><sub>Utility</sub> | Play Animation, `animation_id`, Time Position, Speed | — | — | backtrack.tech — Only backtrack can play any animation by id, at a time position and a speed. | play animation, animation id, time position, animation speed |
| 124 | **Custom pitch**<br><sub>Utility</sub> | Custom Pitch, `pitch_value` | — | — | backtrack.tech — Only backtrack can send a pitch that differs from the real one. | custom pitch, pitch value |
| 125 | **Trash talk**<br><sub>Utility</sub> | Trash Talk, Trash Talk Type | — | — | backtrack.tech — Only backtrack can say a line in the chat, with a type dropdown. | trash talk, trash talk type, trash talk bind |
| 126 | **Reset character**<br><sub>Utility</sub> | Reset Character | — | — | backtrack.tech — Only backtrack can restart the character without leaving. | reset character |
| 127 | **Explode landmines**<br><sub>Utility</sub> | Detonation Mode, Explode Landmines | — | — | backtrack.tech — Only backtrack can detonate every landmine on the map, with a detonation mode. | detonation mode, explode landmines |
| 128 | **Spawn UAZ**<br><sub>Utility</sub> | UAZ Spawn Type, Spawn UAZ | — | — | backtrack.tech — Only backtrack can spawn a UAZ helicopter with a chosen spawn type. | uaz spawn type, spawn uaz |

## Tier 1 — best of the best

The features that decide a session: the ones that hit, the ones that survive a server check and the ones that read the fight at a glance.

The **merged version** column is what the implementation should end up as.

| # | Feature | Domain | Best of the three | Merged version | Why |
| --: | --- | --- | --- | --- | --- |
| 1 | Silent aim | Aim | Tomboy Hook | Tomboy's bullet hook, plus Pin.Reta's resolve desync and hitbox lift and backtrack's target filters and hitchance, all behind one toggle. | Tomboy hooks the bullet creation itself, so the shot lands where the target already is; the other two only steer the camera and then fight the server. |
| 2 | Hit part selection | Aim | Tomboy Hook | Tomboy's 19 part dropdown as the base, backtrack's hitbox list as the fallback and Pin.Reta's randomise on top. | Tomboy lists 19 real hitboxes (Head, FaceHitBox, HeadTopHitbox, UpperTorso, LowerTorso, every limb), Pin.Reta offers one dropdown, backtrack a plain hitbox list. |
| 3 | Instant / force hit | Aim | Tomboy Hook | Tomboy's instant hit that goes through the normal bullet path, with backtrack's force hit as the fallback when the shot is blocked. | Tomboy sends the hit through the same bullet path as a real shot; backtrack forces the damage event instead, which is louder. |
| 4 | Wallbang / wall check | Aim | Tomboy Hook | Tomboy's wallbang plus its own through-wall hitscan switch, with backtrack's wall check as the safety filter. | Tomboy has both a wallbang and a separate through-wall hitscan switch, backtrack only has a wall check, Pin.Reta only a wallbang. |
| 5 | Target filters and sorting | Aim | backtrack.tech | backtrack's friendlies, enemies, priority and sorting filters, extended with Tomboy's AI and helicopter targets, each with its own bind. | Only backtrack can target friendlies, prioritise enemies, sort targets and be limited to players, each with its own bind. |
| 6 | Auto shoot / triggerbot | Aim | Tomboy Hook | Tomboy's auto shoot packet and triggerbot, backtrack's delay and scan rate and Pin.Reta's shoot-on-manipulated. | Tomboy fires the shot itself and can be told to shoot only manipulated targets; backtrack drives a mouse-like auto shoot with delay and scan rate; Pin.Reta only has a triggerbot. |
| 7 | Packet prediction, hitscan and shoot speed | Aim | Tomboy Hook | Tomboy's packet prediction, hitscan, through-wall hitscan and shoot speed multiplier, gated by backtrack's hitchance. | Only Tomboy predicts the target position on the packet level, can turn a shot into a hitscan and scales the shoot speed, which is the difference between a hit and a miss on a moving target. |
| 8 | Target indicator and target line | Aim | Pin.Reta | Pin.Reta's movable info panel and target line, with backtrack's animated easing on top. | Pin.Reta draws a movable info panel with its own transparency and a target line; backtrack animates the indicator, Tomboy only marks the target on the crosshair. |
| 9 | Inventory viewer | Aim | Pin.Reta | Pin.Reta's full, value and corpse inventory with custom colours, plus backtrack's per-section colour and refresh delay. | Pin.Reta shows the full inventory, the item value, the corpse inventory, lets it be dragged, scales the icons and can colour every part; backtrack renders it inside the aim column, Tomboy only shows the icons. |
| 10 | No recoil | Gun mods | all three | Identical in all three; take the least invasive hook of the three. | Present everywhere and identical in effect. |
| 11 | No spread | Gun mods | all three | Identical in all three; keep the same hook shape as the recoil one. | Present everywhere and identical in effect. |
| 12 | Instant aim | Gun mods | all three | Identical in all three; combine with the instant bullet so the shot leaves on the same frame. | Present everywhere. |
| 13 | Instant bullet | Gun mods | backtrack.tech | backtrack's instant bullet together with Tomboy's instant aim, so aim and travel resolve in one frame. | Only backtrack removes the travel time of the bullet itself. |
| 14 | Rapid fire | Gun mods | all three | All three have it; keep Tomboy's delay slider and backtrack's fire rate slider as the same control. | Present everywhere with a delay or fire rate slider. |
| 15 | Anti aim | Desync | all three | Tomboy's mode list and pitch tilt with Pin.Reta's yaw offset, plus backtrack's yaw and pitch pair. | All three ship a mode dropdown with yaw and pitch control; the modes are the same set. |
| 16 | Fake lag / desync | Desync | all three | Identical in all three; keep the interval slider and give it the bind the other three scripts use. | All three hide the real position by stalling the packets, with an interval. |
| 17 | Visualise server position | Desync | backtrack.tech | backtrack's ghost with glow, material, colour, third person only, tween and animation, with Pin.Reta and Tomboy's transparency slider as the simple mode. | backtrack renders a ghost of where the server thinks you are, with glow, material, colour, a third person only mode, tweening and animation; the other two only fade a box in and out. |
| 18 | Underground resolver (depth, timeout, method) | Desync | backtrack.tech | backtrack's depth, timeout and method with Pin.Reta's hold to use bind. | Only backtrack lets the resolver time out and pick between a classic and a CFrame method. |
| 19 | Player ESP master, distance and range | ESP | backtrack.tech | backtrack's render distance, bounding type, dynamic padding, static size, measurement unit, font case and update rate, plus Pin.Reta's font dropdown. | backtrack has a render distance, a bounding type, a dynamic padding, a static size, a measurement unit, a font case, an update rate and a test button; the others only have a switch and an infinite range toggle. |
| 20 | Box ESP | ESP | backtrack.tech | backtrack's gradient box with outline and glow, with Pin.Reta's three transparency sliders on top. | backtrack draws a gradient filled box with an outline and a glow, the other two have a plain box with an optional fill. |
| 21 | Health bar | ESP | backtrack.tech | backtrack's three colour gradient, background, health flag, damaged only, gradient layers, thickness and animation, plus Tomboy's glow size. | backtrack has a three colour gradient, a background, a separate health flag with a position and a damaged only mode, gradient layers, thickness and an animation; the others have a bar with a thickness and a glow. |
| 22 | Chams | ESP | Tomboy Hook | Tomboy's eight styles with intensity and saturation, plus backtrack's glow and highlight chams types. | Tomboy has eight chams styles (rainbow, pulse, visible split, health colour, outline pulse, strobe, team colour) plus intensity and saturation; backtrack has glow and highlight types, Pin.Reta a material and a visible check. |
| 23 | Fly hack | Movement | backtrack.tech | backtrack's horizontal, vertical and multiplier speeds with a bind, using Pin.Reta's naming for the vertical slider. | backtrack separates horizontal speed, vertical speed and a speed multiplier and has its own bind; the others only have a speed and a vertical speed. |
| 24 | Speed hack | Movement | all three | Identical in all three; keep it and give it the bind the other scripts use. | Present everywhere with a speed slider and a bind. |
| 25 | No fall damage | Movement | all three | Identical in all three; keep it and give it the bind the other scripts use. | Present everywhere. |
| 26 | FOV override | View | all three | Identical in all three; keep the size slider and add the third person distance from the same place. | Present everywhere with a size slider. |
| 27 | Viewmodel override | View | backtrack.tech | backtrack's clothing strip, highlight with fill and outline, weapon and arm override, plus Pin.Reta's remove arms and Tomboy's arm and gun chams. | backtrack can strip the clothing, apply a highlight with its own fill and outline, replace the weapon and the arms with a material, and tint both; the other two only tint the arms and the gun. |
| 28 | Crosshair | View | backtrack.tech | backtrack's position, rotation, spin, resize and animated length and gap, with Pin.Reta's dot, rainbow, text and logo styles. | backtrack has position, rotation, a spin with a speed, a resize, an animated length and gap, a two colour gradient and an outline; Pin.Reta has the most styles (dot, rainbow, text, logo, sussy), Tomboy the plain one. |
| 29 | TP kill | Utility | Pin.Reta | Pin.Reta's charge bar, auto look, auto triggerbot and glow, with Tomboy's height offset. | Pin.Reta has the neon glow, the charge bar, the auto look and the auto triggerbot together with a bind; Tomboy has the same set without the glow size. |
| 30 | Freecam | Utility | Pin.Reta | Pin.Reta's distance readout and vis check, with Tomboy's speed slider. | Pin.Reta adds the distance readout and the vis check against the real character, backtrack only has a speed. |
| 31 | Position spoofer | Utility | backtrack.tech | backtrack's per axis offsets, kept separate from the rotation spoofer. | Only backtrack reports a position that differs from the real one on every axis. |
| 32 | Rotation spoofer | Utility | backtrack.tech | backtrack's spin roll, spin pitch and spin yaw with their speeds, plus its own roll, pitch and yaw offsets. | Only backtrack can spin the reported rotation on roll, pitch and yaw, each with a speed and a bind. |

32 features in this tier.

## Tier 2 — strong and complete

Real, working features that lift the session but do not decide it on their own.

| # | Feature | Domain | Best of the three | Why |
| --: | --- | --- | --- | --- |
| 1 | Manipulation (corner shot) | Aim | Pin.Reta and Tomboy Hook | Both place the shot on the corner of the hitbox with a distance slider; backtrack does not have it at all. |
| 2 | FOV gating and FOV circle | Aim | Tomboy Hook | Tomboy draws the circle with an outline, a glow intensity and its own colour; backtrack adds a spin and a two colour gradient, Pin.Reta the plain circle. |
| 3 | Hit chance | Aim | backtrack.tech | Only backtrack lets you set the chance that a shot is actually taken. |
| 4 | Dead and distance check | Aim | backtrack.tech | Only backtrack refuses dead targets and caps the engagement distance. |
| 5 | Target AI and helicopter | Aim | backtrack.tech | All three can aim at NPCs; only backtrack also binds the helicopter separately. |
| 6 | Aim assist | Aim | backtrack.tech | Only backtrack has a real aim assist with a method dropdown and a smoothing slider. |
| 7 | Bullet tracer | Aim | backtrack.tech | backtrack draws a real curve with texture, speed, randomisation, close and far distance, segment count, width, lifetime and two colours; the other two are straight lines with a style and a lifetime. |
| 8 | Snapline | Aim | backtrack.tech | Only backtrack draws a line from the mouse to the target, with an outline, a thickness and a gradient that fades from the mouse to the target. |
| 9 | Item finder | Aim | Pin.Reta | Pin.Reta highlights the wanted item with a glow and a movable finder box; Tomboy has the same idea with fewer knobs. |
| 10 | No gun bob | Gun mods | all three | Present everywhere; backtrack also removes the sway. |
| 11 | Remove muzzle effects | Gun mods | backtrack.tech | Only backtrack strips the muzzle effect from the weapon; the other two remove the screen flash only. |
| 12 | Remove obstructions | Gun mods | backtrack.tech | Only backtrack hides the geometry that covers the weapon. |
| 13 | Unlock firemodes | Gun mods | all three | Present everywhere. |
| 14 | Double tap | Gun mods | backtrack.tech | Only backtrack can fire two rounds with one trigger pull. |
| 15 | Resolve desync | Desync | Pin.Reta and Tomboy Hook | Both undo the desync for the local player; backtrack replaces it with dedicated resolvers. |
| 16 | Custom position offset | Desync | Pin.Reta and Tomboy Hook | Both push the reported position away from the real one by a radius. |
| 17 | Floor clip | Desync | Pin.Reta and Tomboy Hook | Both push the reported position through the floor by a depth. |
| 18 | Underground resolver | Desync | Pin.Reta and Tomboy Hook | Both resolve the target under the map with a depth; backtrack adds a timeout and a method instead. |
| 19 | Server desync resolver | Desync | backtrack.tech | Only backtrack resolves the desync the server itself applied. |
| 20 | Stream sync / stream async | Desync | backtrack.tech | Only backtrack can pull every player position in one go instead of waiting for the stream. |
| 21 | Sky peek | Desync | backtrack.tech | Only backtrack can peek from a height above the map, with a timeout and a method. |
| 22 | TP peek | Desync | backtrack.tech | Only backtrack teleports to a peek position with a timeout and a method. |
| 23 | Name label | ESP | Pin.Reta | Pin.Reta separates the real name and the display name and gives both their own transparency and outline; the other two have a single name. |
| 24 | Distance label | ESP | all three | Present everywhere; backtrack and Tomboy also let the font be picked. |
| 25 | Weapon label and icon | ESP | backtrack.tech | backtrack draws the weapon icon with an image colour, a size and a sampling mode; the other two only write the weapon name. |
| 26 | Skeleton ESP | ESP | all three | Present everywhere with a transparency or a colour. |
| 27 | Kill / death ratio label | ESP | backtrack.tech | Only backtrack shows the KD ratio next to the player. |
| 28 | Invisible marker | ESP | backtrack.tech | Only backtrack marks a player that is invisible. |
| 29 | Desyncing marker | ESP | backtrack.tech | Only backtrack marks a player that is desyncing, with a threshold. |
| 30 | Visible marker | ESP | backtrack.tech | Only backtrack marks a player whose root part is visible. |
| 31 | Corpse ESP | ESP | all three | Present everywhere with name, distance and an outline. |
| 32 | Object ESP (exits, vehicles, dropped items, helicopter) | ESP | backtrack.tech | Only backtrack draws exits, vehicles, dropped items and the MI24V helicopter, each with an icon, a distance, a font and an outline colour. |
| 33 | Time of day | World | all three | All three move the clock; backtrack calls it an override and also has a brightness override. |
| 34 | Ambient override | World | backtrack.tech | backtrack can override the ambient and the outdoor ambient separately with two colours; the other two only switch the ambient on. |
| 35 | Fog override | World | backtrack.tech | backtrack overrides the fog with a density, an offset and its own colour and decay; the other two only remove the fog. |
| 36 | Remove grass | World | all three | Present everywhere. |
| 37 | Remove foliage and leaves | World | backtrack.tech | backtrack removes foliage and trees separately; Pin.Reta and Tomboy only remove the leaves. |
| 38 | Remove shadows | World | Pin.Reta and Tomboy Hook | Both switch the shadows off; backtrack does not have that switch. |
| 39 | Brightness override | World | backtrack.tech | Only backtrack overrides the brightness of the scene. |
| 40 | Glare override | World | backtrack.tech | Only backtrack overrides the glare effect. |
| 41 | Haze override | World | backtrack.tech | Only backtrack overrides the haze. |
| 42 | Bloom override | World | backtrack.tech | Only backtrack overrides the bloom and can retune its intensity, size and threshold. |
| 43 | Terrain colours | World | backtrack.tech | Only backtrack can recolour the terrain itself, grass, ground, leafy grass, rock and sand each with its own switch and colour; the other two can only hide the grass. |
| 44 | Bunny hop | Movement | all three | Present everywhere; Pin.Reta also exposes the jump power. |
| 45 | Third person | Movement | all three | Present everywhere with a distance slider. |
| 46 | Walk on water | Movement | all three | Present everywhere as Jesus or run on water. |
| 47 | Long jump | Movement | backtrack.tech | Only backtrack adds a forward force, an upward force and a cooldown. |
| 48 | Jump hack | Movement | backtrack.tech | Only backtrack can set the jump height on its own. |
| 49 | Gravity and slope angle | Movement | backtrack.tech | Only backtrack can change the gravity and the maximum slope the character can walk up. |
| 50 | Pickup aura | Movement | backtrack.tech | Only backtrack pulls the items in with a scan interval and a range. |
| 51 | Zoom | View | Pin.Reta and Tomboy Hook | Both zoom the camera with a size slider and a bind; backtrack does not have it. |
| 52 | Aspect ratio | View | backtrack.tech | Only backtrack can stretch the picture vertically or horizontally. |
| 53 | Screen effect removal | View | backtrack.tech | backtrack can strip the flashbang and the parallax by name; the other two only remove the screen effects as a whole. |
| 54 | Viewmodel offset | View | all three | Present everywhere with an X, Y and Z offset. |
| 55 | Self chams | View | backtrack.tech | Only backtrack can make the local player invisible and chams the own model. |
| 56 | Look indicator | View | backtrack.tech | Only backtrack shows where the camera is pointing with a threshold and its own colours. |
| 57 | Hit and kill effect | View | Pin.Reta and Tomboy Hook | Both throw a burst of stars on a hit with an amount slider. |
| 58 | Hit logs | HUD | Pin.Reta and Tomboy Hook | Both write a scrolling log of the hits with a font, a size and a position. |
| 59 | Hitmarker | HUD | backtrack.tech | backtrack can pick the hitmarker image, outline it and time its life. |
| 60 | Hit VFX | HUD | backtrack.tech | Only backtrack spawns particles on a hit with a rate, a lifetime and a colour. |
| 61 | Custom hit and gun sounds | HUD | Tomboy Hook | Tomboy can replace the head, body, kill and shoot sounds and has a test button for each; Pin.Reta has the same sounds without the test buttons; backtrack has the sounds but no test buttons either. |
| 62 | Report, join, leave, flare and supply notifications | HUD | backtrack.tech | Only backtrack listens to the game events and tells you about reports, joins, leaves, flare calls and supply drops, with sound, flashing and a duration. |
| 63 | Session data and client data spoofing | HUD | backtrack.tech | Only backtrack can show a separate session panel and hide or fake the client info the game reads. |
| 64 | Sort inventory and vault | Items | backtrack.tech | Only backtrack can sort the inventory and the vault by category and value. |
| 65 | Mod and cheater detector | Utility | Pin.Reta and Tomboy Hook | Both flag the moderators and then the players that look like cheaters; backtrack does not have it. |
| 66 | Force render all players | Utility | Pin.Reta and Tomboy Hook | Both force the game to render every player, Pin.Reta up to three thousand at once. |
| 67 | Play animation | Utility | backtrack.tech | Only backtrack can play any animation by id, at a time position and a speed. |
| 68 | Custom pitch | Utility | backtrack.tech | Only backtrack can send a pitch that differs from the real one. |
| 69 | Trash talk | Utility | backtrack.tech | Only backtrack can say a line in the chat, with a type dropdown. |

69 features in this tier.

## Tier 3 — situational

Niche or cosmetic extras that are cheap to add once the tier above exists.

| # | Feature | Domain | Best of the three | Why |
| --: | --- | --- | --- | --- |
| 1 | Randomize hit part | Aim | Pin.Reta and Tomboy Hook | Both offer it; it only makes sense next to the hit part dropdown. |
| 2 | Lift enemy hitboxes | Aim | Pin.Reta | Only Pin.Reta raises the target hitboxes, with a height slider and its own bind. |
| 3 | Instant equip | Aim | all three | All three fast forward the equip animation; it is a small quality of life feature. |
| 4 | Crosshair target status | Aim | Pin.Reta and Tomboy Hook | Both write the target state onto the crosshair; Pin.Reta also lets the panel be sized and offset. |
| 5 | Instant lean | Gun mods | backtrack.tech | Only backtrack skips the lean animation. |
| 6 | Remove sprinting animation | Gun mods | backtrack.tech | Only backtrack drops the sprint animation while the weapon is up. |
| 7 | Rapid knife | Gun mods | backtrack.tech | Only backtrack speeds the knife swing, with a swing rate slider. |
| 8 | Instant Mosin (R7) | Gun mods | Tomboy Hook | Only Tomboy removes the bolt delay of the R7 Mosin. |
| 9 | Sit on resolve | Desync | backtrack.tech | Only backtrack can sit down while a resolver is running. |
| 10 | High KD marker | ESP | Pin.Reta | Only Pin.Reta highlights a player whose kill death ratio is above five. |
| 11 | Other ESP preview | ESP | backtrack.tech | Only backtrack can preview a second ESP pass on the bots. |
| 12 | Remove clouds | World | Tomboy Hook | Only Tomboy clears the clouds. |
| 13 | Custom skybox | World | Tomboy Hook | Only Tomboy can swap the skybox. |
| 14 | Extreme potato mode | World | Tomboy Hook | Only Tomboy can strip the scene down to the bare minimum. |
| 15 | Show extractions and cars | World | Tomboy Hook | Only Tomboy marks the extraction points and the cars on the map. |
| 16 | No drowning | Movement | backtrack.tech | Only backtrack keeps the character alive under water. |
| 17 | No water physics | Movement | backtrack.tech | Only backtrack drops the water physics entirely. |
| 18 | Multi use | Movement | backtrack.tech | Only backtrack can use an item several times in a row. |
| 19 | Remove mines | Movement | Tomboy Hook | Only Tomboy removes the landmines from the map. |
| 20 | Whiz volume override | View | backtrack.tech | Only backtrack can silence the whiz effect. |
| 21 | Visualise pitch | View | backtrack.tech | Only backtrack draws the pitch angle of the camera. |
| 22 | Bullet impact effect | HUD | backtrack.tech | Only backtrack draws an impact effect with a material and a lifetime. |
| 23 | Unlock all skins | Items | Pin.Reta and Tomboy Hook | Both unlock every skin on the client. |
| 24 | Traders | Items | backtrack.tech | Only backtrack can teleport to a trader and unlock the locked ones. |
| 25 | Reset character | Utility | backtrack.tech | Only backtrack can restart the character without leaving. |
| 26 | Explode landmines | Utility | backtrack.tech | Only backtrack can detonate every landmine on the map, with a detonation mode. |
| 27 | Spawn UAZ | Utility | backtrack.tech | Only backtrack can spawn a UAZ helicopter with a chosen spawn type. |

27 features in this tier.

## Scoreboard

| | backtrack.tech | Pin.Reta | Tomboy Hook |
| --- | ---: | ---: | ---: |
| Gameplay controls | 450 | 183 | 186 |
| Canonical features it takes part in | 99 | 65 | 68 |
| Features it leads outright | 70 | 8 | 15 |
| Features it leads together with another | 21 | 35 | 35 |

backtrack.tech is the widest script: it owns the most features outright. Tomboy Hook has the sharpest aim, the deepest chams and the packet level fire control. Pin.Reta is the best of the three at the things that sit next to the player: the inventory, the target panel and the freecam.

## Merged build sheet (tier 1, in the order they would pay off)

| # | Feature | Donors | Merged version | OverTonight |
| --: | --- | --- | --- | --- |
| 1 | Silent aim | backtrack.tech, Pin.Reta, Tomboy Hook | Tomboy's bullet hook, plus Pin.Reta's resolve desync and hitbox lift and backtrack's target filters and hitchance, all behind one toggle. | silent aim, hit part, random hit part, fov check and 8 more |
| 2 | Hit part selection | backtrack.tech, Pin.Reta, Tomboy Hook | Tomboy's 19 part dropdown as the base, backtrack's hitbox list as the fallback and Pin.Reta's randomise on top. | hit part, random hit part |
| 3 | Auto shoot / triggerbot | backtrack.tech, Pin.Reta, Tomboy Hook | Tomboy's auto shoot packet and triggerbot, backtrack's delay and scan rate and Pin.Reta's shoot-on-manipulated. | auto shoot, auto shoot delay, shoot on corner shot |
| 4 | Packet prediction, hitscan and shoot speed | Tomboy Hook | Tomboy's packet prediction, hitscan, through-wall hitscan and shoot speed multiplier, gated by backtrack's hitchance. | packet prediction, hitscan, shoot speed |
| 5 | Wallbang / wall check | backtrack.tech, Pin.Reta, Tomboy Hook | Tomboy's wallbang plus its own through-wall hitscan switch, with backtrack's wall check as the safety filter. | wall check, wallbang |
| 6 | Target filters and sorting | backtrack.tech | backtrack's friendlies, enemies, priority and sorting filters, extended with Tomboy's AI and helicopter targets, each with its own bind. | target friendlies, prioritise enemies, target sorting |
| 7 | Instant / force hit | backtrack.tech, Pin.Reta, Tomboy Hook | Tomboy's instant hit that goes through the normal bullet path, with backtrack's force hit as the fallback when the shot is blocked. | instant hit |
| 8 | Target indicator and target line | backtrack.tech, Pin.Reta, Tomboy Hook | Pin.Reta's movable info panel and target line, with backtrack's animated easing on top. | target indicator, target line, indicator colour |
| 9 | No recoil | backtrack.tech, Pin.Reta, Tomboy Hook | Identical in all three; take the least invasive hook of the three. | no recoil |
| 10 | No spread | backtrack.tech, Pin.Reta, Tomboy Hook | Identical in all three; keep the same hook shape as the recoil one. | no spread |
| 11 | Instant aim | backtrack.tech, Pin.Reta, Tomboy Hook | Identical in all three; combine with the instant bullet so the shot leaves on the same frame. | instant aim |
| 12 | Instant bullet | backtrack.tech | backtrack's instant bullet together with Tomboy's instant aim, so aim and travel resolve in one frame. | instant bullet |
| 13 | Rapid fire | backtrack.tech, Pin.Reta, Tomboy Hook | All three have it; keep Tomboy's delay slider and backtrack's fire rate slider as the same control. | rapid fire, shots per second |
| 14 | Anti aim | Pin.Reta, Tomboy Hook | Tomboy's mode list and pitch tilt with Pin.Reta's yaw offset, plus backtrack's yaw and pitch pair. | anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 15 | Fake lag / desync | Pin.Reta, Tomboy Hook | Identical in all three; keep the interval slider and give it the bind the other three scripts use. | fake lag, lag interval |
| 16 | Visualise server position | backtrack.tech, Pin.Reta, Tomboy Hook | backtrack's ghost with glow, material, colour, third person only, tween and animation, with Pin.Reta and Tomboy's transparency slider as the simple mode. | server position, ghost glow, ghost transparency |
| 17 | Underground resolver (depth, timeout, method) | backtrack.tech | backtrack's depth, timeout and method with Pin.Reta's hold to use bind. | underground resolver, resolver depth, resolver timeout |
| 18 | Player ESP master, distance and range | backtrack.tech, Pin.Reta, Tomboy Hook | backtrack's render distance, bounding type, dynamic padding, static size, measurement unit, font case and update rate, plus Pin.Reta's font dropdown. | player esp, render distance, font |
| 19 | Box ESP | backtrack.tech, Pin.Reta, Tomboy Hook | backtrack's gradient box with outline and glow, with Pin.Reta's three transparency sliders on top. | box, box outline, box fill, box colour |
| 20 | Health bar | backtrack.tech, Pin.Reta, Tomboy Hook | backtrack's three colour gradient, background, health flag, damaged only, gradient layers, thickness and animation, plus Tomboy's glow size. | health bar, bar thickness, health colour |
| 21 | Chams | backtrack.tech, Pin.Reta, Tomboy Hook | Tomboy's eight styles with intensity and saturation, plus backtrack's glow and highlight chams types. | chams, chams style, chams colour, chams intensity and 1 more |
| 22 | Fly hack | backtrack.tech, Pin.Reta, Tomboy Hook | backtrack's horizontal, vertical and multiplier speeds with a bind, using Pin.Reta's naming for the vertical slider. | fly hack, fly speed, fly vertical speed, fly multiplier |
| 23 | Speed hack | backtrack.tech, Pin.Reta, Tomboy Hook | Identical in all three; keep it and give it the bind the other scripts use. | speed hack, speed |
| 24 | No fall damage | backtrack.tech, Pin.Reta, Tomboy Hook | Identical in all three; keep it and give it the bind the other scripts use. | no fall damage |
| 25 | FOV override | backtrack.tech, Pin.Reta, Tomboy Hook | Identical in all three; keep the size slider and add the third person distance from the same place. | fov override, fov value |
| 26 | Viewmodel override | backtrack.tech, Pin.Reta, Tomboy Hook | backtrack's clothing strip, highlight with fill and outline, weapon and arm override, plus Pin.Reta's remove arms and Tomboy's arm and gun chams. | viewmodel override, weapon colour, highlight weapon |
| 27 | Crosshair | backtrack.tech, Pin.Reta, Tomboy Hook | backtrack's position, rotation, spin, resize and animated length and gap, with Pin.Reta's dot, rainbow, text and logo styles. | crosshair, crosshair style, crosshair size, crosshair thickness and 1 more |
| 28 | TP kill | Pin.Reta, Tomboy Hook | Pin.Reta's charge bar, auto look, auto triggerbot and glow, with Tomboy's height offset. | tp kill, tp kill charge, tp kill auto look |
| 29 | Freecam | Pin.Reta, Tomboy Hook | Pin.Reta's distance readout and vis check, with Tomboy's speed slider. | freecam, freecam speed |
| 30 | Position spoofer | backtrack.tech | backtrack's per axis offsets, kept separate from the rotation spoofer. | position spoofer, offset x, offset y, offset z |
| 31 | Rotation spoofer | backtrack.tech | backtrack's spin roll, spin pitch and spin yaw with their speeds, plus its own roll, pitch and yaw offsets. | rotation spoofer, roll, pitch, yaw and 2 more |

## What the gameplay layer of OverTonight reuses

The gameplay tab of OverTonight does not build its own interface, it reuses the parts that already existed.

| OverTonight control | What the gameplay layer uses it for |
| --- | --- |
| Combat › keybinds › **toggle menu** keybind (`ovx_bind_menu`) | the pattern every Lucky gameplay bind would follow |
| Combat › keybinds › **open keybind editor** button | rebinds the new gameplay rows in place |
| Config › interface › **floating keybind list** toggle | lists the new binds next to the menu |
| Config › profiles › profile buttons and **autosave** | saves the new gameplay settings per profile |
| Config › theming › **menu accent** colourpicker | the accent the chams, ESP and world colours would match |
| Config › interface › **notification time**, **notification sounds** | the hit, kill and report notifications would go through it |
| Config › quick actions › **unload everything** | has to tear the new listeners down as well |
| Misc › tools › **toggle status bar** button | the status chip would carry the new session data |

The rows themselves are built by `src/ovx/gameplay.lua` and the behaviour lives in `src/ovx/gameplay_features.lua`. Every row carries the canonical feature it implements, so the table above and the menu cannot drift apart.

## Coverage

* `bt`: 0 controls left over
* `pin`: 0 controls left over
* `tb`: 0 controls left over
