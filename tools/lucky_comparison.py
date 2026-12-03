#!/usr/bin/env python3
"""Build the uploaded-Lucky vs OverTonight feature matrix.

The three uploaded Lucky artifacts are parsed with `tools/extract_uploaded.py`.
Every user facing control of every artifact becomes one row.  The OverTonight
cell either describes the equivalent that already exists in this repository or
it contains exactly `- No Comparison`.

    python3 tools/lucky_comparison.py \
        --backtrack /tmp/arena-coding-uploads/backtrack_v1.7c.txt \
        --pin-reta  /tmp/arena-coding-uploads/pin.reta.txt \
        --tomboy   /tmp/arena-coding-uploads/tomboy_hook_2.txt \
        --out docs/lucky-comparison.md
"""

import argparse
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)

import extract_uploaded  # noqa: E402

NO_COMPARISON = "- No Comparison"

# The label of an artifact in the matrix and the short name in the taxonomy.
SHORT_BY_LABEL = {
    "backtrack": "bt",
    "pin_reta": "pin",
    "tomboy": "tb",
    "backtrack.tech v1.7c (project_delta)": "bt",
    "Pin.Reta development build": "pin",
    "Tomboy Hook": "tb",
}

# --------------------------------------------------------------------------
# The OverTonight side of the table.  Every entry names the control that
# already ships in src/overtonight.lua or in the OVX layer under src/ovx.
# --------------------------------------------------------------------------

OVX = {
    "accent": "Config › theming › **menu accent** colourpicker (`theme_accent`) applies one accent colour to the window, glows and highlights.",
    "status_bar": "Misc › tools › **toggle status bar** button shows or hides the 342×40 status chip (`src/ovx/statusbar.lua`).",
    "status_bar_data": "The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`).",
    "keybind_list": "Config › interface › **floating keybind list** toggle (`ovx_keybind_list`) shows the floating keybind list.",
    "player_list": "Config › interface › **player list** toggle (`ovx_player_list`) shows the floating player list.",
    "menu_key": "Combat › keybinds › **toggle menu** keybind (`ovx_bind_menu`, default `Insert`) shows or hides the whole window.",
    "hide_menu": "Misc › tools › **hide the menu** button and the `Insert` toggle-menu keybind hide the window while the status chip keeps working.",
    "palette": "Config › quick actions › **command palette** button (`K`) opens the palette with every action in the menu.",
    "search": "Config › quick actions › **search settings** button (`F`) opens the search overlay.",
    "undo": "Config › quick actions › **undo** button rewinds the last settings change.",
    "redo": "Config › quick actions › **redo** button replays the last undone settings change.",
    "restore": "Config › quick actions › **restore defaults** button resets every setting to its default.",
    "unload": "Config › quick actions › **unload everything** button (also in Misc › about) tears the whole runtime down (`OVX.unload()`).",
    "profiles": "Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`).",
    "profile_name": "Config › profiles › **profile name** textbox names the profile that the profile buttons act on.",
    "keybind_editor": "Config › keybinds › **open keybind editor** button, plus Combat › keybinds, lists every binding and rebinds it in place (`src/ovx/keybinds.lua`).",
    "cursor": "Config › interface › **custom cursor** toggle (`ovx_cursor`) replaces the system cursor with the accent dot.",
    "tooltip": "Config › interface › **tooltip delay** slider and Visuals › tips › **show tooltips** toggle control the hover tips.",
    "notification": "Config › interface › **notification time**, **notification sounds** and Visuals › tips › **show notifications** configure the corner notifications (`src/ovx/ui.lua`).",
    "sidebar": "Config › interface › **sidebar navigation** and **compact sidebar** toggles (`B` keybind) drive the navigation rail (`src/ovx/nav.lua`).",
    "side_buttons": "Config › interface › **mouse button 4** / **mouse button 5** dropdowns bind the side buttons to tab cycling or the palette.",
    "scale": "Config › theming › **ui scale** slider (`ovx_ui_scale`) scales the whole interface.",
    "reduced_motion": "Config › theming › **reduced motion** toggle (`ovx_reduced_motion`) shortens every animation.",
    "compact": "Config › theming › **compact layout** toggle (`ovx_compact`) tightens the spacing.",
    "hud": "Config › interface › **performance hud** toggle (`ovx_hud`) shows live fps, session time and status.",
    "favourites": "Visuals › favourites › the favourites list, the **favourite** and **pin** toggles on every setting (`src/ovx/tools.lua`).",
    "recent": "Misc › recently used › the recently used list (`src/ovx/tools.lua`).",
    "preview": "Misc › tools › **character preview** button opens the standalone character inspector (`src/ovx/preview3d.lua`).",
    "discord": "Misc › about › **copy the discord invite** button copies the invite to the clipboard.",
    "confirm": "The confirmation dialog that guards the destructive actions (`OVX.confirm`).",
    "copy": "Misc › about › **copy the discord invite** button is the only clipboard action in OverTonight.",
}

# --------------------------------------------------------------------------
# Rules.  Each rule is (artifact, flag, name, overtimext).  artifact "any"
# matches every artifact, the flag is matched case insensitively and the
# name is matched case insensitively after whitespace is squeezed.
# --------------------------------------------------------------------------

RULES = [
    # ---------------- theme / interface (all artifacts) ----------------
    ("any", "accent", "menu accent", OVX["accent"]),
    ("any", "", "menu accent", OVX["accent"]),
    ("any", "", "theme accent", OVX["accent"]),
    ("any", "low_contrast", "low", NO_COMPARISON),
    ("any", "high_contrast", "high", NO_COMPARISON),
    ("any", "", "contrast", NO_COMPARISON),
    ("any", "", "inline", NO_COMPARISON),
    ("any", "", "outline", NO_COMPARISON),
    ("any", "", "text color", NO_COMPARISON),
    ("any", "", "glow", NO_COMPARISON),
    ("any", "tweening_style", "tweening style", NO_COMPARISON),
    ("any", "tweening_direction", "tweening direction", NO_COMPARISON),
    ("any", "tweening_time", "tweening time", NO_COMPARISON),
    ("any", "pointer_design", "pointer design", "Config › interface › **custom cursor** toggle swaps the system cursor for the OVX accent dot; the design itself is fixed instead of being pickable."),
    ("any", "", "pointer design", "Config › interface › **custom cursor** toggle swaps the system cursor for the OVX accent dot; the design itself is fixed instead of being pickable."),
    ("any", "keybind_list", "keybind list", OVX["keybind_list"]),
    ("any", "", "keybind list", OVX["keybind_list"]),
    ("any", "", "ui bind", OVX["keybind_list"]),
    ("any", "watermark", "watermark", OVX["status_bar"]),
    ("any", "", "watermark", OVX["status_bar"]),
    ("any", "watermark_elements", "watermark elements", "Partial: " + OVX["status_bar_data"] + " The element set is fixed, there is no picker to choose it."),
    ("any", "custom_watermark", "custom watermark", NO_COMPARISON),
    ("any", "", "custom watermark text", NO_COMPARISON),
    ("any", "ui_mangement", "ui management", "Partial: the OverTonight window is resizable through the patched Vaderpaste library and the navigation rail can be dragged, but there is no single switch that turns the drag and resize behaviour on and off."),
    ("any", "aero_snap", "aero snap", NO_COMPARISON),
    ("any", "click_style", "click sound style", NO_COMPARISON),
    ("any", "click_volume", "click sound volume", NO_COMPARISON),
    ("any", "animation_frequency", "animation frequency", NO_COMPARISON),
    ("any", "animation_speed", "animation speed", NO_COMPARISON),
    ("any", "menu_blur_size", "blur size", NO_COMPARISON),
    ("any", "fps_cap", "fps cap", NO_COMPARISON),
    ("any", "", "copy jobid", NO_COMPARISON),
    ("any", "", "copy placeid", NO_COMPARISON),
    ("any", "", "copy join script", NO_COMPARISON),
    ("any", "", "test notification", "Partial: OverTonight has the same corner notification system (`OVX.notify`), but no button that fires a sample notification."),
    ("any", "", "test flashing notification", "Partial: OverTonight has the same corner notification system (`OVX.notify`), but no button that fires a sample flashing notification."),
    ("any", "", "rejoin server", NO_COMPARISON),
    ("any", "", "rejoin", NO_COMPARISON),
    ("any", "", "create", OVX["profiles"]),
    ("any", "", "delete", OVX["profiles"]),
    ("any", "", "load", OVX["profiles"]),
    ("any", "", "save", OVX["profiles"]),
    ("any", "", "refresh configurations", OVX["profiles"]),
    ("any", "", "unload configuration", "Partial: Config › quick actions › **restore defaults** resets every setting to its default, which is the closest equivalent to dropping the loaded configuration."),
    ("any", "", "unload", OVX["unload"]),
    ("any", "PLAYERLIST_DROPDOWN", "priority", "Partial: Config › interface › **player list** toggle shows the floating player list, but the entries are not sortable by priority."),
    ("any", "", "clear output", NO_COMPARISON),
    ("any", "", "override keybind", NO_COMPARISON),
    ("any", "", "override value", NO_COMPARISON),
    ("any", "", "paste", NO_COMPARISON),
    ("any", "", "search", OVX["search"]),
    ("any", "", "moderator list", NO_COMPARISON),
    ("any", "", "profiles list", OVX["profiles"]),
    ("any", "", "menu keybind", OVX["menu_key"]),
    ("any", "", "hide ui", "Partial: " + OVX["hide_menu"] + " There is no per element hiding."),
    ("any", "hide_elements", "hide elements", "Partial: " + OVX["hide_menu"] + " There is no per element hiding."),
    ("any", "hide_ui", "hide ui", "Partial: " + OVX["hide_menu"] + " There is no per element hiding."),
    ("any", "session_data", "session data", "Partial: " + OVX["status_bar_data"] + " They live in the status chip instead of a separate panel."),
    ("any", "data_elements", "data elements", "Partial: " + OVX["status_bar_data"] + " They live in the status chip instead of a separate panel."),
    ("any", "spoof_client_data", "spoof client data", NO_COMPARISON),
    ("any", "client_info_elements", "server info elements", NO_COMPARISON),
    ("any", "client_info_removals", "removals", NO_COMPARISON),
    ("any", "remove_elements", "removals", NO_COMPARISON),
    ("any", "screen_removals", "enable removals", NO_COMPARISON),
    ("any", "", "copy current reports", NO_COMPARISON),
    ("any", "", "show current reports", NO_COMPARISON),
    ("any", "report_notify", "report notifications", NO_COMPARISON),
    ("any", "join_notify", "enable join notifications", NO_COMPARISON),
    ("any", "leave_notify", "enable leave notifications", NO_COMPARISON),
    ("any", "flare_calls", "flare calls", NO_COMPARISON),
    ("any", "supply_drops", "supply drops", NO_COMPARISON),
    ("any", "player_notification_flashing", "flashing notifications", NO_COMPARISON),
    ("any", "notification_flashing", "flashing notifications", NO_COMPARISON),
    ("any", "report_flashing", "flashing", NO_COMPARISON),
    ("any", "supply_sound", "notification sound", "Partial: Config › interface › **notification sounds** toggle plays a tone with every notification, but OverTonight has no separate supply drop sound."),
    ("any", "supply_volume", "notification volume", "Partial: Config › interface › **notification sounds** toggle plays a tone with every notification, but OverTonight has no separate supply drop volume."),
    ("any", "notification_duration", "notification duration", "Partial: Config › interface › **notification time** slider sets how long every notification stays on screen."),
    ("any", "report_volume", "volume", NO_COMPARISON),
    ("any", "report_sound", "sound", NO_COMPARISON),
    ("any", "join_notification_duration", "duration", NO_COMPARISON),
    ("any", "leave_notification_duration", "duration", NO_COMPARISON),
    ("any", "join_kd", "display kd", NO_COMPARISON),
    ("any", "join_time", "display hours played", NO_COMPARISON),
    ("any", "crosshair", "enable crosshair", NO_COMPARISON),
    ("any", "crosshair_outline", "outline", NO_COMPARISON),
    ("any", "crosshair_position", "position", NO_COMPARISON),
    ("any", "crosshair_gap", "gap", NO_COMPARISON),
    ("any", "crosshair_length", "length", NO_COMPARISON),
    ("any", "crosshair_width", "width", NO_COMPARISON),
    ("any", "crosshair_rotation", "rotation", NO_COMPARISON),
    ("any", "crosshair_spin", "spin", NO_COMPARISON),
    ("any", "crosshair_resize", "resize", NO_COMPARISON),
    ("any", "crosshair_animate_length", "animate length", NO_COMPARISON),
    ("any", "crosshair_animate_gap", "animate gap", NO_COMPARISON),
    ("any", "", "look indicator", NO_COMPARISON),
    ("any", "look_indicator", "look indicator", NO_COMPARISON),
    ("any", "aspect_ratio", "aspect ratio", NO_COMPARISON),
    ("any", "override_fov", "override fov", NO_COMPARISON),
    ("any", "override_whiz", "override whiz volume", NO_COMPARISON),
    ("any", "third_person", "third person", NO_COMPARISON),
    ("any", "visualize_pitch", "visualize pitch", NO_COMPARISON),
    ("any", "self_chams", "self chams", NO_COMPARISON),
    ("any", "viewmodel_override", "override viewmodel", NO_COMPARISON),
    ("any", "viewmodel_offset", "override viewmodel offset", NO_COMPARISON),
    ("any", "viewmodel_arms", "override arms", NO_COMPARISON),
    ("any", "viewmodel_weapon", "override weapon", NO_COMPARISON),
    ("any", "viewmodel_highlight", "apply highlight", NO_COMPARISON),
    ("any", "viewmodel_remove_clothes", "remove clothing", NO_COMPARISON),
    ("any", "self_remove_clothing", "remove clothing", NO_COMPARISON),
    ("any", "remove_grass", "remove grass", NO_COMPARISON),
    ("any", "remove_foliage", "remove foliage", NO_COMPARISON),
    ("any", "remove_trees", "remove trees", NO_COMPARISON),
    ("any", "override_ambient", "override ambient", NO_COMPARISON),
    ("any", "override_brightness", "override brightness", NO_COMPARISON),
    ("any", "override_clock_time", "override clock time", NO_COMPARISON),
    ("any", "override_fog", "override fog", NO_COMPARISON),
    ("any", "override_fog_colors", "override fog colors", NO_COMPARISON),
    ("any", "override_glare", "override glare", NO_COMPARISON),
    ("any", "override_haze", "override haze", NO_COMPARISON),
    ("any", "override_bloom", "override bloom", NO_COMPARISON),
    ("any", "", "remove clouds", NO_COMPARISON),
    ("any", "", "no clouds", NO_COMPARISON),
    ("any", "", "custom skybox", NO_COMPARISON),
    ("any", "", "no leafs", NO_COMPARISON),
    ("any", "", "no leaves", NO_COMPARISON),
    ("any", "", "no shadows", NO_COMPARISON),
    ("any", "", "no grass", NO_COMPARISON),
    ("any", "", "no fog", NO_COMPARISON),
    ("any", "", "enable ambient", NO_COMPARISON),
    ("any", "", "ambient", NO_COMPARISON),
    ("any", "enabletimechanger", "enable time changer", NO_COMPARISON),
    ("any", "", "time changer", NO_COMPARISON),
    ("any", "", "extreme potato mode", NO_COMPARISON),
    ("any", "w_extractions", "show extractions", NO_COMPARISON),
    ("any", "w_caresp", "show cars", NO_COMPARISON),
    ("any", "", "fov enabled", NO_COMPARISON),
    ("any", "fov_enabled", "fov enabled", NO_COMPARISON),
    ("any", "ov_fov", "fov override", NO_COMPARISON),
    ("any", "override_fov", "fov value", NO_COMPARISON),
    ("any", "", "fov size", NO_COMPARISON),
    ("any", "", "target fov", NO_COMPARISON),
    ("any", "", "use fov", NO_COMPARISON),
    ("any", "silentaim_fov", "use fov", NO_COMPARISON),
    ("any", "sa_fov", "use fov", NO_COMPARISON),
    ("any", "", "show fov", NO_COMPARISON),
    ("any", "", "fov outline", NO_COMPARISON),
    ("any", "", "glow intensity", NO_COMPARISON),
    ("any", "", "zoom enabled", NO_COMPARISON),
    ("any", "zoom_enabled", "zoom enabled", NO_COMPARISON),
    ("any", "", "zoom size", NO_COMPARISON),
    ("any", "", "no screen effects", NO_COMPARISON),
    ("any", "", "remove muzzle flash", NO_COMPARISON),
    ("any", "", "custom muzzle flash", NO_COMPARISON),
    ("any", "", "hit / kill effect", NO_COMPARISON),
    ("any", "", "hit/kill effect", NO_COMPARISON),
    ("any", "", "hit effect stars", NO_COMPARISON),
    ("any", "killeffect_amount", "hit effect stars", NO_COMPARISON),
    ("any", "", "hit logs", NO_COMPARISON),
    ("any", "hitlogs_enabled", "hit logs", NO_COMPARISON),
    ("any", "hitlogs_font", "hit logs font", NO_COMPARISON),
    ("any", "hitlogs_size", "hit logs text size", NO_COMPARISON),
    ("any", "hitlogs_y", "hit logs y position", NO_COMPARISON),
    ("any", "hl_on", "hit logs", NO_COMPARISON),
    ("any", "hl_font", "font", NO_COMPARISON),
    ("any", "hl_size", "text size", NO_COMPARISON),
    ("any", "hl_y", "y position", NO_COMPARISON),
    ("any", "", "inventory checker", NO_COMPARISON),
    ("any", "inventoryviewer", "inventory checker", NO_COMPARISON),
    ("any", "inv_on", "inventory checker", NO_COMPARISON),
    ("any", "", "show full inventory", NO_COMPARISON),
    ("any", "", "show inventory value", NO_COMPARISON),
    ("any", "", "show value", NO_COMPARISON),
    ("any", "", "inventory check corpse", NO_COMPARISON),
    ("any", "", "check corpse", NO_COMPARISON),
    ("any", "", "enable dragging", NO_COMPARISON),
    ("any", "", "custom colors", NO_COMPARISON),
    ("any", "", "items to find", NO_COMPARISON),
    ("any", "", "enable item finder", NO_COMPARISON),
    ("any", "", "neon glow size", NO_COMPARISON),
    ("any", "", "finder x position", NO_COMPARISON),
    ("any", "", "finder y position", NO_COMPARISON),
    ("any", "", "icon scale", NO_COMPARISON),
    ("any", "", "spacing", NO_COMPARISON),
    ("any", "", "refresh delay", NO_COMPARISON),
    ("any", "", "force render all players", NO_COMPARISON),
    ("any", "force_render", "force render all players", NO_COMPARISON),
    ("any", "ov_forcerender", "force render all", NO_COMPARISON),
    ("any", "", "unlock all skins", NO_COMPARISON),
    ("any", "vm_unlockskins", "unlock all skins", NO_COMPARISON),
    ("any", "", "mod detector", NO_COMPARISON),
    ("any", "", "cheater detector", NO_COMPARISON),
    ("any", "det_mod", "mod detector", NO_COMPARISON),
    ("any", "det_cheat", "cheater detector", NO_COMPARISON),
    ("any", "", "freecam", NO_COMPARISON),
    ("any", "fc_on", "freecam", NO_COMPARISON),
    ("any", "", "freecam speed", NO_COMPARISON),
    ("any", "", "show distance esp", NO_COMPARISON),
    ("any", "", "vis-check from real character", NO_COMPARISON),
    ("any", "", "custom hit sound", NO_COMPARISON),
    ("any", "", "custom gun sound", NO_COMPARISON),
    ("any", "", "hit sound", NO_COMPARISON),
    ("any", "", "gun sound", NO_COMPARISON),
    ("any", "", "test hit sound", NO_COMPARISON),
    ("any", "", "test gun sound", NO_COMPARISON),
    ("any", "", "hit sound volume", NO_COMPARISON),
    ("any", "", "gun sound volume", NO_COMPARISON),
    ("any", "", "hitmarker sounds volume", NO_COMPARISON),
    ("any", "", "target info panel", NO_COMPARISON),
    ("any", "", "target line", NO_COMPARISON),
    ("any", "", "panel transparency", NO_COMPARISON),
    ("any", "", "panel x", NO_COMPARISON),
    ("any", "", "panel y", NO_COMPARISON),
    ("any", "", "speedhack enabled", NO_COMPARISON),
    ("any", "speedhack_enabled", "speedhack enabled", NO_COMPARISON),
    ("any", "mv_speed", "speedhack", NO_COMPARISON),
    ("any", "", "third person distance", NO_COMPARISON),
    ("any", "mv_tpdist", "3p distance", NO_COMPARISON),
    ("any", "", "jesus", NO_COMPARISON),
    ("any", "jesus_walk_water", "jesus (walk on water)", NO_COMPARISON),
    ("any", "mv_water", "run on water", NO_COMPARISON),
    ("any", "", "no fall damage", NO_COMPARISON),
    ("any", "no_fall", "no fall damage", NO_COMPARISON),
    ("any", "mv_nofall", "no fall damage", NO_COMPARISON),
    ("any", "remove_fall_damage", "remove fall damage", NO_COMPARISON),
    ("any", "", "flyhack enabled", NO_COMPARISON),
    ("any", "flyhack_enabled", "flyhack enabled", NO_COMPARISON),
    ("any", "fly_on", "fly hack", NO_COMPARISON),
    ("any", "", "flyhack speed", NO_COMPARISON),
    ("any", "", "y speed", NO_COMPARISON),
    ("any", "", "bunny hop", NO_COMPARISON),
    ("any", "bunnyhop_enabled", "bunny hop", NO_COMPARISON),
    ("any", "", "jump power", NO_COMPARISON),
    ("any", "remove_jump_cooldown", "bunnyhop", NO_COMPARISON),
    ("any", "", "speedhack speed", NO_COMPARISON),
    ("any", "", "speed", NO_COMPARISON),
    ("any", "mv_speedval", "speed", NO_COMPARISON),
    ("any", "mv_speed", "speedhack", NO_COMPARISON),
    ("any", "", "long jump", NO_COMPARISON),
    ("any", "", "jumphack", NO_COMPARISON),
    ("any", "", "gravity", NO_COMPARISON),
    ("any", "", "max slope angle", NO_COMPARISON),
    ("any", "", "no drown", NO_COMPARISON),
    ("any", "", "no water physics", NO_COMPARISON),
    ("any", "", "multi use", NO_COMPARISON),
    ("any", "", "pickup aura", NO_COMPARISON),
    ("any", "", "trash talk", NO_COMPARISON),
    ("any", "", "position spoofer", NO_COMPARISON),
    ("any", "", "rotation spoofer", NO_COMPARISON),
    ("any", "", "play animation", NO_COMPARISON),
    ("any", "", "custom pitch", NO_COMPARISON),
    ("any", "", "server position visualizer", NO_COMPARISON),
    ("any", "vis_server_pos", "visualize server pos", NO_COMPARISON),
    ("any", "server_position_visualizer", "visualize server position", NO_COMPARISON),
    ("any", "", "visualize transparency", NO_COMPARISON),
    ("any", "", "reset character", NO_COMPARISON),
    ("any", "", "detonation mode", NO_COMPARISON),
    ("any", "", "explode landmines", NO_COMPARISON),
    ("any", "", "uaz spawn type", NO_COMPARISON),
    ("any", "", "spawn uaz", NO_COMPARISON),
    ("any", "", "traders", NO_COMPARISON),
    ("any", "", "teleport traders", NO_COMPARISON),
    ("any", "", "unlock traders", NO_COMPARISON),
    ("any", "", "sort inventory", NO_COMPARISON),
    ("any", "", "sort vault", NO_COMPARISON),
    ("any", "", "remove mines", NO_COMPARISON),
    ("any", "mv_removemines", "remove mines", NO_COMPARISON),
    ("any", "", "bullet tracer", NO_COMPARISON),
    ("any", "silentaim_tracer", "bullet tracer", NO_COMPARISON),
    ("any", "sa_tracer", "bullet tracer", NO_COMPARISON),
    ("any", "", "tracer style", NO_COMPARISON),
    ("any", "", "tracer thickness", NO_COMPARISON),
    ("any", "", "tracer lifetime", NO_COMPARISON),
    ("any", "", "silent aim", NO_COMPARISON),
    ("any", "silentaim_enabled", "silent aim", NO_COMPARISON),
    ("any", "sa_enabled", "silent aim", NO_COMPARISON),
    ("any", "silent_aim", "silent aim", NO_COMPARISON),
    ("any", "", "instant hit", NO_COMPARISON),
    ("any", "", "wallbang", NO_COMPARISON),
    ("any", "", "manipulation", NO_COMPARISON),
    ("any", "", "manipulation distance", NO_COMPARISON),
    ("any", "", "crosshair target status", NO_COMPARISON),
    ("any", "", "crosshair status", NO_COMPARISON),
    ("any", "", "target ai", NO_COMPARISON),
    ("any", "", "target heli", NO_COMPARISON),
    ("any", "", "resolve desync", NO_COMPARISON),
    ("any", "", "randomize hit part", NO_COMPARISON),
    ("any", "", "lift enemy hitboxes", NO_COMPARISON),
    ("any", "", "lift height", NO_COMPARISON),
    ("any", "", "instant equip", NO_COMPARISON),
    ("any", "", "instant aim", NO_COMPARISON),
    ("any", "", "no recoil", NO_COMPARISON),
    ("any", "", "no spread", NO_COMPARISON),
    ("any", "", "no gun bob", NO_COMPARISON),
    ("any", "", "no bobbing", NO_COMPARISON),
    ("any", "", "unlock firemodes", NO_COMPARISON),
    ("any", "", "rapid fire", NO_COMPARISON),
    ("any", "", "rapid fire delay", NO_COMPARISON),
    ("any", "", "force auto", NO_COMPARISON),
    ("any", "", "instant mosin (r7)", NO_COMPARISON),
    ("any", "", "auto triggerbot", NO_COMPARISON),
    ("any", "", "triggerbot", NO_COMPARISON),
    ("any", "triggerbot_enabled", "enabled", NO_COMPARISON),
    ("any", "triggerbot_on", "enabled", NO_COMPARISON),
    ("any", "", "shoot on manipulated", NO_COMPARISON),
    ("any", "", "anti aim enabled", NO_COMPARISON),
    ("any", "aa_enabled", "anti aim enabled", NO_COMPARISON),
    ("any", "", "anti aim mode", NO_COMPARISON),
    ("any", "aa_mode", "anti aim mode", NO_COMPARISON),
    ("any", "", "yaw offset", NO_COMPARISON),
    ("any", "", "direction look changer", NO_COMPARISON),
    ("any", "", "fake lag desync", NO_COMPARISON),
    ("any", "", "fake lag", NO_COMPARISON),
    ("any", "", "fake lag interval", NO_COMPARISON),
    ("any", "", "custom position offset", NO_COMPARISON),
    ("any", "", "offset radius", NO_COMPARISON),
    ("any", "", "floor clip", NO_COMPARISON),
    ("any", "", "floor clip depth", NO_COMPARISON),
    ("any", "", "ug resolver", NO_COMPARISON),
    ("any", "", "ug resolver depth", NO_COMPARISON),
    ("any", "", "auto look at target", NO_COMPARISON),
    ("any", "", "tp kill", NO_COMPARISON),
    ("any", "", "show charge bar", NO_COMPARISON),
    ("any", "tpkill_show_bar", "show charge bar", NO_COMPARISON),
    ("any", "", "box esp", NO_COMPARISON),
    ("any", "espbox", "box esp", NO_COMPARISON),
    ("any", "esp_box", "box esp", NO_COMPARISON),
    ("any", "", "box fill", NO_COMPARISON),
    ("any", "", "box outline", NO_COMPARISON),
    ("any", "", "name esp", NO_COMPARISON),
    ("any", "esprealname", "name esp", NO_COMPARISON),
    ("any", "esp_name", "name esp", NO_COMPARISON),
    ("any", "", "health esp", NO_COMPARISON),
    ("any", "esphealth", "health esp", NO_COMPARISON),
    ("any", "", "health bar", NO_COMPARISON),
    ("any", "esp_health", "health bar", NO_COMPARISON),
    ("any", "", "distance esp", NO_COMPARISON),
    ("any", "espdistance", "distance esp", NO_COMPARISON),
    ("any", "", "weapon esp", NO_COMPARISON),
    ("any", "espweapon", "weapon esp", NO_COMPARISON),
    ("any", "", "skeleton esp", NO_COMPARISON),
    ("any", "espskeleton", "skeleton esp", NO_COMPARISON),
    ("any", "", "chams", NO_COMPARISON),
    ("any", "espchams", "chams", NO_COMPARISON),
    ("any", "", "chams visible check", NO_COMPARISON),
    ("any", "", "chams material", NO_COMPARISON),
    ("any", "", "arm chams", NO_COMPARISON),
    ("any", "", "gun chams", NO_COMPARISON),
    ("any", "", "enable esp", NO_COMPARISON),
    ("any", "espswitch", "enable esp", NO_COMPARISON),
    ("any", "esp_on", "enable esp", NO_COMPARISON),
    ("any", "", "infinite range", NO_COMPARISON),
    ("any", "espinfinite", "infinite range", NO_COMPARISON),
    ("any", "", "esp font size", NO_COMPARISON),
    ("any", "espfontsize", "esp font size", NO_COMPARISON),
    ("any", "", "enable crosshair", NO_COMPARISON),
    ("any", "crosshairenable", "enable crosshair", NO_COMPARISON),
    ("any", "ch_on", "enable crosshair", NO_COMPARISON),
    ("any", "", "show name", NO_COMPARISON),
    ("any", "cesp_name", "show name", NO_COMPARISON),
    ("any", "", "show distance", NO_COMPARISON),
    ("any", "cesp_dist", "show distance", NO_COMPARISON),
    ("any", "", "corpse esp", NO_COMPARISON),
    ("any", "cesp_on", "enable", NO_COMPARISON),
    ("any", "", "viewmodel", NO_COMPARISON),
    ("any", "", "x offset", NO_COMPARISON),
    ("any", "", "y offset", NO_COMPARISON),
    ("any", "", "z offset", NO_COMPARISON),
    ("any", "", "viewmodel x", NO_COMPARISON),
    ("any", "", "viewmodel y", NO_COMPARISON),
    ("any", "", "viewmodel z", NO_COMPARISON),
    ("any", "", "arm material", NO_COMPARISON),
    ("any", "", "gun material", NO_COMPARISON),
    ("any", "", "weapon material", NO_COMPARISON),
    ("any", "", "show keybinds", OVX["keybind_list"]),
    ("any", "keybindshoww", "show keybinds", OVX["keybind_list"]),
    # ---------------- combat (backtrack) ----------------
    ("any", "force_hit", "force hit", NO_COMPARISON),
    ("any", "target_friends", "target friendlies", NO_COMPARISON),
    ("any", "prioritize_enemies", "prioritize enemies", NO_COMPARISON),
    ("any", "target_sorting", "target sorting type", NO_COMPARISON),
    ("any", "target_players", "target players", NO_COMPARISON),
    ("any", "target_ai", "target ai", NO_COMPARISON),
    ("any", "target_heli", "target mi24v helicopter", NO_COMPARISON),
    ("any", "aim_assist", "aim assist", NO_COMPARISON),
    ("any", "aim_assist_method", "method", NO_COMPARISON),
    ("any", "auto_shoot", "auto shoot", NO_COMPARISON),
    ("any", "wall_check", "wall check", NO_COMPARISON),
    ("any", "dead_check", "dead check", NO_COMPARISON),
    ("any", "distance_check", "distance check", NO_COMPARISON),
    ("any", "use_fov", "use fov", NO_COMPARISON),
    ("any", "hitboxes", "hitboxes", NO_COMPARISON),
    ("any", "target_indicator", "target indicator", NO_COMPARISON),
    ("any", "inventory_viewer", "inventory viewer", NO_COMPARISON),
    ("any", "inventory_viewer_sections", "inventory sections", NO_COMPARISON),
    ("any", "fov_enabled", "enable fov", NO_COMPARISON),
    ("any", "fov_outline", "outline", NO_COMPARISON),
    ("any", "fov_fill", "fov fill", NO_COMPARISON),
    ("any", "fov_glow", "glow", NO_COMPARISON),
    ("any", "fov_spin", "spin", NO_COMPARISON),
    ("any", "snapline_enabled", "enable snapline", NO_COMPARISON),
    ("any", "snapline_outline", "outline", NO_COMPARISON),
    ("any", "enable_head_hitsound", "override headshot hitsound", NO_COMPARISON),
    ("any", "enable_body_hitsound", "override body hitsound", NO_COMPARISON),
    ("any", "enable_kill_sound", "override killsound", NO_COMPARISON),
    ("any", "enable_custom_shoot_sound", "override shoot sound", NO_COMPARISON),
    ("any", "enable_bullet_tracers", "bullet tracers", NO_COMPARISON),
    ("any", "enable_hitmarkers", "hitmarkers", NO_COMPARISON),
    ("any", "enable_bullet_impacts", "bullet impacts", NO_COMPARISON),
    ("any", "enable_hit_vfx", "hit vfx", NO_COMPARISON),
    ("any", "instant_bullet", "instant bullet", NO_COMPARISON),
    ("any", "instant_lean", "instant lean", NO_COMPARISON),
    ("any", "no_sway", "no sway", NO_COMPARISON),
    ("any", "remove_muzzle_effects", "remove muzzle effects", NO_COMPARISON),
    ("any", "remove_obstructions", "remove obstructions", NO_COMPARISON),
    ("any", "remove_sprinting_animation", "remove sprinting animation", NO_COMPARISON),
    ("any", "double_tap", "double tap", NO_COMPARISON),
    ("any", "rapid_knife", "rapid knife", NO_COMPARISON),
    ("any", "server_desync_resolver", "server desync resolver", NO_COMPARISON),
    ("any", "stream_sync", "stream sync", NO_COMPARISON),
    ("any", "sit", "sit on resolve", NO_COMPARISON),
    ("any", "underground_resolver", "underground resolver", NO_COMPARISON),
    ("any", "sky_peek", "sky peek", NO_COMPARISON),
    ("any", "tp_peek", "tp peek", NO_COMPARISON),
    ("any", "other_esp_enabled", "esp enabled", NO_COMPARISON),
    ("any", "exit_enabled", "exits", NO_COMPARISON),
    ("any", "vehicle_enabled", "vehicles", NO_COMPARISON),
    ("any", "corpse_enabled", "corpses", NO_COMPARISON),
    ("any", "item_enabled", "dropped items", NO_COMPARISON),
    ("any", "heli_enabled", "mi24v helicopter", NO_COMPARISON),
    ("any", "esp_sizing_type", "bounding type", NO_COMPARISON),
    ("any", "esp_measurement_unit", "measurement unit", NO_COMPARISON),
    ("any", "esp_text_case", "font case", NO_COMPARISON),
    ("any", "flyhack", "flyhack", NO_COMPARISON),
    ("any", "long_jump", "long jump", NO_COMPARISON),
    ("any", "speed_hack", "speedhack", NO_COMPARISON),
    ("any", "jump_hack", "jumphack", NO_COMPARISON),
    ("any", "max_slope_angle", "max slope angle", NO_COMPARISON),
    ("any", "multi_use", "multi use", NO_COMPARISON),
    ("any", "pickup_aura", "pickup aura", NO_COMPARISON),
    ("any", "trash_talk", "trash talk", NO_COMPARISON),
    ("any", "position_spoofer", "position spoofer", NO_COMPARISON),
    ("any", "rotation_spoofer", "rotation spoofer", NO_COMPARISON),
    ("any", "play_animation", "play animation", NO_COMPARISON),
    ("any", "pitch", "custom pitch", NO_COMPARISON),
    ("any", "server_position_third_person_only", "third person only", NO_COMPARISON),
    ("any", "server_position_tween", "tween position", NO_COMPARISON),
    ("any", "server_position_animation", "animate", NO_COMPARISON),
    ("any", "detach", "", NO_COMPARISON),
]


BEHAVIOUR = {
    "toggle": "Toggles **{name}**{flag}.",
    "slider": "Sets the **{name}** value{flag}.",
    "dropdown": "Chooses the **{name}** option{flag}.",
    "keybind": "Binds a key to **{name}**{flag}.",
    "keypicker": "Binds a key to **{name}**{flag}.",
    "textbox": "Takes free text for **{name}**{flag}.",
    "button": "Runs the **{name}** action.",
    "colorpicker": "Picks the colour of **{name}**{flag}.",
    "label": "Labels **{name}**{flag}.",
    "picker": "Picks the **{name}** value{flag}.",
}


def val(body, key):
    match = re.search(r"\b" + key + r"\s*=\s*(?:\"([^\"]*)\"|'([^']*)')", body)
    if not match:
        return ""
    return match.group(1) if match.group(1) is not None else (match.group(2) or "")


def squeeze(value):
    return re.sub(r"\s+", " ", (value or "")).strip().lower()


def behaviour_of(row):
    kind = row["kind"].lower()
    name = row["name"] or row["flag"] or "(unnamed)"
    flag = row["flag"]
    template = BEHAVIOUR.get(kind, "Configures **{name}**{flag}.")
    flag_part = " (`%s`)" % flag if flag else ""
    return template.format(name=name, flag=flag_part)


# The canonical feature of every gameplay control of the three artifacts.
# It is built from the taxonomy in tools/lucky_features.py, so the matrix and
# the shortlist always tell the same story.
FEATURE_INDEX = {}
ROW_INDEX = {}


def build_feature_index():
    """Join the taxonomy onto the extracted rows by position.

    tools/lucky_features.py walks the same extraction in the same order, so a
    row number is a stable join key.
    """
    import lucky_features

    FEATURE_INDEX.update(lucky_features.feature_by_row_index())
    for short, _label, kind, path, _ui in lucky_features.ARTIFACTS:
        ROW_INDEX[short] = extract_uploaded.EXTRACTORS[kind](path)


def feature_of(short, row):
    """The canonical feature of an artifact control, if it has one."""
    index = FEATURE_INDEX.get(short)
    rows = ROW_INDEX.get(short)
    if not index or not rows:
        return None
    for position, candidate in enumerate(rows):
        if candidate is row:
            return index.get(position)
    return None


def gameplay_cell(feature_id):
    """The OverTonight rows that implement a canonical feature."""
    import lucky_features

    rows = lucky_features.overtonight_rows().get(feature_id)
    if not rows:
        return None
    names = []
    for name, _row_id in rows:
        if name not in names:
            names.append(name)
    return "gameplay — %s" % ", ".join(names)


def lucky_features_total():
    """The number of canonical features in the taxonomy."""
    import lucky_features

    return len(lucky_features.FEATURES)


def lucky_features_built():
    """The canonical features the gameplay layer implements."""
    import lucky_features

    return list(lucky_features.overtonight_rows().keys())


def lucky_features_name(feature_id):
    """The display name of a canonical feature."""
    import lucky_features

    for feature in lucky_features.FEATURES:
        if feature["id"] == feature_id:
            return feature["name"]
    return feature_id


def match_rule(artifact, row, position=None, short=None):
    """Name rules win over flag rules, the first hit in each group wins.

    The gameplay layer of OverTonight answers everything the canonical
    taxonomy says it implements, so the matrix and the shortlist never
    disagree about what is built.
    """
    flag = squeeze(row["flag"])
    name = squeeze(row["name"])
    for rule_artifact, rule_flag, rule_name, text in RULES:
        if rule_artifact not in ("any", artifact):
            continue
        if rule_name and rule_name == name and text != NO_COMPARISON:
            return text
    for rule_artifact, rule_flag, rule_name, text in RULES:
        if rule_artifact not in ("any", artifact):
            continue
        if rule_flag and rule_flag == flag and text != NO_COMPARISON:
            return text

    if short and position is not None:
        feature = FEATURE_INDEX.get(short, {}).get(position)
        if feature:
            cell = gameplay_cell(feature)
            if cell:
                return cell

    for rule_artifact, rule_flag, rule_name, text in RULES:
        if rule_artifact not in ("any", artifact):
            continue
        if rule_name and rule_name == name:
            return text
    for rule_artifact, rule_flag, rule_name, text in RULES:
        if rule_artifact not in ("any", artifact):
            continue
        if rule_flag and rule_flag == flag:
            return text
    return NO_COMPARISON


def location(row):
    tab = row["tab"] or "-"
    section = row["section"] or ""
    return "%s › %s" % (tab, section) if section else tab


def render(artifact_label, rows, short=None):
    lines = []
    lines.append("| # | Lucky location | Lucky feature | Lucky behaviour | OverTonight equivalent |")
    lines.append("| --: | --- | --- | --- | --- |")
    for index, row in enumerate(rows, 1):
        feature = row["name"] or row["flag"] or "(unnamed control)"
        if row["kind"].lower() in ("toggle", "slider", "dropdown", "keybind", "keypicker", "textbox", "button", "colorpicker", "label") and row["flag"]:
            feature = "%s<br><sub>`%s`</sub>" % (feature, row["flag"])
        lines.append(
            "| %d | %s | %s | %s | %s |"
            % (index, location(row), feature, behaviour_of(row),
               match_rule(artifact_label, row, row.get("_position"), short))
        )
    lines.append("")
    return lines


def read_gameplay_inventory():
    """Read the gameplay rows of OverTonight out of src/ovx/gameplay.lua."""
    path = os.path.join(ROOT, "src", "ovx", "gameplay.lua")
    if not os.path.exists(path):
        return []
    text = open(path, encoding="utf-8").read()
    rows = []
    pattern = re.compile(
        r'id = "(gp_[a-z0-9_]+)", feature = "([^"]+)", group = "(\w+)", kind = "(\w+)",\s*'
        r'name = "([^"]+)"',
        re.S,
    )
    for row_id, feature, group, kind, name in pattern.findall(text):
        rows.append(
            {
                "tab": "gameplay",
                "section": group,
                "kind": kind,
                "name": name,
                "flag": row_id,
                "feature": feature,
            }
        )
    return rows


def read_overtonight_inventory():
    """Read the OverTonight menu controls straight out of src/overtonight.lua."""
    path = os.path.join(ROOT, "src", "overtonight.lua")
    text = open(path, encoding="utf-8").read()
    tabs = {}
    for match in re.finditer(r"local\s+(\w+)\s*=\s*window:tab\(\{\s*name\s*=\s*" + r"(?:\"([^\"]*)\"|'([^']*)')", text):
        tabs[match.group(1)] = match.group(2) or match.group(3)
    sections = {}
    for match in re.finditer(r"local\s+(\w+)\s*=\s*(\w+):section\(\{\s*name\s*=\s*" + r"(?:\"([^\"]*)\"|'([^']*)')", text):
        sections[match.group(1)] = (tabs.get(match.group(2), match.group(2)), match.group(3) or match.group(4))
    rows = []
    for match in re.finditer(r"(\w+):(toggle|slider|dropdown|button|textbox|colorpicker|keybind)\(\{", text):
        depth = 1
        cursor = match.end()
        while cursor < len(text) and depth:
            if text[cursor] == "{":
                depth += 1
            elif text[cursor] == "}":
                depth -= 1
            cursor += 1
        body = text[match.end(): cursor]
        tab, section = sections.get(match.group(1), ("?", ""))
        rows.append(
            {
                "tab": tab,
                "section": section,
                "kind": match.group(2),
                "name": val(body, "name"),
                "flag": val(body, "flag"),
            }
        )
    return rows + read_gameplay_inventory()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--backtrack")
    parser.add_argument("--pin-reta", dest="pin")
    parser.add_argument("--tomboy")
    parser.add_argument("--out", default=os.path.join(ROOT, "docs", "lucky-comparison.md"))
    args = parser.parse_args()

    artifacts = [
        ("backtrack", "backtrack.tech v1.7c (project_delta)", args.backtrack),
        ("pin_reta", "Pin.Reta development build", args.pin),
        ("tomboy", "Tomboy Hook", args.tomboy),
    ]

    out = []
    out.append("# Lucky artifacts vs OverTonight — feature by feature")
    out.append("")
    out.append(
        "Every user facing control of the three uploaded Lucky artifacts is listed here, one row per "
        "control. The OverTonight column names the control that already exists in this repository, or it "
        "contains exactly `- No Comparison` when OverTonight has no equivalent."
    )
    out.append("")
    out.append("Sources: the three files uploaded for this task, parsed with `tools/extract_uploaded.py`; "
               "the OverTonight side comes from `src/overtonight.lua` and the `src/ovx` modules.")
    out.append("")
    build_feature_index()

    out.append("## What OverTonight already ships")
    out.append("")
    out.append("| OverTonight tab | Section | Control | Flag |")
    out.append("| --- | --- | --- | --- |")
    for row in read_overtonight_inventory():
        name = row["name"] or row["flag"] or "(unnamed)"
        out.append("| %s | %s | %s | %s |" % (row["tab"], row["section"], name, row["flag"] or "—"))
    out.append("")

    totals = {"rows": 0, "matched": 0}
    for key, label, path in artifacts:
        if not path:
            continue
        short = SHORT_BY_LABEL.get(key)
        rows = ROW_INDEX.get(short) or extract_uploaded.EXTRACTORS[key](path)
        for position, row in enumerate(rows):
            row["_position"] = position
        keep = [
            row
            for row in rows
            if row["kind"].lower() in set(BEHAVIOUR) - {"picker"}
        ]
        matched = sum(
            1 for row in keep if match_rule(key, row, row.get("_position"), short) != NO_COMPARISON
        )
        totals["rows"] += len(keep)
        totals["matched"] += matched
        out.append("## %s" % label)
        out.append("")
        out.append("%d controls, %d of them have an OverTonight equivalent." % (len(keep), matched))
        out.append("")
        out.extend(render(key, keep, short))

    out.append("## Totals")
    out.append("")
    out.append("* Controls compared: **%d**" % totals["rows"])
    out.append("* With an OverTonight equivalent: **%d**" % totals["matched"])
    out.append("* Without one (`- No Comparison`): **%d**" % (totals["rows"] - totals["matched"]))
    out.append("")

    # ------------------------------------------------------------------
    # shortlist: the gaps grouped by theme so a pick can be made
    # ------------------------------------------------------------------
    out.append("## Shortlist of gaps (every `- No Comparison` row, grouped)")
    out.append("")
    out.append("Every row above that still says `- No Comparison` is one of two "
               "things: a canonical feature that exists in the taxonomy but is "
               "**not implemented** in OverTonight yet, or an interface control "
               "that is **menu chrome** rather than gameplay. The gameplay layer "
               "covers %d of the %d canonical features; the rest are listed here "
               "so the next round can be chosen from real gaps."
               % (len(lucky_features_built()), lucky_features_total()))
    out.append("")
    groups = {}
    feature_groups = {}
    for key, label, path in artifacts:
        if not path:
            continue
        short = SHORT_BY_LABEL.get(key)
        rows = ROW_INDEX.get(short) or extract_uploaded.EXTRACTORS[key](path)
        for position, row in enumerate(rows):
            row["_position"] = position
        keep = [row for row in rows if row["kind"].lower() in set(BEHAVIOUR) - {"picker"}]
        for row in keep:
            if match_rule(key, row, row.get("_position"), short) != NO_COMPARISON:
                continue
            name = (row["name"] or row["flag"] or "").strip() or "(unnamed control)"
            feature = FEATURE_INDEX.get(short, {}).get(row.get("_position"))
            if feature:
                bucket = feature_groups.setdefault(feature, {"names": [], "places": set()})
                if name not in bucket["names"]:
                    bucket["names"].append(name)
                bucket["places"].add(location(row))
                continue
            bucket = groups.setdefault((label, location(row)), [])
            if name not in bucket:
                bucket.append(name)

    if feature_groups:
        out.append("### Canonical features that are not implemented yet")
        out.append("")
        out.append("| Canonical feature | Name | Lucky controls |")
        out.append("| --- | --- | --- |")
        for feature in sorted(feature_groups):
            entry = feature_groups[feature]
            places = ", ".join(sorted(entry["places"]))
            out.append(
                "| `%s` | %s | %s |"
                % (feature, lucky_features_name(feature), ", ".join("`%s`" % n for n in entry["names"]))
            )
        out.append("")

    out.append("### Interface controls with no gameplay equivalent")
    out.append("")
    out.append("These are menu chrome, not gameplay, so the gameplay layer "
               "does not answer them.")
    out.append("")
    current = None
    for (label, place), names in groups.items():
        if label != current:
            current = label
            out.append("**%s**" % label)
            out.append("")
        out.append("* **%s** — %s" % (place, ", ".join("`%s`" % n for n in names)))
    out.append("")

    out.append("## Regenerating this file")
    out.append("")
    out.append("```sh")
    out.append("python3 tools/extract_uploaded.py backtrack <backtrack_v1.7c.txt> > /tmp/bt.json")
    out.append("python3 tools/lucky_comparison.py \\")
    out.append("    --backtrack <backtrack_v1.7c.txt> \\")
    out.append("    --pin-reta <pin.reta.txt> \\")
    out.append("    --tomboy <tomboy_hook_2.txt> \\")
    out.append("    --out docs/lucky-comparison.md")
    out.append("```")
    out.append("")

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as handle:
        handle.write("\n".join(out))
    print("wrote %s (%d controls, %d matched)" % (args.out, totals["rows"], totals["matched"]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
