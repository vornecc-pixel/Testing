# The merged gameplay layer of OverTonight

This document describes the gameplay layer that was built from the three
uploaded Lucky artifacts: **backtrack.tech v1.7c**, **Pin.Reta** and
**Tomboy Hook**.

The comparison of the three scripts lives in
[`lucky-feature-shortlist.md`](lucky-feature-shortlist.md): 128 canonical
gameplay features, which artifact does each one best and what the merged
version should look like. This document is about what was actually built.

---

## What was built

| | |
| --- | --- |
| Gameplay rows in the menu | **283** |
| Canonical features implemented | **128 of 128** |
| Tier 1 features implemented | **32 of 32** |
| Tier 2 features implemented | **47 of 47** |
| Tier 3 features implemented | **49 of 49** |
| Tabs | `gameplay` (aim, gun mods, desync, esp, movement, world & view, hud, utility) |
| Module | `src/ovx/gameplay.lua` (state, adapter, menu, hooks) and `src/ovx/gameplay_features.lua` (the behaviour) |

Every stateful row of the gameplay tab is a real setting with a flag, so it is
saved and restored with the profiles like the rest of the menu; one-shot
utility actions sit in the same unified `utility` group as direct buttons.

---

## Where every feature came from

### Aim

| Feature | OverTonight rows | Donor |
| --- | --- | --- |
| Silent aim | silent aim, hit part, random hit part, fov check, fov radius, hit chance, wall check, wallbang, corner shot, corner distance, dead check, maximum distance | **Tomboy Hook** hooks the bullet creation, **backtrack.tech** brings the target filters and the hit chance |
| Instant / force hit | instant hit | **Tomboy Hook** sends the damage through the inflict remote without a bullet |
| Auto shoot / triggerbot | auto shoot, auto shoot delay, shoot on corner shot | **Tomboy Hook** fires the packet itself, **backtrack.tech** brings the delay |
| Packet prediction, hitscan, shoot speed | packet prediction, hitscan, shoot speed | **Tomboy Hook** is the only one with a packet level shot |
| Target filters and sorting | target friendlies, prioritise enemies, target sorting | **backtrack.tech** is the only one that can sort the target list |
| Target AI and helicopter | target ai, target helicopter | all three, backtrack binds the helicopter separately |
| Target indicator and target line | target indicator, target line, indicator colour | **Pin.Reta** draws the panel and the line |
| Bullet tracer | bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 | **backtrack.tech** draws a real curve, the other two straight beams |
| Snapline | snapline, snapline thickness, snapline colour, snapline colour 2 | **backtrack.tech** is the only one with a line from the mouse |
| Inventory viewer | inventory viewer | **Pin.Reta** shows the full inventory, backtrack the colours |
| Item finder | item finder, item finder glow | **Pin.Reta** |
| Lift enemy hitboxes | lift enemy hitboxes, lift height | **Pin.Reta** raises the targeted hitbox point above the shoulder |
| Aim assist | aim assist, aim assist method, aim assist smoothing, aim assist bind | **backtrack.tech** offers both Camera lerp and Mouse displacement |
| Instant equip | instant equip | **backtrack.tech** skips the viewmodel Equip track |
| Crosshair target status | crosshair target status, status bar width, status bar height, status bar offset | **Pin.Reta** draws the shot-quality bar below the crosshair |

The silent aim is the same shape as in Tomboy Hook: the aim part of the view
model is pointed at the target for the length of the bullet creation and put
back afterwards, so the camera never moves. The shot itself goes out through
the `FireProjectile` and `ProjectileInflict` remotes of the game, the way
Tomboy Hook does it.

### Gun mods

| Feature | OverTonight rows | Donor |
| --- | --- | --- |
| No recoil | no recoil | **backtrack.tech** zeroes the camera recoil springs |
| No gun bob | no gun bob | **backtrack.tech** stops the walk, sprint and jump tilt springs |
| No spread | no spread | all three |
| Instant aim | instant aim | **backtrack.tech** and **Tomboy Hook** set the aim speed of the weapon to zero |
| Instant bullet | instant bullet | **backtrack.tech** sends the damage with the time the bullet was fired |
| Rapid fire | rapid fire, shots per second | all three, the delay of Tomboy and the fire rate of backtrack in one row |
| Unlock fire modes | unlock fire modes | all three |
| Remove obstructions | remove obstructions | **backtrack.tech** |
| Double tap | double tap | **backtrack.tech** fires the bullet twice |
| Remove muzzle flash | remove muzzle flash | all three |
| Remove sprint animation | remove sprint animation | **backtrack.tech** suppresses the sprinting weapon animation state |
| Rapid knife | rapid knife, swing rate | **backtrack.tech** accelerates melee Use / UseAlt / Stab tracks |
| Instant mosin / rifle recoil | instant mosin | **Tomboy Hook** zeroes and restores each ammo type's `RecoilStrength` |

The gun mods edit the weapon settings table of the game itself. The table is
not reachable from the script tree, so it is found the way both backtrack.tech
and Tomboy Hook find it: by walking the garbage collector. The camera springs
are found the same way.

### Desync

| Feature | OverTonight rows | Donor |
| --- | --- | --- |
| Anti aim | anti aim, anti aim mode, anti aim yaw, anti aim pitch | the mode list of **Tomboy Hook**, the yaw and pitch of backtrack |
| Fake lag | fake lag, lag interval | all three |
| Resolve desync | resolve desync | **Tomboy Hook** reads the verified position of the game |
| Server position | server position, ghost glow, ghost transparency | **backtrack.tech** draws a ghost of the verified position |
| Floor clip | floor clip | all three |
| Underground resolver | underground resolver, resolver depth, resolver timeout, ug resolver, ug resolver bind, ug resolver depth | **backtrack.tech** brings the timed drop, **Tomboy Hook** brings the held depth bind |
| Sky peek & TP peek | sky peek, sky peek height, sky peek timeout, tp peek, tp peek height, tp peek timeout, sit on resolve | **backtrack.tech** |
| Server resolver & stream sync | server resolver, stream sync | **backtrack.tech** syncs verified server coordinates and streams hidden players |

### ESP

| Feature | OverTonight rows | Donor |
| --- | --- | --- |
| Player ESP master | player esp, render distance, font | **backtrack.tech** has the render distance, **Pin.Reta** the font list |
| Box ESP | box, box outline, box fill, box colour | **backtrack.tech** |
| Name, distance, weapon, kill / death ratio | name, name colour, distance, weapon, kill / death ratio | **Pin.Reta** and backtrack |
| Health bar | health bar, bar thickness, health colour | **backtrack.tech** has the three colour gradient, the others a plain bar |
| Skeleton | skeleton | all three |
| Visible and invisible markers | visible marker, invisible marker | **Pin.Reta** |
| Chams | chams, chams style, chams colour, chams intensity, chams saturation | **Tomboy Hook** has eight styles, backtrack the glow and the highlight |
| Object ESP | object esp | **Pin.Reta** and backtrack |
| Desyncing ESP | desyncing esp, desyncing threshold, desyncing colour, desyncing outline | **backtrack.tech** flags players whose verified position diverges from their character |
| Corpse ESP | corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, own corpse, own corpse colour | **backtrack.tech** |
| High-KD & surrounding ESP | high kd marker, other players marker, other esp distance | **Pin.Reta** and **Tomboy Hook** |

### World, movement, view, hud and utility

| Feature | OverTonight rows | Donor |
| --- | --- | --- |
| Fly hack | fly hack, fly speed, fly vertical speed, fly multiplier | **backtrack.tech** has the three speeds |
| Speed hack | speed hack, speed | all three |
| Bunny hop | bunny hop | all three |
| No fall damage | no fall damage | all three |
| Third person | third person, third person distance | **backtrack.tech** |
| Walk on water | walk on water | all three |
| Long jump | long jump, forward force, upward force, cooldown | **backtrack.tech** |
| Gravity | gravity, gravity value | **backtrack.tech** |
| Pickup aura | pickup aura, aura range | **backtrack.tech** |
| FOV override | fov override, fov value | all three |
| Zoom | zoom, zoom value | **backtrack.tech** |
| Viewmodel override | viewmodel override, weapon colour, highlight weapon | **backtrack.tech** replaces the weapon, **Pin.Reta** tints it |
| Self chams | self chams, self chams colour | all three |
| Viewmodel offset | viewmodel offset, offset x, offset y, offset z | **backtrack.tech** |
| Crosshair | crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour | **backtrack.tech** has the animation, **Pin.Reta** the styles |
| Time of day, brightness, fog, ambient, grass, foliage, shadows, bloom | the matching rows | **backtrack.tech** |
| Hitmarker | hitmarker, hitmarker colour, hitmarker size | all three |
| Hit logs | hit logs | **backtrack.tech** |
| Hit sound | hit sound, hit sound volume | **backtrack.tech** |
| Notifiers | notifiers | **backtrack.tech** |
| Freecam | freecam, freecam speed | **Pin.Reta** and **Tomboy Hook** |
| TP kill | tp kill, tp kill charge, tp kill auto look | **Pin.Reta** has the charge bar and the auto look |
| Position spoofer | position spoofer, offset x, offset y, offset z | **backtrack.tech** |
| Rotation spoofer | rotation spoofer, roll, pitch, yaw, spin rotation, spin speed | **backtrack.tech** |
| Force render | force render | **Pin.Reta** |
| Sort inventory | sort inventory | all three |
| Movement extras | jump hack, jump height, instant lean, no drown, remove water physics, remove landmines, multi use, multi use times | **backtrack.tech** |
| World & view extras | skybox, extreme potato mode, override glare/haze, no clouds, terrain colours, show extractions/cars, aspect ratio, custom offset, screen removals, override whiz, look indicator, pitch visualizer, bullet impacts | **backtrack.tech** and **Tomboy Hook** |
| HUD extras | hit effect, hit vfx, session data, spoof client data, hide ui | **backtrack.tech** and **Tomboy Hook** |
| Utility extras | mod detector, cheater detector, play animation, custom pitch, trash talk, unlock skins, reset character, explode landmines, spawn uaz, teleport/unlock traders | **Pin.Reta** (detectors) and **backtrack.tech** (animations, pitch, chat, skins, world actions) |

---

## How the layer is built

### The state

`src/ovx/gameplay.lua` holds one table with the value of every row. The menu
is built from the same list, so a row and its value can never drift apart.
The rows carry the canonical feature they implement:

```lua
{
    id = "gp_silent_aim", feature = "aim.silent", group = "aim", kind = "toggle",
    name = "silent aim", default = false,
    tooltip = "Hooks the bullet creation and sends the shot at the target without moving the camera.",
},
```

`tools/lucky_features.py` reads that field back and writes it into the
OverTonight column of the shortlist, so the document and the menu always
agree.

### The menu

283 rows in two columns are one long list, so the tab is organised with
compact **quick tabs**. `src/ovx/gameplay_menu.lua` builds a strip of small
buttons on top of the columns: one per group, plus an `all` button that shows
every group again. Only the group that is open stays visible, the others are
hidden, and the group that was open last is remembered with the profile.

The buttons carry the small square of the reference menus — filled while their
group is open — and every group header gets the same accent mark and the
shortcut of its group in brackets. The number keys `1` to `8` switch between
the groups while the gameplay tab is open, `0` opens every group, and the
combinations with `ctrl` or `shift` are left to the menu itself. A row that is
found through the search overlay opens its group first, so it is never hidden
behind the quick tabs.

The strip only moves the groups around. Every row keeps its flag, its tooltip
and its behaviour, and the library keeps the ownership of the controls.

### The adapter

Everything that talks to the game goes through the adapter in the same file.
It resolves the camera, the view model, the aim part, the remotes of the game
and the inventory, and it looks them up again whenever the character changes.
A feature never has to know whether the object it needs exists yet.

### The hooks

Three places in the game are hooked, and all of them are put back when the
script is unloaded:

| What | How | Donor |
| --- | --- | --- |
| The weapon settings | the `updateClient` method of the framework table, found through the garbage collector | backtrack.tech and Tomboy Hook |
| The camera springs | the `springs` table, found through the garbage collector | backtrack.tech |
| The bullet creation | the `CreateBullet` function of the bullet module | Tomboy Hook |
| The remotes | `FireProjectile` and `ProjectileInflict`, with `hookmetamethod` | backtrack.tech (instant bullet) |

### The drawing

The layer draws into one screen gui that is created when the gameplay tab is
mounted and destroyed when the script is unloaded. The frames and the labels
are pooled, so a frame does not create a single instance.

### The loop

The layer runs on `RunService.RenderStepped`. The target list and the parts
of the map are cached, because walking them every frame is the one thing that
would make the layer expensive.

---

## Complete canonical coverage

All **128** canonical features across Tier 1 (**32**), Tier 2 (**47**) and
Tier 3 (**49**) are implemented in this single unified build without donor
variants, feature selectors or comparison modes. For each canonical feature,
the strongest donor implementation was selected and adapted directly into the
OVX gameplay engine.

Every canonical entry in [`lucky-feature-shortlist.md`](lucky-feature-shortlist.md)
resolves to concrete OverTonight rows, with **0** `not implemented` gaps left.

The full control matrix in [`lucky-comparison.md`](lucky-comparison.md) is
joined against the same taxonomy, so it agrees with the shortlist by
construction. Of the **947** controls of the three artifacts, **851** point at
an OverTonight equivalent: all **819** gameplay controls across the **128**
canonical features, plus the interface controls OverTonight answers. The
remaining **96** rows are donor-specific menu chrome, which is not gameplay.

---

## Tests

The gameplay layer is covered by the headless tests:

* `tools/test/selftest.lua` mounts the gameplay tab, checks that every row is
  registered, switches the silent aim on and off, puts a second player into
  the world and checks that the target is found and that the esp draws
  something, and then switches **every** row on and drives every slider to
  its extreme and runs the layer for a few frames. A feature that raises an
  error fails the test. The quick tabs are checked as well: the groups are
  opened one at a time, the number keys switch between them, `ctrl` does
  not, and a focused row opens its own group.
* `tools/test/e2e.lua` boots the finished script and checks that the
  gameplay tab comes up with the menu and that the layer survives a frame.
* `tools/preview_test.js` checks the generated preview of the tab: every row
  is on the page, the quick tabs carry one button per group, the tab opens
  with the first group and a button opens its group.
* `tools/docsync.py` checks that the source, the taxonomy and the generated
  documents still agree: every gameplay row is read by the behaviour code,
  every row is annotated with a canonical feature that exists, the taxonomy
  has no leftover controls and both generated documents match a fresh run of
  their generator.

The mock engine in `tools/test/mock_roblox.lua` was extended for the
gameplay layer: vector arithmetic, a camera projection, a raycast, humanoid
properties, attributes, raycast parameters and sounds.

```
$ ./tools/test.sh
...
✓ 163 checks passed
...
✓ 94 checks passed
...
✓ 25 preview checks passed
...
documentation is in sync (283 gameplay rows, 128 features, 819 controls)
```

---

## Regenerating the documents

```
cd /home/user/Testing
python3 tools/lucky_features.py     # the shortlist with the OverTonight column
python3 tools/lucky_comparison.py   # the 947 row matrix of every control
python3 tools/docsync.py            # the documents still agree with the source
python3 tools/build.py              # the runnable script
```
