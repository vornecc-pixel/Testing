# Lucky artifacts vs OverTonight — feature by feature

Every user facing control of the three uploaded Lucky artifacts is listed here, one row per control. The OverTonight column names the control that already exists in this repository, or it contains exactly `- No Comparison` when OverTonight has no equivalent.

Sources: the three files uploaded for this task, parsed with `tools/extract_uploaded.py`; the OverTonight side comes from `src/overtonight.lua` and the `src/ovx` modules.

## What OverTonight already ships

| OverTonight tab | Section | Control | Flag |
| --- | --- | --- | --- |
| Misc/Exploits | inspector | character preview | — |
| Settings | theming | theme_accent | theme_accent |
| Settings | theming | ui scale | ovx_ui_scale |
| Settings | theming | reduced motion | ovx_reduced_motion |
| Settings | theming | compact layout | ovx_compact |
| Settings | interface | sidebar navigation | ovx_sidebar |
| Settings | interface | compact sidebar | ovx_sidebar_compact |
| Settings | interface | player list | ovx_player_list |
| Settings | interface | floating keybind list | ovx_keybind_list |
| Settings | interface | performance hud | ovx_hud |
| Settings | interface | custom cursor | ovx_cursor |
| Settings | interface | show tooltips | ovx_tooltips |
| Settings | interface | tooltip delay | ovx_tooltip_delay |
| Settings | interface | show notifications | ovx_notifications |
| Settings | interface | notification time | ovx_notification_duration |
| Settings | interface | notification sounds | ovx_notification_sound |
| Settings | interface | mouse button 4 | ovx_side_button_4 |
| Settings | interface | mouse button 5 | ovx_side_button_5 |
| Settings | menu keybinds | toggle menu | ovx_bind_menu |
| Settings | menu keybinds | command palette | ovx_bind_palette |
| Settings | menu keybinds | search settings | ovx_bind_search |
| Settings | menu keybinds | sidebar | ovx_bind_sidebar |
| Settings | profiles | profile name | ovx_profile_name |
| Settings | profiles | create / save | — |
| Settings | profiles | rename current | — |
| Settings | profiles | delete current | — |
| Settings | profiles | autosave | ovx_autosave |
| Settings | quick actions | command palette | — |
| Settings | quick actions | search settings | — |
| Settings | quick actions | refresh keybinds | — |
| Settings | quick actions | undo | — |
| Settings | quick actions | redo | — |
| Settings | quick actions | restore defaults | — |
| Settings | quick actions | save profile | — |
| Settings | quick actions | load profile | — |
| Settings | quick actions | toggle status bar | — |
| Settings | quick actions | hide the menu | — |
| Settings | quick actions | copy the discord invite | — |
| Settings | quick actions | unload everything | — |
| gameplay | aim | silent aim | gp_silent_aim |
| gameplay | aim | hit part | gp_hit_part |
| gameplay | aim | random hit part | gp_random_part |
| gameplay | aim | fov check | gp_aim_fov |
| gameplay | aim | fov radius | gp_aim_fov_size |
| gameplay | aim | hit chance | gp_hitchance |
| gameplay | aim | wall check | gp_wall_check |
| gameplay | aim | wallbang | gp_wallbang |
| gameplay | aim | corner shot | gp_manipulation |
| gameplay | aim | corner distance | gp_manipulation_distance |
| gameplay | aim | dead check | gp_dead_check |
| gameplay | aim | maximum distance | gp_max_distance |
| gameplay | aim | target friendlies | gp_target_friendlies |
| gameplay | aim | prioritise enemies | gp_prioritize_enemies |
| gameplay | aim | target sorting | gp_target_sorting |
| gameplay | aim | target ai | gp_target_ai |
| gameplay | aim | target helicopter | gp_target_heli |
| gameplay | aim | auto shoot | gp_auto_shoot |
| gameplay | aim | auto shoot delay | gp_auto_shoot_delay |
| gameplay | aim | shoot on corner shot | gp_shoot_on_manipulated |
| gameplay | aim | packet prediction | gp_packet_prediction |
| gameplay | aim | hitscan | gp_hitscan |
| gameplay | aim | shoot speed | gp_shoot_speed |
| gameplay | aim | instant hit | gp_instant_hit |
| gameplay | aim | lift enemy hitboxes | gp_lift_hitbox |
| gameplay | aim | lift height | gp_lift_height |
| gameplay | aim | aim assist | gp_aim_assist |
| gameplay | aim | aim assist method | gp_aim_assist_method |
| gameplay | aim | aim assist smoothing | gp_aim_assist_smoothing |
| gameplay | aim | aim assist bind | gp_aim_assist_bind |
| gameplay | aim | instant equip | gp_instant_equip |
| gameplay | aim | crosshair target status | gp_crosshair_status |
| gameplay | aim | status bar width | gp_status_width |
| gameplay | aim | status bar height | gp_status_height |
| gameplay | aim | status bar offset | gp_status_offset |
| gameplay | aim_visuals | target indicator | gp_target_indicator |
| gameplay | aim_visuals | target line | gp_target_line |
| gameplay | aim_visuals | indicator colour | gp_indicator_color |
| gameplay | aim_visuals | bullet tracer | gp_tracer |
| gameplay | aim_visuals | tracer style | gp_tracer_style |
| gameplay | aim_visuals | tracer thickness | gp_tracer_thickness |
| gameplay | aim_visuals | tracer lifetime | gp_tracer_lifetime |
| gameplay | aim_visuals | tracer colour | gp_tracer_color |
| gameplay | aim_visuals | tracer colour 2 | gp_tracer_color2 |
| gameplay | aim_visuals | snapline | gp_snapline |
| gameplay | aim_visuals | snapline thickness | gp_snapline_thickness |
| gameplay | aim_visuals | snapline colour | gp_snapline_color |
| gameplay | aim_visuals | snapline colour 2 | gp_snapline_color2 |
| gameplay | aim_visuals | inventory viewer | gp_inventory_viewer |
| gameplay | gun | no recoil | gp_no_recoil |
| gameplay | gun | no gun bob | gp_no_bob |
| gameplay | gun | no spread | gp_no_spread |
| gameplay | gun | instant aim | gp_instant_aim |
| gameplay | gun | instant bullet | gp_instant_bullet |
| gameplay | gun | rapid fire | gp_rapid_fire |
| gameplay | gun | shots per second | gp_rapid_fire_rate |
| gameplay | gun | unlock fire modes | gp_unlock_firemodes |
| gameplay | gun | remove obstructions | gp_remove_obstructions |
| gameplay | gun | double tap | gp_double_tap |
| gameplay | gun | remove muzzle flash | gp_remove_muzzle |
| gameplay | gun | instant lean | gp_instant_lean |
| gameplay | gun | remove sprint animation | gp_remove_sprint_anim |
| gameplay | gun | rapid knife | gp_rapid_knife |
| gameplay | gun | swing rate | gp_swing_rate |
| gameplay | gun | instant mosin (r7) | gp_instant_mosin |
| gameplay | desync | anti aim | gp_anti_aim |
| gameplay | desync | anti aim mode | gp_anti_aim_mode |
| gameplay | desync | anti aim yaw | gp_anti_aim_yaw |
| gameplay | desync | anti aim pitch | gp_anti_aim_pitch |
| gameplay | desync | fake lag | gp_fake_lag |
| gameplay | desync | lag interval | gp_fake_lag_interval |
| gameplay | desync | resolve desync | gp_resolve_desync |
| gameplay | desync | server position | gp_server_position |
| gameplay | desync | ghost glow | gp_server_position_glow |
| gameplay | desync | ghost transparency | gp_server_position_transparency |
| gameplay | desync | underground resolver | gp_underground |
| gameplay | desync | resolver depth | gp_underground_depth |
| gameplay | desync | resolver timeout | gp_underground_timeout |
| gameplay | desync | custom position offset | gp_custom_offset |
| gameplay | desync | offset radius | gp_custom_offset_radius |
| gameplay | desync | underground bind resolver | gp_ug_resolver |
| gameplay | desync | bind resolver depth | gp_ug_resolver_depth |
| gameplay | desync | underground bind | gp_ug_resolver_bind |
| gameplay | desync | server desync resolver | gp_server_resolver |
| gameplay | desync | stream sync | gp_stream_sync |
| gameplay | desync | sit on resolve | gp_sit_resolve |
| gameplay | desync | sky peek | gp_sky_peek |
| gameplay | desync | sky peek height | gp_sky_peek_height |
| gameplay | desync | sky peek timeout | gp_sky_peek_timeout |
| gameplay | desync | tp peek | gp_tp_peek |
| gameplay | desync | tp peek height | gp_tp_peek_height |
| gameplay | desync | tp peek timeout | gp_tp_peek_timeout |
| gameplay | esp | player esp | gp_esp |
| gameplay | esp | render distance | gp_esp_distance |
| gameplay | esp | font | gp_esp_font |
| gameplay | esp | box | gp_esp_box |
| gameplay | esp | box outline | gp_esp_box_outline |
| gameplay | esp | box fill | gp_esp_box_fill |
| gameplay | esp | box colour | gp_esp_box_color |
| gameplay | esp | name | gp_esp_name |
| gameplay | esp | name colour | gp_esp_name_color |
| gameplay | esp | health bar | gp_esp_health |
| gameplay | esp | bar thickness | gp_esp_health_thickness |
| gameplay | esp | health colour | gp_esp_health_color |
| gameplay | esp | distance | gp_esp_distance_label |
| gameplay | esp | weapon | gp_esp_weapon |
| gameplay | esp | kill / death ratio | gp_esp_kd |
| gameplay | esp | skeleton | gp_esp_skeleton |
| gameplay | esp | visible marker | gp_esp_visible_marker |
| gameplay | esp | invisible marker | gp_esp_invisible_marker |
| gameplay | esp | high kd marker | gp_high_kd |
| gameplay | esp | other player esp | gp_other_esp |
| gameplay | esp | other esp distance | gp_other_esp_distance |
| gameplay | esp_threat | look indicator | gp_look_indicator |
| gameplay | esp_threat | look threshold | gp_look_threshold |
| gameplay | esp_threat | look text colour | gp_look_text_color |
| gameplay | esp_threat | look outline colour | gp_look_outline_color |
| gameplay | esp_chams | chams | gp_chams |
| gameplay | esp_chams | chams style | gp_chams_style |
| gameplay | esp_chams | chams colour | gp_chams_color |
| gameplay | esp_chams | chams intensity | gp_chams_intensity |
| gameplay | esp_chams | chams saturation | gp_chams_saturation |
| gameplay | esp_chams | self chams | gp_self_chams |
| gameplay | esp_chams | self chams colour | gp_self_chams_color |
| gameplay | esp_world | corpse esp | gp_corpse |
| gameplay | esp_world | corpse name | gp_corpse_name |
| gameplay | esp_world | corpse distance | gp_corpse_distance |
| gameplay | esp_world | corpse outline | gp_corpse_outline |
| gameplay | esp_world | corpse colour | gp_corpse_color |
| gameplay | esp_world | corpse outline colour | gp_corpse_outline_color |
| gameplay | esp_world | local corpse | gp_corpse_local |
| gameplay | esp_world | local corpse colour | gp_corpse_local_color |
| gameplay | esp_world | desyncing marker | gp_desyncing |
| gameplay | esp_world | desyncing threshold | gp_desyncing_threshold |
| gameplay | esp_world | desyncing colour | gp_desyncing_color |
| gameplay | esp_world | desyncing outline | gp_desyncing_outline_color |
| gameplay | esp_world | object esp | gp_esp_objects |
| gameplay | esp_world | item finder | gp_item_finder |
| gameplay | esp_world | item finder glow | gp_item_finder_glow |
| gameplay | esp_world | show extractions | gp_show_extractions |
| gameplay | esp_world | show cars | gp_show_cars |
| gameplay | view_camera | fov override | gp_fov |
| gameplay | view_camera | fov value | gp_fov_value |
| gameplay | view_camera | zoom | gp_zoom |
| gameplay | view_camera | zoom value | gp_zoom_value |
| gameplay | view_camera | third person | gp_third_person |
| gameplay | view_camera | third person distance | gp_third_person_distance |
| gameplay | view_camera | aspect ratio | gp_aspect_ratio |
| gameplay | view_camera | vertical ratio | gp_ratio_vertical |
| gameplay | view_camera | horizontal ratio | gp_ratio_horizontal |
| gameplay | view_camera | viewmodel override | gp_viewmodel |
| gameplay | view_camera | weapon colour | gp_viewmodel_color |
| gameplay | view_camera | highlight weapon | gp_viewmodel_highlight |
| gameplay | view_camera | viewmodel offset | gp_viewmodel_offset |
| gameplay | view_camera | offset x | gp_viewmodel_x |
| gameplay | view_camera | offset y | gp_viewmodel_y |
| gameplay | view_camera | offset z | gp_viewmodel_z |
| gameplay | view_camera | visualise pitch | gp_visualize_pitch |
| gameplay | view_fx | crosshair | gp_crosshair |
| gameplay | view_fx | crosshair style | gp_crosshair_style |
| gameplay | view_fx | crosshair size | gp_crosshair_size |
| gameplay | view_fx | crosshair thickness | gp_crosshair_thickness |
| gameplay | view_fx | crosshair colour | gp_crosshair_color |
| gameplay | view_fx | hitmarker | gp_hitmarker |
| gameplay | view_fx | hitmarker colour | gp_hitmarker_color |
| gameplay | view_fx | hitmarker size | gp_hitmarker_size |
| gameplay | view_fx | hit and kill effect | gp_hit_effect |
| gameplay | view_fx | sparkle amount | gp_hit_effect_amount |
| gameplay | view_fx | hit vfx | gp_hit_vfx |
| gameplay | view_fx | particles | gp_hit_vfx_particles |
| gameplay | view_fx | vfx colour | gp_hit_vfx_color |
| gameplay | view_fx | vfx rate | gp_hit_vfx_rate |
| gameplay | view_fx | vfx lifetime | gp_hit_vfx_lifetime |
| gameplay | view_fx | bullet impacts | gp_bullet_impacts |
| gameplay | view_fx | impact material | gp_bullet_material |
| gameplay | view_fx | impact colour | gp_bullet_color |
| gameplay | view_fx | impact lifetime | gp_bullet_lifetime |
| gameplay | view_fx | hit logs | gp_hit_logs |
| gameplay | view_fx | hit sound | gp_hitsound |
| gameplay | view_fx | hit sound volume | gp_hitsound_volume |
| gameplay | world_lighting | skybox | gp_skybox |
| gameplay | world_lighting | time of day | gp_world_time |
| gameplay | world_lighting | clock time | gp_world_time_value |
| gameplay | world_lighting | brightness | gp_world_brightness |
| gameplay | world_lighting | brightness value | gp_world_brightness_value |
| gameplay | world_lighting | ambient | gp_world_ambient |
| gameplay | world_lighting | ambient colour | gp_world_ambient_color |
| gameplay | world_lighting | fog | gp_world_fog |
| gameplay | world_lighting | fog density | gp_world_fog_density |
| gameplay | world_lighting | fog colour | gp_world_fog_color |
| gameplay | world_lighting | bloom | gp_world_bloom |
| gameplay | world_lighting | bloom intensity | gp_world_bloom_intensity |
| gameplay | world_lighting | bloom size | gp_world_bloom_size |
| gameplay | world_lighting | bloom threshold | gp_world_bloom_threshold |
| gameplay | world_lighting | override glare | gp_override_glare |
| gameplay | world_lighting | glare | gp_glare |
| gameplay | world_lighting | override haze | gp_override_haze |
| gameplay | world_lighting | haze | gp_haze |
| gameplay | world_lighting | remove shadows | gp_world_shadows |
| gameplay | world_terrain | remove grass | gp_world_grass |
| gameplay | world_terrain | remove foliage | gp_world_foliage |
| gameplay | world_terrain | remove clouds | gp_no_clouds |
| gameplay | world_terrain | extreme potato mode | gp_potato |
| gameplay | world_terrain | terrain colours | gp_terrain_colours |
| gameplay | world_terrain | grass colour | gp_terrain_grass |
| gameplay | world_terrain | ground colour | gp_terrain_ground |
| gameplay | world_terrain | leafy grass colour | gp_terrain_leafy |
| gameplay | world_terrain | rock colour | gp_terrain_rock |
| gameplay | world_terrain | sand colour | gp_terrain_sand |
| gameplay | hud | screen effect removal | gp_screen_removals |
| gameplay | hud | removals | gp_remove_elements |
| gameplay | hud | override whiz volume | gp_override_whiz |
| gameplay | hud | whiz volume | gp_whiz_volume |
| gameplay | hud | notifiers | gp_notifiers |
| gameplay | hud | session data | gp_session_data |
| gameplay | hud | data elements | gp_data_elements |
| gameplay | hud | spoof client data | gp_spoof_client_data |
| gameplay | hud | server info elements | gp_client_info |
| gameplay | hud | client info removals | gp_client_removals |
| gameplay | hud | hide ui | gp_hide_ui |
| gameplay | hud | hide elements | gp_hide_elements |
| gameplay | move | fly hack | gp_fly |
| gameplay | move | fly speed | gp_fly_horizontal |
| gameplay | move | fly vertical speed | gp_fly_vertical |
| gameplay | move | fly multiplier | gp_fly_multiplier |
| gameplay | move | speed hack | gp_speed |
| gameplay | move | speed | gp_speed_value |
| gameplay | move | jump hack | gp_jump_hack |
| gameplay | move | jump height | gp_jump_height |
| gameplay | move | bunny hop | gp_bunnyhop |
| gameplay | move | long jump | gp_long_jump |
| gameplay | move | forward force | gp_long_jump_forward |
| gameplay | move | upward force | gp_long_jump_upward |
| gameplay | move | cooldown | gp_long_jump_cooldown |
| gameplay | move | gravity | gp_gravity |
| gameplay | move | gravity value | gp_gravity_value |
| gameplay | move | walk on water | gp_jesus |
| gameplay | move | no water physics | gp_no_water_physics |
| gameplay | move | freecam | gp_freecam |
| gameplay | move | freecam speed | gp_freecam_speed |
| gameplay | spoof | no fall damage | gp_no_fall |
| gameplay | spoof | no drowning | gp_no_drown |
| gameplay | spoof | floor clip | gp_floor_clip |
| gameplay | spoof | position spoofer | gp_position_spoofer |
| gameplay | spoof | offset x | gp_position_x |
| gameplay | spoof | offset y | gp_position_y |
| gameplay | spoof | offset z | gp_position_z |
| gameplay | spoof | rotation spoofer | gp_rotation_spoofer |
| gameplay | spoof | roll | gp_rotation_roll |
| gameplay | spoof | pitch | gp_rotation_pitch |
| gameplay | spoof | yaw | gp_rotation_yaw |
| gameplay | spoof | spin rotation | gp_rotation_spin |
| gameplay | spoof | spin speed | gp_rotation_spin_speed |
| gameplay | spoof | custom pitch | gp_custom_pitch |
| gameplay | spoof | pitch value | gp_pitch_value |
| gameplay | spoof | play animation | gp_play_animation |
| gameplay | spoof | animation id | gp_animation_id |
| gameplay | spoof | time position | gp_animation_time |
| gameplay | spoof | animation speed | gp_animation_speed |
| gameplay | spoof | reset character | gp_reset_character |
| gameplay | exploits | tp kill | gp_tp_kill |
| gameplay | exploits | tp kill charge | gp_tp_kill_charge |
| gameplay | exploits | tp kill auto look | gp_tp_kill_auto_look |
| gameplay | exploits | pickup aura | gp_pickup_aura |
| gameplay | exploits | aura range | gp_pickup_aura_range |
| gameplay | exploits | multi use | gp_multi_use |
| gameplay | exploits | use times | gp_multi_use_times |
| gameplay | exploits | remove mines | gp_remove_mines |
| gameplay | exploits | detonation mode | gp_detonation_mode |
| gameplay | exploits | explode landmines | gp_explode_mines |
| gameplay | exploits | uaz spawn type | gp_uaz_spawn_type |
| gameplay | exploits | spawn uaz | gp_spawn_uaz |
| gameplay | exploits | traders | gp_traders |
| gameplay | exploits | teleport traders | gp_teleport_traders |
| gameplay | exploits | unlock traders | gp_unlock_traders |
| gameplay | exploits | unlock all skins | gp_unlock_skins |
| gameplay | exploits | sort inventory | gp_sort_inventory |
| gameplay | exploits | force render | gp_force_render |
| gameplay | util | mod detector | gp_mod_detector |
| gameplay | util | cheater detector | gp_cheat_detector |
| gameplay | util | trash talk | gp_trash_talk |
| gameplay | util | trash talk type | gp_trash_talk_type |
| gameplay | util | trash talk bind | gp_trash_talk_bind |

## backtrack.tech v1.7c (project_delta)

554 controls, 471 of them have an OverTonight equivalent.

| # | Lucky location | Lucky feature | Lucky behaviour | OverTonight equivalent |
| --: | --- | --- | --- | --- |
| 1 | Settings | Menu Accent<br><sub>`accent`</sub> | Labels **Menu Accent** (`accent`). | Config › theming › **menu accent** colourpicker (`theme_accent`) applies one accent colour to the window, glows and highlights. |
| 2 | Settings | Menu Accent<br><sub>`accent`</sub> | Picks the colour of **Menu Accent** (`accent`). | Config › theming › **menu accent** colourpicker (`theme_accent`) applies one accent colour to the window, glows and highlights. |
| 3 | Settings | Contrast<br><sub>`low_contrast`</sub> | Labels **Contrast** (`low_contrast`). | - No Comparison |
| 4 | Settings | Low<br><sub>`low_contrast`</sub> | Picks the colour of **Low** (`low_contrast`). | - No Comparison |
| 5 | Settings | High<br><sub>`high_contrast`</sub> | Picks the colour of **High** (`high_contrast`). | - No Comparison |
| 6 | Settings | Inline<br><sub>`inline`</sub> | Labels **Inline** (`inline`). | - No Comparison |
| 7 | Settings | Inline<br><sub>`inline`</sub> | Picks the colour of **Inline** (`inline`). | - No Comparison |
| 8 | Settings | Outline<br><sub>`outline`</sub> | Labels **Outline** (`outline`). | - No Comparison |
| 9 | Settings | Outline<br><sub>`outline`</sub> | Picks the colour of **Outline** (`outline`). | - No Comparison |
| 10 | Settings | Text Color<br><sub>`text_color`</sub> | Labels **Text Color** (`text_color`). | - No Comparison |
| 11 | Settings | Text Color<br><sub>`text_color`</sub> | Picks the colour of **Text Color** (`text_color`). | - No Comparison |
| 12 | Settings | Text Outline Color<br><sub>`text_outline`</sub> | Picks the colour of **Text Outline Color** (`text_outline`). | - No Comparison |
| 13 | Settings | Glow<br><sub>`glow`</sub> | Labels **Glow** (`glow`). | - No Comparison |
| 14 | Settings | Glow<br><sub>`glow`</sub> | Picks the colour of **Glow** (`glow`). | - No Comparison |
| 15 | Settings | Tweening Style<br><sub>`tweening_style`</sub> | Chooses the **Tweening Style** option (`tweening_style`). | - No Comparison |
| 16 | Settings | Tweening Direction<br><sub>`tweening_direction`</sub> | Chooses the **Tweening Direction** option (`tweening_direction`). | - No Comparison |
| 17 | Settings | Tweening Time<br><sub>`tweening_time`</sub> | Sets the **Tweening Time** value (`tweening_time`). | - No Comparison |
| 18 | Settings | Pointer Design<br><sub>`pointer_design`</sub> | Toggles **Pointer Design** (`pointer_design`). | Config › interface › **custom cursor** toggle swaps the system cursor for the OVX accent dot; the design itself is fixed instead of being pickable. |
| 19 | Settings › Accessibility | UI Bind | Labels **UI Bind**. | Config › interface › **floating keybind list** toggle (`ovx_keybind_list`) shows the floating keybind list. |
| 20 | Settings › Accessibility | (unnamed control) | Binds a key to **(unnamed)**. | - No Comparison |
| 21 | Settings › Accessibility | Keybind List<br><sub>`keybind_list`</sub> | Toggles **Keybind List** (`keybind_list`). | Config › interface › **floating keybind list** toggle (`ovx_keybind_list`) shows the floating keybind list. |
| 22 | Settings › Accessibility | Watermark<br><sub>`watermark`</sub> | Toggles **Watermark** (`watermark`). | Misc › tools › **toggle status bar** button shows or hides the 342×40 status chip (`src/ovx/statusbar.lua`). |
| 23 | Settings › Accessibility / Watermark Options | Watermark Elements<br><sub>`watermark_elements`</sub> | Chooses the **Watermark Elements** option (`watermark_elements`). | Partial: The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`). The element set is fixed, there is no picker to choose it. |
| 24 | Settings | Custom Watermark Text | Labels **Custom Watermark Text**. | - No Comparison |
| 25 | Settings | Custom Watermark<br><sub>`custom_watermark`</sub> | Takes free text for **Custom Watermark** (`custom_watermark`). | - No Comparison |
| 26 | Settings › Accessibility | UI Management<br><sub>`ui_mangement`</sub> | Toggles **UI Management** (`ui_mangement`). | Partial: the OverTonight window is resizable through the patched Vaderpaste library and the navigation rail can be dragged, but there is no single switch that turns the drag and resize behaviour on and off. |
| 27 | Settings › Accessibility | Aero Snap<br><sub>`aero_snap`</sub> | Toggles **Aero Snap** (`aero_snap`). | - No Comparison |
| 28 | Settings › Accessibility | Click Sound Style<br><sub>`click_style`</sub> | Chooses the **Click Sound Style** option (`click_style`). | - No Comparison |
| 29 | Settings › Accessibility | Click Sound Volume<br><sub>`click_volume`</sub> | Sets the **Click Sound Volume** value (`click_volume`). | - No Comparison |
| 30 | Settings › Other | Animation Frequency<br><sub>`animation_frequency`</sub> | Sets the **Animation Frequency** value (`animation_frequency`). | - No Comparison |
| 31 | Settings › Other | Animation Speed<br><sub>`animation_speed`</sub> | Sets the **Animation Speed** value (`animation_speed`). | - No Comparison |
| 32 | Settings › Other | Blur Size<br><sub>`menu_blur_size`</sub> | Sets the **Blur Size** value (`menu_blur_size`). | - No Comparison |
| 33 | Settings › Other | FPS Cap<br><sub>`fps_cap`</sub> | Sets the **FPS Cap** value (`fps_cap`). | - No Comparison |
| 34 | Settings › Other | Copy JobId | Runs the **Copy JobId** action. | - No Comparison |
| 35 | Settings › Other | Copy PlaceId | Runs the **Copy PlaceId** action. | - No Comparison |
| 36 | Settings › Other | Copy Join Script | Runs the **Copy Join Script** action. | - No Comparison |
| 37 | Settings › Other | Test Notification | Runs the **Test Notification** action. | Partial: OverTonight has the same corner notification system (`OVX.notify`), but no button that fires a sample notification. |
| 38 | Settings › Other | Test Flashing Notification | Runs the **Test Flashing Notification** action. | Partial: OverTonight has the same corner notification system (`OVX.notify`), but no button that fires a sample flashing notification. |
| 39 | Settings › Other | Rejoin Server | Runs the **Rejoin Server** action. | - No Comparison |
| 40 | Settings | config_name_text_box<br><sub>`config_name_text_box`</sub> | Takes free text for **config_name_text_box** (`config_name_text_box`). | - No Comparison |
| 41 | Settings | Create | Runs the **Create** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 42 | Settings | Delete | Runs the **Delete** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 43 | Settings | Load | Runs the **Load** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 44 | Settings | Save | Runs the **Save** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 45 | Settings | Refresh Configurations | Runs the **Refresh Configurations** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 46 | Settings | Unload Configuration | Runs the **Unload Configuration** action. | Partial: Config › quick actions › **restore defaults** resets every setting to its default, which is the closest equivalent to dropping the loaded configuration. |
| 47 | Settings | Unload | Runs the **Unload** action. | Config › quick actions › **unload everything** button (also in Misc › about) tears the whole runtime down (`OVX.unload()`). |
| 48 | Settings | Priority<br><sub>`PLAYERLIST_DROPDOWN`</sub> | Chooses the **Priority** option (`PLAYERLIST_DROPDOWN`). | Partial: Config › interface › **player list** toggle shows the floating player list, but the entries are not sortable by priority. |
| 49 | Settings | Clear Output | Runs the **Clear Output** action. | - No Comparison |
| 50 | Settings | Override Keybind | Labels **Override Keybind**. | - No Comparison |
| 51 | Settings | (unnamed control) | Binds a key to **(unnamed)**. | - No Comparison |
| 52 | Settings | Override Value | Sets the **Override Value** value. | - No Comparison |
| 53 | Settings | (unnamed control) | Chooses the **(unnamed)** option. | - No Comparison |
| 54 | Settings | Copy | Runs the **Copy** action. | - No Comparison |
| 55 | Settings | Paste | Runs the **Paste** action. | - No Comparison |
| 56 | Settings | Search | Takes free text for **Search**. | Config › quick actions › **search settings** button (`F`) opens the search overlay. |
| 57 | Settings |   | Labels ** **. | - No Comparison |
| 58 | Settings |   | Labels ** **. | - No Comparison |
| 59 | Players › ESP | ESP Enabled | Toggles **ESP Enabled**. | gameplay — player esp, render distance, font |
| 60 | Players › ESP | Render Distance | Sets the **Render Distance** value. | gameplay — player esp, render distance, font |
| 61 | Players › ESP | (unnamed control) | Binds a key to **(unnamed)**. | - No Comparison |
| 62 | Players › ESP | Bounding Box | Toggles **Bounding Box**. | gameplay — box, box outline, box fill, box colour |
| 63 | Players › ESP | Color | Labels **Color**. | gameplay — box, box outline, box fill, box colour |
| 64 | Players › ESP | Gradient Top | Picks the colour of **Gradient Top**. | gameplay — box, box outline, box fill, box colour |
| 65 | Players › ESP | Gradient Bottom | Picks the colour of **Gradient Bottom**. | gameplay — box, box outline, box fill, box colour |
| 66 | Players › ESP | (unnamed control) | Sets the **(unnamed)** value. | gameplay — box, box outline, box fill, box colour |
| 67 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — box, box outline, box fill, box colour |
| 68 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — box, box outline, box fill, box colour |
| 69 | Players › ESP | Glow | Toggles **Glow**. | gameplay — box, box outline, box fill, box colour |
| 70 | Players › ESP | Gradient Top | Picks the colour of **Gradient Top**. | gameplay — box, box outline, box fill, box colour |
| 71 | Players › ESP | Gradient Bottom | Picks the colour of **Gradient Bottom**. | gameplay — box, box outline, box fill, box colour |
| 72 | Players › ESP | Fill | Toggles **Fill**. | gameplay — box, box outline, box fill, box colour |
| 73 | Players › ESP | Gradient Top | Picks the colour of **Gradient Top**. | gameplay — box, box outline, box fill, box colour |
| 74 | Players › ESP | Gradient Bottom | Picks the colour of **Gradient Bottom**. | gameplay — box, box outline, box fill, box colour |
| 75 | Players › ESP | (unnamed control) | Sets the **(unnamed)** value. | gameplay — box, box outline, box fill, box colour |
| 76 | Players › ESP | Health Bar | Toggles **Health Bar**. | gameplay — health bar, bar thickness, health colour |
| 77 | Players › ESP | Color | Labels **Color**. | gameplay — health bar, bar thickness, health colour |
| 78 | Players › ESP | Color 1 | Picks the colour of **Color 1**. | gameplay — health bar, bar thickness, health colour |
| 79 | Players › ESP | Color 2 | Picks the colour of **Color 2**. | gameplay — health bar, bar thickness, health colour |
| 80 | Players › ESP | Color 3 | Picks the colour of **Color 3**. | gameplay — health bar, bar thickness, health colour |
| 81 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — health bar, bar thickness, health colour |
| 82 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — health bar, bar thickness, health colour |
| 83 | Players › ESP | Glow | Toggles **Glow**. | gameplay — health bar, bar thickness, health colour |
| 84 | Players › ESP | Color 1 | Picks the colour of **Color 1**. | gameplay — health bar, bar thickness, health colour |
| 85 | Players › ESP | Color 2 | Picks the colour of **Color 2**. | gameplay — health bar, bar thickness, health colour |
| 86 | Players › ESP | Color 3 | Picks the colour of **Color 3**. | gameplay — health bar, bar thickness, health colour |
| 87 | Players › ESP | Background | Toggles **Background**. | gameplay — health bar, bar thickness, health colour |
| 88 | Players › ESP | Color 1 | Picks the colour of **Color 1**. | gameplay — health bar, bar thickness, health colour |
| 89 | Players › ESP | Color 2 | Picks the colour of **Color 2**. | gameplay — health bar, bar thickness, health colour |
| 90 | Players › ESP | Color 3 | Picks the colour of **Color 3**. | gameplay — health bar, bar thickness, health colour |
| 91 | Players › ESP | Health Flag | Toggles **Health Flag**. | gameplay — health bar, bar thickness, health colour |
| 92 | Players › ESP | Damaged Only | Toggles **Damaged Only**. | gameplay — health bar, bar thickness, health colour |
| 93 | Players › ESP | Position | Chooses the **Position** option. | gameplay — health bar, bar thickness, health colour |
| 94 | Players › ESP | Font | Chooses the **Font** option. | gameplay — health bar, bar thickness, health colour |
| 95 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — health bar, bar thickness, health colour |
| 96 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — health bar, bar thickness, health colour |
| 97 | Players › ESP | Text Color | Picks the colour of **Text Color**. | gameplay — health bar, bar thickness, health colour |
| 98 | Players › ESP | Gradient Layers | Sets the **Gradient Layers** value. | gameplay — health bar, bar thickness, health colour |
| 99 | Players › ESP | Thickness | Sets the **Thickness** value. | gameplay — health bar, bar thickness, health colour |
| 100 | Players › ESP | Animate | Toggles **Animate**. | gameplay — health bar, bar thickness, health colour |
| 101 | Players › ESP | (unnamed control) | Sets the **(unnamed)** value. | gameplay — health bar, bar thickness, health colour |
| 102 | Players › ESP | Easing Style | Chooses the **Easing Style** option. | gameplay — health bar, bar thickness, health colour |
| 103 | Players › ESP | Direction | Chooses the **Direction** option. | gameplay — health bar, bar thickness, health colour |
| 104 | Players › ESP | Name | Toggles **Name**. | gameplay — name, name colour |
| 105 | Players › ESP | Font | Chooses the **Font** option. | gameplay — name, name colour |
| 106 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — name, name colour |
| 107 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — name, name colour |
| 108 | Players › ESP | Text Color | Picks the colour of **Text Color**. | gameplay — name, name colour |
| 109 | Players › ESP | Distance | Toggles **Distance**. | gameplay — distance |
| 110 | Players › ESP | Font | Chooses the **Font** option. | gameplay — distance |
| 111 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — distance |
| 112 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — distance |
| 113 | Players › ESP | Text Color | Picks the colour of **Text Color**. | gameplay — distance |
| 114 | Players › ESP | Weapon | Toggles **Weapon**. | gameplay — weapon |
| 115 | Players › ESP | Icon | Toggles **Icon**. | gameplay — weapon |
| 116 | Players › ESP | Image Color | Picks the colour of **Image Color**. | gameplay — weapon |
| 117 | Players › ESP | Size | Sets the **Size** value. | gameplay — weapon |
| 118 | Players › ESP | Sampling | Chooses the **Sampling** option. | gameplay — weapon |
| 119 | Players › ESP | Font | Chooses the **Font** option. | gameplay — weapon |
| 120 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — weapon |
| 121 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — weapon |
| 122 | Players › ESP | Text Color | Picks the colour of **Text Color**. | gameplay — weapon |
| 123 | Players › ESP | KD | Toggles **KD**. | gameplay — skeleton |
| 124 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — skeleton |
| 125 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — skeleton |
| 126 | Players › ESP | Text Color | Picks the colour of **Text Color**. | gameplay — skeleton |
| 127 | Players › ESP | Invisible | Toggles **Invisible**. | gameplay — invisible marker |
| 128 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — invisible marker |
| 129 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — invisible marker |
| 130 | Players › ESP | Text Color | Picks the colour of **Text Color**. | gameplay — invisible marker |
| 131 | Players › ESP | Desyncing | Toggles **Desyncing**. | gameplay — desyncing marker, desyncing threshold, desyncing colour, desyncing outline |
| 132 | Players › ESP | Threshold | Sets the **Threshold** value. | gameplay — desyncing marker, desyncing threshold, desyncing colour, desyncing outline |
| 133 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — desyncing marker, desyncing threshold, desyncing colour, desyncing outline |
| 134 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — desyncing marker, desyncing threshold, desyncing colour, desyncing outline |
| 135 | Players › ESP | Text Color | Picks the colour of **Text Color**. | gameplay — desyncing marker, desyncing threshold, desyncing colour, desyncing outline |
| 136 | Players › ESP | Visible | Toggles **Visible**. | gameplay — visible marker |
| 137 | Players › ESP | Render Outline | Toggles **Render Outline**. | gameplay — visible marker |
| 138 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — visible marker |
| 139 | Players › ESP | Text Color | Picks the colour of **Text Color**. | gameplay — visible marker |
| 140 | Players › ESP | Flag Font | Chooses the **Flag Font** option. | gameplay — health bar, bar thickness, health colour |
| 141 | Players › ESP | Chams | Toggles **Chams**. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 142 | Players › ESP | Cham Color | Picks the colour of **Cham Color**. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 143 | Players › ESP | Glow Chams | Toggles **Glow Chams**. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 144 | Players › ESP | Type | Chooses the **Type** option. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 145 | Players › ESP | Intensity | Sets the **Intensity** value. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 146 | Players › ESP | Cham Color | Picks the colour of **Cham Color**. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 147 | Players › ESP | Highlight Chams | Toggles **Highlight Chams**. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 148 | Players › ESP | Type | Chooses the **Type** option. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 149 | Players › ESP | Fill Color | Picks the colour of **Fill Color**. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 150 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 151 | Combat › Aiming | Silent Aim<br><sub>`silent_aim`</sub> | Toggles **Silent Aim** (`silent_aim`). | gameplay — silent aim, hit part, random hit part, fov check, fov radius, hit chance, wall check, wallbang, corner shot, corner distance, dead check, maximum distance |
| 152 | Combat › Aiming / Silent Aim Options | Force Hit<br><sub>`force_hit`</sub> | Toggles **Force Hit** (`force_hit`). | gameplay — instant hit |
| 153 | Combat | Force Hit<br><sub>`force_hit_bind`</sub> | Binds a key to **Force Hit** (`force_hit_bind`). | - No Comparison |
| 154 | Combat | Target Friendlies<br><sub>`target_friends`</sub> | Toggles **Target Friendlies** (`target_friends`). | gameplay — target friendlies, prioritise enemies, target sorting |
| 155 | Combat | Target Friendlies<br><sub>`target_friends_bind`</sub> | Binds a key to **Target Friendlies** (`target_friends_bind`). | - No Comparison |
| 156 | Combat | Prioritize Enemies<br><sub>`prioritize_enemies`</sub> | Toggles **Prioritize Enemies** (`prioritize_enemies`). | gameplay — target friendlies, prioritise enemies, target sorting |
| 157 | Combat | Prioritize Enemies<br><sub>`prioritize_enemies_bind`</sub> | Binds a key to **Prioritize Enemies** (`prioritize_enemies_bind`). | - No Comparison |
| 158 | Combat | Target Sorting Type<br><sub>`target_sorting`</sub> | Chooses the **Target Sorting Type** option (`target_sorting`). | gameplay — target friendlies, prioritise enemies, target sorting |
| 159 | Combat | Target Players<br><sub>`target_players`</sub> | Toggles **Target Players** (`target_players`). | gameplay — target friendlies, prioritise enemies, target sorting |
| 160 | Combat | Target Players<br><sub>`target_players_bind`</sub> | Binds a key to **Target Players** (`target_players_bind`). | - No Comparison |
| 161 | Combat | Target AI<br><sub>`target_ai`</sub> | Toggles **Target AI** (`target_ai`). | gameplay — target ai, target helicopter |
| 162 | Combat | Target AI<br><sub>`target_ai_bind`</sub> | Binds a key to **Target AI** (`target_ai_bind`). | - No Comparison |
| 163 | Combat | Target MI24V Helicopter<br><sub>`target_heli`</sub> | Toggles **Target MI24V Helicopter** (`target_heli`). | gameplay — target ai, target helicopter |
| 164 | Combat | Target MI24V<br><sub>`target_heli_bind`</sub> | Binds a key to **Target MI24V** (`target_heli_bind`). | - No Comparison |
| 165 | Combat | Silent Aim<br><sub>`silent_aim_bind`</sub> | Binds a key to **Silent Aim** (`silent_aim_bind`). | - No Comparison |
| 166 | Combat › Aiming | Aim Assist<br><sub>`aim_assist`</sub> | Toggles **Aim Assist** (`aim_assist`). | gameplay — aim assist, aim assist method, aim assist smoothing, aim assist bind |
| 167 | Combat › Aiming / Aim Assist Options | Method<br><sub>`aim_assist_method`</sub> | Chooses the **Method** option (`aim_assist_method`). | gameplay — aim assist, aim assist method, aim assist smoothing, aim assist bind |
| 168 | Combat | Smoothing<br><sub>`aim_assist_smoothing`</sub> | Sets the **Smoothing** value (`aim_assist_smoothing`). | gameplay — aim assist, aim assist method, aim assist smoothing, aim assist bind |
| 169 | Combat | Aim Assist<br><sub>`aim_assist_bind`</sub> | Binds a key to **Aim Assist** (`aim_assist_bind`). | - No Comparison |
| 170 | Combat › Aiming | Auto Shoot<br><sub>`auto_shoot`</sub> | Toggles **Auto Shoot** (`auto_shoot`). | gameplay — auto shoot, auto shoot delay, shoot on corner shot |
| 171 | Combat › Aiming / Auto Shoot Options | Delay<br><sub>`auto_shoot_delay`</sub> | Sets the **Delay** value (`auto_shoot_delay`). | gameplay — auto shoot, auto shoot delay, shoot on corner shot |
| 172 | Combat | Scan Rate<br><sub>`auto_shoot_rate`</sub> | Sets the **Scan Rate** value (`auto_shoot_rate`). | gameplay — auto shoot, auto shoot delay, shoot on corner shot |
| 173 | Combat | Auto Shoot<br><sub>`auto_shoot_bind`</sub> | Binds a key to **Auto Shoot** (`auto_shoot_bind`). | - No Comparison |
| 174 | Combat › Aiming | Wall Check<br><sub>`wall_check`</sub> | Toggles **Wall Check** (`wall_check`). | gameplay — wall check, wallbang |
| 175 | Combat | Wall Check<br><sub>`wall_check_bind`</sub> | Binds a key to **Wall Check** (`wall_check_bind`). | - No Comparison |
| 176 | Combat › Aiming | Dead Check<br><sub>`dead_check`</sub> | Toggles **Dead Check** (`dead_check`). | gameplay — dead check, maximum distance |
| 177 | Combat | Dead Check<br><sub>`dead_check_bind`</sub> | Binds a key to **Dead Check** (`dead_check_bind`). | - No Comparison |
| 178 | Combat › Aiming | Distance Check<br><sub>`distance_check`</sub> | Toggles **Distance Check** (`distance_check`). | gameplay — dead check, maximum distance |
| 179 | Combat › Aiming / Distance Check Options | Maximum Distance<br><sub>`distance_check_value`</sub> | Sets the **Maximum Distance** value (`distance_check_value`). | gameplay — dead check, maximum distance |
| 180 | Combat | Distance Check<br><sub>`distance_check_bind`</sub> | Binds a key to **Distance Check** (`distance_check_bind`). | - No Comparison |
| 181 | Combat › Aiming | Use FOV<br><sub>`use_fov`</sub> | Toggles **Use FOV** (`use_fov`). | gameplay — fov check, fov radius |
| 182 | Combat | Use FOV<br><sub>`use_fov_bind`</sub> | Binds a key to **Use FOV** (`use_fov_bind`). | - No Comparison |
| 183 | Combat › Aiming | FOV Radius<br><sub>`fov_radius`</sub> | Sets the **FOV Radius** value (`fov_radius`). | gameplay — fov check, fov radius |
| 184 | Combat › Aiming | Hitchance<br><sub>`hit_chance`</sub> | Sets the **Hitchance** value (`hit_chance`). | gameplay — hit chance |
| 185 | Combat › Aiming | Hitboxes<br><sub>`hitboxes`</sub> | Chooses the **Hitboxes** option (`hitboxes`). | gameplay — hit part, random hit part |
| 186 | Combat › Visualization | Target Indicator<br><sub>`target_indicator`</sub> | Toggles **Target Indicator** (`target_indicator`). | gameplay — target indicator, target line, indicator colour |
| 187 | Combat › Visualization / Indicator Options | Delay<br><sub>`indicator_delay`</sub> | Sets the **Delay** value (`indicator_delay`). | gameplay — target indicator, target line, indicator colour |
| 188 | Combat | Animate<br><sub>`animate_indicator`</sub> | Toggles **Animate** (`animate_indicator`). | gameplay — target indicator, target line, indicator colour |
| 189 | Combat | indicator_time<br><sub>`indicator_time`</sub> | Sets the **indicator_time** value (`indicator_time`). | gameplay — target indicator, target line, indicator colour |
| 190 | Combat | Easing Style<br><sub>`indicator_style`</sub> | Chooses the **Easing Style** option (`indicator_style`). | gameplay — target indicator, target line, indicator colour |
| 191 | Combat | Direction<br><sub>`indicator_direction`</sub> | Chooses the **Direction** option (`indicator_direction`). | gameplay — target indicator, target line, indicator colour |
| 192 | Combat | High<br><sub>`indicator_high`</sub> | Picks the colour of **High** (`indicator_high`). | gameplay — target indicator, target line, indicator colour |
| 193 | Combat | Low<br><sub>`indicator_low`</sub> | Picks the colour of **Low** (`indicator_low`). | gameplay — target indicator, target line, indicator colour |
| 194 | Combat › Visualization | Inventory Viewer<br><sub>`inventory_viewer`</sub> | Toggles **Inventory Viewer** (`inventory_viewer`). | gameplay — inventory viewer |
| 195 | Combat › Visualization / Inventory Viewer Options | Colors<br><sub>`section_title_color`</sub> | Labels **Colors** (`section_title_color`). | gameplay — inventory viewer |
| 196 | Combat › Visualization / Inventory Viewer Options | Section Title Color<br><sub>`section_title_color`</sub> | Picks the colour of **Section Title Color** (`section_title_color`). | gameplay — inventory viewer |
| 197 | Combat | Attachment Color<br><sub>`attachment_color`</sub> | Picks the colour of **Attachment Color** (`attachment_color`). | gameplay — inventory viewer |
| 198 | Combat | Stack Color<br><sub>`stack_color`</sub> | Picks the colour of **Stack Color** (`stack_color`). | gameplay — inventory viewer |
| 199 | Combat | Item Name Color<br><sub>`item_name_color`</sub> | Picks the colour of **Item Name Color** (`item_name_color`). | gameplay — inventory viewer |
| 200 | Combat | Amount Color<br><sub>`amount_color`</sub> | Picks the colour of **Amount Color** (`amount_color`). | gameplay — inventory viewer |
| 201 | Combat | Inventory Sections<br><sub>`inventory_viewer_sections`</sub> | Chooses the **Inventory Sections** option (`inventory_viewer_sections`). | gameplay — inventory viewer |
| 202 | Combat | Delay<br><sub>`inventory_viewer_delay`</sub> | Sets the **Delay** value (`inventory_viewer_delay`). | gameplay — inventory viewer |
| 203 | Combat | Inventory Viewer<br><sub>`inventory_viewer_bind`</sub> | Binds a key to **Inventory Viewer** (`inventory_viewer_bind`). | - No Comparison |
| 204 | Combat › Visualization | Enable FOV<br><sub>`fov_enabled`</sub> | Toggles **Enable FOV** (`fov_enabled`). | gameplay — fov check, fov radius |
| 205 | Combat › Visualization / FOV Options | Thickness<br><sub>`fov_thickness`</sub> | Sets the **Thickness** value (`fov_thickness`). | gameplay — fov check, fov radius |
| 206 | Combat | Outline<br><sub>`fov_outline`</sub> | Toggles **Outline** (`fov_outline`). | gameplay — fov check, fov radius |
| 207 | Combat | Outline Color<br><sub>`fov_outline_color`</sub> | Picks the colour of **Outline Color** (`fov_outline_color`). | gameplay — fov check, fov radius |
| 208 | Combat | FOV Fill<br><sub>`fov_fill`</sub> | Toggles **FOV Fill** (`fov_fill`). | gameplay — fov check, fov radius |
| 209 | Combat | Gradient Color Left<br><sub>`fov_fill_gradient_left`</sub> | Picks the colour of **Gradient Color Left** (`fov_fill_gradient_left`). | gameplay — fov check, fov radius |
| 210 | Combat | Gradient Color Right<br><sub>`fov_fill_gradient_right`</sub> | Picks the colour of **Gradient Color Right** (`fov_fill_gradient_right`). | gameplay — fov check, fov radius |
| 211 | Combat | Glow<br><sub>`fov_glow`</sub> | Toggles **Glow** (`fov_glow`). | gameplay — fov check, fov radius |
| 212 | Combat | Gradient Color Left<br><sub>`fov_fill_glow_gradient_left`</sub> | Picks the colour of **Gradient Color Left** (`fov_fill_glow_gradient_left`). | gameplay — fov check, fov radius |
| 213 | Combat | Gradient Color Right<br><sub>`fov_fill_glow_gradient_right`</sub> | Picks the colour of **Gradient Color Right** (`fov_fill_glow_gradient_right`). | gameplay — fov check, fov radius |
| 214 | Combat | Spin<br><sub>`fov_spin`</sub> | Toggles **Spin** (`fov_spin`). | gameplay — fov check, fov radius |
| 215 | Combat | fov_spin_speed<br><sub>`fov_spin_speed`</sub> | Sets the **fov_spin_speed** value (`fov_spin_speed`). | gameplay — fov check, fov radius |
| 216 | Combat | Gradient Color Left<br><sub>`fov_gradient_left`</sub> | Picks the colour of **Gradient Color Left** (`fov_gradient_left`). | gameplay — fov check, fov radius |
| 217 | Combat | Gradient Color Right<br><sub>`fov_gradient_right`</sub> | Picks the colour of **Gradient Color Right** (`fov_gradient_right`). | gameplay — fov check, fov radius |
| 218 | Combat › Visualization | Enable Snapline<br><sub>`snapline_enabled`</sub> | Toggles **Enable Snapline** (`snapline_enabled`). | gameplay — snapline, snapline thickness, snapline colour, snapline colour 2 |
| 219 | Combat › Visualization / Snapline Options | Outline<br><sub>`snapline_outline`</sub> | Toggles **Outline** (`snapline_outline`). | gameplay — snapline, snapline thickness, snapline colour, snapline colour 2 |
| 220 | Combat | Outline Color<br><sub>`snapline_outline_color`</sub> | Picks the colour of **Outline Color** (`snapline_outline_color`). | gameplay — snapline, snapline thickness, snapline colour, snapline colour 2 |
| 221 | Combat | Thickness<br><sub>`snapline_thickness`</sub> | Sets the **Thickness** value (`snapline_thickness`). | gameplay — snapline, snapline thickness, snapline colour, snapline colour 2 |
| 222 | Combat | Gradient Color Mouse<br><sub>`snapline_gradient_mouse`</sub> | Picks the colour of **Gradient Color Mouse** (`snapline_gradient_mouse`). | gameplay — snapline, snapline thickness, snapline colour, snapline colour 2 |
| 223 | Combat | Gradient Color Target<br><sub>`snapline_gradient_target`</sub> | Picks the colour of **Gradient Color Target** (`snapline_gradient_target`). | gameplay — snapline, snapline thickness, snapline colour, snapline colour 2 |
| 224 | Combat › Visualization | Override Headshot Hitsound<br><sub>`enable_head_hitsound`</sub> | Toggles **Override Headshot Hitsound** (`enable_head_hitsound`). | gameplay — hit sound, hit sound volume |
| 225 | Combat › Visualization / Hitsound Options | Sound<br><sub>`head_hitsound_type`</sub> | Chooses the **Sound** option (`head_hitsound_type`). | gameplay — hit sound, hit sound volume |
| 226 | Combat | Volume<br><sub>`head_hitsound_volume`</sub> | Sets the **Volume** value (`head_hitsound_volume`). | gameplay — hit sound, hit sound volume |
| 227 | Combat | Pitch<br><sub>`head_hitsound_pitch`</sub> | Sets the **Pitch** value (`head_hitsound_pitch`). | gameplay — hit sound, hit sound volume |
| 228 | Combat › Visualization | Override Body Hitsound<br><sub>`enable_body_hitsound`</sub> | Toggles **Override Body Hitsound** (`enable_body_hitsound`). | gameplay — hit sound, hit sound volume |
| 229 | Combat › Visualization / Hitsound Options | Sound<br><sub>`body_hitsound_type`</sub> | Chooses the **Sound** option (`body_hitsound_type`). | gameplay — hit sound, hit sound volume |
| 230 | Combat | Volume<br><sub>`body_hitsound_volume`</sub> | Sets the **Volume** value (`body_hitsound_volume`). | gameplay — hit sound, hit sound volume |
| 231 | Combat | Pitch<br><sub>`body_hitsound_pitch`</sub> | Sets the **Pitch** value (`body_hitsound_pitch`). | gameplay — hit sound, hit sound volume |
| 232 | Combat › Visualization | Override Killsound<br><sub>`enable_kill_sound`</sub> | Toggles **Override Killsound** (`enable_kill_sound`). | gameplay — hit sound, hit sound volume |
| 233 | Combat › Visualization / Killsound Options | Sound<br><sub>`killsound_type`</sub> | Chooses the **Sound** option (`killsound_type`). | gameplay — hit sound, hit sound volume |
| 234 | Combat | Volume<br><sub>`killsound_volume`</sub> | Sets the **Volume** value (`killsound_volume`). | gameplay — hit sound, hit sound volume |
| 235 | Combat | Pitch<br><sub>`killsound_pitch`</sub> | Sets the **Pitch** value (`killsound_pitch`). | gameplay — hit sound, hit sound volume |
| 236 | Combat › Visualization | Override Shoot Sound<br><sub>`enable_custom_shoot_sound`</sub> | Toggles **Override Shoot Sound** (`enable_custom_shoot_sound`). | gameplay — hit sound, hit sound volume |
| 237 | Combat › Visualization / Shoot Sound Options | Type<br><sub>`shoot_sound_type`</sub> | Chooses the **Type** option (`shoot_sound_type`). | gameplay — hit sound, hit sound volume |
| 238 | Combat | Volume<br><sub>`shoot_sound_volume`</sub> | Sets the **Volume** value (`shoot_sound_volume`). | gameplay — hit sound, hit sound volume |
| 239 | Combat | Pitch<br><sub>`shoot_sound_pitch`</sub> | Sets the **Pitch** value (`shoot_sound_pitch`). | gameplay — hit sound, hit sound volume |
| 240 | Combat › Visualization | Bullet Tracers<br><sub>`enable_bullet_tracers`</sub> | Toggles **Bullet Tracers** (`enable_bullet_tracers`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 241 | Combat › Visualization / Bullet Tracer Options | Texture<br><sub>`bullet_tracer_texture`</sub> | Chooses the **Texture** option (`bullet_tracer_texture`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 242 | Combat | Texture Speed<br><sub>`bullet_tracer_texture_speed`</sub> | Sets the **Texture Speed** value (`bullet_tracer_texture_speed`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 243 | Combat | Randomize Curve<br><sub>`randomize_curve`</sub> | Toggles **Randomize Curve** (`randomize_curve`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 244 | Combat | Curve Close<br><sub>`curve_1`</sub> | Sets the **Curve Close** value (`curve_1`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 245 | Combat | Curve Far<br><sub>`curve_2`</sub> | Sets the **Curve Far** value (`curve_2`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 246 | Combat | Curve Segments<br><sub>`curve_segments`</sub> | Sets the **Curve Segments** value (`curve_segments`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 247 | Combat | Width<br><sub>`bullet_tracer_width`</sub> | Sets the **Width** value (`bullet_tracer_width`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 248 | Combat | Lifetime<br><sub>`bullet_tracer_lifetime`</sub> | Sets the **Lifetime** value (`bullet_tracer_lifetime`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 249 | Combat | Color 1<br><sub>`bullet_tracer_color_1`</sub> | Picks the colour of **Color 1** (`bullet_tracer_color_1`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 250 | Combat | Color 2<br><sub>`bullet_tracer_color_2`</sub> | Picks the colour of **Color 2** (`bullet_tracer_color_2`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 251 | Combat › Visualization | Hitmarkers<br><sub>`enable_hitmarkers`</sub> | Toggles **Hitmarkers** (`enable_hitmarkers`). | gameplay — hitmarker, hitmarker colour, hitmarker size |
| 252 | Combat › Visualization / Hitmarker Options | Outline<br><sub>`hitmarker_outline`</sub> | Toggles **Outline** (`hitmarker_outline`). | gameplay — hitmarker, hitmarker colour, hitmarker size |
| 253 | Combat | Outline Color<br><sub>`hitmarker_outline_color`</sub> | Picks the colour of **Outline Color** (`hitmarker_outline_color`). | gameplay — hitmarker, hitmarker colour, hitmarker size |
| 254 | Combat | Image<br><sub>`hitmarker_image`</sub> | Chooses the **Image** option (`hitmarker_image`). | gameplay — hitmarker, hitmarker colour, hitmarker size |
| 255 | Combat | Lifetime<br><sub>`hitmarker_lifetime`</sub> | Sets the **Lifetime** value (`hitmarker_lifetime`). | gameplay — hitmarker, hitmarker colour, hitmarker size |
| 256 | Combat | Instance Color<br><sub>`hitmarker_color`</sub> | Picks the colour of **Instance Color** (`hitmarker_color`). | gameplay — hitmarker, hitmarker colour, hitmarker size |
| 257 | Combat › Visualization | Bullet Impacts<br><sub>`enable_bullet_impacts`</sub> | Toggles **Bullet Impacts** (`enable_bullet_impacts`). | gameplay — bullet impacts, impact material, impact colour, impact lifetime |
| 258 | Combat › Visualization / Bullet Impact Options | Material<br><sub>`bullet_impact_material`</sub> | Chooses the **Material** option (`bullet_impact_material`). | gameplay — bullet impacts, impact material, impact colour, impact lifetime |
| 259 | Combat | Lifetime<br><sub>`bullet_impact_lifetime`</sub> | Sets the **Lifetime** value (`bullet_impact_lifetime`). | gameplay — bullet impacts, impact material, impact colour, impact lifetime |
| 260 | Combat | Instance Color<br><sub>`bullet_impact_color`</sub> | Picks the colour of **Instance Color** (`bullet_impact_color`). | gameplay — bullet impacts, impact material, impact colour, impact lifetime |
| 261 | Combat › Visualization | Hit VFX<br><sub>`enable_hit_vfx`</sub> | Toggles **Hit VFX** (`enable_hit_vfx`). | gameplay — hit vfx, particles, vfx colour, vfx rate, vfx lifetime |
| 262 | Combat › Visualization / Hit VFX Options | Particles<br><sub>`hit_vfx_texture`</sub> | Chooses the **Particles** option (`hit_vfx_texture`). | gameplay — hit vfx, particles, vfx colour, vfx rate, vfx lifetime |
| 263 | Combat | Rate<br><sub>`hit_vfx_rate`</sub> | Sets the **Rate** value (`hit_vfx_rate`). | gameplay — hit vfx, particles, vfx colour, vfx rate, vfx lifetime |
| 264 | Combat | Lifetime<br><sub>`hit_vfx_lifetime`</sub> | Sets the **Lifetime** value (`hit_vfx_lifetime`). | gameplay — hit vfx, particles, vfx colour, vfx rate, vfx lifetime |
| 265 | Combat | VFX Color<br><sub>`hit_vfx_color`</sub> | Picks the colour of **VFX Color** (`hit_vfx_color`). | gameplay — hit vfx, particles, vfx colour, vfx rate, vfx lifetime |
| 266 | Combat › Weapon Modifications | Instant Aim<br><sub>`instant_aim`</sub> | Toggles **Instant Aim** (`instant_aim`). | gameplay — instant aim |
| 267 | Combat › Weapon Modifications | Instant Bullet<br><sub>`instant_bullet`</sub> | Toggles **Instant Bullet** (`instant_bullet`). | gameplay — instant bullet |
| 268 | Combat › Weapon Modifications | Instant Equip<br><sub>`instant_equip`</sub> | Toggles **Instant Equip** (`instant_equip`). | gameplay — instant equip |
| 269 | Combat › Weapon Modifications | Instant Lean<br><sub>`instant_lean`</sub> | Toggles **Instant Lean** (`instant_lean`). | gameplay — instant lean |
| 270 | Combat › Weapon Modifications | No Bobbing<br><sub>`no_bobbing`</sub> | Toggles **No Bobbing** (`no_bobbing`). | gameplay — no gun bob |
| 271 | Combat › Weapon Modifications | No Recoil<br><sub>`no_recoil`</sub> | Toggles **No Recoil** (`no_recoil`). | gameplay — no recoil |
| 272 | Combat › Weapon Modifications | No Sway<br><sub>`no_sway`</sub> | Toggles **No Sway** (`no_sway`). | gameplay — no gun bob |
| 273 | Combat › Weapon Modifications | Remove Muzzle Effects<br><sub>`remove_muzzle_effects`</sub> | Toggles **Remove Muzzle Effects** (`remove_muzzle_effects`). | gameplay — remove muzzle flash |
| 274 | Combat › Weapon Modifications | Remove Obstructions<br><sub>`remove_obstructions`</sub> | Toggles **Remove Obstructions** (`remove_obstructions`). | gameplay — remove obstructions |
| 275 | Combat › Weapon Modifications | Remove Sprinting Animation<br><sub>`remove_sprinting_animation`</sub> | Toggles **Remove Sprinting Animation** (`remove_sprinting_animation`). | gameplay — remove sprint animation |
| 276 | Combat › Weapon Modifications | Remove Spread<br><sub>`remove_spread`</sub> | Toggles **Remove Spread** (`remove_spread`). | gameplay — no spread |
| 277 | Combat › Weapon Modifications | Unlock Firemodes<br><sub>`unlock_firemodes`</sub> | Toggles **Unlock Firemodes** (`unlock_firemodes`). | gameplay — unlock fire modes |
| 278 | Combat › Weapon Modifications | Double Tap<br><sub>`double_tap`</sub> | Toggles **Double Tap** (`double_tap`). | gameplay — double tap |
| 279 | Combat | Double Tap<br><sub>`double_tap_bind`</sub> | Binds a key to **Double Tap** (`double_tap_bind`). | - No Comparison |
| 280 | Combat › Weapon Modifications | Rapid Fire<br><sub>`rapid_fire`</sub> | Toggles **Rapid Fire** (`rapid_fire`). | gameplay — rapid fire, shots per second |
| 281 | Combat › Weapon Modifications / Rapid Fire Options | Fire Rate<br><sub>`fire_rate`</sub> | Sets the **Fire Rate** value (`fire_rate`). | gameplay — rapid fire, shots per second |
| 282 | Combat › Weapon Modifications | Rapid Knife<br><sub>`rapid_knife`</sub> | Toggles **Rapid Knife** (`rapid_knife`). | gameplay — rapid knife, swing rate |
| 283 | Combat › Weapon Modifications / Rapid Knife Options | Swing Rate<br><sub>`swing_rate`</sub> | Sets the **Swing Rate** value (`swing_rate`). | gameplay — rapid knife, swing rate |
| 284 | Combat › Other | Server Desync Resolver<br><sub>`server_desync_resolver`</sub> | Toggles **Server Desync Resolver** (`server_desync_resolver`). | gameplay — server desync resolver |
| 285 | Combat | Server Desync Resolver<br><sub>`server_desync_resolver_bind`</sub> | Binds a key to **Server Desync Resolver** (`server_desync_resolver_bind`). | - No Comparison |
| 286 | Combat › Other | Stream Sync<br><sub>`stream_sync`</sub> | Toggles **Stream Sync** (`stream_sync`). | gameplay — stream sync |
| 287 | Combat | Stream Async<br><sub>`stream_sync_bind`</sub> | Binds a key to **Stream Async** (`stream_sync_bind`). | - No Comparison |
| 288 | Combat › Other | Sit on Resolve<br><sub>`sit`</sub> | Toggles **Sit on Resolve** (`sit`). | gameplay — sit on resolve |
| 289 | Combat | Sit on Resolve<br><sub>`sit_bind`</sub> | Binds a key to **Sit on Resolve** (`sit_bind`). | - No Comparison |
| 290 | Combat › Other | Underground Resolver<br><sub>`underground_resolver`</sub> | Toggles **Underground Resolver** (`underground_resolver`). | gameplay — underground resolver, resolver depth, resolver timeout |
| 291 | Combat › Other / Underground Resolver Options | Depth<br><sub>`underground_resolver_depth`</sub> | Sets the **Depth** value (`underground_resolver_depth`). | gameplay — underground resolver, resolver depth, resolver timeout |
| 292 | Combat | Timeout<br><sub>`underground_resolver_timeout`</sub> | Sets the **Timeout** value (`underground_resolver_timeout`). | gameplay — underground resolver, resolver depth, resolver timeout |
| 293 | Combat | Method<br><sub>`underground_resolver_method`</sub> | Chooses the **Method** option (`underground_resolver_method`). | gameplay — underground resolver, resolver depth, resolver timeout |
| 294 | Combat | Underground Resolver<br><sub>`underground_resolver_bind`</sub> | Binds a key to **Underground Resolver** (`underground_resolver_bind`). | - No Comparison |
| 295 | Combat › Other | Sky Peek<br><sub>`sky_peek`</sub> | Toggles **Sky Peek** (`sky_peek`). | gameplay — sky peek, sky peek height, sky peek timeout |
| 296 | Combat › Other / Sky Peek Options | Height<br><sub>`sky_peek_depth`</sub> | Sets the **Height** value (`sky_peek_depth`). | gameplay — sky peek, sky peek height, sky peek timeout |
| 297 | Combat | Timeout<br><sub>`sky_peek_timeout`</sub> | Sets the **Timeout** value (`sky_peek_timeout`). | gameplay — sky peek, sky peek height, sky peek timeout |
| 298 | Combat | Method<br><sub>`sky_peek_method`</sub> | Chooses the **Method** option (`sky_peek_method`). | gameplay — sky peek, sky peek height, sky peek timeout |
| 299 | Combat | Sky Peek<br><sub>`sky_peek_bind`</sub> | Binds a key to **Sky Peek** (`sky_peek_bind`). | - No Comparison |
| 300 | Combat › Other | TP Peek<br><sub>`tp_peek`</sub> | Toggles **TP Peek** (`tp_peek`). | gameplay — tp peek, tp peek height, tp peek timeout |
| 301 | Combat › Other / TP Peek Options | Height<br><sub>`tp_peek_height`</sub> | Sets the **Height** value (`tp_peek_height`). | gameplay — tp peek, tp peek height, tp peek timeout |
| 302 | Combat | Timeout<br><sub>`tp_peek_timeout`</sub> | Sets the **Timeout** value (`tp_peek_timeout`). | gameplay — tp peek, tp peek height, tp peek timeout |
| 303 | Combat | Method<br><sub>`tp_peek_method`</sub> | Chooses the **Method** option (`tp_peek_method`). | gameplay — tp peek, tp peek height, tp peek timeout |
| 304 | Combat | TP Peek<br><sub>`tp_peek_bind`</sub> | Binds a key to **TP Peek** (`tp_peek_bind`). | - No Comparison |
| 305 | Players | ESP Enabled<br><sub>`other_esp_enabled`</sub> | Toggles **ESP Enabled** (`other_esp_enabled`). | gameplay — other player esp, other esp distance |
| 306 | Players › ESP Options | Render Distance<br><sub>`other_render_distance`</sub> | Sets the **Render Distance** value (`other_render_distance`). | gameplay — other player esp, other esp distance |
| 307 | Players | Other ESP<br><sub>`other_esp_enabled_bind`</sub> | Binds a key to **Other ESP** (`other_esp_enabled_bind`). | - No Comparison |
| 308 | Players | Exits<br><sub>`exit_enabled`</sub> | Toggles **Exits** (`exit_enabled`). | gameplay — object esp |
| 309 | Players › Exit Options | Render Outline<br><sub>`exit_outline`</sub> | Toggles **Render Outline** (`exit_outline`). | gameplay — object esp |
| 310 | Players | Outline Color<br><sub>`exit_outline_color`</sub> | Picks the colour of **Outline Color** (`exit_outline_color`). | gameplay — object esp |
| 311 | Players | Icon<br><sub>`exit_icon`</sub> | Toggles **Icon** (`exit_icon`). | gameplay — object esp |
| 312 | Players | Image Color<br><sub>`exit_icon_color`</sub> | Picks the colour of **Image Color** (`exit_icon_color`). | gameplay — object esp |
| 313 | Players | Distance<br><sub>`exit_distance`</sub> | Toggles **Distance** (`exit_distance`). | gameplay — object esp |
| 314 | Players | Font<br><sub>`exit_font`</sub> | Chooses the **Font** option (`exit_font`). | gameplay — object esp |
| 315 | Players | Text Color<br><sub>`exit_color`</sub> | Picks the colour of **Text Color** (`exit_color`). | gameplay — object esp |
| 316 | Players | Vehicles<br><sub>`vehicle_enabled`</sub> | Toggles **Vehicles** (`vehicle_enabled`). | gameplay — object esp |
| 317 | Players › Vehicle Options | Render Outline<br><sub>`vehicle_outline`</sub> | Toggles **Render Outline** (`vehicle_outline`). | gameplay — object esp |
| 318 | Players | Outline Color<br><sub>`vehicle_outline_color`</sub> | Picks the colour of **Outline Color** (`vehicle_outline_color`). | gameplay — object esp |
| 319 | Players | Icon<br><sub>`vehicle_icon`</sub> | Toggles **Icon** (`vehicle_icon`). | gameplay — object esp |
| 320 | Players | Image Color<br><sub>`vehicle_icon_color`</sub> | Picks the colour of **Image Color** (`vehicle_icon_color`). | gameplay — object esp |
| 321 | Players | Distance<br><sub>`vehicle_distance`</sub> | Toggles **Distance** (`vehicle_distance`). | gameplay — object esp |
| 322 | Players | Font<br><sub>`vehicle_font`</sub> | Chooses the **Font** option (`vehicle_font`). | gameplay — object esp |
| 323 | Players | Text Color<br><sub>`vehicle_color`</sub> | Picks the colour of **Text Color** (`vehicle_color`). | gameplay — object esp |
| 324 | Players | Corpses<br><sub>`corpse_enabled`</sub> | Toggles **Corpses** (`corpse_enabled`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 325 | Players › Corpse Options | Render Outline<br><sub>`corpse_outline`</sub> | Toggles **Render Outline** (`corpse_outline`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 326 | Players | Outline Color<br><sub>`corpse_outline_color`</sub> | Picks the colour of **Outline Color** (`corpse_outline_color`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 327 | Players | Icon<br><sub>`body_icon`</sub> | Toggles **Icon** (`body_icon`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 328 | Players | Image Color<br><sub>`body_icon_color`</sub> | Picks the colour of **Image Color** (`body_icon_color`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 329 | Players | Distance<br><sub>`body_distance`</sub> | Toggles **Distance** (`body_distance`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 330 | Players | Local Corpse<br><sub>`highlight_local_corpse`</sub> | Toggles **Local Corpse** (`highlight_local_corpse`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 331 | Players | Text Color<br><sub>`self_corpse_color`</sub> | Picks the colour of **Text Color** (`self_corpse_color`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 332 | Players | Image Color<br><sub>`self_corpse_icon_color`</sub> | Picks the colour of **Image Color** (`self_corpse_icon_color`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 333 | Players | Font<br><sub>`corpse_font`</sub> | Chooses the **Font** option (`corpse_font`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 334 | Players | Text Color<br><sub>`body_color`</sub> | Picks the colour of **Text Color** (`body_color`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 335 | Players | Dropped Items<br><sub>`item_enabled`</sub> | Toggles **Dropped Items** (`item_enabled`). | gameplay — object esp |
| 336 | Players › Dropped Item Options | Render Outline<br><sub>`item_outline`</sub> | Toggles **Render Outline** (`item_outline`). | gameplay — object esp |
| 337 | Players | Outline Color<br><sub>`item_outline_color`</sub> | Picks the colour of **Outline Color** (`item_outline_color`). | gameplay — object esp |
| 338 | Players | Icon<br><sub>`item_icon`</sub> | Toggles **Icon** (`item_icon`). | gameplay — object esp |
| 339 | Players | Image Color<br><sub>`item_icon_color`</sub> | Picks the colour of **Image Color** (`item_icon_color`). | gameplay — object esp |
| 340 | Players | Distance<br><sub>`item_distance`</sub> | Toggles **Distance** (`item_distance`). | gameplay — object esp |
| 341 | Players | Font<br><sub>`item_font`</sub> | Chooses the **Font** option (`item_font`). | gameplay — object esp |
| 342 | Players | Text Color<br><sub>`item_color`</sub> | Picks the colour of **Text Color** (`item_color`). | gameplay — object esp |
| 343 | Players | MI24V Helicopter<br><sub>`heli_enabled`</sub> | Toggles **MI24V Helicopter** (`heli_enabled`). | gameplay — object esp |
| 344 | Players › Heli Options | Render Outline<br><sub>`heli_outline`</sub> | Toggles **Render Outline** (`heli_outline`). | gameplay — object esp |
| 345 | Players | Outline Color<br><sub>`heli_outline_color`</sub> | Picks the colour of **Outline Color** (`heli_outline_color`). | gameplay — object esp |
| 346 | Players | Icon<br><sub>`heli_icon`</sub> | Toggles **Icon** (`heli_icon`). | gameplay — object esp |
| 347 | Players | Image Color<br><sub>`heli_icon_color`</sub> | Picks the colour of **Image Color** (`heli_icon_color`). | gameplay — object esp |
| 348 | Players | Distance<br><sub>`heli_distance`</sub> | Toggles **Distance** (`heli_distance`). | gameplay — object esp |
| 349 | Players | Font<br><sub>`heli_font`</sub> | Chooses the **Font** option (`heli_font`). | gameplay — object esp |
| 350 | Players | Text Color<br><sub>`heli_color`</sub> | Picks the colour of **Text Color** (`heli_color`). | gameplay — object esp |
| 351 | Players › Options | Bounding Type<br><sub>`esp_sizing_type`</sub> | Chooses the **Bounding Type** option (`esp_sizing_type`). | gameplay — player esp, render distance, font |
| 352 | Players › Options | Dynamic Padding<br><sub>`dynamic_padding`</sub> | Sets the **Dynamic Padding** value (`dynamic_padding`). | gameplay — player esp, render distance, font |
| 353 | Players › Options | Static Width<br><sub>`size_static_x`</sub> | Sets the **Static Width** value (`size_static_x`). | gameplay — player esp, render distance, font |
| 354 | Players › Options | Static Height<br><sub>`size_static_y`</sub> | Sets the **Static Height** value (`size_static_y`). | gameplay — player esp, render distance, font |
| 355 | Players › Options | Display Measurement Unit<br><sub>`esp_measurement_unit_enabled`</sub> | Toggles **Display Measurement Unit** (`esp_measurement_unit_enabled`). | gameplay — player esp, render distance, font |
| 356 | Players › Options | Measurement Unit<br><sub>`esp_measurement_unit`</sub> | Chooses the **Measurement Unit** option (`esp_measurement_unit`). | gameplay — player esp, render distance, font |
| 357 | Players › Options | Font Case<br><sub>`esp_text_case`</sub> | Chooses the **Font Case** option (`esp_text_case`). | gameplay — player esp, render distance, font |
| 358 | Players › Options | Update Rate<br><sub>`esp_update_rate`</sub> | Sets the **Update Rate** value (`esp_update_rate`). | gameplay — player esp, render distance, font |
| 359 | Players › Options | Test Healthbar Animation | Runs the **Test Healthbar Animation** action. | gameplay — player esp, render distance, font |
| 360 | Misc › Movement | Flyhack<br><sub>`flyhack`</sub> | Toggles **Flyhack** (`flyhack`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 361 | Misc › Movement / Flyhack Options | Horizontal Speed<br><sub>`flyhack_horizontal_speed`</sub> | Sets the **Horizontal Speed** value (`flyhack_horizontal_speed`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 362 | Misc | Vertical Speed<br><sub>`flyhack_vertical_speed`</sub> | Sets the **Vertical Speed** value (`flyhack_vertical_speed`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 363 | Misc | Speed Multiplier<br><sub>`flyhack_multiplier`</sub> | Sets the **Speed Multiplier** value (`flyhack_multiplier`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 364 | Misc | Flyhack<br><sub>`flyhack_bind`</sub> | Binds a key to **Flyhack** (`flyhack_bind`). | - No Comparison |
| 365 | Misc › Movement | Long Jump<br><sub>`long_jump`</sub> | Toggles **Long Jump** (`long_jump`). | gameplay — long jump, forward force, upward force, cooldown |
| 366 | Misc › Movement / Long Jump Options | Forward Force<br><sub>`forward_force_value`</sub> | Sets the **Forward Force** value (`forward_force_value`). | gameplay — long jump, forward force, upward force, cooldown |
| 367 | Misc | Upward Force<br><sub>`upward_force_value`</sub> | Sets the **Upward Force** value (`upward_force_value`). | gameplay — long jump, forward force, upward force, cooldown |
| 368 | Misc | Cooldown<br><sub>`long_jump_cooldown`</sub> | Sets the **Cooldown** value (`long_jump_cooldown`). | gameplay — long jump, forward force, upward force, cooldown |
| 369 | Misc | Long Jump<br><sub>`long_jump_bind`</sub> | Binds a key to **Long Jump** (`long_jump_bind`). | - No Comparison |
| 370 | Misc › Movement | Speedhack<br><sub>`speed_hack`</sub> | Toggles **Speedhack** (`speed_hack`). | gameplay — speed hack, speed |
| 371 | Misc › Movement / Speedhack Options | Speed<br><sub>`speed_hack_value`</sub> | Sets the **Speed** value (`speed_hack_value`). | gameplay — speed hack, speed |
| 372 | Misc | Speedhack<br><sub>`speed_hack_bind`</sub> | Binds a key to **Speedhack** (`speed_hack_bind`). | - No Comparison |
| 373 | Misc › Movement | Jumphack<br><sub>`jump_hack`</sub> | Toggles **Jumphack** (`jump_hack`). | gameplay — jump hack, jump height |
| 374 | Misc › Movement / Jumphack Options | Height<br><sub>`jump_hack_value`</sub> | Sets the **Height** value (`jump_hack_value`). | gameplay — jump hack, jump height |
| 375 | Misc | Jumphack<br><sub>`jump_hack_bind`</sub> | Binds a key to **Jumphack** (`jump_hack_bind`). | - No Comparison |
| 376 | Misc › Movement | Gravity<br><sub>`gravity`</sub> | Toggles **Gravity** (`gravity`). | gameplay — gravity, gravity value |
| 377 | Misc › Movement / Gravity Options | Gravity<br><sub>`gravity_value`</sub> | Sets the **Gravity** value (`gravity_value`). | gameplay — gravity, gravity value |
| 378 | Misc | Gravity<br><sub>`gravity_bind`</sub> | Binds a key to **Gravity** (`gravity_bind`). | - No Comparison |
| 379 | Misc › Movement | Max Slope Angle<br><sub>`max_slope_angle`</sub> | Toggles **Max Slope Angle** (`max_slope_angle`). | gameplay — gravity, gravity value |
| 380 | Misc › Movement / Gravity Options | Slope Angle<br><sub>`max_slope_angle_value`</sub> | Sets the **Slope Angle** value (`max_slope_angle_value`). | gameplay — gravity, gravity value |
| 381 | Misc › Movement | Bunnyhop<br><sub>`remove_jump_cooldown`</sub> | Toggles **Bunnyhop** (`remove_jump_cooldown`). | gameplay — bunny hop |
| 382 | Misc | Bunnyhop<br><sub>`remove_jump_cooldown_bind`</sub> | Binds a key to **Bunnyhop** (`remove_jump_cooldown_bind`). | - No Comparison |
| 383 | Misc › Movement | Remove Fall Damage<br><sub>`remove_fall_damage`</sub> | Toggles **Remove Fall Damage** (`remove_fall_damage`). | gameplay — no fall damage |
| 384 | Misc | Remove Fall Damage<br><sub>`remove_fall_damage_bind`</sub> | Binds a key to **Remove Fall Damage** (`remove_fall_damage_bind`). | - No Comparison |
| 385 | Misc › Local | Jesus<br><sub>`jesus`</sub> | Toggles **Jesus** (`jesus`). | gameplay — walk on water |
| 386 | Misc | Jesus<br><sub>`jesus_bind`</sub> | Binds a key to **Jesus** (`jesus_bind`). | - No Comparison |
| 387 | Misc › Local | No Drown<br><sub>`remove_drowning`</sub> | Toggles **No Drown** (`remove_drowning`). | gameplay — no drowning |
| 388 | Misc | No Drown<br><sub>`remove_drowning_bind`</sub> | Binds a key to **No Drown** (`remove_drowning_bind`). | - No Comparison |
| 389 | Misc › Local | No Water Physics<br><sub>`remove_water_physics`</sub> | Toggles **No Water Physics** (`remove_water_physics`). | gameplay — no water physics |
| 390 | Misc | No Water Physics<br><sub>`remove_water_physics_bind`</sub> | Binds a key to **No Water Physics** (`remove_water_physics_bind`). | - No Comparison |
| 391 | Misc › Local | Multi Use<br><sub>`multi_use`</sub> | Toggles **Multi Use** (`multi_use`). | gameplay — multi use, use times |
| 392 | Misc › Local / Multi Use Options | Times<br><sub>`multi_use_times`</sub> | Sets the **Times** value (`multi_use_times`). | gameplay — multi use, use times |
| 393 | Misc | Multi Use<br><sub>`multi_use_bind`</sub> | Binds a key to **Multi Use** (`multi_use_bind`). | - No Comparison |
| 394 | Misc › Local | Pickup Aura<br><sub>`pickup_aura`</sub> | Toggles **Pickup Aura** (`pickup_aura`). | gameplay — pickup aura, aura range |
| 395 | Misc › Local / Pickup Aura Options | Scan Interval<br><sub>`pickup_aura_interval`</sub> | Sets the **Scan Interval** value (`pickup_aura_interval`). | gameplay — pickup aura, aura range |
| 396 | Misc | Range<br><sub>`pickup_aura_range`</sub> | Sets the **Range** value (`pickup_aura_range`). | gameplay — pickup aura, aura range |
| 397 | Misc | Pickup Aura<br><sub>`pickup_aura_bind`</sub> | Binds a key to **Pickup Aura** (`pickup_aura_bind`). | - No Comparison |
| 398 | Misc › Chat | Trash Talk<br><sub>`trash_talk`</sub> | Toggles **Trash Talk** (`trash_talk`). | gameplay — trash talk, trash talk type, trash talk bind |
| 399 | Misc | Trash Talk<br><sub>`trash_talk_bind`</sub> | Binds a key to **Trash Talk** (`trash_talk_bind`). | - No Comparison |
| 400 | Misc › Chat | Trash Talk Type<br><sub>`trash_talk_type`</sub> | Chooses the **Trash Talk Type** option (`trash_talk_type`). | gameplay — trash talk, trash talk type, trash talk bind |
| 401 | Misc › Replication | Position Spoofer<br><sub>`position_spoofer`</sub> | Toggles **Position Spoofer** (`position_spoofer`). | gameplay — position spoofer, offset x, offset y, offset z |
| 402 | Misc | Position Spoofer<br><sub>`position_spoofer_bind`</sub> | Binds a key to **Position Spoofer** (`position_spoofer_bind`). | - No Comparison |
| 403 | Misc › Replication | X Offset<br><sub>`offset_x`</sub> | Sets the **X Offset** value (`offset_x`). | gameplay — position spoofer, offset x, offset y, offset z |
| 404 | Misc › Replication | Y Offset<br><sub>`offset_y`</sub> | Sets the **Y Offset** value (`offset_y`). | gameplay — position spoofer, offset x, offset y, offset z |
| 405 | Misc › Replication | Z Offset<br><sub>`offset_z`</sub> | Sets the **Z Offset** value (`offset_z`). | gameplay — position spoofer, offset x, offset y, offset z |
| 406 | Misc › Replication | Rotation Spoofer<br><sub>`rotation_spoofer`</sub> | Toggles **Rotation Spoofer** (`rotation_spoofer`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 407 | Misc › Replication / Rotation Spoofer Options | Spin Roll<br><sub>`spin_roll`</sub> | Toggles **Spin Roll** (`spin_roll`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 408 | Misc | Spin Roll<br><sub>`spin_roll_bind`</sub> | Binds a key to **Spin Roll** (`spin_roll_bind`). | - No Comparison |
| 409 | Misc | spin_roll_speed<br><sub>`spin_roll_speed`</sub> | Sets the **spin_roll_speed** value (`spin_roll_speed`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 410 | Misc | Spin Pitch<br><sub>`spin_pitch`</sub> | Toggles **Spin Pitch** (`spin_pitch`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 411 | Misc | Spin Pitch<br><sub>`spin_pitch_bind`</sub> | Binds a key to **Spin Pitch** (`spin_pitch_bind`). | - No Comparison |
| 412 | Misc | spin_pitch_speed<br><sub>`spin_pitch_speed`</sub> | Sets the **spin_pitch_speed** value (`spin_pitch_speed`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 413 | Misc | Spin Yaw<br><sub>`spin_yaw`</sub> | Toggles **Spin Yaw** (`spin_yaw`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 414 | Misc | Spin Yaw<br><sub>`spin_yaw_bind`</sub> | Binds a key to **Spin Yaw** (`spin_yaw_bind`). | - No Comparison |
| 415 | Misc | spin_yaw_speed<br><sub>`spin_yaw_speed`</sub> | Sets the **spin_yaw_speed** value (`spin_yaw_speed`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 416 | Misc | Rotation Spoofer<br><sub>`rotation_spoofer_bind`</sub> | Binds a key to **Rotation Spoofer** (`rotation_spoofer_bind`). | - No Comparison |
| 417 | Misc › Replication | Roll<br><sub>`rotation_roll`</sub> | Sets the **Roll** value (`rotation_roll`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 418 | Misc › Replication | Pitch<br><sub>`rotation_pitch`</sub> | Sets the **Pitch** value (`rotation_pitch`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 419 | Misc › Replication | Yaw<br><sub>`rotation_yaw`</sub> | Sets the **Yaw** value (`rotation_yaw`). | gameplay — rotation spoofer, roll, pitch, yaw, spin rotation, spin speed |
| 420 | Misc › Replication | Play Animation<br><sub>`play_animation`</sub> | Toggles **Play Animation** (`play_animation`). | gameplay — play animation, animation id, time position, animation speed |
| 421 | Misc › Replication / Animation Options | animation_id<br><sub>`animation_id`</sub> | Takes free text for **animation_id** (`animation_id`). | gameplay — play animation, animation id, time position, animation speed |
| 422 | Misc | Time Position<br><sub>`animation_time_position`</sub> | Sets the **Time Position** value (`animation_time_position`). | gameplay — play animation, animation id, time position, animation speed |
| 423 | Misc | Speed<br><sub>`spoofer_animation_speed`</sub> | Sets the **Speed** value (`spoofer_animation_speed`). | gameplay — play animation, animation id, time position, animation speed |
| 424 | Misc | Animation<br><sub>`play_animation_bind`</sub> | Binds a key to **Animation** (`play_animation_bind`). | - No Comparison |
| 425 | Misc › Replication | Custom Pitch<br><sub>`pitch`</sub> | Toggles **Custom Pitch** (`pitch`). | gameplay — custom pitch, pitch value |
| 426 | Misc | Custom Pitch<br><sub>`pitch_bind`</sub> | Binds a key to **Custom Pitch** (`pitch_bind`). | - No Comparison |
| 427 | Misc › Replication | pitch_value<br><sub>`pitch_value`</sub> | Sets the **pitch_value** value (`pitch_value`). | gameplay — custom pitch, pitch value |
| 428 | Misc › Visualization | Visualize Server Position<br><sub>`server_position_visualizer`</sub> | Toggles **Visualize Server Position** (`server_position_visualizer`). | gameplay — server position, ghost glow, ghost transparency |
| 429 | Misc › Visualization / Cham Options | Glow Intensity<br><sub>`server_position_glow_intensity`</sub> | Sets the **Glow Intensity** value (`server_position_glow_intensity`). | gameplay — server position, ghost glow, ghost transparency |
| 430 | Misc | Type<br><sub>`server_position_visualizer_material`</sub> | Chooses the **Type** option (`server_position_visualizer_material`). | gameplay — server position, ghost glow, ghost transparency |
| 431 | Misc | Instance Color<br><sub>`server_position_visualizer_color`</sub> | Picks the colour of **Instance Color** (`server_position_visualizer_color`). | gameplay — server position, ghost glow, ghost transparency |
| 432 | Misc › Visualization | Third Person Only<br><sub>`server_position_third_person_only`</sub> | Toggles **Third Person Only** (`server_position_third_person_only`). | gameplay — server position, ghost glow, ghost transparency |
| 433 | Misc › Visualization | Tween Position<br><sub>`server_position_tween`</sub> | Toggles **Tween Position** (`server_position_tween`). | gameplay — server position, ghost glow, ghost transparency |
| 434 | Misc › Visualization | Animate<br><sub>`server_position_animation`</sub> | Toggles **Animate** (`server_position_animation`). | gameplay — server position, ghost glow, ghost transparency |
| 435 | Misc › Exploits | Reset Character | Runs the **Reset Character** action. | gameplay — reset character |
| 436 | Misc › Exploits | Detonation Mode<br><sub>`detonation_mode`</sub> | Chooses the **Detonation Mode** option (`detonation_mode`). | gameplay — detonation mode, explode landmines |
| 437 | Misc › Exploits | Explode Landmines | Runs the **Explode Landmines** action. | gameplay — detonation mode, explode landmines |
| 438 | Misc › Exploits | UAZ Spawn Type<br><sub>`uaz_spawn_type`</sub> | Chooses the **UAZ Spawn Type** option (`uaz_spawn_type`). | gameplay — uaz spawn type, spawn uaz |
| 439 | Misc › Exploits | Spawn UAZ | Runs the **Spawn UAZ** action. | gameplay — uaz spawn type, spawn uaz |
| 440 | Misc › Exploits | Traders<br><sub>`selected_traders`</sub> | Chooses the **Traders** option (`selected_traders`). | gameplay — traders, teleport traders, unlock traders |
| 441 | Misc › Exploits | Teleport Traders | Runs the **Teleport Traders** action. | gameplay — traders, teleport traders, unlock traders |
| 442 | Misc › Exploits | Unlock Traders | Runs the **Unlock Traders** action. | gameplay — traders, teleport traders, unlock traders |
| 443 | Misc › Exploits | Sort Inventory | Runs the **Sort Inventory** action. | gameplay — sort inventory |
| 444 | Misc › Exploits | Sort Vault | Runs the **Sort Vault** action. | gameplay — sort inventory |
| 445 | Visuals › World | Remove Grass<br><sub>`remove_grass`</sub> | Toggles **Remove Grass** (`remove_grass`). | gameplay — remove grass |
| 446 | Visuals › World | Remove Foliage<br><sub>`remove_foliage`</sub> | Toggles **Remove Foliage** (`remove_foliage`). | gameplay — remove foliage |
| 447 | Visuals › World | Remove Trees<br><sub>`remove_trees`</sub> | Toggles **Remove Trees** (`remove_trees`). | gameplay — remove foliage |
| 448 | Visuals › World | (unnamed control) | Toggles **(unnamed)**. | gameplay — terrain colours, grass colour, ground colour, leafy grass colour, rock colour, sand colour |
| 449 | Visuals | (unnamed control) | Picks the colour of **(unnamed)**. | gameplay — terrain colours, grass colour, ground colour, leafy grass colour, rock colour, sand colour |
| 450 | Visuals › Lighting | Override Ambient<br><sub>`override_ambient`</sub> | Toggles **Override Ambient** (`override_ambient`). | gameplay — ambient, ambient colour |
| 451 | Visuals | Ambient Color<br><sub>`ambient_color`</sub> | Picks the colour of **Ambient Color** (`ambient_color`). | gameplay — ambient, ambient colour |
| 452 | Visuals | Outdoor Ambient Color<br><sub>`outdoor_ambient_color`</sub> | Picks the colour of **Outdoor Ambient Color** (`outdoor_ambient_color`). | gameplay — ambient, ambient colour |
| 453 | Visuals › Lighting | Override Brightness<br><sub>`override_brightness`</sub> | Toggles **Override Brightness** (`override_brightness`). | gameplay — brightness, brightness value |
| 454 | Visuals › Lighting | Brightness<br><sub>`brightness_value`</sub> | Sets the **Brightness** value (`brightness_value`). | gameplay — brightness, brightness value |
| 455 | Visuals › Lighting | Override Clock Time<br><sub>`override_clock_time`</sub> | Toggles **Override Clock Time** (`override_clock_time`). | gameplay — time of day, clock time |
| 456 | Visuals › Lighting | Clock Time<br><sub>`clock_time`</sub> | Sets the **Clock Time** value (`clock_time`). | gameplay — time of day, clock time |
| 457 | Visuals › Lighting | Override Fog<br><sub>`override_fog`</sub> | Toggles **Override Fog** (`override_fog`). | gameplay — fog, fog density, fog colour |
| 458 | Visuals › Lighting / Fog Options | Density<br><sub>`atmosphere_density`</sub> | Sets the **Density** value (`atmosphere_density`). | gameplay — fog, fog density, fog colour |
| 459 | Visuals | Offset<br><sub>`atmosphere_offset`</sub> | Sets the **Offset** value (`atmosphere_offset`). | gameplay — fog, fog density, fog colour |
| 460 | Visuals › Lighting | Override Fog Colors<br><sub>`override_fog_colors`</sub> | Toggles **Override Fog Colors** (`override_fog_colors`). | gameplay — fog, fog density, fog colour |
| 461 | Visuals | Color<br><sub>`atmosphere_color`</sub> | Picks the colour of **Color** (`atmosphere_color`). | gameplay — fog, fog density, fog colour |
| 462 | Visuals | Decay<br><sub>`atmosphere_decay`</sub> | Picks the colour of **Decay** (`atmosphere_decay`). | gameplay — fog, fog density, fog colour |
| 463 | Visuals › Lighting | Override Glare<br><sub>`override_glare`</sub> | Toggles **Override Glare** (`override_glare`). | gameplay — override glare, glare |
| 464 | Visuals › Lighting / Glare Options | Glare<br><sub>`glare`</sub> | Sets the **Glare** value (`glare`). | gameplay — override glare, glare |
| 465 | Visuals › Lighting | Override Haze<br><sub>`override_haze`</sub> | Toggles **Override Haze** (`override_haze`). | gameplay — override haze, haze |
| 466 | Visuals › Lighting / Haze Options | Haze<br><sub>`haze`</sub> | Sets the **Haze** value (`haze`). | gameplay — override haze, haze |
| 467 | Visuals › Lighting | Override Bloom<br><sub>`override_bloom`</sub> | Toggles **Override Bloom** (`override_bloom`). | gameplay — bloom, bloom intensity, bloom size, bloom threshold |
| 468 | Visuals › Lighting / Bloom Options | Intensity<br><sub>`bloom_intensity`</sub> | Sets the **Intensity** value (`bloom_intensity`). | gameplay — bloom, bloom intensity, bloom size, bloom threshold |
| 469 | Visuals | Size<br><sub>`bloom_size`</sub> | Sets the **Size** value (`bloom_size`). | gameplay — bloom, bloom intensity, bloom size, bloom threshold |
| 470 | Visuals | Threshold<br><sub>`bloom_threshold`</sub> | Sets the **Threshold** value (`bloom_threshold`). | gameplay — bloom, bloom intensity, bloom size, bloom threshold |
| 471 | Visuals | Override Viewmodel<br><sub>`viewmodel_override`</sub> | Toggles **Override Viewmodel** (`viewmodel_override`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 472 | Visuals › Viewmodel Options | Remove Clothing<br><sub>`viewmodel_remove_clothes`</sub> | Toggles **Remove Clothing** (`viewmodel_remove_clothes`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 473 | Visuals | Apply Highlight<br><sub>`viewmodel_highlight`</sub> | Toggles **Apply Highlight** (`viewmodel_highlight`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 474 | Visuals | Instance Fill Color<br><sub>`viewmodel_highlight_fill`</sub> | Picks the colour of **Instance Fill Color** (`viewmodel_highlight_fill`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 475 | Visuals | Instance Outline Color<br><sub>`viewmodel_highlight_outline`</sub> | Picks the colour of **Instance Outline Color** (`viewmodel_highlight_outline`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 476 | Visuals | Fill Transparency Multiplier<br><sub>`viewmodel_fill_mult`</sub> | Sets the **Fill Transparency Multiplier** value (`viewmodel_fill_mult`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 477 | Visuals | Outline Transparency Multiplier<br><sub>`viewmodel_outline_mult`</sub> | Sets the **Outline Transparency Multiplier** value (`viewmodel_outline_mult`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 478 | Visuals | Override Weapon<br><sub>`viewmodel_weapon`</sub> | Toggles **Override Weapon** (`viewmodel_weapon`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 479 | Visuals › Weapon Options | Weapon Material<br><sub>`viewmodel_weapon_material`</sub> | Chooses the **Weapon Material** option (`viewmodel_weapon_material`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 480 | Visuals | Instance Color<br><sub>`viewmodel_weapon_color`</sub> | Picks the colour of **Instance Color** (`viewmodel_weapon_color`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 481 | Visuals | Override Arms<br><sub>`viewmodel_arms`</sub> | Toggles **Override Arms** (`viewmodel_arms`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 482 | Visuals › Arm Options | Arms Material<br><sub>`viewmodel_arms_material`</sub> | Chooses the **Arms Material** option (`viewmodel_arms_material`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 483 | Visuals | Instance Color<br><sub>`viewmodel_arms_color`</sub> | Picks the colour of **Instance Color** (`viewmodel_arms_color`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 484 | Visuals | Override Viewmodel Offset<br><sub>`viewmodel_offset`</sub> | Toggles **Override Viewmodel Offset** (`viewmodel_offset`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 485 | Visuals › Offset Options | X Offset<br><sub>`viewmodel_x`</sub> | Sets the **X Offset** value (`viewmodel_x`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 486 | Visuals | Y Offset<br><sub>`viewmodel_y`</sub> | Sets the **Y Offset** value (`viewmodel_y`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 487 | Visuals | Z Offset<br><sub>`viewmodel_z`</sub> | Sets the **Z Offset** value (`viewmodel_z`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 488 | Visuals | Third Person<br><sub>`third_person`</sub> | Toggles **Third Person** (`third_person`). | gameplay — third person, third person distance |
| 489 | Visuals › Third Person Options | Distance<br><sub>`third_person_distance`</sub> | Sets the **Distance** value (`third_person_distance`). | gameplay — third person, third person distance |
| 490 | Visuals | Visualize Pitch<br><sub>`visualize_pitch`</sub> | Toggles **Visualize Pitch** (`visualize_pitch`). | gameplay — visualise pitch |
| 491 | Visuals | Third Person<br><sub>`third_person_bind`</sub> | Binds a key to **Third Person** (`third_person_bind`). | - No Comparison |
| 492 | Visuals | Self Chams<br><sub>`self_chams`</sub> | Toggles **Self Chams** (`self_chams`). | gameplay — self chams, self chams colour |
| 493 | Visuals › Self Cham Options | Material<br><sub>`self_chams_material`</sub> | Chooses the **Material** option (`self_chams_material`). | gameplay — self chams, self chams colour |
| 494 | Visuals | Remove Clothing<br><sub>`self_remove_clothing`</sub> | Toggles **Remove Clothing** (`self_remove_clothing`). | gameplay — self chams, self chams colour |
| 495 | Visuals | Instance Color<br><sub>`self_chams_color`</sub> | Picks the colour of **Instance Color** (`self_chams_color`). | gameplay — self chams, self chams colour |
| 496 | Visuals | Aspect Ratio<br><sub>`aspect_ratio`</sub> | Toggles **Aspect Ratio** (`aspect_ratio`). | gameplay — aspect ratio, vertical ratio, horizontal ratio |
| 497 | Visuals › Aspect Ratio Options | Vertical<br><sub>`ratio_vertical`</sub> | Sets the **Vertical** value (`ratio_vertical`). | gameplay — aspect ratio, vertical ratio, horizontal ratio |
| 498 | Visuals | Horizontal<br><sub>`ratio_horizontal`</sub> | Sets the **Horizontal** value (`ratio_horizontal`). | gameplay — aspect ratio, vertical ratio, horizontal ratio |
| 499 | Visuals | Override FOV<br><sub>`override_fov`</sub> | Toggles **Override FOV** (`override_fov`). | gameplay — fov override, fov value |
| 500 | Visuals | FOV Value<br><sub>`fov_value`</sub> | Sets the **FOV Value** value (`fov_value`). | gameplay — fov override, fov value |
| 501 | Visuals | Enable Removals<br><sub>`screen_removals`</sub> | Toggles **Enable Removals** (`screen_removals`). | gameplay — screen effect removal, removals |
| 502 | Visuals | Removals<br><sub>`remove_elements`</sub> | Chooses the **Removals** option (`remove_elements`). | gameplay — screen effect removal, removals |
| 503 | Visuals | Override Whiz Volume<br><sub>`override_whiz`</sub> | Toggles **Override Whiz Volume** (`override_whiz`). | gameplay — override whiz volume, whiz volume |
| 504 | Visuals | whiz_volume<br><sub>`whiz_volume`</sub> | Sets the **whiz_volume** value (`whiz_volume`). | gameplay — override whiz volume, whiz volume |
| 505 | Visuals | Look Indicator<br><sub>`look_indicator`</sub> | Toggles **Look Indicator** (`look_indicator`). | gameplay — look indicator, look threshold, look text colour, look outline colour |
| 506 | Visuals | Text Color<br><sub>`look_text_color`</sub> | Picks the colour of **Text Color** (`look_text_color`). | gameplay — look indicator, look threshold, look text colour, look outline colour |
| 507 | Visuals | Outline Color<br><sub>`look_outline_color`</sub> | Picks the colour of **Outline Color** (`look_outline_color`). | gameplay — look indicator, look threshold, look text colour, look outline colour |
| 508 | Visuals | Threshold<br><sub>`look_threshold`</sub> | Sets the **Threshold** value (`look_threshold`). | gameplay — look indicator, look threshold, look text colour, look outline colour |
| 509 | Visuals | Session Data<br><sub>`session_data`</sub> | Toggles **Session Data** (`session_data`). | Partial: The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`). They live in the status chip instead of a separate panel. |
| 510 | Visuals | Session Data<br><sub>`session_data_bind`</sub> | Binds a key to **Session Data** (`session_data_bind`). | Partial: The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`). They live in the status chip instead of a separate panel. |
| 511 | Visuals | Data Elements<br><sub>`data_elements`</sub> | Chooses the **Data Elements** option (`data_elements`). | Partial: The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`). They live in the status chip instead of a separate panel. |
| 512 | Visuals | Spoof Client Data<br><sub>`spoof_client_data`</sub> | Toggles **Spoof Client Data** (`spoof_client_data`). | gameplay — session data, data elements, spoof client data, server info elements, client info removals, hide ui, hide elements |
| 513 | Visuals › Data Options | Server Info Elements<br><sub>`client_info_elements`</sub> | Chooses the **Server Info Elements** option (`client_info_elements`). | gameplay — session data, data elements, spoof client data, server info elements, client info removals, hide ui, hide elements |
| 514 | Visuals | Removals<br><sub>`client_info_removals`</sub> | Chooses the **Removals** option (`client_info_removals`). | gameplay — session data, data elements, spoof client data, server info elements, client info removals, hide ui, hide elements |
| 515 | Visuals | Hide UI<br><sub>`hide_ui`</sub> | Toggles **Hide UI** (`hide_ui`). | Partial: Misc › tools › **hide the menu** button and the `Insert` toggle-menu keybind hide the window while the status chip keeps working. There is no per element hiding. |
| 516 | Visuals | Hide UI<br><sub>`hide_ui_bind`</sub> | Binds a key to **Hide UI** (`hide_ui_bind`). | Partial: Misc › tools › **hide the menu** button and the `Insert` toggle-menu keybind hide the window while the status chip keeps working. There is no per element hiding. |
| 517 | Visuals | Hide Elements<br><sub>`hide_elements`</sub> | Chooses the **Hide Elements** option (`hide_elements`). | Partial: Misc › tools › **hide the menu** button and the `Insert` toggle-menu keybind hide the window while the status chip keeps working. There is no per element hiding. |
| 518 | Visuals | Enable Crosshair<br><sub>`crosshair`</sub> | Toggles **Enable Crosshair** (`crosshair`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 519 | Visuals | Outer Gradient Color<br><sub>`crosshair_color_outer`</sub> | Picks the colour of **Outer Gradient Color** (`crosshair_color_outer`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 520 | Visuals | Inner Gradient Color<br><sub>`crosshair_color_inner`</sub> | Picks the colour of **Inner Gradient Color** (`crosshair_color_inner`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 521 | Visuals | Outline<br><sub>`crosshair_outline`</sub> | Toggles **Outline** (`crosshair_outline`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 522 | Visuals | Outline Color<br><sub>`crosshair_outline_color`</sub> | Picks the colour of **Outline Color** (`crosshair_outline_color`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 523 | Visuals | Position<br><sub>`crosshair_position`</sub> | Chooses the **Position** option (`crosshair_position`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 524 | Visuals | Gap<br><sub>`crosshair_gap`</sub> | Sets the **Gap** value (`crosshair_gap`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 525 | Visuals | Length<br><sub>`crosshair_length`</sub> | Sets the **Length** value (`crosshair_length`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 526 | Visuals | Width<br><sub>`crosshair_width`</sub> | Sets the **Width** value (`crosshair_width`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 527 | Visuals | Rotation<br><sub>`crosshair_rotation`</sub> | Sets the **Rotation** value (`crosshair_rotation`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 528 | Visuals | Spin<br><sub>`crosshair_spin`</sub> | Toggles **Spin** (`crosshair_spin`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 529 | Visuals | Spin Speed<br><sub>`crosshair_spin_speed`</sub> | Sets the **Spin Speed** value (`crosshair_spin_speed`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 530 | Visuals | Resize<br><sub>`crosshair_resize`</sub> | Toggles **Resize** (`crosshair_resize`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 531 | Visuals › Animation Options | Animate Length<br><sub>`crosshair_animate_length`</sub> | Toggles **Animate Length** (`crosshair_animate_length`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 532 | Visuals | Value<br><sub>`crosshair_length_value`</sub> | Sets the **Value** value (`crosshair_length_value`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 533 | Visuals | Animate Gap<br><sub>`crosshair_animate_gap`</sub> | Toggles **Animate Gap** (`crosshair_animate_gap`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 534 | Visuals | Value<br><sub>`crosshair_gap_value`</sub> | Sets the **Value** value (`crosshair_gap_value`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 535 | Visuals | Speed<br><sub>`crosshair_animation_speed`</sub> | Sets the **Speed** value (`crosshair_animation_speed`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 536 | Visuals › Notifiers | Report Notifications<br><sub>`report_notify`</sub> | Toggles **Report Notifications** (`report_notify`). | gameplay — notifiers |
| 537 | Visuals › Notifiers / Report Notification Options | Sound<br><sub>`report_sound`</sub> | Toggles **Sound** (`report_sound`). | gameplay — notifiers |
| 538 | Visuals | Volume<br><sub>`report_volume`</sub> | Sets the **Volume** value (`report_volume`). | gameplay — notifiers |
| 539 | Visuals | Flashing<br><sub>`report_flashing`</sub> | Toggles **Flashing** (`report_flashing`). | gameplay — notifiers |
| 540 | Visuals | Duration<br><sub>`report_notification_duration`</sub> | Sets the **Duration** value (`report_notification_duration`). | gameplay — notifiers |
| 541 | Visuals › Notifiers | Show Current Reports | Runs the **Show Current Reports** action. | gameplay — notifiers |
| 542 | Visuals › Notifiers | Enable Join Notifications<br><sub>`join_notify`</sub> | Toggles **Enable Join Notifications** (`join_notify`). | gameplay — notifiers |
| 543 | Visuals › Notifiers / Join Notification Options | Display KD<br><sub>`join_kd`</sub> | Toggles **Display KD** (`join_kd`). | gameplay — notifiers |
| 544 | Visuals | Display Hours Played<br><sub>`join_time`</sub> | Toggles **Display Hours Played** (`join_time`). | gameplay — notifiers |
| 545 | Visuals | Duration<br><sub>`join_notification_duration`</sub> | Sets the **Duration** value (`join_notification_duration`). | gameplay — notifiers |
| 546 | Visuals › Notifiers | Enable Leave Notifications<br><sub>`leave_notify`</sub> | Toggles **Enable Leave Notifications** (`leave_notify`). | gameplay — notifiers |
| 547 | Visuals › Notifiers / Leave Notification Options | Duration<br><sub>`leave_notification_duration`</sub> | Sets the **Duration** value (`leave_notification_duration`). | gameplay — notifiers |
| 548 | Visuals › Notifiers | Flashing Notifications<br><sub>`player_notification_flashing`</sub> | Toggles **Flashing Notifications** (`player_notification_flashing`). | gameplay — notifiers |
| 549 | Visuals › Notifiers | Flare Calls<br><sub>`flare_calls`</sub> | Toggles **Flare Calls** (`flare_calls`). | gameplay — notifiers |
| 550 | Visuals › Notifiers | Supply Drops<br><sub>`supply_drops`</sub> | Toggles **Supply Drops** (`supply_drops`). | gameplay — notifiers |
| 551 | Visuals › Notifiers | Notification Sound<br><sub>`supply_sound`</sub> | Toggles **Notification Sound** (`supply_sound`). | Partial: Config › interface › **notification sounds** toggle plays a tone with every notification, but OverTonight has no separate supply drop sound. |
| 552 | Visuals › Notifiers | Notification Volume<br><sub>`supply_volume`</sub> | Sets the **Notification Volume** value (`supply_volume`). | Partial: Config › interface › **notification sounds** toggle plays a tone with every notification, but OverTonight has no separate supply drop volume. |
| 553 | Visuals › Notifiers | Flashing Notifications<br><sub>`notification_flashing`</sub> | Toggles **Flashing Notifications** (`notification_flashing`). | gameplay — notifiers |
| 554 | Visuals › Notifiers | Notification Duration<br><sub>`notification_duration`</sub> | Sets the **Notification Duration** value (`notification_duration`). | Partial: Config › interface › **notification time** slider sets how long every notification stays on screen. |

## Pin.Reta development build

195 controls, 184 of them have an OverTonight equivalent.

| # | Lucky location | Lucky feature | Lucky behaviour | OverTonight equivalent |
| --: | --- | --- | --- | --- |
| 1 | COMBAT › GUN MODS | rapid fire<br><sub>`gunmods_rapidfire`</sub> | Toggles **rapid fire** (`gunmods_rapidfire`). | gameplay — rapid fire, shots per second |
| 2 | COMBAT › GUN MODS | rapid fire delay<br><sub>`gunmods_rapidfire_delay`</sub> | Sets the **rapid fire delay** value (`gunmods_rapidfire_delay`). | gameplay — rapid fire, shots per second |
| 3 | COMBAT › GUN MODS | no recoil<br><sub>`gunmods_norecoil`</sub> | Toggles **no recoil** (`gunmods_norecoil`). | gameplay — no recoil |
| 4 | COMBAT › GUN MODS | no spread<br><sub>`gunmods_nospread`</sub> | Toggles **no spread** (`gunmods_nospread`). | gameplay — no spread |
| 5 | COMBAT › GUN MODS | no gun bob<br><sub>`gunmods_nobob`</sub> | Toggles **no gun bob** (`gunmods_nobob`). | gameplay — no gun bob |
| 6 | COMBAT › GUN MODS | instant aim<br><sub>`gunmods_instantaim`</sub> | Toggles **instant aim** (`gunmods_instantaim`). | gameplay — instant aim |
| 7 | COMBAT › GUN MODS | unlock firemodes<br><sub>`gunmods_unlockfiremodes`</sub> | Toggles **unlock firemodes** (`gunmods_unlockfiremodes`). | gameplay — unlock fire modes |
| 8 | COMBAT › SILENT AIM | silent aim<br><sub>`silentaim_enabled`</sub> | Toggles **silent aim** (`silentaim_enabled`). | gameplay — silent aim, hit part, random hit part, fov check, fov radius, hit chance, wall check, wallbang, corner shot, corner distance, dead check, maximum distance |
| 9 | COMBAT › SILENT AIM | instant hit<br><sub>`silentaim_instant`</sub> | Toggles **instant hit** (`silentaim_instant`). | gameplay — instant hit |
| 10 | COMBAT › SILENT AIM | wallbang<br><sub>`silentaim_wallbang`</sub> | Toggles **wallbang** (`silentaim_wallbang`). | gameplay — wall check, wallbang |
| 11 | COMBAT › SILENT AIM | manipulation<br><sub>`silentaim_corner`</sub> | Toggles **manipulation** (`silentaim_corner`). | gameplay — corner shot, corner distance |
| 12 | COMBAT › SILENT AIM | manipulation distance<br><sub>`silentaim_corner_dist`</sub> | Sets the **manipulation distance** value (`silentaim_corner_dist`). | gameplay — corner shot, corner distance |
| 13 | COMBAT › SILENT AIM | crosshair target status<br><sub>`silentaim_crosshairstat`</sub> | Toggles **crosshair target status** (`silentaim_crosshairstat`). | gameplay — crosshair target status, status bar width, status bar height, status bar offset |
| 14 | COMBAT › SILENT AIM | status bar width<br><sub>`silentaim_status_width`</sub> | Sets the **status bar width** value (`silentaim_status_width`). | gameplay — crosshair target status, status bar width, status bar height, status bar offset |
| 15 | COMBAT › SILENT AIM | status bar height<br><sub>`silentaim_status_height`</sub> | Sets the **status bar height** value (`silentaim_status_height`). | gameplay — crosshair target status, status bar width, status bar height, status bar offset |
| 16 | COMBAT › SILENT AIM | status bar offset<br><sub>`silentaim_status_offset`</sub> | Sets the **status bar offset** value (`silentaim_status_offset`). | gameplay — crosshair target status, status bar width, status bar height, status bar offset |
| 17 | COMBAT › SILENT AIM | target AI<br><sub>`silentaim_npcaim`</sub> | Toggles **target AI** (`silentaim_npcaim`). | gameplay — target ai, target helicopter |
| 18 | COMBAT › SILENT AIM | target heli<br><sub>`silentaim_heliaim`</sub> | Toggles **target heli** (`silentaim_heliaim`). | gameplay — target ai, target helicopter |
| 19 | COMBAT › SILENT AIM | resolve desync<br><sub>`resolve_desync`</sub> | Toggles **resolve desync** (`resolve_desync`). | gameplay — resolve desync |
| 20 | COMBAT › SILENT AIM | silentaim_hitreg<br><sub>`silentaim_hitreg`</sub> | Chooses the **silentaim_hitreg** option (`silentaim_hitreg`). | gameplay — hit part, random hit part |
| 21 | COMBAT › SILENT AIM | randomize hit part<br><sub>`silentaim_random_part`</sub> | Toggles **randomize hit part** (`silentaim_random_part`). | gameplay — random hit part |
| 22 | COMBAT › SILENT AIM | lift enemy hitboxes<br><sub>`silentaim_lifthitbox`</sub> | Toggles **lift enemy hitboxes** (`silentaim_lifthitbox`). | gameplay — lift enemy hitboxes, lift height |
| 23 | COMBAT › SILENT AIM | lift height<br><sub>`silentaim_lifthitbox_height`</sub> | Sets the **lift height** value (`silentaim_lifthitbox_height`). | gameplay — lift enemy hitboxes, lift height |
| 24 | COMBAT › TRIGGER BOT | enabled<br><sub>`triggerbot_enabled`</sub> | Toggles **enabled** (`triggerbot_enabled`). | gameplay — auto shoot, auto shoot delay, shoot on corner shot |
| 25 | COMBAT › TRIGGER BOT | shoot on manipulated<br><sub>`triggerbot_manip`</sub> | Toggles **shoot on manipulated** (`triggerbot_manip`). | gameplay — auto shoot, auto shoot delay, shoot on corner shot |
| 26 | COMBAT › SILENT AIM | bullet tracer<br><sub>`silentaim_tracer`</sub> | Toggles **bullet tracer** (`silentaim_tracer`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 27 | COMBAT › SILENT AIM | silentaim_tracer_style<br><sub>`silentaim_tracer_style`</sub> | Chooses the **silentaim_tracer_style** option (`silentaim_tracer_style`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 28 | COMBAT › SILENT AIM | tracer thickness<br><sub>`tracer_thickness`</sub> | Sets the **tracer thickness** value (`tracer_thickness`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 29 | COMBAT › SILENT AIM | tracer lifetime<br><sub>`tracer_lifetime`</sub> | Sets the **tracer lifetime** value (`tracer_lifetime`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 30 | COMBAT › SILENT AIM | use fov<br><sub>`silentaim_fov`</sub> | Toggles **use fov** (`silentaim_fov`). | gameplay — fov check, fov radius |
| 31 | COMBAT › SILENT AIM | instant equip<br><sub>`instant_equip`</sub> | Toggles **instant equip** (`instant_equip`). | gameplay — instant equip |
| 32 | COMBAT › SILENT AIM / DEPENDENCIES | show fov<br><sub>`silentaim_fov_show`</sub> | Toggles **show fov** (`silentaim_fov_show`). | gameplay — fov check, fov radius |
| 33 | COMBAT › SILENT AIM / DEPENDENCIES | fov outline<br><sub>`silentaim_fov_outline`</sub> | Toggles **fov outline** (`silentaim_fov_outline`). | gameplay — fov check, fov radius |
| 34 | COMBAT › SILENT AIM / DEPENDENCIES | target fov<br><sub>`silentaim_fov_size`</sub> | Sets the **target fov** value (`silentaim_fov_size`). | gameplay — fov check, fov radius |
| 35 | COMBAT › SILENT AIM / DEPENDENCIES | glow intensity<br><sub>`silentaim_fov_glow_intensity`</sub> | Sets the **glow intensity** value (`silentaim_fov_glow_intensity`). | gameplay — fov check, fov radius |
| 36 | VISUALS › PLAYER ESP | espfont<br><sub>`espfont`</sub> | Chooses the **espfont** option (`espfont`). | gameplay — player esp, render distance, font |
| 37 | VISUALS › PLAYER ESP | esp font size<br><sub>`espfontsize`</sub> | Sets the **esp font size** value (`espfontsize`). | gameplay — player esp, render distance, font |
| 38 | VISUALS › PLAYER ESP | infinite range<br><sub>`espinfinite`</sub> | Toggles **infinite range** (`espinfinite`). | gameplay — player esp, render distance, font |
| 39 | VISUALS › PLAYER ESP | enable esp<br><sub>`espswitch`</sub> | Toggles **enable esp** (`espswitch`). | gameplay — player esp, render distance, font |
| 40 | VISUALS › PLAYER ESP | box esp<br><sub>`espbox`</sub> | Toggles **box esp** (`espbox`). | gameplay — box, box outline, box fill, box colour |
| 41 | VISUALS › PLAYER ESP | box fill<br><sub>`espboxfill`</sub> | Toggles **box fill** (`espboxfill`). | gameplay — box, box outline, box fill, box colour |
| 42 | VISUALS › PLAYER ESP | box outline<br><sub>`espoutlinebox`</sub> | Toggles **box outline** (`espoutlinebox`). | gameplay — box, box outline, box fill, box colour |
| 43 | VISUALS › PLAYER ESP | box outline (visible)<br><sub>`espoutlineboxvis`</sub> | Toggles **box outline (visible)** (`espoutlineboxvis`). | gameplay — box, box outline, box fill, box colour |
| 44 | VISUALS › PLAYER ESP | box transparency<br><sub>`espboxtransparency`</sub> | Sets the **box transparency** value (`espboxtransparency`). | gameplay — box, box outline, box fill, box colour |
| 45 | VISUALS › PLAYER ESP | box outline transparency<br><sub>`espoutlineboxtransparency`</sub> | Sets the **box outline transparency** value (`espoutlineboxtransparency`). | gameplay — box, box outline, box fill, box colour |
| 46 | VISUALS › PLAYER ESP | box fill transparency<br><sub>`espboxfilltransparency`</sub> | Sets the **box fill transparency** value (`espboxfilltransparency`). | gameplay — box, box outline, box fill, box colour |
| 47 | VISUALS › PLAYER ESP | name esp<br><sub>`esprealname`</sub> | Toggles **name esp** (`esprealname`). | gameplay — name, name colour |
| 48 | VISUALS › PLAYER ESP | name transparency<br><sub>`esprealnametransparency`</sub> | Sets the **name transparency** value (`esprealnametransparency`). | gameplay — name, name colour |
| 49 | VISUALS › PLAYER ESP | name outline<br><sub>`esprealnameoutline`</sub> | Toggles **name outline** (`esprealnameoutline`). | gameplay — name, name colour |
| 50 | VISUALS › PLAYER ESP | name outline (visible)<br><sub>`esprealnameoutlinevis`</sub> | Toggles **name outline (visible)** (`esprealnameoutlinevis`). | gameplay — name, name colour |
| 51 | VISUALS › PLAYER ESP | health esp<br><sub>`esphealth`</sub> | Toggles **health esp** (`esphealth`). | gameplay — health bar, bar thickness, health colour |
| 52 | VISUALS › PLAYER ESP | health bar thickness<br><sub>`esphealththickness`</sub> | Sets the **health bar thickness** value (`esphealththickness`). | gameplay — health bar, bar thickness, health colour |
| 53 | VISUALS › PLAYER ESP | health glow size<br><sub>`esphealthglowsize`</sub> | Sets the **health glow size** value (`esphealthglowsize`). | gameplay — health bar, bar thickness, health colour |
| 54 | VISUALS › PLAYER ESP | display name esp<br><sub>`espdisplayname`</sub> | Toggles **display name esp** (`espdisplayname`). | gameplay — name, name colour |
| 55 | VISUALS › PLAYER ESP | display name transparency<br><sub>`espdisplaynametransparency`</sub> | Sets the **display name transparency** value (`espdisplaynametransparency`). | gameplay — name, name colour |
| 56 | VISUALS › PLAYER ESP | display name outline<br><sub>`espdisplaynameoutline`</sub> | Toggles **display name outline** (`espdisplaynameoutline`). | gameplay — name, name colour |
| 57 | VISUALS › PLAYER ESP | display name outline (visible)<br><sub>`espdisplaynameoutlinevis`</sub> | Toggles **display name outline (visible)** (`espdisplaynameoutlinevis`). | gameplay — name, name colour |
| 58 | VISUALS › PLAYER ESP | distance esp<br><sub>`espdistance`</sub> | Toggles **distance esp** (`espdistance`). | gameplay — distance |
| 59 | VISUALS › PLAYER ESP | distance transparency<br><sub>`espdistancetransparency`</sub> | Sets the **distance transparency** value (`espdistancetransparency`). | gameplay — distance |
| 60 | VISUALS › PLAYER ESP | distance outline<br><sub>`espdistanceoutline`</sub> | Toggles **distance outline** (`espdistanceoutline`). | gameplay — distance |
| 61 | VISUALS › PLAYER ESP | distance outline (visible)<br><sub>`espdistanceoutlinevis`</sub> | Toggles **distance outline (visible)** (`espdistanceoutlinevis`). | gameplay — distance |
| 62 | VISUALS › PLAYER ESP | weapon esp<br><sub>`espweapon`</sub> | Toggles **weapon esp** (`espweapon`). | gameplay — weapon |
| 63 | VISUALS › PLAYER ESP | weapon transparency<br><sub>`espweapontransparency`</sub> | Sets the **weapon transparency** value (`espweapontransparency`). | gameplay — weapon |
| 64 | VISUALS › PLAYER ESP | weapon outline<br><sub>`espweaponoutline`</sub> | Toggles **weapon outline** (`espweaponoutline`). | gameplay — weapon |
| 65 | VISUALS › PLAYER ESP | weapon outline (visible)<br><sub>`espweaponoutlinevis`</sub> | Toggles **weapon outline (visible)** (`espweaponoutlinevis`). | gameplay — weapon |
| 66 | VISUALS › PLAYER ESP | skeleton esp<br><sub>`espskeleton`</sub> | Toggles **skeleton esp** (`espskeleton`). | gameplay — skeleton |
| 67 | VISUALS › PLAYER ESP | skeleton transparency<br><sub>`espskeletontransparency`</sub> | Sets the **skeleton transparency** value (`espskeletontransparency`). | gameplay — skeleton |
| 68 | VISUALS › PLAYER ESP | chams<br><sub>`espchams`</sub> | Toggles **chams** (`espchams`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 69 | VISUALS › PLAYER ESP | chams visible check<br><sub>`espchamsvisibleonly`</sub> | Toggles **chams visible check** (`espchamsvisibleonly`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 70 | VISUALS › PLAYER ESP | chams transparency<br><sub>`espchamstransparency`</sub> | Sets the **chams transparency** value (`espchamstransparency`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 71 | VISUALS › PLAYER ESP | chams material<br><sub>`espchams_material`</sub> | Chooses the **chams material** option (`espchams_material`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 72 | VISUALS › PLAYER ESP | highlight high kd (>5)<br><sub>`esp_high_kd_marker`</sub> | Toggles **highlight high kd (>5)** (`esp_high_kd_marker`). | gameplay — high kd marker |
| 73 | VISUALS › CORPSE ESP | enable esp<br><sub>`corpseespswitch`</sub> | Toggles **enable esp** (`corpseespswitch`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 74 | VISUALS › CORPSE ESP | show name<br><sub>`corpseespname`</sub> | Toggles **show name** (`corpseespname`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 75 | VISUALS › CORPSE ESP | show distance<br><sub>`corpseespdist`</sub> | Toggles **show distance** (`corpseespdist`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 76 | VISUALS › CORPSE ESP | outline (name + distance)<br><sub>`corpseespoutline`</sub> | Toggles **outline (name + distance)** (`corpseespoutline`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 77 | VISUALS › CROSSHAIR | cursorfont<br><sub>`cursorfont`</sub> | Chooses the **cursorfont** option (`cursorfont`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 78 | VISUALS › CROSSHAIR | enable crosshair<br><sub>`crosshairenable`</sub> | Toggles **enable crosshair** (`crosshairenable`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 79 | VISUALS › CROSSHAIR | speed<br><sub>`crosshairspeed`</sub> | Sets the **speed** value (`crosshairspeed`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 80 | VISUALS › CROSSHAIR | radius<br><sub>`crosshairradius`</sub> | Sets the **radius** value (`crosshairradius`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 81 | VISUALS › CROSSHAIR | thickness<br><sub>`crosshairthickness`</sub> | Sets the **thickness** value (`crosshairthickness`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 82 | VISUALS › CROSSHAIR | gap<br><sub>`crosshairgapsize`</sub> | Sets the **gap** value (`crosshairgapsize`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 83 | VISUALS › CROSSHAIR | math divide gap<br><sub>`crosshairenablegap`</sub> | Toggles **math divide gap** (`crosshairenablegap`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 84 | VISUALS › CROSSHAIR | outline<br><sub>`crosshairenableoutline`</sub> | Toggles **outline** (`crosshairenableoutline`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 85 | VISUALS › CROSSHAIR | resize animation<br><sub>`crosshairenableresize`</sub> | Toggles **resize animation** (`crosshairenableresize`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 86 | VISUALS › CROSSHAIR | dot<br><sub>`crosshairenabledot`</sub> | Toggles **dot** (`crosshairenabledot`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 87 | VISUALS › CROSSHAIR | sussy<br><sub>`crosshairenablenazi`</sub> | Toggles **sussy** (`crosshairenablenazi`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 88 | VISUALS › CROSSHAIR | rainbow<br><sub>`crosshairenablefaggot`</sub> | Toggles **rainbow** (`crosshairenablefaggot`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 89 | VISUALS › CROSSHAIR | text logo<br><sub>`crosshairtextLogo`</sub> | Toggles **text logo** (`crosshairtextLogo`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 90 | VISUALS › CROSSHAIR | text name<br><sub>`crosshairtextName`</sub> | Toggles **text name** (`crosshairtextName`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 91 | VISUALS › CROSSHAIR | logo fade offset<br><sub>`crosshairlogooffset`</sub> | Sets the **logo fade offset** value (`crosshairlogooffset`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 92 | VISUALS › WORLD | enable time changer<br><sub>`enabletimechanger`</sub> | Toggles **enable time changer** (`enabletimechanger`). | gameplay — time of day, clock time |
| 93 | VISUALS › WORLD | time changer<br><sub>`timechanger`</sub> | Sets the **time changer** value (`timechanger`). | gameplay — time of day, clock time |
| 94 | VISUALS › WORLD | enable ambient<br><sub>`ambientswitch`</sub> | Toggles **enable ambient** (`ambientswitch`). | gameplay — ambient, ambient colour |
| 95 | VISUALS › WORLD | no fog<br><sub>`fogswitch`</sub> | Toggles **no fog** (`fogswitch`). | gameplay — fog, fog density, fog colour |
| 96 | VISUALS › WORLD | no grass<br><sub>`grassswitch`</sub> | Toggles **no grass** (`grassswitch`). | gameplay — remove grass |
| 97 | VISUALS › WORLD | custom muzzle flash<br><sub>`custommuzzleflash`</sub> | Toggles **custom muzzle flash** (`custommuzzleflash`). | gameplay — remove muzzle flash |
| 98 | VISUALS › WORLD | no shadows<br><sub>`shadowswitch`</sub> | Toggles **no shadows** (`shadowswitch`). | gameplay — remove shadows |
| 99 | VISUALS › OTHER | fov enabled<br><sub>`fov_enabled`</sub> | Toggles **fov enabled** (`fov_enabled`). | gameplay — fov override, fov value |
| 100 | VISUALS › OTHER | zoom enabled<br><sub>`zoom_enabled`</sub> | Toggles **zoom enabled** (`zoom_enabled`). | gameplay — zoom, zoom value |
| 101 | VISUALS › OTHER | zoom size<br><sub>`zoom_size`</sub> | Sets the **zoom size** value (`zoom_size`). | gameplay — zoom, zoom value |
| 102 | VISUALS › OTHER | fov size<br><sub>`fov_size`</sub> | Sets the **fov size** value (`fov_size`). | gameplay — fov override, fov value |
| 103 | VISUALS › OTHER | no screen effects<br><sub>`noscreenfx`</sub> | Toggles **no screen effects** (`noscreenfx`). | gameplay — screen effect removal, removals |
| 104 | VISUALS › OTHER | remove muzzle flash<br><sub>`nomuzzleflash`</sub> | Toggles **remove muzzle flash** (`nomuzzleflash`). | gameplay — remove muzzle flash |
| 105 | VISUALS › OTHER | hit / kill effect (stars)<br><sub>`killeffect`</sub> | Toggles **hit / kill effect (stars)** (`killeffect`). | gameplay — hit and kill effect, sparkle amount |
| 106 | VISUALS › OTHER | hit effect stars amount<br><sub>`killeffect_amount`</sub> | Sets the **hit effect stars amount** value (`killeffect_amount`). | gameplay — hit and kill effect, sparkle amount |
| 107 | VISUALS › OTHER | Hit Logs<br><sub>`hitlogs_enabled`</sub> | Toggles **Hit Logs** (`hitlogs_enabled`). | gameplay — hit logs |
| 108 | VISUALS › OTHER | Hit Logs Font<br><sub>`hitlogs_font`</sub> | Chooses the **Hit Logs Font** option (`hitlogs_font`). | gameplay — hit logs |
| 109 | VISUALS › OTHER | Hit Logs Text Size<br><sub>`hitlogs_size`</sub> | Sets the **Hit Logs Text Size** value (`hitlogs_size`). | gameplay — hit logs |
| 110 | VISUALS › OTHER | Hit Logs Y Position<br><sub>`hitlogs_y`</sub> | Sets the **Hit Logs Y Position** value (`hitlogs_y`). | gameplay — hit logs |
| 111 | VISUALS › INVENTORY | Inventory Checker<br><sub>`inventoryviewer`</sub> | Toggles **Inventory Checker** (`inventoryviewer`). | gameplay — inventory viewer |
| 112 | VISUALS › INVENTORY | Show Full Inventory<br><sub>`inventoryviewer_full`</sub> | Toggles **Show Full Inventory** (`inventoryviewer_full`). | gameplay — inventory viewer |
| 113 | VISUALS › INVENTORY | Show Inventory Value<br><sub>`inventoryviewer_value`</sub> | Toggles **Show Inventory Value** (`inventoryviewer_value`). | gameplay — inventory viewer |
| 114 | VISUALS › INVENTORY | Inventory Check Corpse<br><sub>`inventoryviewer_corpse`</sub> | Toggles **Inventory Check Corpse** (`inventoryviewer_corpse`). | gameplay — inventory viewer |
| 115 | VISUALS › INVENTORY | Enable Dragging<br><sub>`inventoryviewer_drag`</sub> | Toggles **Enable Dragging** (`inventoryviewer_drag`). | gameplay — inventory viewer |
| 116 | VISUALS › INVENTORY | X Position<br><sub>`inventoryviewer_x`</sub> | Sets the **X Position** value (`inventoryviewer_x`). | gameplay — inventory viewer |
| 117 | VISUALS › INVENTORY | Y Position<br><sub>`inventoryviewer_y`</sub> | Sets the **Y Position** value (`inventoryviewer_y`). | gameplay — inventory viewer |
| 118 | VISUALS › INVENTORY | Icon Scale<br><sub>`inventoryviewer_scale`</sub> | Sets the **Icon Scale** value (`inventoryviewer_scale`). | gameplay — inventory viewer |
| 119 | VISUALS › INVENTORY | Spacing<br><sub>`inventoryviewer_spacing`</sub> | Sets the **Spacing** value (`inventoryviewer_spacing`). | gameplay — inventory viewer |
| 120 | VISUALS › INVENTORY | Refresh Delay<br><sub>`inventoryviewer_d`</sub> | Sets the **Refresh Delay** value (`inventoryviewer_d`). | gameplay — inventory viewer |
| 121 | VISUALS › INVENTORY | Custom Colors<br><sub>`inv_custom_colors`</sub> | Toggles **Custom Colors** (`inv_custom_colors`). | gameplay — inventory viewer |
| 122 | VISUALS › INVENTORY | Glow Intensity<br><sub>`inv_glow_intensity`</sub> | Sets the **Glow Intensity** value (`inv_glow_intensity`). | gameplay — inventory viewer |
| 123 | VISUALS › INVENTORY | Items to Find<br><sub>`inv_item_finder`</sub> | Chooses the **Items to Find** option (`inv_item_finder`). | gameplay — item finder, item finder glow |
| 124 | VISUALS › INVENTORY | Enable Item Finder<br><sub>`inv_finder_enabled`</sub> | Toggles **Enable Item Finder** (`inv_finder_enabled`). | gameplay — item finder, item finder glow |
| 125 | VISUALS › INVENTORY | neon glow size<br><sub>`inv_finder_glow_size`</sub> | Sets the **neon glow size** value (`inv_finder_glow_size`). | gameplay — item finder, item finder glow |
| 126 | VISUALS › INVENTORY | Finder X Position<br><sub>`inv_finder_x`</sub> | Sets the **Finder X Position** value (`inv_finder_x`). | gameplay — item finder, item finder glow |
| 127 | VISUALS › INVENTORY | Finder Y Position<br><sub>`inv_finder_y`</sub> | Sets the **Finder Y Position** value (`inv_finder_y`). | gameplay — item finder, item finder glow |
| 128 | VISUALS › OTHER | X<br><sub>`viewmodel_x`</sub> | Sets the **X** value (`viewmodel_x`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 129 | VISUALS › OTHER | Y<br><sub>`viewmodel_y`</sub> | Sets the **Y** value (`viewmodel_y`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 130 | VISUALS › OTHER | Z<br><sub>`viewmodel_z`</sub> | Sets the **Z** value (`viewmodel_z`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 131 | VISUALS › OTHER | arm chams<br><sub>`ac`</sub> | Toggles **arm chams** (`ac`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 132 | VISUALS › OTHER | remove arms (viewmodel)<br><sub>`noarms`</sub> | Toggles **remove arms (viewmodel)** (`noarms`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 133 | VISUALS › OTHER | gun chams<br><sub>`gm`</sub> | Toggles **gun chams** (`gm`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 134 | VISUALS › OTHER | arm chams material<br><sub>`acm`</sub> | Chooses the **arm chams material** option (`acm`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 135 | VISUALS › OTHER | gun chams material<br><sub>`gcm`</sub> | Chooses the **gun chams material** option (`gcm`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 136 | VISUALS › OTHER | force render all players (3k max)<br><sub>`force_render`</sub> | Toggles **force render all players (3k max)** (`force_render`). | gameplay — force render |
| 137 | MISC › CHARACTER | speedhack enabled<br><sub>`speedhack_enabled`</sub> | Toggles **speedhack enabled** (`speedhack_enabled`). | gameplay — speed hack, speed |
| 138 | MISC › CHARACTER | speed<br><sub>`speedhack_speed`</sub> | Sets the **speed** value (`speedhack_speed`). | gameplay — speed hack, speed |
| 139 | MISC › CHARACTER | third person<br><sub>`thirdperson_enabled`</sub> | Toggles **third person** (`thirdperson_enabled`). | gameplay — third person, third person distance |
| 140 | MISC › CHARACTER | distance<br><sub>`thirdperson_distance`</sub> | Sets the **distance** value (`thirdperson_distance`). | gameplay — third person, third person distance |
| 141 | MISC › CHARACTER | Jesus (walk on water)<br><sub>`jesus_walk_water`</sub> | Toggles **Jesus (walk on water)** (`jesus_walk_water`). | gameplay — walk on water |
| 142 | MISC › MISC | target info panel<br><sub>`silentaim_indicator`</sub> | Toggles **target info panel** (`silentaim_indicator`). | gameplay — target indicator, target line, indicator colour |
| 143 | MISC › MISC | panel transparency<br><sub>`tipanel_transparency`</sub> | Sets the **panel transparency** value (`tipanel_transparency`). | gameplay — target indicator, target line, indicator colour |
| 144 | MISC › MISC | target line<br><sub>`silentaim_targetline`</sub> | Toggles **target line** (`silentaim_targetline`). | gameplay — target indicator, target line, indicator colour |
| 145 | MISC › MISC | panel X<br><sub>`tipanel_x`</sub> | Sets the **panel X** value (`tipanel_x`). | gameplay — target indicator, target line, indicator colour |
| 146 | MISC › MISC | panel Y<br><sub>`tipanel_y`</sub> | Sets the **panel Y** value (`tipanel_y`). | gameplay — target indicator, target line, indicator colour |
| 147 | MISC › MISC | custom hit sound<br><sub>`custom_hitsound_enable`</sub> | Toggles **custom hit sound** (`custom_hitsound_enable`). | gameplay — hit sound, hit sound volume |
| 148 | MISC › MISC | hit sound<br><sub>`custom_hitsound_select`</sub> | Chooses the **hit sound** option (`custom_hitsound_select`). | gameplay — hit sound, hit sound volume |
| 149 | MISC › MISC | hit sound volume<br><sub>`custom_hitsound_vol`</sub> | Sets the **hit sound volume** value (`custom_hitsound_vol`). | gameplay — hit sound, hit sound volume |
| 150 | MISC › MISC | custom gun sound<br><sub>`custom_gunsound_enable`</sub> | Toggles **custom gun sound** (`custom_gunsound_enable`). | gameplay — hit sound, hit sound volume |
| 151 | MISC › MISC | gun sound<br><sub>`custom_gunsound_select`</sub> | Chooses the **gun sound** option (`custom_gunsound_select`). | gameplay — hit sound, hit sound volume |
| 152 | MISC › MISC | gun sound volume<br><sub>`custom_gunsound_vol`</sub> | Sets the **gun sound volume** value (`custom_gunsound_vol`). | gameplay — hit sound, hit sound volume |
| 153 | MISC › MISC | hitmarker sounds volume<br><sub>`hitmarker_sounds_volume`</sub> | Sets the **hitmarker sounds volume** value (`hitmarker_sounds_volume`). | gameplay — hit sound, hit sound volume |
| 154 | MISC › MISC | unlock all skins (client)<br><sub>`unlock_all_skins`</sub> | Toggles **unlock all skins (client)** (`unlock_all_skins`). | gameplay — unlock all skins |
| 155 | MISC › FLYHACK | flyhack enabled<br><sub>`flyhack_enabled`</sub> | Toggles **flyhack enabled** (`flyhack_enabled`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 156 | MISC › FLYHACK | speed<br><sub>`flyhack_speed`</sub> | Sets the **speed** value (`flyhack_speed`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 157 | MISC › FLYHACK | y speed<br><sub>`flyhack_y_speed`</sub> | Sets the **y speed** value (`flyhack_y_speed`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 158 | CONFIG › THEME CONFIG | show keybinds<br><sub>`keybindshoww`</sub> | Toggles **show keybinds** (`keybindshoww`). | Config › interface › **floating keybind list** toggle (`ovx_keybind_list`) shows the floating keybind list. |
| 159 | COMBAT › ANTI AIM | anti aim enabled<br><sub>`aa_enabled`</sub> | Toggles **anti aim enabled** (`aa_enabled`). | gameplay — anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 160 | COMBAT › ANTI AIM | anti aim mode<br><sub>`aa_mode`</sub> | Chooses the **anti aim mode** option (`aa_mode`). | gameplay — anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 161 | COMBAT › ANTI AIM | yaw offset<br><sub>`aa_yaw_offset`</sub> | Sets the **yaw offset** value (`aa_yaw_offset`). | gameplay — anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 162 | COMBAT › ANTI AIM | direction look changer (tilt)<br><sub>`aa_pitch_value`</sub> | Sets the **direction look changer (tilt)** value (`aa_pitch_value`). | gameplay — anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 163 | COMBAT › ANTI AIM | fake lag desync<br><sub>`fake_lag_enabled`</sub> | Toggles **fake lag desync** (`fake_lag_enabled`). | gameplay — fake lag, lag interval |
| 164 | COMBAT › ANTI AIM | fake lag interval<br><sub>`fake_lag_interval`</sub> | Sets the **fake lag interval** value (`fake_lag_interval`). | gameplay — fake lag, lag interval |
| 165 | COMBAT › ANTI AIM | visualize server pos<br><sub>`visualize_server_pos`</sub> | Toggles **visualize server pos** (`visualize_server_pos`). | gameplay — server position, ghost glow, ghost transparency |
| 166 | COMBAT › ANTI AIM | visualize transparency<br><sub>`visualize_transparency`</sub> | Sets the **visualize transparency** value (`visualize_transparency`). | gameplay — server position, ghost glow, ghost transparency |
| 167 | COMBAT › ANTI AIM | custom position offset<br><sub>`aa_custom_offset`</sub> | Toggles **custom position offset** (`aa_custom_offset`). | gameplay — custom position offset, offset radius |
| 168 | COMBAT › ANTI AIM | offset radius<br><sub>`aa_custom_offset_radius`</sub> | Sets the **offset radius** value (`aa_custom_offset_radius`). | gameplay — custom position offset, offset radius |
| 169 | COMBAT › ANTI AIM | floor clip<br><sub>`aa_floor_clip`</sub> | Toggles **floor clip** (`aa_floor_clip`). | gameplay — floor clip |
| 170 | COMBAT › ANTI AIM | floor clip depth<br><sub>`aa_floor_clip_depth`</sub> | Sets the **floor clip depth** value (`aa_floor_clip_depth`). | gameplay — floor clip |
| 171 | COMBAT › ANTI AIM | ug resolver (hold X)<br><sub>`ug_resolver`</sub> | Toggles **ug resolver (hold X)** (`ug_resolver`). | gameplay — underground bind resolver, bind resolver depth, underground bind |
| 172 | COMBAT › ANTI AIM | ug resolver depth<br><sub>`ug_resolver_depth`</sub> | Sets the **ug resolver depth** value (`ug_resolver_depth`). | gameplay — underground bind resolver, bind resolver depth, underground bind |
| 173 | COMBAT › TP KILL | neon glow size<br><sub>`tpkill_glow_size`</sub> | Sets the **neon glow size** value (`tpkill_glow_size`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 174 | COMBAT › TP KILL | show charge bar<br><sub>`tpkill_show_bar`</sub> | Toggles **show charge bar** (`tpkill_show_bar`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 175 | COMBAT › TP KILL | auto look at target<br><sub>`tpkill_autolook`</sub> | Toggles **auto look at target** (`tpkill_autolook`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 176 | COMBAT › TP KILL | auto triggerbot<br><sub>`tpkill_autotbot`</sub> | Toggles **auto triggerbot** (`tpkill_autotbot`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 177 | MISC › MOVEMENT | bunny hop<br><sub>`bunnyhop_enabled`</sub> | Toggles **bunny hop** (`bunnyhop_enabled`). | gameplay — bunny hop |
| 178 | MISC › MOVEMENT | jump power<br><sub>`bunnyhop_power`</sub> | Sets the **jump power** value (`bunnyhop_power`). | gameplay — bunny hop |
| 179 | MISC › MOVEMENT | no fall damage<br><sub>`no_fall`</sub> | Toggles **no fall damage** (`no_fall`). | gameplay — no fall damage |
| 180 | MISC › DETECTOR | mod detector<br><sub>`mod_detector`</sub> | Toggles **mod detector** (`mod_detector`). | gameplay — mod detector, cheater detector |
| 181 | MISC › DETECTOR | cheater detector (requires mod detector)<br><sub>`cheat_detector`</sub> | Toggles **cheater detector (requires mod detector)** (`cheat_detector`). | gameplay — mod detector, cheater detector |
| 182 | VISUALS › FREECAM | show distance esp<br><sub>`freecam_show_distance`</sub> | Toggles **show distance esp** (`freecam_show_distance`). | gameplay — freecam, freecam speed |
| 183 | VISUALS › FREECAM | Vis-Check From Real Character<br><sub>`freecam_vis_original`</sub> | Toggles **Vis-Check From Real Character** (`freecam_vis_original`). | gameplay — freecam, freecam speed |
| 184 | VISUALS › FREECAM | freecam speed<br><sub>`freecam_speed`</sub> | Sets the **freecam speed** value (`freecam_speed`). | gameplay — freecam, freecam speed |
| 185 | KEYBINDS › key picker | resolve desync<br><sub>`resolve_desync_bind`</sub> | Binds a key to **resolve desync** (`resolve_desync_bind`). | - No Comparison |
| 186 | KEYBINDS › key picker | lift enemy hitboxes<br><sub>`lifthitboxes_bind`</sub> | Binds a key to **lift enemy hitboxes** (`lifthitboxes_bind`). | - No Comparison |
| 187 | KEYBINDS › key picker | trigger bot<br><sub>`triggerbot_bind`</sub> | Binds a key to **trigger bot** (`triggerbot_bind`). | - No Comparison |
| 188 | KEYBINDS › key picker | zoom bind<br><sub>`zoom_bind`</sub> | Binds a key to **zoom bind** (`zoom_bind`). | - No Comparison |
| 189 | KEYBINDS › key picker | force render<br><sub>`force_render_bind`</sub> | Binds a key to **force render** (`force_render_bind`). | - No Comparison |
| 190 | KEYBINDS › key picker | third person<br><sub>`thirdperson_bind`</sub> | Binds a key to **third person** (`thirdperson_bind`). | - No Comparison |
| 191 | KEYBINDS › key picker | flyhack<br><sub>`flyhack_bind`</sub> | Binds a key to **flyhack** (`flyhack_bind`). | - No Comparison |
| 192 | KEYBINDS › key picker | fake lag desync<br><sub>`fake_lag_bind`</sub> | Binds a key to **fake lag desync** (`fake_lag_bind`). | - No Comparison |
| 193 | KEYBINDS › key picker | tp kill bind<br><sub>`tpkill_key`</sub> | Binds a key to **tp kill bind** (`tpkill_key`). | - No Comparison |
| 194 | KEYBINDS › key picker | bunny hop bind<br><sub>`bunnyhop_key`</sub> | Binds a key to **bunny hop bind** (`bunnyhop_key`). | - No Comparison |
| 195 | KEYBINDS › key picker | freecam<br><sub>`freecam_bind`</sub> | Binds a key to **freecam** (`freecam_bind`). | - No Comparison |

## Tomboy Hook

198 controls, 196 of them have an OverTonight equivalent.

| # | Lucky location | Lucky feature | Lucky behaviour | OverTonight equivalent |
| --: | --- | --- | --- | --- |
| 1 | Settings › Settings | Rejoin<br><sub>`Watermark`</sub> | Runs the **Rejoin** action. | Misc › tools › **toggle status bar** button shows or hides the 342×40 status chip (`src/ovx/statusbar.lua`). |
| 2 | Settings › Settings | Unload<br><sub>`Watermark`</sub> | Runs the **Unload** action. | Config › quick actions › **unload everything** button (also in Misc › about) tears the whole runtime down (`OVX.unload()`). |
| 3 | Settings › Settings | Watermark<br><sub>`Watermark`</sub> | Toggles **Watermark** (`Watermark`). | Misc › tools › **toggle status bar** button shows or hides the 342×40 status chip (`src/ovx/statusbar.lua`). |
| 4 | Settings › Settings | Keybind List<br><sub>`Keybind list`</sub> | Toggles **Keybind List** (`Keybind list`). | Config › interface › **floating keybind list** toggle (`ovx_keybind_list`) shows the floating keybind list. |
| 5 | Settings › Settings | Moderator List<br><sub>`Moderator list`</sub> | Toggles **Moderator List** (`Moderator list`). | - No Comparison |
| 6 | Settings › Configs | Profiles list<br><sub>`Profiles list`</sub> | Chooses the **Profiles list** option (`Profiles list`). | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 7 | Settings › Configs | Create | Runs the **Create** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 8 | Settings › Configs | Delete | Runs the **Delete** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 9 | Settings › Configs | Load | Runs the **Load** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 10 | Settings › Configs | Save | Runs the **Save** action. | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
| 11 | Settings › Configs | Refresh | Runs the **Refresh** action. | - No Comparison |
| 12 | Combat › Silent Aim | Silent Aim<br><sub>`sa_enabled`</sub> | Toggles **Silent Aim** (`sa_enabled`). | gameplay — silent aim, hit part, random hit part, fov check, fov radius, hit chance, wall check, wallbang, corner shot, corner distance, dead check, maximum distance |
| 13 | Combat › Silent Aim | Aim Part<br><sub>`sa_hitreg`</sub> | Chooses the **Aim Part** option (`sa_hitreg`). | gameplay — hit part, random hit part |
| 14 | Combat › Silent Aim | Randomize Hit Part<br><sub>`sa_random_part`</sub> | Toggles **Randomize Hit Part** (`sa_random_part`). | gameplay — random hit part |
| 15 | Combat › Silent Aim | Instant Hit<br><sub>`sa_instant`</sub> | Toggles **Instant Hit** (`sa_instant`). | gameplay — instant hit |
| 16 | Combat › Silent Aim | Wallbang<br><sub>`sa_wallbang`</sub> | Toggles **Wallbang** (`sa_wallbang`). | gameplay — wall check, wallbang |
| 17 | Combat › Silent Aim | Manipulation<br><sub>`sa_corner`</sub> | Toggles **Manipulation** (`sa_corner`). | gameplay — corner shot, corner distance |
| 18 | Combat › Silent Aim | Manipulation Distance<br><sub>`sa_corner_dist`</sub> | Sets the **Manipulation Distance** value (`sa_corner_dist`). | gameplay — corner shot, corner distance |
| 19 | Combat › Silent Aim | Crosshair Status<br><sub>`sa_crosshairstat`</sub> | Toggles **Crosshair Status** (`sa_crosshairstat`). | gameplay — target indicator, target line, indicator colour |
| 20 | Combat › Silent Aim | Target AI<br><sub>`sa_npcaim`</sub> | Toggles **Target AI** (`sa_npcaim`). | gameplay — target ai, target helicopter |
| 21 | Combat › Silent Aim | Target Heli<br><sub>`sa_heliaim`</sub> | Toggles **Target Heli** (`sa_heliaim`). | gameplay — target ai, target helicopter |
| 22 | Combat › Silent Aim | Use FOV<br><sub>`sa_fov`</sub> | Toggles **Use FOV** (`sa_fov`). | gameplay — fov check, fov radius |
| 23 | Combat › Silent Aim | Show FOV Circle<br><sub>`sa_fov_show`</sub> | Toggles **Show FOV Circle** (`sa_fov_show`). | gameplay — fov check, fov radius |
| 24 | Combat › Silent Aim | FOV Outline Glow<br><sub>`sa_fov_outline`</sub> | Toggles **FOV Outline Glow** (`sa_fov_outline`). | gameplay — fov check, fov radius |
| 25 | Combat › Silent Aim | FOV Size<br><sub>`sa_fov_size`</sub> | Sets the **FOV Size** value (`sa_fov_size`). | gameplay — fov check, fov radius |
| 26 | Combat › Silent Aim | FOV Glow Intensity<br><sub>`sa_fov_glow`</sub> | Sets the **FOV Glow Intensity** value (`sa_fov_glow`). | gameplay — fov check, fov radius |
| 27 | Combat › Options | Bullet Tracer<br><sub>`sa_tracer`</sub> | Toggles **Bullet Tracer** (`sa_tracer`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 28 | Combat › Options | Tracer Style<br><sub>`sa_tracer_style`</sub> | Chooses the **Tracer Style** option (`sa_tracer_style`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 29 | Combat › Options | Tracer Thickness<br><sub>`sa_tracer_thick`</sub> | Sets the **Tracer Thickness** value (`sa_tracer_thick`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 30 | Combat › Options | Tracer Lifetime<br><sub>`sa_tracer_life`</sub> | Sets the **Tracer Lifetime** value (`sa_tracer_life`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 31 | Combat › Options | Instant Equip<br><sub>`instant_equip`</sub> | Toggles **Instant Equip** (`instant_equip`). | gameplay — instant equip |
| 32 | Combat › Options | Auto Shoot Packet<br><sub>`autoshoot_packet`</sub> | Toggles **Auto Shoot Packet** (`autoshoot_packet`). | gameplay — auto shoot, auto shoot delay, shoot on corner shot |
| 33 | Combat › Options | Packet Prediction<br><sub>`packetpred_tog`</sub> | Toggles **Packet Prediction** (`packetpred_tog`). | gameplay — packet prediction, hitscan, shoot speed |
| 34 | Combat › Options | Hitscan<br><sub>`packetscan_tog`</sub> | Toggles **Hitscan** (`packetscan_tog`). | gameplay — packet prediction, hitscan, shoot speed |
| 35 | Combat › Options | Hitscan Walls<br><sub>`packetthruscan_tog`</sub> | Toggles **Hitscan Walls** (`packetthruscan_tog`). | gameplay — wall check, wallbang |
| 36 | Combat › Options | Shoot Speed Mult<br><sub>`shootspeed_slider`</sub> | Sets the **Shoot Speed Mult** value (`shootspeed_slider`). | gameplay — packet prediction, hitscan, shoot speed |
| 37 | Combat › Triggerbot | Enabled<br><sub>`triggerbot_on`</sub> | Toggles **Enabled** (`triggerbot_on`). | gameplay — auto shoot, auto shoot delay, shoot on corner shot |
| 38 | Combat › Triggerbot | Shoot On Manipulated<br><sub>`triggerbot_manip`</sub> | Toggles **Shoot On Manipulated** (`triggerbot_manip`). | gameplay — auto shoot, auto shoot delay, shoot on corner shot |
| 39 | Combat › Gun Mods | No Spread<br><sub>`gm_nospread`</sub> | Toggles **No Spread** (`gm_nospread`). | gameplay — no spread |
| 40 | Combat › Gun Mods | No Gun Bob<br><sub>`gm_nobob`</sub> | Toggles **No Gun Bob** (`gm_nobob`). | gameplay — no gun bob |
| 41 | Combat › Gun Mods | Instant Aim<br><sub>`gm_instantaim`</sub> | Toggles **Instant Aim** (`gm_instantaim`). | gameplay — instant aim |
| 42 | Combat › Gun Mods | Force Auto<br><sub>`gm_forceauto`</sub> | Toggles **Force Auto** (`gm_forceauto`). | gameplay — unlock fire modes |
| 43 | Combat › Gun Mods | Rapid Fire<br><sub>`gm_rapidfire`</sub> | Toggles **Rapid Fire** (`gm_rapidfire`). | gameplay — rapid fire, shots per second |
| 44 | Combat › Gun Mods | Rapid Fire Delay<br><sub>`gm_rapidfire_delay`</sub> | Sets the **Rapid Fire Delay** value (`gm_rapidfire_delay`). | gameplay — rapid fire, shots per second |
| 45 | Combat › Gun Mods | Instant Mosin (R7)<br><sub>`gm_rapidr7`</sub> | Toggles **Instant Mosin (R7)** (`gm_rapidr7`). | gameplay — instant mosin (r7) |
| 46 | Combat › Gun Mods | No Recoil<br><sub>`gm_norecoil`</sub> | Toggles **No Recoil** (`gm_norecoil`). | gameplay — no recoil |
| 47 | Combat › Anti Aim | Enabled<br><sub>`aa_enabled`</sub> | Toggles **Enabled** (`aa_enabled`). | gameplay — anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 48 | Combat › Anti Aim | Mode<br><sub>`aa_mode`</sub> | Chooses the **Mode** option (`aa_mode`). | gameplay — anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 49 | Combat › Anti Aim | Yaw Offset<br><sub>`aa_yaw`</sub> | Sets the **Yaw Offset** value (`aa_yaw`). | gameplay — anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 50 | Combat › Anti Aim | Pitch Tilt<br><sub>`aa_pitch`</sub> | Sets the **Pitch Tilt** value (`aa_pitch`). | gameplay — anti aim, anti aim mode, anti aim yaw, anti aim pitch |
| 51 | Combat › Anti Aim | Fake Lag<br><sub>`fakelag_on`</sub> | Toggles **Fake Lag** (`fakelag_on`). | gameplay — fake lag, lag interval |
| 52 | Combat › Anti Aim | Fake Lag Interval<br><sub>`fakelag_int`</sub> | Sets the **Fake Lag Interval** value (`fakelag_int`). | gameplay — fake lag, lag interval |
| 53 | Combat › Anti Aim | Resolve Desync<br><sub>`resolve_desync_tog`</sub> | Toggles **Resolve Desync** (`resolve_desync_tog`). | gameplay — resolve desync |
| 54 | Combat › Options | Visualize Server Pos<br><sub>`vis_server_pos`</sub> | Toggles **Visualize Server Pos** (`vis_server_pos`). | gameplay — server position, ghost glow, ghost transparency |
| 55 | Combat › Options | Visualize Transparency<br><sub>`vis_server_trans`</sub> | Sets the **Visualize Transparency** value (`vis_server_trans`). | gameplay — server position, ghost glow, ghost transparency |
| 56 | Combat › Options | Custom Offset<br><sub>`aa_cust_offset`</sub> | Toggles **Custom Offset** (`aa_cust_offset`). | gameplay — custom position offset, offset radius |
| 57 | Combat › Options | Offset Radius<br><sub>`aa_cust_rad`</sub> | Sets the **Offset Radius** value (`aa_cust_rad`). | gameplay — custom position offset, offset radius |
| 58 | Combat › Options | Floor Clip<br><sub>`aa_floor_clip`</sub> | Toggles **Floor Clip** (`aa_floor_clip`). | gameplay — floor clip |
| 59 | Combat › Options | Floor Clip Depth<br><sub>`aa_floor_depth`</sub> | Sets the **Floor Clip Depth** value (`aa_floor_depth`). | gameplay — floor clip |
| 60 | Combat › Options | UG Resolver (Hold X)<br><sub>`ug_resolver_tog`</sub> | Toggles **UG Resolver (Hold X)** (`ug_resolver_tog`). | gameplay — underground bind resolver, bind resolver depth, underground bind |
| 61 | Combat › Options | UG Resolver Depth<br><sub>`ug_resolver_d`</sub> | Sets the **UG Resolver Depth** value (`ug_resolver_d`). | gameplay — underground bind resolver, bind resolver depth, underground bind |
| 62 | Combat › TP Kill | TP Kill<br><sub>`tpkill_on`</sub> | Toggles **TP Kill** (`tpkill_on`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 63 | Combat › TP Kill | Show Charge Bar<br><sub>`tpkill_bar`</sub> | Toggles **Show Charge Bar** (`tpkill_bar`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 64 | Combat › Options | Height Offset<br><sub>`tpkill_h`</sub> | Sets the **Height Offset** value (`tpkill_h`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 65 | Combat › Options | Auto Look At Target<br><sub>`tpkill_autolook`</sub> | Toggles **Auto Look At Target** (`tpkill_autolook`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 66 | Combat › Options | Auto Triggerbot<br><sub>`tpkill_autotbot`</sub> | Toggles **Auto Triggerbot** (`tpkill_autotbot`). | gameplay — tp kill, tp kill charge, tp kill auto look |
| 67 | Visuals › Player ESP | Font<br><sub>`esp_font`</sub> | Chooses the **Font** option (`esp_font`). | gameplay — player esp, render distance, font |
| 68 | Visuals › Player ESP | Font Size<br><sub>`esp_fontsize`</sub> | Sets the **Font Size** value (`esp_fontsize`). | gameplay — player esp, render distance, font |
| 69 | Visuals › Player ESP | Force Render All<br><sub>`ov_forcerender`</sub> | Toggles **Force Render All** (`ov_forcerender`). | gameplay — player esp, render distance, font |
| 70 | Visuals › Player ESP | Infinite Range<br><sub>`esp_infinite`</sub> | Toggles **Infinite Range** (`esp_infinite`). | gameplay — player esp, render distance, font |
| 71 | Visuals › Player ESP | Enable ESP<br><sub>`esp_on`</sub> | Toggles **Enable ESP** (`esp_on`). | gameplay — player esp, render distance, font |
| 72 | Visuals › Player ESP | Box ESP<br><sub>`esp_box`</sub> | Toggles **Box ESP** (`esp_box`). | gameplay — box, box outline, box fill, box colour |
| 73 | Visuals › Player ESP | Box Fill<br><sub>`esp_boxfill`</sub> | Toggles **Box Fill** (`esp_boxfill`). | gameplay — box, box outline, box fill, box colour |
| 74 | Visuals › Player ESP | Name ESP<br><sub>`esp_name`</sub> | Toggles **Name ESP** (`esp_name`). | gameplay — name, name colour |
| 75 | Visuals › Player ESP | Health Bar<br><sub>`esp_health`</sub> | Toggles **Health Bar** (`esp_health`). | gameplay — health bar, bar thickness, health colour |
| 76 | Visuals › Player ESP | Distance<br><sub>`esp_dist`</sub> | Toggles **Distance** (`esp_dist`). | gameplay — distance |
| 77 | Visuals › Player ESP | Text Outline<br><sub>`esp_dist_outline`</sub> | Toggles **Text Outline** (`esp_dist_outline`). | gameplay — distance |
| 78 | Visuals › Player ESP | Weapon ESP<br><sub>`esp_weapon`</sub> | Toggles **Weapon ESP** (`esp_weapon`). | gameplay — weapon |
| 79 | Visuals › Player ESP | Skeleton<br><sub>`esp_skeleton`</sub> | Toggles **Skeleton** (`esp_skeleton`). | gameplay — skeleton |
| 80 | Visuals › Player ESP | Chams<br><sub>`esp_chams`</sub> | Toggles **Chams** (`esp_chams`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 81 | Visuals › Player ESP | Chams Outline<br><sub>`esp_chams_outline`</sub> | Toggles **Chams Outline** (`esp_chams_outline`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 82 | Visuals › Player ESP | Chams Visible Only<br><sub>`esp_chams_vis`</sub> | Toggles **Chams Visible Only** (`esp_chams_vis`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 83 | Visuals › Player ESP | Chams Material<br><sub>`esp_chams_mat`</sub> | Chooses the **Chams Material** option (`esp_chams_mat`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 84 | Visuals › Player ESP | Rainbow Chams<br><sub>`esp_chams_rainbow`</sub> | Toggles **Rainbow Chams** (`esp_chams_rainbow`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 85 | Visuals › Player ESP | Pulse Chams<br><sub>`esp_chams_pulse`</sub> | Toggles **Pulse Chams** (`esp_chams_pulse`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 86 | Visuals › Player ESP | Visible Split Chams<br><sub>`esp_chams_split`</sub> | Toggles **Visible Split Chams** (`esp_chams_split`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 87 | Visuals › Player ESP | Health Color Chams<br><sub>`esp_chams_health`</sub> | Toggles **Health Color Chams** (`esp_chams_health`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 88 | Visuals › Player ESP | Outline Pulse Chams<br><sub>`esp_chams_outpulse`</sub> | Toggles **Outline Pulse Chams** (`esp_chams_outpulse`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 89 | Visuals › Player ESP | Strobe Chams<br><sub>`esp_chams_strobe`</sub> | Toggles **Strobe Chams** (`esp_chams_strobe`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 90 | Visuals › Player ESP | Team Color Chams<br><sub>`esp_chams_team`</sub> | Toggles **Team Color Chams** (`esp_chams_team`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 91 | Visuals › Player ESP | Chams Intensity (0=solid, 0.5=default, 1=fade)<br><sub>`esp_chams_intensity`</sub> | Sets the **Chams Intensity (0=solid, 0.5=default, 1=fade)** value (`esp_chams_intensity`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 92 | Visuals › Player ESP | Chams Saturation<br><sub>`esp_chams_sat`</sub> | Sets the **Chams Saturation** value (`esp_chams_sat`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 93 | Visuals › Options | Health Bar Thickness<br><sub>`esp_hthick`</sub> | Sets the **Health Bar Thickness** value (`esp_hthick`). | gameplay — health bar, bar thickness, health colour |
| 94 | Visuals › Options | Health Glow Size<br><sub>`esp_hglowsize`</sub> | Sets the **Health Glow Size** value (`esp_hglowsize`). | gameplay — health bar, bar thickness, health colour |
| 95 | Visuals › Corpse ESP | Enable<br><sub>`cesp_on`</sub> | Toggles **Enable** (`cesp_on`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 96 | Visuals › Corpse ESP | Show Name<br><sub>`cesp_name`</sub> | Toggles **Show Name** (`cesp_name`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 97 | Visuals › Corpse ESP | Show Distance<br><sub>`cesp_dist`</sub> | Toggles **Show Distance** (`cesp_dist`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 98 | Visuals › Corpse ESP | Outline<br><sub>`cesp_outline`</sub> | Toggles **Outline** (`cesp_outline`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 99 | Misc › Crosshair | Enable<br><sub>`ch_on`</sub> | Toggles **Enable** (`ch_on`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 100 | Misc › Crosshair | Speed<br><sub>`ch_speed`</sub> | Sets the **Speed** value (`ch_speed`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 101 | Misc › Crosshair | Radius<br><sub>`ch_radius`</sub> | Sets the **Radius** value (`ch_radius`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 102 | Misc › Crosshair | Thickness<br><sub>`ch_thick`</sub> | Sets the **Thickness** value (`ch_thick`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 103 | Misc › Crosshair | Gap<br><sub>`ch_gap`</sub> | Sets the **Gap** value (`ch_gap`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 104 | Misc › Inventory | Inventory Checker<br><sub>`inv_on`</sub> | Toggles **Inventory Checker** (`inv_on`). | gameplay — inventory viewer |
| 105 | Misc › Inventory | Show Full Inventory<br><sub>`inv_full`</sub> | Toggles **Show Full Inventory** (`inv_full`). | gameplay — inventory viewer |
| 106 | Misc › Inventory | Show Value<br><sub>`inv_value`</sub> | Toggles **Show Value** (`inv_value`). | gameplay — inventory viewer |
| 107 | Misc › Inventory | Check Corpse<br><sub>`inv_corpse`</sub> | Toggles **Check Corpse** (`inv_corpse`). | gameplay — inventory viewer |
| 108 | Misc › Inventory | Enable Dragging<br><sub>`inv_drag`</sub> | Toggles **Enable Dragging** (`inv_drag`). | gameplay — inventory viewer |
| 109 | Misc › Inventory | Size<br><sub>`inv_scale`</sub> | Sets the **Size** value (`inv_scale`). | gameplay — inventory viewer |
| 110 | Misc › Item Finder | Items To Find<br><sub>`inv_finder_item`</sub> | Chooses the **Items To Find** option (`inv_finder_item`). | gameplay — item finder, item finder glow |
| 111 | Misc › Item Finder | Enable Item Finder<br><sub>`inv_finder_on`</sub> | Toggles **Enable Item Finder** (`inv_finder_on`). | gameplay — item finder, item finder glow |
| 112 | Misc › Item Finder | Glow Size<br><sub>`inv_finder_glow`</sub> | Sets the **Glow Size** value (`inv_finder_glow`). | gameplay — item finder, item finder glow |
| 113 | Misc › Item Finder | Finder X Position<br><sub>`inv_finder_x`</sub> | Sets the **Finder X Position** value (`inv_finder_x`). | gameplay — item finder, item finder glow |
| 114 | Misc › Item Finder | Finder Y Position<br><sub>`inv_finder_y`</sub> | Sets the **Finder Y Position** value (`inv_finder_y`). | gameplay — item finder, item finder glow |
| 115 | Misc › Lighting | Time Changer<br><sub>`w_timeon`</sub> | Toggles **Time Changer** (`w_timeon`). | gameplay — time of day, clock time |
| 116 | Misc › Lighting | Time<br><sub>`w_time`</sub> | Sets the **Time** value (`w_time`). | gameplay — time of day, clock time |
| 117 | Misc › Lighting | Ambient<br><sub>`w_ambient`</sub> | Toggles **Ambient** (`w_ambient`). | gameplay — ambient, ambient colour |
| 118 | Misc › Lighting | No Fog<br><sub>`w_nofog`</sub> | Toggles **No Fog** (`w_nofog`). | gameplay — fog, fog density, fog colour |
| 119 | Misc › Lighting | No Grass<br><sub>`w_nograss`</sub> | Toggles **No Grass** (`w_nograss`). | gameplay — remove grass |
| 120 | Misc › Lighting | No Clouds<br><sub>`w_noclouds`</sub> | Toggles **No Clouds** (`w_noclouds`). | gameplay — remove clouds |
| 121 | Misc › Lighting | Custom Skybox<br><sub>`w_skybox`</sub> | Chooses the **Custom Skybox** option (`w_skybox`). | gameplay — skybox |
| 122 | Misc › Lighting | No Shadows<br><sub>`w_noshadow`</sub> | Toggles **No Shadows** (`w_noshadow`). | gameplay — remove shadows |
| 123 | Misc › Lighting | No Leafs<br><sub>`w_noleafs`</sub> | Toggles **No Leafs** (`w_noleafs`). | gameplay — remove foliage |
| 124 | Misc › Lighting | Extreme Potato Mode<br><sub>`ov_potato`</sub> | Toggles **Extreme Potato Mode** (`ov_potato`). | gameplay — extreme potato mode |
| 125 | Visuals › Objects | Show Extractions<br><sub>`w_extractions`</sub> | Toggles **Show Extractions** (`w_extractions`). | gameplay — show extractions, show cars |
| 126 | Visuals › Objects | Show Cars<br><sub>`w_caresp`</sub> | Toggles **Show Cars** (`w_caresp`). | gameplay — show extractions, show cars |
| 127 | Misc › Camera/Effects | FOV Override<br><sub>`ov_fov`</sub> | Toggles **FOV Override** (`ov_fov`). | gameplay — fov override, fov value |
| 128 | Misc › Camera/Effects | FOV Size<br><sub>`ov_fovsize`</sub> | Sets the **FOV Size** value (`ov_fovsize`). | gameplay — fov override, fov value |
| 129 | Misc › Camera/Effects | Zoom<br><sub>`ov_zoom`</sub> | Toggles **Zoom** (`ov_zoom`). | gameplay — zoom, zoom value |
| 130 | Misc › Camera/Effects | Zoom Size<br><sub>`ov_zoomsize`</sub> | Sets the **Zoom Size** value (`ov_zoomsize`). | gameplay — zoom, zoom value |
| 131 | Misc › Camera/Effects | No Screen Effects<br><sub>`ov_noscreenfx`</sub> | Toggles **No Screen Effects** (`ov_noscreenfx`). | gameplay — screen effect removal, removals |
| 132 | Misc › Camera/Effects | Remove Muzzle Flash<br><sub>`ov_nomuzzle`</sub> | Toggles **Remove Muzzle Flash** (`ov_nomuzzle`). | gameplay — remove muzzle flash |
| 133 | Misc › Camera/Effects | Hit/Kill Effect<br><sub>`killeffect`</sub> | Toggles **Hit/Kill Effect** (`killeffect`). | gameplay — hit and kill effect, sparkle amount |
| 134 | Misc › Camera/Effects | Hit Effect Stars<br><sub>`killeffect_amount`</sub> | Sets the **Hit Effect Stars** value (`killeffect_amount`). | gameplay — hit and kill effect, sparkle amount |
| 135 | Misc › Hit Logs | Hit Logs<br><sub>`hl_on`</sub> | Toggles **Hit Logs** (`hl_on`). | gameplay — hit logs |
| 136 | Misc › Hit Logs | Font<br><sub>`hl_font`</sub> | Chooses the **Font** option (`hl_font`). | gameplay — hit logs |
| 137 | Misc › Hit Logs | Text Size<br><sub>`hl_size`</sub> | Sets the **Text Size** value (`hl_size`). | gameplay — hit logs |
| 138 | Misc › Hit Logs | Y Position<br><sub>`hl_y`</sub> | Sets the **Y Position** value (`hl_y`). | gameplay — hit logs |
| 139 | Misc › Viewmodel | X Offset<br><sub>`vm_x`</sub> | Sets the **X Offset** value (`vm_x`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 140 | Misc › Viewmodel | Y Offset<br><sub>`vm_y`</sub> | Sets the **Y Offset** value (`vm_y`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 141 | Misc › Viewmodel | Z Offset<br><sub>`vm_z`</sub> | Sets the **Z Offset** value (`vm_z`). | gameplay — viewmodel offset, offset x, offset y, offset z |
| 142 | Visuals › Chams | Arm Chams<br><sub>`vm_armchams`</sub> | Toggles **Arm Chams** (`vm_armchams`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 143 | Visuals › Chams | Arm Material<br><sub>`vm_armmat`</sub> | Chooses the **Arm Material** option (`vm_armmat`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 144 | Visuals › Chams | Gun Chams<br><sub>`vm_gunchams`</sub> | Toggles **Gun Chams** (`vm_gunchams`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 145 | Visuals › Chams | Gun Material<br><sub>`vm_gunmat`</sub> | Chooses the **Gun Material** option (`vm_gunmat`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 146 | Visuals › Chams | Unlock All Skins<br><sub>`vm_unlockskins`</sub> | Toggles **Unlock All Skins** (`vm_unlockskins`). | gameplay — unlock all skins |
| 147 | Misc › Freecam | Freecam<br><sub>`fc_on`</sub> | Toggles **Freecam** (`fc_on`). | gameplay — freecam, freecam speed |
| 148 | Misc › Freecam | Speed<br><sub>`fc_speed`</sub> | Sets the **Speed** value (`fc_speed`). | gameplay — freecam, freecam speed |
| 149 | Misc › Character | Speedhack<br><sub>`mv_speed`</sub> | Toggles **Speedhack** (`mv_speed`). | gameplay — speed hack, speed |
| 150 | Misc › Character | Speed<br><sub>`mv_speedval`</sub> | Sets the **Speed** value (`mv_speedval`). | gameplay — speed hack, speed |
| 151 | Misc › Character | Third Person<br><sub>`mv_thirdperson`</sub> | Toggles **Third Person** (`mv_thirdperson`). | gameplay — third person, third person distance |
| 152 | Misc › Character | 3P Distance<br><sub>`mv_tpdist`</sub> | Sets the **3P Distance** value (`mv_tpdist`). | gameplay — third person, third person distance |
| 153 | Misc › Character | No Fall Damage<br><sub>`mv_nofall`</sub> | Toggles **No Fall Damage** (`mv_nofall`). | gameplay — no fall damage |
| 154 | Misc › Character | Run On Water<br><sub>`mv_water`</sub> | Toggles **Run On Water** (`mv_water`). | gameplay — walk on water |
| 155 | Misc › Character | Remove Mines<br><sub>`mv_removemines`</sub> | Toggles **Remove Mines** (`mv_removemines`). | gameplay — remove mines |
| 156 | Misc › Fly Hack | Fly Hack<br><sub>`fly_on`</sub> | Toggles **Fly Hack** (`fly_on`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 157 | Misc › Fly Hack | Speed<br><sub>`fly_speed`</sub> | Sets the **Speed** value (`fly_speed`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 158 | Misc › Fly Hack | Y Speed<br><sub>`fly_yspeed`</sub> | Sets the **Y Speed** value (`fly_yspeed`). | gameplay — fly hack, fly speed, fly vertical speed, fly multiplier |
| 159 | Misc › Custom Sounds | Custom Hit Sound<br><sub>`snd_hs_on`</sub> | Toggles **Custom Hit Sound** (`snd_hs_on`). | gameplay — hit sound, hit sound volume |
| 160 | Misc › Custom Sounds | Hit Sound<br><sub>`snd_hs_pick`</sub> | Chooses the **Hit Sound** option (`snd_hs_pick`). | gameplay — hit sound, hit sound volume |
| 161 | Misc › Custom Sounds | Hit Volume<br><sub>`snd_hs_vol`</sub> | Sets the **Hit Volume** value (`snd_hs_vol`). | gameplay — hit sound, hit sound volume |
| 162 | Misc › Custom Sounds | Test Hit Sound<br><sub>`snd_hs_test`</sub> | Runs the **Test Hit Sound** action. | gameplay — hit sound, hit sound volume |
| 163 | Misc › Custom Sounds | Custom Gun Sound<br><sub>`snd_gs_on`</sub> | Toggles **Custom Gun Sound** (`snd_gs_on`). | gameplay — hit sound, hit sound volume |
| 164 | Misc › Custom Sounds | Gun Sound<br><sub>`snd_gs_pick`</sub> | Chooses the **Gun Sound** option (`snd_gs_pick`). | gameplay — hit sound, hit sound volume |
| 165 | Misc › Custom Sounds | Gun Volume<br><sub>`snd_gs_vol`</sub> | Sets the **Gun Volume** value (`snd_gs_vol`). | gameplay — hit sound, hit sound volume |
| 166 | Misc › Custom Sounds | Test Gun Sound<br><sub>`snd_gs_test`</sub> | Runs the **Test Gun Sound** action. | gameplay — hit sound, hit sound volume |
| 167 | Misc › Detection | Mod Detector<br><sub>`det_mod`</sub> | Toggles **Mod Detector** (`det_mod`). | gameplay — mod detector, cheater detector |
| 168 | Misc › Detection | Cheater Detector<br><sub>`det_cheat`</sub> | Toggles **Cheater Detector** (`det_cheat`). | gameplay — mod detector, cheater detector |
| 169 | Settings › Settings | Menu Keybind<br><sub>`MenuKeybind`</sub> | Labels **Menu Keybind** (`MenuKeybind`). | Combat › keybinds › **toggle menu** keybind (`ovx_bind_menu`, default `Insert`) shows or hides the whole window. |
| 170 | Combat › Options | Tracer Pulse<br><sub>`sa_tracer_color2`</sub> | Labels **Tracer Pulse** (`sa_tracer_color2`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 171 | Visuals › Options | Health Top<br><sub>`esp_htop`</sub> | Labels **Health Top** (`esp_htop`). | gameplay — health bar, bar thickness, health colour |
| 172 | Visuals › Options | Health Bottom<br><sub>`esp_hbottom`</sub> | Labels **Health Bottom** (`esp_hbottom`). | gameplay — health bar, bar thickness, health colour |
| 173 | Misc › Hit Logs | Invalid Color<br><sub>`hl_invcol`</sub> | Labels **Invalid Color** (`hl_invcol`). | gameplay — hit logs |
| 174 | Combat › Silent Aim | sa_fov_color<br><sub>`sa_fov_color`</sub> | Picks the colour of **sa_fov_color** (`sa_fov_color`). | gameplay — fov check, fov radius |
| 175 | Combat › Options | sa_tracer_color<br><sub>`sa_tracer_color`</sub> | Picks the colour of **sa_tracer_color** (`sa_tracer_color`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 176 | Combat › Options | sa_tracer_color2<br><sub>`sa_tracer_color2`</sub> | Picks the colour of **sa_tracer_color2** (`sa_tracer_color2`). | gameplay — bullet tracer, tracer style, tracer thickness, tracer lifetime, tracer colour, tracer colour 2 |
| 177 | Combat › Options | vis_server_color<br><sub>`vis_server_color`</sub> | Picks the colour of **vis_server_color** (`vis_server_color`). | gameplay — server position, ghost glow, ghost transparency |
| 178 | Visuals › Player ESP | esp_boxcol<br><sub>`esp_boxcol`</sub> | Picks the colour of **esp_boxcol** (`esp_boxcol`). | gameplay — box, box outline, box fill, box colour |
| 179 | Visuals › Player ESP | esp_boxfillcol<br><sub>`esp_boxfillcol`</sub> | Picks the colour of **esp_boxfillcol** (`esp_boxfillcol`). | gameplay — box, box outline, box fill, box colour |
| 180 | Visuals › Player ESP | esp_namecol<br><sub>`esp_namecol`</sub> | Picks the colour of **esp_namecol** (`esp_namecol`). | gameplay — name, name colour |
| 181 | Visuals › Player ESP | esp_distcol<br><sub>`esp_distcol`</sub> | Picks the colour of **esp_distcol** (`esp_distcol`). | gameplay — distance |
| 182 | Visuals › Player ESP | esp_dist_outcol<br><sub>`esp_dist_outcol`</sub> | Picks the colour of **esp_dist_outcol** (`esp_dist_outcol`). | gameplay — distance |
| 183 | Visuals › Player ESP | esp_wpcol<br><sub>`esp_wpcol`</sub> | Picks the colour of **esp_wpcol** (`esp_wpcol`). | gameplay — weapon |
| 184 | Visuals › Player ESP | esp_skelcol<br><sub>`esp_skelcol`</sub> | Picks the colour of **esp_skelcol** (`esp_skelcol`). | gameplay — skeleton |
| 185 | Visuals › Player ESP | esp_chamscol<br><sub>`esp_chamscol`</sub> | Picks the colour of **esp_chamscol** (`esp_chamscol`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 186 | Visuals › Player ESP | esp_chamsoutcol<br><sub>`esp_chamsoutcol`</sub> | Picks the colour of **esp_chamsoutcol** (`esp_chamsoutcol`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 187 | Visuals › Player ESP | esp_chams_occ_col<br><sub>`esp_chams_occ_col`</sub> | Picks the colour of **esp_chams_occ_col** (`esp_chams_occ_col`). | gameplay — chams, chams style, chams colour, chams intensity, chams saturation |
| 188 | Visuals › Options | esp_htop<br><sub>`esp_htop`</sub> | Picks the colour of **esp_htop** (`esp_htop`). | gameplay — health bar, bar thickness, health colour |
| 189 | Visuals › Options | esp_hbottom<br><sub>`esp_hbottom`</sub> | Picks the colour of **esp_hbottom** (`esp_hbottom`). | gameplay — health bar, bar thickness, health colour |
| 190 | Visuals › Corpse ESP | cesp_col<br><sub>`cesp_col`</sub> | Picks the colour of **cesp_col** (`cesp_col`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 191 | Visuals › Corpse ESP | cesp_outcol<br><sub>`cesp_outcol`</sub> | Picks the colour of **cesp_outcol** (`cesp_outcol`). | gameplay — corpse esp, corpse name, corpse distance, corpse outline, corpse colour, corpse outline colour, local corpse, local corpse colour |
| 192 | Misc › Crosshair | ch_col<br><sub>`ch_col`</sub> | Picks the colour of **ch_col** (`ch_col`). | gameplay — crosshair, crosshair style, crosshair size, crosshair thickness, crosshair colour |
| 193 | Misc › Item Finder | inv_finder_col<br><sub>`inv_finder_col`</sub> | Picks the colour of **inv_finder_col** (`inv_finder_col`). | gameplay — item finder, item finder glow |
| 194 | Misc › Lighting | w_ambcol1<br><sub>`w_ambcol1`</sub> | Picks the colour of **w_ambcol1** (`w_ambcol1`). | gameplay — ambient, ambient colour |
| 195 | Misc › Hit Logs | hl_valcol<br><sub>`hl_valcol`</sub> | Picks the colour of **hl_valcol** (`hl_valcol`). | gameplay — hit logs |
| 196 | Misc › Hit Logs | hl_invcol<br><sub>`hl_invcol`</sub> | Picks the colour of **hl_invcol** (`hl_invcol`). | gameplay — hit logs |
| 197 | Visuals › Chams | vm_armcol<br><sub>`vm_armcol`</sub> | Picks the colour of **vm_armcol** (`vm_armcol`). | gameplay — viewmodel override, weapon colour, highlight weapon |
| 198 | Visuals › Chams | vm_guncol<br><sub>`vm_guncol`</sub> | Picks the colour of **vm_guncol** (`vm_guncol`). | gameplay — viewmodel override, weapon colour, highlight weapon |

## Totals

* Controls compared: **947**
* With an OverTonight equivalent: **851**
* Without one (`- No Comparison`): **96**

## Shortlist of gaps (every `- No Comparison` row, grouped)

Every row above that still says `- No Comparison` is one of two things: a canonical feature that exists in the taxonomy but is **not implemented** in OverTonight yet, or an interface control that is **menu chrome** rather than gameplay. The gameplay layer covers 128 of the 128 canonical features; the rest are listed here so the next round can be chosen from real gaps.

### Interface controls with no gameplay equivalent

These are menu chrome, not gameplay, so the gameplay layer does not answer them.

**backtrack.tech v1.7c (project_delta)**

* **Settings** — `Contrast`, `Low`, `High`, `Inline`, `Outline`, `Text Color`, `Text Outline Color`, `Glow`, `Tweening Style`, `Tweening Direction`, `Tweening Time`, `Custom Watermark Text`, `Custom Watermark`, `config_name_text_box`, `Clear Output`, `Override Keybind`, `(unnamed control)`, `Override Value`, `Copy`, `Paste`
* **Settings › Accessibility** — `(unnamed control)`, `Aero Snap`, `Click Sound Style`, `Click Sound Volume`
* **Settings › Other** — `Animation Frequency`, `Animation Speed`, `Blur Size`, `FPS Cap`, `Copy JobId`, `Copy PlaceId`, `Copy Join Script`, `Rejoin Server`
* **Players › ESP** — `(unnamed control)`
* **Combat** — `Force Hit`, `Target Friendlies`, `Prioritize Enemies`, `Target Players`, `Target AI`, `Target MI24V`, `Silent Aim`, `Aim Assist`, `Auto Shoot`, `Wall Check`, `Dead Check`, `Distance Check`, `Use FOV`, `Inventory Viewer`, `Double Tap`, `Server Desync Resolver`, `Stream Async`, `Sit on Resolve`, `Underground Resolver`, `Sky Peek`, `TP Peek`
* **Players** — `Other ESP`
* **Misc** — `Flyhack`, `Long Jump`, `Speedhack`, `Jumphack`, `Gravity`, `Bunnyhop`, `Remove Fall Damage`, `Jesus`, `No Drown`, `No Water Physics`, `Multi Use`, `Pickup Aura`, `Trash Talk`, `Position Spoofer`, `Spin Roll`, `Spin Pitch`, `Spin Yaw`, `Rotation Spoofer`, `Animation`, `Custom Pitch`
* **Visuals** — `Third Person`
**Pin.Reta development build**

* **KEYBINDS › key picker** — `resolve desync`, `lift enemy hitboxes`, `trigger bot`, `zoom bind`, `force render`, `third person`, `flyhack`, `fake lag desync`, `tp kill bind`, `bunny hop bind`, `freecam`
**Tomboy Hook**

* **Settings › Settings** — `Moderator List`
* **Settings › Configs** — `Refresh`

## Regenerating this file

```sh
python3 tools/extract_uploaded.py backtrack <backtrack_v1.7c.txt> > /tmp/bt.json
python3 tools/lucky_comparison.py \
    --backtrack <backtrack_v1.7c.txt> \
    --pin-reta <pin.reta.txt> \
    --tomboy <tomboy_hook_2.txt> \
    --out docs/lucky-comparison.md
```
