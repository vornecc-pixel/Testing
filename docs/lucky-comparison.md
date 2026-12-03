# Lucky artifacts vs OverTonight — feature by feature

Every user facing control of the three uploaded Lucky artifacts is listed here, one row per control. The OverTonight column names the control that already exists in this repository, or it contains exactly `- No Comparison` when OverTonight has no equivalent.

Sources: the three files uploaded for this task, parsed with `tools/extract_uploaded.py`; the OverTonight side comes from `src/overtonight.lua` and the `src/ovx` modules.

## What OverTonight already ships

| OverTonight tab | Section | Control | Flag |
| --- | --- | --- | --- |
| config | theming | theme_accent | theme_accent |
| config | theming | ui scale | ovx_ui_scale |
| config | theming | reduced motion | ovx_reduced_motion |
| config | theming | compact layout | ovx_compact |
| config | interface | sidebar navigation | ovx_sidebar |
| config | interface | compact sidebar | ovx_sidebar_compact |
| config | interface | player list | ovx_player_list |
| config | interface | floating keybind list | ovx_keybind_list |
| config | interface | performance hud | ovx_hud |
| config | interface | custom cursor | ovx_cursor |
| config | interface | tooltip delay | ovx_tooltip_delay |
| config | interface | notification time | ovx_notification_duration |
| config | interface | notification sounds | ovx_notification_sound |
| config | interface | mouse button 4 | ovx_side_button_4 |
| config | interface | mouse button 5 | ovx_side_button_5 |
| config | quick actions | command palette | — |
| config | quick actions | search settings | — |
| config | quick actions | undo | — |
| config | quick actions | redo | — |
| config | quick actions | restore defaults | — |
| config | quick actions | unload everything | — |
| config | quick actions | save profile | — |
| config | quick actions | load profile | — |
| config | profiles | profile name | ovx_profile_name |
| config | profiles | create / save | — |
| config | profiles | rename current | — |
| config | profiles | delete current | — |
| config | profiles | autosave | ovx_autosave |
| config | keybinds | open keybind editor | — |
| combat | keybinds | toggle menu | ovx_bind_menu |
| combat | keybinds | command palette | ovx_bind_palette |
| combat | keybinds | search settings | ovx_bind_search |
| combat | keybinds | sidebar | ovx_bind_sidebar |
| visuals | tips | show tooltips | ovx_tooltips |
| visuals | tips | show notifications | ovx_notifications |
| misc | tools | character preview | — |
| misc | tools | toggle status bar | — |
| misc | tools | hide the menu | — |
| misc | about | copy the discord invite | — |
| misc | about | unload everything | — |

## backtrack.tech v1.7c (project_delta)

554 controls, 29 of them have an OverTonight equivalent.

| # | Lucky location | Lucky feature | Lucky behaviour | OverTonight equivalent |
| --: | --- | --- | --- | --- |
| 1 | Settings | Menu Accent<br><sub>`accent`</sub> | Labels **Menu Accent** (`accent`). | Config › theming › **menu accent** colourpicker (`theme_accent`) applies one accent colour to the window, glows and highlights. |
| 2 | Settings | Menu Accent<br><sub>`accent`</sub> | Picks the colour of **Menu Accent** (`accent`). | Config › theming › **menu accent** colourpicker (`theme_accent`) applies one accent colour to the window, glows and highlights. |
| 3 | Settings | Contrast<br><sub>`low_contrast`</sub> | Labels **Contrast** (`low_contrast`). | - No Comparison |
| 4 | Settings | Low<br><sub>`low_contrast`</sub> | Picks the colour of **Low** (`low_contrast`). | - No Comparison |
| 5 | Settings | High<br><sub>`high_contrast`</sub> | Picks the colour of **High** (`high_contrast`). | - No Comparison |
| 6 | Settings | Inline | Labels **Inline**. | - No Comparison |
| 7 | Settings | Inline | Picks the colour of **Inline**. | - No Comparison |
| 8 | Settings | Outline | Labels **Outline**. | - No Comparison |
| 9 | Settings | Outline | Picks the colour of **Outline**. | - No Comparison |
| 10 | Settings | Text Color | Labels **Text Color**. | - No Comparison |
| 11 | Settings | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 12 | Settings | Text Outline Color | Picks the colour of **Text Outline Color**. | - No Comparison |
| 13 | Settings | Glow | Labels **Glow**. | - No Comparison |
| 14 | Settings | Glow | Picks the colour of **Glow**. | - No Comparison |
| 15 | Settings | Tweening Style<br><sub>`tweening_style`</sub> | Chooses the **Tweening Style** option (`tweening_style`). | - No Comparison |
| 16 | Settings | Tweening Direction<br><sub>`tweening_direction`</sub> | Chooses the **Tweening Direction** option (`tweening_direction`). | - No Comparison |
| 17 | Settings | Tweening Time<br><sub>`tweening_time`</sub> | Sets the **Tweening Time** value (`tweening_time`). | - No Comparison |
| 18 | Settings | Pointer Design<br><sub>`pointer_design`</sub> | Toggles **Pointer Design** (`pointer_design`). | Config › interface › **custom cursor** toggle swaps the system cursor for the OVX accent dot; the design itself is fixed instead of being pickable. |
| 19 | Settings › Accessibility | UI Bind | Labels **UI Bind**. | Config › interface › **floating keybind list** toggle (`ovx_keybind_list`) shows the floating keybind list. |
| 20 | Settings › Accessibility | (unnamed control) | Binds a key to **(unnamed)**. | - No Comparison |
| 21 | Settings › Accessibility | Keybind List<br><sub>`keybind_list`</sub> | Toggles **Keybind List** (`keybind_list`). | Config › interface › **floating keybind list** toggle (`ovx_keybind_list`) shows the floating keybind list. |
| 22 | Settings › Accessibility | Watermark<br><sub>`watermark`</sub> | Toggles **Watermark** (`watermark`). | Misc › tools › **toggle status bar** button shows or hides the 342×40 status chip (`src/ovx/statusbar.lua`). |
| 23 | Settings › Watermark Options | Watermark Elements<br><sub>`watermark_elements`</sub> | Chooses the **Watermark Elements** option (`watermark_elements`). | Partial: The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`). The element set is fixed, there is no picker to choose it. |
| 24 | Settings | Custom Watermark Text<br><sub>`custom_watermark`</sub> | Labels **Custom Watermark Text** (`custom_watermark`). | - No Comparison |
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
| 40 | Settings | Create<br><sub>`config_name_text_box`</sub> | Takes free text for **Create** (`config_name_text_box`). | Config › profiles › **create / save**, **rename current**, **delete current**, **load profile** and the **autosave** toggle manage named profiles (`src/ovx/configmgr.lua`). |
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
| 59 | Players › ESP | ESP Enabled | Toggles **ESP Enabled**. | - No Comparison |
| 60 | Players › ESP | Render Distance | Sets the **Render Distance** value. | - No Comparison |
| 61 | Players › ESP | (unnamed control) | Binds a key to **(unnamed)**. | - No Comparison |
| 62 | Players › ESP | Bounding Box | Toggles **Bounding Box**. | - No Comparison |
| 63 | Players › ESP | Color | Labels **Color**. | - No Comparison |
| 64 | Players › ESP | Gradient Top | Picks the colour of **Gradient Top**. | - No Comparison |
| 65 | Players › ESP | Gradient Bottom | Picks the colour of **Gradient Bottom**. | - No Comparison |
| 66 | Players › ESP | (unnamed control) | Sets the **(unnamed)** value. | - No Comparison |
| 67 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 68 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 69 | Players › ESP | Glow | Toggles **Glow**. | - No Comparison |
| 70 | Players › ESP | Gradient Top | Picks the colour of **Gradient Top**. | - No Comparison |
| 71 | Players › ESP | Gradient Bottom | Picks the colour of **Gradient Bottom**. | - No Comparison |
| 72 | Players › ESP | Fill | Toggles **Fill**. | - No Comparison |
| 73 | Players › ESP | Gradient Top | Picks the colour of **Gradient Top**. | - No Comparison |
| 74 | Players › ESP | Gradient Bottom | Picks the colour of **Gradient Bottom**. | - No Comparison |
| 75 | Players › ESP | (unnamed control) | Sets the **(unnamed)** value. | - No Comparison |
| 76 | Players › ESP | Health Bar | Toggles **Health Bar**. | - No Comparison |
| 77 | Players › ESP | Color | Labels **Color**. | - No Comparison |
| 78 | Players › ESP | Color 1 | Picks the colour of **Color 1**. | - No Comparison |
| 79 | Players › ESP | Color 2 | Picks the colour of **Color 2**. | - No Comparison |
| 80 | Players › ESP | Color 3 | Picks the colour of **Color 3**. | - No Comparison |
| 81 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 82 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 83 | Players › ESP | Glow | Toggles **Glow**. | - No Comparison |
| 84 | Players › ESP | Color 1 | Picks the colour of **Color 1**. | - No Comparison |
| 85 | Players › ESP | Color 2 | Picks the colour of **Color 2**. | - No Comparison |
| 86 | Players › ESP | Color 3 | Picks the colour of **Color 3**. | - No Comparison |
| 87 | Players › ESP | Background | Toggles **Background**. | - No Comparison |
| 88 | Players › ESP | Color 1 | Picks the colour of **Color 1**. | - No Comparison |
| 89 | Players › ESP | Color 2 | Picks the colour of **Color 2**. | - No Comparison |
| 90 | Players › ESP | Color 3 | Picks the colour of **Color 3**. | - No Comparison |
| 91 | Players › ESP | Health Flag | Toggles **Health Flag**. | - No Comparison |
| 92 | Players › ESP | Damaged Only | Toggles **Damaged Only**. | - No Comparison |
| 93 | Players › ESP | Position | Chooses the **Position** option. | - No Comparison |
| 94 | Players › ESP | Font | Chooses the **Font** option. | - No Comparison |
| 95 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 96 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 97 | Players › ESP | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 98 | Players › ESP | Gradient Layers | Sets the **Gradient Layers** value. | - No Comparison |
| 99 | Players › ESP | Thickness | Sets the **Thickness** value. | - No Comparison |
| 100 | Players › ESP | Animate | Toggles **Animate**. | - No Comparison |
| 101 | Players › ESP | (unnamed control) | Sets the **(unnamed)** value. | - No Comparison |
| 102 | Players › ESP | Easing Style | Chooses the **Easing Style** option. | - No Comparison |
| 103 | Players › ESP | Direction | Chooses the **Direction** option. | - No Comparison |
| 104 | Players › ESP | Name | Toggles **Name**. | - No Comparison |
| 105 | Players › ESP | Font | Chooses the **Font** option. | - No Comparison |
| 106 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 107 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 108 | Players › ESP | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 109 | Players › ESP | Distance | Toggles **Distance**. | - No Comparison |
| 110 | Players › ESP | Font | Chooses the **Font** option. | - No Comparison |
| 111 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 112 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 113 | Players › ESP | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 114 | Players › ESP | Weapon | Toggles **Weapon**. | - No Comparison |
| 115 | Players › ESP | Icon | Toggles **Icon**. | - No Comparison |
| 116 | Players › ESP | Image Color | Picks the colour of **Image Color**. | - No Comparison |
| 117 | Players › ESP | Size | Sets the **Size** value. | - No Comparison |
| 118 | Players › ESP | Sampling | Chooses the **Sampling** option. | - No Comparison |
| 119 | Players › ESP | Font | Chooses the **Font** option. | - No Comparison |
| 120 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 121 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 122 | Players › ESP | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 123 | Players › ESP | KD | Toggles **KD**. | - No Comparison |
| 124 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 125 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 126 | Players › ESP | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 127 | Players › ESP | Invisible | Toggles **Invisible**. | - No Comparison |
| 128 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 129 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 130 | Players › ESP | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 131 | Players › ESP | Desyncing | Toggles **Desyncing**. | - No Comparison |
| 132 | Players › ESP | Threshold | Sets the **Threshold** value. | - No Comparison |
| 133 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 134 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 135 | Players › ESP | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 136 | Players › ESP | Visible | Toggles **Visible**. | - No Comparison |
| 137 | Players › ESP | Render Outline | Toggles **Render Outline**. | - No Comparison |
| 138 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 139 | Players › ESP | Text Color | Picks the colour of **Text Color**. | - No Comparison |
| 140 | Players › ESP | Flag Font | Chooses the **Flag Font** option. | - No Comparison |
| 141 | Players › ESP | Chams | Toggles **Chams**. | - No Comparison |
| 142 | Players › ESP | Cham Color | Picks the colour of **Cham Color**. | - No Comparison |
| 143 | Players › ESP | Glow Chams | Toggles **Glow Chams**. | - No Comparison |
| 144 | Players › ESP | Type | Chooses the **Type** option. | - No Comparison |
| 145 | Players › ESP | Intensity | Sets the **Intensity** value. | - No Comparison |
| 146 | Players › ESP | Cham Color | Picks the colour of **Cham Color**. | - No Comparison |
| 147 | Players › ESP | Highlight Chams | Toggles **Highlight Chams**. | - No Comparison |
| 148 | Players › ESP | Type | Chooses the **Type** option. | - No Comparison |
| 149 | Players › ESP | Fill Color | Picks the colour of **Fill Color**. | - No Comparison |
| 150 | Players › ESP | Outline Color | Picks the colour of **Outline Color**. | - No Comparison |
| 151 | Combat › Aiming | Silent Aim<br><sub>`silent_aim`</sub> | Toggles **Silent Aim** (`silent_aim`). | - No Comparison |
| 152 | Combat › Silent Aim Options | Force Hit<br><sub>`force_hit`</sub> | Toggles **Force Hit** (`force_hit`). | - No Comparison |
| 153 | Combat | Force Hit<br><sub>`force_hit_bind`</sub> | Binds a key to **Force Hit** (`force_hit_bind`). | - No Comparison |
| 154 | Combat | Target Friendlies<br><sub>`target_friends`</sub> | Toggles **Target Friendlies** (`target_friends`). | - No Comparison |
| 155 | Combat | Target Friendlies<br><sub>`target_friends_bind`</sub> | Binds a key to **Target Friendlies** (`target_friends_bind`). | - No Comparison |
| 156 | Combat | Prioritize Enemies<br><sub>`prioritize_enemies`</sub> | Toggles **Prioritize Enemies** (`prioritize_enemies`). | - No Comparison |
| 157 | Combat | Prioritize Enemies<br><sub>`prioritize_enemies_bind`</sub> | Binds a key to **Prioritize Enemies** (`prioritize_enemies_bind`). | - No Comparison |
| 158 | Combat | Target Sorting Type<br><sub>`target_sorting`</sub> | Chooses the **Target Sorting Type** option (`target_sorting`). | - No Comparison |
| 159 | Combat | Target Players<br><sub>`target_players`</sub> | Toggles **Target Players** (`target_players`). | - No Comparison |
| 160 | Combat | Target Players<br><sub>`target_players_bind`</sub> | Binds a key to **Target Players** (`target_players_bind`). | - No Comparison |
| 161 | Combat | Target AI<br><sub>`target_ai`</sub> | Toggles **Target AI** (`target_ai`). | - No Comparison |
| 162 | Combat | Target AI<br><sub>`target_ai_bind`</sub> | Binds a key to **Target AI** (`target_ai_bind`). | - No Comparison |
| 163 | Combat | Target MI24V Helicopter<br><sub>`target_heli`</sub> | Toggles **Target MI24V Helicopter** (`target_heli`). | - No Comparison |
| 164 | Combat | Target MI24V<br><sub>`target_heli_bind`</sub> | Binds a key to **Target MI24V** (`target_heli_bind`). | - No Comparison |
| 165 | Combat | Silent Aim<br><sub>`silent_aim_bind`</sub> | Binds a key to **Silent Aim** (`silent_aim_bind`). | - No Comparison |
| 166 | Combat › Aiming | Aim Assist<br><sub>`aim_assist`</sub> | Toggles **Aim Assist** (`aim_assist`). | - No Comparison |
| 167 | Combat › Aim Assist Options | Method<br><sub>`aim_assist_method`</sub> | Chooses the **Method** option (`aim_assist_method`). | - No Comparison |
| 168 | Combat | Smoothing | Sets the **Smoothing** value. | - No Comparison |
| 169 | Combat | Aim Assist<br><sub>`aim_assist_bind`</sub> | Binds a key to **Aim Assist** (`aim_assist_bind`). | - No Comparison |
| 170 | Combat › Aiming | Auto Shoot<br><sub>`auto_shoot`</sub> | Toggles **Auto Shoot** (`auto_shoot`). | - No Comparison |
| 171 | Combat › Auto Shoot Options | Delay | Sets the **Delay** value. | - No Comparison |
| 172 | Combat | Scan Rate | Sets the **Scan Rate** value. | - No Comparison |
| 173 | Combat | Auto Shoot<br><sub>`auto_shoot_bind`</sub> | Binds a key to **Auto Shoot** (`auto_shoot_bind`). | - No Comparison |
| 174 | Combat › Aiming | Wall Check<br><sub>`wall_check`</sub> | Toggles **Wall Check** (`wall_check`). | - No Comparison |
| 175 | Combat | Wall Check<br><sub>`wall_check_bind`</sub> | Binds a key to **Wall Check** (`wall_check_bind`). | - No Comparison |
| 176 | Combat › Aiming | Dead Check<br><sub>`dead_check`</sub> | Toggles **Dead Check** (`dead_check`). | - No Comparison |
| 177 | Combat | Dead Check<br><sub>`dead_check_bind`</sub> | Binds a key to **Dead Check** (`dead_check_bind`). | - No Comparison |
| 178 | Combat › Aiming | Distance Check<br><sub>`distance_check`</sub> | Toggles **Distance Check** (`distance_check`). | - No Comparison |
| 179 | Combat › Distance Check Options | Maximum Distance | Sets the **Maximum Distance** value. | - No Comparison |
| 180 | Combat | Distance Check<br><sub>`distance_check_bind`</sub> | Binds a key to **Distance Check** (`distance_check_bind`). | - No Comparison |
| 181 | Combat › Aiming | Use FOV<br><sub>`use_fov`</sub> | Toggles **Use FOV** (`use_fov`). | - No Comparison |
| 182 | Combat | Use FOV<br><sub>`use_fov_bind`</sub> | Binds a key to **Use FOV** (`use_fov_bind`). | - No Comparison |
| 183 | Combat › Aiming | FOV Radius | Sets the **FOV Radius** value. | - No Comparison |
| 184 | Combat › Aiming | Hitchance | Sets the **Hitchance** value. | - No Comparison |
| 185 | Combat › Aiming | Hitboxes<br><sub>`hitboxes`</sub> | Chooses the **Hitboxes** option (`hitboxes`). | - No Comparison |
| 186 | Combat › Visualization | Target Indicator<br><sub>`target_indicator`</sub> | Toggles **Target Indicator** (`target_indicator`). | - No Comparison |
| 187 | Combat › Indicator Options | Delay | Sets the **Delay** value. | - No Comparison |
| 188 | Combat | Animate<br><sub>`animate_indicator`</sub> | Toggles **Animate** (`animate_indicator`). | - No Comparison |
| 189 | Combat | indicator_time<br><sub>`indicator_time`</sub> | Sets the **indicator_time** value (`indicator_time`). | - No Comparison |
| 190 | Combat | Easing Style<br><sub>`indicator_style`</sub> | Chooses the **Easing Style** option (`indicator_style`). | - No Comparison |
| 191 | Combat | Direction<br><sub>`indicator_direction`</sub> | Chooses the **Direction** option (`indicator_direction`). | - No Comparison |
| 192 | Combat | High<br><sub>`indicator_high`</sub> | Picks the colour of **High** (`indicator_high`). | - No Comparison |
| 193 | Combat | Low<br><sub>`indicator_low`</sub> | Picks the colour of **Low** (`indicator_low`). | - No Comparison |
| 194 | Combat › Visualization | Inventory Viewer<br><sub>`inventory_viewer`</sub> | Toggles **Inventory Viewer** (`inventory_viewer`). | - No Comparison |
| 195 | Combat › Inventory Viewer Options | Colors<br><sub>`section_title_color`</sub> | Labels **Colors** (`section_title_color`). | - No Comparison |
| 196 | Combat › Inventory Viewer Options | Section Title Color<br><sub>`section_title_color`</sub> | Picks the colour of **Section Title Color** (`section_title_color`). | - No Comparison |
| 197 | Combat | Attachment Color<br><sub>`attachment_color`</sub> | Picks the colour of **Attachment Color** (`attachment_color`). | - No Comparison |
| 198 | Combat | Stack Color<br><sub>`stack_color`</sub> | Picks the colour of **Stack Color** (`stack_color`). | - No Comparison |
| 199 | Combat | Item Name Color<br><sub>`item_name_color`</sub> | Picks the colour of **Item Name Color** (`item_name_color`). | - No Comparison |
| 200 | Combat | Amount Color<br><sub>`amount_color`</sub> | Picks the colour of **Amount Color** (`amount_color`). | - No Comparison |
| 201 | Combat | Inventory Sections<br><sub>`inventory_viewer_sections`</sub> | Chooses the **Inventory Sections** option (`inventory_viewer_sections`). | - No Comparison |
| 202 | Combat | Delay | Sets the **Delay** value. | - No Comparison |
| 203 | Combat | Inventory Viewer<br><sub>`inventory_viewer_bind`</sub> | Binds a key to **Inventory Viewer** (`inventory_viewer_bind`). | - No Comparison |
| 204 | Combat › Visualization | Enable FOV<br><sub>`fov_enabled`</sub> | Toggles **Enable FOV** (`fov_enabled`). | - No Comparison |
| 205 | Combat › FOV Options | Thickness | Sets the **Thickness** value. | - No Comparison |
| 206 | Combat | Outline<br><sub>`fov_outline`</sub> | Toggles **Outline** (`fov_outline`). | - No Comparison |
| 207 | Combat | Outline Color<br><sub>`fov_outline_color`</sub> | Picks the colour of **Outline Color** (`fov_outline_color`). | - No Comparison |
| 208 | Combat | FOV Fill<br><sub>`fov_fill`</sub> | Toggles **FOV Fill** (`fov_fill`). | - No Comparison |
| 209 | Combat | Gradient Color Left<br><sub>`fov_fill_gradient_left`</sub> | Picks the colour of **Gradient Color Left** (`fov_fill_gradient_left`). | - No Comparison |
| 210 | Combat | Gradient Color Right<br><sub>`fov_fill_gradient_right`</sub> | Picks the colour of **Gradient Color Right** (`fov_fill_gradient_right`). | - No Comparison |
| 211 | Combat | Glow<br><sub>`fov_glow`</sub> | Toggles **Glow** (`fov_glow`). | - No Comparison |
| 212 | Combat | Gradient Color Left<br><sub>`fov_fill_glow_gradient_left`</sub> | Picks the colour of **Gradient Color Left** (`fov_fill_glow_gradient_left`). | - No Comparison |
| 213 | Combat | Gradient Color Right<br><sub>`fov_fill_glow_gradient_right`</sub> | Picks the colour of **Gradient Color Right** (`fov_fill_glow_gradient_right`). | - No Comparison |
| 214 | Combat | Spin<br><sub>`fov_spin`</sub> | Toggles **Spin** (`fov_spin`). | - No Comparison |
| 215 | Combat | (unnamed control) | Sets the **(unnamed)** value. | - No Comparison |
| 216 | Combat | Gradient Color Left<br><sub>`fov_gradient_left`</sub> | Picks the colour of **Gradient Color Left** (`fov_gradient_left`). | - No Comparison |
| 217 | Combat | Gradient Color Right<br><sub>`fov_gradient_right`</sub> | Picks the colour of **Gradient Color Right** (`fov_gradient_right`). | - No Comparison |
| 218 | Combat › Visualization | Enable Snapline<br><sub>`snapline_enabled`</sub> | Toggles **Enable Snapline** (`snapline_enabled`). | - No Comparison |
| 219 | Combat › Snapline Options | Outline<br><sub>`snapline_outline`</sub> | Toggles **Outline** (`snapline_outline`). | - No Comparison |
| 220 | Combat | Outline Color<br><sub>`snapline_outline_color`</sub> | Picks the colour of **Outline Color** (`snapline_outline_color`). | - No Comparison |
| 221 | Combat | Thickness | Sets the **Thickness** value. | - No Comparison |
| 222 | Combat | Gradient Color Mouse<br><sub>`snapline_gradient_mouse`</sub> | Picks the colour of **Gradient Color Mouse** (`snapline_gradient_mouse`). | - No Comparison |
| 223 | Combat | Gradient Color Target<br><sub>`snapline_gradient_target`</sub> | Picks the colour of **Gradient Color Target** (`snapline_gradient_target`). | - No Comparison |
| 224 | Combat › Visualization | Override Headshot Hitsound<br><sub>`enable_head_hitsound`</sub> | Toggles **Override Headshot Hitsound** (`enable_head_hitsound`). | - No Comparison |
| 225 | Combat › Hitsound Options | Sound<br><sub>`head_hitsound_type`</sub> | Chooses the **Sound** option (`head_hitsound_type`). | - No Comparison |
| 226 | Combat | Volume | Sets the **Volume** value. | - No Comparison |
| 227 | Combat | Pitch | Sets the **Pitch** value. | - No Comparison |
| 228 | Combat › Visualization | Override Body Hitsound<br><sub>`enable_body_hitsound`</sub> | Toggles **Override Body Hitsound** (`enable_body_hitsound`). | - No Comparison |
| 229 | Combat › Hitsound Options | Sound<br><sub>`body_hitsound_type`</sub> | Chooses the **Sound** option (`body_hitsound_type`). | - No Comparison |
| 230 | Combat | Volume | Sets the **Volume** value. | - No Comparison |
| 231 | Combat | Pitch | Sets the **Pitch** value. | - No Comparison |
| 232 | Combat › Visualization | Override Killsound<br><sub>`enable_kill_sound`</sub> | Toggles **Override Killsound** (`enable_kill_sound`). | - No Comparison |
| 233 | Combat › Killsound Options | Sound<br><sub>`killsound_type`</sub> | Chooses the **Sound** option (`killsound_type`). | - No Comparison |
| 234 | Combat | Volume | Sets the **Volume** value. | - No Comparison |
| 235 | Combat | Pitch | Sets the **Pitch** value. | - No Comparison |
| 236 | Combat › Visualization | Override Shoot Sound<br><sub>`enable_custom_shoot_sound`</sub> | Toggles **Override Shoot Sound** (`enable_custom_shoot_sound`). | - No Comparison |
| 237 | Combat › Shoot Sound Options | Type<br><sub>`shoot_sound_type`</sub> | Chooses the **Type** option (`shoot_sound_type`). | - No Comparison |
| 238 | Combat | Volume | Sets the **Volume** value. | - No Comparison |
| 239 | Combat | Pitch | Sets the **Pitch** value. | - No Comparison |
| 240 | Combat › Visualization | Bullet Tracers<br><sub>`enable_bullet_tracers`</sub> | Toggles **Bullet Tracers** (`enable_bullet_tracers`). | - No Comparison |
| 241 | Combat › Bullet Tracer Options | Texture<br><sub>`bullet_tracer_texture`</sub> | Chooses the **Texture** option (`bullet_tracer_texture`). | - No Comparison |
| 242 | Combat | Texture Speed | Sets the **Texture Speed** value. | - No Comparison |
| 243 | Combat | Randomize Curve<br><sub>`randomize_curve`</sub> | Toggles **Randomize Curve** (`randomize_curve`). | - No Comparison |
| 244 | Combat | Curve Close | Sets the **Curve Close** value. | - No Comparison |
| 245 | Combat | Curve Far | Sets the **Curve Far** value. | - No Comparison |
| 246 | Combat | Curve Segments | Sets the **Curve Segments** value. | - No Comparison |
| 247 | Combat | Width | Sets the **Width** value. | - No Comparison |
| 248 | Combat | Lifetime | Sets the **Lifetime** value. | - No Comparison |
| 249 | Combat | Color 1<br><sub>`bullet_tracer_color_1`</sub> | Picks the colour of **Color 1** (`bullet_tracer_color_1`). | - No Comparison |
| 250 | Combat | Color 2<br><sub>`bullet_tracer_color_2`</sub> | Picks the colour of **Color 2** (`bullet_tracer_color_2`). | - No Comparison |
| 251 | Combat › Visualization | Hitmarkers<br><sub>`enable_hitmarkers`</sub> | Toggles **Hitmarkers** (`enable_hitmarkers`). | - No Comparison |
| 252 | Combat › Hitmarker Options | Outline<br><sub>`hitmarker_outline`</sub> | Toggles **Outline** (`hitmarker_outline`). | - No Comparison |
| 253 | Combat | Outline Color<br><sub>`hitmarker_outline_color`</sub> | Picks the colour of **Outline Color** (`hitmarker_outline_color`). | - No Comparison |
| 254 | Combat | Image<br><sub>`hitmarker_image`</sub> | Chooses the **Image** option (`hitmarker_image`). | - No Comparison |
| 255 | Combat | Lifetime | Sets the **Lifetime** value. | - No Comparison |
| 256 | Combat | Instance Color<br><sub>`hitmarker_color`</sub> | Picks the colour of **Instance Color** (`hitmarker_color`). | - No Comparison |
| 257 | Combat › Visualization | Bullet Impacts<br><sub>`enable_bullet_impacts`</sub> | Toggles **Bullet Impacts** (`enable_bullet_impacts`). | - No Comparison |
| 258 | Combat › Bullet Impact Options | Material<br><sub>`bullet_impact_material`</sub> | Chooses the **Material** option (`bullet_impact_material`). | - No Comparison |
| 259 | Combat | Lifetime | Sets the **Lifetime** value. | - No Comparison |
| 260 | Combat | Instance Color<br><sub>`bullet_impact_color`</sub> | Picks the colour of **Instance Color** (`bullet_impact_color`). | - No Comparison |
| 261 | Combat › Visualization | Hit VFX<br><sub>`enable_hit_vfx`</sub> | Toggles **Hit VFX** (`enable_hit_vfx`). | - No Comparison |
| 262 | Combat › Hit VFX Options | Particles<br><sub>`hit_vfx_texture`</sub> | Chooses the **Particles** option (`hit_vfx_texture`). | - No Comparison |
| 263 | Combat | Rate | Sets the **Rate** value. | - No Comparison |
| 264 | Combat | Lifetime | Sets the **Lifetime** value. | - No Comparison |
| 265 | Combat | VFX Color<br><sub>`hit_vfx_color`</sub> | Picks the colour of **VFX Color** (`hit_vfx_color`). | - No Comparison |
| 266 | Combat › Weapon Modifications | Instant Aim<br><sub>`instant_aim`</sub> | Toggles **Instant Aim** (`instant_aim`). | - No Comparison |
| 267 | Combat › Weapon Modifications | Instant Bullet<br><sub>`instant_bullet`</sub> | Toggles **Instant Bullet** (`instant_bullet`). | - No Comparison |
| 268 | Combat › Weapon Modifications | Instant Equip<br><sub>`instant_equip`</sub> | Toggles **Instant Equip** (`instant_equip`). | - No Comparison |
| 269 | Combat › Weapon Modifications | Instant Lean<br><sub>`instant_lean`</sub> | Toggles **Instant Lean** (`instant_lean`). | - No Comparison |
| 270 | Combat › Weapon Modifications | No Bobbing<br><sub>`no_bobbing`</sub> | Toggles **No Bobbing** (`no_bobbing`). | - No Comparison |
| 271 | Combat › Weapon Modifications | No Recoil<br><sub>`no_recoil`</sub> | Toggles **No Recoil** (`no_recoil`). | - No Comparison |
| 272 | Combat › Weapon Modifications | No Sway<br><sub>`no_sway`</sub> | Toggles **No Sway** (`no_sway`). | - No Comparison |
| 273 | Combat › Weapon Modifications | Remove Muzzle Effects<br><sub>`remove_muzzle_effects`</sub> | Toggles **Remove Muzzle Effects** (`remove_muzzle_effects`). | - No Comparison |
| 274 | Combat › Weapon Modifications | Remove Obstructions<br><sub>`remove_obstructions`</sub> | Toggles **Remove Obstructions** (`remove_obstructions`). | - No Comparison |
| 275 | Combat › Weapon Modifications | Remove Sprinting Animation<br><sub>`remove_sprinting_animation`</sub> | Toggles **Remove Sprinting Animation** (`remove_sprinting_animation`). | - No Comparison |
| 276 | Combat › Weapon Modifications | Remove Spread<br><sub>`remove_spread`</sub> | Toggles **Remove Spread** (`remove_spread`). | - No Comparison |
| 277 | Combat › Weapon Modifications | Unlock Firemodes<br><sub>`unlock_firemodes`</sub> | Toggles **Unlock Firemodes** (`unlock_firemodes`). | - No Comparison |
| 278 | Combat › Weapon Modifications | Double Tap<br><sub>`double_tap`</sub> | Toggles **Double Tap** (`double_tap`). | - No Comparison |
| 279 | Combat | Double Tap<br><sub>`double_tap_bind`</sub> | Binds a key to **Double Tap** (`double_tap_bind`). | - No Comparison |
| 280 | Combat › Weapon Modifications | Rapid Fire<br><sub>`rapid_fire`</sub> | Toggles **Rapid Fire** (`rapid_fire`). | - No Comparison |
| 281 | Combat › Rapid Fire Options | Fire Rate | Sets the **Fire Rate** value. | - No Comparison |
| 282 | Combat › Weapon Modifications | Rapid Knife<br><sub>`rapid_knife`</sub> | Toggles **Rapid Knife** (`rapid_knife`). | - No Comparison |
| 283 | Combat › Rapid Knife Options | Swing Rate | Sets the **Swing Rate** value. | - No Comparison |
| 284 | Combat › Other | Server Desync Resolver<br><sub>`server_desync_resolver`</sub> | Toggles **Server Desync Resolver** (`server_desync_resolver`). | - No Comparison |
| 285 | Combat | Server Desync Resolver<br><sub>`server_desync_resolver_bind`</sub> | Binds a key to **Server Desync Resolver** (`server_desync_resolver_bind`). | - No Comparison |
| 286 | Combat › Other | Stream Sync<br><sub>`stream_sync`</sub> | Toggles **Stream Sync** (`stream_sync`). | - No Comparison |
| 287 | Combat | Stream Async<br><sub>`stream_sync_bind`</sub> | Binds a key to **Stream Async** (`stream_sync_bind`). | - No Comparison |
| 288 | Combat › Other | Sit on Resolve<br><sub>`sit`</sub> | Toggles **Sit on Resolve** (`sit`). | - No Comparison |
| 289 | Combat | Sit on Resolve<br><sub>`sit_bind`</sub> | Binds a key to **Sit on Resolve** (`sit_bind`). | - No Comparison |
| 290 | Combat › Other | Underground Resolver<br><sub>`underground_resolver`</sub> | Toggles **Underground Resolver** (`underground_resolver`). | - No Comparison |
| 291 | Combat › Underground Resolver Options | Depth | Sets the **Depth** value. | - No Comparison |
| 292 | Combat | Timeout | Sets the **Timeout** value. | - No Comparison |
| 293 | Combat | Method<br><sub>`underground_resolver_method`</sub> | Chooses the **Method** option (`underground_resolver_method`). | - No Comparison |
| 294 | Combat | Underground Resolver<br><sub>`underground_resolver_bind`</sub> | Binds a key to **Underground Resolver** (`underground_resolver_bind`). | - No Comparison |
| 295 | Combat › Other | Sky Peek<br><sub>`sky_peek`</sub> | Toggles **Sky Peek** (`sky_peek`). | - No Comparison |
| 296 | Combat › Sky Peek Options | Height | Sets the **Height** value. | - No Comparison |
| 297 | Combat | Timeout | Sets the **Timeout** value. | - No Comparison |
| 298 | Combat | Method<br><sub>`sky_peek_method`</sub> | Chooses the **Method** option (`sky_peek_method`). | - No Comparison |
| 299 | Combat | Sky Peek<br><sub>`sky_peek_bind`</sub> | Binds a key to **Sky Peek** (`sky_peek_bind`). | - No Comparison |
| 300 | Combat › Other | TP Peek<br><sub>`tp_peek`</sub> | Toggles **TP Peek** (`tp_peek`). | - No Comparison |
| 301 | Combat › TP Peek Options | Height | Sets the **Height** value. | - No Comparison |
| 302 | Combat | Timeout | Sets the **Timeout** value. | - No Comparison |
| 303 | Combat | Method<br><sub>`tp_peek_method`</sub> | Chooses the **Method** option (`tp_peek_method`). | - No Comparison |
| 304 | Combat | TP Peek<br><sub>`tp_peek_bind`</sub> | Binds a key to **TP Peek** (`tp_peek_bind`). | - No Comparison |
| 305 | Players | ESP Enabled<br><sub>`other_esp_enabled`</sub> | Toggles **ESP Enabled** (`other_esp_enabled`). | - No Comparison |
| 306 | Players › ESP Options | Render Distance | Sets the **Render Distance** value. | - No Comparison |
| 307 | Players | Other ESP<br><sub>`other_esp_enabled_bind`</sub> | Binds a key to **Other ESP** (`other_esp_enabled_bind`). | - No Comparison |
| 308 | Players | Exits<br><sub>`exit_enabled`</sub> | Toggles **Exits** (`exit_enabled`). | - No Comparison |
| 309 | Players › Exit Options | Render Outline<br><sub>`exit_outline`</sub> | Toggles **Render Outline** (`exit_outline`). | - No Comparison |
| 310 | Players | Outline Color<br><sub>`exit_outline_color`</sub> | Picks the colour of **Outline Color** (`exit_outline_color`). | - No Comparison |
| 311 | Players | Icon<br><sub>`exit_icon`</sub> | Toggles **Icon** (`exit_icon`). | - No Comparison |
| 312 | Players | Image Color<br><sub>`exit_icon_color`</sub> | Picks the colour of **Image Color** (`exit_icon_color`). | - No Comparison |
| 313 | Players | Distance<br><sub>`exit_distance`</sub> | Toggles **Distance** (`exit_distance`). | - No Comparison |
| 314 | Players | Font<br><sub>`exit_font`</sub> | Chooses the **Font** option (`exit_font`). | - No Comparison |
| 315 | Players | Text Color<br><sub>`exit_color`</sub> | Picks the colour of **Text Color** (`exit_color`). | - No Comparison |
| 316 | Players | Vehicles<br><sub>`vehicle_enabled`</sub> | Toggles **Vehicles** (`vehicle_enabled`). | - No Comparison |
| 317 | Players › Vehicle Options | Render Outline<br><sub>`vehicle_outline`</sub> | Toggles **Render Outline** (`vehicle_outline`). | - No Comparison |
| 318 | Players | Outline Color<br><sub>`vehicle_outline_color`</sub> | Picks the colour of **Outline Color** (`vehicle_outline_color`). | - No Comparison |
| 319 | Players | Icon<br><sub>`vehicle_icon`</sub> | Toggles **Icon** (`vehicle_icon`). | - No Comparison |
| 320 | Players | Image Color<br><sub>`vehicle_icon_color`</sub> | Picks the colour of **Image Color** (`vehicle_icon_color`). | - No Comparison |
| 321 | Players | Distance<br><sub>`vehicle_distance`</sub> | Toggles **Distance** (`vehicle_distance`). | - No Comparison |
| 322 | Players | Font<br><sub>`vehicle_font`</sub> | Chooses the **Font** option (`vehicle_font`). | - No Comparison |
| 323 | Players | Text Color<br><sub>`vehicle_color`</sub> | Picks the colour of **Text Color** (`vehicle_color`). | - No Comparison |
| 324 | Players | Corpses<br><sub>`corpse_enabled`</sub> | Toggles **Corpses** (`corpse_enabled`). | - No Comparison |
| 325 | Players › Corpse Options | Render Outline<br><sub>`corpse_outline`</sub> | Toggles **Render Outline** (`corpse_outline`). | - No Comparison |
| 326 | Players | Outline Color<br><sub>`corpse_outline_color`</sub> | Picks the colour of **Outline Color** (`corpse_outline_color`). | - No Comparison |
| 327 | Players | Icon<br><sub>`body_icon`</sub> | Toggles **Icon** (`body_icon`). | - No Comparison |
| 328 | Players | Image Color<br><sub>`body_icon_color`</sub> | Picks the colour of **Image Color** (`body_icon_color`). | - No Comparison |
| 329 | Players | Distance<br><sub>`body_distance`</sub> | Toggles **Distance** (`body_distance`). | - No Comparison |
| 330 | Players | Local Corpse<br><sub>`highlight_local_corpse`</sub> | Toggles **Local Corpse** (`highlight_local_corpse`). | - No Comparison |
| 331 | Players | Text Color<br><sub>`self_corpse_color`</sub> | Picks the colour of **Text Color** (`self_corpse_color`). | - No Comparison |
| 332 | Players | Image Color<br><sub>`self_corpse_icon_color`</sub> | Picks the colour of **Image Color** (`self_corpse_icon_color`). | - No Comparison |
| 333 | Players | Font<br><sub>`corpse_font`</sub> | Chooses the **Font** option (`corpse_font`). | - No Comparison |
| 334 | Players | Text Color<br><sub>`body_color`</sub> | Picks the colour of **Text Color** (`body_color`). | - No Comparison |
| 335 | Players | Dropped Items<br><sub>`item_enabled`</sub> | Toggles **Dropped Items** (`item_enabled`). | - No Comparison |
| 336 | Players › Dropped Item Options | Render Outline<br><sub>`item_outline`</sub> | Toggles **Render Outline** (`item_outline`). | - No Comparison |
| 337 | Players | Outline Color<br><sub>`item_outline_color`</sub> | Picks the colour of **Outline Color** (`item_outline_color`). | - No Comparison |
| 338 | Players | Icon<br><sub>`item_icon`</sub> | Toggles **Icon** (`item_icon`). | - No Comparison |
| 339 | Players | Image Color<br><sub>`item_icon_color`</sub> | Picks the colour of **Image Color** (`item_icon_color`). | - No Comparison |
| 340 | Players | Distance<br><sub>`item_distance`</sub> | Toggles **Distance** (`item_distance`). | - No Comparison |
| 341 | Players | Font<br><sub>`item_font`</sub> | Chooses the **Font** option (`item_font`). | - No Comparison |
| 342 | Players | Text Color<br><sub>`item_color`</sub> | Picks the colour of **Text Color** (`item_color`). | - No Comparison |
| 343 | Players | MI24V Helicopter<br><sub>`heli_enabled`</sub> | Toggles **MI24V Helicopter** (`heli_enabled`). | - No Comparison |
| 344 | Players › Heli Options | Render Outline<br><sub>`heli_outline`</sub> | Toggles **Render Outline** (`heli_outline`). | - No Comparison |
| 345 | Players | Outline Color<br><sub>`heli_outline_color`</sub> | Picks the colour of **Outline Color** (`heli_outline_color`). | - No Comparison |
| 346 | Players | Icon<br><sub>`heli_icon`</sub> | Toggles **Icon** (`heli_icon`). | - No Comparison |
| 347 | Players | Image Color<br><sub>`heli_icon_color`</sub> | Picks the colour of **Image Color** (`heli_icon_color`). | - No Comparison |
| 348 | Players | Distance<br><sub>`heli_distance`</sub> | Toggles **Distance** (`heli_distance`). | - No Comparison |
| 349 | Players | Font<br><sub>`heli_font`</sub> | Chooses the **Font** option (`heli_font`). | - No Comparison |
| 350 | Players | Text Color<br><sub>`heli_color`</sub> | Picks the colour of **Text Color** (`heli_color`). | - No Comparison |
| 351 | Players › Options | Bounding Type<br><sub>`esp_sizing_type`</sub> | Chooses the **Bounding Type** option (`esp_sizing_type`). | - No Comparison |
| 352 | Players › Options | Dynamic Padding | Sets the **Dynamic Padding** value. | - No Comparison |
| 353 | Players › Options | Static Width | Sets the **Static Width** value. | - No Comparison |
| 354 | Players › Options | Static Height | Sets the **Static Height** value. | - No Comparison |
| 355 | Players › Options | Display Measurement Unit<br><sub>`esp_measurement_unit_enabled`</sub> | Toggles **Display Measurement Unit** (`esp_measurement_unit_enabled`). | - No Comparison |
| 356 | Players › Options | Measurement Unit<br><sub>`esp_measurement_unit`</sub> | Chooses the **Measurement Unit** option (`esp_measurement_unit`). | - No Comparison |
| 357 | Players › Options | Font Case<br><sub>`esp_text_case`</sub> | Chooses the **Font Case** option (`esp_text_case`). | - No Comparison |
| 358 | Players › Options | Update Rate | Sets the **Update Rate** value. | - No Comparison |
| 359 | Players › Options | Test Healthbar Animation | Runs the **Test Healthbar Animation** action. | - No Comparison |
| 360 | Misc › Movement | Flyhack<br><sub>`flyhack`</sub> | Toggles **Flyhack** (`flyhack`). | - No Comparison |
| 361 | Misc › Flyhack Options | Horizontal Speed | Sets the **Horizontal Speed** value. | - No Comparison |
| 362 | Misc | Vertical Speed | Sets the **Vertical Speed** value. | - No Comparison |
| 363 | Misc | Speed Multiplier | Sets the **Speed Multiplier** value. | - No Comparison |
| 364 | Misc | Flyhack<br><sub>`flyhack_bind`</sub> | Binds a key to **Flyhack** (`flyhack_bind`). | - No Comparison |
| 365 | Misc › Movement | Long Jump<br><sub>`long_jump`</sub> | Toggles **Long Jump** (`long_jump`). | - No Comparison |
| 366 | Misc › Long Jump Options | Forward Force | Sets the **Forward Force** value. | - No Comparison |
| 367 | Misc | Upward Force | Sets the **Upward Force** value. | - No Comparison |
| 368 | Misc | Cooldown | Sets the **Cooldown** value. | - No Comparison |
| 369 | Misc | Long Jump<br><sub>`long_jump_bind`</sub> | Binds a key to **Long Jump** (`long_jump_bind`). | - No Comparison |
| 370 | Misc › Movement | Speedhack<br><sub>`speed_hack`</sub> | Toggles **Speedhack** (`speed_hack`). | - No Comparison |
| 371 | Misc › Speedhack Options | Speed | Sets the **Speed** value. | - No Comparison |
| 372 | Misc | Speedhack<br><sub>`speed_hack_bind`</sub> | Binds a key to **Speedhack** (`speed_hack_bind`). | - No Comparison |
| 373 | Misc › Movement | Jumphack<br><sub>`jump_hack`</sub> | Toggles **Jumphack** (`jump_hack`). | - No Comparison |
| 374 | Misc › Jumphack Options | Height | Sets the **Height** value. | - No Comparison |
| 375 | Misc | Jumphack<br><sub>`jump_hack_bind`</sub> | Binds a key to **Jumphack** (`jump_hack_bind`). | - No Comparison |
| 376 | Misc › Movement | Gravity<br><sub>`gravity`</sub> | Toggles **Gravity** (`gravity`). | - No Comparison |
| 377 | Misc › Gravity Options | Gravity | Sets the **Gravity** value. | - No Comparison |
| 378 | Misc | Gravity<br><sub>`gravity_bind`</sub> | Binds a key to **Gravity** (`gravity_bind`). | - No Comparison |
| 379 | Misc › Movement | Max Slope Angle<br><sub>`max_slope_angle`</sub> | Toggles **Max Slope Angle** (`max_slope_angle`). | - No Comparison |
| 380 | Misc › Gravity Options | Slope Angle | Sets the **Slope Angle** value. | - No Comparison |
| 381 | Misc › Movement | Bunnyhop<br><sub>`remove_jump_cooldown`</sub> | Toggles **Bunnyhop** (`remove_jump_cooldown`). | - No Comparison |
| 382 | Misc | Bunnyhop<br><sub>`remove_jump_cooldown_bind`</sub> | Binds a key to **Bunnyhop** (`remove_jump_cooldown_bind`). | - No Comparison |
| 383 | Misc › Movement | Remove Fall Damage<br><sub>`remove_fall_damage`</sub> | Toggles **Remove Fall Damage** (`remove_fall_damage`). | - No Comparison |
| 384 | Misc | Remove Fall Damage<br><sub>`remove_fall_damage_bind`</sub> | Binds a key to **Remove Fall Damage** (`remove_fall_damage_bind`). | - No Comparison |
| 385 | Misc › Local | Jesus<br><sub>`jesus`</sub> | Toggles **Jesus** (`jesus`). | - No Comparison |
| 386 | Misc | Jesus<br><sub>`jesus_bind`</sub> | Binds a key to **Jesus** (`jesus_bind`). | - No Comparison |
| 387 | Misc › Local | No Drown<br><sub>`remove_drowning`</sub> | Toggles **No Drown** (`remove_drowning`). | - No Comparison |
| 388 | Misc | No Drown<br><sub>`remove_drowning_bind`</sub> | Binds a key to **No Drown** (`remove_drowning_bind`). | - No Comparison |
| 389 | Misc › Local | No Water Physics<br><sub>`remove_water_physics`</sub> | Toggles **No Water Physics** (`remove_water_physics`). | - No Comparison |
| 390 | Misc | No Water Physics<br><sub>`remove_water_physics_bind`</sub> | Binds a key to **No Water Physics** (`remove_water_physics_bind`). | - No Comparison |
| 391 | Misc › Local | Multi Use<br><sub>`multi_use`</sub> | Toggles **Multi Use** (`multi_use`). | - No Comparison |
| 392 | Misc › Multi Use Options | Times | Sets the **Times** value. | - No Comparison |
| 393 | Misc | Multi Use<br><sub>`multi_use_bind`</sub> | Binds a key to **Multi Use** (`multi_use_bind`). | - No Comparison |
| 394 | Misc › Local | Pickup Aura<br><sub>`pickup_aura`</sub> | Toggles **Pickup Aura** (`pickup_aura`). | - No Comparison |
| 395 | Misc › Pickup Aura Options | Scan Interval | Sets the **Scan Interval** value. | - No Comparison |
| 396 | Misc | Range | Sets the **Range** value. | - No Comparison |
| 397 | Misc | Pickup Aura<br><sub>`pickup_aura_bind`</sub> | Binds a key to **Pickup Aura** (`pickup_aura_bind`). | - No Comparison |
| 398 | Misc › Chat | Trash Talk<br><sub>`trash_talk`</sub> | Toggles **Trash Talk** (`trash_talk`). | - No Comparison |
| 399 | Misc | Trash Talk<br><sub>`trash_talk_bind`</sub> | Binds a key to **Trash Talk** (`trash_talk_bind`). | - No Comparison |
| 400 | Misc › Chat | Trash Talk Type<br><sub>`trash_talk_type`</sub> | Chooses the **Trash Talk Type** option (`trash_talk_type`). | - No Comparison |
| 401 | Misc › Replication | Position Spoofer<br><sub>`position_spoofer`</sub> | Toggles **Position Spoofer** (`position_spoofer`). | - No Comparison |
| 402 | Misc | Position Spoofer<br><sub>`position_spoofer_bind`</sub> | Binds a key to **Position Spoofer** (`position_spoofer_bind`). | - No Comparison |
| 403 | Misc › Replication | X Offset | Sets the **X Offset** value. | - No Comparison |
| 404 | Misc › Replication | Y Offset | Sets the **Y Offset** value. | - No Comparison |
| 405 | Misc › Replication | Z Offset | Sets the **Z Offset** value. | - No Comparison |
| 406 | Misc › Replication | Rotation Spoofer<br><sub>`rotation_spoofer`</sub> | Toggles **Rotation Spoofer** (`rotation_spoofer`). | - No Comparison |
| 407 | Misc › Rotation Spoofer Options | Spin Roll<br><sub>`spin_roll`</sub> | Toggles **Spin Roll** (`spin_roll`). | - No Comparison |
| 408 | Misc | Spin Roll<br><sub>`spin_roll_bind`</sub> | Binds a key to **Spin Roll** (`spin_roll_bind`). | - No Comparison |
| 409 | Misc | (unnamed control) | Sets the **(unnamed)** value. | - No Comparison |
| 410 | Misc | Spin Pitch<br><sub>`spin_pitch`</sub> | Toggles **Spin Pitch** (`spin_pitch`). | - No Comparison |
| 411 | Misc | Spin Pitch<br><sub>`spin_pitch_bind`</sub> | Binds a key to **Spin Pitch** (`spin_pitch_bind`). | - No Comparison |
| 412 | Misc | (unnamed control) | Sets the **(unnamed)** value. | - No Comparison |
| 413 | Misc | Spin Yaw<br><sub>`spin_yaw`</sub> | Toggles **Spin Yaw** (`spin_yaw`). | - No Comparison |
| 414 | Misc | Spin Yaw<br><sub>`spin_yaw_bind`</sub> | Binds a key to **Spin Yaw** (`spin_yaw_bind`). | - No Comparison |
| 415 | Misc | (unnamed control) | Sets the **(unnamed)** value. | - No Comparison |
| 416 | Misc | Rotation Spoofer<br><sub>`rotation_spoofer_bind`</sub> | Binds a key to **Rotation Spoofer** (`rotation_spoofer_bind`). | - No Comparison |
| 417 | Misc › Replication | Roll | Sets the **Roll** value. | - No Comparison |
| 418 | Misc › Replication | Pitch | Sets the **Pitch** value. | - No Comparison |
| 419 | Misc › Replication | Yaw | Sets the **Yaw** value. | - No Comparison |
| 420 | Misc › Replication | Play Animation<br><sub>`play_animation`</sub> | Toggles **Play Animation** (`play_animation`). | - No Comparison |
| 421 | Misc › Animation Options | animation_id<br><sub>`animation_id`</sub> | Takes free text for **animation_id** (`animation_id`). | - No Comparison |
| 422 | Misc | Time Position | Sets the **Time Position** value. | - No Comparison |
| 423 | Misc | Speed | Sets the **Speed** value. | - No Comparison |
| 424 | Misc | Animation<br><sub>`play_animation_bind`</sub> | Binds a key to **Animation** (`play_animation_bind`). | - No Comparison |
| 425 | Misc › Replication | Custom Pitch<br><sub>`pitch`</sub> | Toggles **Custom Pitch** (`pitch`). | - No Comparison |
| 426 | Misc | Custom Pitch<br><sub>`pitch_bind`</sub> | Binds a key to **Custom Pitch** (`pitch_bind`). | - No Comparison |
| 427 | Misc › Replication | pitch_value<br><sub>`pitch_value`</sub> | Sets the **pitch_value** value (`pitch_value`). | - No Comparison |
| 428 | Misc › Visualization | Visualize Server Position<br><sub>`server_position_visualizer`</sub> | Toggles **Visualize Server Position** (`server_position_visualizer`). | - No Comparison |
| 429 | Misc › Cham Options | Glow Intensity | Sets the **Glow Intensity** value. | - No Comparison |
| 430 | Misc | Type<br><sub>`server_position_visualizer_material`</sub> | Chooses the **Type** option (`server_position_visualizer_material`). | - No Comparison |
| 431 | Misc | Instance Color<br><sub>`server_position_visualizer_color`</sub> | Picks the colour of **Instance Color** (`server_position_visualizer_color`). | - No Comparison |
| 432 | Misc › Visualization | Third Person Only<br><sub>`server_position_third_person_only`</sub> | Toggles **Third Person Only** (`server_position_third_person_only`). | - No Comparison |
| 433 | Misc › Visualization | Tween Position<br><sub>`server_position_tween`</sub> | Toggles **Tween Position** (`server_position_tween`). | - No Comparison |
| 434 | Misc › Visualization | Animate<br><sub>`server_position_animation`</sub> | Toggles **Animate** (`server_position_animation`). | - No Comparison |
| 435 | Misc › Exploits | Reset Character | Runs the **Reset Character** action. | - No Comparison |
| 436 | Misc › Exploits | Detonation Mode<br><sub>`detonation_mode`</sub> | Chooses the **Detonation Mode** option (`detonation_mode`). | - No Comparison |
| 437 | Misc › Exploits | Explode Landmines | Runs the **Explode Landmines** action. | - No Comparison |
| 438 | Misc › Exploits | UAZ Spawn Type<br><sub>`uaz_spawn_type`</sub> | Chooses the **UAZ Spawn Type** option (`uaz_spawn_type`). | - No Comparison |
| 439 | Misc › Exploits | Spawn UAZ | Runs the **Spawn UAZ** action. | - No Comparison |
| 440 | Misc › Exploits | Traders<br><sub>`selected_traders`</sub> | Chooses the **Traders** option (`selected_traders`). | - No Comparison |
| 441 | Misc › Exploits | Teleport Traders | Runs the **Teleport Traders** action. | - No Comparison |
| 442 | Misc › Exploits | Unlock Traders | Runs the **Unlock Traders** action. | - No Comparison |
| 443 | Misc › Exploits | Sort Inventory | Runs the **Sort Inventory** action. | - No Comparison |
| 444 | Misc › Exploits | Sort Vault | Runs the **Sort Vault** action. | - No Comparison |
| 445 | Visuals › World | Remove Grass<br><sub>`remove_grass`</sub> | Toggles **Remove Grass** (`remove_grass`). | - No Comparison |
| 446 | Visuals › World | Remove Foliage<br><sub>`remove_foliage`</sub> | Toggles **Remove Foliage** (`remove_foliage`). | - No Comparison |
| 447 | Visuals › World | Remove Trees<br><sub>`remove_trees`</sub> | Toggles **Remove Trees** (`remove_trees`). | - No Comparison |
| 448 | Visuals › World | (unnamed control) | Toggles **(unnamed)**. | - No Comparison |
| 449 | Visuals | (unnamed control) | Picks the colour of **(unnamed)**. | - No Comparison |
| 450 | Visuals › Lighting | Override Ambient<br><sub>`override_ambient`</sub> | Toggles **Override Ambient** (`override_ambient`). | - No Comparison |
| 451 | Visuals | Ambient Color<br><sub>`ambient_color`</sub> | Picks the colour of **Ambient Color** (`ambient_color`). | - No Comparison |
| 452 | Visuals | Outdoor Ambient Color<br><sub>`outdoor_ambient_color`</sub> | Picks the colour of **Outdoor Ambient Color** (`outdoor_ambient_color`). | - No Comparison |
| 453 | Visuals › Lighting | Override Brightness<br><sub>`override_brightness`</sub> | Toggles **Override Brightness** (`override_brightness`). | - No Comparison |
| 454 | Visuals › Lighting | Brightness | Sets the **Brightness** value. | - No Comparison |
| 455 | Visuals › Lighting | Override Clock Time<br><sub>`override_clock_time`</sub> | Toggles **Override Clock Time** (`override_clock_time`). | - No Comparison |
| 456 | Visuals › Lighting | Clock Time | Sets the **Clock Time** value. | - No Comparison |
| 457 | Visuals › Lighting | Override Fog<br><sub>`override_fog`</sub> | Toggles **Override Fog** (`override_fog`). | - No Comparison |
| 458 | Visuals › Fog Options | Density | Sets the **Density** value. | - No Comparison |
| 459 | Visuals | Offset | Sets the **Offset** value. | - No Comparison |
| 460 | Visuals › Lighting | Override Fog Colors<br><sub>`override_fog_colors`</sub> | Toggles **Override Fog Colors** (`override_fog_colors`). | - No Comparison |
| 461 | Visuals | Color<br><sub>`atmosphere_color`</sub> | Picks the colour of **Color** (`atmosphere_color`). | - No Comparison |
| 462 | Visuals | Decay<br><sub>`atmosphere_decay`</sub> | Picks the colour of **Decay** (`atmosphere_decay`). | - No Comparison |
| 463 | Visuals › Lighting | Override Glare<br><sub>`override_glare`</sub> | Toggles **Override Glare** (`override_glare`). | - No Comparison |
| 464 | Visuals › Glare Options | Glare | Sets the **Glare** value. | - No Comparison |
| 465 | Visuals › Lighting | Override Haze<br><sub>`override_haze`</sub> | Toggles **Override Haze** (`override_haze`). | - No Comparison |
| 466 | Visuals › Haze Options | Haze | Sets the **Haze** value. | - No Comparison |
| 467 | Visuals › Lighting | Override Bloom<br><sub>`override_bloom`</sub> | Toggles **Override Bloom** (`override_bloom`). | - No Comparison |
| 468 | Visuals › Bloom Options | Intensity | Sets the **Intensity** value. | - No Comparison |
| 469 | Visuals | Size | Sets the **Size** value. | - No Comparison |
| 470 | Visuals | Threshold | Sets the **Threshold** value. | - No Comparison |
| 471 | Visuals | Override Viewmodel<br><sub>`viewmodel_override`</sub> | Toggles **Override Viewmodel** (`viewmodel_override`). | - No Comparison |
| 472 | Visuals › Viewmodel Options | Remove Clothing<br><sub>`viewmodel_remove_clothes`</sub> | Toggles **Remove Clothing** (`viewmodel_remove_clothes`). | - No Comparison |
| 473 | Visuals | Apply Highlight<br><sub>`viewmodel_highlight`</sub> | Toggles **Apply Highlight** (`viewmodel_highlight`). | - No Comparison |
| 474 | Visuals | Instance Fill Color<br><sub>`viewmodel_highlight_fill`</sub> | Picks the colour of **Instance Fill Color** (`viewmodel_highlight_fill`). | - No Comparison |
| 475 | Visuals | Instance Outline Color<br><sub>`viewmodel_highlight_outline`</sub> | Picks the colour of **Instance Outline Color** (`viewmodel_highlight_outline`). | - No Comparison |
| 476 | Visuals | Fill Transparency Multiplier | Sets the **Fill Transparency Multiplier** value. | - No Comparison |
| 477 | Visuals | Outline Transparency Multiplier | Sets the **Outline Transparency Multiplier** value. | - No Comparison |
| 478 | Visuals | Override Weapon<br><sub>`viewmodel_weapon`</sub> | Toggles **Override Weapon** (`viewmodel_weapon`). | - No Comparison |
| 479 | Visuals › Weapon Options | Weapon Material<br><sub>`viewmodel_weapon_material`</sub> | Chooses the **Weapon Material** option (`viewmodel_weapon_material`). | - No Comparison |
| 480 | Visuals | Instance Color<br><sub>`viewmodel_weapon_color`</sub> | Picks the colour of **Instance Color** (`viewmodel_weapon_color`). | - No Comparison |
| 481 | Visuals | Override Arms<br><sub>`viewmodel_arms`</sub> | Toggles **Override Arms** (`viewmodel_arms`). | - No Comparison |
| 482 | Visuals › Arm Options | Arms Material<br><sub>`viewmodel_arms_material`</sub> | Chooses the **Arms Material** option (`viewmodel_arms_material`). | - No Comparison |
| 483 | Visuals | Instance Color<br><sub>`viewmodel_arms_color`</sub> | Picks the colour of **Instance Color** (`viewmodel_arms_color`). | - No Comparison |
| 484 | Visuals | Override Viewmodel Offset<br><sub>`viewmodel_offset`</sub> | Toggles **Override Viewmodel Offset** (`viewmodel_offset`). | - No Comparison |
| 485 | Visuals › Offset Options | X Offset | Sets the **X Offset** value. | - No Comparison |
| 486 | Visuals | Y Offset | Sets the **Y Offset** value. | - No Comparison |
| 487 | Visuals | Z Offset | Sets the **Z Offset** value. | - No Comparison |
| 488 | Visuals | Third Person<br><sub>`third_person`</sub> | Toggles **Third Person** (`third_person`). | - No Comparison |
| 489 | Visuals › Third Person Options | Distance | Sets the **Distance** value. | - No Comparison |
| 490 | Visuals | Visualize Pitch<br><sub>`visualize_pitch`</sub> | Toggles **Visualize Pitch** (`visualize_pitch`). | - No Comparison |
| 491 | Visuals | Third Person<br><sub>`third_person_bind`</sub> | Binds a key to **Third Person** (`third_person_bind`). | - No Comparison |
| 492 | Visuals | Self Chams<br><sub>`self_chams`</sub> | Toggles **Self Chams** (`self_chams`). | - No Comparison |
| 493 | Visuals › Self Cham Options | Material<br><sub>`self_chams_material`</sub> | Chooses the **Material** option (`self_chams_material`). | - No Comparison |
| 494 | Visuals | Remove Clothing<br><sub>`self_remove_clothing`</sub> | Toggles **Remove Clothing** (`self_remove_clothing`). | - No Comparison |
| 495 | Visuals | Instance Color<br><sub>`self_chams_color`</sub> | Picks the colour of **Instance Color** (`self_chams_color`). | - No Comparison |
| 496 | Visuals | Aspect Ratio<br><sub>`aspect_ratio`</sub> | Toggles **Aspect Ratio** (`aspect_ratio`). | - No Comparison |
| 497 | Visuals › Aspect Ratio Options | Vertical | Sets the **Vertical** value. | - No Comparison |
| 498 | Visuals | Horizontal | Sets the **Horizontal** value. | - No Comparison |
| 499 | Visuals | Override FOV<br><sub>`override_fov`</sub> | Toggles **Override FOV** (`override_fov`). | - No Comparison |
| 500 | Visuals | FOV Value | Sets the **FOV Value** value. | - No Comparison |
| 501 | Visuals | Enable Removals<br><sub>`screen_removals`</sub> | Toggles **Enable Removals** (`screen_removals`). | - No Comparison |
| 502 | Visuals | Removals<br><sub>`remove_elements`</sub> | Chooses the **Removals** option (`remove_elements`). | - No Comparison |
| 503 | Visuals | Override Whiz Volume<br><sub>`override_whiz`</sub> | Toggles **Override Whiz Volume** (`override_whiz`). | - No Comparison |
| 504 | Visuals | (unnamed control) | Sets the **(unnamed)** value. | - No Comparison |
| 505 | Visuals | Look Indicator<br><sub>`look_indicator`</sub> | Toggles **Look Indicator** (`look_indicator`). | - No Comparison |
| 506 | Visuals | Text Color<br><sub>`look_text_color`</sub> | Picks the colour of **Text Color** (`look_text_color`). | - No Comparison |
| 507 | Visuals | Outline Color<br><sub>`look_outline_color`</sub> | Picks the colour of **Outline Color** (`look_outline_color`). | - No Comparison |
| 508 | Visuals | Threshold | Sets the **Threshold** value. | - No Comparison |
| 509 | Visuals | Session Data<br><sub>`session_data`</sub> | Toggles **Session Data** (`session_data`). | Partial: The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`). They live in the status chip instead of a separate panel. |
| 510 | Visuals | Session Data<br><sub>`session_data_bind`</sub> | Binds a key to **Session Data** (`session_data_bind`). | Partial: The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`). They live in the status chip instead of a separate panel. |
| 511 | Visuals | Data Elements<br><sub>`data_elements`</sub> | Chooses the **Data Elements** option (`data_elements`). | Partial: The status chip itself carries the live data: title, FPS, ping, Place ID and user (`src/ovx/statusbar.lua`). They live in the status chip instead of a separate panel. |
| 512 | Visuals | Spoof Client Data<br><sub>`spoof_client_data`</sub> | Toggles **Spoof Client Data** (`spoof_client_data`). | - No Comparison |
| 513 | Visuals › Data Options | Server Info Elements<br><sub>`client_info_elements`</sub> | Chooses the **Server Info Elements** option (`client_info_elements`). | - No Comparison |
| 514 | Visuals | Removals<br><sub>`client_info_removals`</sub> | Chooses the **Removals** option (`client_info_removals`). | - No Comparison |
| 515 | Visuals | Hide UI<br><sub>`hide_ui`</sub> | Toggles **Hide UI** (`hide_ui`). | Partial: Misc › tools › **hide the menu** button and the `Insert` toggle-menu keybind hide the window while the status chip keeps working. There is no per element hiding. |
| 516 | Visuals | Hide UI<br><sub>`hide_ui_bind`</sub> | Binds a key to **Hide UI** (`hide_ui_bind`). | Partial: Misc › tools › **hide the menu** button and the `Insert` toggle-menu keybind hide the window while the status chip keeps working. There is no per element hiding. |
| 517 | Visuals | Hide Elements<br><sub>`hide_elements`</sub> | Chooses the **Hide Elements** option (`hide_elements`). | Partial: Misc › tools › **hide the menu** button and the `Insert` toggle-menu keybind hide the window while the status chip keeps working. There is no per element hiding. |
| 518 | Visuals | Enable Crosshair<br><sub>`crosshair`</sub> | Toggles **Enable Crosshair** (`crosshair`). | - No Comparison |
| 519 | Visuals | Outer Gradient Color<br><sub>`crosshair_color_outer`</sub> | Picks the colour of **Outer Gradient Color** (`crosshair_color_outer`). | - No Comparison |
| 520 | Visuals | Inner Gradient Color<br><sub>`crosshair_color_inner`</sub> | Picks the colour of **Inner Gradient Color** (`crosshair_color_inner`). | - No Comparison |
| 521 | Visuals | Outline<br><sub>`crosshair_outline`</sub> | Toggles **Outline** (`crosshair_outline`). | - No Comparison |
| 522 | Visuals | Outline Color<br><sub>`crosshair_outline_color`</sub> | Picks the colour of **Outline Color** (`crosshair_outline_color`). | - No Comparison |
| 523 | Visuals | Position<br><sub>`crosshair_position`</sub> | Chooses the **Position** option (`crosshair_position`). | - No Comparison |
| 524 | Visuals | Gap | Sets the **Gap** value. | - No Comparison |
| 525 | Visuals | Length | Sets the **Length** value. | - No Comparison |
| 526 | Visuals | Width | Sets the **Width** value. | - No Comparison |
| 527 | Visuals | Rotation | Sets the **Rotation** value. | - No Comparison |
| 528 | Visuals | Spin<br><sub>`crosshair_spin`</sub> | Toggles **Spin** (`crosshair_spin`). | - No Comparison |
| 529 | Visuals | Spin Speed | Sets the **Spin Speed** value. | - No Comparison |
| 530 | Visuals | Resize<br><sub>`crosshair_resize`</sub> | Toggles **Resize** (`crosshair_resize`). | - No Comparison |
| 531 | Visuals › Animation Options | Animate Length<br><sub>`crosshair_animate_length`</sub> | Toggles **Animate Length** (`crosshair_animate_length`). | - No Comparison |
| 532 | Visuals | Value | Sets the **Value** value. | - No Comparison |
| 533 | Visuals | Animate Gap<br><sub>`crosshair_animate_gap`</sub> | Toggles **Animate Gap** (`crosshair_animate_gap`). | - No Comparison |
| 534 | Visuals | Value | Sets the **Value** value. | - No Comparison |
| 535 | Visuals | Speed | Sets the **Speed** value. | - No Comparison |
| 536 | Visuals › Notifiers | Report Notifications<br><sub>`report_notify`</sub> | Toggles **Report Notifications** (`report_notify`). | - No Comparison |
| 537 | Visuals › Report Notification Options | Sound<br><sub>`report_sound`</sub> | Toggles **Sound** (`report_sound`). | - No Comparison |
| 538 | Visuals | Volume | Sets the **Volume** value. | - No Comparison |
| 539 | Visuals | Flashing<br><sub>`report_flashing`</sub> | Toggles **Flashing** (`report_flashing`). | - No Comparison |
| 540 | Visuals | Duration | Sets the **Duration** value. | - No Comparison |
| 541 | Visuals › Notifiers | Show Current Reports | Runs the **Show Current Reports** action. | - No Comparison |
| 542 | Visuals › Notifiers | Enable Join Notifications<br><sub>`join_notify`</sub> | Toggles **Enable Join Notifications** (`join_notify`). | - No Comparison |
| 543 | Visuals › Join Notification Options | Display KD<br><sub>`join_kd`</sub> | Toggles **Display KD** (`join_kd`). | - No Comparison |
| 544 | Visuals | Display Hours Played<br><sub>`join_time`</sub> | Toggles **Display Hours Played** (`join_time`). | - No Comparison |
| 545 | Visuals | Duration | Sets the **Duration** value. | - No Comparison |
| 546 | Visuals › Notifiers | Enable Leave Notifications<br><sub>`leave_notify`</sub> | Toggles **Enable Leave Notifications** (`leave_notify`). | - No Comparison |
| 547 | Visuals › Leave Notification Options | Duration | Sets the **Duration** value. | - No Comparison |
| 548 | Visuals › Notifiers | Flashing Notifications<br><sub>`player_notification_flashing`</sub> | Toggles **Flashing Notifications** (`player_notification_flashing`). | - No Comparison |
| 549 | Visuals › Notifiers | Flare Calls<br><sub>`flare_calls`</sub> | Toggles **Flare Calls** (`flare_calls`). | - No Comparison |
| 550 | Visuals › Notifiers | Supply Drops<br><sub>`supply_drops`</sub> | Toggles **Supply Drops** (`supply_drops`). | - No Comparison |
| 551 | Visuals › Notifiers | Notification Sound<br><sub>`supply_sound`</sub> | Toggles **Notification Sound** (`supply_sound`). | Partial: Config › interface › **notification sounds** toggle plays a tone with every notification, but OverTonight has no separate supply drop sound. |
| 552 | Visuals › Notifiers | Notification Volume | Sets the **Notification Volume** value. | Partial: Config › interface › **notification sounds** toggle plays a tone with every notification, but OverTonight has no separate supply drop volume. |
| 553 | Visuals › Notifiers | Flashing Notifications<br><sub>`notification_flashing`</sub> | Toggles **Flashing Notifications** (`notification_flashing`). | - No Comparison |
| 554 | Visuals › Notifiers | Notification Duration | Sets the **Notification Duration** value. | Partial: Config › interface › **notification time** slider sets how long every notification stays on screen. |

## Pin.Reta development build

195 controls, 1 of them have an OverTonight equivalent.

| # | Lucky location | Lucky feature | Lucky behaviour | OverTonight equivalent |
| --: | --- | --- | --- | --- |
| 1 | COMBAT › GUN MODS | rapid fire<br><sub>`gunmods_rapidfire`</sub> | Toggles **rapid fire** (`gunmods_rapidfire`). | - No Comparison |
| 2 | COMBAT › GUN MODS | rapid fire delay<br><sub>`gunmods_rapidfire_delay`</sub> | Sets the **rapid fire delay** value (`gunmods_rapidfire_delay`). | - No Comparison |
| 3 | COMBAT › GUN MODS | no recoil<br><sub>`gunmods_norecoil`</sub> | Toggles **no recoil** (`gunmods_norecoil`). | - No Comparison |
| 4 | COMBAT › GUN MODS | no spread<br><sub>`gunmods_nospread`</sub> | Toggles **no spread** (`gunmods_nospread`). | - No Comparison |
| 5 | COMBAT › GUN MODS | no gun bob<br><sub>`gunmods_nobob`</sub> | Toggles **no gun bob** (`gunmods_nobob`). | - No Comparison |
| 6 | COMBAT › GUN MODS | instant aim<br><sub>`gunmods_instantaim`</sub> | Toggles **instant aim** (`gunmods_instantaim`). | - No Comparison |
| 7 | COMBAT › GUN MODS | unlock firemodes<br><sub>`gunmods_unlockfiremodes`</sub> | Toggles **unlock firemodes** (`gunmods_unlockfiremodes`). | - No Comparison |
| 8 | COMBAT › SILENT AIM | silent aim<br><sub>`silentaim_enabled`</sub> | Toggles **silent aim** (`silentaim_enabled`). | - No Comparison |
| 9 | COMBAT › SILENT AIM | instant hit<br><sub>`silentaim_instant`</sub> | Toggles **instant hit** (`silentaim_instant`). | - No Comparison |
| 10 | COMBAT › SILENT AIM | wallbang<br><sub>`silentaim_wallbang`</sub> | Toggles **wallbang** (`silentaim_wallbang`). | - No Comparison |
| 11 | COMBAT › SILENT AIM | manipulation<br><sub>`silentaim_corner`</sub> | Toggles **manipulation** (`silentaim_corner`). | - No Comparison |
| 12 | COMBAT › SILENT AIM | manipulation distance<br><sub>`silentaim_corner_dist`</sub> | Sets the **manipulation distance** value (`silentaim_corner_dist`). | - No Comparison |
| 13 | COMBAT › SILENT AIM | crosshair target status<br><sub>`silentaim_crosshairstat`</sub> | Toggles **crosshair target status** (`silentaim_crosshairstat`). | - No Comparison |
| 14 | COMBAT › SILENT AIM | status bar width<br><sub>`silentaim_status_width`</sub> | Sets the **status bar width** value (`silentaim_status_width`). | - No Comparison |
| 15 | COMBAT › SILENT AIM | status bar height<br><sub>`silentaim_status_height`</sub> | Sets the **status bar height** value (`silentaim_status_height`). | - No Comparison |
| 16 | COMBAT › SILENT AIM | status bar offset<br><sub>`silentaim_status_offset`</sub> | Sets the **status bar offset** value (`silentaim_status_offset`). | - No Comparison |
| 17 | COMBAT › SILENT AIM | target AI<br><sub>`silentaim_npcaim`</sub> | Toggles **target AI** (`silentaim_npcaim`). | - No Comparison |
| 18 | COMBAT › SILENT AIM | target heli<br><sub>`silentaim_heliaim`</sub> | Toggles **target heli** (`silentaim_heliaim`). | - No Comparison |
| 19 | COMBAT › SILENT AIM | resolve desync<br><sub>`resolve_desync`</sub> | Toggles **resolve desync** (`resolve_desync`). | - No Comparison |
| 20 | COMBAT › SILENT AIM | silentaim_hitreg<br><sub>`silentaim_hitreg`</sub> | Chooses the **silentaim_hitreg** option (`silentaim_hitreg`). | - No Comparison |
| 21 | COMBAT › SILENT AIM | randomize hit part<br><sub>`silentaim_random_part`</sub> | Toggles **randomize hit part** (`silentaim_random_part`). | - No Comparison |
| 22 | COMBAT › SILENT AIM | lift enemy hitboxes<br><sub>`silentaim_lifthitbox`</sub> | Toggles **lift enemy hitboxes** (`silentaim_lifthitbox`). | - No Comparison |
| 23 | COMBAT › SILENT AIM | lift height<br><sub>`silentaim_lifthitbox_height`</sub> | Sets the **lift height** value (`silentaim_lifthitbox_height`). | - No Comparison |
| 24 | COMBAT › TRIGGER BOT | enabled<br><sub>`triggerbot_enabled`</sub> | Toggles **enabled** (`triggerbot_enabled`). | - No Comparison |
| 25 | COMBAT › TRIGGER BOT | shoot on manipulated<br><sub>`triggerbot_manip`</sub> | Toggles **shoot on manipulated** (`triggerbot_manip`). | - No Comparison |
| 26 | COMBAT › SILENT AIM | bullet tracer<br><sub>`silentaim_tracer`</sub> | Toggles **bullet tracer** (`silentaim_tracer`). | - No Comparison |
| 27 | COMBAT › SILENT AIM | silentaim_tracer_style<br><sub>`silentaim_tracer_style`</sub> | Chooses the **silentaim_tracer_style** option (`silentaim_tracer_style`). | - No Comparison |
| 28 | COMBAT › SILENT AIM | tracer thickness<br><sub>`tracer_thickness`</sub> | Sets the **tracer thickness** value (`tracer_thickness`). | - No Comparison |
| 29 | COMBAT › SILENT AIM | tracer lifetime<br><sub>`tracer_lifetime`</sub> | Sets the **tracer lifetime** value (`tracer_lifetime`). | - No Comparison |
| 30 | COMBAT › SILENT AIM | use fov<br><sub>`silentaim_fov`</sub> | Toggles **use fov** (`silentaim_fov`). | - No Comparison |
| 31 | COMBAT › SILENT AIM | instant equip<br><sub>`instant_equip`</sub> | Toggles **instant equip** (`instant_equip`). | - No Comparison |
| 32 | COMBAT › SILENT AIM / DEPENDENCIES | show fov<br><sub>`silentaim_fov_show`</sub> | Toggles **show fov** (`silentaim_fov_show`). | - No Comparison |
| 33 | COMBAT › SILENT AIM / DEPENDENCIES | fov outline<br><sub>`silentaim_fov_outline`</sub> | Toggles **fov outline** (`silentaim_fov_outline`). | - No Comparison |
| 34 | COMBAT › SILENT AIM / DEPENDENCIES | target fov<br><sub>`silentaim_fov_size`</sub> | Sets the **target fov** value (`silentaim_fov_size`). | - No Comparison |
| 35 | COMBAT › SILENT AIM / DEPENDENCIES | glow intensity<br><sub>`silentaim_fov_glow_intensity`</sub> | Sets the **glow intensity** value (`silentaim_fov_glow_intensity`). | - No Comparison |
| 36 | VISUALS › PLAYER ESP | espfont<br><sub>`espfont`</sub> | Chooses the **espfont** option (`espfont`). | - No Comparison |
| 37 | VISUALS › PLAYER ESP | esp font size<br><sub>`espfontsize`</sub> | Sets the **esp font size** value (`espfontsize`). | - No Comparison |
| 38 | VISUALS › PLAYER ESP | infinite range<br><sub>`espinfinite`</sub> | Toggles **infinite range** (`espinfinite`). | - No Comparison |
| 39 | VISUALS › PLAYER ESP | enable esp<br><sub>`espswitch`</sub> | Toggles **enable esp** (`espswitch`). | - No Comparison |
| 40 | VISUALS › PLAYER ESP | box esp<br><sub>`espbox`</sub> | Toggles **box esp** (`espbox`). | - No Comparison |
| 41 | VISUALS › PLAYER ESP | box fill<br><sub>`espboxfill`</sub> | Toggles **box fill** (`espboxfill`). | - No Comparison |
| 42 | VISUALS › PLAYER ESP | box outline<br><sub>`espoutlinebox`</sub> | Toggles **box outline** (`espoutlinebox`). | - No Comparison |
| 43 | VISUALS › PLAYER ESP | box outline (visible)<br><sub>`espoutlineboxvis`</sub> | Toggles **box outline (visible)** (`espoutlineboxvis`). | - No Comparison |
| 44 | VISUALS › PLAYER ESP | box transparency<br><sub>`espboxtransparency`</sub> | Sets the **box transparency** value (`espboxtransparency`). | - No Comparison |
| 45 | VISUALS › PLAYER ESP | box outline transparency<br><sub>`espoutlineboxtransparency`</sub> | Sets the **box outline transparency** value (`espoutlineboxtransparency`). | - No Comparison |
| 46 | VISUALS › PLAYER ESP | box fill transparency<br><sub>`espboxfilltransparency`</sub> | Sets the **box fill transparency** value (`espboxfilltransparency`). | - No Comparison |
| 47 | VISUALS › PLAYER ESP | name esp<br><sub>`esprealname`</sub> | Toggles **name esp** (`esprealname`). | - No Comparison |
| 48 | VISUALS › PLAYER ESP | name transparency<br><sub>`esprealnametransparency`</sub> | Sets the **name transparency** value (`esprealnametransparency`). | - No Comparison |
| 49 | VISUALS › PLAYER ESP | name outline<br><sub>`esprealnameoutline`</sub> | Toggles **name outline** (`esprealnameoutline`). | - No Comparison |
| 50 | VISUALS › PLAYER ESP | name outline (visible)<br><sub>`esprealnameoutlinevis`</sub> | Toggles **name outline (visible)** (`esprealnameoutlinevis`). | - No Comparison |
| 51 | VISUALS › PLAYER ESP | health esp<br><sub>`esphealth`</sub> | Toggles **health esp** (`esphealth`). | - No Comparison |
| 52 | VISUALS › PLAYER ESP | health bar thickness<br><sub>`esphealththickness`</sub> | Sets the **health bar thickness** value (`esphealththickness`). | - No Comparison |
| 53 | VISUALS › PLAYER ESP | health glow size<br><sub>`esphealthglowsize`</sub> | Sets the **health glow size** value (`esphealthglowsize`). | - No Comparison |
| 54 | VISUALS › PLAYER ESP | display name esp<br><sub>`espdisplayname`</sub> | Toggles **display name esp** (`espdisplayname`). | - No Comparison |
| 55 | VISUALS › PLAYER ESP | display name transparency<br><sub>`espdisplaynametransparency`</sub> | Sets the **display name transparency** value (`espdisplaynametransparency`). | - No Comparison |
| 56 | VISUALS › PLAYER ESP | display name outline<br><sub>`espdisplaynameoutline`</sub> | Toggles **display name outline** (`espdisplaynameoutline`). | - No Comparison |
| 57 | VISUALS › PLAYER ESP | display name outline (visible)<br><sub>`espdisplaynameoutlinevis`</sub> | Toggles **display name outline (visible)** (`espdisplaynameoutlinevis`). | - No Comparison |
| 58 | VISUALS › PLAYER ESP | distance esp<br><sub>`espdistance`</sub> | Toggles **distance esp** (`espdistance`). | - No Comparison |
| 59 | VISUALS › PLAYER ESP | distance transparency<br><sub>`espdistancetransparency`</sub> | Sets the **distance transparency** value (`espdistancetransparency`). | - No Comparison |
| 60 | VISUALS › PLAYER ESP | distance outline<br><sub>`espdistanceoutline`</sub> | Toggles **distance outline** (`espdistanceoutline`). | - No Comparison |
| 61 | VISUALS › PLAYER ESP | distance outline (visible)<br><sub>`espdistanceoutlinevis`</sub> | Toggles **distance outline (visible)** (`espdistanceoutlinevis`). | - No Comparison |
| 62 | VISUALS › PLAYER ESP | weapon esp<br><sub>`espweapon`</sub> | Toggles **weapon esp** (`espweapon`). | - No Comparison |
| 63 | VISUALS › PLAYER ESP | weapon transparency<br><sub>`espweapontransparency`</sub> | Sets the **weapon transparency** value (`espweapontransparency`). | - No Comparison |
| 64 | VISUALS › PLAYER ESP | weapon outline<br><sub>`espweaponoutline`</sub> | Toggles **weapon outline** (`espweaponoutline`). | - No Comparison |
| 65 | VISUALS › PLAYER ESP | weapon outline (visible)<br><sub>`espweaponoutlinevis`</sub> | Toggles **weapon outline (visible)** (`espweaponoutlinevis`). | - No Comparison |
| 66 | VISUALS › PLAYER ESP | skeleton esp<br><sub>`espskeleton`</sub> | Toggles **skeleton esp** (`espskeleton`). | - No Comparison |
| 67 | VISUALS › PLAYER ESP | skeleton transparency<br><sub>`espskeletontransparency`</sub> | Sets the **skeleton transparency** value (`espskeletontransparency`). | - No Comparison |
| 68 | VISUALS › PLAYER ESP | chams<br><sub>`espchams`</sub> | Toggles **chams** (`espchams`). | - No Comparison |
| 69 | VISUALS › PLAYER ESP | chams visible check<br><sub>`espchamsvisibleonly`</sub> | Toggles **chams visible check** (`espchamsvisibleonly`). | - No Comparison |
| 70 | VISUALS › PLAYER ESP | chams transparency<br><sub>`espchamstransparency`</sub> | Sets the **chams transparency** value (`espchamstransparency`). | - No Comparison |
| 71 | VISUALS › PLAYER ESP | chams material<br><sub>`espchams_material`</sub> | Chooses the **chams material** option (`espchams_material`). | - No Comparison |
| 72 | VISUALS › PLAYER ESP | highlight high kd (>5)<br><sub>`esp_high_kd_marker`</sub> | Toggles **highlight high kd (>5)** (`esp_high_kd_marker`). | - No Comparison |
| 73 | VISUALS › CORPSE ESP | enable esp<br><sub>`corpseespswitch`</sub> | Toggles **enable esp** (`corpseespswitch`). | - No Comparison |
| 74 | VISUALS › CORPSE ESP | show name<br><sub>`corpseespname`</sub> | Toggles **show name** (`corpseespname`). | - No Comparison |
| 75 | VISUALS › CORPSE ESP | show distance<br><sub>`corpseespdist`</sub> | Toggles **show distance** (`corpseespdist`). | - No Comparison |
| 76 | VISUALS › CORPSE ESP | outline (name + distance)<br><sub>`corpseespoutline`</sub> | Toggles **outline (name + distance)** (`corpseespoutline`). | - No Comparison |
| 77 | VISUALS › CROSSHAIR | cursorfont<br><sub>`cursorfont`</sub> | Chooses the **cursorfont** option (`cursorfont`). | - No Comparison |
| 78 | VISUALS › CROSSHAIR | enable crosshair<br><sub>`crosshairenable`</sub> | Toggles **enable crosshair** (`crosshairenable`). | - No Comparison |
| 79 | VISUALS › CROSSHAIR | speed<br><sub>`crosshairspeed`</sub> | Sets the **speed** value (`crosshairspeed`). | - No Comparison |
| 80 | VISUALS › CROSSHAIR | radius<br><sub>`crosshairradius`</sub> | Sets the **radius** value (`crosshairradius`). | - No Comparison |
| 81 | VISUALS › CROSSHAIR | thickness<br><sub>`crosshairthickness`</sub> | Sets the **thickness** value (`crosshairthickness`). | - No Comparison |
| 82 | VISUALS › CROSSHAIR | gap<br><sub>`crosshairgapsize`</sub> | Sets the **gap** value (`crosshairgapsize`). | - No Comparison |
| 83 | VISUALS › CROSSHAIR | math divide gap<br><sub>`crosshairenablegap`</sub> | Toggles **math divide gap** (`crosshairenablegap`). | - No Comparison |
| 84 | VISUALS › CROSSHAIR | outline<br><sub>`crosshairenableoutline`</sub> | Toggles **outline** (`crosshairenableoutline`). | - No Comparison |
| 85 | VISUALS › CROSSHAIR | resize animation<br><sub>`crosshairenableresize`</sub> | Toggles **resize animation** (`crosshairenableresize`). | - No Comparison |
| 86 | VISUALS › CROSSHAIR | dot<br><sub>`crosshairenabledot`</sub> | Toggles **dot** (`crosshairenabledot`). | - No Comparison |
| 87 | VISUALS › CROSSHAIR | sussy<br><sub>`crosshairenablenazi`</sub> | Toggles **sussy** (`crosshairenablenazi`). | - No Comparison |
| 88 | VISUALS › CROSSHAIR | rainbow<br><sub>`crosshairenablefaggot`</sub> | Toggles **rainbow** (`crosshairenablefaggot`). | - No Comparison |
| 89 | VISUALS › CROSSHAIR | text logo<br><sub>`crosshairtextLogo`</sub> | Toggles **text logo** (`crosshairtextLogo`). | - No Comparison |
| 90 | VISUALS › CROSSHAIR | text name<br><sub>`crosshairtextName`</sub> | Toggles **text name** (`crosshairtextName`). | - No Comparison |
| 91 | VISUALS › CROSSHAIR | logo fade offset<br><sub>`crosshairlogooffset`</sub> | Sets the **logo fade offset** value (`crosshairlogooffset`). | - No Comparison |
| 92 | VISUALS › WORLD | enable time changer<br><sub>`enabletimechanger`</sub> | Toggles **enable time changer** (`enabletimechanger`). | - No Comparison |
| 93 | VISUALS › WORLD | time changer<br><sub>`timechanger`</sub> | Sets the **time changer** value (`timechanger`). | - No Comparison |
| 94 | VISUALS › WORLD | enable ambient<br><sub>`ambientswitch`</sub> | Toggles **enable ambient** (`ambientswitch`). | - No Comparison |
| 95 | VISUALS › WORLD | no fog<br><sub>`fogswitch`</sub> | Toggles **no fog** (`fogswitch`). | - No Comparison |
| 96 | VISUALS › WORLD | no grass<br><sub>`grassswitch`</sub> | Toggles **no grass** (`grassswitch`). | - No Comparison |
| 97 | VISUALS › WORLD | custom muzzle flash<br><sub>`custommuzzleflash`</sub> | Toggles **custom muzzle flash** (`custommuzzleflash`). | - No Comparison |
| 98 | VISUALS › WORLD | no shadows<br><sub>`shadowswitch`</sub> | Toggles **no shadows** (`shadowswitch`). | - No Comparison |
| 99 | VISUALS › OTHER | fov enabled<br><sub>`fov_enabled`</sub> | Toggles **fov enabled** (`fov_enabled`). | - No Comparison |
| 100 | VISUALS › OTHER | zoom enabled<br><sub>`zoom_enabled`</sub> | Toggles **zoom enabled** (`zoom_enabled`). | - No Comparison |
| 101 | VISUALS › OTHER | zoom size<br><sub>`zoom_size`</sub> | Sets the **zoom size** value (`zoom_size`). | - No Comparison |
| 102 | VISUALS › OTHER | fov size<br><sub>`fov_size`</sub> | Sets the **fov size** value (`fov_size`). | - No Comparison |
| 103 | VISUALS › OTHER | no screen effects<br><sub>`noscreenfx`</sub> | Toggles **no screen effects** (`noscreenfx`). | - No Comparison |
| 104 | VISUALS › OTHER | remove muzzle flash<br><sub>`nomuzzleflash`</sub> | Toggles **remove muzzle flash** (`nomuzzleflash`). | - No Comparison |
| 105 | VISUALS › OTHER | hit / kill effect (stars)<br><sub>`killeffect`</sub> | Toggles **hit / kill effect (stars)** (`killeffect`). | - No Comparison |
| 106 | VISUALS › OTHER | hit effect stars amount<br><sub>`killeffect_amount`</sub> | Sets the **hit effect stars amount** value (`killeffect_amount`). | - No Comparison |
| 107 | VISUALS › OTHER | Hit Logs<br><sub>`hitlogs_enabled`</sub> | Toggles **Hit Logs** (`hitlogs_enabled`). | - No Comparison |
| 108 | VISUALS › OTHER | Hit Logs Font<br><sub>`hitlogs_font`</sub> | Chooses the **Hit Logs Font** option (`hitlogs_font`). | - No Comparison |
| 109 | VISUALS › OTHER | Hit Logs Text Size<br><sub>`hitlogs_size`</sub> | Sets the **Hit Logs Text Size** value (`hitlogs_size`). | - No Comparison |
| 110 | VISUALS › OTHER | Hit Logs Y Position<br><sub>`hitlogs_y`</sub> | Sets the **Hit Logs Y Position** value (`hitlogs_y`). | - No Comparison |
| 111 | VISUALS › INVENTORY | Inventory Checker<br><sub>`inventoryviewer`</sub> | Toggles **Inventory Checker** (`inventoryviewer`). | - No Comparison |
| 112 | VISUALS › INVENTORY | Show Full Inventory<br><sub>`inventoryviewer_full`</sub> | Toggles **Show Full Inventory** (`inventoryviewer_full`). | - No Comparison |
| 113 | VISUALS › INVENTORY | Show Inventory Value<br><sub>`inventoryviewer_value`</sub> | Toggles **Show Inventory Value** (`inventoryviewer_value`). | - No Comparison |
| 114 | VISUALS › INVENTORY | Inventory Check Corpse<br><sub>`inventoryviewer_corpse`</sub> | Toggles **Inventory Check Corpse** (`inventoryviewer_corpse`). | - No Comparison |
| 115 | VISUALS › INVENTORY | Enable Dragging<br><sub>`inventoryviewer_drag`</sub> | Toggles **Enable Dragging** (`inventoryviewer_drag`). | - No Comparison |
| 116 | VISUALS › INVENTORY | X Position<br><sub>`inventoryviewer_x`</sub> | Sets the **X Position** value (`inventoryviewer_x`). | - No Comparison |
| 117 | VISUALS › INVENTORY | Y Position<br><sub>`inventoryviewer_y`</sub> | Sets the **Y Position** value (`inventoryviewer_y`). | - No Comparison |
| 118 | VISUALS › INVENTORY | Icon Scale<br><sub>`inventoryviewer_scale`</sub> | Sets the **Icon Scale** value (`inventoryviewer_scale`). | - No Comparison |
| 119 | VISUALS › INVENTORY | Spacing<br><sub>`inventoryviewer_spacing`</sub> | Sets the **Spacing** value (`inventoryviewer_spacing`). | - No Comparison |
| 120 | VISUALS › INVENTORY | Refresh Delay<br><sub>`inventoryviewer_d`</sub> | Sets the **Refresh Delay** value (`inventoryviewer_d`). | - No Comparison |
| 121 | VISUALS › INVENTORY | Custom Colors<br><sub>`inv_custom_colors`</sub> | Toggles **Custom Colors** (`inv_custom_colors`). | - No Comparison |
| 122 | VISUALS › INVENTORY | Glow Intensity<br><sub>`inv_glow_intensity`</sub> | Sets the **Glow Intensity** value (`inv_glow_intensity`). | - No Comparison |
| 123 | VISUALS › INVENTORY | Items to Find<br><sub>`inv_item_finder`</sub> | Chooses the **Items to Find** option (`inv_item_finder`). | - No Comparison |
| 124 | VISUALS › INVENTORY | Enable Item Finder<br><sub>`inv_finder_enabled`</sub> | Toggles **Enable Item Finder** (`inv_finder_enabled`). | - No Comparison |
| 125 | VISUALS › INVENTORY | neon glow size<br><sub>`inv_finder_glow_size`</sub> | Sets the **neon glow size** value (`inv_finder_glow_size`). | - No Comparison |
| 126 | VISUALS › INVENTORY | Finder X Position<br><sub>`inv_finder_x`</sub> | Sets the **Finder X Position** value (`inv_finder_x`). | - No Comparison |
| 127 | VISUALS › INVENTORY | Finder Y Position<br><sub>`inv_finder_y`</sub> | Sets the **Finder Y Position** value (`inv_finder_y`). | - No Comparison |
| 128 | VISUALS › OTHER | X<br><sub>`viewmodel_x`</sub> | Sets the **X** value (`viewmodel_x`). | - No Comparison |
| 129 | VISUALS › OTHER | Y<br><sub>`viewmodel_y`</sub> | Sets the **Y** value (`viewmodel_y`). | - No Comparison |
| 130 | VISUALS › OTHER | Z<br><sub>`viewmodel_z`</sub> | Sets the **Z** value (`viewmodel_z`). | - No Comparison |
| 131 | VISUALS › OTHER | arm chams<br><sub>`ac`</sub> | Toggles **arm chams** (`ac`). | - No Comparison |
| 132 | VISUALS › OTHER | remove arms (viewmodel)<br><sub>`noarms`</sub> | Toggles **remove arms (viewmodel)** (`noarms`). | - No Comparison |
| 133 | VISUALS › OTHER | gun chams<br><sub>`gm`</sub> | Toggles **gun chams** (`gm`). | - No Comparison |
| 134 | VISUALS › OTHER | arm chams material<br><sub>`acm`</sub> | Chooses the **arm chams material** option (`acm`). | - No Comparison |
| 135 | VISUALS › OTHER | gun chams material<br><sub>`gcm`</sub> | Chooses the **gun chams material** option (`gcm`). | - No Comparison |
| 136 | VISUALS › OTHER | force render all players (3k max)<br><sub>`force_render`</sub> | Toggles **force render all players (3k max)** (`force_render`). | - No Comparison |
| 137 | MISC › CHARACTER | speedhack enabled<br><sub>`speedhack_enabled`</sub> | Toggles **speedhack enabled** (`speedhack_enabled`). | - No Comparison |
| 138 | MISC › CHARACTER | speed<br><sub>`speedhack_speed`</sub> | Sets the **speed** value (`speedhack_speed`). | - No Comparison |
| 139 | MISC › CHARACTER | third person<br><sub>`thirdperson_enabled`</sub> | Toggles **third person** (`thirdperson_enabled`). | - No Comparison |
| 140 | MISC › CHARACTER | distance<br><sub>`thirdperson_distance`</sub> | Sets the **distance** value (`thirdperson_distance`). | - No Comparison |
| 141 | MISC › CHARACTER | Jesus (walk on water)<br><sub>`jesus_walk_water`</sub> | Toggles **Jesus (walk on water)** (`jesus_walk_water`). | - No Comparison |
| 142 | MISC › MISC | target info panel<br><sub>`silentaim_indicator`</sub> | Toggles **target info panel** (`silentaim_indicator`). | - No Comparison |
| 143 | MISC › MISC | panel transparency<br><sub>`tipanel_transparency`</sub> | Sets the **panel transparency** value (`tipanel_transparency`). | - No Comparison |
| 144 | MISC › MISC | target line<br><sub>`silentaim_targetline`</sub> | Toggles **target line** (`silentaim_targetline`). | - No Comparison |
| 145 | MISC › MISC | panel X<br><sub>`tipanel_x`</sub> | Sets the **panel X** value (`tipanel_x`). | - No Comparison |
| 146 | MISC › MISC | panel Y<br><sub>`tipanel_y`</sub> | Sets the **panel Y** value (`tipanel_y`). | - No Comparison |
| 147 | MISC › MISC | custom hit sound<br><sub>`custom_hitsound_enable`</sub> | Toggles **custom hit sound** (`custom_hitsound_enable`). | - No Comparison |
| 148 | MISC › MISC | hit sound<br><sub>`custom_hitsound_select`</sub> | Chooses the **hit sound** option (`custom_hitsound_select`). | - No Comparison |
| 149 | MISC › MISC | hit sound volume<br><sub>`custom_hitsound_vol`</sub> | Sets the **hit sound volume** value (`custom_hitsound_vol`). | - No Comparison |
| 150 | MISC › MISC | custom gun sound<br><sub>`custom_gunsound_enable`</sub> | Toggles **custom gun sound** (`custom_gunsound_enable`). | - No Comparison |
| 151 | MISC › MISC | gun sound<br><sub>`custom_gunsound_select`</sub> | Chooses the **gun sound** option (`custom_gunsound_select`). | - No Comparison |
| 152 | MISC › MISC | gun sound volume<br><sub>`custom_gunsound_vol`</sub> | Sets the **gun sound volume** value (`custom_gunsound_vol`). | - No Comparison |
| 153 | MISC › MISC | hitmarker sounds volume<br><sub>`hitmarker_sounds_volume`</sub> | Sets the **hitmarker sounds volume** value (`hitmarker_sounds_volume`). | - No Comparison |
| 154 | MISC › MISC | unlock all skins (client)<br><sub>`unlock_all_skins`</sub> | Toggles **unlock all skins (client)** (`unlock_all_skins`). | - No Comparison |
| 155 | MISC › FLYHACK | flyhack enabled<br><sub>`flyhack_enabled`</sub> | Toggles **flyhack enabled** (`flyhack_enabled`). | - No Comparison |
| 156 | MISC › FLYHACK | speed<br><sub>`flyhack_speed`</sub> | Sets the **speed** value (`flyhack_speed`). | - No Comparison |
| 157 | MISC › FLYHACK | y speed<br><sub>`flyhack_y_speed`</sub> | Sets the **y speed** value (`flyhack_y_speed`). | - No Comparison |
| 158 | CONFIG › THEME CONFIG | show keybinds<br><sub>`keybindshoww`</sub> | Toggles **show keybinds** (`keybindshoww`). | Config › interface › **floating keybind list** toggle (`ovx_keybind_list`) shows the floating keybind list. |
| 159 | COMBAT › ANTI AIM | anti aim enabled<br><sub>`aa_enabled`</sub> | Toggles **anti aim enabled** (`aa_enabled`). | - No Comparison |
| 160 | COMBAT › ANTI AIM | anti aim mode<br><sub>`aa_mode`</sub> | Chooses the **anti aim mode** option (`aa_mode`). | - No Comparison |
| 161 | COMBAT › ANTI AIM | yaw offset<br><sub>`aa_yaw_offset`</sub> | Sets the **yaw offset** value (`aa_yaw_offset`). | - No Comparison |
| 162 | COMBAT › ANTI AIM | direction look changer (tilt)<br><sub>`aa_pitch_value`</sub> | Sets the **direction look changer (tilt)** value (`aa_pitch_value`). | - No Comparison |
| 163 | COMBAT › ANTI AIM | fake lag desync<br><sub>`fake_lag_enabled`</sub> | Toggles **fake lag desync** (`fake_lag_enabled`). | - No Comparison |
| 164 | COMBAT › ANTI AIM | fake lag interval<br><sub>`fake_lag_interval`</sub> | Sets the **fake lag interval** value (`fake_lag_interval`). | - No Comparison |
| 165 | COMBAT › ANTI AIM | visualize server pos<br><sub>`visualize_server_pos`</sub> | Toggles **visualize server pos** (`visualize_server_pos`). | - No Comparison |
| 166 | COMBAT › ANTI AIM | visualize transparency<br><sub>`visualize_transparency`</sub> | Sets the **visualize transparency** value (`visualize_transparency`). | - No Comparison |
| 167 | COMBAT › ANTI AIM | custom position offset<br><sub>`aa_custom_offset`</sub> | Toggles **custom position offset** (`aa_custom_offset`). | - No Comparison |
| 168 | COMBAT › ANTI AIM | offset radius<br><sub>`aa_custom_offset_radius`</sub> | Sets the **offset radius** value (`aa_custom_offset_radius`). | - No Comparison |
| 169 | COMBAT › ANTI AIM | floor clip<br><sub>`aa_floor_clip`</sub> | Toggles **floor clip** (`aa_floor_clip`). | - No Comparison |
| 170 | COMBAT › ANTI AIM | floor clip depth<br><sub>`aa_floor_clip_depth`</sub> | Sets the **floor clip depth** value (`aa_floor_clip_depth`). | - No Comparison |
| 171 | COMBAT › ANTI AIM | ug resolver (hold X)<br><sub>`ug_resolver`</sub> | Toggles **ug resolver (hold X)** (`ug_resolver`). | - No Comparison |
| 172 | COMBAT › ANTI AIM | ug resolver depth<br><sub>`ug_resolver_depth`</sub> | Sets the **ug resolver depth** value (`ug_resolver_depth`). | - No Comparison |
| 173 | COMBAT › TP KILL | neon glow size<br><sub>`tpkill_glow_size`</sub> | Sets the **neon glow size** value (`tpkill_glow_size`). | - No Comparison |
| 174 | COMBAT › TP KILL | show charge bar<br><sub>`tpkill_show_bar`</sub> | Toggles **show charge bar** (`tpkill_show_bar`). | - No Comparison |
| 175 | COMBAT › TP KILL | auto look at target<br><sub>`tpkill_autolook`</sub> | Toggles **auto look at target** (`tpkill_autolook`). | - No Comparison |
| 176 | COMBAT › TP KILL | auto triggerbot<br><sub>`tpkill_autotbot`</sub> | Toggles **auto triggerbot** (`tpkill_autotbot`). | - No Comparison |
| 177 | MISC › MOVEMENT | bunny hop<br><sub>`bunnyhop_enabled`</sub> | Toggles **bunny hop** (`bunnyhop_enabled`). | - No Comparison |
| 178 | MISC › MOVEMENT | jump power<br><sub>`bunnyhop_power`</sub> | Sets the **jump power** value (`bunnyhop_power`). | - No Comparison |
| 179 | MISC › MOVEMENT | no fall damage<br><sub>`no_fall`</sub> | Toggles **no fall damage** (`no_fall`). | - No Comparison |
| 180 | MISC › DETECTOR | mod detector<br><sub>`mod_detector`</sub> | Toggles **mod detector** (`mod_detector`). | - No Comparison |
| 181 | MISC › DETECTOR | cheater detector (requires mod detector)<br><sub>`cheat_detector`</sub> | Toggles **cheater detector (requires mod detector)** (`cheat_detector`). | - No Comparison |
| 182 | VISUALS › FREECAM | show distance esp<br><sub>`freecam_show_distance`</sub> | Toggles **show distance esp** (`freecam_show_distance`). | - No Comparison |
| 183 | VISUALS › FREECAM | Vis-Check From Real Character<br><sub>`freecam_vis_original`</sub> | Toggles **Vis-Check From Real Character** (`freecam_vis_original`). | - No Comparison |
| 184 | VISUALS › FREECAM | freecam speed<br><sub>`freecam_speed`</sub> | Sets the **freecam speed** value (`freecam_speed`). | - No Comparison |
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

198 controls, 9 of them have an OverTonight equivalent.

| # | Lucky location | Lucky feature | Lucky behaviour | OverTonight equivalent |
| --: | --- | --- | --- | --- |
| 1 | Settings › Settings | Rejoin<br><sub>`Watermark`</sub> | Runs the **Rejoin** action. | - No Comparison |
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
| 12 | Combat › Silent Aim | Silent Aim<br><sub>`sa_enabled`</sub> | Toggles **Silent Aim** (`sa_enabled`). | - No Comparison |
| 13 | Combat › Silent Aim | Aim Part<br><sub>`sa_hitreg`</sub> | Chooses the **Aim Part** option (`sa_hitreg`). | - No Comparison |
| 14 | Combat › Silent Aim | Randomize Hit Part<br><sub>`sa_random_part`</sub> | Toggles **Randomize Hit Part** (`sa_random_part`). | - No Comparison |
| 15 | Combat › Silent Aim | Instant Hit<br><sub>`sa_instant`</sub> | Toggles **Instant Hit** (`sa_instant`). | - No Comparison |
| 16 | Combat › Silent Aim | Wallbang<br><sub>`sa_wallbang`</sub> | Toggles **Wallbang** (`sa_wallbang`). | - No Comparison |
| 17 | Combat › Silent Aim | Manipulation<br><sub>`sa_corner`</sub> | Toggles **Manipulation** (`sa_corner`). | - No Comparison |
| 18 | Combat › Silent Aim | Manipulation Distance<br><sub>`sa_corner_dist`</sub> | Sets the **Manipulation Distance** value (`sa_corner_dist`). | - No Comparison |
| 19 | Combat › Silent Aim | Crosshair Status<br><sub>`sa_crosshairstat`</sub> | Toggles **Crosshair Status** (`sa_crosshairstat`). | - No Comparison |
| 20 | Combat › Silent Aim | Target AI<br><sub>`sa_npcaim`</sub> | Toggles **Target AI** (`sa_npcaim`). | - No Comparison |
| 21 | Combat › Silent Aim | Target Heli<br><sub>`sa_heliaim`</sub> | Toggles **Target Heli** (`sa_heliaim`). | - No Comparison |
| 22 | Combat › Silent Aim | Use FOV<br><sub>`sa_fov`</sub> | Toggles **Use FOV** (`sa_fov`). | - No Comparison |
| 23 | Combat › Silent Aim | Show FOV Circle<br><sub>`sa_fov_show`</sub> | Toggles **Show FOV Circle** (`sa_fov_show`). | - No Comparison |
| 24 | Combat › Silent Aim | FOV Outline Glow<br><sub>`sa_fov_outline`</sub> | Toggles **FOV Outline Glow** (`sa_fov_outline`). | - No Comparison |
| 25 | Combat › Silent Aim | FOV Size<br><sub>`sa_fov_size`</sub> | Sets the **FOV Size** value (`sa_fov_size`). | - No Comparison |
| 26 | Combat › Silent Aim | FOV Glow Intensity<br><sub>`sa_fov_glow`</sub> | Sets the **FOV Glow Intensity** value (`sa_fov_glow`). | - No Comparison |
| 27 | Combat › Options | Bullet Tracer<br><sub>`sa_tracer`</sub> | Toggles **Bullet Tracer** (`sa_tracer`). | - No Comparison |
| 28 | Combat › Options | Tracer Style<br><sub>`sa_tracer_style`</sub> | Chooses the **Tracer Style** option (`sa_tracer_style`). | - No Comparison |
| 29 | Combat › Options | Tracer Thickness<br><sub>`sa_tracer_thick`</sub> | Sets the **Tracer Thickness** value (`sa_tracer_thick`). | - No Comparison |
| 30 | Combat › Options | Tracer Lifetime<br><sub>`sa_tracer_life`</sub> | Sets the **Tracer Lifetime** value (`sa_tracer_life`). | - No Comparison |
| 31 | Combat › Options | Instant Equip<br><sub>`instant_equip`</sub> | Toggles **Instant Equip** (`instant_equip`). | - No Comparison |
| 32 | Combat › Options | Auto Shoot Packet<br><sub>`autoshoot_packet`</sub> | Toggles **Auto Shoot Packet** (`autoshoot_packet`). | - No Comparison |
| 33 | Combat › Options | Packet Prediction<br><sub>`packetpred_tog`</sub> | Toggles **Packet Prediction** (`packetpred_tog`). | - No Comparison |
| 34 | Combat › Options | Hitscan<br><sub>`packetscan_tog`</sub> | Toggles **Hitscan** (`packetscan_tog`). | - No Comparison |
| 35 | Combat › Options | Hitscan Walls<br><sub>`packetthruscan_tog`</sub> | Toggles **Hitscan Walls** (`packetthruscan_tog`). | - No Comparison |
| 36 | Combat › Options | Shoot Speed Mult<br><sub>`shootspeed_slider`</sub> | Sets the **Shoot Speed Mult** value (`shootspeed_slider`). | - No Comparison |
| 37 | Combat › Triggerbot | Enabled<br><sub>`triggerbot_on`</sub> | Toggles **Enabled** (`triggerbot_on`). | - No Comparison |
| 38 | Combat › Triggerbot | Shoot On Manipulated<br><sub>`triggerbot_manip`</sub> | Toggles **Shoot On Manipulated** (`triggerbot_manip`). | - No Comparison |
| 39 | Combat › Gun Mods | No Spread<br><sub>`gm_nospread`</sub> | Toggles **No Spread** (`gm_nospread`). | - No Comparison |
| 40 | Combat › Gun Mods | No Gun Bob<br><sub>`gm_nobob`</sub> | Toggles **No Gun Bob** (`gm_nobob`). | - No Comparison |
| 41 | Combat › Gun Mods | Instant Aim<br><sub>`gm_instantaim`</sub> | Toggles **Instant Aim** (`gm_instantaim`). | - No Comparison |
| 42 | Combat › Gun Mods | Force Auto<br><sub>`gm_forceauto`</sub> | Toggles **Force Auto** (`gm_forceauto`). | - No Comparison |
| 43 | Combat › Gun Mods | Rapid Fire<br><sub>`gm_rapidfire`</sub> | Toggles **Rapid Fire** (`gm_rapidfire`). | - No Comparison |
| 44 | Combat › Gun Mods | Rapid Fire Delay<br><sub>`gm_rapidfire_delay`</sub> | Sets the **Rapid Fire Delay** value (`gm_rapidfire_delay`). | - No Comparison |
| 45 | Combat › Gun Mods | Instant Mosin (R7)<br><sub>`gm_rapidr7`</sub> | Toggles **Instant Mosin (R7)** (`gm_rapidr7`). | - No Comparison |
| 46 | Combat › Gun Mods | No Recoil<br><sub>`gm_norecoil`</sub> | Toggles **No Recoil** (`gm_norecoil`). | - No Comparison |
| 47 | Combat › Anti Aim | Enabled<br><sub>`aa_enabled`</sub> | Toggles **Enabled** (`aa_enabled`). | - No Comparison |
| 48 | Combat › Anti Aim | Mode<br><sub>`aa_mode`</sub> | Chooses the **Mode** option (`aa_mode`). | - No Comparison |
| 49 | Combat › Anti Aim | Yaw Offset<br><sub>`aa_yaw`</sub> | Sets the **Yaw Offset** value (`aa_yaw`). | - No Comparison |
| 50 | Combat › Anti Aim | Pitch Tilt<br><sub>`aa_pitch`</sub> | Sets the **Pitch Tilt** value (`aa_pitch`). | - No Comparison |
| 51 | Combat › Anti Aim | Fake Lag<br><sub>`fakelag_on`</sub> | Toggles **Fake Lag** (`fakelag_on`). | - No Comparison |
| 52 | Combat › Anti Aim | Fake Lag Interval<br><sub>`fakelag_int`</sub> | Sets the **Fake Lag Interval** value (`fakelag_int`). | - No Comparison |
| 53 | Combat › Anti Aim | Resolve Desync<br><sub>`resolve_desync_tog`</sub> | Toggles **Resolve Desync** (`resolve_desync_tog`). | - No Comparison |
| 54 | Combat › Options | Visualize Server Pos<br><sub>`vis_server_pos`</sub> | Toggles **Visualize Server Pos** (`vis_server_pos`). | - No Comparison |
| 55 | Combat › Options | Visualize Transparency<br><sub>`vis_server_trans`</sub> | Sets the **Visualize Transparency** value (`vis_server_trans`). | - No Comparison |
| 56 | Combat › Options | Custom Offset<br><sub>`aa_cust_offset`</sub> | Toggles **Custom Offset** (`aa_cust_offset`). | - No Comparison |
| 57 | Combat › Options | Offset Radius<br><sub>`aa_cust_rad`</sub> | Sets the **Offset Radius** value (`aa_cust_rad`). | - No Comparison |
| 58 | Combat › Options | Floor Clip<br><sub>`aa_floor_clip`</sub> | Toggles **Floor Clip** (`aa_floor_clip`). | - No Comparison |
| 59 | Combat › Options | Floor Clip Depth<br><sub>`aa_floor_depth`</sub> | Sets the **Floor Clip Depth** value (`aa_floor_depth`). | - No Comparison |
| 60 | Combat › Options | UG Resolver (Hold X)<br><sub>`ug_resolver_tog`</sub> | Toggles **UG Resolver (Hold X)** (`ug_resolver_tog`). | - No Comparison |
| 61 | Combat › Options | UG Resolver Depth<br><sub>`ug_resolver_d`</sub> | Sets the **UG Resolver Depth** value (`ug_resolver_d`). | - No Comparison |
| 62 | Combat › TP Kill | TP Kill<br><sub>`tpkill_on`</sub> | Toggles **TP Kill** (`tpkill_on`). | - No Comparison |
| 63 | Combat › TP Kill | Show Charge Bar<br><sub>`tpkill_bar`</sub> | Toggles **Show Charge Bar** (`tpkill_bar`). | - No Comparison |
| 64 | Combat › Options | Height Offset<br><sub>`tpkill_h`</sub> | Sets the **Height Offset** value (`tpkill_h`). | - No Comparison |
| 65 | Combat › Options | Auto Look At Target<br><sub>`tpkill_autolook`</sub> | Toggles **Auto Look At Target** (`tpkill_autolook`). | - No Comparison |
| 66 | Combat › Options | Auto Triggerbot<br><sub>`tpkill_autotbot`</sub> | Toggles **Auto Triggerbot** (`tpkill_autotbot`). | - No Comparison |
| 67 | Visuals › Player ESP | Font<br><sub>`esp_font`</sub> | Chooses the **Font** option (`esp_font`). | - No Comparison |
| 68 | Visuals › Player ESP | Font Size<br><sub>`esp_fontsize`</sub> | Sets the **Font Size** value (`esp_fontsize`). | - No Comparison |
| 69 | Visuals › Player ESP | Force Render All<br><sub>`ov_forcerender`</sub> | Toggles **Force Render All** (`ov_forcerender`). | - No Comparison |
| 70 | Visuals › Player ESP | Infinite Range<br><sub>`esp_infinite`</sub> | Toggles **Infinite Range** (`esp_infinite`). | - No Comparison |
| 71 | Visuals › Player ESP | Enable ESP<br><sub>`esp_on`</sub> | Toggles **Enable ESP** (`esp_on`). | - No Comparison |
| 72 | Visuals › Player ESP | Box ESP<br><sub>`esp_box`</sub> | Toggles **Box ESP** (`esp_box`). | - No Comparison |
| 73 | Visuals › Player ESP | Box Fill<br><sub>`esp_boxfill`</sub> | Toggles **Box Fill** (`esp_boxfill`). | - No Comparison |
| 74 | Visuals › Player ESP | Name ESP<br><sub>`esp_name`</sub> | Toggles **Name ESP** (`esp_name`). | - No Comparison |
| 75 | Visuals › Player ESP | Health Bar<br><sub>`esp_health`</sub> | Toggles **Health Bar** (`esp_health`). | - No Comparison |
| 76 | Visuals › Player ESP | Distance<br><sub>`esp_dist`</sub> | Toggles **Distance** (`esp_dist`). | - No Comparison |
| 77 | Visuals › Player ESP | Text Outline<br><sub>`esp_dist_outline`</sub> | Toggles **Text Outline** (`esp_dist_outline`). | - No Comparison |
| 78 | Visuals › Player ESP | Weapon ESP<br><sub>`esp_weapon`</sub> | Toggles **Weapon ESP** (`esp_weapon`). | - No Comparison |
| 79 | Visuals › Player ESP | Skeleton<br><sub>`esp_skeleton`</sub> | Toggles **Skeleton** (`esp_skeleton`). | - No Comparison |
| 80 | Visuals › Player ESP | Chams<br><sub>`esp_chams`</sub> | Toggles **Chams** (`esp_chams`). | - No Comparison |
| 81 | Visuals › Player ESP | Chams Outline<br><sub>`esp_chams_outline`</sub> | Toggles **Chams Outline** (`esp_chams_outline`). | - No Comparison |
| 82 | Visuals › Player ESP | Chams Visible Only<br><sub>`esp_chams_vis`</sub> | Toggles **Chams Visible Only** (`esp_chams_vis`). | - No Comparison |
| 83 | Visuals › Player ESP | Chams Material<br><sub>`esp_chams_mat`</sub> | Chooses the **Chams Material** option (`esp_chams_mat`). | - No Comparison |
| 84 | Visuals › Player ESP | Rainbow Chams<br><sub>`esp_chams_rainbow`</sub> | Toggles **Rainbow Chams** (`esp_chams_rainbow`). | - No Comparison |
| 85 | Visuals › Player ESP | Pulse Chams<br><sub>`esp_chams_pulse`</sub> | Toggles **Pulse Chams** (`esp_chams_pulse`). | - No Comparison |
| 86 | Visuals › Player ESP | Visible Split Chams<br><sub>`esp_chams_split`</sub> | Toggles **Visible Split Chams** (`esp_chams_split`). | - No Comparison |
| 87 | Visuals › Player ESP | Health Color Chams<br><sub>`esp_chams_health`</sub> | Toggles **Health Color Chams** (`esp_chams_health`). | - No Comparison |
| 88 | Visuals › Player ESP | Outline Pulse Chams<br><sub>`esp_chams_outpulse`</sub> | Toggles **Outline Pulse Chams** (`esp_chams_outpulse`). | - No Comparison |
| 89 | Visuals › Player ESP | Strobe Chams<br><sub>`esp_chams_strobe`</sub> | Toggles **Strobe Chams** (`esp_chams_strobe`). | - No Comparison |
| 90 | Visuals › Player ESP | Team Color Chams<br><sub>`esp_chams_team`</sub> | Toggles **Team Color Chams** (`esp_chams_team`). | - No Comparison |
| 91 | Visuals › Player ESP | Chams Intensity (0=solid, 0.5=default, 1=fade)<br><sub>`esp_chams_intensity`</sub> | Sets the **Chams Intensity (0=solid, 0.5=default, 1=fade)** value (`esp_chams_intensity`). | - No Comparison |
| 92 | Visuals › Player ESP | Chams Saturation<br><sub>`esp_chams_sat`</sub> | Sets the **Chams Saturation** value (`esp_chams_sat`). | - No Comparison |
| 93 | Visuals › Options | Health Bar Thickness<br><sub>`esp_hthick`</sub> | Sets the **Health Bar Thickness** value (`esp_hthick`). | - No Comparison |
| 94 | Visuals › Options | Health Glow Size<br><sub>`esp_hglowsize`</sub> | Sets the **Health Glow Size** value (`esp_hglowsize`). | - No Comparison |
| 95 | Visuals › Corpse ESP | Enable<br><sub>`cesp_on`</sub> | Toggles **Enable** (`cesp_on`). | - No Comparison |
| 96 | Visuals › Corpse ESP | Show Name<br><sub>`cesp_name`</sub> | Toggles **Show Name** (`cesp_name`). | - No Comparison |
| 97 | Visuals › Corpse ESP | Show Distance<br><sub>`cesp_dist`</sub> | Toggles **Show Distance** (`cesp_dist`). | - No Comparison |
| 98 | Visuals › Corpse ESP | Outline<br><sub>`cesp_outline`</sub> | Toggles **Outline** (`cesp_outline`). | - No Comparison |
| 99 | Misc › Crosshair | Enable<br><sub>`ch_on`</sub> | Toggles **Enable** (`ch_on`). | - No Comparison |
| 100 | Misc › Crosshair | Speed<br><sub>`ch_speed`</sub> | Sets the **Speed** value (`ch_speed`). | - No Comparison |
| 101 | Misc › Crosshair | Radius<br><sub>`ch_radius`</sub> | Sets the **Radius** value (`ch_radius`). | - No Comparison |
| 102 | Misc › Crosshair | Thickness<br><sub>`ch_thick`</sub> | Sets the **Thickness** value (`ch_thick`). | - No Comparison |
| 103 | Misc › Crosshair | Gap<br><sub>`ch_gap`</sub> | Sets the **Gap** value (`ch_gap`). | - No Comparison |
| 104 | Misc › Inventory | Inventory Checker<br><sub>`inv_on`</sub> | Toggles **Inventory Checker** (`inv_on`). | - No Comparison |
| 105 | Misc › Inventory | Show Full Inventory<br><sub>`inv_full`</sub> | Toggles **Show Full Inventory** (`inv_full`). | - No Comparison |
| 106 | Misc › Inventory | Show Value<br><sub>`inv_value`</sub> | Toggles **Show Value** (`inv_value`). | - No Comparison |
| 107 | Misc › Inventory | Check Corpse<br><sub>`inv_corpse`</sub> | Toggles **Check Corpse** (`inv_corpse`). | - No Comparison |
| 108 | Misc › Inventory | Enable Dragging<br><sub>`inv_drag`</sub> | Toggles **Enable Dragging** (`inv_drag`). | - No Comparison |
| 109 | Misc › Inventory | Size<br><sub>`inv_scale`</sub> | Sets the **Size** value (`inv_scale`). | - No Comparison |
| 110 | Misc › Item Finder | Items To Find<br><sub>`inv_finder_item`</sub> | Chooses the **Items To Find** option (`inv_finder_item`). | - No Comparison |
| 111 | Misc › Item Finder | Enable Item Finder<br><sub>`inv_finder_on`</sub> | Toggles **Enable Item Finder** (`inv_finder_on`). | - No Comparison |
| 112 | Misc › Item Finder | Glow Size<br><sub>`inv_finder_glow`</sub> | Sets the **Glow Size** value (`inv_finder_glow`). | - No Comparison |
| 113 | Misc › Item Finder | Finder X Position<br><sub>`inv_finder_x`</sub> | Sets the **Finder X Position** value (`inv_finder_x`). | - No Comparison |
| 114 | Misc › Item Finder | Finder Y Position<br><sub>`inv_finder_y`</sub> | Sets the **Finder Y Position** value (`inv_finder_y`). | - No Comparison |
| 115 | Misc › Lighting | Time Changer<br><sub>`w_timeon`</sub> | Toggles **Time Changer** (`w_timeon`). | - No Comparison |
| 116 | Misc › Lighting | Time<br><sub>`w_time`</sub> | Sets the **Time** value (`w_time`). | - No Comparison |
| 117 | Misc › Lighting | Ambient<br><sub>`w_ambient`</sub> | Toggles **Ambient** (`w_ambient`). | - No Comparison |
| 118 | Misc › Lighting | No Fog<br><sub>`w_nofog`</sub> | Toggles **No Fog** (`w_nofog`). | - No Comparison |
| 119 | Misc › Lighting | No Grass<br><sub>`w_nograss`</sub> | Toggles **No Grass** (`w_nograss`). | - No Comparison |
| 120 | Misc › Lighting | No Clouds<br><sub>`w_noclouds`</sub> | Toggles **No Clouds** (`w_noclouds`). | - No Comparison |
| 121 | Misc › Lighting | Custom Skybox<br><sub>`w_skybox`</sub> | Chooses the **Custom Skybox** option (`w_skybox`). | - No Comparison |
| 122 | Misc › Lighting | No Shadows<br><sub>`w_noshadow`</sub> | Toggles **No Shadows** (`w_noshadow`). | - No Comparison |
| 123 | Misc › Lighting | No Leafs<br><sub>`w_noleafs`</sub> | Toggles **No Leafs** (`w_noleafs`). | - No Comparison |
| 124 | Misc › Lighting | Extreme Potato Mode<br><sub>`ov_potato`</sub> | Toggles **Extreme Potato Mode** (`ov_potato`). | - No Comparison |
| 125 | Visuals › Objects | Show Extractions<br><sub>`w_extractions`</sub> | Toggles **Show Extractions** (`w_extractions`). | - No Comparison |
| 126 | Visuals › Objects | Show Cars<br><sub>`w_caresp`</sub> | Toggles **Show Cars** (`w_caresp`). | - No Comparison |
| 127 | Misc › Camera/Effects | FOV Override<br><sub>`ov_fov`</sub> | Toggles **FOV Override** (`ov_fov`). | - No Comparison |
| 128 | Misc › Camera/Effects | FOV Size<br><sub>`ov_fovsize`</sub> | Sets the **FOV Size** value (`ov_fovsize`). | - No Comparison |
| 129 | Misc › Camera/Effects | Zoom<br><sub>`ov_zoom`</sub> | Toggles **Zoom** (`ov_zoom`). | - No Comparison |
| 130 | Misc › Camera/Effects | Zoom Size<br><sub>`ov_zoomsize`</sub> | Sets the **Zoom Size** value (`ov_zoomsize`). | - No Comparison |
| 131 | Misc › Camera/Effects | No Screen Effects<br><sub>`ov_noscreenfx`</sub> | Toggles **No Screen Effects** (`ov_noscreenfx`). | - No Comparison |
| 132 | Misc › Camera/Effects | Remove Muzzle Flash<br><sub>`ov_nomuzzle`</sub> | Toggles **Remove Muzzle Flash** (`ov_nomuzzle`). | - No Comparison |
| 133 | Misc › Camera/Effects | Hit/Kill Effect<br><sub>`killeffect`</sub> | Toggles **Hit/Kill Effect** (`killeffect`). | - No Comparison |
| 134 | Misc › Camera/Effects | Hit Effect Stars<br><sub>`killeffect_amount`</sub> | Sets the **Hit Effect Stars** value (`killeffect_amount`). | - No Comparison |
| 135 | Misc › Hit Logs | Hit Logs<br><sub>`hl_on`</sub> | Toggles **Hit Logs** (`hl_on`). | - No Comparison |
| 136 | Misc › Hit Logs | Font<br><sub>`hl_font`</sub> | Chooses the **Font** option (`hl_font`). | - No Comparison |
| 137 | Misc › Hit Logs | Text Size<br><sub>`hl_size`</sub> | Sets the **Text Size** value (`hl_size`). | - No Comparison |
| 138 | Misc › Hit Logs | Y Position<br><sub>`hl_y`</sub> | Sets the **Y Position** value (`hl_y`). | - No Comparison |
| 139 | Misc › Viewmodel | X Offset<br><sub>`vm_x`</sub> | Sets the **X Offset** value (`vm_x`). | - No Comparison |
| 140 | Misc › Viewmodel | Y Offset<br><sub>`vm_y`</sub> | Sets the **Y Offset** value (`vm_y`). | - No Comparison |
| 141 | Misc › Viewmodel | Z Offset<br><sub>`vm_z`</sub> | Sets the **Z Offset** value (`vm_z`). | - No Comparison |
| 142 | Visuals › Chams | Arm Chams<br><sub>`vm_armchams`</sub> | Toggles **Arm Chams** (`vm_armchams`). | - No Comparison |
| 143 | Visuals › Chams | Arm Material<br><sub>`vm_armmat`</sub> | Chooses the **Arm Material** option (`vm_armmat`). | - No Comparison |
| 144 | Visuals › Chams | Gun Chams<br><sub>`vm_gunchams`</sub> | Toggles **Gun Chams** (`vm_gunchams`). | - No Comparison |
| 145 | Visuals › Chams | Gun Material<br><sub>`vm_gunmat`</sub> | Chooses the **Gun Material** option (`vm_gunmat`). | - No Comparison |
| 146 | Visuals › Chams | Unlock All Skins<br><sub>`vm_unlockskins`</sub> | Toggles **Unlock All Skins** (`vm_unlockskins`). | - No Comparison |
| 147 | Misc › Freecam | Freecam<br><sub>`fc_on`</sub> | Toggles **Freecam** (`fc_on`). | - No Comparison |
| 148 | Misc › Freecam | Speed<br><sub>`fc_speed`</sub> | Sets the **Speed** value (`fc_speed`). | - No Comparison |
| 149 | Misc › Character | Speedhack<br><sub>`mv_speed`</sub> | Toggles **Speedhack** (`mv_speed`). | - No Comparison |
| 150 | Misc › Character | Speed<br><sub>`mv_speedval`</sub> | Sets the **Speed** value (`mv_speedval`). | - No Comparison |
| 151 | Misc › Character | Third Person<br><sub>`mv_thirdperson`</sub> | Toggles **Third Person** (`mv_thirdperson`). | - No Comparison |
| 152 | Misc › Character | 3P Distance<br><sub>`mv_tpdist`</sub> | Sets the **3P Distance** value (`mv_tpdist`). | - No Comparison |
| 153 | Misc › Character | No Fall Damage<br><sub>`mv_nofall`</sub> | Toggles **No Fall Damage** (`mv_nofall`). | - No Comparison |
| 154 | Misc › Character | Run On Water<br><sub>`mv_water`</sub> | Toggles **Run On Water** (`mv_water`). | - No Comparison |
| 155 | Misc › Character | Remove Mines<br><sub>`mv_removemines`</sub> | Toggles **Remove Mines** (`mv_removemines`). | - No Comparison |
| 156 | Misc › Fly Hack | Fly Hack<br><sub>`fly_on`</sub> | Toggles **Fly Hack** (`fly_on`). | - No Comparison |
| 157 | Misc › Fly Hack | Speed<br><sub>`fly_speed`</sub> | Sets the **Speed** value (`fly_speed`). | - No Comparison |
| 158 | Misc › Fly Hack | Y Speed<br><sub>`fly_yspeed`</sub> | Sets the **Y Speed** value (`fly_yspeed`). | - No Comparison |
| 159 | Misc › Custom Sounds | Custom Hit Sound<br><sub>`snd_hs_on`</sub> | Toggles **Custom Hit Sound** (`snd_hs_on`). | - No Comparison |
| 160 | Misc › Custom Sounds | Hit Sound<br><sub>`snd_hs_pick`</sub> | Chooses the **Hit Sound** option (`snd_hs_pick`). | - No Comparison |
| 161 | Misc › Custom Sounds | Hit Volume<br><sub>`snd_hs_vol`</sub> | Sets the **Hit Volume** value (`snd_hs_vol`). | - No Comparison |
| 162 | Misc › Custom Sounds | Test Hit Sound<br><sub>`snd_hs_test`</sub> | Runs the **Test Hit Sound** action. | - No Comparison |
| 163 | Misc › Custom Sounds | Custom Gun Sound<br><sub>`snd_gs_on`</sub> | Toggles **Custom Gun Sound** (`snd_gs_on`). | - No Comparison |
| 164 | Misc › Custom Sounds | Gun Sound<br><sub>`snd_gs_pick`</sub> | Chooses the **Gun Sound** option (`snd_gs_pick`). | - No Comparison |
| 165 | Misc › Custom Sounds | Gun Volume<br><sub>`snd_gs_vol`</sub> | Sets the **Gun Volume** value (`snd_gs_vol`). | - No Comparison |
| 166 | Misc › Custom Sounds | Test Gun Sound<br><sub>`snd_gs_test`</sub> | Runs the **Test Gun Sound** action. | - No Comparison |
| 167 | Misc › Detection | Mod Detector<br><sub>`det_mod`</sub> | Toggles **Mod Detector** (`det_mod`). | - No Comparison |
| 168 | Misc › Detection | Cheater Detector<br><sub>`det_cheat`</sub> | Toggles **Cheater Detector** (`det_cheat`). | - No Comparison |
| 169 | Settings › Settings | Menu Keybind<br><sub>`MenuKeybind`</sub> | Labels **Menu Keybind** (`MenuKeybind`). | Combat › keybinds › **toggle menu** keybind (`ovx_bind_menu`, default `Insert`) shows or hides the whole window. |
| 170 | Combat › Options | Tracer Pulse<br><sub>`sa_tracer_color2`</sub> | Labels **Tracer Pulse** (`sa_tracer_color2`). | - No Comparison |
| 171 | Visuals › Options | Health Top<br><sub>`esp_htop`</sub> | Labels **Health Top** (`esp_htop`). | - No Comparison |
| 172 | Visuals › Options | Health Bottom<br><sub>`esp_hbottom`</sub> | Labels **Health Bottom** (`esp_hbottom`). | - No Comparison |
| 173 | Misc › Hit Logs | Invalid Color<br><sub>`hl_invcol`</sub> | Labels **Invalid Color** (`hl_invcol`). | - No Comparison |
| 174 | Combat › Silent Aim | sa_fov_color<br><sub>`sa_fov_color`</sub> | Picks the colour of **sa_fov_color** (`sa_fov_color`). | - No Comparison |
| 175 | Combat › Options | sa_tracer_color<br><sub>`sa_tracer_color`</sub> | Picks the colour of **sa_tracer_color** (`sa_tracer_color`). | - No Comparison |
| 176 | Combat › Options | sa_tracer_color2<br><sub>`sa_tracer_color2`</sub> | Picks the colour of **sa_tracer_color2** (`sa_tracer_color2`). | - No Comparison |
| 177 | Combat › Options | vis_server_color<br><sub>`vis_server_color`</sub> | Picks the colour of **vis_server_color** (`vis_server_color`). | - No Comparison |
| 178 | Visuals › Player ESP | esp_boxcol<br><sub>`esp_boxcol`</sub> | Picks the colour of **esp_boxcol** (`esp_boxcol`). | - No Comparison |
| 179 | Visuals › Player ESP | esp_boxfillcol<br><sub>`esp_boxfillcol`</sub> | Picks the colour of **esp_boxfillcol** (`esp_boxfillcol`). | - No Comparison |
| 180 | Visuals › Player ESP | esp_namecol<br><sub>`esp_namecol`</sub> | Picks the colour of **esp_namecol** (`esp_namecol`). | - No Comparison |
| 181 | Visuals › Player ESP | esp_distcol<br><sub>`esp_distcol`</sub> | Picks the colour of **esp_distcol** (`esp_distcol`). | - No Comparison |
| 182 | Visuals › Player ESP | esp_dist_outcol<br><sub>`esp_dist_outcol`</sub> | Picks the colour of **esp_dist_outcol** (`esp_dist_outcol`). | - No Comparison |
| 183 | Visuals › Player ESP | esp_wpcol<br><sub>`esp_wpcol`</sub> | Picks the colour of **esp_wpcol** (`esp_wpcol`). | - No Comparison |
| 184 | Visuals › Player ESP | esp_skelcol<br><sub>`esp_skelcol`</sub> | Picks the colour of **esp_skelcol** (`esp_skelcol`). | - No Comparison |
| 185 | Visuals › Player ESP | esp_chamscol<br><sub>`esp_chamscol`</sub> | Picks the colour of **esp_chamscol** (`esp_chamscol`). | - No Comparison |
| 186 | Visuals › Player ESP | esp_chamsoutcol<br><sub>`esp_chamsoutcol`</sub> | Picks the colour of **esp_chamsoutcol** (`esp_chamsoutcol`). | - No Comparison |
| 187 | Visuals › Player ESP | esp_chams_occ_col<br><sub>`esp_chams_occ_col`</sub> | Picks the colour of **esp_chams_occ_col** (`esp_chams_occ_col`). | - No Comparison |
| 188 | Visuals › Options | esp_htop<br><sub>`esp_htop`</sub> | Picks the colour of **esp_htop** (`esp_htop`). | - No Comparison |
| 189 | Visuals › Options | esp_hbottom<br><sub>`esp_hbottom`</sub> | Picks the colour of **esp_hbottom** (`esp_hbottom`). | - No Comparison |
| 190 | Visuals › Corpse ESP | cesp_col<br><sub>`cesp_col`</sub> | Picks the colour of **cesp_col** (`cesp_col`). | - No Comparison |
| 191 | Visuals › Corpse ESP | cesp_outcol<br><sub>`cesp_outcol`</sub> | Picks the colour of **cesp_outcol** (`cesp_outcol`). | - No Comparison |
| 192 | Misc › Crosshair | ch_col<br><sub>`ch_col`</sub> | Picks the colour of **ch_col** (`ch_col`). | - No Comparison |
| 193 | Misc › Item Finder | inv_finder_col<br><sub>`inv_finder_col`</sub> | Picks the colour of **inv_finder_col** (`inv_finder_col`). | - No Comparison |
| 194 | Misc › Lighting | w_ambcol1<br><sub>`w_ambcol1`</sub> | Picks the colour of **w_ambcol1** (`w_ambcol1`). | - No Comparison |
| 195 | Misc › Hit Logs | hl_valcol<br><sub>`hl_valcol`</sub> | Picks the colour of **hl_valcol** (`hl_valcol`). | - No Comparison |
| 196 | Misc › Hit Logs | hl_invcol<br><sub>`hl_invcol`</sub> | Picks the colour of **hl_invcol** (`hl_invcol`). | - No Comparison |
| 197 | Visuals › Chams | vm_armcol<br><sub>`vm_armcol`</sub> | Picks the colour of **vm_armcol** (`vm_armcol`). | - No Comparison |
| 198 | Visuals › Chams | vm_guncol<br><sub>`vm_guncol`</sub> | Picks the colour of **vm_guncol** (`vm_guncol`). | - No Comparison |

## Totals

* Controls compared: **947**
* With an OverTonight equivalent: **39**
* Without one (`- No Comparison`): **908**

## Shortlist of gaps (every `- No Comparison` row, grouped)

Nothing here is implemented yet. This is the list the next feature round should be chosen from.

### backtrack.tech v1.7c (project_delta)

* **Settings** — `Contrast`, `Low`, `High`, `Inline`, `Outline`, `Text Color`, `Text Outline Color`, `Glow`, `Tweening Style`, `Tweening Direction`, `Tweening Time`, `Custom Watermark Text`, `Custom Watermark`, `Clear Output`, `Override Keybind`, `(unnamed control)`, `Override Value`, `Copy`, `Paste`
* **Settings › Accessibility** — `(unnamed control)`, `Aero Snap`, `Click Sound Style`, `Click Sound Volume`
* **Settings › Other** — `Animation Frequency`, `Animation Speed`, `Blur Size`, `FPS Cap`, `Copy JobId`, `Copy PlaceId`, `Copy Join Script`, `Rejoin Server`
* **Players › ESP** — `ESP Enabled`, `Render Distance`, `(unnamed control)`, `Bounding Box`, `Color`, `Gradient Top`, `Gradient Bottom`, `Render Outline`, `Outline Color`, `Glow`, `Fill`, `Health Bar`, `Color 1`, `Color 2`, `Color 3`, `Background`, `Health Flag`, `Damaged Only`, `Position`, `Font`, `Text Color`, `Gradient Layers`, `Thickness`, `Animate`, `Easing Style`, `Direction`, `Name`, `Distance`, `Weapon`, `Icon`, `Image Color`, `Size`, `Sampling`, `KD`, `Invisible`, `Desyncing`, `Threshold`, `Visible`, `Flag Font`, `Chams`, `Cham Color`, `Glow Chams`, `Type`, `Intensity`, `Highlight Chams`, `Fill Color`
* **Combat › Aiming** — `Silent Aim`, `Aim Assist`, `Auto Shoot`, `Wall Check`, `Dead Check`, `Distance Check`, `Use FOV`, `FOV Radius`, `Hitchance`, `Hitboxes`
* **Combat › Silent Aim Options** — `Force Hit`
* **Combat** — `Force Hit`, `Target Friendlies`, `Prioritize Enemies`, `Target Sorting Type`, `Target Players`, `Target AI`, `Target MI24V Helicopter`, `Target MI24V`, `Silent Aim`, `Smoothing`, `Aim Assist`, `Scan Rate`, `Auto Shoot`, `Wall Check`, `Dead Check`, `Distance Check`, `Use FOV`, `Animate`, `indicator_time`, `Easing Style`, `Direction`, `High`, `Low`, `Attachment Color`, `Stack Color`, `Item Name Color`, `Amount Color`, `Inventory Sections`, `Delay`, `Inventory Viewer`, `Outline`, `Outline Color`, `FOV Fill`, `Gradient Color Left`, `Gradient Color Right`, `Glow`, `Spin`, `(unnamed control)`, `Thickness`, `Gradient Color Mouse`, `Gradient Color Target`, `Volume`, `Pitch`, `Texture Speed`, `Randomize Curve`, `Curve Close`, `Curve Far`, `Curve Segments`, `Width`, `Lifetime`, `Color 1`, `Color 2`, `Image`, `Instance Color`, `Rate`, `VFX Color`, `Double Tap`, `Server Desync Resolver`, `Stream Async`, `Sit on Resolve`, `Timeout`, `Method`, `Underground Resolver`, `Sky Peek`, `TP Peek`
* **Combat › Aim Assist Options** — `Method`
* **Combat › Auto Shoot Options** — `Delay`
* **Combat › Distance Check Options** — `Maximum Distance`
* **Combat › Visualization** — `Target Indicator`, `Inventory Viewer`, `Enable FOV`, `Enable Snapline`, `Override Headshot Hitsound`, `Override Body Hitsound`, `Override Killsound`, `Override Shoot Sound`, `Bullet Tracers`, `Hitmarkers`, `Bullet Impacts`, `Hit VFX`
* **Combat › Indicator Options** — `Delay`
* **Combat › Inventory Viewer Options** — `Colors`, `Section Title Color`
* **Combat › FOV Options** — `Thickness`
* **Combat › Snapline Options** — `Outline`
* **Combat › Hitsound Options** — `Sound`
* **Combat › Killsound Options** — `Sound`
* **Combat › Shoot Sound Options** — `Type`
* **Combat › Bullet Tracer Options** — `Texture`
* **Combat › Hitmarker Options** — `Outline`
* **Combat › Bullet Impact Options** — `Material`
* **Combat › Hit VFX Options** — `Particles`
* **Combat › Weapon Modifications** — `Instant Aim`, `Instant Bullet`, `Instant Equip`, `Instant Lean`, `No Bobbing`, `No Recoil`, `No Sway`, `Remove Muzzle Effects`, `Remove Obstructions`, `Remove Sprinting Animation`, `Remove Spread`, `Unlock Firemodes`, `Double Tap`, `Rapid Fire`, `Rapid Knife`
* **Combat › Rapid Fire Options** — `Fire Rate`
* **Combat › Rapid Knife Options** — `Swing Rate`
* **Combat › Other** — `Server Desync Resolver`, `Stream Sync`, `Sit on Resolve`, `Underground Resolver`, `Sky Peek`, `TP Peek`
* **Combat › Underground Resolver Options** — `Depth`
* **Combat › Sky Peek Options** — `Height`
* **Combat › TP Peek Options** — `Height`
* **Players** — `ESP Enabled`, `Other ESP`, `Exits`, `Outline Color`, `Icon`, `Image Color`, `Distance`, `Font`, `Text Color`, `Vehicles`, `Corpses`, `Local Corpse`, `Dropped Items`, `MI24V Helicopter`
* **Players › ESP Options** — `Render Distance`
* **Players › Exit Options** — `Render Outline`
* **Players › Vehicle Options** — `Render Outline`
* **Players › Corpse Options** — `Render Outline`
* **Players › Dropped Item Options** — `Render Outline`
* **Players › Heli Options** — `Render Outline`
* **Players › Options** — `Bounding Type`, `Dynamic Padding`, `Static Width`, `Static Height`, `Display Measurement Unit`, `Measurement Unit`, `Font Case`, `Update Rate`, `Test Healthbar Animation`
* **Misc › Movement** — `Flyhack`, `Long Jump`, `Speedhack`, `Jumphack`, `Gravity`, `Max Slope Angle`, `Bunnyhop`, `Remove Fall Damage`
* **Misc › Flyhack Options** — `Horizontal Speed`
* **Misc** — `Vertical Speed`, `Speed Multiplier`, `Flyhack`, `Upward Force`, `Cooldown`, `Long Jump`, `Speedhack`, `Jumphack`, `Gravity`, `Bunnyhop`, `Remove Fall Damage`, `Jesus`, `No Drown`, `No Water Physics`, `Multi Use`, `Range`, `Pickup Aura`, `Trash Talk`, `Position Spoofer`, `Spin Roll`, `(unnamed control)`, `Spin Pitch`, `Spin Yaw`, `Rotation Spoofer`, `Time Position`, `Speed`, `Animation`, `Custom Pitch`, `Type`, `Instance Color`
* **Misc › Long Jump Options** — `Forward Force`
* **Misc › Speedhack Options** — `Speed`
* **Misc › Jumphack Options** — `Height`
* **Misc › Gravity Options** — `Gravity`, `Slope Angle`
* **Misc › Local** — `Jesus`, `No Drown`, `No Water Physics`, `Multi Use`, `Pickup Aura`
* **Misc › Multi Use Options** — `Times`
* **Misc › Pickup Aura Options** — `Scan Interval`
* **Misc › Chat** — `Trash Talk`, `Trash Talk Type`
* **Misc › Replication** — `Position Spoofer`, `X Offset`, `Y Offset`, `Z Offset`, `Rotation Spoofer`, `Roll`, `Pitch`, `Yaw`, `Play Animation`, `Custom Pitch`, `pitch_value`
* **Misc › Rotation Spoofer Options** — `Spin Roll`
* **Misc › Animation Options** — `animation_id`
* **Misc › Visualization** — `Visualize Server Position`, `Third Person Only`, `Tween Position`, `Animate`
* **Misc › Cham Options** — `Glow Intensity`
* **Misc › Exploits** — `Reset Character`, `Detonation Mode`, `Explode Landmines`, `UAZ Spawn Type`, `Spawn UAZ`, `Traders`, `Teleport Traders`, `Unlock Traders`, `Sort Inventory`, `Sort Vault`
* **Visuals › World** — `Remove Grass`, `Remove Foliage`, `Remove Trees`, `(unnamed control)`
* **Visuals** — `(unnamed control)`, `Ambient Color`, `Outdoor Ambient Color`, `Offset`, `Color`, `Decay`, `Size`, `Threshold`, `Override Viewmodel`, `Apply Highlight`, `Instance Fill Color`, `Instance Outline Color`, `Fill Transparency Multiplier`, `Outline Transparency Multiplier`, `Override Weapon`, `Instance Color`, `Override Arms`, `Override Viewmodel Offset`, `Y Offset`, `Z Offset`, `Third Person`, `Visualize Pitch`, `Self Chams`, `Remove Clothing`, `Aspect Ratio`, `Horizontal`, `Override FOV`, `FOV Value`, `Enable Removals`, `Removals`, `Override Whiz Volume`, `Look Indicator`, `Text Color`, `Outline Color`, `Spoof Client Data`, `Enable Crosshair`, `Outer Gradient Color`, `Inner Gradient Color`, `Outline`, `Position`, `Gap`, `Length`, `Width`, `Rotation`, `Spin`, `Spin Speed`, `Resize`, `Value`, `Animate Gap`, `Speed`, `Volume`, `Flashing`, `Duration`, `Display Hours Played`
* **Visuals › Lighting** — `Override Ambient`, `Override Brightness`, `Brightness`, `Override Clock Time`, `Clock Time`, `Override Fog`, `Override Fog Colors`, `Override Glare`, `Override Haze`, `Override Bloom`
* **Visuals › Fog Options** — `Density`
* **Visuals › Glare Options** — `Glare`
* **Visuals › Haze Options** — `Haze`
* **Visuals › Bloom Options** — `Intensity`
* **Visuals › Viewmodel Options** — `Remove Clothing`
* **Visuals › Weapon Options** — `Weapon Material`
* **Visuals › Arm Options** — `Arms Material`
* **Visuals › Offset Options** — `X Offset`
* **Visuals › Third Person Options** — `Distance`
* **Visuals › Self Cham Options** — `Material`
* **Visuals › Aspect Ratio Options** — `Vertical`
* **Visuals › Data Options** — `Server Info Elements`
* **Visuals › Animation Options** — `Animate Length`
* **Visuals › Notifiers** — `Report Notifications`, `Show Current Reports`, `Enable Join Notifications`, `Enable Leave Notifications`, `Flashing Notifications`, `Flare Calls`, `Supply Drops`
* **Visuals › Report Notification Options** — `Sound`
* **Visuals › Join Notification Options** — `Display KD`
* **Visuals › Leave Notification Options** — `Duration`
### Pin.Reta development build

* **COMBAT › GUN MODS** — `rapid fire`, `rapid fire delay`, `no recoil`, `no spread`, `no gun bob`, `instant aim`, `unlock firemodes`
* **COMBAT › SILENT AIM** — `silent aim`, `instant hit`, `wallbang`, `manipulation`, `manipulation distance`, `crosshair target status`, `status bar width`, `status bar height`, `status bar offset`, `target AI`, `target heli`, `resolve desync`, `silentaim_hitreg`, `randomize hit part`, `lift enemy hitboxes`, `lift height`, `bullet tracer`, `silentaim_tracer_style`, `tracer thickness`, `tracer lifetime`, `use fov`, `instant equip`
* **COMBAT › TRIGGER BOT** — `enabled`, `shoot on manipulated`
* **COMBAT › SILENT AIM / DEPENDENCIES** — `show fov`, `fov outline`, `target fov`, `glow intensity`
* **VISUALS › PLAYER ESP** — `espfont`, `esp font size`, `infinite range`, `enable esp`, `box esp`, `box fill`, `box outline`, `box outline (visible)`, `box transparency`, `box outline transparency`, `box fill transparency`, `name esp`, `name transparency`, `name outline`, `name outline (visible)`, `health esp`, `health bar thickness`, `health glow size`, `display name esp`, `display name transparency`, `display name outline`, `display name outline (visible)`, `distance esp`, `distance transparency`, `distance outline`, `distance outline (visible)`, `weapon esp`, `weapon transparency`, `weapon outline`, `weapon outline (visible)`, `skeleton esp`, `skeleton transparency`, `chams`, `chams visible check`, `chams transparency`, `chams material`, `highlight high kd (>5)`
* **VISUALS › CORPSE ESP** — `enable esp`, `show name`, `show distance`, `outline (name + distance)`
* **VISUALS › CROSSHAIR** — `cursorfont`, `enable crosshair`, `speed`, `radius`, `thickness`, `gap`, `math divide gap`, `outline`, `resize animation`, `dot`, `sussy`, `rainbow`, `text logo`, `text name`, `logo fade offset`
* **VISUALS › WORLD** — `enable time changer`, `time changer`, `enable ambient`, `no fog`, `no grass`, `custom muzzle flash`, `no shadows`
* **VISUALS › OTHER** — `fov enabled`, `zoom enabled`, `zoom size`, `fov size`, `no screen effects`, `remove muzzle flash`, `hit / kill effect (stars)`, `hit effect stars amount`, `Hit Logs`, `Hit Logs Font`, `Hit Logs Text Size`, `Hit Logs Y Position`, `X`, `Y`, `Z`, `arm chams`, `remove arms (viewmodel)`, `gun chams`, `arm chams material`, `gun chams material`, `force render all players (3k max)`
* **VISUALS › INVENTORY** — `Inventory Checker`, `Show Full Inventory`, `Show Inventory Value`, `Inventory Check Corpse`, `Enable Dragging`, `X Position`, `Y Position`, `Icon Scale`, `Spacing`, `Refresh Delay`, `Custom Colors`, `Glow Intensity`, `Items to Find`, `Enable Item Finder`, `neon glow size`, `Finder X Position`, `Finder Y Position`
* **MISC › CHARACTER** — `speedhack enabled`, `speed`, `third person`, `distance`, `Jesus (walk on water)`
* **MISC › MISC** — `target info panel`, `panel transparency`, `target line`, `panel X`, `panel Y`, `custom hit sound`, `hit sound`, `hit sound volume`, `custom gun sound`, `gun sound`, `gun sound volume`, `hitmarker sounds volume`, `unlock all skins (client)`
* **MISC › FLYHACK** — `flyhack enabled`, `speed`, `y speed`
* **COMBAT › ANTI AIM** — `anti aim enabled`, `anti aim mode`, `yaw offset`, `direction look changer (tilt)`, `fake lag desync`, `fake lag interval`, `visualize server pos`, `visualize transparency`, `custom position offset`, `offset radius`, `floor clip`, `floor clip depth`, `ug resolver (hold X)`, `ug resolver depth`
* **COMBAT › TP KILL** — `neon glow size`, `show charge bar`, `auto look at target`, `auto triggerbot`
* **MISC › MOVEMENT** — `bunny hop`, `jump power`, `no fall damage`
* **MISC › DETECTOR** — `mod detector`, `cheater detector (requires mod detector)`
* **VISUALS › FREECAM** — `show distance esp`, `Vis-Check From Real Character`, `freecam speed`
* **KEYBINDS › key picker** — `resolve desync`, `lift enemy hitboxes`, `trigger bot`, `zoom bind`, `force render`, `third person`, `flyhack`, `fake lag desync`, `tp kill bind`, `bunny hop bind`, `freecam`
### Tomboy Hook

* **Settings › Settings** — `Rejoin`, `Moderator List`
* **Settings › Configs** — `Refresh`
* **Combat › Silent Aim** — `Silent Aim`, `Aim Part`, `Randomize Hit Part`, `Instant Hit`, `Wallbang`, `Manipulation`, `Manipulation Distance`, `Crosshair Status`, `Target AI`, `Target Heli`, `Use FOV`, `Show FOV Circle`, `FOV Outline Glow`, `FOV Size`, `FOV Glow Intensity`, `sa_fov_color`
* **Combat › Options** — `Bullet Tracer`, `Tracer Style`, `Tracer Thickness`, `Tracer Lifetime`, `Instant Equip`, `Auto Shoot Packet`, `Packet Prediction`, `Hitscan`, `Hitscan Walls`, `Shoot Speed Mult`, `Visualize Server Pos`, `Visualize Transparency`, `Custom Offset`, `Offset Radius`, `Floor Clip`, `Floor Clip Depth`, `UG Resolver (Hold X)`, `UG Resolver Depth`, `Height Offset`, `Auto Look At Target`, `Auto Triggerbot`, `Tracer Pulse`, `sa_tracer_color`, `sa_tracer_color2`, `vis_server_color`
* **Combat › Triggerbot** — `Enabled`, `Shoot On Manipulated`
* **Combat › Gun Mods** — `No Spread`, `No Gun Bob`, `Instant Aim`, `Force Auto`, `Rapid Fire`, `Rapid Fire Delay`, `Instant Mosin (R7)`, `No Recoil`
* **Combat › Anti Aim** — `Enabled`, `Mode`, `Yaw Offset`, `Pitch Tilt`, `Fake Lag`, `Fake Lag Interval`, `Resolve Desync`
* **Combat › TP Kill** — `TP Kill`, `Show Charge Bar`
* **Visuals › Player ESP** — `Font`, `Font Size`, `Force Render All`, `Infinite Range`, `Enable ESP`, `Box ESP`, `Box Fill`, `Name ESP`, `Health Bar`, `Distance`, `Text Outline`, `Weapon ESP`, `Skeleton`, `Chams`, `Chams Outline`, `Chams Visible Only`, `Chams Material`, `Rainbow Chams`, `Pulse Chams`, `Visible Split Chams`, `Health Color Chams`, `Outline Pulse Chams`, `Strobe Chams`, `Team Color Chams`, `Chams Intensity (0=solid, 0.5=default, 1=fade)`, `Chams Saturation`, `esp_boxcol`, `esp_boxfillcol`, `esp_namecol`, `esp_distcol`, `esp_dist_outcol`, `esp_wpcol`, `esp_skelcol`, `esp_chamscol`, `esp_chamsoutcol`, `esp_chams_occ_col`
* **Visuals › Options** — `Health Bar Thickness`, `Health Glow Size`, `Health Top`, `Health Bottom`, `esp_htop`, `esp_hbottom`
* **Visuals › Corpse ESP** — `Enable`, `Show Name`, `Show Distance`, `Outline`, `cesp_col`, `cesp_outcol`
* **Misc › Crosshair** — `Enable`, `Speed`, `Radius`, `Thickness`, `Gap`, `ch_col`
* **Misc › Inventory** — `Inventory Checker`, `Show Full Inventory`, `Show Value`, `Check Corpse`, `Enable Dragging`, `Size`
* **Misc › Item Finder** — `Items To Find`, `Enable Item Finder`, `Glow Size`, `Finder X Position`, `Finder Y Position`, `inv_finder_col`
* **Misc › Lighting** — `Time Changer`, `Time`, `Ambient`, `No Fog`, `No Grass`, `No Clouds`, `Custom Skybox`, `No Shadows`, `No Leafs`, `Extreme Potato Mode`, `w_ambcol1`
* **Visuals › Objects** — `Show Extractions`, `Show Cars`
* **Misc › Camera/Effects** — `FOV Override`, `FOV Size`, `Zoom`, `Zoom Size`, `No Screen Effects`, `Remove Muzzle Flash`, `Hit/Kill Effect`, `Hit Effect Stars`
* **Misc › Hit Logs** — `Hit Logs`, `Font`, `Text Size`, `Y Position`, `Invalid Color`, `hl_valcol`, `hl_invcol`
* **Misc › Viewmodel** — `X Offset`, `Y Offset`, `Z Offset`
* **Visuals › Chams** — `Arm Chams`, `Arm Material`, `Gun Chams`, `Gun Material`, `Unlock All Skins`, `vm_armcol`, `vm_guncol`
* **Misc › Freecam** — `Freecam`, `Speed`
* **Misc › Character** — `Speedhack`, `Speed`, `Third Person`, `3P Distance`, `No Fall Damage`, `Run On Water`, `Remove Mines`
* **Misc › Fly Hack** — `Fly Hack`, `Speed`, `Y Speed`
* **Misc › Custom Sounds** — `Custom Hit Sound`, `Hit Sound`, `Hit Volume`, `Test Hit Sound`, `Custom Gun Sound`, `Gun Sound`, `Gun Volume`, `Test Gun Sound`
* **Misc › Detection** — `Mod Detector`, `Cheater Detector`

## Regenerating this file

```sh
python3 tools/extract_uploaded.py backtrack <backtrack_v1.7c.txt> > /tmp/bt.json
python3 tools/lucky_comparison.py \
    --backtrack <backtrack_v1.7c.txt> \
    --pin-reta <pin.reta.txt> \
    --tomboy <tomboy_hook_2.txt> \
    --out docs/lucky-comparison.md
```
