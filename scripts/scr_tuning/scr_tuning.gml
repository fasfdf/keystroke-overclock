// scr_tuning: every tunable number in the game. Define each macro once, here only.

// --- Display ---------------------------------------------------------------
// The room's view 0 must match these: view 320 x 180, port 1280 x 720 (4x).
// The window size comes from the first room's viewport; never resize it in code (web build).
#macro DEBUG_ENABLED        false   // debug words (right mouse + type), self-tests and difficulty runs; off in release builds
#macro TILE_SIZE            16
#macro VIEW_W               320
#macro VIEW_H               180

// --- Player movement (pixels per frame at 60 fps) --------------------------
#macro PLAYER_SPEED         1.6     // top speed, same in all 8 directions
#macro PLAYER_ACCEL         0.30    // speed gained per frame while a direction is held
#macro PLAYER_FRICTION      0.25    // speed lost per frame with no input
#macro PLAYER_RUN_THRESHOLD 0.2     // above this speed the run animation plays
#macro PLAYER_ANIM_RUN      1.0     // run animation speed (x the sprite's 10 fps)
#macro PLAYER_ANIM_IDLE     0.6     // idle animation speed (x the sprite's 10 fps)

// --- Movement keys (W, A, S, D): each boosts speed in its own direction; gold sockets do not apply
#macro MOVE_BOOST_BASE      0.10    // speed bonus in that direction at tier 1 (+10%)
#macro MOVE_BOOST_PER_TIER  0.10    // extra bonus for each tier above 1 (tier 4 = +40%)

// --- N-Key Rollover (owning W + A + S + D) -------------
#macro NKRO_SPEED_MULT      1.35    // high-speed movement
#macro NKRO_DASH_MULT       1.5     // dash traits: the Shift dash goes this much further
#macro NKRO_TRAIL_INTERVAL  3       // frames between slipstream trail segments while moving
#macro NKRO_TRAIL_FRAMES    36      // how long a segment lasts
#macro NKRO_TRAIL_RADIUS    6
#macro NKRO_TRAIL_DAMAGE    0.5     // per hit
#macro NKRO_TRAIL_COOLDOWN  20      // frames before the trail can hit the same enemy again
#macro CALLOUT_FRAMES       150     // how long a big callout ("N-KEY ROLLOVER") stays on screen

// --- Camera ----------------------------------------------------------------
#macro CAM_SMOOTH           0.12    // fraction of the gap closed each frame (1 = locked on)
#macro CAM_LEAN_DISTANCE    28      // how far the camera leans in the aim direction while aiming, in pixels
#macro CAM_SHAKE_DECAY      0.85    // shake strength kept each frame

// --- Draw depths (props and the player use depth = -y, roughly 0 to -800) --
#macro DEPTH_PUDDLE         850     // above the floor (1000) and wall (900) tiles, under everything standing
#macro DEPTH_SHOTS          -2000
#macro DEPTH_FX             -2100

// --- Keycaps: stat classes used by the scr_keycaps table --------------------
#macro KEY_DMG_LIGHT        0.6
#macro KEY_DMG_NORMAL       1.0
#macro KEY_DMG_HEAVY        1.8
#macro KEY_SPD_SLOW         0.5
#macro KEY_SPD_NORMAL       1.0
#macro KEY_SPD_FAST         1.5
#macro KEY_RNG_SHORT        0.4
#macro KEY_RNG_NORMAL       1.0
#macro KEY_RNG_LONG         1.6
#macro KEY_SIZE_SMALL       0.7
#macro KEY_SIZE_NORMAL      1.0
#macro KEY_SIZE_BIG         2.2
#macro KEY_HEAT_NONE        0
#macro KEY_HEAT_LOW         2
#macro KEY_HEAT_MED         3
#macro KEY_HEAT_HIGH        6

// --- Board -----------------------------------------------------------------
#macro BOARD_ROWS           5       // layout constant: the ANSI 60% board
#macro BOARD_TYPED_ROWS     4       // rows 1 to 4 are typed; row 5 is the modifier rail
#macro GOLD_SOCKET_MULT     2       // gold sockets double the keycap's output
#macro TIER_MAX             4
#macro TIER_MULT_MEMBRANE   1.0     // tier 1
#macro TIER_MULT_TACTILE    1.5     // tier 2
#macro TIER_MULT_LINEAR     2.0     // tier 3
#macro TIER_MULT_OVERCLOCK  3.0     // tier 4

// --- Carriage (typing) -----------------------------------------------------
#macro CARRIAGE_BEAT_FRAMES   8     // one key typed per beat: the fire rate (60 / 8 = 7.5 keys a second)
#macro CARRIAGE_RETURN_PAUSE  22    // the pause after a Carriage Return
#macro CARRIAGE_RESET_DELAY   45    // after releasing fire, the cursor waits this long, then goes back to the start

// --- Carriage Return shockwave ----------------------------------------------
#macro RETURN_RADIUS_BASE     18
#macro RETURN_RADIUS_PER_KEY  7     // extra radius per key typed on the line
#macro RETURN_DAMAGE_BASE     2
#macro RETURN_DAMAGE_PER_KEY  1.5
#macro RETURN_EXPAND_FRAMES   14
#macro RETURN_RADIUS_TIER     0.5   // share of the Enter tier bonus that also widens the ring

// --- Shots (base values; keycap stat classes multiply these) ----------------
#macro SHOT_DAMAGE          4
#macro SHOT_SPEED           4       // pixels per frame
#macro SHOT_RANGE           150     // pixels
#macro SHOT_SIZE            2       // collision radius in pixels
#macro SHOT_ORIGIN_LIFT     10      // shots leave from chest height, this far above the feet
#macro SHOT_MAX_LIFE        360     // frames; failsafe for shots with unlimited range

// --- Pipeline tags -----------------------------------------------------------
#macro PIERCE_HITS          4       // PIERCE (P): enemies a tack passes through after the first
#macro RICOCHET_BOUNCES     3       // RICOCHET (B): bounces off walls or enemies
#macro RICOCHET_SEEK_RANGE  100     // RICOCHET: after hitting an enemy, look this far for the next one
#macro ACCEL_START_SPEED    1.5     // ACCELERATE (no key uses it now): launch speed
#macro ACCEL_RATE           0.2     // ACCELERATE: speed gained per frame
#macro ACCEL_MAX_SPEED      10      // ACCELERATE
#macro CONE_PELLETS         5       // CONE_BLAST (no key uses it now)
#macro CONE_SPREAD          64      // CONE_BLAST: degrees, edge to edge
#macro CONE_RANGE           46      // CONE_BLAST
#macro CONE_DAMAGE_MULT     0.55    // CONE_BLAST: per pellet
#macro ARC_FRAMES           32      // ARC_SPLASH (no key uses it now): flight time; lands AIM_TARGET_DISTANCE ahead
#macro ARC_HEIGHT           28      // ARC_SPLASH: peak height
#macro ARC_SPLASH_RADIUS    24      // ARC_SPLASH
#macro PUDDLE_RADIUS        18      // SLOW_PUDDLE (no key uses it now)
#macro PUDDLE_FRAMES        240     // SLOW_PUDDLE
#macro PUDDLE_SLOW_MULT     0.5     // SLOW_PUDDLE: enemy speed while standing in it
#macro FORK_AT              0.35    // Y: share of the range flown before it splits
#macro FORK_ANGLE           24      // Y: degrees either side
#macro BOOMERANG_RANGE      110     // U: distance before it turns back
#macro BOOMERANG_CATCH      10      // U: caught when this close to the player

// --- Training target (filing cabinet) -------------------------------------------
#macro CABINET_HP           80      // filing cabinet training target (shows its health)
#macro CABINET_RESPAWN_FRAMES 120
#macro HIT_FLASH_FRAMES     6
#macro DAMAGE_NUMBER_FRAMES 40

// --- Board strip (GUI) ---------------------------------------------------------
#macro GUI_W                640     // GUI is drawn at half the game's pixel size so the strip stays small
#macro GUI_H                360
#macro UI_KEY_PITCH         14      // GUI pixels per 1u keycap (the key art is 13 px plus a 1 px gap)
#macro UI_ROW_PITCH         15
#macro UI_STRIP_X           8
#macro UI_STRIP_BOTTOM      6
#macro UI_KEY_FLASH_FRAMES  8
#macro UI_CARET_BLINK       16      // frames per caret blink half-cycle

// --- Audio ---------------------------------------------------------------------
#macro SFX_CLICK_GAIN       0.55
#macro SFX_CLICK_PITCH_MIN  0.9
#macro SFX_CLICK_PITCH_MAX  1.12
#macro SFX_BELL_GAIN        0.6

// --- Debug ---------------------------------------------------------------------
#macro BOARD_MENU_KEY       192     // backquote (`), the key under Esc: opens and closes the board menu
#macro BOARD_MENU_KEY_ALT   ord("B")   // second key for the board menu (Mac and non-US layouts move or rename backquote)
#macro DEBUG_TOAST_FRAMES   150

// --- UI colours -------------------------------------------------------------------
#macro UI_LABEL_COLOUR      $857470   // keycap label grey-blue (BGR), from Kenney's key labels
#macro UI_FONT_SPACE        3         // advance for a space or a character the font does not have
#macro UI_KEY_ART_W         13        // width of spr_keycap (art constant)
#macro UI_KEY_CAP           4         // left and right caps kept when a key is stretched
#macro UI_TEXT_TOP          4         // label offset from the top of a keycap
#macro UI_TEXT_H            6         // font height including the Q descender

// --- Aiming (arrow keys) ------------------------------------------------------
#macro AIM_TARGET_DISTANCE  72      // lobbed and targeted shots land this far ahead of the player
#macro SHOT_INHERIT         0.25    // share of the player's velocity a shot inherits (strafing bends shots slightly)

// --- Plain shot (no typed keys on the board) ----------------------------------
#macro PLAIN_DAMAGE_MULT    0.6     // weak
#macro PLAIN_SPEED_MULT     0.75
#macro PLAIN_RANGE_MULT     0.6     // modest range
#macro PLAIN_HEAT           1
#macro SFX_PLAIN_GAIN       0.45

// --- Heat and Overclock ----------------------------------
#macro HEAT_OVERCLOCK       100     // at or above this you are Overclocked and the next hit crashes
#macro HEAT_CAP             150     // Heat stops rising here
#macro HEAT_TIER_1          40      // RGB Surge
#macro HEAT_TIER_2          70      // Arcing (also the chain-lightning Return threshold)
#macro HEAT_RETURN_VENT     10      // vented by a Carriage Return, times Enter's tier multiplier
#macro HEAT_IDLE_DELAY      30      // frames without typing before idle venting starts
#macro HIT_INVULN_FRAMES    60      // brief invulnerability after a hit
#macro OVERCLOCK_DAMAGE_MULT 1.5
#macro OVERCLOCK_FIRE_MULT  1.5     // beats come this much faster
#macro OVERCLOCK_SPEED_MULT 1.25
#macro SFX_HEAT_PITCH       0.35    // extra key-click pitch at HEAT_OVERCLOCK (scales with Heat)
#macro PLAYER_HURT_RADIUS   5       // how close an enemy attack must be to the player's feet

// --- Crash -----------------------------------------------------------------------
#macro CRASH_FREEZE_FRAMES  36      // freeze and shake before the error screen
#macro CRASH_SHAKE          5
#macro CRASH_INPUT_DELAY    20      // frames on the error screen before a key restarts

// --- Dashes ----------------------------------------------------------------------
#macro DASH_SPEED           5.0     // Shift dash
#macro DASH_FRAMES          9
#macro DASH_COOLDOWN        45
#macro DASH_INVULN_FRAMES   16
#macro DECOY_FRAMES         90      // the afterimage decoy enemies chase
#macro TAB_DASH_SPEED       4.5     // Tab: lateral dash
#macro TAB_DASH_FRAMES      8
#macro TAB_DASH_COOLDOWN    40

// --- Passive and typed key effects -----------------------------------------------
#macro SHIFT_UPPER_DAMAGE   2.0     // Left Shift capitalises the next typed key: bigger, slower, double damage
#macro SHIFT_UPPER_SIZE     1.6
#macro SHIFT_UPPER_SPEED    0.75
#macro SHIFT_NEIGHBOUR_SPEED 1.3    // keys next to a Shift: faster shots ...
#macro SHIFT_NEIGHBOUR_PIERCE 1     // ... that pierce this many extra enemies
#macro MINUS_HURT_MULT      0.6     // Minus: smaller hitbox
#macro MINUS_ACCEL_MULT     1.6     // faster acceleration and turning
#macro MINUS_DASH_COOLDOWN_MULT 0.6 // shorter dash cooldown
#macro EQUALS_SHARE         0.3     // Equals: portion of damage shared ...
#macro EQUALS_RADIUS        40      // ... with enemies this close to the target
#macro ESPRESSO_FRAMES      180     // Espresso fire-rate boost duration (3 s), refreshed when typed again
#macro ESPRESSO_FIRE_MULT   1.5
#macro COMMA_SPLIT          3       // sub-projectiles on impact
#macro COMMA_SPLIT_RHYTHM   5       // when fire was held without a break since the row began
#macro COMMA_SPREAD         80      // fan of the sub-projectiles, degrees
#macro COMMA_CHILD_DAMAGE   0.5     // each sub-projectile's share of the parent's damage
#macro COMMA_SHOT_DAMAGE    0.5     // the comma's own small shot (nothing before it)
#macro ERASER_RANGE         30      // Backspace eraser sweep reach ...
#macro ERASER_ARC           100     // ... and width in degrees
#macro ERASER_FRAMES        10
#macro REWIND_DAMAGE_MULT   2       // the rewound last shot deals double damage on the way back
#macro REWIND_SPEED         5
#macro REWIND_COOL          8       // Heat cooled when it arrives
#macro CHAIN_DAMAGE         4       // Carriage Return chain lightning per enemy, times Enter's tier
#macro CHAIN_PULL_RADIUS    140     // loose keycaps this close are yanked toward you
#macro RETURN_RESET_TIER    3       // Enter at this tier or higher resets the dash and Tab cooldowns

// --- Enemies ---------------------------------------------------------------------
#macro SHOT_KNOCKBACK       1.2     // knockback speed from a normal hit
#macro KNOCKBACK_FRICTION   0.82
#macro DEATH_BURST_BITS     10
#macro ENEMY_RESPAWN_FRAMES 300     // test room: a destroyed machine reboots at its start after this
#macro ENEMY_SIGHT_LIFT     8       // line-of-sight checks run this far above the feet
#macro MACHINE_TILT         9       // degrees a machine leans into its movement
#macro MACHINE_TILT_LERP    0.2
// Shredder Hound: zigzags in, revs (the tell), lunges. Only the lunge hurts.
#macro HOUND_HP             14
#macro HOUND_SPEED          1.7     // chase speed (the player walks at PLAYER_SPEED)
#macro HOUND_AGGRO          170     // starts chasing inside this range
#macro HOUND_ZIGZAG         55      // zigzag swing either side of the player, degrees
#macro HOUND_ZIGZAG_FRAMES  26      // frames per swing (randomised a little)
#macro HOUND_LUNGE_RANGE    56      // revs when this close
#macro HOUND_WINDUP_FRAMES  30      // the half-second tell
#macro HOUND_LUNGE_SPEED    4.2
#macro HOUND_LUNGE_FRAMES   16
#macro HOUND_RECOVER_FRAMES 30
#macro HOUND_HIT_RADIUS     9       // lunge contact reach
// Jamming Printer: keeps its distance, shudders (the tell), spits an ink blob in an arc.
#macro PRINTER_HP           22
#macro PRINTER_SPEED        0.8
#macro PRINTER_AGGRO        190
#macro PRINTER_RANGE_MIN    80      // backs away when the player is closer than this
#macro PRINTER_RANGE_MAX    140     // closes in when the player is further than this
#macro PRINTER_WINDUP_FRAMES 40     // the tell: rattles and the landing spot is marked
#macro PRINTER_RECOVER_FRAMES 55    // between attacks (ink blob and fan alternate)
#macro INK_FLIGHT_FRAMES    40      // the blob's arc
#macro INK_ARC_HEIGHT       34
#macro INK_HIT_RADIUS       12      // landing on you costs Heat
#macro INK_PUDDLE_RADIUS    20
#macro INK_PUDDLE_FRAMES    200     // the puddle lasts a few seconds
#macro INK_SLOW_MULT        0.55    // your speed while standing in ink
#macro INK_DEATH_PUDDLE_RADIUS 26   // the splash a destroyed printer leaves
#macro ENEMY_STUN_FRAMES    20

// --- Keycap drops and pickups --------------------------------------------------
#macro DROP_CHANCE          0.35    // chance an enemy drops a keycap on death
#macro DROP_WEIGHT_BASE     1
#macro DROP_WEIGHT_NOT_OWNED 3      // weight multiplier for keys you do not own
#macro DROP_WEIGHT_BUILT    3       // weight multiplier for keys whose effect is built
#macro DROP_TACTILE_CHANCE  0.2     // otherwise Membrane
#macro DROP_TIER_UP_FLOOR   3       // from this floor, normal drops start a tier higher (the Vault: one more)
#macro PICKUP_RADIUS        9
#macro PICKUP_MAGNET_RADIUS 28      // short pull toward the player
#macro PICKUP_MAGNET_SPEED  2.2
#macro PICKUP_BOB_HEIGHT    2       // floor keycaps bob this many pixels
#macro PICKUP_PULL_SPEED    4       // chain-lightning yank
#macro CARD_FRAMES          180     // pickup card on screen (3 s)
#macro CARD_SLIDE_FRAMES    12
#macro UI_CARD_W            210     // pickup card width in GUI pixels
#macro SFX_PICKUP_PITCH_STEP 0.12   // pickup sound pitch per tier above Membrane

// --- Board menu ----------------------------------------------------------------
#macro MENU_SLOWDOWN        10      // the world advances one frame in this many while the menu is open
#macro MENU_KEY_PITCH       14      // menu pixels per 1u keycap (the menu is drawn on a 320 x 180 grid)
#macro MENU_SHAKE_FRAMES    12

// --- Tutorial prompts (obj_tutorial) ---------------------------------------------
#macro SAVE_FILE            "overclock.ini"   // ini save (works on the web build)
#macro TUT_MIN_FRAMES       60      // a prompt stays at least this long once shown
#macro TUT_FADE_FRAMES      12
#macro TUT_MOVE_DISTANCE    48      // pixels walked before "move" counts as done
#macro TUT_AIM_FRAMES       45      // frames of holding an arrow before "fire" counts as done
#macro TUT_INFO_FRAMES      300     // prompts that only inform go after 5 s
#macro TUT_TEXT_SCALE       2       // GUI scale of the prompt line
#macro TUT_ABOVE_STRIP      46      // GUI pixels between the prompt line and the top of the board strip

// --- keys: number row, Zero, Tab, Semicolon, Quote, brackets, Full Stop, Right Shift -------
// Number keys 1-9: a floating digit orbits you (blocks enemy projectiles, contact damage) and boosts the key below.
#macro ORBITAL_RADIUS       24      // the ring's radius (every number orbital shares one ring)
#macro ORBITAL_SPEED        3       // the ring's turn, degrees per frame
#macro ORBITAL_SQUASH       0.6     // the ring is flattened vertically to match the top-down view
#macro ORBITAL_SLIDE        0.12    // share of the gap closed each frame when orbitals re-space (a number gained or lost)
#macro ORBITAL_SIZE         5       // contact radius
#macro ORBITAL_DAMAGE       2       // per touch, times the number key's tier
#macro ORBITAL_HIT_COOLDOWN 20      // frames before the same orbital can hit the same enemy again
#macro ONE_LOOP_MULT        3       // 1: the key below's first shot each loop
#macro DOUBLE_FIRE_DELAY    6       // 2: frames between the two shots
#macro FAN_SPREAD           30      // 3: degrees across the three-way fan
#macro WALL_BOUNCES         4       // 4: wall bounces
#macro CRIT_EVERY           5       // 5: every fifth shot is a crit
#macro CRIT_MULT            2       // a crit is x2 damage (crits only come from keys)
#macro CRIT_KNOCKBACK       4       // 5: knockback speed of its crit
#macro BANK_MAX             6       // 6: charges banked
#macro BANK_FRAMES          30      // 6: one charge per half second without holding an arrow
#macro BANK_DUMP_SPACING    4       // 6: frames between the dumped shots
#macro JACKPOT_ODDS         7       // 7: a 1 in 7 chance
#macro JACKPOT_MULT         7       // 7: x7 damage (counts as a crit)
#macro BURST_COUNT          8       // 8: mini shots on impact
#macro BURST_CHILD_DAMAGE   0.3     // 8: each mini shot's share of the damage
#macro ORBIT_FIRST_FRAMES   30      // 9: frames circling you before launch
#macro ORBIT_FIRST_RADIUS   14      // 9: circling distance
#macro ZERO_MULT            2       // 0: doubles the effect of the key below
#macro ZERO_CRIT_VENT       6       // 0: Heat vented when you land a crit
// Typed flow keys
#macro INDENT_MULT          2       // Tab: the key after the skipped one
#macro SEMICOLON_PAUSE      20      // Semicolon: the pause for effect, frames
#macro SEMICOLON_MULT       2       // Semicolon: the next key's power
#macro QUOTE_MULT           0.5     // Quote: repeats the last shot on the row at half power
// Shot effects
#macro KNOCKBACK_HUGE_SPEED 5       // Full Stop (and K): massive knockback
#macro KEY_STUN_FRAMES      60      // Full Stop (and J): stun
// Capacitor sockets (the four corners): an EMP on every fifth activation
#macro EMP_EVERY            5
#macro EMP_RADIUS           72
#macro EMP_DAMAGE           3
#macro EMP_STUN_FRAMES      75
#macro EMP_FRAMES           18      // the ring's expansion

// --- Typing feedback (keystroke stamps, callouts, the paper tape, links on the strip) -----------
#macro STAMP_FRAMES         30      // a typed key's stamp stays beside the player this long (half a second)
#macro STAMP_POP_FRAMES     5       // ... popping up over this many frames
#macro STAMP_AHEAD          13      // game pixels from the shot origin toward the aim: the shot leaves through it
#macro STAMP_SCALE          1       // GUI scale of a stamp (the GUI is twice the game's resolution)
#macro CALLOUT_FULL_USES    5       // each callout word is shown large this many times, then small
#macro CALLOUT_FRAMES_FULL  45
#macro CALLOUT_FRAMES_SMALL 30
#macro CALLOUT_MAX          4       // callout words on screen at once; a new one pushes out the oldest
#macro TAPE_SCALE           2       // GUI scale of the typed-line tape above the board strip
#macro TAPE_HOLD_FRAMES     90      // a finished line stays on the tape this long after its Return
#macro VOLLEY_FLASH_FRAMES  8       // the wide muzzle flash of a bracket volley
#macro TEST_FIRE_BEAT_FRAMES 50     // board menu Test fire: menu frames per beat (slow motion)
#macro TEST_FIRE_MAX_FRAMES 1200    // Test fire stops after this many simulated frames (one loop of the board)
#macro PLAIN_LINE_KEYS      1       // each plain shot counts as one keystroke on the line
#macro PLAIN_LINE_LENGTH    4       // plain shots that make a line (a Carriage Return follows if Enter is owned)

// --- Per-floor difficulty. Index = floor number: 0 teaches, 1 gentle, 2 serious, 4-5 deadly.
#macro DIFF_ENEMY_HP        [0.6, 0.8, 1.0, 1.3, 1.7, 2.1]      // enemy health multiplier
#macro DIFF_MOVE_SPEED      [0.8, 0.9, 1.0, 1.1, 1.2, 1.3]      // enemy movement multiplier
#macro DIFF_ATTACK_RATE     [0.7, 0.85, 1.0, 1.25, 1.5, 1.75]   // divides attack cooldowns (wind-ups never shrink)
#macro DIFF_BULLET_COUNT    [0, 0, 1, 1, 2, 3]                   // extra bullets added to every pattern
#macro DIFF_BULLET_SPEED    [0.75, 0.85, 1.0, 1.1, 1.22, 1.35]  // enemy bullet speed multiplier
#macro DIFF_WAVE_SIZE       [3, 3, 4, 5, 6, 7]                   // machines per wave
#macro DIFF_WAVES           [1, 2, 3, 3, 4, 5]                   // waves per encounter
#macro DIFF_ELITE_SHARE     [0, 0, 0.1, 0.2, 0.3, 0.45]          // share of machines that spawn Overclocked
#macro DIFF_HEAT_PER_HIT    [20, 25, 30, 35, 40, 50]             // Heat added by a hit below 100
#macro DIFF_PASSIVE_VENT    [0.3, 0.25, 0.2, 0.15, 0.12, 0.1]    // Heat vented per frame while not typing
#macro DIFF_PRINTER_FAN     [3, 3, 3, 5, 5, 5]                   // Jamming Printer fan size (five on later floors)
#macro FLOOR_MAX            5

// --- Enemy bullets (scr_bullets) ---------------------------------------------------
#macro EBULLET_SPEED        1.9     // base speed of an enemy bullet, times the floor's DIFF_BULLET_SPEED
#macro EBULLET_RADIUS       3       // drawn size; the hit test uses EBULLET_HIT_RADIUS
#macro EBULLET_HIT_RADIUS   2
#macro EBULLET_LIFE         420     // frames before a stray bullet expires
#macro EBULLET_FADE_IN      6       // frames a new bullet takes to become solid (it can hurt from the start)
#macro ONSCREEN_MARGIN      8       // machines only start an attack this far inside the camera view
// Shredder Hound (packs, shred trail)
#macro HOUND_IDLE_FRAMES    12      // short idle before chasing again
#macro HOUND_PACK_SPREAD    40      // degrees between pack members' approach angles (they flank)
#macro SHRED_EVERY          2       // frames between shred pieces dropped along a lunge
#macro SHRED_FRAMES         70      // a shred piece lasts this long
#macro SHRED_ARM_FRAMES     8       // and only hurts after this (so it is visible first)
#macro SHRED_RADIUS         4
// Jamming Printer fan (alternates with the ink blob)
#macro PRINTER_FAN_SPREAD   44      // degrees across the fan
#macro PRINTER_FAN_SPEED    1.15    // times EBULLET_SPEED
// Riot Bot: advances behind a frontal shield, sweeps a laser pointer
#macro RIOT_HP              40
#macro RIOT_SPEED           0.45
#macro RIOT_AGGRO           220
#macro RIOT_TURN            1.2     // degrees per frame the shield turns toward you (flank it)
#macro RIOT_SHIELD_ARC      70      // shots arriving within this many degrees of the shield's front are blocked
#macro RIOT_RANGE           150     // starts a sweep within this distance
#macro RIOT_WINDUP_FRAMES   42      // the faint line shows where the sweep starts
#macro RIOT_SWEEP_FRAMES    70
#macro RIOT_SWEEP_ARC       110     // degrees swept
#macro RIOT_LASER_RANGE     220
#macro RIOT_LASER_WIDTH     3       // hit distance from the beam
#macro RIOT_RECOVER_FRAMES  90
// IT Ticket Swarm: small, fast, fragile, flocking in sine waves
#macro TICKET_HP            2
#macro TICKET_SPEED         1.5
#macro TICKET_WAVE_AMP      22      // sine-wave swing, pixels
#macro TICKET_WAVE_FRAMES   48      // frames per swing
#macro TICKET_DART_RANGE    44
#macro TICKET_WINDUP_FRAMES 22
#macro TICKET_DART_SPEED    3.6
#macro TICKET_DART_FRAMES   12
#macro TICKET_RECOVER_FRAMES 40
#macro TICKET_HIT_RADIUS    5
#macro TICKET_FLOCK         5       // tickets per flock
// Desk Fan turret: stationary, radial bursts on a rhythm, airflow pushes your shots
#macro FAN_HP               26
#macro FAN_AGGRO            200
#macro FAN_WINDUP_FRAMES    40
#macro FAN_BURSTS           3       // bursts per volley, on a rhythm
#macro FAN_BURST_GAP        16      // frames between bursts
#macro FAN_BURST_COUNT      10      // bullets per radial burst (before the floor's extras)
#macro FAN_RECOVER_FRAMES   80
#macro FAN_WIND_RANGE       110     // airflow reach
#macro FAN_WIND_ARC         50      // airflow cone, degrees across
#macro FAN_WIND_PUSH        0.045   // share of the angle to the wind's heading turned per frame
#macro FAN_SWAY             50      // the head oscillates this many degrees either side
#macro FAN_SWAY_FRAMES      240
// Elites ("Overclocked" machines)
#macro ELITE_HP_MULT        2
#macro ELITE_SPEED_MULT     1.25
#macro ELITE_DROP_TIER2     0.6     // elites always drop a keycap, Tactile at this chance, otherwise Linear
// Encounters and waves
#macro SPAWN_WARN_FRAMES    60      // a spawn marker shows this long before its machine appears
#macro SPAWN_MIN_DIST       72      // never spawn a machine closer than this to the player
#macro WAVE_NEXT_SHARE      0.25    // the next wave comes when at most this share of the current one is left
#macro WAVE_GAP_FRAMES      40      // short breath between waves
#macro ENCOUNTER_REARM_FRAMES 600   // test room: a cleared zone re-arms after this long with you outside it

// --- Tutorial floor (rm_tutorial) --------------------------------
#macro TUT_PANEL_SCALE      2       // GUI scale of the two-line explanation
#macro TUT_HEAT_PAD_RATE    0.6     // Heat per frame standing in the server exhaust (room 8)
#macro TUT_STREAM_EVERY     5       // frames between bullets in the dash room's stream
#macro TUT_CABINET_HP       10      // the cabinet blocking the first door
#macro DOOR_OPEN_FRAMES     20

// ---------------------------------------------------------------- the remaining keys
#macro CONSEC_BONUS         0.2     // per extra number in the longest consecutive run: ring speed and contact damage
// Esc (passive): Emergency Abort
#macro ABORT_FREEZE_FRAMES  36      // time stands still this long
#macro ABORT_NOVA_RADIUS    120
#macro ABORT_NOVA_DAMAGE    10
#macro ABORT_INVULN_FRAMES  90
// Caps Lock: Overclock mode (separate from Heat Overclock; a hit only crashes at 100+)
#macro CAPS_KEYCODE         20      // the Caps Lock key (Q also toggles)
#macro CAPS_OUTPUT_MULT     1.5
#macro CAPS_FIRE_MULT       1.4
#macro CAPS_SPEED_MULT      1.2
#macro CAPS_HEAT_MULT       1.75    // Heat build-up while lit
#macro CAPS_HIT_HEAT_MULT   1.5     // and the incoming risk: hits cost more Heat
// Space (rail): the bullet-clearing slam and the boost to keys above it
#macro SPACE_COOLDOWN       360
#macro SPACE_SLAM_DAMAGE    4
#macro SPACE_SLAM_KNOCK     4
#macro SPACE_AREA_MULT      1.6     // size and area of shots from keys above it
#macro SPACE_KNOCK_MULT     2
// Right Alt (AltGr): keys above it burn
#macro BURN_FRAMES          150
#macro BURN_DPS             3       // damage per second
// Left Alt: faster venting while not firing
#macro ALT_IDLE_VENT_MULT   2.5
// Q: Queue
#macro QUEUE_RELEASE        2       // shots released per held shot at the next Return
#macro QUEUE_HOVER          10      // held shots hover this far above you
// R: Reply All (paper plane)
#macro HOMING_TURN          4       // degrees per frame
#macro HOMING_RANGE         140
// T: Tape
#macro TAPE_RADIUS          26
#macro TAPE_DAMAGE_MULT     2.5
// I: I-Beam, Backslash and Slash: lasers, L: Laser Pointer
#macro BEAM_RANGE           170
#macro BEAM_WIDTH           3
#macro BEAM_SHOW_FRAMES     8
#macro BEAM_BOUNCES         2       // Backslash ricochets off walls this many times
#macro DIAG_ANGLE           45      // Backslash and Slash fire this far either side of the aim
#macro SWEEP_FRAMES         36      // L: the beam lasts this long
#macro SWEEP_TURN           5       // degrees per frame it turns toward your aim
#macro SWEEP_START          50      // it starts this far behind the aim and sweeps in
#macro SWEEP_TICK           6       // frames between hits on the same enemy
#macro SWEEP_DAMAGE_MULT    0.35    // per tick
// O: O-Ring
#macro RING_MAX_RADIUS      64
#macro RING_FRAMES          22
// F: Flag
#macro FLAG_FRAMES          480
#macro FLAG_BONUS           0.35    // flagged enemies take this much more damage
// G: Glue
#macro ROOT_FRAMES          120
// H: Highlighter
#macro HIGHLIGHT_EVERY      6       // pixels between burning trail marks
#macro HIGHLIGHT_FRAMES     150
#macro HIGHLIGHT_RADIUS     5
// K: Kickback
#macro RECOIL_PUSH          3.5     // shove on you (pixels per frame, decays)
#macro RECOIL_FRICTION      0.8
// Z: Zzz
#macro SLEEP_FRAMES         240
#macro SLEEP_BONUS          0.6     // sleeping enemies take this much more damage
// X: X-Acto
#macro SLASH_RANGE          28
#macro SLASH_ARC            110
#macro SLASH_FRAMES         8
// C: Corrosive Coffee
#macro CORRODE_RADIUS       16
#macro CORRODE_FRAMES       240
#macro CORRODE_DPS          5
// V: Vacuum
#macro VACUUM_RADIUS        60
#macro VACUUM_FRAMES        30
#macro VACUUM_PULL          0.9     // pixels per frame
// N: Sticky Note
#macro STICKY_BONUS         0.1     // per note, stacking
#macro STICKY_MAX           10
// M: Magnet
#macro MAGNET_RADIUS        150
// Shifted symbols: ! * ?
#macro ALERT_RADIUS         56
#macro ALERT_DAMAGE_MULT    2       // a high-crit shockwave: it is a crit (x2) on top of this
#macro FEAR_FRAMES          150
#macro STAR_COUNT           8
#macro WILD_FRAMES          180     // burn, poison, freeze and charm last this long
#macro POISON_DPS           4
#macro CHARM_TOUCH_DAMAGE   6       // a charmed machine rams other machines
#macro CHARM_TOUCH_COOLDOWN 30
#macro WILD_MIMIC_CHANCE    0.25    // with an unequipped stash key: mimic it instead of rolling an effect (one in four)
// Statuses on machines
#macro STATUS_TICK          15      // damage-over-time ticks every this many frames

// ---------------------------------------------------------------- the modifier rail and shortcuts
#macro WIN_CHOICES          3
#macro MENU_CHOICES         2
#macro UNDO_FRAMES          210     // Ctrl+Z rewinds about three and a half seconds
#macro UNDO_INVULN_FRAMES   60
#macro COPY_EVERY           10      // Ctrl+C: every tenth shot is copied
#macro PASTE_COUNT          5       // pasted as a five-projectile cluster
#macro PASTE_SPREAD         24
#macro CUT_RANGE            32      // Ctrl+X: hits this close are "close range"
#macro CUT_CHUNK            0.12    // share of max health sliced off
#macro CUT_DROP_CHANCE      0.25
#macro COOLANT_VENT         25      // Heat vented by a coolant pickup
#macro CAFFEINE_FRAMES      240     // a caffeine pickup's fire-rate boost
#macro BUFF_PICKUP_FRAMES   600     // pickups vanish after this long
#macro MARK_FRAMES          600     // Ctrl+F
#macro MARK_TURN            9       // degrees per frame toward the marked target ("sharply")
#macro SELECT_ALL_MULT      2.5     // Ctrl+A
#macro PRINT_COPIES         2       // Ctrl+P: paper copies per Return
#macro PRINT_SPREAD         20
#macro ALT_TAB_WINDOW       40      // Alt+Tab: frames after switching aim or pausing fire that count
#macro ALT_TAB_MULT         2
#macro FORCE_QUIT_HEAT      60      // Alt+F4's recoil
#macro ERASURE_BONUS        0.01    // Shift+Delete: damage per kill, for the run
#macro ERASURE_MAX          0.5
#macro STEER_TURN           4       // Steering: degrees per frame
#macro STEER_RANGE          160
#macro MOBA_PERIOD          480     // Q+W+E+R: an orbital strike every eight seconds
#macro MOBA_WARN_FRAMES     40
#macro MOBA_RADIUS          30
#macro MOBA_DAMAGE          30
#macro XFACTOR_LENGTH       150     // each arm of the cross
#macro SHORTCUT_CARD_FRAMES 240

// ---------------------------------------------------------------- scrap, the kiosk and the copier
#macro SCRAP_MIN            1
#macro SCRAP_MAX            3
#macro SCRAP_ELITE_BONUS    5
#macro SCRAP_PROP_MIN       1
#macro SCRAP_PROP_MAX       2
#macro PROP_HP              8       // small props break after a few hits
#macro SCRAP_MAGNET_RADIUS  40
#macro KIOSK_PRICE_BASE     6       // a keycap costs this ...
#macro KIOSK_PRICE_TIER     4       // ... plus this per tier above Membrane
#macro KIOSK_REROLL_BASE    2
#macro KIOSK_REROLL_STEP    2       // each reroll costs this much more
#macro KIOSK_UPGRADE_BASE   5       // upgrading costs this ...
#macro KIOSK_UPGRADE_TIER   5       // ... plus this per current tier above Membrane
#macro COPIER_JAM_CHANCE    0.3
#macro COPIER_PRICE_BASE    8       // a copy costs this much scrap ...
#macro COPIER_PRICE_STEP    4       // ... plus this for every copy made earlier in the run
#macro STATION_STAND_FRAMES 30      // stand on a kiosk or copier mat this long to open it
#macro TAB_SNAP_GAP         18      // Tab spawn snap: the doubled shot starts this far in front of its target
#macro TAB_TARGET_RANGE     220     // Tab target-swap picks machines this close

// ---------------------------------------------------------------- held triggers (no modifier combos)
#macro FORCE_QUIT_HOLD      30      // Alt+F4 (Force Quit): hold the 4 key this long (half a second)
#macro TASK_MANAGER_HOLD    60      // Ctrl+Alt+Delete (Task Manager): hold Backspace this long (one second)

// ---------------------------------------------------------------- floor generation
#macro TS_ROOM_COLS         17      // columns in the room builder sheet (ts_room_builder): tile id = row * 17 + column
#macro FLOOR_W              64      // the floor grid, in tiles (outer walls included)
#macro FLOOR_H              64
#macro FLOOR_MARGIN         3       // tiles of dark void drawn around the outer walls
#macro FLOOR_TOP_WALL       3       // rows of wall along the top (top + two rows of wall face)
#macro FLOOR_LAST           5       // floors 1 to 5, then the boss floor
#macro BOSS_FLOOR           6
#macro ZONES_MIN            6
#macro ZONES_MAX            9
#macro ZONE_MIN_W           13      // a zone is at least this many tiles wide ...
#macro ZONE_MIN_H           11      // ... and this tall (inside its walls)
#macro DOOR_W               4       // a doorway between zones, tiles (wide enough to fight through)
#macro DOOR_EXTRA_AT        22      // a shared wall at least this long gets a second doorway
#macro GLASS_PANE           3       // glass partition panes are this many tiles long
#macro GLASS_CHANCE         0.55    // each pane of a shared wall (away from the doorway) is glass at this chance
#macro FLOORGEN_TRIES       60      // attempts before giving up on a seed (each retry shifts the seed)
#macro FLOORGEN_MAX_BRIDGES 1       // at most this many zone links whose loss would cut the floor in two
#macro POI_CLEAR            2       // tiles kept free of furniture in front of doorways and points of interest

// Points of interest and the elevator holdout
#macro VAULT_WAVES_BONUS    1       // the Keycap Vault's encounter: one more wave ...
#macro VAULT_SIZE_BONUS     2       // ... bigger waves ...
#macro VAULT_ELITE_BONUS    0.25    // ... and more elites
#macro HOLDOUT_FRAMES       [0, 1200, 1500, 1800, 2100, 2400]   // the Freight Elevator holdout, per floor (frames)
#macro HOLDOUT_GAP          150     // frames between holdout waves once the last one is mostly down
#macro RIDE_VENT_FRAMES     60      // the ride: Heat drains to 0 over this long (shown on the ride screen)

// Culling: instances well outside the view sleep (deactivated) so a full floor runs smoothly, web included
#macro CULL_MARGIN          160     // pixels beyond the view edge that stay awake
#macro CULL_EVERY           10      // frames between culling passes

// ---------------------------------------------------------------- destructibles
#macro GLASS_HP             6       // a glass pane breaks after this much shot damage
#macro CUBICLE_HP           14      // cubicle walls (partitions) break after a few hits
#macro COOLER_HP            5
#macro PRINTER_PROP_HP      8
#macro COOLER_PUDDLE_RADIUS 22
#macro COOLER_PUDDLE_FRAMES 600
#macro PRINTER_INK_RADIUS   20      // a smashed printer bursts into ink: a puddle ...
#macro PRINTER_INK_DAMAGE   4       // ... and a splash that hurts machines nearby
#macro PROP_KEY_CHANCE      0.04    // a smashed prop sometimes drops a keycap
#macro CHAIR_SHOVE          2.6     // a shot shoves a rolling chair this hard (times the shot's knockback)
#macro CHAIR_DASH_SHOVE     5       // dashing into a chair
#macro CHAIR_FRICTION       0.9
#macro CHAIR_HIT_SPEED      1.6     // a chair moving at least this fast damages machines it runs into ...
#macro CHAIR_HIT_DAMAGE     3       // ... this much per pixel-per-frame of speed

// ---------------------------------------------------------------- Server Juggernaut
#macro JUGG_HP              60
#macro JUGG_SPEED           0.32
#macro JUGG_TURN            1.2     // degrees per frame its front turns toward you
#macro JUGG_FRONT_ARC       110     // damage arriving within this arc of its front ...
#macro JUGG_FRONT_MULT      0.3     // ... is cut to this share
#macro JUGG_AGGRO           200
#macro JUGG_SLAM_RANGE      44      // slams when you are this close
#macro JUGG_SLAM_WINDUP     48
#macro JUGG_SLAM_RADIUS     64
#macro JUGG_SLAM_FRAMES     22      // the ring takes this long to reach full size
#macro JUGG_CONE_EVERY      260     // frames between heat vents (shortened by the floor's attack rate)
#macro JUGG_CONE_WINDUP     54
#macro JUGG_CONE_FRAMES     40
#macro JUGG_CONE_ARC        64
#macro JUGG_CONE_RANGE      96
#macro JUGG_RECOVER         50

// ---------------------------------------------------------------- KERNEL-11 (the boss)
#macro SIM_FIRE_RANGE       170     // the scripted player only holds fire this close to its target
#macro SIM_GAME_SPEED       1200    // difficulty runs (OVERCLOCK_SIM=1): frames per second to ask for
#macro CAM_BOSS_PULL        0.5     // the camera leans this share of the way toward KERNEL-11
#macro CAM_BOSS_EDGE        28      // but keeps the intern at least this far inside the view
#macro KERNEL_HP            900     // three equal segments, one per phase
#macro KERNEL_CORES         3       // cores that rise between phases (break them all to drop the shield)
#macro KERNEL_CORE_HP       40
#macro KERNEL_WINDUP        54      // every pattern's tell
#macro KERNEL_GAP           [0, 70, 60, 40]           // frames between attacks per phase (Caps Lock: faster)
#macro KERNEL_ADD_EVERY     480     // phase 1: server-rack adds every this many frames ...
#macro KERNEL_ADDS_MAX      4       // ... up to this many at once
#macro KERNEL_DELETE_WARN   72      // phase 2: a Delete zone flashes this long ...
#macro KERNEL_DELETE_FRAMES 360     // ... then the floor is gone this long
#macro KERNEL_DELETE_SIZE   56      // pixels across
#macro KERNEL_DELETE_DAMAGE 25      // what an erase does to a machine caught on it
#macro KERNEL_HEAT_PER_DMG  1.1     // phase 3: its own Heat gauge rises with the damage you deal ...
#macro KERNEL_HEAT_VENT     0.12    // ... vents this much per frame ...
#macro KERNEL_STUN_FRAMES   240     // ... and at 100 it crashes (stunned) for this long
#macro KERNEL_STUN_BONUS    0.5     // and takes this much more damage while stunned
#macro RACK_HP              10
#macro RACK_SPEED           0.45
#macro RACK_FIRE_EVERY      130
#macro RACK_WINDUP          36
