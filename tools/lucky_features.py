#!/usr/bin/env python3
"""Canonical, merged feature taxonomy for the three uploaded Lucky artifacts.

The uploaded artifacts expose the same gameplay ideas three times, each with a
different depth and a different set of options.  This module folds them into
one list of canonical features, says which artifact does that feature best,
and writes `docs/lucky-feature-shortlist.md`.

Only gameplay features are listed.  Menu chrome (theme, accent, watermark,
profiles, keybind lists, sidebar, cursor, notifications preferences, search,
undo/redo, copy buttons) is excluded on purpose.

Every gameplay control of every artifact must be claimed by exactly one
canonical feature; the generator fails if anything is left over.
"""

import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)

import extract_uploaded  # noqa: E402

NO_COMPARISON = "- No Comparison"

ARTIFACTS = [
    ("bt", "backtrack.tech v1.7c", "backtrack", "/tmp/arena-coding-uploads/backtrack_v1.7c.txt", {"Settings"}),
    ("pin", "Pin.Reta", "pin_reta", "/tmp/arena-coding-uploads/pin.reta.txt", {"CONFIG"}),
    ("tb", "Tomboy Hook", "tomboy", "/tmp/arena-coding-uploads/tomboy_hook_2.txt", {"Settings"}),
]

# UI tabs that are dropped before the comparison starts.
UI_TABS = {
    "bt": {"Settings"},
    "pin": {"CONFIG"},
    "tb": {"Settings"},
}

CONTROL_KINDS = {"toggle", "slider", "dropdown", "button", "textbox", "colorpicker", "label"}

# --------------------------------------------------------------------------
# Canonical features.  `keys` lists the controls each artifact uses for the
# feature.  A key is the flag when the artifact gives one, otherwise
# "<section>|<name>".  A trailing "*" claims every remaining control of that
# section.
# --------------------------------------------------------------------------

FEATURES = [
    # ---------------------------------------------------------------- AIM
    {
        "id": "aim.silent",
        "domain": "Aim",
        "name": "Silent aim",
        "tier": 1,
        "best": "Tomboy Hook",
        "why": "Tomboy hooks the bullet creation itself, so the shot lands where the target already is; the other two only steer the camera and then fight the server.",
        "merged": "Tomboy's bullet hook, plus Pin.Reta's resolve desync and hitbox lift and backtrack's target filters and hitchance, all behind one toggle.",
        "keys": {
            "bt": ["silent_aim", "silent_aim_bind"],
            "pin": ["silentaim_enabled"],
            "tb": ["sa_enabled"],
        },
    },
    {
        "id": "aim.part",
        "domain": "Aim",
        "name": "Hit part selection",
        "tier": 1,
        "best": "Tomboy Hook",
        "why": "Tomboy lists 19 real hitboxes (Head, FaceHitBox, HeadTopHitbox, UpperTorso, LowerTorso, every limb), Pin.Reta offers one dropdown, backtrack a plain hitbox list.",
        "merged": "Tomboy's 19 part dropdown as the base, backtrack's hitbox list as the fallback and Pin.Reta's randomise on top.",
        "keys": {
            "bt": ["hitboxes"],
            "pin": ["silentaim_hitreg"],
            "tb": ["sa_hitreg"],
        },
    },
    {
        "id": "aim.random_part",
        "domain": "Aim",
        "name": "Randomize hit part",
        "tier": 3,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both offer it; it only makes sense next to the hit part dropdown.",
        "keys": {
            "pin": ["silentaim_random_part"],
            "tb": ["sa_random_part"],
        },
    },
    {
        "id": "aim.force_hit",
        "domain": "Aim",
        "name": "Instant / force hit",
        "tier": 1,
        "best": "Tomboy Hook",
        "why": "Tomboy sends the hit through the same bullet path as a real shot; backtrack forces the damage event instead, which is louder.",
        "merged": "Tomboy's instant hit that goes through the normal bullet path, with backtrack's force hit as the fallback when the shot is blocked.",
        "keys": {
            "bt": ["force_hit", "force_hit_bind"],
            "pin": ["silentaim_instant"],
            "tb": ["sa_instant"],
        },
    },
    {
        "id": "aim.wallbang",
        "domain": "Aim",
        "name": "Wallbang / wall check",
        "tier": 1,
        "best": "Tomboy Hook",
        "why": "Tomboy has both a wallbang and a separate through-wall hitscan switch, backtrack only has a wall check, Pin.Reta only a wallbang.",
        "merged": "Tomboy's wallbang plus its own through-wall hitscan switch, with backtrack's wall check as the safety filter.",
        "keys": {
            "bt": ["wall_check", "wall_check_bind"],
            "pin": ["silentaim_wallbang"],
            "tb": ["sa_wallbang", "packetthruscan_tog"],
        },
    },
    {
        "id": "aim.manipulation",
        "domain": "Aim",
        "name": "Manipulation (corner shot)",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both place the shot on the corner of the hitbox with a distance slider; backtrack does not have it at all.",
        "keys": {
            "pin": ["silentaim_corner", "silentaim_corner_dist"],
            "tb": ["sa_corner", "sa_corner_dist"],
        },
    },
    {
        "id": "aim.lift",
        "domain": "Aim",
        "name": "Lift enemy hitboxes",
        "tier": 3,
        "best": "Pin.Reta",
        "why": "Only Pin.Reta raises the target hitboxes, with a height slider and its own bind.",
        "keys": {
            "pin": ["silentaim_lifthitbox", "silentaim_lifthitbox_height", "lifthitboxes_bind"],
        },
    },
    {
        "id": "aim.fov",
        "domain": "Aim",
        "name": "FOV gating and FOV circle",
        "tier": 2,
        "best": "Tomboy Hook",
        "why": "Tomboy draws the circle with an outline, a glow intensity and its own colour; backtrack adds a spin and a two colour gradient, Pin.Reta the plain circle.",
        "keys": {
            "bt": ["use_fov", "use_fov_bind", "fov_radius", "fov_enabled", "fov_outline", "fov_fill", "fov_glow", "fov_spin", "fov_thickness", "fov_spin_speed", "fov_outline_color", "fov_fill_gradient_left", "fov_fill_gradient_right", "fov_fill_glow_gradient_left", "fov_fill_glow_gradient_right", "fov_gradient_left", "fov_gradient_right"],
            "pin": ["silentaim_fov", "silentaim_fov_show", "silentaim_fov_outline", "silentaim_fov_size", "silentaim_fov_glow_intensity"],
            "tb": ["sa_fov", "sa_fov_show", "sa_fov_outline", "sa_fov_size", "sa_fov_glow", "sa_fov_color"],
        },
    },
    {
        "id": "aim.hitchance",
        "domain": "Aim",
        "name": "Hit chance",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack lets you set the chance that a shot is actually taken.",
        "keys": {"bt": ["hit_chance"]},
    },
    {
        "id": "aim.checks",
        "domain": "Aim",
        "name": "Dead and distance check",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack refuses dead targets and caps the engagement distance.",
        "keys": {
            "bt": ["dead_check", "dead_check_bind", "distance_check", "distance_check_bind", "distance_check_value"],
        },
    },
    {
        "id": "aim.targets",
        "domain": "Aim",
        "name": "Target filters and sorting",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "Only backtrack can target friendlies, prioritise enemies, sort targets and be limited to players, each with its own bind.",
        "merged": "backtrack's friendlies, enemies, priority and sorting filters, extended with Tomboy's AI and helicopter targets, each with its own bind.",
        "keys": {
            "bt": ["target_friends", "target_friends_bind", "prioritize_enemies", "prioritize_enemies_bind", "target_sorting", "target_players", "target_players_bind"],
        },
    },
    {
        "id": "aim.target_special",
        "domain": "Aim",
        "name": "Target AI and helicopter",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "All three can aim at NPCs; only backtrack also binds the helicopter separately.",
        "keys": {
            "bt": ["target_ai", "target_ai_bind", "target_heli", "target_heli_bind"],
            "pin": ["silentaim_npcaim", "silentaim_heliaim"],
            "tb": ["sa_npcaim", "sa_heliaim"],
        },
    },
    {
        "id": "aim.assist",
        "domain": "Aim",
        "name": "Aim assist",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack has a real aim assist with a method dropdown and a smoothing slider.",
        "keys": {
            "bt": ["aim_assist", "aim_assist_method", "aim_assist_bind", "aim_assist_smoothing"],
        },
    },
    {
        "id": "aim.autoshoot",
        "domain": "Aim",
        "name": "Auto shoot / triggerbot",
        "tier": 1,
        "best": "Tomboy Hook",
        "why": "Tomboy fires the shot itself and can be told to shoot only manipulated targets; backtrack drives a mouse-like auto shoot with delay and scan rate; Pin.Reta only has a triggerbot.",
        "merged": "Tomboy's auto shoot packet and triggerbot, backtrack's delay and scan rate and Pin.Reta's shoot-on-manipulated.",
        "keys": {
            "bt": ["auto_shoot", "auto_shoot_bind", "auto_shoot_delay", "auto_shoot_rate"],
            "pin": ["triggerbot_enabled", "triggerbot_bind", "triggerbot_manip"],
            "tb": ["triggerbot_on", "triggerbot_manip", "autoshoot_packet"],
        },
    },
    {
        "id": "aim.packet",
        "domain": "Aim",
        "name": "Packet prediction, hitscan and shoot speed",
        "tier": 1,
        "best": "Tomboy Hook",
        "why": "Only Tomboy predicts the target position on the packet level, can turn a shot into a hitscan and scales the shoot speed, which is the difference between a hit and a miss on a moving target.",
        "merged": "Tomboy's packet prediction, hitscan, through-wall hitscan and shoot speed multiplier, gated by backtrack's hitchance.",
        "keys": {
            "tb": ["packetpred_tog", "packetscan_tog", "shootspeed_slider"],
        },
    },
    {
        "id": "aim.instant_equip",
        "domain": "Aim",
        "name": "Instant equip",
        "tier": 3,
        "best": "all three",
        "why": "All three fast forward the equip animation; it is a small quality of life feature.",
        "keys": {
            "bt": ["instant_equip"],
            "pin": ["instant_equip"],
            "tb": ["instant_equip"],
        },
    },
    {
        "id": "aim.indicator",
        "domain": "Aim",
        "name": "Target indicator and target line",
        "tier": 1,
        "best": "Pin.Reta",
        "why": "Pin.Reta draws a movable info panel with its own transparency and a target line; backtrack animates the indicator, Tomboy only marks the target on the crosshair.",
        "merged": "Pin.Reta's movable info panel and target line, with backtrack's animated easing on top.",
        "keys": {
            "bt": ["target_indicator", "animate_indicator", "indicator_time", "indicator_style", "indicator_direction", "indicator_high", "indicator_low", "indicator_delay"],
            "pin": ["silentaim_indicator", "tipanel_transparency", "tipanel_x", "tipanel_y", "silentaim_targetline"],
            "tb": ["sa_crosshairstat"],
        },
    },
    {
        "id": "aim.crosshair_status",
        "domain": "Aim",
        "name": "Crosshair target status",
        "tier": 3,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both write the target state onto the crosshair; Pin.Reta also lets the panel be sized and offset.",
        "keys": {
            "pin": ["silentaim_crosshairstat", "silentaim_status_width", "silentaim_status_height", "silentaim_status_offset"],
            "tb": ["sa_crosshairstat"],
        },
    },
    {
        "id": "aim.tracer",
        "domain": "Aim",
        "name": "Bullet tracer",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "backtrack draws a real curve with texture, speed, randomisation, close and far distance, segment count, width, lifetime and two colours; the other two are straight lines with a style and a lifetime.",
        "keys": {
            "bt": ["enable_bullet_tracers", "bullet_tracer_texture", "bullet_tracer_texture_speed", "randomize_curve", "curve_1", "curve_2", "curve_segments", "bullet_tracer_width", "bullet_tracer_lifetime", "bullet_tracer_color_1", "bullet_tracer_color_2"],
            "pin": ["silentaim_tracer", "silentaim_tracer_style", "tracer_thickness", "tracer_lifetime"],
            "tb": ["sa_tracer", "sa_tracer_style", "sa_tracer_thick", "sa_tracer_life", "sa_tracer_color", "sa_tracer_color2#1", "sa_tracer_color2#2"],
        },
    },
    {
        "id": "aim.snapline",
        "domain": "Aim",
        "name": "Snapline",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack draws a line from the mouse to the target, with an outline, a thickness and a gradient that fades from the mouse to the target.",
        "keys": {
            "bt": ["snapline_enabled", "snapline_outline", "snapline_outline_color", "snapline_thickness", "snapline_gradient_mouse", "snapline_gradient_target"],
        },
    },
    {
        "id": "aim.inventory_viewer",
        "domain": "Aim",
        "name": "Inventory viewer",
        "tier": 1,
        "best": "Pin.Reta",
        "why": "Pin.Reta shows the full inventory, the item value, the corpse inventory, lets it be dragged, scales the icons and can colour every part; backtrack renders it inside the aim column, Tomboy only shows the icons.",
        "merged": "Pin.Reta's full, value and corpse inventory with custom colours, plus backtrack's per-section colour and refresh delay.",
        "keys": {
            "bt": ["inventory_viewer", "inventory_viewer_bind", "inventory_viewer_sections", "section_title_color#1", "section_title_color#2", "inventory_viewer_delay", "attachment_color", "stack_color", "item_name_color", "amount_color"],
            "pin": ["inventoryviewer", "inventoryviewer_full", "inventoryviewer_value", "inventoryviewer_corpse", "inventoryviewer_drag", "inventoryviewer_x", "inventoryviewer_y", "inventoryviewer_scale", "inventoryviewer_spacing", "inventoryviewer_d", "inv_custom_colors", "inv_glow_intensity"],
            "tb": ["inv_on", "inv_full", "inv_value", "inv_corpse", "inv_drag", "inv_scale"],
        },
    },
    {
        "id": "aim.item_finder",
        "domain": "Aim",
        "name": "Item finder",
        "tier": 2,
        "best": "Pin.Reta",
        "why": "Pin.Reta highlights the wanted item with a glow and a movable finder box; Tomboy has the same idea with fewer knobs.",
        "keys": {
            "pin": ["inv_item_finder", "inv_finder_enabled", "inv_finder_glow_size", "inv_finder_x", "inv_finder_y"],
            "tb": ["inv_finder_item", "inv_finder_on", "inv_finder_glow", "inv_finder_x", "inv_finder_y", "inv_finder_col"],
        },
    },
    # ---------------------------------------------------------------- GUN
    {
        "id": "gun.recoil",
        "domain": "Gun mods",
        "name": "No recoil",
        "tier": 1,
        "best": "all three",
        "why": "Present everywhere and identical in effect.",
        "merged": "Identical in all three; take the least invasive hook of the three.",
        "keys": {
            "bt": ["no_recoil"],
            "pin": ["gunmods_norecoil"],
            "tb": ["gm_norecoil"],
        },
    },
    {
        "id": "gun.spread",
        "domain": "Gun mods",
        "name": "No spread",
        "tier": 1,
        "best": "all three",
        "why": "Present everywhere and identical in effect.",
        "merged": "Identical in all three; keep the same hook shape as the recoil one.",
        "keys": {
            "bt": ["remove_spread"],
            "pin": ["gunmods_nospread"],
            "tb": ["gm_nospread"],
        },
    },
    {
        "id": "gun.bob",
        "domain": "Gun mods",
        "name": "No gun bob",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere; backtrack also removes the sway.",
        "keys": {
            "bt": ["no_bobbing", "no_sway"],
            "pin": ["gunmods_nobob"],
            "tb": ["gm_nobob"],
        },
    },
    {
        "id": "gun.instant_aim",
        "domain": "Gun mods",
        "name": "Instant aim",
        "tier": 1,
        "best": "all three",
        "why": "Present everywhere.",
        "merged": "Identical in all three; combine with the instant bullet so the shot leaves on the same frame.",
        "keys": {
            "bt": ["instant_aim"],
            "pin": ["gunmods_instantaim"],
            "tb": ["gm_instantaim"],
        },
    },
    {
        "id": "gun.instant_bullet",
        "domain": "Gun mods",
        "name": "Instant bullet",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "Only backtrack removes the travel time of the bullet itself.",
        "merged": "backtrack's instant bullet together with Tomboy's instant aim, so aim and travel resolve in one frame.",
        "keys": {"bt": ["instant_bullet"]},
    },
    {
        "id": "gun.instant_lean",
        "domain": "Gun mods",
        "name": "Instant lean",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack skips the lean animation.",
        "keys": {"bt": ["instant_lean"]},
    },
    {
        "id": "gun.muzzle",
        "domain": "Gun mods",
        "name": "Remove muzzle effects",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack strips the muzzle effect from the weapon; the other two remove the screen flash only.",
        "keys": {
            "bt": ["remove_muzzle_effects"],
            "pin": ["custommuzzleflash", "nomuzzleflash"],
            "tb": ["ov_nomuzzle"],
        },
    },
    {
        "id": "gun.obstructions",
        "domain": "Gun mods",
        "name": "Remove obstructions",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack hides the geometry that covers the weapon.",
        "keys": {"bt": ["remove_obstructions"]},
    },
    {
        "id": "gun.sprint_anim",
        "domain": "Gun mods",
        "name": "Remove sprinting animation",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack drops the sprint animation while the weapon is up.",
        "keys": {"bt": ["remove_sprinting_animation"]},
    },
    {
        "id": "gun.firemodes",
        "domain": "Gun mods",
        "name": "Unlock firemodes",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere.",
        "keys": {
            "bt": ["unlock_firemodes"],
            "pin": ["gunmods_unlockfiremodes"],
            "tb": ["gm_forceauto"],
        },
    },
    {
        "id": "gun.rapid_fire",
        "domain": "Gun mods",
        "name": "Rapid fire",
        "tier": 1,
        "best": "all three",
        "why": "Present everywhere with a delay or fire rate slider.",
        "merged": "All three have it; keep Tomboy's delay slider and backtrack's fire rate slider as the same control.",
        "keys": {
            "bt": ["rapid_fire", "fire_rate"],
            "pin": ["gunmods_rapidfire", "gunmods_rapidfire_delay"],
            "tb": ["gm_rapidfire", "gm_rapidfire_delay"],
        },
    },
    {
        "id": "gun.rapid_knife",
        "domain": "Gun mods",
        "name": "Rapid knife",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack speeds the knife swing, with a swing rate slider.",
        "keys": {"bt": ["rapid_knife", "swing_rate"]},
    },
    {
        "id": "gun.double_tap",
        "domain": "Gun mods",
        "name": "Double tap",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can fire two rounds with one trigger pull.",
        "keys": {"bt": ["double_tap", "double_tap_bind"]},
    },
    {
        "id": "gun.instant_mosin",
        "domain": "Gun mods",
        "name": "Instant Mosin (R7)",
        "tier": 3,
        "best": "Tomboy Hook",
        "why": "Only Tomboy removes the bolt delay of the R7 Mosin.",
        "keys": {"tb": ["gm_rapidr7"]},
    },
    # ---------------------------------------------------------------- DESYNC
    {
        "id": "desync.anti_aim",
        "domain": "Desync",
        "name": "Anti aim",
        "tier": 1,
        "best": "all three",
        "why": "All three ship a mode dropdown with yaw and pitch control; the modes are the same set.",
        "merged": "Tomboy's mode list and pitch tilt with Pin.Reta's yaw offset, plus backtrack's yaw and pitch pair.",
        "keys": {
            "bt": ["aa_enabled", "aa_mode", "aa_yaw", "aa_pitch"],
            "pin": ["aa_enabled", "aa_mode", "aa_yaw_offset", "aa_pitch_value"],
            "tb": ["aa_enabled", "aa_mode", "aa_yaw", "aa_pitch"],
        },
    },
    {
        "id": "desync.fake_lag",
        "domain": "Desync",
        "name": "Fake lag / desync",
        "tier": 1,
        "best": "all three",
        "why": "All three hide the real position by stalling the packets, with an interval.",
        "merged": "Identical in all three; keep the interval slider and give it the bind the other three scripts use.",
        "keys": {
            "bt": ["fakelag_on", "fakelag_int", "fakelag_bind"],
            "pin": ["fake_lag_enabled", "fake_lag_interval", "fake_lag_bind"],
            "tb": ["fakelag_on", "fakelag_int"],
        },
    },
    {
        "id": "desync.resolve",
        "domain": "Desync",
        "name": "Resolve desync",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both undo the desync for the local player; backtrack replaces it with dedicated resolvers.",
        "keys": {
            "pin": ["resolve_desync", "resolve_desync_bind"],
            "tb": ["resolve_desync_tog"],
        },
    },
    {
        "id": "desync.server_pos",
        "domain": "Desync",
        "name": "Visualise server position",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "backtrack renders a ghost of where the server thinks you are, with glow, material, colour, a third person only mode, tweening and animation; the other two only fade a box in and out.",
        "merged": "backtrack's ghost with glow, material, colour, third person only, tween and animation, with Pin.Reta and Tomboy's transparency slider as the simple mode.",
        "keys": {
            "bt": ["server_position_visualizer", "server_position_visualizer_material", "server_position_visualizer_color", "server_position_glow_intensity", "server_position_third_person_only", "server_position_tween", "server_position_animation"],
            "pin": ["visualize_server_pos", "visualize_transparency"],
            "tb": ["vis_server_pos", "vis_server_trans", "vis_server_color"],
        },
    },
    {
        "id": "desync.custom_offset",
        "domain": "Desync",
        "name": "Custom position offset",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both push the reported position away from the real one by a radius.",
        "keys": {
            "pin": ["aa_custom_offset", "aa_custom_offset_radius"],
            "tb": ["aa_cust_offset", "aa_cust_rad"],
        },
    },
    {
        "id": "desync.floor_clip",
        "domain": "Desync",
        "name": "Floor clip",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both push the reported position through the floor by a depth.",
        "keys": {
            "pin": ["aa_floor_clip", "aa_floor_clip_depth"],
            "tb": ["aa_floor_clip", "aa_floor_depth"],
        },
    },
    {
        "id": "desync.ug_resolver",
        "domain": "Desync",
        "name": "Underground resolver",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both resolve the target under the map with a depth; backtrack adds a timeout and a method instead.",
        "keys": {
            "pin": ["ug_resolver", "ug_resolver_depth"],
            "tb": ["ug_resolver_tog", "ug_resolver_d"],
        },
    },
    {
        "id": "desync.server_resolver",
        "domain": "Desync",
        "name": "Server desync resolver",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack resolves the desync the server itself applied.",
        "keys": {"bt": ["server_desync_resolver", "server_desync_resolver_bind"]},
    },
    {
        "id": "desync.stream_sync",
        "domain": "Desync",
        "name": "Stream sync / stream async",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can pull every player position in one go instead of waiting for the stream.",
        "keys": {"bt": ["stream_sync", "stream_sync_bind"]},
    },
    {
        "id": "desync.sit",
        "domain": "Desync",
        "name": "Sit on resolve",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack can sit down while a resolver is running.",
        "keys": {"bt": ["sit", "sit_bind"]},
    },
    {
        "id": "desync.underground",
        "domain": "Desync",
        "name": "Underground resolver (depth, timeout, method)",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "Only backtrack lets the resolver time out and pick between a classic and a CFrame method.",
        "merged": "backtrack's depth, timeout and method with Pin.Reta's hold to use bind.",
        "keys": {
            "bt": ["underground_resolver", "underground_resolver_bind", "underground_resolver_method", "underground_resolver_depth", "underground_resolver_timeout"],
        },
    },
    {
        "id": "desync.sky_peek",
        "domain": "Desync",
        "name": "Sky peek",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can peek from a height above the map, with a timeout and a method.",
        "keys": {
            "bt": ["sky_peek", "sky_peek_bind", "sky_peek_method", "sky_peek_depth", "sky_peek_timeout"],
        },
    },
    {
        "id": "desync.tp_peek",
        "domain": "Desync",
        "name": "TP peek",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack teleports to a peek position with a timeout and a method.",
        "keys": {
            "bt": ["tp_peek", "tp_peek_bind", "tp_peek_method", "tp_peek_height", "tp_peek_timeout"],
        },
    },
    # ---------------------------------------------------------------- ESP
    {
        "id": "esp.master",
        "domain": "ESP",
        "name": "Player ESP master, distance and range",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "backtrack has a render distance, a bounding type, a dynamic padding, a static size, a measurement unit, a font case, an update rate and a test button; the others only have a switch and an infinite range toggle.",
        "merged": "backtrack's render distance, bounding type, dynamic padding, static size, measurement unit, font case and update rate, plus Pin.Reta's font dropdown.",
        "keys": {
            "bt": ["Players|ESP|@0-1", "Players|Options|@0-8"],
            "pin": ["espswitch", "espinfinite", "espfont", "espfontsize"],
            "tb": ["esp_on", "esp_infinite", "esp_font", "esp_fontsize", "ov_forcerender"],
        },
    },
    {
        "id": "esp.box",
        "domain": "ESP",
        "name": "Box ESP",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "backtrack draws a gradient filled box with an outline and a glow, the other two have a plain box with an optional fill.",
        "merged": "backtrack's gradient box with outline and glow, with Pin.Reta's three transparency sliders on top.",
        "keys": {
            "bt": ["Players|ESP|@2-15"],
            "pin": ["espbox", "espboxfill", "espoutlinebox", "espoutlineboxvis", "espboxtransparency", "espoutlineboxtransparency", "espboxfilltransparency"],
            "tb": ["esp_box", "esp_boxfill", "esp_boxcol", "esp_boxfillcol"],
        },
    },
    {
        "id": "esp.name",
        "domain": "ESP",
        "name": "Name label",
        "tier": 2,
        "best": "Pin.Reta",
        "why": "Pin.Reta separates the real name and the display name and gives both their own transparency and outline; the other two have a single name.",
        "keys": {
            "bt": ["Players|ESP|@44-48"],
            "pin": ["esprealname", "esprealnametransparency", "esprealnameoutline", "esprealnameoutlinevis", "espdisplayname", "espdisplaynametransparency", "espdisplaynameoutline", "espdisplaynameoutlinevis"],
            "tb": ["esp_name", "esp_namecol"],
        },
    },
    {
        "id": "esp.health",
        "domain": "ESP",
        "name": "Health bar",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "backtrack has a three colour gradient, a background, a separate health flag with a position and a damaged only mode, gradient layers, thickness and an animation; the others have a bar with a thickness and a glow.",
        "merged": "backtrack's three colour gradient, background, health flag, damaged only, gradient layers, thickness and animation, plus Tomboy's glow size.",
        "keys": {
            "bt": ["Players|ESP|@16-43", "Players|ESP|@80"],
            "pin": ["esphealth", "esphealththickness", "esphealthglowsize"],
            "tb": ["esp_health", "esp_hthick", "esp_hglowsize", "esp_htop#1", "esp_hbottom#1", "esp_htop#2", "esp_hbottom#2"],
        },
    },
    {
        "id": "esp.distance",
        "domain": "ESP",
        "name": "Distance label",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere; backtrack and Tomboy also let the font be picked.",
        "keys": {
            "bt": ["Players|ESP|@49-53"],
            "pin": ["espdistance", "espdistancetransparency", "espdistanceoutline", "espdistanceoutlinevis"],
            "tb": ["esp_dist", "esp_dist_outline", "esp_distcol", "esp_dist_outcol"],
        },
    },
    {
        "id": "esp.weapon",
        "domain": "ESP",
        "name": "Weapon label and icon",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "backtrack draws the weapon icon with an image colour, a size and a sampling mode; the other two only write the weapon name.",
        "keys": {
            "bt": ["Players|ESP|@54-62"],
            "pin": ["espweapon", "espweapontransparency", "espweaponoutline", "espweaponoutlinevis"],
            "tb": ["esp_weapon", "esp_wpcol"],
        },
    },
    {
        "id": "esp.skeleton",
        "domain": "ESP",
        "name": "Skeleton ESP",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere with a transparency or a colour.",
        "keys": {
            "bt": ["Players|ESP|@63-66"],
            "pin": ["espskeleton", "espskeletontransparency"],
            "tb": ["esp_skeleton", "esp_skelcol"],
        },
    },
    {
        "id": "esp.kd",
        "domain": "ESP",
        "name": "Kill / death ratio label",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack shows the KD ratio next to the player.",
        "keys": {"bt": ["Players|ESP|@63-66"]},
    },
    {
        "id": "esp.invisible",
        "domain": "ESP",
        "name": "Invisible marker",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack marks a player that is invisible.",
        "keys": {"bt": ["Players|ESP|@67-70"]},
    },
    {
        "id": "esp.desyncing",
        "domain": "ESP",
        "name": "Desyncing marker",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack marks a player that is desyncing, with a threshold.",
        "keys": {"bt": ["Players|ESP|@71-75"]},
    },
    {
        "id": "esp.visible",
        "domain": "ESP",
        "name": "Visible marker",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack marks a player whose root part is visible.",
        "keys": {"bt": ["Players|ESP|@76-79"]},
    },
    {
        "id": "esp.chams",
        "domain": "ESP",
        "name": "Chams",
        "tier": 1,
        "best": "Tomboy Hook",
        "why": "Tomboy has eight chams styles (rainbow, pulse, visible split, health colour, outline pulse, strobe, team colour) plus intensity and saturation; backtrack has glow and highlight types, Pin.Reta a material and a visible check.",
        "merged": "Tomboy's eight styles with intensity and saturation, plus backtrack's glow and highlight chams types.",
        "keys": {
            "bt": ["Players|ESP|@81-90"],
            "pin": ["espchams", "espchamsvisibleonly", "espchamstransparency", "espchams_material"],
            "tb": ["esp_chams", "esp_chams_outline", "esp_chams_vis", "esp_chams_mat", "esp_chams_rainbow", "esp_chams_pulse", "esp_chams_split", "esp_chams_health", "esp_chams_outpulse", "esp_chams_strobe", "esp_chams_team", "esp_chams_intensity", "esp_chams_sat", "esp_chamscol", "esp_chamsoutcol", "esp_chams_occ_col"],
        },
    },
    {
        "id": "esp.corpse",
        "domain": "ESP",
        "name": "Corpse ESP",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere with name, distance and an outline.",
        "keys": {
            "bt": ["corpse_enabled", "corpse_outline", "corpse_outline_color", "body_icon", "body_icon_color", "body_distance", "highlight_local_corpse", "self_corpse_color", "self_corpse_icon_color", "corpse_font", "body_color"],
            "pin": ["corpseespswitch", "corpseespname", "corpseespdist", "corpseespoutline"],
            "tb": ["cesp_on", "cesp_name", "cesp_dist", "cesp_outline", "cesp_col", "cesp_outcol"],
        },
    },
    {
        "id": "esp.high_kd",
        "domain": "ESP",
        "name": "High KD marker",
        "tier": 3,
        "best": "Pin.Reta",
        "why": "Only Pin.Reta highlights a player whose kill death ratio is above five.",
        "keys": {"pin": ["esp_high_kd_marker"]},
    },
    {
        "id": "esp.objects",
        "domain": "ESP",
        "name": "Object ESP (exits, vehicles, dropped items, helicopter)",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack draws exits, vehicles, dropped items and the MI24V helicopter, each with an icon, a distance, a font and an outline colour.",
        "keys": {
            "bt": ["exit_enabled", "exit_outline", "exit_outline_color", "exit_icon", "exit_icon_color", "exit_distance", "exit_font", "exit_color",
                   "vehicle_enabled", "vehicle_outline", "vehicle_outline_color", "vehicle_icon", "vehicle_icon_color", "vehicle_distance", "vehicle_font", "vehicle_color",
                   "item_enabled", "item_outline", "item_outline_color", "item_icon", "item_icon_color", "item_distance", "item_font", "item_color",
                   "heli_enabled", "heli_outline", "heli_outline_color", "heli_icon", "heli_icon_color", "heli_distance", "heli_font", "heli_color"],
        },
    },
    {
        "id": "esp.others",
        "domain": "ESP",
        "name": "Other ESP preview",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack can preview a second ESP pass on the bots.",
        "keys": {"bt": ["other_esp_enabled", "other_esp_enabled_bind", "other_render_distance"]},
    },
    # ---------------------------------------------------------------- WORLD
    {
        "id": "world.time",
        "domain": "World",
        "name": "Time of day",
        "tier": 2,
        "best": "all three",
        "why": "All three move the clock; backtrack calls it an override and also has a brightness override.",
        "keys": {
            "bt": ["override_clock_time", "clock_time"],
            "pin": ["enabletimechanger", "timechanger"],
            "tb": ["w_timeon", "w_time"],
        },
    },
    {
        "id": "world.ambient",
        "domain": "World",
        "name": "Ambient override",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "backtrack can override the ambient and the outdoor ambient separately with two colours; the other two only switch the ambient on.",
        "keys": {
            "bt": ["override_ambient", "ambient_color", "outdoor_ambient_color"],
            "pin": ["ambientswitch"],
            "tb": ["w_ambient", "w_ambcol1"],
        },
    },
    {
        "id": "world.fog",
        "domain": "World",
        "name": "Fog override",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "backtrack overrides the fog with a density, an offset and its own colour and decay; the other two only remove the fog.",
        "keys": {
            "bt": ["override_fog", "override_fog_colors", "atmosphere_color", "atmosphere_decay", "atmosphere_density", "atmosphere_offset"],
            "pin": ["fogswitch"],
            "tb": ["w_nofog"],
        },
    },
    {
        "id": "world.grass",
        "domain": "World",
        "name": "Remove grass",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere.",
        "keys": {
            "bt": ["remove_grass"],
            "pin": ["grassswitch"],
            "tb": ["w_nograss"],
        },
    },
    {
        "id": "world.foliage",
        "domain": "World",
        "name": "Remove foliage and leaves",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "backtrack removes foliage and trees separately; Pin.Reta and Tomboy only remove the leaves.",
        "keys": {
            "bt": ["remove_foliage", "remove_trees"],
            "pin": [],
            "tb": ["w_noleafs"],
        },
    },
    {
        "id": "world.clouds",
        "domain": "World",
        "name": "Remove clouds",
        "tier": 3,
        "best": "Tomboy Hook",
        "why": "Only Tomboy clears the clouds.",
        "keys": {"tb": ["w_noclouds"]},
    },
    {
        "id": "world.shadows",
        "domain": "World",
        "name": "Remove shadows",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both switch the shadows off; backtrack does not have that switch.",
        "keys": {
            "pin": ["shadowswitch"],
            "tb": ["w_noshadow"],
        },
    },
    {
        "id": "world.skybox",
        "domain": "World",
        "name": "Custom skybox",
        "tier": 3,
        "best": "Tomboy Hook",
        "why": "Only Tomboy can swap the skybox.",
        "keys": {"tb": ["w_skybox"]},
    },
    {
        "id": "world.potato",
        "domain": "World",
        "name": "Extreme potato mode",
        "tier": 3,
        "best": "Tomboy Hook",
        "why": "Only Tomboy can strip the scene down to the bare minimum.",
        "keys": {"tb": ["ov_potato"]},
    },
    {
        "id": "world.brightness",
        "domain": "World",
        "name": "Brightness override",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack overrides the brightness of the scene.",
        "keys": {"bt": ["override_brightness", "brightness_value"]},
    },
    {
        "id": "world.glare",
        "domain": "World",
        "name": "Glare override",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack overrides the glare effect.",
        "keys": {"bt": ["override_glare", "glare"]},
    },
    {
        "id": "world.haze",
        "domain": "World",
        "name": "Haze override",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack overrides the haze.",
        "keys": {"bt": ["override_haze", "haze"]},
    },
    {
        "id": "world.bloom",
        "domain": "World",
        "name": "Bloom override",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack overrides the bloom and can retune its intensity, size and threshold.",
        "keys": {
            "bt": ["override_bloom", "bloom_intensity", "bloom_size", "bloom_threshold"],
        },
    },
    {
        "id": "world.terrain",
        "domain": "World",
        "name": "Terrain colours",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can recolour the terrain itself, grass, ground, leafy grass, rock and sand each with its own switch and colour; the other two can only hide the grass.",
        "keys": {
            "bt": ["Visuals|World|", "Visuals||"],
        },
    },
    {
        "id": "world.objects",
        "domain": "World",
        "name": "Show extractions and cars",
        "tier": 3,
        "best": "Tomboy Hook",
        "why": "Only Tomboy marks the extraction points and the cars on the map.",
        "keys": {"tb": ["w_extractions", "w_caresp"]},
    },
    # ---------------------------------------------------------------- MOVE
    {
        "id": "move.fly",
        "domain": "Movement",
        "name": "Fly hack",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "backtrack separates horizontal speed, vertical speed and a speed multiplier and has its own bind; the others only have a speed and a vertical speed.",
        "merged": "backtrack's horizontal, vertical and multiplier speeds with a bind, using Pin.Reta's naming for the vertical slider.",
        "keys": {
            "bt": ["flyhack", "flyhack_bind", "flyhack_horizontal_speed", "flyhack_vertical_speed", "flyhack_multiplier"],
            "pin": ["flyhack_enabled", "flyhack_speed", "flyhack_y_speed", "flyhack_bind"],
            "tb": ["fly_on", "fly_speed", "fly_yspeed"],
        },
    },
    {
        "id": "move.speed",
        "domain": "Movement",
        "name": "Speed hack",
        "tier": 1,
        "best": "all three",
        "why": "Present everywhere with a speed slider and a bind.",
        "merged": "Identical in all three; keep it and give it the bind the other scripts use.",
        "keys": {
            "bt": ["speed_hack", "speed_hack_bind", "speed_hack_value"],
            "pin": ["speedhack_enabled", "speedhack_speed"],
            "tb": ["mv_speed", "mv_speedval"],
        },
    },
    {
        "id": "move.bunnyhop",
        "domain": "Movement",
        "name": "Bunny hop",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere; Pin.Reta also exposes the jump power.",
        "keys": {
            "bt": ["remove_jump_cooldown", "remove_jump_cooldown_bind"],
            "pin": ["bunnyhop_enabled", "bunnyhop_power", "bunnyhop_key"],
            "tb": [],
        },
    },
    {
        "id": "move.third_person",
        "domain": "Movement",
        "name": "Third person",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere with a distance slider.",
        "keys": {
            "bt": ["third_person", "third_person_bind", "third_person_distance"],
            "pin": ["thirdperson_enabled", "thirdperson_distance", "thirdperson_bind"],
            "tb": ["mv_thirdperson", "mv_tpdist"],
        },
    },
    {
        "id": "move.no_fall",
        "domain": "Movement",
        "name": "No fall damage",
        "tier": 1,
        "best": "all three",
        "why": "Present everywhere.",
        "merged": "Identical in all three; keep it and give it the bind the other scripts use.",
        "keys": {
            "bt": ["remove_fall_damage", "remove_fall_damage_bind"],
            "pin": ["no_fall"],
            "tb": ["mv_nofall"],
        },
    },
    {
        "id": "move.jesus",
        "domain": "Movement",
        "name": "Walk on water",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere as Jesus or run on water.",
        "keys": {
            "bt": ["jesus", "jesus_bind"],
            "pin": ["jesus_walk_water"],
            "tb": ["mv_water"],
        },
    },
    {
        "id": "move.long_jump",
        "domain": "Movement",
        "name": "Long jump",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack adds a forward force, an upward force and a cooldown.",
        "keys": {
            "bt": ["long_jump", "long_jump_bind", "forward_force_value", "upward_force_value", "long_jump_cooldown"],
        },
    },
    {
        "id": "move.jumphack",
        "domain": "Movement",
        "name": "Jump hack",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can set the jump height on its own.",
        "keys": {"bt": ["jump_hack", "jump_hack_bind", "jump_hack_value"]},
    },
    {
        "id": "move.gravity",
        "domain": "Movement",
        "name": "Gravity and slope angle",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can change the gravity and the maximum slope the character can walk up.",
        "keys": {
            "bt": ["gravity", "gravity_bind", "max_slope_angle", "gravity_value", "max_slope_angle_value"],
        },
    },
    {
        "id": "move.no_drown",
        "domain": "Movement",
        "name": "No drowning",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack keeps the character alive under water.",
        "keys": {"bt": ["remove_drowning", "remove_drowning_bind"]},
    },
    {
        "id": "move.no_water_physics",
        "domain": "Movement",
        "name": "No water physics",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack drops the water physics entirely.",
        "keys": {"bt": ["remove_water_physics", "remove_water_physics_bind"]},
    },
    {
        "id": "move.multi_use",
        "domain": "Movement",
        "name": "Multi use",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack can use an item several times in a row.",
        "keys": {"bt": ["multi_use", "multi_use_bind", "multi_use_times"]},
    },
    {
        "id": "move.pickup_aura",
        "domain": "Movement",
        "name": "Pickup aura",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack pulls the items in with a scan interval and a range.",
        "keys": {
            "bt": ["pickup_aura", "pickup_aura_bind", "pickup_aura_interval", "pickup_aura_range"],
        },
    },
    {
        "id": "move.mines",
        "domain": "Movement",
        "name": "Remove mines",
        "tier": 3,
        "best": "Tomboy Hook",
        "why": "Only Tomboy removes the landmines from the map.",
        "keys": {"tb": ["mv_removemines"]},
    },
    # ---------------------------------------------------------------- VIEW
    {
        "id": "view.fov",
        "domain": "View",
        "name": "FOV override",
        "tier": 1,
        "best": "all three",
        "why": "Present everywhere with a size slider.",
        "merged": "Identical in all three; keep the size slider and add the third person distance from the same place.",
        "keys": {
            "bt": ["override_fov", "fov_value"],
            "pin": ["fov_enabled", "fov_size"],
            "tb": ["ov_fov", "ov_fovsize"],
        },
    },
    {
        "id": "view.zoom",
        "domain": "View",
        "name": "Zoom",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both zoom the camera with a size slider and a bind; backtrack does not have it.",
        "keys": {
            "pin": ["zoom_enabled", "zoom_size", "zoom_bind"],
            "tb": ["ov_zoom", "ov_zoomsize"],
        },
    },
    {
        "id": "view.aspect",
        "domain": "View",
        "name": "Aspect ratio",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can stretch the picture vertically or horizontally.",
        "keys": {"bt": ["aspect_ratio", "ratio_vertical", "ratio_horizontal"]},
    },
    {
        "id": "view.screen_removals",
        "domain": "View",
        "name": "Screen effect removal",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "backtrack can strip the flashbang and the parallax by name; the other two only remove the screen effects as a whole.",
        "keys": {
            "bt": ["screen_removals", "remove_elements"],
            "pin": ["noscreenfx"],
            "tb": ["ov_noscreenfx"],
        },
    },
    {
        "id": "view.whiz",
        "domain": "View",
        "name": "Whiz volume override",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack can silence the whiz effect.",
        "keys": {"bt": ["override_whiz", "whiz_volume"]},
    },
    {
        "id": "view.viewmodel_offset",
        "domain": "View",
        "name": "Viewmodel offset",
        "tier": 2,
        "best": "all three",
        "why": "Present everywhere with an X, Y and Z offset.",
        "keys": {
            "bt": ["viewmodel_offset", "viewmodel_x", "viewmodel_y", "viewmodel_z"],
            "pin": ["viewmodel_x", "viewmodel_y", "viewmodel_z"],
            "tb": ["vm_x", "vm_y", "vm_z"],
        },
    },
    {
        "id": "view.viewmodel",
        "domain": "View",
        "name": "Viewmodel override",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "backtrack can strip the clothing, apply a highlight with its own fill and outline, replace the weapon and the arms with a material, and tint both; the other two only tint the arms and the gun.",
        "merged": "backtrack's clothing strip, highlight with fill and outline, weapon and arm override, plus Pin.Reta's remove arms and Tomboy's arm and gun chams.",
        "keys": {
            "bt": ["viewmodel_override", "viewmodel_remove_clothes", "viewmodel_highlight", "viewmodel_highlight_fill", "viewmodel_highlight_outline", "viewmodel_fill_mult", "viewmodel_outline_mult", "viewmodel_weapon", "viewmodel_weapon_material", "viewmodel_weapon_color", "viewmodel_arms", "viewmodel_arms_material", "viewmodel_arms_color"],
            "pin": ["ac", "acm", "gm", "gcm", "noarms"],
            "tb": ["vm_armchams", "vm_armmat", "vm_gunchams", "vm_gunmat", "vm_armcol", "vm_guncol"],
        },
    },
    {
        "id": "view.self_chams",
        "domain": "View",
        "name": "Self chams",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can make the local player invisible and chams the own model.",
        "keys": {
            "bt": ["self_chams", "self_chams_material", "self_remove_clothing", "self_chams_color"],
        },
    },
    {
        "id": "view.crosshair",
        "domain": "View",
        "name": "Crosshair",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "backtrack has position, rotation, a spin with a speed, a resize, an animated length and gap, a two colour gradient and an outline; Pin.Reta has the most styles (dot, rainbow, text, logo, sussy), Tomboy the plain one.",
        "merged": "backtrack's position, rotation, spin, resize and animated length and gap, with Pin.Reta's dot, rainbow, text and logo styles.",
        "keys": {
            "bt": ["crosshair", "crosshair_outline", "crosshair_outline_color", "crosshair_position", "crosshair_color_outer", "crosshair_color_inner", "crosshair_gap", "crosshair_length", "crosshair_width", "crosshair_rotation", "crosshair_spin", "crosshair_spin_speed", "crosshair_resize", "crosshair_animate_length", "crosshair_length_value", "crosshair_animate_gap", "crosshair_gap_value", "crosshair_animation_speed"],
            "pin": ["cursorfont", "crosshairenable", "crosshairspeed", "crosshairradius", "crosshairthickness", "crosshairgapsize", "crosshairenablegap", "crosshairenableoutline", "crosshairenableresize", "crosshairenabledot", "crosshairenablenazi", "crosshairenablefaggot", "crosshairtextLogo", "crosshairtextName", "crosshairlogooffset"],
            "tb": ["ch_on", "ch_speed", "ch_radius", "ch_thick", "ch_gap", "ch_col"],
        },
    },
    {
        "id": "view.look_indicator",
        "domain": "View",
        "name": "Look indicator",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack shows where the camera is pointing with a threshold and its own colours.",
        "keys": {"bt": ["look_indicator", "look_text_color", "look_outline_color", "look_threshold"]},
    },
    {
        "id": "view.visualize_pitch",
        "domain": "View",
        "name": "Visualise pitch",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack draws the pitch angle of the camera.",
        "keys": {"bt": ["visualize_pitch"]},
    },
    {
        "id": "view.hit_effect",
        "domain": "View",
        "name": "Hit and kill effect",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both throw a burst of stars on a hit with an amount slider.",
        "keys": {
            "pin": ["killeffect", "killeffect_amount"],
            "tb": ["killeffect", "killeffect_amount"],
        },
    },
    # ---------------------------------------------------------------- HUD
    {
        "id": "hud.hit_logs",
        "domain": "HUD",
        "name": "Hit logs",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both write a scrolling log of the hits with a font, a size and a position.",
        "keys": {
            "pin": ["hitlogs_enabled", "hitlogs_font", "hitlogs_size", "hitlogs_y"],
            "tb": ["hl_on", "hl_font", "hl_size", "hl_y", "hl_valcol", "hl_invcol#1", "hl_invcol#2"],
        },
    },
    {
        "id": "hud.hitmarker",
        "domain": "HUD",
        "name": "Hitmarker",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "backtrack can pick the hitmarker image, outline it and time its life.",
        "keys": {"bt": ["enable_hitmarkers", "hitmarker_outline", "hitmarker_outline_color", "hitmarker_image", "hitmarker_color", "hitmarker_lifetime"]},
    },
    {
        "id": "hud.bullet_impacts",
        "domain": "HUD",
        "name": "Bullet impact effect",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack draws an impact effect with a material and a lifetime.",
        "keys": {"bt": ["enable_bullet_impacts", "bullet_impact_material", "bullet_impact_color", "bullet_impact_lifetime"]},
    },
    {
        "id": "hud.hit_vfx",
        "domain": "HUD",
        "name": "Hit VFX",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack spawns particles on a hit with a rate, a lifetime and a colour.",
        "keys": {"bt": ["enable_hit_vfx", "hit_vfx_texture", "hit_vfx_color", "hit_vfx_rate", "hit_vfx_lifetime"]},
    },
    {
        "id": "hud.hitsound",
        "domain": "HUD",
        "name": "Custom hit and gun sounds",
        "tier": 2,
        "best": "Tomboy Hook",
        "why": "Tomboy can replace the head, body, kill and shoot sounds and has a test button for each; Pin.Reta has the same sounds without the test buttons; backtrack has the sounds but no test buttons either.",
        "keys": {
            "bt": ["enable_head_hitsound", "head_hitsound_type", "head_hitsound_volume", "head_hitsound_pitch", "enable_body_hitsound", "body_hitsound_type", "body_hitsound_volume", "body_hitsound_pitch", "enable_kill_sound", "killsound_type", "killsound_volume", "killsound_pitch", "enable_custom_shoot_sound", "shoot_sound_type", "shoot_sound_volume", "shoot_sound_pitch"],
            "pin": ["custom_hitsound_enable", "custom_hitsound_select", "custom_hitsound_vol", "custom_gunsound_enable", "custom_gunsound_select", "custom_gunsound_vol", "hitmarker_sounds_volume"],
            "tb": ["snd_hs_on", "snd_hs_pick", "snd_hs_vol", "snd_hs_test", "snd_gs_on", "snd_gs_pick", "snd_gs_vol", "snd_gs_test"],
        },
    },
    {
        "id": "hud.notifiers",
        "domain": "HUD",
        "name": "Report, join, leave, flare and supply notifications",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack listens to the game events and tells you about reports, joins, leaves, flare calls and supply drops, with sound, flashing and a duration.",
        "keys": {
            "bt": ["report_notify", "report_sound", "report_flashing", "report_volume", "report_notification_duration", "join_notify", "join_kd", "join_time", "join_notification_duration", "leave_notify", "leave_notification_duration", "player_notification_flashing", "flare_calls", "supply_drops", "supply_sound", "supply_volume", "notification_flashing", "notification_duration", "Visuals|Notifiers|Show Current Reports"],
        },
    },
    {
        "id": "hud.session_data",
        "domain": "HUD",
        "name": "Session data and client data spoofing",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can show a separate session panel and hide or fake the client info the game reads.",
        "keys": {
            "bt": ["session_data", "session_data_bind", "data_elements", "spoof_client_data", "client_info_elements", "client_info_removals", "hide_ui", "hide_ui_bind", "hide_elements"],
        },
    },
    # ---------------------------------------------------------------- ITEM
    {
        "id": "item.skins",
        "domain": "Items",
        "name": "Unlock all skins",
        "tier": 3,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both unlock every skin on the client.",
        "keys": {
            "pin": ["unlock_all_skins"],
            "tb": ["vm_unlockskins"],
        },
    },
    {
        "id": "item.sort",
        "domain": "Items",
        "name": "Sort inventory and vault",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can sort the inventory and the vault by category and value.",
        "keys": {"bt": ["Misc|Exploits|Sort Inventory", "Misc|Exploits|Sort Vault"]},
    },
    {
        "id": "item.traders",
        "domain": "Items",
        "name": "Traders",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack can teleport to a trader and unlock the locked ones.",
        "keys": {"bt": ["selected_traders", "Misc|Exploits|Teleport Traders", "Misc|Exploits|Unlock Traders"]},
    },
    # ---------------------------------------------------------------- UTIL
    {
        "id": "util.tp_kill",
        "domain": "Utility",
        "name": "TP kill",
        "tier": 1,
        "best": "Pin.Reta",
        "why": "Pin.Reta has the neon glow, the charge bar, the auto look and the auto triggerbot together with a bind; Tomboy has the same set without the glow size.",
        "merged": "Pin.Reta's charge bar, auto look, auto triggerbot and glow, with Tomboy's height offset.",
        "keys": {
            "pin": ["tpkill_glow_size", "tpkill_show_bar", "tpkill_autolook", "tpkill_autotbot", "tpkill_key"],
            "tb": ["tpkill_on", "tpkill_bar", "tpkill_h", "tpkill_autolook", "tpkill_autotbot"],
        },
    },
    {
        "id": "util.freecam",
        "domain": "Utility",
        "name": "Freecam",
        "tier": 1,
        "best": "Pin.Reta",
        "why": "Pin.Reta adds the distance readout and the vis check against the real character, backtrack only has a speed.",
        "merged": "Pin.Reta's distance readout and vis check, with Tomboy's speed slider.",
        "keys": {
            "pin": ["freecam_show_distance", "freecam_vis_original", "freecam_speed", "freecam_bind"],
            "tb": ["fc_on", "fc_speed"],
        },
    },
    {
        "id": "util.detector",
        "domain": "Utility",
        "name": "Mod and cheater detector",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both flag the moderators and then the players that look like cheaters; backtrack does not have it.",
        "keys": {
            "pin": ["mod_detector", "cheat_detector"],
            "tb": ["det_mod", "det_cheat"],
        },
    },
    {
        "id": "util.force_render",
        "domain": "Utility",
        "name": "Force render all players",
        "tier": 2,
        "best": "Pin.Reta and Tomboy Hook",
        "why": "Both force the game to render every player, Pin.Reta up to three thousand at once.",
        "keys": {
            "pin": ["force_render", "force_render_bind"],
            "tb": ["ov_forcerender"],
        },
    },
    {
        "id": "util.position_spoofer",
        "domain": "Utility",
        "name": "Position spoofer",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "Only backtrack reports a position that differs from the real one on every axis.",
        "merged": "backtrack's per axis offsets, kept separate from the rotation spoofer.",
        "keys": {"bt": ["position_spoofer", "position_spoofer_bind", "offset_x", "offset_y", "offset_z"]},
    },
    {
        "id": "util.rotation_spoofer",
        "domain": "Utility",
        "name": "Rotation spoofer",
        "tier": 1,
        "best": "backtrack.tech",
        "why": "Only backtrack can spin the reported rotation on roll, pitch and yaw, each with a speed and a bind.",
        "merged": "backtrack's spin roll, spin pitch and spin yaw with their speeds, plus its own roll, pitch and yaw offsets.",
        "keys": {
            "bt": ["rotation_spoofer", "rotation_spoofer_bind", "spin_roll", "spin_roll_bind", "spin_pitch", "spin_pitch_bind", "spin_yaw", "spin_yaw_bind", "spin_roll_speed", "spin_pitch_speed", "spin_yaw_speed", "rotation_roll", "rotation_pitch", "rotation_yaw"],
        },
    },
    {
        "id": "util.animation",
        "domain": "Utility",
        "name": "Play animation",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can play any animation by id, at a time position and a speed.",
        "keys": {"bt": ["play_animation", "play_animation_bind", "animation_id", "animation_time_position", "spoofer_animation_speed"]},
    },
    {
        "id": "util.pitch",
        "domain": "Utility",
        "name": "Custom pitch",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can send a pitch that differs from the real one.",
        "keys": {"bt": ["pitch", "pitch_bind", "pitch_value"]},
    },
    {
        "id": "util.trash_talk",
        "domain": "Utility",
        "name": "Trash talk",
        "tier": 2,
        "best": "backtrack.tech",
        "why": "Only backtrack can say a line in the chat, with a type dropdown.",
        "keys": {"bt": ["trash_talk", "trash_talk_bind", "trash_talk_type"]},
    },
    {
        "id": "util.reset_character",
        "domain": "Utility",
        "name": "Reset character",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack can restart the character without leaving.",
        "keys": {"bt": ["Misc|Exploits|Reset Character"]},
    },
    {
        "id": "util.landmines",
        "domain": "Utility",
        "name": "Explode landmines",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack can detonate every landmine on the map, with a detonation mode.",
        "keys": {"bt": ["detonation_mode", "Misc|Exploits|Explode Landmines"]},
    },
    {
        "id": "util.spawn_uaz",
        "domain": "Utility",
        "name": "Spawn UAZ",
        "tier": 3,
        "best": "backtrack.tech",
        "why": "Only backtrack can spawn a UAZ helicopter with a chosen spawn type.",
        "keys": {"bt": ["uaz_spawn_type", "Misc|Exploits|Spawn UAZ"]},
    },
]


def build_keys(artifact, rows):
    """Give every control of an artifact a stable key.

    A control is keyed by its flag when the artifact gives one, otherwise by
    "<tab>|<section>|<name>".  A key of the form "<tab>|<section>|@a-b" claims
    the rows a to b of that section, and "<tab>|<section>|*" claims the rest.
    """
    bases = []
    for row in rows:
        flag = (row["flag"] or "").strip()
        if flag:
            bases.append(flag)
        else:
            bases.append(
                "%s|%s|%s" % (row["tab"] or "", row["section"] or "", (row["name"] or "").strip())
            )
    counts = {}
    for base in bases:
        counts[base] = counts.get(base, 0) + 1
    keyed = []
    used = {}
    for base, row in zip(bases, rows):
        key = base
        if counts[base] > 1:
            used[base] = used.get(base, 0) + 1
            key = "%s#%d" % (base, used[base])
        keyed.append((key, row))
    return keyed


def section_index(rows):
    """Map every row of an artifact to its index inside its own section."""
    index = {}
    counters = {}
    for key, row in rows:
        scope = "%s|%s|" % (row["tab"] or "", row["section"] or "")
        position = counters.get(scope, 0)
        counters[scope] = position + 1
        index[key] = (scope, position)
    return index


def collect():
    """Return {artifact: [(key, row)]} for the gameplay controls."""
    out = {}
    for short, label, kind, path, ui in ARTIFACTS:
        rows = extract_uploaded.EXTRACTORS[kind](path)
        gameplay = []
        for row in rows:
            if row["tab"] in UI_TABS[short]:
                continue
            if row["kind"].lower() not in CONTROL_KINDS:
                continue
            gameplay.append(row)
        out[short] = build_keys(short, gameplay)
    return out


def claim(keyed, keys, positions):
    """Take the listed keys out of the pool, return the rows that were taken."""
    taken = []
    for key in keys:
        tail = key.rsplit("|", 1)[-1]
        if tail.startswith("@"):
            scope = key.rsplit("|", 1)[0] + "|"
            span = tail[1:]
            if "-" in span:
                low, high = span.split("-")
                low, high = int(low), int(high)
            else:
                low = high = int(span)
            for candidate, row in list(keyed):
                if candidate not in positions:
                    continue
                row_scope, position = positions[candidate]
                if row_scope == scope and low <= position <= high:
                    taken.append((candidate, row))
                    keyed.remove((candidate, row))
            continue
        for index, (candidate, row) in enumerate(keyed):
            if candidate == key:
                taken.append((key, row))
                keyed.pop(index)
                break
    return taken


OVERTONIGHT_SOURCE = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "src", "ovx", "gameplay.lua",
)


def feature_by_row_index():
    """Map every control of every artifact to the canonical feature it owns.

    The result is ``{short: {raw row index: feature id}}`` so a different tool
    can join the taxonomy onto its own extraction of the same uploaded files
    by position instead of by name.
    """
    out = {}
    for short, _label, kind, path, _ui in ARTIFACTS:
        rows = extract_uploaded.EXTRACTORS[kind](path)
        position_of = {id(row): number for number, row in enumerate(rows)}
        gameplay = []
        for row in rows:
            if row["tab"] in UI_TABS[short]:
                continue
            if row["kind"].lower() not in CONTROL_KINDS:
                continue
            gameplay.append(row)
        keyed = build_keys(short, gameplay)
        positions = section_index(keyed)
        pool = list(keyed)
        taken = {}
        for feature in FEATURES:
            for _key, row in claim(pool, feature["keys"].get(short, []), positions):
                taken[position_of[id(row)]] = feature["id"]
        out[short] = taken
    return out


def overtonight_rows():
    """Return {feature id: [row names]} for the gameplay rows of OverTonight.

    The rows live in src/ovx/gameplay.lua and carry the canonical feature
    they implement, so the shortlist can show what has been built.
    """
    out = {}
    if not os.path.exists(OVERTONIGHT_SOURCE):
        return out
    with open(OVERTONIGHT_SOURCE, "r", encoding="utf-8") as fh:
        source = fh.read()
    pattern = re.compile(
        r'id = "(gp_[a-z0-9_]+)", feature = "([^"]+)",.*?'
        r'kind = "(\w+)".*?'
        r'name = "([^"]+)"',
        re.S,
    )
    for row_id, features, kind, name in pattern.findall(source):
        for feature in features.split("|"):
            out.setdefault(feature, []).append((name, row_id))
    return out


def overtonight_cell(feature, built):
    """The OverTonight column: the rows that implement the feature."""
    rows = built.get(feature["id"])
    if not rows:
        return "not implemented"
    names = []
    for name, _ in rows:
        if name not in names:
            names.append(name)
    if len(names) > 4:
        return "%s and %d more" % (", ".join(names[:4]), len(names) - 4)
    return ", ".join(names)


def describe(rows, limit=6):
    """Short human summary of the controls an artifact uses."""
    if not rows:
        return "—"
    names = []
    for key, row in rows:
        name = (row["name"] or "").strip()
        if not name:
            name = "`%s`" % key
        names.append(name)
    unique = []
    for name in names:
        if name not in unique:
            unique.append(name)
    if len(unique) > limit:
        return "%s and %d more" % (", ".join(unique[:limit]), len(unique) - limit)
    return ", ".join(unique)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default=None, help="where to write the shortlist")
    args = parser.parse_args()

    keyed = collect()
    built = overtonight_rows()
    pools = {short: list(rows) for short, rows in keyed.items()}
    positions = {short: section_index(rows) for short, rows in keyed.items()}

    taken = {}
    for feature in FEATURES:
        per_artifact = {}
        for short in ("bt", "pin", "tb"):
            keys = feature["keys"].get(short, [])
            rows = claim(pools[short], keys, positions[short])
            per_artifact[short] = rows
        taken[feature["id"]] = per_artifact

    leftovers = {short: [key for key, _ in pools[short]] for short in pools}
    total = sum(len(rows) for rows in keyed.values())
    claimed = sum(len(v) for f in taken.values() for v in f.values())

    lines = []
    lines.append("# Best of the best — gameplay features across the three uploaded Lucky artifacts")
    lines.append("")
    lines.append(
        "The three uploaded artifacts (backtrack.tech v1.7c, Pin.Reta, Tomboy Hook) repeat the same "
        "gameplay ideas with different depth. This document folds them into **%d canonical gameplay "
        "features**, says which artifact does each one best, and what the merged version should look like."
        % len(FEATURES)
    )
    lines.append("")
    lines.append("Menu chrome is excluded on purpose: theme, accent, contrast, watermark, profiles, "
                 "keybind list, player list, sidebar, cursor, tooltips, notification preferences, search, "
                 "undo/redo and the copy buttons are interface, not gameplay.")
    lines.append("")
    lines.append("* Gameplay controls read from the three artifacts: **%d**" % total)
    lines.append("* Assigned to a canonical feature: **%d**" % claimed)
    lines.append("* Left over: **%d**" % (total - claimed))
    row_ids = set()
    for rows in built.values():
        for _, row_id in rows:
            row_ids.add(row_id)
    implemented = len(row_ids)
    features_built = len(built)
    lines.append(
        "* OverTonight gameplay rows: **%d** — they implement **%d** of the %d canonical features."
        % (implemented, features_built, len(FEATURES))
    )
    lines.append("")
    lines.append("| # | Canonical feature | backtrack.tech | Pin.Reta | Tomboy Hook | Best of the three | OverTonight |")
    lines.append("| --: | --- | --- | --- | --- | --- | --- |")
    number = 0
    for feature in FEATURES:
        number += 1
        per_artifact = taken[feature["id"]]
        cells = []
        for short in ("bt", "pin", "tb"):
            cells.append(describe(per_artifact[short]))
        lines.append(
            "| %d | **%s**<br><sub>%s</sub> | %s | %s | %s | %s | %s |"
            % (number, feature["name"], feature["domain"], cells[0], cells[1], cells[2],
               feature["best"] + " — " + feature["why"], overtonight_cell(feature, built))
        )
    lines.append("")

    # ------------------------------------------------------------ tiers
    for tier, title, blurb in (
        (1, "Tier 1 — best of the best",
         "The features that decide a session: the ones that hit, the ones that survive a server check and "
         "the ones that read the fight at a glance."),
        (2, "Tier 2 — strong and complete",
         "Real, working features that lift the session but do not decide it on their own."),
        (3, "Tier 3 — situational",
         "Niche or cosmetic extras that are cheap to add once the tier above exists."),
    ):
        rows = [f for f in FEATURES if f["tier"] == tier]
        lines.append("## %s" % title)
        lines.append("")
        lines.append(blurb)
        lines.append("")
        if tier == 1:
            lines.append("The **merged version** column is what the implementation should end up as.")
            lines.append("")
            lines.append("| # | Feature | Domain | Best of the three | Merged version | Why |")
            lines.append("| --: | --- | --- | --- | --- | --- |")
        else:
            lines.append("| # | Feature | Domain | Best of the three | Why |")
            lines.append("| --: | --- | --- | --- | --- |")
        number = 0
        for feature in FEATURES:
            if feature["tier"] != tier:
                continue
            number += 1
            if tier == 1:
                lines.append(
                    "| %d | %s | %s | %s | %s | %s |"
                    % (number, feature["name"], feature["domain"], feature["best"],
                       feature.get("merged", "—"), feature["why"])
                )
            else:
                lines.append(
                    "| %d | %s | %s | %s | %s |"
                    % (number, feature["name"], feature["domain"], feature["best"], feature["why"])
                )
        lines.append("")
        lines.append("%d features in this tier." % len(rows))
        lines.append("")

    # ------------------------------------------------------------ scoreboard
    names = {"bt": "backtrack.tech", "pin": "Pin.Reta", "tb": "Tomboy Hook"}
    leads = {short: 0 for short in names}
    ties = {short: 0 for short in names}
    takes = {short: 0 for short in names}
    for feature in FEATURES:
        present = [short for short in names if taken[feature["id"]][short]]
        for short in present:
            takes[short] += 1
        best = feature["best"]
        if "all three" in best:
            for short in names:
                ties[short] += 1
            continue
        holders = [short for short in names if names[short] in best]
        if len(holders) == 1:
            leads[holders[0]] += 1
        elif holders:
            for short in holders:
                ties[short] += 1
    lines.append("## Scoreboard")
    lines.append("")
    lines.append("| | backtrack.tech | Pin.Reta | Tomboy Hook |")
    lines.append("| --- | ---: | ---: | ---: |")
    lines.append("| Gameplay controls | %d | %d | %d |" % (
        len(keyed["bt"]), len(keyed["pin"]), len(keyed["tb"])))
    lines.append("| Canonical features it takes part in | %d | %d | %d |" % (
        takes["bt"], takes["pin"], takes["tb"]))
    lines.append("| Features it leads outright | %d | %d | %d |" % (
        leads["bt"], leads["pin"], leads["tb"]))
    lines.append("| Features it leads together with another | %d | %d | %d |" % (
        ties["bt"], ties["pin"], ties["tb"]))
    lines.append("")
    lines.append("backtrack.tech is the widest script: it owns the most features outright. "
                 "Tomboy Hook has the sharpest aim, the deepest chams and the packet level fire "
                 "control. Pin.Reta is the best of the three at the things that sit next to the "
                 "player: the inventory, the target panel and the freecam.")
    lines.append("")

    # ------------------------------------------------------------ build sheet
    lines.append("## Merged build sheet (tier 1, in the order they would pay off)")
    lines.append("")
    lines.append("| # | Feature | Donors | Merged version | OverTonight |")
    lines.append("| --: | --- | --- | --- | --- |")
    order = [
        "aim.silent", "aim.part", "aim.autoshoot", "aim.packet", "aim.wallbang",
        "aim.targets", "aim.force_hit", "aim.indicator", "gun.recoil", "gun.spread",
        "gun.instant_aim", "gun.instant_bullet", "gun.rapid_fire", "desync.anti_aim",
        "desync.fake_lag", "desync.server_pos", "desync.underground", "esp.master",
        "esp.box", "esp.health", "esp.chams", "move.fly", "move.speed", "move.no_fall",
        "view.fov", "view.viewmodel", "view.crosshair", "util.tp_kill", "util.freecam",
        "util.position_spoofer", "util.rotation_spoofer",
    ]
    by_id = {f["id"]: f for f in FEATURES}
    for number, fid in enumerate(order, 1):
        feature = by_id[fid]
        donors = [names[short] for short in ("bt", "pin", "tb") if taken[fid][short]]
        lines.append("| %d | %s | %s | %s | %s |" % (
            number, feature["name"], ", ".join(donors), feature.get("merged", "—"),
            overtonight_cell(feature, built)))
    lines.append("")

    # ------------------------------------------------------------ reuse
    lines.append("## What the gameplay layer of OverTonight reuses")
    lines.append("")
    lines.append("The gameplay tab of OverTonight does not build its own interface, it reuses "
                 "the parts that already existed.")
    lines.append("")
    lines.append("| OverTonight control | What the gameplay layer uses it for |")
    lines.append("| --- | --- |")
    lines.append("| Combat › keybinds › **toggle menu** keybind (`ovx_bind_menu`) | the pattern every Lucky gameplay bind would follow |")
    lines.append("| Combat › keybinds › **open keybind editor** button | rebinds the new gameplay rows in place |")
    lines.append("| Config › interface › **floating keybind list** toggle | lists the new binds next to the menu |")
    lines.append("| Config › profiles › profile buttons and **autosave** | saves the new gameplay settings per profile |")
    lines.append("| Config › theming › **menu accent** colourpicker | the accent the chams, ESP and world colours would match |")
    lines.append("| Config › interface › **notification time**, **notification sounds** | the hit, kill and report notifications would go through it |")
    lines.append("| Config › quick actions › **unload everything** | has to tear the new listeners down as well |")
    lines.append("| Misc › tools › **toggle status bar** button | the status chip would carry the new session data |")
    lines.append("")
    lines.append("The rows themselves are built by `src/ovx/gameplay.lua` and the behaviour "
                 "lives in `src/ovx/gameplay_features.lua`. Every row carries the canonical "
                 "feature it implements, so the table above and the menu cannot drift apart.")
    lines.append("")

    lines.append("## Coverage")
    lines.append("")
    for short in ("bt", "pin", "tb"):
        left = leftovers[short]
        lines.append("* `%s`: %d controls left over%s" % (
            short, len(left), (" — " + ", ".join("`%s`" % k for k in left)) if left else ""))
    lines.append("")

    out_path = args.out if args.out else os.path.join(ROOT, "docs", "lucky-feature-shortlist.md")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines))
    print("wrote %s" % out_path)
    print("features: %d, controls: %d, claimed: %d, left: %d" % (len(FEATURES), total, claimed, total - claimed))
    for short in ("bt", "pin", "tb"):
        if leftovers[short]:
            print("  %s leftovers (%d): %s" % (short, len(leftovers[short]), leftovers[short][:40]))
    return 0 if total == claimed else 1


if __name__ == "__main__":
    raise SystemExit(main())
