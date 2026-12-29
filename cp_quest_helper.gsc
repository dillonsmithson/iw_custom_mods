#include common_scripts\utility;
#include scripts\engine\utility;

init()
{
    level thread on_player_connect();
}

on_player_connect()
{
    for ( ;; )
    {
        level waittill( "connected", player );
        player thread init_quest_overlay();
    }
}

init_quest_overlay()
{
    self endon( "disconnect" );
    level endon( "game_ended" );

    // ==========================================
    // CONFIGURABLE OVERLAY OFFSETS (TOP-LEFT)
    // Adjust these X / Y values to align perfectly
    // ==========================================
    self.overlay_x = 12;
    self.overlay_y = 12;

    self.quest_step = 0;
    self.helper_open = 0;
    self.helper_cursor = 0;

    // Define your quest steps & contextual helper options
    self setup_quest_data();

    // Build the persistent top-left HUD
    self create_quest_hud();
    self update_quest_hud();

    // Start listening for helper menu input
    self thread watch_helper_controls();
}

// ==========================================
// 1. QUEST STEPS & CONTEXTUAL HELPER OPTIONS
// ==========================================
setup_quest_data()
{
    self.quest_steps = [];

    // Step 0
    step0 = spawnstruct();
    step0.title = "Step 1: Turn On Power";
    step0.desc  = "Locate and activate the power switches.";
    step0.options = [
        create_helper_opt( "Next Quest Step ->", ::next_quest_step ),
        create_helper_opt( "Skip / Advance Round", ::helper_advance_round ),
        create_helper_opt( "Give $5,000 Points", ::helper_give_points )
    ];
    self.quest_steps[0] = step0;

    // Step 1
    step1 = spawnstruct();
    step1.title = "Step 2: Pack-a-Punch Setup";
    step1.desc  = "Collect parts and unlock the projector room.";
    step1.options = [
        create_helper_opt( "Next Quest Step ->", ::next_quest_step ),
        create_helper_opt( "<- Previous Quest Step", ::prev_quest_step ),
        create_helper_opt( "Skip / Advance Round", ::helper_advance_round )
    ];
    self.quest_steps[1] = step1;
}

create_helper_opt( label, func )
{
    opt = spawnstruct();
    opt.label = label;
    opt.func  = func;
    return opt;
}

// ==========================================
// 2. TOP-LEFT OVERLAY HUD RENDERING
// ==========================================
create_quest_hud()
{
    // Background box
    self.q_bg = newclienthudelem( self );
    self.q_bg.alignx = "left";
    self.q_bg.aligny = "top";
    self.q_bg.horzalign = "left";
    self.q_bg.vertalign = "top";
    self.q_bg.x = self.overlay_x;
    self.q_bg.y = self.overlay_y;
    self.q_bg setshader( "white", 230, 58 );
    self.q_bg.color = ( 0.05, 0.05, 0.08 );
    self.q_bg.alpha = 0.72;
    self.q_bg.sort = 1;

    // Step Title
    self.q_title = newclienthudelem( self );
    self.q_title.alignx = "left";
    self.q_title.aligny = "top";
    self.q_title.horzalign = "left";
    self.q_title.vertalign = "top";
    self.q_title.x = self.overlay_x + 8;
    self.q_title.y = self.overlay_y + 6;
    self.q_title.font = "objective";
    self.q_title.fontscale = 1.25;
    self.q_title.color = ( 1, 0.85, 0.2 );
    self.q_title.alpha = 1;
    self.q_title.sort = 2;

    // Step Description / Prompt
    self.q_desc = newclienthudelem( self );
    self.q_desc.alignx = "left";
    self.q_desc.aligny = "top";
    self.q_desc.horzalign = "left";
    self.q_desc.vertalign = "top";
    self.q_desc.x = self.overlay_x + 8;
    self.q_desc.y = self.overlay_y + 24;
    self.q_desc.font = "default";
    self.q_desc.fontscale = 1.1;
    self.q_desc.color = ( 1, 1, 1 );
    self.q_desc.alpha = 0.9;
    self.q_desc.sort = 2;

    // Pool of up to 5 interactive helper option lines (hidden until menu opens)
    self.q_opts = [];
    for ( i = 0; i < 5; i++ )
    {
        line = newclienthudelem( self );
        line.alignx = "left";
        line.aligny = "top";
        line.horzalign = "left";
        line.vertalign = "top";
        line.x = self.overlay_x + 12;
        line.y = self.overlay_y + 46 + ( i * 16 );
        line.font = "default";
        line.fontscale = 1.15;
        line.alpha = 0;
        line.sort = 3;
        self.q_opts[i] = line;
    }

    self thread destroy_quest_hud_on_disconnect();
}

update_quest_hud()
{
    step = self.quest_steps[self.quest_step];
    self.q_title settext( step.title );

    if ( !self.helper_open )
    {
        self.q_desc settext( step.desc + "\n^5[ADS + Melee] ^7Open Step Helper" );
        self.q_bg setshader( "white", 230, 56 );

        for ( i = 0; i < self.q_opts.size; i++ )
            self.q_opts[i].alpha = 0;
    }
    else
    {
        self.q_desc settext( "^3[Up/Down] ^7Select  ^2[Use] ^7Run  ^1[Melee] ^7Close" );
        opts = step.options;

        // Dynamically resize background height to fit active options
        box_height = 52 + ( opts.size * 16 );
        self.q_bg setshader( "white", 230, box_height );

        for ( i = 0; i < self.q_opts.size; i++ )
        {
            if ( i < opts.size )
            {
                prefix = ( i == self.helper_cursor ) ? "^2> " : "^7  ";
                self.q_opts[i] settext( prefix + opts[i].label );
                self.q_opts[i].alpha = 1;
            }
            else
            {
                self.q_opts[i].alpha = 0;
            }
        }
    }
}

// ==========================================
// 3. INTERACTIVE HELPER CONTROLS
// ==========================================
watch_helper_controls()
{
    self endon( "disconnect" );
    level endon( "game_ended" );

    for ( ;; )
    {
        if ( !self.helper_open )
        {
            // Open helper menu with ADS + Melee
            if ( self adsbuttonpressed() && self meleebuttonpressed() )
            {
                self.helper_open = 1;
                self.helper_cursor = 0;
                self update_quest_hud();
                wait 0.25;
            }
        }
        else
        {
            opts = self.quest_steps[self.quest_step].options;

            if ( self actionslotonebuttonpressed() ) // D-Pad Up / Scroll Up
            {
                self.helper_cursor--;
                if ( self.helper_cursor < 0 )
                    self.helper_cursor = opts.size - 1;
                self update_quest_hud();
                wait 0.15;
            }
            else if ( self actionslottwobuttonpressed() ) // D-Pad Down / Scroll Down
            {
                self.helper_cursor++;
                if ( self.helper_cursor >= opts.size )
                    self.helper_cursor = 0;
                self update_quest_hud();
                wait 0.15;
            }
            else if ( self usebuttonpressed() ) // Select Option
            {
                selected = opts[self.helper_cursor];
                self [[ selected.func ]]();
                self update_quest_hud();
                wait 0.25;
            }
            else if ( self meleebuttonpressed() ) // Close Helper Menu
            {
                self.helper_open = 0;
                self update_quest_hud();
                wait 0.25;
            }
        }

        wait 0.05;
    }
}

// ==========================================
// 4. EXAMPLE HELPER ACTIONS
// ==========================================
next_quest_step()
{
    if ( self.quest_step < self.quest_steps.size - 1 )
    {
        self.quest_step++;
        self.helper_cursor = 0;
    }
}

prev_quest_step()
{
    if ( self.quest_step > 0 )
    {
        self.quest_step--;
        self.helper_cursor = 0;
    }
}

helper_advance_round()
{
    // Standard IW7 round-advance trigger (kills active zombies & increments wave)
    level notify( "kill_round" );
    iprintln( "^2Advancing Round..." );
}

helper_give_points()
{
    self.score += 5000;
    iprintln( "^2+$5,000 Points" );
}

destroy_quest_hud_on_disconnect()
{
    self waittill( "disconnect" );
    if ( isdefined( self.q_bg ) ) self.q_bg destroy();
    if ( isdefined( self.q_title ) ) self.q_title destroy();
    if ( isdefined( self.q_desc ) ) self.q_desc destroy();
    if ( isdefined( self.q_opts ) )
    {
        foreach ( line in self.q_opts )
        {
            if ( isdefined( line ) )
                line destroy();
        }
    }
}
