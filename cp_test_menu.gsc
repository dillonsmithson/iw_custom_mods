#include scripts\cp\cp_weapon;
#include scripts\cp\utility;
#include scripts\engine\utility;

init() {
	executeCommand("sv_cheats 1");

	precacheShader("ui_scrollbar_arrow_right");

	level thread player_connect();
	level thread create_rainbow_color();

    wait 0.5;

    level.originalCallbackPlayerDamage = level.callbackPlayerDamage;
    level.callbackPlayerDamage = ::player_damage_callback;
}

initial_variables() {
	self.in_menu = false;
	self.hud_created = false;
	self.loaded_offset = false;
	self.option_limit = 7;
	self.current_menu = "Main Menu";
	self.structure = [];
	self.previous = [];
	self.saved_index = [];
	self.saved_offset = [];
	self.saved_trigger = [];
	self.slider = [];

	self.font = "default";
	self.font_scale = 0.7;
	self.x_offset = 175;
	self.y_offset = 160;

	self.map_name = getDvar("mapname");
	self.color_theme = "rainbow";
	self.menu_color_red = 0;
	self.menu_color_green = 0;
	self.menu_color_blue = 0;

	self.cursor_index = 0;
	self.scrolling_offset = 0;
	self.previous_scrolling_offset = 0;
	self.description_height = 0;
	self.previous_option = undefined;

	// CUSTOM VARIABLE AND ARRAYS GO HERE
	self.example_toggle = false;
}

// ==========================================
// MENU STRUCTURE (ADD YOUR OPTIONS HERE)
// ==========================================

/*
			// Standard Option: add_option(text, description, function, param1, param2, param3)
			self add_option("Example Print", "Prints a message to the screen", ::example_function, "Hello World!");

			// Toggle Option: add_toggle(text, description, function, toggle_variable, param1, param2)
			self add_toggle("Example Toggle", "Toggles a boolean on or off", ::example_toggle_function, self.example_toggle);

			// Array Slider: add_array(text, description, function, array, show_count, param1, param2, param3)
			self add_array("Example Array", "Scroll left/right to pick an item", ::example_array_function, ["Option A", "Option B", "Option C"], true);

			// Number Slider: add_increment(text, description, function, start, min, max, increment, param1, param2)
			self add_increment("Example Slider", "Scroll left/right to pick a number", ::example_increment_function, 10, 0, 100, 10);*/

menu_option() {
	self.structure = [];
	menu = self.current_menu;
	switch(menu) {
		case "Main Menu":
			self set_title(menu);

			// Submenus
			self add_option("Basic Functions", "God Mod, Give Points, Perka...", ::new_menu, "Basic Functions");
			self add_option("Map Specific Functions", undefined, ::new_menu, "Map Specific Functions");
			self add_option("Menu Settings", undefined, ::new_menu, "Menu Settings");
			self add_option("All Players", undefined, ::new_menu, "All Players");

			break;

		case "Basic Functions":
			self set_title(menu);

            self add_toggle("God Mod", "Toggles player complete invincibility from damage.", ::god_mode, self.god_mode);
            self add_toggle("No Target", "Toggles player to be invisible from zombies.", ::no_target, self.no_target);
            self add_increment("Give Points (Var)", "Give youself 250-10000 points", ::give_points_variable, 1000, 250, 10000, 10);
            self add_option("Give 10,000 Points", "Give yourself 10,000 Points", ::give_points_10k);
            self add_option("Give GnS Perkaholic", "Give yourself the Ghost N Skulls Perkaholic Reward", ::give_gns_perkaholic);
            self add_option("Turn on Power & Open Doors", undefined, scripts\cp\zombies\direct_boss_fight::open_sesame);

			break;

		case "Map Specific Functions":
			self set_title(menu);

            self add_option("Ghost N Skulls Debug", "Contains Debug Flags for Ghost N Skulls", ::new_menu, "Ghost N Skulls Debug");
		
			break;

        case "Ghost N Skulls Debug":
            self set_title(menu);
            
            if (!isDefined(self.penalties_removed) || !self.penalties_removed){
                self add_option("Remove Penalties", "Removes penalties for failing steps", ::gns3_remove_penalties);
            }

            self add_option("Complete Full GnS EE", undefined, ::complete_gns3_full);

            self add_option("GnS Individual Steps", undefined, ::new_menu, "GnS Individual Steps");            

            break;

        case "GnS Individual Steps":
            self set_title(menu);

            if (!isDefined(self.gns_step_1_completed) || !self.gns_step_1_completed) {
                self add_option("Force Complete Step 1 of GnS", undefined, ::complete_gns3_step_1);
            }

            if ((!isDefined(self.gns_step_2_completed) || !self.gns_step_2_completed) && (isDefined(self.gns_step_1_completed) && self.gns_step_1_completed)) {
                self add_option("Force Complete Step 2 of GnS", undefined, ::complete_gns3_step_2);
            }

            if ((!isDefined(self.gns_step_3_completed) || !self.gns_step_3_completed) && (isDefined(self.gns_step_2_completed) && self.gns_step_2_completed)) {
                self add_option("Force Complete Step 3 of GnS", undefined, ::complete_gns3_step_3);
            }

            if ((!isDefined(self.gns_step_4_completed) || !self.gns_step_4_completed) && (isDefined(self.gns_step_3_completed) && self.gns_step_3_completed)) {
                self add_option("Force Complete Step 4 of GnS", undefined, ::complete_gns3_step_4);
            }

            if ((!isDefined(self.gns_step_5_completed) || !self.gns_step_5_completed) && (isDefined(self.gns_step_4_completed) && self.gns_step_4_completed)) {
                self add_option("Force Complete Step 5 of GnS", undefined, ::complete_gns3_step_5);
            }

            if ((!isDefined(self.gns_step_6_completed) || !self.gns_step_6_completed) && (isDefined(self.gns_step_5_completed) && self.gns_step_5_completed)) {
                self add_option("Force Complete Step 6 of GnS", undefined, ::complete_gns3_step_6);
            }

            if(self.structure.size == 0) {
                self add_option("No more steps left in Skullbuster Easter Egg.");
            }

            break;

		case "Menu Settings":
			self set_title(menu);

			self add_increment("Move Menu X", "Move the Menu horizontally", ::modify_menu_position, 0, -600, 20, 10, "x");
			self add_increment("Move Menu Y", "Move the Menu vertically", ::modify_menu_position, 0, -100, 30, 10, "y");
			self add_option("Rainbow Menu", "Cycle rainbow outline color", ::set_menu_rainbow);
			self add_increment("Red", "Set Red outline value", ::set_menu_color, 255, 1, 255, 1, "Red");
			self add_increment("Green", "Set Green outline value", ::set_menu_color, 255, 1, 255, 1, "Green");
			self add_increment("Blue", "Set Blue outline value", ::set_menu_color, 255, 1, 255, 1, "Blue");

			break;

		case "All Players":
			self set_title(menu);

			foreach(player in level.players) {
				self add_option(player.name, undefined, ::new_menu, "Player Option");
			}

			break;

		case "Player Option":
			self set_title(menu);

			target = undefined;
			foreach(player in level.players) {
				if(player.name == self.previous_option) {
					target = player;
					break;
				}
			}

			if(isDefined(target)) {
				self add_option("Print Name", "Print Player Name", ::print_player_name, target);
				self add_option("Kill Player", "Kill the Player", ::commit_suicide, target);

				if(!target isHost() && target.access == "None") {
					self add_option("Verify", "Give the Player Mod Menu Access", ::verify_player, target);
				}

				if(!target isHost()) {
					self add_option("Kick", "Kick the Player from the Game", ::kick_player, target);
				}
			} else {
				self add_option("Player not found");
			}

			break;

		default:
			if(!isDefined(self.selected_player)) {
				self.selected_player = self;
			}
			self player_option(menu, self.selected_player);
			break;
	}
}

// ==========================================
// Standard Gameplay Mods
// ==========================================

// God Mode Activated
god_mode() {
	self.god_mode = !return_toggle(self.god_mode);
	if(self.god_mode) {
		self iPrintln("God Mode [^2ON^7]");
	} else {
		self iPrintln("God Mode [^1OFF^7]");
	}
}

// No Target Activated
no_target() {
    self.no_target = !return_toggle(self.no_target);
    if(self.no_target) {
        self iPrintln("No Target [^2ON^7]");
        self.ignoreme = 1;
    } else {
        self iPrintln("No Target [^1OFF^7]");
        self.ignoreme = 0;
    }
}

// Give Perkaholic
give_gns_perkaholic() {
    scripts\cp\maps\cp_zmb\cp_zmb_ghost_wave::give_gns_base_reward(self);
}

// Give points (Slider)
give_points_variable(value) {
    self setPlayerData("cp", "alienSession", "currency", (self getRankedPlayerData("cp", "alienSession", "currency") + value));
}


// Give Points (10K Increments)
give_points_10k() {
    self setPlayerData("cp", "alienSession", "currency", (self getRankedPlayerData("cp", "alienSession", "currency") + 10000));
}

// ==========================================
// Map Specific Functions
// ==========================================

// Shaolin Shuffle
// ------------------------------------------
gns3_remove_penalties(){        
    self iPrintln("All penalties for failing steps have been removed.");
    gns3_step_3_remove_penalty();
    level thread gns3_step_4_remove_penalty();
    self.penalties_removed = true;
}

complete_gns3_full(){
    complete_gns3_step_1();
    wait 2.0;
    complete_gns3_step_2();
    wait 2.0;
    complete_gns3_step_3();
    wait 2.0;
    complete_gns3_step_4();
    wait 2.0;
    complete_gns3_step_5();
    wait 2.0;
    complete_gns3_step_6();
    wait 2.0;
}

complete_gns3_step_1(){    
    self close_menu(); // Close the menu to prevent input overlapping

    // Save players current origin and angles to teleport them back later
    saved_origin = self.origin;
    saved_angles = self getPlayerAngles();

    // Send flags to sim the player picking up the towel and cleaner
    level notify("picked_up_cleaner");
    level notify("picked_up_towel");
        
    self thread show_static_hud("^3Towel^7 and ^3Cleaner^7 picked up. Temporarily moving to the GnS Machine.", 2.0);
    
    wait 1.5;
    
    cabinet_pos = (-731, 2610, 900);
    screen_pos = (-717, 2610, 942);
    
    self setOrigin(cabinet_pos);
    self setPlayerAngles(vectortoangles(screen_pos - self getEye()));
    
    self thread show_static_hud("^3Hold the USE button to finish Skull 1...");

    while(isdefined(level.sb_quest_cleaner) || isdefined(level.sb_quest_towel)){
        wait 0.1;
    }

    self destroy_static_hud();

    self setOrigin(saved_origin);
    self setPlayerAngles(saved_angles);
    
    self thread show_static_hud("Clean the Machine Step ^2Completed^7.", 3.0);

    self.gns_step_1_completed = true;
}

complete_gns3_step_2() {
    self close_menu();

    wait 0.5; // Let tiles spawn in first

    level notify( "winning_mahjong_hand" );
    wait 0.1;

    level notify( "mahjong_won_sequence_complete" );

    self thread show_static_hud("Mahjong Step ^2Completed^7.", 3.0);

    self.gns_step_2_completed = true;
}

complete_gns3_step_3() {
    self close_menu();

    self thread show_static_hud("Writing 1972 on windows, please wait...");
    // Loop through each number in 1972 and complete the puzzle automatically
    nums = ["1", "9", "7", "2"];

    foreach(num in nums) {
        struct = getstruct("sb_writing_quest_" + num, "targetname");
        if( isDefined(struct) ){
            struct notify("write_number_success");
        }

        wait 0.5;
    }

    self thread show_static_hud("Write 1972 Step ^2Completed^7.", 3.0);

    self.gns_step_3_completed = true;
    level thread gns3_step_4_remove_penalty();
}

complete_gns3_step_4() {
    self close_menu();

    wait 0.1;
                
    open_rooftop_bridge_doors();

    wait 2.0;

    start_struct = getstruct("sky_step_start", "targetname");

    saved_origin = self.origin;
    saved_angles = self getPlayerAngles();

    self setOrigin(start_struct.origin + (0, 0, 8));
    wait 0.15;

    self setOrigin(saved_origin);
    self setPlayerAngles(saved_angles);

    self static_hud_countdown("Completing the Sky Step Skull in: ", 15, 0.1);
    
    level notify( "sky_step_goal_reached" );
    
    self thread show_static_hud("Sky Steps Puzzle ^2Completed^7.", 3.0);

    self.gns_step_4_completed = true;
}

open_rooftop_bridge_doors(){    

    pos_1 = ( -564, 474, 978 );
    pos_2 = ( -425, 445, 980 );

    // Pass undefined for max_dist first so we find them regardless of radius and print their exact distance
    trig_1 = getclosestdoortrig( pos_1, level.door_trigs, undefined );
    trig_2 = getclosestdoortrig( pos_2, level.door_trigs, undefined );

    trigs = [];
    if (isdefined(trig_1)){
      trigs[trigs.size] = trig_1;
    }
    if (isdefined(trig_2)){
        trigs[trigs.size] = trig_2;
    }

    if (trigs.size == 0)
        return;

    player = level.players[0];
    self setPlayerData("cp", "alienSession", "currency", (self getRankedPlayerData("cp", "alienSession", "currency") + 2500));

    foreach (trig in trigs) {
        if (isdefined(trig)){
            trig.cost = 0;
            trig notify("trigger", player);
            wait 0.1;
        }
    }

    wait 0.5;

    foreach (trig in trigs) {
        if (isdefined(trig))
            trig delete();
    }

    self thread show_static_hud("Doors required for Step 4 Opened.", 2.0);
}

getclosestdoortrig( origin, trigs, max_dist ) {
    if ( !isdefined( trigs ) )
        return undefined;

    if ( !isdefined( max_dist ) )
        max_dist = 500000;

    closest = undefined;

    foreach ( trig in trigs ) {
        if ( isdefined( trig ) ) {
            dist = distance( trig.origin, origin );

            if ( dist >= max_dist )
                continue;

            max_dist = dist;
            closest = trig;
        }
    }

    return closest;
}

complete_gns3_step_5() {
    self close_menu();

    wait 0.1;

    level notify( "player_grabs_train_skull" );

    self thread show_static_hud("Train Skull Step ^2Completed^7.", 3.0);

    self.gns_step_5_completed = true;
}

complete_gns3_step_6() {
    self close_menu();

    wait 0.1;

    level notify("skullbuster_service_called");

    self thread show_static_hud("^3SKULLBUSTER MACHINE FULLY POWERED AND READY TO ENTER.", 3.0);

    self.gns_step_6_completed = true;
}

gns3_step_4_remove_penalty(){
    level endon("game_ended");
    level endon("sky_step_goal_reached");

    for (;;) {
        level waittill( "sky_step_goal_timeout");
        iPrintlnBold("Sky step failed...");

        wait 1.0;

        iPrintlnBold("Removing Penalty for failing Sky Puzzle Step.");

        level notify("regular_wave_starting");        
    }
}

gns3_step_3_remove_penalty(){
    level endon("game_ended");

    nums = ["1", "9", "7", "2"];
    foreach (num in nums)
        level thread watch_gns3_step_3_fail(num);
}

watch_gns3_step_3_fail(num) {
    level endon( "game_ended" );

    struct = undefined;
    while (!isdefined(struct)) {
        struct = getstruct("sb_writing_quest_" + num, "targetname");
        wait 0.5;
    }

    struct endon( "write_number_success" );

    for (;;) {
        res = struct waittill_any_return("write_number_fail", "write_number_timeout");
        
        iPrintlnBold("Number step failed...");
        
        wait 1.0;

        iPrintlnBold("Removing Penalty for failing Number Step, You don't need to repeat any numbers you've completed.");

        level notify( "regular_wave_starting" );
    }
}

// ==========================================
// CORE MENU ENGINE & CONNECTION HANDLING
// ==========================================

player_connect() {
	level endon("game_ended");

	for(;;) {
		level waittill("connected", player);

		player.access = player isHost() ? "Host" : "None";

		if(player isHost()) {
			player initial_variables();
			player thread initialize_menu();
		}
	}
}

initialize_menu() {
	level endon("game_ended");
	self endon("disconnect");

	for(;;) {
		event_name = self waittill_any_return("spawned_player", "player_downed", "death", "joined_spectators");
		switch (event_name) {
			case "spawned_player":
				if(self isHost()) {
					if(!self.hud_created) {
						self create_menu();
					}
				}
				break;
			default:
				if(!self isHost()) {
					continue;
				}

				if(self.in_menu) {
					self close_menu();
				}
				break;
		}
	}
}

initialize_verified_menu() {
	level endon("game_ended");
	self endon("disconnect");

	for(;;) {
		if(self.access != "None") {
			if(!self.hud_created) {
				self initial_variables();

				wait 0.25;

				self create_menu();
			}
		}
		wait 1;
	}
}

create_menu() {
	self freezeControls(false);

	self thread input_manager();

	self.menu["border"] = self create_shader("white", "TOP_LEFT", "TOPCENTER", (self.x_offset - 1), (self.y_offset - 1), 226, 122, self.color_theme, 1, 1);
	self.menu["background"] = self create_shader("white", "TOP_LEFT", "TOPCENTER", self.x_offset, self.y_offset, 224, 121, (0.075, 0.075, 0.075), 1, 2);
	self.menu["foreground"] = self create_shader("white", "TOP_LEFT", "TOPCENTER", self.x_offset, (self.y_offset + 15), 224, 106, (0.1, 0.1, 0.1), 1, 3);
	self.menu["separator_1"] = self create_shader("white", "TOP_LEFT", "TOPCENTER", (self.x_offset + 5.5), (self.y_offset + 7.5), 42, 1, self.color_theme, 1, 10);
	self.menu["separator_2"] = self create_shader("white", "TOP_RIGHT", "TOPCENTER", (self.x_offset + 220), (self.y_offset + 7.5), 42, 1, self.color_theme, 1, 10);
	self.menu["cursor"] = self create_shader("white", "TOP_LEFT", "TOPCENTER", self.x_offset, 215, 224, 16, (0.15, 0.15, 0.15), 0, 4);

	self.menu["title"] = self create_text("Title", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 94.5), (self.y_offset + 3), (1, 1, 1), 1, 10);
	self.menu["description"] = self create_text("Description", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 5), (self.y_offset + (self.option_limit * 17.5)), (0.75, 0.75, 0.75), 0, 10);
	self.menu["slider_text"] = self create_text("", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 132.5), (self.y_offset + 19), (0.75, 0.75, 0.75), 0, 10);
	self.menu["slider"] = self create_shader("white", "TOP_LEFT", "TOPCENTER", self.x_offset, (self.y_offset + 15), 224, 16, (0.25, 0.25, 0.25), 0, 5);

	for(i = 1; i <= self.option_limit; i++) {
		self.menu["toggle_" + i] = self create_shader("white", "TOP_RIGHT", "TOPCENTER", (self.x_offset + 11), ((self.y_offset + 4) + (i * 15)), 8, 8, (0.25, 0.25, 0.25), 0, 9);
		self.menu["option_" + i] = self create_text("", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 5), ((self.y_offset + 4) + (i * 15)), (0.75, 0.75, 0.75), 1, 10);
		self.menu["submenu_icon_" + i] = self create_shader("ui_scrollbar_arrow_right", "TOP_RIGHT", "TOPCENTER", (self.x_offset + 223), ((self.y_offset + 4) + (i * 15)), 7, 7, (0.5, 0.5, 0.5), 0, 10);
	}

	self.hud_created = true;

	self.menu["title"] set_text("Controls");
	self.menu["option_1"] set_text("Open: ^3[{+speed_throw}] ^7and ^3[{+melee}]");
	self.menu["option_2"] set_text("Scroll: ^3[{+speed_throw}] ^7and ^3[{+attack}]");
	self.menu["option_3"] set_text("Select: ^3[{+activate}] ^7Back: ^3[{+melee}]");
	self.menu["option_4"] set_text("Sliders: ^3[{+smoke}] ^7and ^3[{+frag}]");
	self.menu["option_5"].alpha = 0;
	self.menu["option_6"].alpha = 0;
	self.menu["option_7"].alpha = 0;

	self.menu["border"] set_shader("white", self.menu["border"].width, 78);
	self.menu["background"] set_shader("white", self.menu["background"].width, 76);
	self.menu["foreground"] set_shader("white", self.menu["foreground"].width, 61);

	self.controls_menu_open = true;

	wait 8;

	if(self.controls_menu_open) {
		close_controls_menu();
	}
}

input_manager() {
	level endon("game_ended");
	self endon("disconnect");

	while(self.access != "None") {
		if(!self.in_menu) {
			if(self adsButtonPressed() && self meleeButtonPressed()) {
				if(self.controls_menu_open) {
					close_controls_menu();
				}

				self playSoundToPlayer("entrance_sign_power_on_build", self);

				open_menu();

				while(self adsButtonPressed() && self meleeButtonPressed()) {
					wait 0.2;
				}
			}
		} else {
			if(self meleeButtonPressed()) {
				self.saved_index[self.current_menu] = self.cursor_index;
				self.saved_offset[self.current_menu] = self.scrolling_offset;
				self.saved_trigger[self.current_menu] = self.previous_trigger;

				self playSoundToPlayer("mp_ability_ready_L1", self);

				if(isDefined(self.previous[(self.previous.size - 1)])) {
					self new_menu();
				} else {
					self close_menu();
				}

				while(self meleeButtonPressed()) {
					wait 0.2;
				}

				while(scripts\engine\utility::string_starts_with(self getCurrentWeapon(), "iw7_knife")) {
					wait 0.2;
				}
			} else if(self adsButtonPressed() && !self attackButtonPressed() || self attackButtonPressed() && !self adsButtonPressed()) {
				self playSoundToPlayer("zmb_powerup_activate", self);

				scroll_cursor(set_variable(self attackButtonPressed(), "down", "up"));

				wait 0.2;
			} else if(self fragButtonPressed() && !self secondaryOffhandButtonPressed() || !self fragButtonPressed() && self secondaryOffhandButtonPressed()) {
				self playSoundToPlayer("mp_ability_ready_R1", self);

				if(isDefined(self.structure[self.cursor_index].array) || isDefined(self.structure[self.cursor_index].increment)) {
					scroll_slider(set_variable(self secondaryOffhandButtonPressed(), "left", "right"));
				}

				wait 0.2;
			} else if(self useButtonPressed()) {
				self.saved_index[self.current_menu] = self.cursor_index;
				self.saved_offset[self.current_menu] = self.scrolling_offset;
				self.saved_trigger[self.current_menu] = self.previous_trigger;

				self playSoundToPlayer("part_pickup", self);

				if(self.structure[self.cursor_index].command == ::new_menu) {
					self.previous_option = self.structure[self.cursor_index].text;
				}

				if(isDefined(self.structure[self.cursor_index].array) || isDefined(self.structure[self.cursor_index].increment)) {
					if(isDefined(self.structure[self.cursor_index].array)) {
						cursor_selected = self.structure[self.cursor_index].array[self.slider[(self.current_menu + "_" + self.cursor_index)]];
					} else {
						cursor_selected = self.slider[(self.current_menu + "_" + (self.cursor_index))];
					}
					self thread execute_function(self.structure[self.cursor_index].command, cursor_selected, self.structure[self.cursor_index].parameter_1, self.structure[self.cursor_index].parameter_2, self.structure[self.cursor_index].parameter_3);
				} else if(isDefined(self.structure[self.cursor_index]) && isDefined(self.structure[self.cursor_index].command)) {
					self thread execute_function(self.structure[self.cursor_index].command, self.structure[self.cursor_index].parameter_1, self.structure[self.cursor_index].parameter_2, self.structure[self.cursor_index].parameter_3);
				}

				self menu_option();
				set_options();

				while(self useButtonPressed()) {
					wait 0.2;
				}
			}
		}
		wait 0.05;
	}
}

// ==========================================
// HUD & DRAWING FUNCTIONS
// ==========================================

open_menu() {
	self.in_menu = true;

	set_menu_visibility(1);

	self menu_option();
	scroll_cursor();
	set_options();
}

close_menu() {
	set_menu_visibility(0);

	self.in_menu = false;
}

close_controls_menu() {
	self.menu["border"] set_shader("white", self.menu["border"].width, 123);
	self.menu["background"] set_shader("white", self.menu["background"].width, 121);
	self.menu["foreground"] set_shader("white", self.menu["foreground"].width, 106);

	self.controls_menu_open = false;

	set_menu_visibility(0);

	self.menu["title"] set_text("");
	self.menu["option_1"] set_text("");
	self.menu["option_2"] set_text("");
	self.menu["option_3"] set_text("");
	self.menu["option_4"] set_text("");

	self.in_menu = false;
}

set_menu_visibility(opacity) {
	if(opacity == 0) {
		self.menu["border"].alpha = opacity;
		self.menu["description"].alpha = opacity;
		self.menu["slider"].alpha = opacity;
		for(i = 1; i <= self.option_limit; i++) {
			self.menu["toggle_" + i].alpha = opacity;
			self.menu["submenu_icon_" + i].alpha = opacity;
		}
	}

	self.menu["title"].alpha = opacity;
	self.menu["separator_1"].alpha = opacity;
	self.menu["separator_2"].alpha = opacity;
	self.menu["slider_text"].alpha = opacity;

	for(i = 1; i <= self.option_limit; i++) {
		self.menu["option_" + i].alpha = opacity;
	}

	wait 0.05;

	self.menu["background"].alpha = opacity;
	self.menu["foreground"].alpha = opacity;
	self.menu["cursor"].alpha = opacity;

	if(opacity == 1) {
		self.menu["border"].alpha = opacity;
	}
}

create_text(text, font, font_scale, align_x, align_y, x_offset, y_offset, color, alpha, z_index, hide_when_in_menu) {
	textElement = self createFontString(font, font_scale);
	textElement setPoint(align_x, align_y, x_offset, y_offset);

	textElement.alpha = alpha;
	textElement.sort = z_index;
	textElement.anchor = self;
	textElement.archived = self auto_archive();

	if(isDefined(hide_when_in_menu)) {
		textElement.hideWhenInMenu = hide_when_in_menu;
	} else {
		textElement.hideWhenInMenu = true;
	}

	if(isDefined(color)) {
		if(!isString(color)) {
			textElement.color = color;
		} else if(color == "rainbow") {
			textElement.color = level.rainbow_color;
			textElement thread start_rainbow();
		}
	} else {
		textElement.color = (0, 1, 1);
	}

	if(isDefined(text)) {
		if(isNumber(text)) {
			textElement setValue(text);
		} else {
			textElement set_text(text);
		}
	}

	self.element_result++;
	return textElement;
}

set_text(text) {
	if(!isDefined(self) || !isDefined(text)) {
		return;
	}

	self.text = text;
	self setText(text);
}

create_shader(shader, align_x, align_y, x_offset, y_offset, width, height, color, alpha, z_index, hide_when_in_menu) {
	shaderElement = newClientHudElem(self);
	shaderElement.elemType = "icon";
	shaderElement.children = [];
	shaderElement.alpha = alpha;
	shaderElement.sort = z_index;
	shaderElement.anchor = self;
	shaderElement.archived = self auto_archive();

	if(isDefined(hide_when_in_menu)) {
		shaderElement.hideWhenInMenu = hide_when_in_menu;
	} else {
		shaderElement.hideWhenInMenu = true;
	}

	if(isDefined(color)) {
		if(!isString(color)) {
			shaderElement.color = color;
		} else if(color == "rainbow") {
			shaderElement.color = level.rainbow_color;
			shaderElement thread start_rainbow();
		}
	} else {
		shaderElement.color = (0, 1, 1);
	}

	shaderElement setParent(level.uiParent);
	shaderElement setPoint(align_x, align_y, x_offset, y_offset);

	shaderElement set_shader(shader, width, height);

	self.element_result++;
	return shaderElement;
}

set_shader(shader, width, height) {
	if(!isDefined(self)) {
		return;
	}

	if(!isDefined(shader)) {
		if(!isDefined(self.shader)) {
			return;
		}

		shader = self.shader;
	}

	if(!isDefined(width)) {
		if(!isDefined(self.width)) {
			return;
		}

		width = self.width;
	}

	if(!isDefined(height)) {
		if(!isDefined(self.height)) {
			return;
		}

		height = self.height;
	}

	self.shader = shader;
	self.width = width;
	self.height = height;
	self setShader(shader, width, height);
}

auto_archive() {
	if(!isDefined(self.element_result)) {
		self.element_result = 0;
	}

	if(!isAlive(self) || self.element_result > 27) {
		return true;
	}

	return false;
}

update_element_positions() {
	self.menu["border"].x = (self.x_offset - 1);
	self.menu["border"].y = (self.y_offset - 1);

	self.menu["background"].x = self.x_offset;
	self.menu["background"].y = self.y_offset;

	self.menu["foreground"].x = self.x_offset;
	self.menu["foreground"].y = (self.y_offset + 15);

	self.menu["separator_1"].x = (self.x_offset + 5);
	self.menu["separator_1"].y = (self.y_offset + 7.5);

	self.menu["separator_2"].x = (self.x_offset + 220);
	self.menu["separator_2"].y = (self.y_offset + 7.5);

	self.menu["cursor"].x = self.x_offset;

	self.menu["description"].y = (self.y_offset + (self.option_limit * 17.5));

	self.menu["slider_text"].x = (self.x_offset + 132.5);
	self.menu["slider_text"].y = ((self.y_offset + 4) + (((self.cursor_index + 1) - self.scrolling_offset) * 15));

	self.menu["slider"].x = self.x_offset;
	self.menu["slider"].y = (self.y_offset + (((self.cursor_index + 1) - self.scrolling_offset) * 15));

	for(i = 1; i <= self.option_limit; i++) {
		self.menu["toggle_" + i].x = (self.x_offset + 11);
		self.menu["toggle_" + i].y = ((self.y_offset + 4) + (i * 15));

		self.menu["option_" + i].y = ((self.y_offset + 4) + (i * 15));

		self.menu["submenu_icon_" + i].x = (self.x_offset + 223);
		self.menu["submenu_icon_" + i].y = ((self.y_offset + 4) + (i * 15));
	}
}

// ==========================================
// MENU SETTINGS & COLOR HELPERS
// ==========================================

modify_menu_position(offset, axis) {
	if(axis == "x") {
		self.x_offset = 175 + offset;
	} else {
		self.y_offset = 160 + offset;
	}
	self close_menu();
	self open_menu();
}

set_menu_rainbow() {
	if(!isString(self.color_theme)) {
		self.color_theme = "rainbow";
		self.menu["border"] thread start_rainbow();
		self.menu["separator_1"] thread start_rainbow();
		self.menu["separator_2"] thread start_rainbow();
		self.menu["border"].color = level.rainbow_color;
		self.menu["separator_1"].color = level.rainbow_color;
		self.menu["separator_2"].color = level.rainbow_color;
	}
}

set_menu_color(value, color) {
	if(color == "Red") {
		self.menu_color_red = value;
	} else if(color == "Green") {
		self.menu_color_green = value;
	} else if(color == "Blue") {
		self.menu_color_blue = value;
	}

	self.color_theme = (self.menu_color_red / 255, self.menu_color_green / 255, self.menu_color_blue / 255);

	self.menu["border"] notify("stop_rainbow");
	self.menu["separator_1"] notify("stop_rainbow");
	self.menu["separator_2"] notify("stop_rainbow");
	self.menu["border"].rainbow_enabled = false;
	self.menu["separator_1"].rainbow_enabled = false;
	self.menu["separator_2"].rainbow_enabled = false;
	self.menu["border"].color = self.color_theme;
	self.menu["separator_1"].color = self.color_theme;
	self.menu["separator_2"].color = self.color_theme;
}

create_rainbow_color() {
	x = 0; y = 0;
	r = 0; g = 0; b = 0;
	level.rainbow_color = (0, 0, 0);

	level endon("game_ended");

	while(true) {
		if(y >= 0 && y < 258) {
			r = 255; g = 0; b = x;
		} else if(y >= 258 && y < 516) {
			r = 255 - x; g = 0; b = 255;
		} else if(y >= 516 && y < 774) {
			r = 0; g = x; b = 255;
		} else if(y >= 774 && y < 1032) {
			r = 0; g = 255; b = 255 - x;
		} else if(y >= 1032 && y < 1290) {
			r = x; g = 255; b = 0;
		} else if(y >= 1290 && y < 1545) {
			r = 255; g = 255 - x; b = 0;
		}

		x += 3;
		if(x > 255) { x = 0; }

		y += 3;
		if(y > 1545) { y = 0; }

		level.rainbow_color = (r/255, g/255, b/255);
		wait 0.05;
	}
}

start_rainbow() {
	level endon("game_ended");
	self endon("stop_rainbow");
	self.rainbow_enabled = true;

	while(isDefined(self) && self.rainbow_enabled) {
		self fadeOverTime(.05);
		self.color = level.rainbow_color;
		wait 0.05;
	}
}

static_hud_countdown( label_text, seconds, extra_wait )
{
    self endon( "disconnect" );

    hud = self get_or_create_static_hud();
    hud.label = label_text;

    for ( i = seconds; i > 0; i-- )
    {
        hud setvalue( i );
        wait 1.0;
    }

    hud setvalue( 0 );

    if ( isdefined( extra_wait ) && extra_wait > 0 )
        wait extra_wait;

    self destroy_static_hud();
}

show_static_hud( text, duration, color )
{
    self endon( "disconnect" );
    self notify( "static_hud_update" );
    self endon( "static_hud_update" );

    hud = self get_or_create_static_hud();
    hud.label = "";
    hud.color = isdefined( color ) ? color : ( 1, 1, 1 );
    hud settext( text );

    if ( isdefined( duration ) && duration > 0 )
    {
        wait duration;
        self destroy_static_hud();
    }
}

// Internal helper: reuses existing static HUD so overlapping calls never stack or leak
get_or_create_static_hud()
{
    if ( !isdefined( self.menu_static_hud ) )
    {
        hud = newclienthudelem( self );
        hud.alignx = "center";
        hud.aligny = "middle";
        hud.horzalign = "center";
        hud.vertalign = "middle";
        hud.x = 0;
        hud.y = -100;
        hud.font = "objective";
        hud.fontscale = 1.6;
        hud.alpha = 1;
        hud.color = ( 1, 0.85, 0.2 );

        self.menu_static_hud = hud;
        self thread cleanup_static_hud_on_disconnect();
    }

    return self.menu_static_hud;
}

destroy_static_hud()
{
    if ( isdefined( self.menu_static_hud ) )
    {
        self.menu_static_hud destroy();
        self.menu_static_hud = undefined;
    }
}

cleanup_static_hud_on_disconnect()
{
    self endon( "death" );
    self waittill( "disconnect" );
    self destroy_static_hud();
}

// ==========================================
// STRUCTURE BUILDERS & SCROLLING LOGIC
// ==========================================

execute_function(command, parameter_1, parameter_2, parameter_3, parameter_4) {
	self endon("disconnect");

	if(!isDefined(command)) {
		return;
	}

	if(isDefined(parameter_4)) {
		return self thread[[command]](parameter_1, parameter_2, parameter_3, parameter_4);
	}
	if(isDefined(parameter_3)) {
		return self thread[[command]](parameter_1, parameter_2, parameter_3);
	}
	if(isDefined(parameter_2)) {
		return self thread[[command]](parameter_1, parameter_2);
	}
	if(isDefined(parameter_1)) {
		return self thread[[command]](parameter_1);
	}

	self thread[[command]]();
}

add_option(text, description, command, parameter_1, parameter_2, parameter_3) {
	option = spawnStruct();
	option.text = text;
	if(isDefined(description)) {
		option.description = description;
	}
	if(!isDefined(command)) {
		option.command = ::empty_function;
	} else {
		option.command = command;
	}
	if(isDefined(parameter_1)) { option.parameter_1 = parameter_1; }
	if(isDefined(parameter_2)) { option.parameter_2 = parameter_2; }
	if(isDefined(parameter_3)) { option.parameter_3 = parameter_3; }

	self.structure[self.structure.size] = option;
}

add_toggle(text, description, command, variable, parameter_1, parameter_2) {
	option = spawnStruct();
	option.text = text;
	if(isDefined(description)) {
		option.description = description;
	}
	if(!isDefined(command)) {
		option.command = ::empty_function;
	} else {
		option.command = command;
	}
	option.toggle = isDefined(variable) && variable;
	if(isDefined(parameter_1)) { option.parameter_1 = parameter_1; }
	if(isDefined(parameter_2)) { option.parameter_2 = parameter_2; }

	self.structure[self.structure.size] = option;
}

add_array(text, description, command, array, show_options, parameter_1, parameter_2, parameter_3) {
	option = spawnStruct();
	option.text = text;
	if(isDefined(description)) {
		option.description = description;
	}
	if(!isDefined(command)) {
		option.command = ::empty_function;
		option.array = [];
	} else {
		option.command = command;
		option.array = array;
	}
	if(isDefined(show_options)) {
		option.show_options = show_options;
	} else {
		option.show_options = false;
	}
	if(isDefined(parameter_1)) { option.parameter_1 = parameter_1; }
	if(isDefined(parameter_2)) { option.parameter_2 = parameter_2; }
	if(isDefined(parameter_3)) { option.parameter_3 = parameter_3; }

	self.structure[self.structure.size] = option;
}

add_increment(text, description, command, start, minimum, maximum, increment, parameter_1, parameter_2) {
	option = spawnStruct();
	option.text = text;
	if(isDefined(description)) {
		option.description = description;
	}
	if(!isDefined(command)) {
		option.command = ::empty_function;
	} else {
		option.command = command;
	}
	option.start = isNumber(start) ? start : 0;
	option.minimum = isNumber(minimum) ? minimum : 0;
	option.maximum = isNumber(maximum) ? maximum : 10;
	option.increment = isNumber(increment) ? increment : 1;

	if(isDefined(parameter_1)) { option.parameter_1 = parameter_1; }
	if(isDefined(parameter_2)) { option.parameter_2 = parameter_2; }

	self.structure[self.structure.size] = option;
}

get_title_width(title) {
	letter_index = [" ", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"];
	letter_width = [5, 12, 11, 11, 10, 10, 10, 11, 11, 5, 10, 10, 9, 12, 11, 11, 10, 12, 10, 19, 11, 10, 11, 14, 10, 11, 10];
	title_width = 0;

	for(i = 1; i < title.size; i++) {
		for(x = 1; x < letter_index.size; x++) {
			if(tolower(title[i]) == tolower(letter_index[x])) {
				title_width = int(title_width) + int(letter_width[x]);
			}
		}
	}

	return title_width;
}

set_title(title) {
	self.menu["title"] set_text(title);

	title_width = get_title_width(title);

	self.menu["title"].x = (self.x_offset + ceil((((-0.0000124 * title_width + 0.003832) * title_width - 0.52) * title_width + 115.258) * 10) / 10);
	self.menu["title"].y = (self.y_offset + 3);
}

new_menu(menu) {
	if(!isDefined(menu)) {
		menu = self.previous[(self.previous.size - 1)];
		self.previous[(self.previous.size - 1)] = undefined;
	} else {
		self.previous[self.previous.size] = self.current_menu;
	}

	if(!isDefined(self.slider[(menu + "_" + (self.cursor_index))])) {
		self.slider[(menu + "_" + (self.cursor_index))] = 0;
	}

	self.current_menu = set_variable(isDefined(menu), menu, "Main Menu");

	if(isDefined(self.saved_index[self.current_menu])) {
		self.cursor_index = self.saved_index[self.current_menu];
		self.scrolling_offset = self.saved_offset[self.current_menu];
		self.previous_trigger = self.saved_trigger[self.current_menu];
		self.loaded_offset = true;
	} else {
		self.cursor_index = 0;
		self.scrolling_offset = 0;
		self.previous_trigger = 0;
	}

	self menu_option();
	scroll_cursor();
}

empty_function() {}

empty_option() {
	option = ["Nothing To See Here!", "Quiet Here, Isn't It?", "Oops, Nothing Here Yet!", "Bit Empty, Don't You Think?"];
	return option[randomInt(option.size)];
}

scroll_cursor(direction) {
	maximum = self.structure.size - 1;
	fake_scroll = false;

	if(maximum < 0) {
		maximum = 0;
	}

	if(isDefined(direction)) {
		if(direction == "down") {
			self.cursor_index++;
			if(self.cursor_index > maximum) {
				self.cursor_index = 0;
				self.scrolling_offset = 0;
			}
		} else if(direction == "up") {
			self.cursor_index--;
			if(self.cursor_index < 0) {
				self.cursor_index = maximum;
				if(((self.cursor_index) + int((self.option_limit / 2))) >= (self.structure.size - 2)) {
					self.scrolling_offset = (self.structure.size - self.option_limit);
				}
			}
		}
	} else {
		while(self.cursor_index > maximum) {
			self.cursor_index--;
		}
		self.menu["cursor"].y = int(self.y_offset + (((self.cursor_index + 1) - self.scrolling_offset) * 15));
	}

	self.previous_scrolling_offset = self.scrolling_offset;

	if(!self.loaded_offset) {
		if(self.cursor_index >= int(self.option_limit / 2) && self.structure.size > self.option_limit) {
			if((self.cursor_index + int(self.option_limit / 2)) >= (self.structure.size - 2)) {
				self.scrolling_offset = (self.structure.size - self.option_limit);
				if(self.previous_trigger == 2) {
					self.scrolling_offset--;
				}
				if(self.previous_scrolling_offset != self.scrolling_offset) {
					fake_scroll = true;
					self.previous_trigger = 1;
				}
			} else {
				self.scrolling_offset = (self.cursor_index - int(self.option_limit / 2));
				self.previous_trigger = 2;
			}
		} else {
			self.scrolling_offset = 0;
			self.previous_trigger = 0;
		}
	}

	if(self.scrolling_offset < 0) {
		self.scrolling_offset = 0;
	}

	if(!fake_scroll) {
		self.menu["cursor"].y = int(self.y_offset + (((self.cursor_index + 1) - self.scrolling_offset) * 15));
	}

	if(isDefined(self.structure[self.cursor_index]) && isDefined(self.structure[self.cursor_index].description)) {
		self.menu["description"] set_text(self.structure[self.cursor_index].description);
		self.description_height = 15;

		self.menu["description"].x = (self.x_offset + 5);
		self.menu["description"].alpha = 1;
	} else {
		self.menu["description"] set_text("");
		self.menu["description"].alpha = 0;
		self.description_height = 0;
	}

	self.loaded_offset = false;
	set_options();
}

scroll_slider(direction) {
	current_slider_index = self.slider[(self.current_menu + "_" + (self.cursor_index))];
	if(isDefined(direction)) {
		if(isDefined(self.structure[self.cursor_index].array)) {
			if(direction == "left") {
				current_slider_index--;
				if(current_slider_index < 0) {
					current_slider_index = (self.structure[self.cursor_index].array.size - 1);
				}
			} else if(direction == "right") {
				current_slider_index++;
				if(current_slider_index > (self.structure[self.cursor_index].array.size - 1)) {
					current_slider_index = 0;
				}
			}
		} else {
			if(direction == "left") {
				current_slider_index -= self.structure[self.cursor_index].increment;
				if(current_slider_index < self.structure[self.cursor_index].minimum) {
					current_slider_index = self.structure[self.cursor_index].maximum;
				}
			} else if(direction == "right") {
				current_slider_index += self.structure[self.cursor_index].increment;
				if(current_slider_index > self.structure[self.cursor_index].maximum) {
					current_slider_index = self.structure[self.cursor_index].minimum;
				}
			}
		}
	}
	self.slider[(self.current_menu + "_" + (self.cursor_index))] = current_slider_index;
	set_options();
}

set_options() {
	self.menu["slider_text"] set_text("");
	self.menu["slider"].alpha = 0;

	for(i = 1; i <= self.option_limit; i++) {
		self.menu["toggle_" + i].alpha = 0;
		self.menu["submenu_icon_" + i].alpha = 0;

		self.menu["option_" + i] set_text("");
	}

	update_element_positions();

	if(isDefined(self.structure)) {
		if(self.structure.size == 0) {
			self add_option(empty_option());
		}

		self.maximum = int(min(self.structure.size, self.option_limit));

		if(self.structure.size <= self.option_limit) {
			self.scrolling_offset = 0;
		}

		for(i = 1; i <= self.maximum; i++) {
			x = ((i - 1) + self.scrolling_offset);

			self.menu["option_" + i] set_text(self.structure[x].text);

			if(isDefined(self.structure[x].toggle)) {
				self.menu["option_" + i].x = (self.x_offset + 13.5);
				self.menu["option_" + i].alpha = 1;
				self.menu["toggle_" + i].alpha = 1;

				if(self.structure[x].toggle) {
					self.menu["toggle_" + i].color = (1, 1, 1);
				} else {
					self.menu["toggle_" + i].color = (0.25, 0.25, 0.25);
				}
			} else {
				self.menu["option_" + i].x = (self.x_offset + 5);
				self.menu["toggle_" + i].alpha = 0;
			}

			if(isDefined(self.structure[x].array) && (self.cursor_index) == x) {
				if(!isDefined(self.slider[(self.current_menu + "_" + x)])) {
					self.slider[(self.current_menu + "_" + x)] = 0;
				}

				if(self.slider[(self.current_menu + "_" + x)] > (self.structure[x].array.size - 1) || self.slider[(self.current_menu + "_" + x)] < 0) {
					self.slider[(self.current_menu + "_" + x)] = set_variable(self.slider[(self.current_menu + "_" + x)] > (self.structure[x].array.size - 1), 0, (self.structure[x].array.size - 1));
				}

				if(self.structure[x].show_options) {
					slider_text = self.structure[x].array[self.slider[(self.current_menu + "_" + x)]] + " [" + (self.slider[(self.current_menu + "_" + x)] + 1) + "/" + self.structure[x].array.size + "]";
				} else {
					slider_text = self.structure[x].array[self.slider[(self.current_menu + "_" + x)]];
				}

				self.menu["slider_text"] set_text(slider_text);
			} else if(isDefined(self.structure[x].increment) && (self.cursor_index) == x) {
				if(!isDefined(self.slider[(self.current_menu + "_" + x)])) {
					self.slider[(self.current_menu + "_" + x)] = 0;
				}
				value = abs((self.structure[x].minimum - self.structure[x].maximum)) / 224;
				width = ceil((self.slider[(self.current_menu + "_" + x)] - self.structure[x].minimum) / value);

				if(width >= 0) {
					self.menu["slider"] set_shader("white", int(width), 16);
				} else {
					self.menu["slider"] set_shader("white", 0, 16);
					self.menu["slider"].alpha = 0;
				}

				if(!isDefined(self.slider[(self.current_menu + "_" + x)]) || self.slider[(self.current_menu + "_" + x)] < self.structure[x].minimum) {
					self.slider[(self.current_menu + "_" + x)] = self.structure[x].start;
				}

				slider_value = self.slider[(self.current_menu + "_" + x)];
				self.menu["slider_text"] set_text("" + slider_value);
				self.menu["slider"].alpha = 1;
			}

			if(isDefined(self.structure[x].command) && self.structure[x].command == ::new_menu) {
				self.menu["submenu_icon_" + i].alpha = 1;
			}

			if(!isDefined(self.structure[x].command)) {
				self.menu["option_" + i].color = (0.75, 0.75, 0.75);
			} else {
				if((self.cursor_index) == x) {
					self.menu["option_" + i].color = (0.75, 0.75, 0.75);
					self.menu["submenu_icon_" + i].color = (0.75, 0.75, 0.75);
				} else {
					self.menu["option_" + i].color = (0.5, 0.5, 0.5);
					self.menu["submenu_icon_" + i].color = (0.5, 0.5, 0.5);
				}
			}
		}
	}

	menu_height = int(18 + (self.maximum * 15));

	self.menu["description"].y = int((self.y_offset + 4) + ((self.maximum + 1) * 15));

	self.menu["border"] set_shader("white", self.menu["border"].width, int(menu_height + self.description_height));
	self.menu["background"] set_shader("white", self.menu["background"].width, int((menu_height - 2) + self.description_height));
	self.menu["foreground"] set_shader("white", self.menu["foreground"].width, int(menu_height - 17));
}

// ==========================================
// UTILITY & PLAYER HELPERS
// ==========================================

return_toggle(variable) {
	return isDefined(variable) && variable;
}

set_variable(check, option_1, option_2) {
	if(check) {
		return option_1;
	} else {
		return option_2;
	}
}

in_array(array, item) {
	if(!isDefined(array) || !isArray(array)) {
		return;
	}

	for(a = 0; a < array.size; a++) {
		if(array[a] == item) {
			return true;
		}
	}

	return false;
}

player_option(menu, player) {
	if(!isDefined(menu) || !isDefined(player) || !isPlayer(player)) {
		menu = "Error";
	}

	switch (menu) {
		case "Player Option":
			self set_title(clean_name(player get_name()));
			break;
		case "Error":
			self set_title();
			self add_option("Oops, Something Went Wrong!", "Condition: Undefined");
			break;
		default:
			self set_title("Critical Error");
			self add_option("Oops, Something Went Wrong!", "Condition: Menu Index");
			break;
	}
}

get_name() {
	name = self.name;
	if(name[0] != "[") {
		return name;
	}

	for(a = (name.size - 1); a >= 0; a--) {
		if(name[a] == "]") {
			break;
		}
	}

	return getSubStr(name, (a + 1));
}

clean_name(name) {
	if(!isDefined(name) || name == "") {
		return;
	}

	illegal = ["^A", "^B", "^F", "^H", "^I", "^0", "^1", "^2", "^3", "^4", "^5", "^6", "^7", "^8", "^9", "^:"];
	new_string = "";
	for(a = 0; a < name.size; a++) {
		if(a < (name.size - 1)) {
			if(in_array(illegal, (name[a] + name[(a + 1)]))) {
				a += 2;
				if(a >= name.size) {
					break;
				}
			}
		}

		if(isDefined(name[a]) && a < name.size) {
			new_string += name[a];
		}
	}

	return new_string;
}

print_player_name(target) {
	self iPrintln(target);
}

commit_suicide(target) {
	target suicide();
}

verify_player(target) {
	target.access = "Verified";
	target thread initialize_verified_menu();
}

kick_player(target) {
	kick(target getEntityNumber());
}

player_damage_callback(inflictor, attacker, damage, flags, death_reason, weapon, point, direction, hit_location, time_offset) {
	self endon("disconnect");

	// Stop here and ignore all damage if god_mode is enabled
	if(isDefined(self.god_mode) && self.god_mode) {
		return;
	}

	// Otherwise, pass the damage through to the normal game function
	[[level.originalCallbackPlayerDamage]](inflictor, attacker, damage, flags, death_reason, weapon, point, direction, hit_location, time_offset);
}



// Helper Functions

