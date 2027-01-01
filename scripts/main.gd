extends Node2D
## Lost Ages R02: shared brand foundation; existing gameplay and save identities.
## Keep play fully functional offline. No ads or billing in test releases.

const SaveData = preload("res://scripts/save_data.gd")
const Brand = preload("res://scripts/brand_config.gd")
const BrandTheme = preload("res://scripts/lost_ages_theme.gd")
const LocationCredits = preload("res://scripts/location_credits.gd")
const LocationCatalog = preload("res://scripts/location_catalog.gd")
const RelicCatalog = preload("res://scripts/relic_catalog.gd")
const QuestRules = preload("res://scripts/quest_rules.gd")
const QuestProgress=preload("res://scripts/quest_progress.gd")
const V07Visuals=preload("res://scripts/v07_visual_math.gd")
const COLS := 8
const ROWS := 8
var CELL := 82.0
var ORIGIN := Vector2(32, 429)
const BASE_SIZE := Vector2(720, 1440)
const LEVEL_COUNT := 12
const GAMEPLAY_SCREENS := ["playing","paused","victory","failure","recovery","tutorial"]
const RELIC_SCREENS := ["relic_reveal","relic_detail"]
# Visible bounds of the approved 640x360 lockup, with a small transparent margin.
const LOGO_SOURCE := Rect2(24,38,593,280)
const WORLD_NAMES := ["RUNIC HALL", "TEMPLE OF THE SUN", "JADE GARDENS", "ARCANE ARCHIVE"]
const WORLD_SHORT := ["NORSE", "EGYPT", "EAST ASIA", "ARCANE"]
const ACHIEVEMENT_IDS := ["first_match","first_victory","perfect_clear","combo_master",
    "first_relic","restored_world","ten_quests","all_worlds"]
const ACHIEVEMENT_TITLES := ["FIRST SPARK","QUEST BEGINS","PERFECT CLEAR","COMBO MASTER",
    "RELIC HUNTER","WORLD RESTORER","TEN QUESTS","WORLD EXPLORER"]
const ACHIEVEMENT_DETAIL := ["Make a match","Complete a quest","Clear every gem","Trigger a cascade",
    "Find any relic","Restore a whole world","Complete 10 quests","Win in all four worlds"]
const WORLD_TAGLINES := [
    "The Viking Stones",
    "Mysteries of the Nile",
    "The Shrine of Symbols",
    "The Forgotten Library"
]
const SYMBOLS := [
    ["ᚠ", "ᚢ", "ᚦ", "ᚱ", "ᚹ", "ᛟ"],
    ["𓂀", "𓆣", "𓇳", "𓃭", "𓅓", "𓋹"],
    ["山", "水", "火", "月", "あ", "한"],
    ["ᚠ", "𓂀", "山", "ᚱ", "あ", "𓋹"]
]
const GEM_COLORS := [
    Color("#bc75ff"), Color("#ed76b8"), Color("#eec25e"),
    Color("#6fcaff"), Color("#72e2cf"), Color("#9dec7d")
]
const GOLD := BrandTheme.ACCENT # legacy name, now shared UI accent
const CREAM := BrandTheme.TEXT
const MUTED := BrandTheme.MUTED
const INK := Color("#30203d")
const NAVY := BrandTheme.BACKGROUND
const VIOLET := Color("#46306f")
const TEAL := Color("#235b68")
const PANEL := BrandTheme.SURFACE

var save = SaveData.new()
var state := "menu"
var settings_return := "menu"
var previous_screen := "menu"
var world_index := 0
var mode := "quest"
var start_gems := 0
var moves_used := 0
var undo_left := 3
var undo_history: Array[Dictionary] = []
var fall_ghosts: Array[Dictionary] = []
var fall_age := 1.0
var level := 1
var board: Array[int] = []
var powers: Array[int] = [] # 1 row, 2 column, 3 wildcard, 4 area
var locks: Array[int] = []
var seal_types: Array[int] = []
var current_relic := ""
var album_world := 0
var victory_spark_age := 0.0
var threshold_flash_age := 0.0
var draw_layout_landscape := false
var draw_layout_tablet_portrait := false
var reference_moves := 12
var boosters_used := 0
var impact_fx: Array[Dictionary] = []
var booster_fx := ""
var booster_age := 1.0
var booster_cell := -1
var booster_tile := -1
var rewind_cells: Array[int] = []
var rewind_previous: Array[int] = []
var relic_textures: Dictionary = {}
var location_textures: Dictionary = {}
var image_credit_index:=0
var impact_flash := 0.0
var swap_ghosts: Array[Dictionary] = []
var swap_age := 1.0
var rejected_cells: Array[int] = []
var reject_age := 1.0
var music_alt_player: AudioStreamPlayer
var world_tracks: Array[AudioStream] = []
var music_track_id := -1

var score := 0
var moves_left := 24
var collected := 0
var objective_type := "collect"
var target_glyph := 0
var target_amount := 8
var score_target := 1600
var hints_left := 3
var shuffles_left := 2
var hammers_left := 2
var hammer_mode := false
var selected := -1
var hint_cells: Array[int] = []
var hint_until := 0
var last_action_at := 0
var status_message := "Match three or more identical glyphs!"
var earned_stars := 0
var recovery_used := false
var bonus_rescue_used := false
var ad_activity:Object
var reward_ticket:=0
var ad_failed:=false
var guide_open:=false
var power_tip:=0
const POWER_HELP:=["","Row • clears across","Column • clears vertically","Color • clears matching gems","Burst • clears a 3 × 3 area"]
var confirming_test_reward := false
var rescue_preview_enabled := OS.has_feature("debug") and OS.has_feature("rewarded_rescue_preview")
var ui_font: Font
var display_font: Font
var art: Dictionary = {}
var render_tick := -1
var glyph_fonts: Array[Font] = []
var gems: Array[Texture2D] = []
var backgrounds: Array[Texture2D] = []
var scene_bg: Texture2D
var logo: Texture2D
var sound_players: Dictionary = {}
var music_player: AudioStreamPlayer
var touch_start := Vector2.ZERO
var touch_down := false
var sparkles: Array[Dictionary] = []
var popups: Array[Dictionary] = []
var clock := 0.0
var next_auto_hint_at := 0
var settings_scroll := 0
var pending_transition := "home"
var reveal_started := 0.0
var victory_at := -100.0
var detail_world := 0
var detail_slot := 0

func _ready() -> void:
    randomize()
    save.load_all()
    mode = str(save.data.get("mode", "quest"))
    if mode not in ["quest", "arcade"]:
        mode = "quest"
    # Explicit vector fonts and MSDF prevent fuzzy glyphs at non-integer
    # Android tablet scales. Fallback remains available offline.
    ui_font = load("res://assets/fonts/NotoSans-Regular.ttf") as Font
    if ui_font == null:
        ui_font = ThemeDB.fallback_font
    _configure_font_for_tablet(ui_font)
    display_font = load("res://assets/v03/DejaVuSerif-Bold.ttf") as Font
    if display_font == null:
        display_font = ui_font
    _configure_font_for_tablet(display_font)
    for filename in [
        "NotoSansRunic-Regular.ttf",
        "NotoSansEgyptianHieroglyphs-Regular.ttf",
        "NotoSansJP.ttf",
        "NotoSansKR.ttf"
    ]:
        var f: Font = ui_font
        var path: String = "res://assets/fonts/" + str(filename)
        if ResourceLoader.exists(path):
            var loaded := load(path) as Font
            if loaded != null:
                _configure_font_for_tablet(loaded)
                f = loaded
        glyph_fonts.append(f)
    for i in range(6):
        gems.append(load("res://assets/v07/gem_%s.png" % i) as Texture2D)
    for item in ["runes", "egypt", "asia", "mixed"]:
        backgrounds.append(load("res://assets/v03/%s_scene.png" % item) as Texture2D)
    scene_bg = load("res://assets/lost_ages/menu.webp") as Texture2D
    for item in ["title", "button", "ribbon", "parchment", "medallion", "spark"]:
        var file_name: String = "hud_medallion" if item == "medallion" else ("title_plaque" if item == "title" else ("button_plaque" if item == "button" else ("magic_spark" if item == "spark" else item)))
        art[item] = load("res://assets/v03/" + file_name + ".png") as Texture2D
    art["board_frame"] = load("res://assets/v05/board_frame.png") as Texture2D
    art["render_logo"] = load("res://assets/lost_ages/header.webp") as Texture2D
    art["logo_primary"] = load("res://assets/lost_ages/logo.webp")
    art["cracked"] = load("res://assets/v05/cracked.png") as Texture2D
    art["lock"] = load("res://assets/v05/lock.png") as Texture2D
    art["booster_plate"] = load("res://assets/v05/booster_plate.png") as Texture2D
    art["magic_glow"] = load("res://assets/v05/magic_glow.png") as Texture2D
    for fx in ["spark_star","crystal_shard","magic_ring","light_ray","gem_glint"]:
        art[fx]=load("res://assets/v07/%s.png" % fx) as Texture2D
    for wi in range(4):
        for stage in range(5):
            art["world_%s_stage_%s" % [wi,stage]]=load(
                "res://assets/v07/world_%s_stage_%s.png" % [wi,stage]) as Texture2D
        art["mural_%d" % wi] = load("res://assets/v06/mural_%d.png" % wi) as Texture2D
    for i in range(4):
        art["world_%d" % i] = load("res://assets/v03/world_%d.png" % i) as Texture2D
    for i in range(3):
        art["booster_%d" % i] = load("res://assets/v03/booster_%d.png" % i) as Texture2D
    art["undo"] = load("res://assets/v04/undo.png") as Texture2D
    art["stone"] = load("res://assets/v04/stone.png") as Texture2D
    for item in ["tap", "match", "win", "fail", "stone", "seal", "combo", "relic", "land", "ice"]:
        var player := AudioStreamPlayer.new()
        var sound_path: String="res://assets/audio/v06/" + item + ".wav" if item in ["stone","seal","combo","relic","land","ice"] else "res://assets/audio/" + item + ".wav"
        player.stream = load(sound_path)
        player.volume_db = -7
        add_child(player)
        sound_players[item] = player
    for cue in ["hammer","undo"]:
        var player:=AudioStreamPlayer.new()
        var path: String="res://assets/lost_ages/sfx/"+cue+".wav"
        if ResourceLoader.exists(path):
            player.stream=load(path)
            add_child(player)
            sound_players[cue]=player
        else:
            player.free()
    music_player = AudioStreamPlayer.new()
    music_alt_player = AudioStreamPlayer.new()
    add_child(music_player)
    add_child(music_alt_player)
    for track in ["menu", "runes", "egypt", "asia", "mixed"]:
        var stream: AudioStream = load("res://assets/audio/worlds/" + track + ".ogg")
        if stream is AudioStreamOggVorbis:
            (stream as AudioStreamOggVorbis).loop = true
        world_tracks.append(stream)
    _music_state()
    var active: Dictionary = save.data.get("current", {})
    if active.has("world"):
        world_index = clampi(int(active.get("world", 0)), 0, 3)
    # Unacknowledged first-time unlocks survive termination/relaunch.
    var outstanding: Dictionary=save.next_relic_reward()
    if not outstanding.is_empty():
        world_index=clampi(int(outstanding.get("world",0)),0,3)
        state="relic_reveal"
        pending_transition="home"
        reveal_started=clock
    queue_redraw()

func _configure_font_for_tablet(font: Font) -> void:
    if font is FontFile:
        var scalable: FontFile=font as FontFile
        scalable.multichannel_signed_distance_field=true
        scalable.msdf_size=72
        scalable.msdf_pixel_range=12
        scalable.generate_mipmaps=true
        scalable.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_AUTO


func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
        if state == "playing" or state == "paused" or state == "tutorial":
            _save_current()

func _process(delta: float) -> void:
    if confirming_test_reward and ad_activity!=null:
        _reward_result(int(ad_activity.call("pollRescue")))
    clock += delta
    if booster_age<1.0:
        booster_age=minf(1.0,booster_age+delta/.68)
        queue_redraw()
    if victory_spark_age>0.0:
        victory_spark_age=maxf(0.0,victory_spark_age-delta)
    if state=="victory" and not save.next_relic_reward().is_empty() and clock-victory_at>=1.6:
        _offer_relic_reward("next")
    if threshold_flash_age>0.0:
        threshold_flash_age=maxf(0.0,threshold_flash_age-delta)
        queue_redraw()
    if impact_flash > 0.0:
        impact_flash = maxf(0.0, impact_flash-delta*2.1)
        queue_redraw()
    if swap_age < 1.0:
        swap_age = minf(1.0,swap_age+delta/.21)
        if swap_age >= 1.0:swap_ghosts.clear()
        queue_redraw()
    if reject_age < 1.0:
        reject_age = minf(1.0,reject_age+delta/.25)
        if reject_age >= 1.0:rejected_cells.clear()
        queue_redraw()
    for i in range(impact_fx.size()-1,-1,-1):
        var hit: Dictionary = impact_fx[i]
        hit["life"] = float(hit["life"])-delta
        if float(hit["life"])<=0:
            impact_fx.remove_at(i)
        else:
            impact_fx[i] = hit
    if not impact_fx.is_empty():
        queue_redraw()
    if fall_age < 1.0:
        fall_age += delta
        if fall_age >= 0.35:
            fall_ghosts.clear()
        queue_redraw()
    var tick := int(clock * V07Visuals.frame_rate(save.pref("reduce_motion"),save.pref("low_effects")))
    if tick != render_tick:
        render_tick = tick
        queue_redraw()
    if not hint_cells.is_empty() and Time.get_ticks_msec() >= hint_until:
        hint_cells.clear()
        queue_redraw()
    if state == "playing" and save.pref("auto_hints") and next_auto_hint_at > 0 and Time.get_ticks_msec() > next_auto_hint_at:
        hint_cells = _find_hint()
        hint_until = Time.get_ticks_msec() + 1700
        next_auto_hint_at = Time.get_ticks_msec() + 11000
    if not sparkles.is_empty():
        for idx in range(sparkles.size() - 1, -1, -1):
            var p: Dictionary = sparkles[idx]
            p["life"] = float(p["life"]) - delta
            p["pos"] = p["pos"] + p["vel"] * delta
            p["vel"] = p["vel"] + Vector2(0, 90 * delta)
            if float(p["life"]) <= 0:
                sparkles.remove_at(idx)
            else:
                sparkles[idx] = p
        queue_redraw()
    if not popups.is_empty():
        for idx in range(popups.size() - 1, -1, -1):
            var p: Dictionary = popups[idx]
            p["life"] = float(p["life"]) - delta
            if float(p["life"]) <= 0:
                popups.remove_at(idx)
            else:
                popups[idx] = p
        queue_redraw()

func _logical_size() -> Vector2:
    var v:=get_viewport_rect().size
    if v.x>v.y*1.25:return Vector2(1600,900)
    if v.x>v.y*.59:return Vector2(900,1440)
    return BASE_SIZE

func _scale() -> Vector2:
    var s := get_viewport_rect().size
    if s.x <= 0 or s.y <= 0:
        return Vector2.ONE
    var logical:=_logical_size()
    var uniform := minf(s.x / logical.x, s.y / logical.y)
    return Vector2(uniform,uniform)

func _offset() -> Vector2:
    var s := get_viewport_rect().size
    return (s - _logical_size() * _scale()) * 0.5

func _draw() -> void:
    var v:=get_viewport_rect().size
    draw_layout_landscape=v.x>v.y*1.25
    draw_layout_tablet_portrait=not draw_layout_landscape and v.x>v.y*.59
    if draw_layout_landscape:
        CELL=78.0
        ORIGIN=Vector2(42,143)
    elif draw_layout_tablet_portrait:
        CELL=98.0
        ORIGIN=Vector2(51,406)
    else:
        CELL=82.0
        ORIGIN=Vector2(32,429)
    var bg:=_screen_background()
    if bg!=null:
        _draw_cover_background(bg,v)
    else:
        draw_rect(Rect2(Vector2.ZERO,v),NAVY)
    # Unlike the gameplay overlay, the journal is a standalone screen.
    # Shade the entire viewport before scaling, including tablet letterbox edges.
    if state in RELIC_SCREENS:
        draw_rect(Rect2(Vector2.ZERO,v),Color(.02,.012,.065,.78))
    else:
        var restoration:=save.world_stage(world_index)
        var darkening:=maxf(.05,.32-float(restoration)*.065) if state in GAMEPLAY_SCREENS else .11
        draw_rect(Rect2(Vector2.ZERO,v),Color(.03,.007,.05,darkening))
    var extra_x:=90.0 if draw_layout_tablet_portrait and state not in ["playing","paused","victory","failure","recovery","tutorial"] else 0.0
    var shake:=Vector2.ZERO
    if state in GAMEPLAY_SCREENS and save.pref("screen_shake") and not save.pref("reduce_motion") and impact_flash>0.0:
        shake=Vector2(sin(clock*63.0),cos(clock*79.0))*3.0*impact_flash
    draw_set_transform(_offset()+Vector2(extra_x,0)*_scale()+shake,0.0,_scale())
    if draw_layout_landscape:
        if state not in RELIC_SCREENS:_background()
        match state:
            "playing","paused","victory","failure","recovery","tutorial":
                _draw_tablet_game()
                if state!="playing" and booster_age>=1.0 and not _scenic_reveal_active():_draw_tablet_overlay()
            "menu":_draw_tablet_menu()
            "levels":_draw_tablet_levels()
            "collection":_draw_tablet_collection()
            "relic_detail":_draw_relic_detail(true)
            "relic_reveal":_draw_relic_reveal(true)
            "settings","settings_fx":_draw_tablet_settings()
            "image_credits":_draw_image_credits(true)
            "progress":_draw_tablet_progress()
            "achievements":_draw_achievements(true)
            "reset_confirm":
                _draw_tablet_settings()
                _draw_reset_confirm(true)
    elif draw_layout_tablet_portrait and state in ["playing","paused","victory","failure","recovery","tutorial"]:
        _background()
        _draw_portrait_tablet_game()
        if state!="playing" and booster_age>=1.0 and not _scenic_reveal_active():_draw_portrait_tablet_overlay()
    else:
        if state not in RELIC_SCREENS:_background()
        match state:
            "menu":_draw_menu()
            "levels":_draw_levels()
            "settings":_draw_settings()
            "settings_fx":_draw_effects_settings()
            "image_credits":_draw_image_credits(false)
            "progress":_draw_progress()
            "achievements":_draw_achievements(false)
            "collection":_draw_collection()
            "relic_detail":_draw_relic_detail(false)
            "relic_reveal":_draw_relic_reveal(false)
            "playing","paused","victory","failure","recovery","tutorial":
                _draw_game()
                if state=="paused" and booster_age>=1.0:_draw_pause()
                elif state=="victory" and booster_age>=1.0 and not _scenic_reveal_active():_draw_result(true)
                elif state=="failure" and booster_age>=1.0:_draw_result(false)
                elif state=="recovery" and booster_age>=1.0:_draw_recovery()
                elif state=="tutorial" and booster_age>=1.0:_draw_tutorial()
            "reset_confirm":
                _draw_settings()
                _draw_reset_confirm()
    _draw_help()
    draw_set_transform(Vector2.ZERO)

func _help_rect()->Rect2:
    if draw_layout_landscape:return Rect2(555,623,490,67)
    if draw_layout_tablet_portrait:return Rect2(200,922,500,67)
    return Rect2(116,932,488,64)

func _draw_help()->void:
    var cx:=_help_rect().get_center().x
    if state=="paused":
        _button(_help_rect(),"HOW TO PLAY",false,24)
        if guide_open:
            var y:=130 if draw_layout_landscape else 420
            _panel(Rect2(cx-320,y,640,590),Color("#302041"),true)
            _fancy("HOW TO PLAY",cx,y+76,38)
            _label("Swap neighbors to match 3. Tap a powered gem.",cx,y+138,21,CREAM,true)
            for i in range(1,5):
                _label(POWER_HELP[i],cx,y+155+i*56,24,GOLD,true)
            _label("Quest stars • 75% / 85% / 100%",cx,y+452,22,CREAM,true)
            _button(Rect2(cx-205,y+486,410,76),"BACK TO PAUSE",true,23)
    elif state=="playing" and power_tip>0:
        var idx:=powers.find(power_tip)
        if idx<0:return
        var center:=ORIGIN+Vector2(idx%8+0.5,floori(idx/8.0)+0.5)*CELL
        draw_arc(center,CELL*0.47,0,TAU,48,GOLD,4,true)
        var pt:=Vector2(1136,139) if draw_layout_landscape else Vector2(cx,ORIGIN.y-46)
        _panel(Rect2(pt-Vector2(308,38),Vector2(616,76)),Color("#302041"),true)
        _label("Tap the ringed gem",pt.x,pt.y-5,18,CREAM,true)
        _label(POWER_HELP[power_tip],pt.x,pt.y+23,21,GOLD,true)

func _next_relic()->String:
    for slot in range(4):
        if not save.has_relic(world_index,slot):return "Next relic • Level %d" % ((slot+1)*3)
    return "All four relics collected"

func _draw_cover_background(texture:Texture2D,destination:Vector2) -> void:
    # Draw the backdrop exactly once, before logical-size UI transforms.
    # Center-crop instead of stretching or repeating it in overlapping bands.
    var size: Vector2=texture.get_size()
    var scale_factor:float=maxf(destination.x/size.x,destination.y/size.y)
    var sampled:Vector2=destination/scale_factor
    var source:=Rect2((size-sampled)*.5,sampled)
    draw_texture_rect_region(texture,Rect2(Vector2.ZERO,destination),source)

func _gear_icon(rect:Rect2) -> void:
    _rect(rect,Color("#2d1b46"),13,GOLD,3)
    var center:Vector2=rect.get_center()
    draw_arc(center,rect.size.x*.18,0,TAU,32,GOLD,3,true)
    for i in range(8):
        var angle:float=float(i)*TAU/8.0
        var direction:=Vector2(cos(angle),sin(angle))
        draw_line(center+direction*rect.size.x*.22,
            center+direction*rect.size.x*.34,GOLD,4,true)

func _tex(key: String, rect: Rect2, tint: Color = Color.WHITE) -> void:
    var tex: Texture2D = art.get(key, null) as Texture2D
    if tex != null:
        draw_texture_rect(tex, rect, false, tint)

func _screen_background() -> Texture2D:
    if state in GAMEPLAY_SCREENS and backgrounds.size()==4:
        return backgrounds[world_index]
    return scene_bg

func _background() -> void:
    # The full-screen cover (or fallback) was already drawn once in _draw.
    if state in GAMEPLAY_SCREENS:
        _draw_restored_world()
    # Lightweight atmospheric dust, warm lens glow and cold rune shimmer.
    if save.pref("ambient_motion") and not save.pref("reduce_motion"):
        for i in range(34):
            var bounds:=_logical_size()
            var pos := Vector2(11.0 + fposmod(float(i * 211 + 71), bounds.x-20.0), 22.0 + fposmod(float(i * 293 + 47), bounds.y-30.0))
            var movement := Vector2(sin(clock * 0.31 + float(i)) * 4.5, -fposmod(clock * float(3+i%4), 140.0))
            var alpha := 0.10 + 0.12*(.5+.5*sin(clock * 1.8+float(i)))
            var world_color: Color=GEM_COLORS[(i+world_index)%6] if world_index==3 else Color(1,.88,.59) if world_index==1 else Color(.72,1,.82) if world_index==2 else Color(.7,.85,1)
            draw_circle(pos+movement,1.0+float(i%3)*.6,Color(world_color.r,world_color.g,world_color.b,alpha))

func _draw_restored_world() -> void:
    # Background/environment FX are presentation-only: current stage comes
    # directly from the saved relic progress and is never overwritten.
    var stage:=save.world_stage(world_index)
    var target:=_logical_size()
    var key: String="world_%s_stage_%s" % [world_index,stage]
    var motion:=V07Visuals.parallax(clock,world_index,
        save.pref("reduce_motion") or save.pref("low_effects") or not save.pref("ambient_motion"))
    var tint:=Color(1,1,1,V07Visuals.atmosphere_alpha(stage,save.pref("reduce_motion")))
    _tex(key,Rect2(motion-Vector2(5,5),target+Vector2(10,10)),tint)
    if not save.pref("ambient_motion") or save.pref("reduce_motion"):
        return
    # World-specific, deterministic, low-cost drifting magical details.
    # Keep the center of the puzzle quiet so tile symbols remain legible.
    var n:=10 if save.pref("low_effects") else 26
    for k in range(n):
        var px:=fposmod(float(k*151+world_index*37),target.x)
        var py:=fposmod(float(k*281+stage*19)-clock*(5.0+float(k%4)*2.0),target.y)
        var margin:=px<target.x*.22 or px>target.x*.78 or py<target.y*.24 or py>target.y*.81
        if not margin:continue
        var opacity: float=(.15+float(stage)*.035)*(.60+.40*sin(float(k)*1.9+clock*.7))
        var tint_color: Color=GEM_COLORS[(k+world_index)%6]
        if world_index==1:tint_color=Color(1,.82,.43)
        elif world_index==2:tint_color=Color(1,.69,.8)
        elif world_index==0:tint_color=Color(.63,.87,1)
        var pos:=Vector2(px+sin(clock*.35+k)*9,py)
        if world_index==2:
            # Falling blossom petals.
            draw_arc(pos,3.5,float(k),float(k)+PI,5,
                Color(tint_color.r,tint_color.g,tint_color.b,opacity+.06),2.0,true)
        elif world_index==1:
            # Desert motes, lit by the restored temple.
            draw_circle(pos,1.1+float(k%3)*.45,
                Color(tint_color.r,tint_color.g,tint_color.b,opacity))
        elif world_index==0:
            # Cold northern runic frost motes.
            draw_line(pos-Vector2(3,0),pos+Vector2(3,0),
                Color(tint_color.r,tint_color.g,tint_color.b,opacity),1.5,true)
            draw_line(pos-Vector2(0,3),pos+Vector2(0,3),
                Color(tint_color.r,tint_color.g,tint_color.b,opacity),1.5,true)
        else:
            draw_arc(pos,3.5,clock+k,clock+k+PI*1.7,8,
                Color(tint_color.r,tint_color.g,tint_color.b,opacity+.04),1.5,true)


func _rect(rect: Rect2, color: Color, radius: int = 16, border: Color = Color.TRANSPARENT, bw: int = 0) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(radius)
    if bw > 0:
        style.border_color = border
        style.set_border_width_all(bw)
    draw_style_box(style, rect)

func _panel(rect: Rect2, color: Color = PANEL, ornate: bool = true, fill_alpha: float = 0.94) -> void:
    _rect(Rect2(rect.position + Vector2(0, 5), rect.size), Color(0.015, 0.008, 0.032, 0.45), 18)
    draw_style_box(BrandTheme.panel(color,fill_alpha,ornate),rect)

func _label(value: String, x: float, y: float, size: int, color: Color = CREAM, center: bool = false, font_override: Font = null) -> void:
    var f: Font = ui_font if font_override == null else font_override
    var point_size := size + (2 if save.pref("large_text") and font_override == null else 0)
    var draw_x := x
    if center:
        draw_x -= f.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, point_size).x / 2.0
    # Keep a precise, restrained shadow. The previous 1x3-pixel offset
    # made small tablet labels look double-printed when fractionally scaled.
    if size>=25:
        draw_string(f, Vector2(draw_x+0.6,y+1.25), value, HORIZONTAL_ALIGNMENT_LEFT, -1,
            point_size, Color(.016,.008,.03,.68))
    draw_string(f, Vector2(draw_x,y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, point_size, color)

func _fancy(value: String, x: float, y: float, size: int, center: bool = true) -> void:
    _label(value, x, y, size, CREAM, center)

func _button(rect: Rect2, value: String, selected_style: bool = false, size: int = 24) -> void:
    draw_style_box(BrandTheme.button(selected_style),rect)
    var color:=BrandTheme.button_text(selected_style)
    var f:Font=ui_font if ui_font!=null else ThemeDB.fallback_font
    var point_size:=size+(2 if save.pref("large_text") else 0)
    while point_size>12 and f.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size).x>rect.size.x-18:
        point_size-=1
    var pos:=rect.get_center()-Vector2(f.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size).x*.5,-point_size*.35)
    draw_string(f,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size,color)

func _title(value: String, subtitle: String = "") -> void:
    _panel(Rect2(38,65,644,142),BrandTheme.SURFACE,false)
    _fancy(value, 360, 134, 37)
    if not subtitle.is_empty():
        _label(subtitle, 360, 173, 21, MUTED, true)

func _glyph_font(tile: int) -> Font:
    if world_index == 0: return glyph_fonts[0]
    if world_index == 1: return glyph_fonts[1]
    if world_index == 2: return glyph_fonts[3] if tile == 5 else glyph_fonts[2]
    if tile in [0, 3]: return glyph_fonts[0]
    if tile in [1, 5]: return glyph_fonts[1]
    return glyph_fonts[2]

func _world_symbol(world: int) -> String:
    return ["ᚠ","𓂀","山","ᛟ"][world]

func _world_font(world: int) -> Font:
    return [glyph_fonts[0],glyph_fonts[1],glyph_fonts[2],glyph_fonts[0]][world]

func _logo_rect(bounds:Rect2,source_size:Vector2)->Rect2:
    var factor:=minf(bounds.size.x/source_size.x,bounds.size.y/source_size.y)
    var size:=source_size*factor
    return Rect2(bounds.get_center()-size*.5,size)

func _draw_logo(x: float, y: float, w: float, h: float) -> void:
    # Fit the visible lockup instead of its oversized transparent canvas.
    # Keep the approved texture unchanged and preserve its proportions.
    var logo: Texture2D=art.get("render_logo")
    if logo==null:
        _fancy(Brand.TITLE_LINE_1,x+w/2,y+h*.55,32)
        return
    var ratio:=logo.get_size()/Vector2(640,360)
    var source:=Rect2(LOGO_SOURCE.position*ratio,LOGO_SOURCE.size*ratio)
    draw_texture_rect_region(logo,_logo_rect(Rect2(x,y,w,h),source.size),source)

func _draw_menu() -> void:
    _draw_logo(85,20,550,250)
    _gear_icon(Rect2(629,81,69,69))
    _label(Brand.TAGLINE,360,299,22,CREAM,true)
    _panel(Rect2(52,333,616,313),Color("#2e1d4b"),true,.92)
    _tex("world_%d" % world_index,Rect2(387,371,257,207),Color(1,1,1,.94))
    _label("CURRENT ADVENTURE",231,386,22,GOLD,true)
    _label(_world_symbol(world_index),229,479,81,CREAM,true,_world_font(world_index))
    _fancy(WORLD_SHORT[world_index],227,530,28)
    _label("LEVEL %s / %s" % [save.unlocked_level(world_index),LEVEL_COUNT]
        if mode=="quest" else "UNLIMITED MATCHES",226,566,19,CREAM,true)
    _button(Rect2(483,525,154,54),"LEVEL MAP",false,18)
    _button(Rect2(87,583,248,59),"QUEST",mode=="quest",21)
    _button(Rect2(377,583,245,59),"ARCADE",mode=="arcade",21)
    var current:Dictionary=save.data.get("current",{})
    var can_resume:bool=str(current.get("mode",""))==mode and int(current.get("world",-1))==world_index
    _button(Rect2(55,675,610,82),"CONTINUE" if can_resume else ("BEGIN QUEST" if mode=="quest" else "PLAY ARCADE"),true,29)
    _fancy("CHOOSE YOUR WORLD",360,806,27)
    for i in range(4):
        var xx:=51+(i%2)*314
        var yy:=835+int(i/2)*112
        _panel(Rect2(xx,yy,300,95),Color("#3d255a") if world_index==i else Color("#2b1b44"),false,.94)
        _tex("world_%d" % i,Rect2(xx+15,yy+10,87,75))
        _label(WORLD_SHORT[i],xx+199,yy+41,20,GOLD if world_index==i else CREAM,true)
        _label("LEVEL %s / 12" % save.unlocked_level(i),xx+199,yy+69,16,MUTED,true)
    _button(Rect2(50,1097,298,69),"PROGRESS",false,22)
    _button(Rect2(372,1097,298,69),"RELICS",false,22)
    if save.unseen_relic_count()>0:
        _rect(Rect2(628,1098,40,28),Color("#ad3765"),12,GOLD,2)
        _label(str(save.unseen_relic_count()),647,1118,16,CREAM,true)
    _label(Brand.DISPLAY_NAME+"  •  "+Brand.VERSION,360,1329,16,MUTED,true)

func _map_rect(index:int,wide:bool=false)->Rect2:
    if wide:
        var col:int=index%6
        var row:int=int(index/6)
        var routed_col:int=col if row%2==0 else 5-col
        return Rect2(275+routed_col*206,190+row*280,180,214)
    var col:int=index%4
    var row:int=int(index/4)
    var routed_col:int=col if row%2==0 else 3-col
    return Rect2(53+routed_col*159,387+row*220,145,166)

func _draw_map_links(wide:bool=false)->void:
    for index in range(LEVEL_COUNT-1):
        var first:Rect2=_map_rect(index,wide)
        var second:Rect2=_map_rect(index+1,wide)
        var start:Vector2=first.get_center()
        var end:Vector2=second.get_center()
        var completed:bool=int(save.best_result(world_index,index+1).get("stars",0))>0
        draw_line(start,end,Color(.72,.47,.92,.45),14 if wide else 9,true)
        draw_line(start,end,GOLD if completed else Color("#75688b"),
            5 if wide else 3,true)

func _draw_levels() -> void:
    _title("WORLD MAP",WORLD_NAMES[world_index])
    _button(Rect2(48,225,144,63),"BACK")
    _label(_next_relic(),360,334,20,CREAM,true)
    _draw_map_links()
    for idx in range(LEVEL_COUNT):
        var lvl:int=idx+1
        var rect:Rect2=_map_rect(idx)
        var unlocked:bool=lvl<=save.unlocked_level(world_index)
        var stars:int=int(save.best_result(world_index,lvl).get("stars",0))
        _panel(rect,Color("#4f296c") if unlocked else Color("#252039"),true,.97)
        _label(str(lvl),rect.get_center().x,rect.position.y+50,34,CREAM if unlocked else MUTED,true)
        _fit_label(LocationCatalog.title(world_index,lvl),rect.get_center().x,rect.position.y+95,19,rect.size.x-14,CREAM if unlocked else MUTED)
        _label("★".repeat(stars) if stars>0 else ("PLAY" if unlocked else "LOCKED"),
            rect.get_center().x,rect.position.y+136,18,GOLD if unlocked else MUTED,true)
        if lvl%3==0:
            var slot:int=int(lvl/3)-1
            _draw_relic_photo(world_index,slot,Rect2(rect.end.x-43,rect.position.y+4,38,38),save.has_relic(world_index,slot))
    _fancy("WORLD RESTORATION %s / 4" % save.world_stage(world_index),360,1145,24)
    _label("Milestone artifacts unlock at levels 3, 6, 9 and 12.",360,1190,17,CREAM,true)
    _button(Rect2(100,1252,520,75),"PLAY CURRENT LEVEL",true,25)


func _draw_progress() -> void:
    _title("YOUR ADVENTURE","Every star is saved on this device")
    _button(Rect2(52,225,154,64),"BACK")
    _panel(Rect2(44,330,632,725),Color("#33234b"),true)
    _fancy(str(save.total_stars()),360,453,80)
    _label("STARS EARNED",360,507,28,CREAM,true)
    for i in range(4):
        var yy := 545 + i * 112
        _tex("world_%d" % i, Rect2(79,yy-26,83,77))
        _label(WORLD_SHORT[i],178,yy+5,25,CREAM)
        _label("LEVEL %s / %s" % [save.unlocked_level(i),LEVEL_COUNT],178,yy+34,19,MUTED)
        _rect(Rect2(178,yy+46,447,14),Color("#483d60"),7)
        _rect(Rect2(178,yy+46,maxf(11,447.0*float(save.unlocked_level(i)-1)/float(LEVEL_COUNT)),14),Color("#f0c067"),7)
    _label("ARCADE BEST: %s" % int(save.data.get("arcade_best", 0)),360,1135,21,GOLD,true)
    _label("COMPLETED LEVELS: %s / 48" % save.completion_count(),360,1175,20,CREAM,true)
    var achievements:Array=ACHIEVEMENT_IDS
    var count:int=0
    for id in achievements:
        if bool(save.data["achievements"].get(id,false)):count+=1
    _label("ACHIEVEMENTS: %s / %s" % [count,achievements.size()],360,1223,21,GOLD,true)
    _button(Rect2(113,1260,495,70),"ACHIEVEMENTS",false,24)
    if save.unseen_achievement_count()>0:
        _label("NEW %s" % save.unseen_achievement_count(),601,1261,17,Color("#ff9bb9"),true)

func _draw_achievements(wide:bool=false)->void:
    var width:float=1600.0 if wide else 720.0
    var center:float=width*.5
    if wide:
        _fancy("ACHIEVEMENTS",center,88,44)
        _button(Rect2(50,26,200,74),"BACK",false,24)
        _label("Explore all four worlds • Collect eight achievements",center,157,21,CREAM,true)
    else:
        _title("ACHIEVEMENTS","Your discoveries and milestones")
        _button(Rect2(48,225,154,64),"BACK")
    for i in range(ACHIEVEMENT_IDS.size()):
        var completed:bool=bool(save.data.get("achievements",{}).get(ACHIEVEMENT_IDS[i],false))
        var col:int=i%4 if wide else i%2
        var row:int=int(i/4) if wide else int(i/2)
        var box:Rect2=Rect2(95+col*353,233+row*284,328,240) if wide else Rect2(44+col*327,363+row*218,303,196)
        _panel(box,Color("#45315d") if completed else Color("#262139"),true,.95)
        _label("✦" if completed else "◇",box.get_center().x,box.position.y+66,47,GOLD if completed else MUTED,true)
        _fancy(ACHIEVEMENT_TITLES[i],box.get_center().x,box.position.y+111,20 if not wide else 22)
        _label(ACHIEVEMENT_DETAIL[i],box.get_center().x,box.position.y+151,16,CREAM if completed else MUTED,true)
        _label("UNLOCKED" if completed else "LOCKED",box.get_center().x,box.end.y-18,16,GOLD if completed else MUTED,true)
    var achieved:int=0
    for id in ACHIEVEMENT_IDS:
        if bool(save.data.get("achievements",{}).get(id,false)):achieved+=1
    _label("%s / %s ACHIEVEMENTS" % [achieved,ACHIEVEMENT_IDS.size()],center,836 if wide else 1289,23,GOLD,true)

func _draw_settings() -> void:
    _title("SETTINGS","The way you like to play")
    _button(Rect2(49,217,153,65),"BACK")
    _panel(Rect2(46,303,628,910),Color("#312348"),true,0.98)
    var rows := [
        ["Music","music"],["Sound effects","sfx"],["Vibration","haptics"],
        ["Reduce animations","reduce_motion"],["High-contrast gems","color_assist"],
        ["Automatic hints","auto_hints"],["Larger text","large_text"]
    ]
    for i in range(rows.size()):
        var item: Array = rows[i]
        var yy := 341 + i * 82
        _label(str(item[0]),80,yy+28,23,CREAM)
        _rect(Rect2(504,yy-10,125,57),Color("#345c59") if save.pref(str(item[1])) else Color("#513551"),17,Color("#edc481"),3)
        _label("ON" if save.pref(str(item[1])) else "OFF",566,yy+27,23,Color("#d4ffe7") if save.pref(str(item[1])) else CREAM,true)
        if i < rows.size()-1:
            draw_line(Vector2(80,yy+60),Vector2(627,yy+60),Color("#776083"),1.5)
    for i in range(2):
        var name := "Music volume" if i == 0 else "Effects volume"
        var key := "music_volume" if i == 0 else "sfx_volume"
        var yy := 944 + i*74
        _label(name,79,yy,22,CREAM)
        var val := save.setting_int(key,80)
        _rect(Rect2(300,yy-15,292,17),Color("#1a1530"),8,Color("#c7a464"),2)
        _rect(Rect2(300,yy-15,maxf(2,292.0*val/100.0),17),Color("#d6a7f9"),8)
        draw_circle(Vector2(300+292.0*val/100.0,yy-7),15,Color("#ffe2a1"))
        _label("%s%%" % val,629,yy+5,17,CREAM,true)
    _button(Rect2(79,1090,559,68),"VISUAL EFFECTS & ACCESSIBILITY",false,22)
    _button(Rect2(79,1172,559,68),"RESET SAVED PROGRESS",false,22)
    _label("Progress and settings are saved automatically.",360,1282,18,CREAM,true)
    _label("Ads and purchases are disabled in this test version.",360,1307,17,MUTED,true)
    _button(Rect2(79,1332,559,66),"ENVIRONMENT IMAGE CREDITS",false,21)

func _goal_hud() -> Dictionary:
    var collect_goal:=mode=="arcade" and objective_type=="collect"
    var amount:=start_gems-QuestRules.remaining(board) if mode=="quest" else collected if collect_goal else score
    var target:=start_gems if mode=="quest" else target_amount if collect_goal else score_target
    var title:="CLEAR 75% TO PASS" if mode=="quest" else "COLLECT %s GLYPHS" % target if collect_goal else "REACH %s POINTS" % target
    return {"title":title,"amount":amount,"display_amount":clampi(amount,0,maxi(target,0)),"target":target,"ratio":BrandTheme.ratio(amount,target),"collect":collect_goal}

func _draw_game() -> void:
    _draw_logo(90, 4, 540, 166)
    _draw_nav_icons()
    # Reference-style stat badges flank a single parchment level ribbon.
    _tex("medallion", Rect2(14, 176, 183, 88))
    _tex("ribbon", Rect2(197, 190, 320, 66))
    _tex("medallion", Rect2(520, 176, 119, 88))
    _label("SCORE", 105, 197, 15, GOLD, true)
    _fancy(str(score), 105, 245, 35)
    _label("MOVES", 580, 198, 15, GOLD, true)
    _fancy(str(moves_used) if mode=="quest" else str(moves_left), 580, 245, 32)
    _fit_label("LEVEL %s • %s" % [level,LocationCatalog.title(world_index,level)] if mode=="quest" else "ARCADE • %s" % WORLD_SHORT[world_index],356,232,18,290,INK)
    # Compact parchment goal HUD with gem progress and fewer nested boxes.
    _tex("parchment", Rect2(42, 287, 636, 107))
    var hud:=_goal_hud()
    _label(hud.title,168,328,23,INK,false,display_font)
    _label("%s / %s" % [hud.display_amount,hud.target],592,375,22,INK,true,display_font)
    if hud.collect:
        _label(SYMBOLS[world_index][target_glyph],101,367,44,INK,true,_glyph_font(target_glyph))
    elif mode=="quest":
        _label("✦",101,366,41,INK,true)
    _rect(Rect2(176,347,336,22),Color("#473e4c"),12)
    _rect(Rect2(178,349,332.0*hud.ratio,18),BrandTheme.ACCENT,9)
    if mode=="quest":
        _draw_star_checkpoints(Rect2(178,349,332,18),hud.ratio)
    # The rim is behind ALL playable gems; the top row is fully visible.
    _tex("board_frame", Rect2(15, 402, 690, 707))
    _draw_board_scene()
    _draw_tiles()
    _label(status_message,360,1140,19,CREAM,true)
    _draw_booster(0,hints_left,"HINT","booster_0")
    _draw_booster(1,shuffles_left,"SHUFFLE","booster_2")
    _draw_booster(2,hammers_left,"HAMMER","booster_1")
    _draw_booster(3,undo_left,"UNDO","undo")
    if state=="playing" and _eligible_stars()>0:
        _button(Rect2(175,1346,370,65),"CLAIM %s ★ NOW" % _eligible_stars(),true,24)
    _draw_fx()
    _draw_victory_light_wave()

func _draw_board_scene() -> void:
    var path:=LocationCatalog.image_path(world_index,level)
    if not location_textures.has(path):
        location_textures.clear() # Keep only current stage texture live on mobile.
        location_textures[path]=load(path) if ResourceLoader.exists(path) else null
    var tex:=location_textures[path] as Texture2D
    if tex==null:tex=art.get("mural_%d" % world_index) as Texture2D
    if tex==null:return
    var size:=tex.get_size()
    var edge:=minf(size.x,size.y)
    var crop:=Rect2((size-Vector2.ONE*edge)*.5,Vector2.ONE*edge)
    var cleared:=clampf(1.0-float(QuestRules.remaining(board))/maxf(1.0,float(start_gems)),0.0,1.0) if mode=="quest" else 0.0
    draw_texture_rect_region(tex,Rect2(ORIGIN,Vector2.ONE*CELL*8),crop,Color(1,1,1,.64+.36*cleared))

func _scenic_reveal_active() -> bool:
    return state=="victory" and mode=="quest" and earned_stars==3 and start_gems>0 and QuestRules.remaining(board)==0 and clock-victory_at<1.2

func _draw_tiles() -> void:
    if state=="victory" and mode=="quest" and earned_stars==3 and start_gems>0 and QuestRules.remaining(board)==0:
        return
    for row in range(ROWS):
        for col in range(COLS):
            var idx:=row*COLS+col
            var xx:=ORIGIN.x+float(col)*CELL
            var yy:=ORIGIN.y+float(row)*CELL
            var tile:=board[idx]
            var rect:=Rect2(xx+1,yy+1,CELL-2,CELL-2)
            if tile==QuestRules.EMPTY and mode=="quest":
                _rect(rect,Color(.06,.08,.22,.075),4)
                continue
            _rect(rect.grow(-3),Color(.018,.035,.09,.93),10,Color("#304e7f"),1)
            if save.pref("reactive_light") and not save.pref("low_effects") and not impact_fx.is_empty():
                _draw_reactive_socket(rect)
            if tile==QuestRules.WALL:
                _tex("stone",rect)
                continue
            if tile==QuestRules.CRACK:
                _tex("cracked",rect)
                continue
            if tile==QuestRules.EMPTY:
                _rect(rect.grow(-9),Color(.06,.08,.22,.37),8)
                continue
            if rejected_cells.has(idx):
                _rect(rect.grow(3),Color(1,.24,.44,.58*(1.0-reject_age)),13)
            if hint_cells.has(idx):
                _rect(rect.grow(3),Color("#d5fcff"),13)
                draw_arc(rect.get_center(),37,0,TAU,42,Color(.78,.95,1,.59+.3*sin(clock*9.0)),4,true)
            elif selected==idx:
                _rect(rect.grow(3),GOLD,13)
            var hidden:=false
            if fall_age<0.31:
                for ghost in fall_ghosts:
                    if int(ghost["target"])==idx:
                        hidden=true
                        break
            if booster_fx=="undo" and booster_age<1.0 and not save.pref("reduce_motion") and not save.pref("low_effects") and rewind_cells.has(idx):
                hidden=true
            if not hidden:
                _draw_live_gem(rect,tile,idx)
            if locks.size()==64 and locks[idx]>0:
                _draw_seal(rect,idx)

func _draw_star_checkpoints(bar: Rect2,ratio: float) -> void:
    for threshold_value in [0.75,0.85,1.0]:
        var threshold:float=float(threshold_value)
        var x:float=bar.position.x+bar.size.x*threshold
        var earned:bool=ratio>=threshold-.00001
        var gold:Color=Color(.99,.81,.43,.96 if earned else .42)
        draw_line(Vector2(x,bar.position.y-3),Vector2(x,bar.end.y+3),gold,2.5,true)
        if earned and threshold_flash_age>0.0:
            var alpha:float=clampf(threshold_flash_age,0.0,1.0)
            draw_circle(Vector2(x,bar.position.y+bar.size.y*.5),9.0+14.0*(1.0-alpha),
                Color(1,.93,.48,alpha*.34))

func _draw_result_stars(cx:float,cy:float,stars:int,size:int) -> void:
    if stars<=0:
        _label("TRY AGAIN",cx,cy,size,GOLD,true)
        return
    var text_value: String="★".repeat(stars)
    _label(text_value,cx,cy,size,GOLD,true)
    if save.pref("reduce_motion") or victory_spark_age<=0.0:return
    var alpha:=clampf(victory_spark_age/1.2,0.0,1.0)
    for i in range(stars):
        var x:=cx+(float(i)-float(stars-1)*.5)*float(size)*1.05
        var point:=Vector2(x,cy-float(size)*.3)
        draw_arc(point,18.0+21.0*(1.0-alpha),0,TAU,24,
            Color(1,.86,.44,alpha*.64),2,true)
        _tex("spark_star",Rect2(point-Vector2(13,13),Vector2(26,26)),
            Color(1,1,.78,alpha*.42))

func _draw_reactive_socket(rect: Rect2) -> void:
    # Light a *small neighborhood* of each magical impact. Stop after the
    # first nearby impact so 64 sockets do not create runaway draw calls.
    for burst in impact_fx:
        var p:Vector2=burst["pos"]
        var distance:=rect.get_center().distance_to(p)
        if distance > CELL*1.65:continue
        var strength:=pow(1.0-distance/(CELL*1.65),2.0)*clampf(float(burst["life"])/.72,0,1)
        var color:Color=burst["color"]
        _rect(rect.grow(-1),Color.TRANSPARENT,11,
            Color(color.r,color.g,color.b,strength*.72),2)
        break

func _draw_victory_light_wave() -> void:
    if victory_spark_age<=0.0 or save.pref("reduce_motion"):return
    var t:=1.0-clampf(victory_spark_age/1.2,0.0,1.0)
    var center:=ORIGIN+Vector2(CELL*4,CELL*4)
    var quality:float=.5 if save.pref("low_effects") else 1.0
    draw_arc(center,45.0+t*CELL*5.2,0,TAU,64,
        Color(.85,.66,1,.66*(1.0-t)*quality),4.0,true)
    draw_arc(center,22.0+t*CELL*4.7,0,TAU,64,
        Color(1,.84,.47,.38*(1.0-t)*quality),2.0,true)

func _draw_fx() -> void:
    var calm := save.pref("reduce_motion")
    # The render's purple-white matching glow, expanding halo and gold sparks.
    for burst in impact_fx:
        var p: Vector2=burst["pos"]
        var t:=clampf(float(burst["life"])/.72,0.0,1.0)
        var color: Color=burst["color"]
        var radius:=26.0+(1.0-t)*58.0
        # Hold the matched gem momentarily in a purple-white flash before it pops.
        if t>.53 and burst.has("tile"):
            var old_rect:=Rect2(p-Vector2(CELL*.5,CELL*.5),Vector2(CELL-2,CELL-2))
            _draw_live_gem(old_rect,int(burst["tile"]),int(burst["index"]))
            _rect(old_rect.grow(-8),Color(.99,.63,1.0,(t-.53)*.34),11)
        _tex("magic_glow",Rect2(p-Vector2(86,86),Vector2(172,172)),Color(1,1,1,t*.96))
        if save.pref("reactive_light"):
            var rad:float=V07Visuals.shockwave_radius(float(burst["life"]))
            _tex("magic_ring",Rect2(p-Vector2(rad,rad),Vector2(rad*2,rad*2)),
                Color(color.r,color.g,color.b,t*.57))
            if not calm and not save.pref("low_effects"):
                _tex("light_ray",Rect2(p-Vector2(120,145),Vector2(240,290)),
                    Color(color.r,color.g,color.b,t*.32))
        draw_circle(p,50*t,Color(color.r,color.g,color.b,.11*t))
        draw_arc(p,radius,0,TAU,48,Color(.97,.79,1,.63*t),3.5,true)
        draw_arc(p,radius*.72,0,TAU,48,Color(.61,.32,1,.45*t),3,true)
        if not calm:
            var debris:=V07Visuals.debris_count(save.pref("low_effects"),calm,impact_fx.size())
            for shard in range(debris):
                var shard_angle:=float(shard)*TAU/float(maxi(1,debris))+float(burst["index"])*1.57
                var travel:=Vector2(cos(shard_angle),sin(shard_angle))*((1.0-t)*CELL*1.16)
                var fragment_size:=17.0+(1.0-t)*10.0
                _tex("crystal_shard",Rect2(p+travel-Vector2.ONE*fragment_size*.5,
                    Vector2.ONE*fragment_size),
                    Color(color.r,color.g,color.b,t*.74))
            for j in range(8):
                var a:=float(j)*TAU/8.0+clock*.52
                var outer:=p+Vector2(cos(a),sin(a))*(18+(1-t)*56)
                var inner:=p+Vector2(cos(a),sin(a))*(10+(1-t)*35)
                draw_line(inner,outer,Color(1,.86,.48,.75*t),2,true)
                _tex("spark",Rect2(outer-Vector2(8,8),Vector2(16,16)),Color(.95,.75,1,t))
    if swap_age < 1.0:
        var eased:=swap_age*swap_age*(3.0-2.0*swap_age)
        for g in swap_ghosts:
            var pos: Vector2=(g["from"] as Vector2).lerp(g["to"] as Vector2,eased)
            var gem_rect:=Rect2(ORIGIN+pos*CELL+Vector2(1,1),Vector2(CELL-2,CELL-2))
            _draw_live_gem(gem_rect,int(g["value"]),int(g["target"]))
    for p in sparkles:
        var life: float=p["life"]
        var tint: Color=p["color"]
        tint.a=clampf(life/.7,0.0,1.0)
        var pos: Vector2=p["pos"]
        var vel: Vector2=p["vel"]
        if not calm:draw_line(pos,pos-vel*.06,Color(tint.r,tint.g,tint.b,tint.a*.6),2,true)
        _tex("spark_star",Rect2(pos-Vector2(15,15),Vector2(30,30)),tint)
    if fall_age<.31:
        var t:=clampf(fall_age/.31,0.0,1.0)
        var eased:=V07Visuals.gravity_ease(t,calm)
        for ghost in fall_ghosts:
            var pos: Vector2=(ghost["from"] as Vector2).lerp(ghost["to"] as Vector2,eased)
            var rect:=Rect2(ORIGIN+pos*CELL+Vector2(1,1),Vector2(CELL-2,CELL-2))
            _draw_live_gem(rect,int(ghost["value"]),int(ghost["target"]))
    for p in popups:
        var t:=clampf(float(p["life"]),0.0,1.0)
        var pos: Vector2=p["pos"]
        var yy:=pos.y+(1.0-t)*(-58.0)
        var text_value:=str(p["text"])
        var font_size:=39 if not text_value.begins_with("COMBO") else 30
        _label(text_value,pos.x+2,yy+3,font_size,Color(.18,.03,.24,t),true,display_font)
        _label(text_value,pos.x,yy,font_size,Color(1,.86,.57,t),true,display_font)

    _draw_booster_effect()

func _draw_booster_effect() -> void:
    if booster_age>=1.0:return
    var t:=booster_age
    var fade:=1.0-t
    var calm:=save.pref("reduce_motion") or save.pref("low_effects")
    if booster_fx=="hammer" and booster_cell>=0:
        var center:=ORIGIN+Vector2(booster_cell%8+.5,floori(booster_cell/8.0)+.5)*CELL
        if calm:
            draw_arc(center,CELL*.46,0,TAU,32,Color(1,.73,.3,fade),4,true)
            return
        if t<.26:
            if booster_tile>=0 and booster_tile<gems.size() and gems[booster_tile]!=null:
                draw_texture_rect(gems[booster_tile],Rect2(center-Vector2.ONE*CELL*.43,Vector2.ONE*CELL*.86),false)
            var strike:=center+Vector2(CELL*.15,-CELL*(1.4-4.5*t))
            _tex("booster_1",Rect2(strike-Vector2.ONE*CELL*.65,Vector2.ONE*CELL*1.3))
        else:
            var burst:=clampf((t-.26)/.74,0,1)
            var a:=1.0-burst
            draw_circle(center,CELL*.55,Color(1,.80,.43,a*.25))
            draw_arc(center,CELL*(.24+burst*1.05),0,TAU,48,Color(1,.81,.43,a),5,true)
            for i in range(10):
                var angle:=float(i)*TAU/10.0
                var dir:=Vector2.from_angle(angle)
                var start:=center+dir*CELL*.13
                var mid:=center+dir*CELL*.43+dir.rotated(PI/2)*CELL*.085
                var end:=center+dir*CELL*(.61+burst*.65)
                draw_polyline(PackedVector2Array([start,mid,end]),Color(1,.91,.7,a),3,true)
                _tex("crystal_shard",Rect2(end-Vector2.ONE*12,Vector2.ONE*24),Color(1,.76,.45,a))
    elif booster_fx=="undo":
        for idx in rewind_cells:
            var center:=ORIGIN+Vector2(idx%8+.5,floori(idx/8.0)+.5)*CELL
            var phase:=clampf(t*1.5-float(idx/8.0)*.06,0,1)
            var radius:=CELL*(.47 if calm else (.88-.48*phase))
            draw_arc(center,radius,-TAU*phase,TAU*(1.0-phase),32,Color(.29,1,1,fade*.87),3,true)
            if not calm:
                var old_tile:int=rewind_previous[idx] if idx<rewind_previous.size() else -1
                var tile:int=board[idx]
                var shown:int=old_tile if phase<.36 else tile
                var factor:=maxf(.12,1.0-phase/.36) if phase<.36 else minf(1.0,(phase-.36)/.50+.12)
                if shown>=0 and shown<gems.size() and gems[shown]!=null:
                    var side:=CELL*.86*factor
                    draw_texture_rect(gems[shown],Rect2(center-Vector2.ONE*side*.5,Vector2.ONE*side),false)
                _tex("magic_glow",Rect2(center-Vector2.ONE*CELL*.6,Vector2.ONE*CELL*1.2),Color(.2,1,.92,fade*.48))
        _label("REWIND",ORIGIN.x+CELL*4,ORIGIN.y-9,25,Color(.46,1,1,fade),true)

func _modal(dim: float = 0.77) -> void:
    draw_rect(Rect2(0,0,720,1440),Color(0.02,0.01,0.06,dim))

func _draw_pause() -> void:
    _modal()
    _panel(Rect2(69,428,582,568),Color("#302041"),true)
    _fancy("QUEST PAUSED",360,540,44)
    _label("Your progress is saved.",360,594,23,CREAM,true)
    _button(Rect2(116,635,488,78),"RESUME",true,30)
    _button(Rect2(116,738,488,78),"SETTINGS")
    _button(Rect2(116,843,488,78),"SAVE & HOME")

func _draw_result(victory: bool) -> void:
    _modal()
    _panel(Rect2(55, 377, 610, 685), Color("#40294d"), true)
    if mode == "quest":
        var remaining := QuestRules.remaining(board)
        var percent := 100.0 * float(start_gems - remaining) / float(maxi(1, start_gems))
        _fancy("PERFECT CLEAR!" if remaining == 0 else ("LEVEL COMPLETE!" if victory else "NO MATCHES LEFT"), 360, 498, 35)
        _draw_result_stars(360,580,earned_stars,56)
        _label("CLEAR RATE: %.0f%%" % percent, 360, 637, 27, CREAM, true)
        _label("%s of %s gems cleared" % [start_gems - remaining, start_gems], 360, 694, 23, CREAM, true)
        _label("MOVES: %s   •   SCORE: %s" % [moves_used, score], 360, 743, 22, GOLD, true)
        if victory and not save.next_relic_reward().is_empty():
            _label("RELIC FOUND! REVEALING YOUR REWARD...",360,774,18,Color("#ffbadb"),true)
    else:
        _fancy("ARCADE WIN!" if victory else "OUT OF MOVES", 360, 498, 38)
        _draw_result_stars(360,580,earned_stars if victory else 0,55)
        _label("Arcade high score: %s" % int(save.data.get("arcade_best", 0)), 360, 638, 23, CREAM, true)
        _fancy("SCORE %s" % score, 360, 696, 32)
        _label("Keep matching for your next record!", 360, 741, 21, CREAM, true)
    _button(Rect2(112, 792, 496, 76), _result_primary_label(), true, 27)
    _button(Rect2(112, 889, 496, 76), "REPLAY" if victory else "SELECT LEVEL", false, 26)
    _button(Rect2(112, 984, 496, 60), "HOME", false, 24)

func _draw_recovery() -> void:
    _modal()
    _panel(Rect2(64,430,592,546),Color("#38234f"),true)
    _fancy("NO MATCHES REMAIN",360,520,34)
    _label("You've cleared %.0f%% of the gems." % QuestProgress.clear_rate(start_gems,QuestRules.remaining(board)),360,596,24,CREAM,true)
    _label("Reach 75% to complete the level.",360,651,21,GOLD,true)
    _label(_rescue_description(),360,695,20,CREAM,true)
    _button(Rect2(109,751,502,82),_rescue_action_label(),true,29)
    _button(Rect2(109,856,502,73),_rescue_secondary_label(),false,25)

func _draw_tutorial() -> void:
    _modal(0.73)
    _panel(Rect2(72, 445, 576, 505), Color("#392853"), true)
    _fancy("HOW TO PLAY", 360, 536, 38)
    if mode == "quest":
        _label("SWAP ADJACENT GEMS TO MAKE 3+.", 360, 608, 19, CREAM, true)
        _label("Matched gems disappear and fall.", 360, 650, 22, CREAM, true)
        _label("NO NEW GEMS will replace them.", 360, 688, 21, GOLD, true)
        _label("75% = PASS  •  85% = 2 ★  •  100% = 3 ★", 360, 727, 19, CREAM, true)
        _label("Claim victory after 75% or play on.", 360, 763, 20, CREAM, true)
        _label("One free rescue if you get stuck.", 360, 794, 19, CREAM, true)
    else:
        _label("ARCADE MODE", 360, 615, 24, GOLD, true)
        _label("Swap adjacent gems to match 3+.", 360, 668, 23, CREAM, true)
        _label("Fresh gems fall after each match.", 360, 711, 21, CREAM, true)
        _label("Reach your target before moves run out.", 360, 754, 19, CREAM, true)
    _button(Rect2(122, 840, 476, 76), "LET'S PLAY!", true, 30)

func _reset_rect(confirm:bool,wide:bool=false)->Rect2:
    if wide:return Rect2(557,565 if confirm else 460,486,82)
    return Rect2(111,820 if confirm else 723,498,70)

func _draw_reset_confirm(wide:bool=false) -> void:
    var cx:=800.0 if wide else 360.0
    var y:=140.0 if wide else 468.0
    var bounds:=Vector2(1600,900) if wide else BASE_SIZE
    draw_rect(Rect2(Vector2.ZERO,bounds),Color(.02,.01,.07,.83))
    _panel(Rect2(cx-296,y,592,560 if wide else 464),BrandTheme.SURFACE,true)
    _fancy("RESET PROGRESS?",cx,y+93,35)
    _label("Deletes quests, stars, relics and achievements.",cx,y+159,19,CREAM,true)
    _label("Arcade progress is also deleted.",cx,y+192,19,CREAM,true)
    _label("Sound and display settings remain.",cx,y+224,19,MUTED,true)
    _button(_reset_rect(false,wide),"KEEP PROGRESS",true)
    _button(_reset_rect(true,wide),"DELETE SAVES")

func _touch_reset(p:Vector2,wide:bool=false)->void:
    if _reset_rect(false,wide).has_point(p):
        state="settings"
    elif _reset_rect(true,wide).has_point(p):
        save.reset_progress()
        board.clear()
        world_index=0
        album_world=0
        mode="quest"
        hammer_mode=false
        settings_return="menu"
        state="menu"

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        var e := event as InputEventScreenTouch
        if e.pressed:
            touch_start = (e.position-_offset())/_scale()-Vector2(90,0) if draw_layout_tablet_portrait and state not in ["playing","paused","victory","failure","recovery","tutorial"] else (e.position-_offset())/_scale()
            touch_down = true
        elif touch_down:
            touch_down = false
            _gesture(touch_start,(e.position-_offset())/_scale()-Vector2(90,0) if draw_layout_tablet_portrait and state not in ["playing","paused","victory","failure","recovery","tutorial"] else (e.position-_offset())/_scale())
    elif event is InputEventMouseButton and not OS.has_feature("mobile"):
        var e := event as InputEventMouseButton
        if e.button_index == MOUSE_BUTTON_LEFT:
            if e.pressed:
                touch_start = (e.position-_offset())/_scale()-Vector2(90,0) if draw_layout_tablet_portrait and state not in ["playing","paused","victory","failure","recovery","tutorial"] else (e.position-_offset())/_scale()
                touch_down = true
            elif touch_down:
                touch_down = false
                _gesture(touch_start,(e.position-_offset())/_scale()-Vector2(90,0) if draw_layout_tablet_portrait and state not in ["playing","paused","victory","failure","recovery","tutorial"] else (e.position-_offset())/_scale())
    elif event is InputEventKey:
        var e := event as InputEventKey
        if e.pressed and e.keycode in [KEY_ESCAPE,KEY_BACK]:
            _back()

func _inside(point: Vector2, x: float, y: float, w: float, h: float) -> bool:
    return Rect2(x,y,w,h).has_point(point)

func _gesture(start: Vector2, finish: Vector2) -> void:
    if (booster_age<1.0 and state in GAMEPLAY_SCREENS) or _scenic_reveal_active():return
    var p := finish
    if state=="paused" and (guide_open or _help_rect().has_point(p)):
        guide_open=not guide_open
        queue_redraw()
        return
    if state=="playing" and power_tip>0:
        if powers.has(power_tip):
            save.data["power_tips"][str(power_tip)]=true
            save.save_all()
        power_tip=0
    _play_sound("tap")
    if draw_layout_landscape:
        _gesture_tablet(start,finish)
        _music_state()
        queue_redraw()
        return
    if draw_layout_tablet_portrait and state in ["playing","paused","victory","failure","recovery","tutorial"]:
        _gesture_portrait_tablet(start,p)
        _music_state()
        queue_redraw()
        return
    match state:
        "menu": _touch_menu(p)
        "levels": _touch_levels(p)
        "settings": _touch_settings(p)
        "settings_fx":_touch_effects_settings(p)
        "image_credits":_touch_image_credits(p,false)
        "progress":
            if _inside(p,48,225,154,64):
                state="menu"
            elif _inside(p,113,1260,495,70):
                state="achievements"
                save.mark_achievements_seen()
        "achievements":
            if _inside(p,48,225,154,64):state="progress"
        "collection":
            if _inside(p,48,225,154,64):
                state="menu"
            else:
                _touch_collection(p,false)
        "relic_detail":
            _touch_relic_detail(p,false)
        "playing": _touch_game(start,p)
        "relic_reveal":_touch_relic_reveal(p)
        "recovery":_touch_recovery(p)
        "paused": _touch_pause(p)
        "victory","failure": _touch_result(p)
        "tutorial":
            if _inside(p,122,840,476,76):
                save.data["tutorial_done_v06"] = true
                save.mark_tutorial()
                state="playing"
                _save_current()
        "reset_confirm":
            _touch_reset(p)
    _music_state()
    queue_redraw()

func _back() -> void:
    if guide_open:
        guide_open=false
        queue_redraw()
        return
    match state:
        "playing","tutorial":
            state="paused"
            _save_current()
        "recovery":
            if confirming_test_reward:
                _cancel_ad()
            else:
                _skip_recovery()
        "relic_reveal":
            _finish_relic_reward(false)
        "relic_detail":
            state="collection"
        "paused":
            state="playing"
        "levels","progress","collection":
            state="menu"
        "achievements":
            state="progress"
        "settings":
            state=settings_return
        "settings_fx","image_credits":
            state="settings"
        "reset_confirm":
            state="settings"
        "victory","failure":
            state="menu"
        _:
            state="menu"
    _music_state()
    queue_redraw()

func _open_level_map() -> void:
    mode="quest"
    save.data["mode"]=mode
    save.save_all()
    state="levels"

func _toggle_hammer() -> void:
    if hammers_left<=0:
        hammer_mode=false
        status_message="No hammers left."
        return
    hammer_mode=not hammer_mode
    status_message="Tap a gem to break it!" if hammer_mode else "Hammer cancelled."

func _touch_menu(p: Vector2) -> void:
    if _inside(p,629,81,69,69):
        settings_return="menu"
        state="settings"
        return
    if _inside(p,483,525,154,54):
        _open_level_map()
        return
    if _inside(p,87,583,248,59):
        mode="quest"
        save.data["mode"]=mode
        save.save_all()
        return
    if _inside(p,377,583,245,59):
        mode="arcade"
        save.data["mode"]=mode
        save.save_all()
        return
    if _inside(p,55,675,610,82):
        var current:Dictionary=save.data.get("current",{})
        if current.get("mode","")==mode and int(current.get("world",-1))==world_index and _resume_saved():
            return
        _start_level(world_index,save.unlocked_level(world_index) if mode=="quest" else 1)
        return
    for i in range(4):
        var xx:=51+(i%2)*314
        var yy:=835+int(i/2)*112
        if _inside(p,xx,yy,300,95):
            world_index=i
            return
    if _inside(p,50,1097,298,69):
        state="progress"
    elif _inside(p,372,1097,298,69):
        album_world=world_index
        state="collection"

func _touch_levels(p: Vector2) -> void:
    if _inside(p,48,225,144,63):
        state="menu"
        return
    for idx in range(LEVEL_COUNT):
        var r:Rect2=_map_rect(idx)
        if r.has_point(p):
            if idx+1<=save.unlocked_level(world_index):
                _start_level(world_index,idx+1)
            return
    if _inside(p,100,1252,520,75):
        _start_level(world_index,save.unlocked_level(world_index))


func _touch_settings(p: Vector2) -> void:
    if _inside(p,49,217,153,65):
        state=settings_return
        _music_state()
        return
    var pref_keys := ["music","sfx","haptics","reduce_motion","color_assist","auto_hints","large_text"]
    for idx in range(pref_keys.size()):
        if _inside(p,74,341+idx*82-10,558,71):
            save.toggle_pref(pref_keys[idx])
            _music_state()
            return
    for i in range(2):
        var yy := 944 + i * 74
        if _inside(p,277,yy-39,373,58):
            var volume := clampi(int(round((p.x-300) / 292.0 * 100.0 / 10.0) * 10),0,100)
            save.set_int("music_volume" if i==0 else "sfx_volume",volume)
            _music_state()
            return
    if _inside(p,79,1090,559,68):
        state="settings_fx"
    elif _inside(p,79,1172,559,68):
        state="reset_confirm"
    elif _inside(p,79,1332,559,66):
        image_credit_index=0
        state="image_credits"

func _touch_pause(p: Vector2) -> void:
    if _inside(p,116,635,488,78):
        state="playing"
    elif _inside(p,116,738,488,78):
        settings_return="paused"
        state="settings"
    elif _inside(p,116,843,488,78):
        _save_current()
        state="menu"

func _result_primary_label() -> String:
    if mode=="arcade":return "PLAY AGAIN"
    if state!="victory":return "RETRY"
    return "WORLD SELECT" if level==LEVEL_COUNT else "NEXT LEVEL"

func _result_action(action: String) -> void:
    if state not in ["victory","failure"]:return
    var won := state=="victory"
    if won and mode=="quest" and _offer_relic_reward(action):return
    match action:
        "next":
            if mode=="arcade":_start_arcade(world_index)
            elif won and level==LEVEL_COUNT:state="menu"
            else:_start_level(world_index,level+1 if won else level)
        "replay":
            if won:_start_level(world_index,level)
            else:state="levels" if mode=="quest" else "menu"
        "home":state="menu"

func _touch_result(p: Vector2) -> void:
    if _inside(p,112,792,496,76):_result_action("next")
    elif _inside(p,112,889,496,76):_result_action("replay")
    elif _inside(p,112,984,496,60):_result_action("home")

func _touch_recovery(p: Vector2) -> void:
    if _inside(p,109,751,502,82):
        _rescue_action()
    elif _inside(p,109,856,502,73):
        _rescue_secondary_action()

func _touch_game(start: Vector2, p: Vector2) -> void:
    if mode=="quest" and _eligible_stars()>0 and _inside(p,175,1346,370,65):
        _claim_qualified()
        return
    if _inside(p, 10, 55, 77, 76):
        _save_current()
        state = "menu"
        return
    if _inside(p, 638, 176, 82, 86):
        _save_current()
        state = "paused"
        return
    for i in range(4):
        var x := 13 + i * 175
        if _inside(p, x, 1162, 168, 156):
            match i:
                0:
                    if hints_left > 0:
                        hints_left -= 1
                        boosters_used+=1
                        _show_hint()
                        _save_current()
                    else:
                        status_message = "No hints left."
                1:
                    _shuffle()
                2:
                    _toggle_hammer()
                3:
                    _undo_last()
            return
    if fall_age < 0.26:
        return
    var first := _board_index(start)
    if first < 0:
        return
    if hammer_mode:
        hammer_mode = false
        _hammer(first)
        return
    var second := _board_index(p)
    var delta := p - start
    if delta.length() >= 25.0 and (second == first or second < 0):
        if absf(delta.x) > absf(delta.y):
            second = _neighbor(first, 1 if delta.x > 0 else -1, 0)
        else:
            second = _neighbor(first, 0, 1 if delta.y > 0 else -1)
    if second >= 0 and second != first and _adjacent(first, second):
        selected = -1
        _attempt_swap(first, second)
    elif selected >= 0 and selected != first and _adjacent(selected, first):
        _attempt_swap(selected, first)
        selected = -1
    else:
        if selected==first and powers.size()==64 and powers[first]>0:
            _activate_special(first)
        else:
            selected = -1 if selected == first else first

func _board_index(p: Vector2) -> int:
    var delta := p-ORIGIN
    if delta.x<0 or delta.y<0:
        return -1
    var c:=int(delta.x/CELL)
    var r:=int(delta.y/CELL)
    if c>=COLS or r>=ROWS:
        return -1
    return r*COLS+c

func _neighbor(i: int,dx: int,dy: int) -> int:
    var c:=i%COLS+dx
    var r:=int(i/COLS)+dy
    if c<0 or c>=COLS or r<0 or r>=ROWS:
        return -1
    return r*COLS+c

func _adjacent(a: int,b: int) -> bool:
    return abs(a%COLS-b%COLS)+abs(int(a/COLS)-int(b/COLS))==1

func _configure_level(w: int, lvl: int) -> void:
    booster_age=1.0
    world_index = w
    level = lvl
    score_target = 1400 + lvl * 410
    target_glyph = (lvl - 1 + w) % 6
    target_amount = 8 + (lvl - 1) % 5 * 2
    objective_type = "clear" if mode == "quest" else ("score" if lvl % 3 == 0 else "collect")
    moves_left = 25
    moves_used = 0
    score = 0
    collected = 0
    hints_left = 3
    shuffles_left = 2
    hammers_left = 2
    undo_left = 3
    undo_history.clear()
    boosters_used=0
    locks.clear()
    seal_types.clear()
    powers.resize(64)
    powers.fill(0)
    current_relic=""
    impact_fx.clear()
    hammer_mode = false
    selected = -1
    hint_cells.clear()
    status_message = "Clear the stones! No new gems will appear." if mode == "quest" else "Match 3 or more gems for points!"
    earned_stars = 0
    threshold_flash_age=0.0
    victory_spark_age=0.0
    recovery_used=false
    bonus_rescue_used=false
    _cancel_ad()
    ad_failed=false
    power_tip=0
    guide_open=false
    sparkles.clear()
    popups.clear()
    fall_ghosts.clear()
    fall_age = 1.0

func _start_level(w: int, lvl: int) -> void:
    _configure_level(w, clampi(lvl, 1, LEVEL_COUNT))
    _create_board()
    start_gems = QuestRules.remaining(board)
    state = "playing" if bool(save.data.get("tutorial_done_v06", false)) else "tutorial"
    _save_current()
    _reset_idle()
    _music_state()
    queue_redraw()

func _start_game() -> void:
    _start_level(world_index, 1)

func _resume_saved() -> bool:
    var current: Dictionary = save.data.get("current", {})
    var restored: Array = current.get("board", [])
    if restored.size() != ROWS * COLS:
        return false
    if int(current.get("board_version", 0)) != 6:
        # Preserve completed stars, but do not reinterpret old puzzle layouts.
        save.clear_current()
        return false
    mode = str(current.get("mode", "quest"))
    if mode != "arcade":
        mode = "quest"
    _configure_level(clampi(int(current.get("world", 0)), 0, 3), clampi(int(current.get("level", 1)), 1, LEVEL_COUNT))
    board.clear()
    for value in restored:
        board.append(clampi(int(value), QuestRules.CRACK, 5))
    locks.clear()
    for value in current.get("locks", []):
        locks.append(clampi(int(value),0,2))
    if locks.size()!=64:locks.resize(64);locks.fill(0)
    seal_types.clear()
    for value in current.get("seal_types",[]):
        seal_types.append(clampi(int(value),0,3))
    if seal_types.size()!=64:seal_types.resize(64);seal_types.fill(0)
    powers.clear()
    for value in current.get("powers",[]):
        powers.append(clampi(int(value),0,4))
    if powers.size()!=64:powers.resize(64);powers.fill(0)
    current_relic=str(current.get("relic",""))
    reference_moves=maxi(1,int(current.get("reference_moves",12)))
    boosters_used=maxi(0,int(current.get("boosters_used",0)))
    recovery_used=bool(current.get("recovery_used",false))
    bonus_rescue_used=bool(current.get("bonus_rescue_used",false))
    score = maxi(0, int(current.get("score", 0)))
    moves_left = maxi(0, int(current.get("moves", 25)))
    moves_used = maxi(0, int(current.get("moves_used", 0)))
    start_gems = maxi(1, int(current.get("start_gems", QuestRules.remaining(board))))
    collected = maxi(0, int(current.get("collected", 0)))
    hints_left = clampi(int(current.get("hints", 3)), 0, 3)
    shuffles_left = clampi(int(current.get("shuffles", 2)), 0, 2)
    hammers_left = clampi(int(current.get("hammers", 2)), 0, 2)
    undo_left = clampi(int(current.get("undo_left", 3)), 0, 3)
    undo_history.clear()
    var prior: Array = current.get("undo_history", [])
    for item in prior:
        if typeof(item) == TYPE_DICTIONARY and item.get("board", []).size() == 64:
            undo_history.append(item)
    state = "playing" if bool(save.data.get("tutorial_done_v06", false)) else "tutorial"
    _reset_idle()
    if mode=="quest" and QuestRules.legal_moves(board,locks).is_empty() and not _has_usable_special():
        _finish_or_save()
    queue_redraw()
    return true

func _save_current() -> void:
    if board.size() != ROWS * COLS:
        return
    save.set_current({
        "mode": mode,"board_version":6,"world": world_index, "level": level, "board": board.duplicate(),
        "locks":locks.duplicate(),"seal_types":seal_types.duplicate(),"powers":powers.duplicate(),"relic":current_relic,
        "reference_moves":reference_moves,"boosters_used":boosters_used,
        "recovery_used":recovery_used,"bonus_rescue_used":bonus_rescue_used,
        "score": score, "moves": moves_left, "moves_used": moves_used,
        "start_gems": start_gems, "collected": collected,
        "hints": hints_left, "shuffles": shuffles_left, "hammers": hammers_left,
        "undo_left": undo_left, "undo_history": undo_history.duplicate(true)
    })

func _create_board() -> void:
    if mode == "quest":
        var scene: Dictionary = QuestRules.generate(world_index, level)
        board = scene["board"].duplicate()
        locks = scene["locks"].duplicate()
        seal_types=scene["seal_types"].duplicate()
        current_relic=str(scene["relic"])
        reference_moves = int(scene["min_certified_moves"])
        if not QuestRules.certified_solution(world_index, level):
            push_error("Quest puzzle did not pass the clearing proof.")
        return
    # Preserve the original refill-based match-three for optional Arcade Mode.
    locks.resize(64)
    locks.fill(0)
    seal_types.resize(64)
    seal_types.fill(0)
    current_relic=""
    for attempt in range(350):
        board.resize(ROWS * COLS)
        for row in range(ROWS):
            for col in range(COLS):
                var idx := row * COLS + col
                var options: Array[int] = [0, 1, 2, 3, 4, 5]
                if col >= 2 and board[idx - 1] == board[idx - 2]:
                    options.erase(board[idx - 1])
                if row >= 2 and board[idx - COLS] == board[idx - 2 * COLS]:
                    options.erase(board[idx - COLS])
                board[idx] = options.pick_random()
        if not _find_hint().is_empty():
            return
    push_warning("No playable starting arcade board generated.")

func _find_matches() -> Array[int]:
    return QuestRules.scan(board)

func _swap_values(a: int, b: int) -> void:
    var v := board[a]
    board[a] = board[b]
    board[b] = v
    if powers.size()==64:
        var magic:int=powers[a]
        powers[a]=powers[b]
        powers[b]=magic

func _find_hint() -> Array[int]:
    var suggestion:=QuestRules.recommend_move(world_index,level,board,locks,seal_types,mode=="quest")
    if suggestion.x<0:
        for i in range(powers.size()):
            if powers[i]>0 and board[i]>=0 and (locks.is_empty() or locks[i]==0):
                return [i,i]
        return []
    return [suggestion.x,suggestion.y]

func _attempt_swap(a: int, b: int) -> void:
    if state != "playing" or a < 0 or b < 0 or not _adjacent(a, b):
        return
    if board[a] < 0 or board[b] < 0:
        status_message = "Obstacles and empty sockets cannot be swapped."
        return
    if locks.size()==64 and (locks[a]>0 or locks[b]>0):
        status_message="A locked gem must be freed by a neighboring match!"
        _play_sound("fail")
        return
    _swap_values(a, b)
    if _find_matches().is_empty():
        _swap_values(a, b)
        status_message = "That swap didn't make a match."
        if not save.pref("reduce_motion"):
            rejected_cells=[a,b]
            reject_age=0.0
        _reset_idle()
        return
    # Record the original board, not the already-swapped one.
    _swap_values(a, b)
    _push_undo()
    if not save.pref("reduce_motion"):
        swap_ghosts=[
            {"from":Vector2(a%COLS,int(a/COLS)),"to":Vector2(b%COLS,int(b/COLS)),"value":board[a],"target":b},
            {"from":Vector2(b%COLS,int(b/COLS)),"to":Vector2(a%COLS,int(a/COLS)),"value":board[b],"target":a}
        ]
        swap_age=0.0
    var stars_before:=_eligible_stars()
    _swap_values(a, b)
    moves_used += 1
    save.unlock_achievement("first_match",true)
    if mode == "arcade":
        moves_left -= 1
    hint_cells.clear()
    _resolve()
    _celebrate_threshold(stars_before)
    _finish_or_save()
    _reset_idle()
    queue_redraw()

func _resolve() -> void:
    var combo := 0
    var total := 0
    var points := 0
    for step in range(24):
        var hits := _find_matches()
        if hits.is_empty():
            break
        # Award an *existing surviving* neighboring gem; matches and proof
        # state are unchanged unless the player voluntarily casts the power.
        var magic_kind:int=QuestRules.special_kind(board)
        var magic_anchor:int=QuestRules.special_anchor(board,hits,locks) if magic_kind>0 else -1
        combo += 1
        total += hits.size()
        var gain := hits.size() * 65 * combo
        points += gain
        score += gain
        var hit_map := {}
        if not save.pref("reduce_motion"):
            impact_flash=1.0
        for idx in hits:
            hit_map[idx] = true
            if objective_type == "collect" and board[idx] == target_glyph:
                collected += 1
            if sparkles.size() < (110 if save.pref("low_effects") else 240):
                _emit_fx(idx, GEM_COLORS[board[idx]])
            if impact_fx.size()<(24 if save.pref("low_effects") else 70):
                impact_fx.append({"pos":ORIGIN+Vector2((idx%COLS)*CELL+CELL*.5,int(idx/COLS)*CELL+CELL*.5),"life":.72,"color":GEM_COLORS[board[idx]],"tile":board[idx],"index":idx})
        var result: Dictionary = QuestRules.adjacent_obstacles(board,locks,hits,seal_types)
        for cracked in result["cracked"]:
            _emit_fx(int(cracked),GOLD)
        if not result["cracked"].is_empty():_play_sound("stone")
        for unlocked in result["unlocked"]:
            _emit_fx(int(unlocked),Color("#a5edff"))
        if not result["unlocked"].is_empty():_play_sound("seal")
        _start_fall_animation(hit_map)
        for idx in hits:
            board[idx]=QuestRules.EMPTY
            if powers.size()==64:powers[idx]=0
        if magic_anchor>=0 and powers.size()==64:
            powers[magic_anchor]=magic_kind
            if not save.data["power_tips"].has(str(magic_kind)):power_tip=magic_kind
            popups.append({"text":"SPECIAL RUNE CHARGED!",
                "life":1.1,"pos":ORIGIN+Vector2(4*CELL,2*CELL)})
        QuestRules.settle(board,locks,seal_types,powers)
        if mode == "arcade":
            # The refill mechanic is exclusive to Arcade.
            for col in range(COLS):
                for row in range(ROWS):
                    var idx := row * COLS + col
                    if board[idx] == QuestRules.EMPTY:
                        board[idx] = randi_range(0, 5)
    if total > 0:
        status_message = ("%s COMBO!  " % combo if combo > 1 else "") + "+%s POINTS" % points
        popups.append({"text": "+%s" % points, "life": 1.0, "pos": Vector2(360, 735)})
        if combo > 1:
            popups.append({"text":"COMBO x%s!" % combo,"life":1.0,"pos":Vector2(360,790)})
            if combo>=2:save.unlock_achievement("combo_master",true)
            _play_sound("combo")
        else:
            _play_sound("match")
        _vibrate(22)
        save.data["lifetime_matches"] = int(save.data.get("lifetime_matches", 0)) + total

func _activate_special(index:int) -> void:
    if state!="playing" or powers.size()!=64 or index<0 or index>=64:return
    var kind:int=powers[index]
    if kind<=0 or board[index]<0 or (locks.size()==64 and locks[index]>0):return
    var victims:Array[int]=QuestRules.special_targets(board,index,kind)
    if victims.is_empty():return
    var stars_before:int=_eligible_stars()
    _push_undo()
    selected=-1
    powers[index]=0
    var hit_map:Dictionary={}
    for victim in victims:
        hit_map[victim]=true
        _emit_fx(victim,GEM_COLORS[board[victim]])
        if objective_type=="collect" and board[victim]==target_glyph:
            collected+=1
    _start_fall_animation(hit_map)
    QuestRules.adjacent_obstacles(board,locks,victims,seal_types)
    for victim in victims:
        board[victim]=QuestRules.EMPTY
        powers[victim]=0
    QuestRules.settle(board,locks,seal_types,powers)
    if mode=="arcade":
        for i in range(64):
            if board[i]==QuestRules.EMPTY:board[i]=randi_range(0,5)
    moves_used+=1
    if mode=="arcade":moves_left-=1
    score+=victims.size()*95
    popups.append({"text":"ARCANE BURST! +%s" % (victims.size()*95),
        "life":1.1,"pos":ORIGIN+Vector2(4*CELL,2*CELL)})
    _play_sound("combo")
    _vibrate(60)
    _resolve()
    _celebrate_threshold(stars_before)
    _finish_or_save()
    _reset_idle()
    queue_redraw()

func _celebrate_threshold(previous_stars: int) -> void:
    if mode!="quest":return
    var now:=_eligible_stars()
    if now<=previous_stars:return
    threshold_flash_age=.9
    if not save.pref("reduce_motion"):
        popups.append({
            "text":"%s STAR%s EARNED!" % [now,"S" if now>1 else ""],
            "life":1.0,"pos":ORIGIN+Vector2(CELL*4,CELL*2.4)
        })
        for k in range(9 if save.pref("low_effects") else 21):
            if sparkles.size()<180:
                var pos:=ORIGIN+Vector2(CELL*4,CELL*.35)
                var angle:=float(k)*TAU/float(9 if save.pref("low_effects") else 21)
                sparkles.append({
                    "pos":pos,
                    "vel":Vector2(cos(angle),sin(angle))*randf_range(80,190),
                    "life":randf_range(.4,.75),"color":GOLD
                })

func _emit_fx(idx: int,clr: Color) -> void:
    if save.pref("reduce_motion"):
        return
    var center:=ORIGIN+Vector2((idx%COLS)*CELL+CELL*.5,int(idx/COLS)*CELL+CELL*.5)
    for j in range(4 if save.pref("low_effects") else 10):
        var angle:=randf()*TAU
        sparkles.append({
            "pos":center,"vel":Vector2(cos(angle),sin(angle))*randf_range(75,200),
            "life":randf_range(.35,.72),"color":clr
        })

func _hammer(idx: int) -> void:
    if state != "playing" or hammers_left <= 0 or idx < 0 or idx>=board.size() or board[idx] < 0:
        status_message = "Select a real gem to break."
        return
    var stars_before:=_eligible_stars()
    _push_undo()
    hammers_left -= 1
    if board[idx] == target_glyph and objective_type == "collect":
        collected += 1
    var old_color := board[idx]
    booster_fx="hammer"
    booster_age=0.0
    booster_cell=idx
    booster_tile=old_color
    _emit_fx(idx, GEM_COLORS[old_color])
    board[idx] = QuestRules.EMPTY
    if powers.size()==64:powers[idx]=0
    score += 75
    if locks.size()==64:locks[idx]=0
    if seal_types.size()==64:seal_types[idx]=0
    QuestRules.settle(board,locks,seal_types,powers)
    boosters_used+=1
    if mode == "arcade":
        for row in range(ROWS):
            for col in range(COLS):
                var cell := row * COLS + col
                if board[cell] == QuestRules.EMPTY:
                    board[cell] = randi_range(0, 5)
    _resolve()
    _play_sound("hammer")
    status_message = "HAMMER SMASH! +75"
    _celebrate_threshold(stars_before)
    _finish_or_save()
    queue_redraw()

func _shuffle() -> void:
    if state != "playing" or shuffles_left <= 0:
        status_message = "No shuffles remaining."
        return
    var positions: Array[int] = []
    for idx in range(board.size()):
        if board[idx] >= 0 and (locks.is_empty() or locks[idx]==0):
            positions.append(idx)
    if positions.size() < 3:
        status_message = "Not enough gems to shuffle."
        return
    var original: Array[int] = board.duplicate()
    var new_board: Array[int] = original.duplicate()
    var new_powers: Array[int]=powers.duplicate()
    var tile_pairs:Array[Vector2i]=[]
    for position in positions:
        tile_pairs.append(Vector2i(board[position],powers[position]))
    var found := false
    for attempt in range(120):
        tile_pairs.shuffle()
        for i in range(positions.size()):
            new_board[positions[i]]=tile_pairs[i].x
            new_powers[positions[i]]=tile_pairs[i].y
        if QuestRules.scan(new_board).is_empty() and not QuestRules.legal_moves(new_board,locks).is_empty():
            found = true
            break
    if not found:
        status_message = "No safe shuffle found. Charge was not used."
        return
    _push_undo()
    board = new_board
    powers=new_powers
    shuffles_left -= 1
    boosters_used+=1
    selected = -1
    hint_cells.clear()
    status_message = "Remaining gems rearranged. No new gems added!"
    _save_current()
    _reset_idle()
    queue_redraw()

func _show_hint() -> void:
    hint_cells = _find_hint()
    hint_until = Time.get_ticks_msec() + 2400
    status_message = "DOUBLE-TAP THE GLOWING GEM!" if hint_cells.size()==2 and hint_cells[0]==hint_cells[1] else ("Swap the glowing gems!" if hint_cells.size()==2 else "No matching moves remain.")
    _reset_idle()

func _reset_idle() -> void:
    next_auto_hint_at = Time.get_ticks_msec() + 11000

func _has_usable_special()->bool:
    for i in range(powers.size()):
        if powers[i]>0 and board[i]>=0 and (locks.is_empty() or locks[i]==0):
            return true
    return false

func _finish_or_save() -> void:
    if mode == "quest":
        var left:=QuestRules.remaining(board)
        var stars:=QuestProgress.stars(start_gems,left)
        if left==0:
            _complete_quest()
        elif QuestRules.legal_moves(board,locks).is_empty() and not _has_usable_special():
            if stars>0:
                _complete_quest()
            elif not recovery_used or (rescue_preview_enabled and not bonus_rescue_used):
                state="recovery"
                status_message=_rescue_description()
                _save_current()
            else:
                state="failure"
                status_message="No matches left; less than 75% cleared."
                save.clear_current()
                _play_sound("fail")
        else:
            if stars>0:
                status_message="LEVEL QUALIFIED! Claim %s star(s) or keep playing." % stars
            _save_current()
        return
    var won := collected >= target_amount if objective_type == "collect" else score >= score_target
    if won:
        earned_stars = 1 + (1 if moves_left >= 5 else 0) + (1 if score >= score_target * 1.2 else 0)
        state = "victory"
        save.data["arcade_best"] = maxi(int(save.data.get("arcade_best", 0)), score)
        save.clear_current()
        _play_sound("win")
        _vibrate(70)
    elif moves_left <= 0:
        state = "failure"
        save.clear_current()
        _play_sound("fail")
    else:
        if _find_hint().is_empty():
            _create_board()
            status_message = "Arcade board refreshed."
        _save_current()

func _complete_quest() -> void:
    if mode!="quest" or state=="victory":
        return
    earned_stars=QuestProgress.stars(start_gems,QuestRules.remaining(board))
    if earned_stars==0:return
    state="victory"
    status_message="PERFECT CLEAR!" if earned_stars==3 else "LEVEL COMPLETE!"
    save.record_victory(world_index,level,score,earned_stars)
    victory_at=clock
    victory_spark_age=1.2
    _play_sound("win")
    _vibrate(70)
    queue_redraw()

func _claim_qualified() -> void:
    if state=="playing" and mode=="quest" and QuestProgress.qualifies(start_gems,QuestRules.remaining(board)):
        _complete_quest()

func _rescue_description() -> String:
    if not recovery_used:
        return "Your first rescue is free."
    if confirming_test_reward:return "Loading test ad… Back cancels."
    if ad_failed:return "No reward. Retry the level or try again."
    return "Optional test ad for one extra rescue"

func _rescue_action_label() -> String:
    if not recovery_used:return "FREE RESCUE"
    return "LOADING…" if confirming_test_reward else "WATCH TEST AD"

func _rescue_secondary_label() -> String:
    return "RETRY LEVEL"

func _cancel_ad() -> void:
    if confirming_test_reward and ad_activity!=null:ad_activity.call("cancelRescue")
    confirming_test_reward=false

func _rescue_secondary_action() -> void:
    _cancel_ad()
    _start_level(world_index,level)

func _rescue_action() -> void:
    if state!="recovery" or mode!="quest" or confirming_test_reward:return
    if not recovery_used:
        _free_recovery()
        return
    if not rescue_preview_enabled or bonus_rescue_used:return
    if Engine.has_singleton("AndroidRuntime"):
        ad_activity=Engine.get_singleton("AndroidRuntime").call("getActivity")
    if ad_activity==null:
        ad_failed=true
        return
    reward_ticket+=1
    confirming_test_reward=true
    ad_failed=false
    ad_activity.call("requestRescue",reward_ticket)

func _reward_result(result:int) -> void:
    if not confirming_test_reward or absi(result)!=reward_ticket:return
    _cancel_ad()
    ad_failed=result<0
    if result>0 and state=="recovery" and mode=="quest" and recovery_used and not bonus_rescue_used:
        bonus_rescue_used=true
        _apply_rescue("BONUS RESCUE")
    queue_redraw()

func _free_recovery() -> void:
    if state!="recovery" or mode!="quest" or recovery_used:
        return
    recovery_used=true
    _apply_rescue("FREE RESCUE")

func _apply_rescue(label: String) -> void:
    boosters_used+=1
    # Free, no ads, no gems purchased. Prefer reshuffle that creates a legal
    # match without introducing any new gems or changing sealed states.
    var candidate:=QuestRules.recovery_shuffle(board,locks)
    if not candidate.is_empty():
        board=candidate
        state="playing"
        status_message=label+"! A new match is available."
        hint_cells.clear()
        _reset_idle()
        _save_current()
    else:
        # When no legal reshuffle exists (e.g. only pairs remain), remove
        # up to three existing gems. This never creates replacement gems.
        var removed:=0
        for idx in range(board.size()):
            if board[idx]>=0 and (locks.is_empty() or locks[idx]==0):
                board[idx]=QuestRules.EMPTY
                powers[idx]=0
                if locks.size()==64:locks[idx]=0
                if seal_types.size()==64:seal_types[idx]=0
                removed+=1
                if removed==3:break
        if removed<3:
            for idx in range(board.size()):
                if board[idx]>=0:
                    board[idx]=QuestRules.EMPTY
                    powers[idx]=0
                    if locks.size()==64:locks[idx]=0
                    if seal_types.size()==64:seal_types[idx]=0
                    removed+=1
                    if removed==3:break
        QuestRules.settle(board,locks,seal_types,powers)
        state="playing"
        status_message="%s removed %d gems." % [label,removed]
        _finish_or_save()
    queue_redraw()

func _skip_recovery() -> void:
    if state=="recovery":
        state="failure"
        status_message="Retry the puzzle for a better result."
        save.clear_current()

func _eligible_stars() -> int:
    if mode!="quest" or board.is_empty():return 0
    return QuestProgress.stars(start_gems,QuestRules.remaining(board))

func _vibrate(duration: int) -> void:
    if save.pref("haptics") and OS.has_feature("mobile"):
        Input.vibrate_handheld(duration)

func _play_sound(name: String) -> void:
    if save.pref("sfx") and sound_players.has(name):
        var player: AudioStreamPlayer = sound_players[name]
        player.volume_db = linear_to_db(maxf(0.001,float(save.setting_int("sfx_volume",85))/100.0)) - 2.0
        player.play()

func _music_state() -> void:
    if music_player == null or world_tracks.size()!=5:
        return
    var game_context:=state in ["playing","paused","victory","failure","recovery","tutorial"] or (state=="settings" and settings_return=="paused")
    var target_index:=world_index+1 if game_context else 0
    var volume_linear:=float(save.setting_int("music_volume",85))/100.0
    var target_db:=linear_to_db(maxf(.001,volume_linear))-2.0
    if not save.pref("music") or volume_linear<=0:
        music_player.stop()
        music_alt_player.stop()
        return
    if music_track_id!=target_index:
        var old_player: AudioStreamPlayer=music_player
        var new_player: AudioStreamPlayer=music_alt_player
        new_player.stop()
        new_player.stream=world_tracks[target_index]
        new_player.volume_db=-46.0
        new_player.play()
        music_player=new_player
        music_alt_player=old_player
        music_track_id=target_index
        var transition:=create_tween().set_parallel(true)
        transition.tween_property(new_player,"volume_db",target_db,.75)
        if old_player.playing:
            transition.tween_property(old_player,"volume_db",-48.0,.75)
        transition.set_parallel(false)
        transition.tween_callback(old_player.stop)
    else:
        music_player.volume_db=target_db
        if not music_player.playing:music_player.play()

func _start_arcade(w: int) -> void:
    mode = "arcade"
    _start_level(w, 1)


func _snapshot() -> Dictionary:
    return {
        "board": board.duplicate(),"locks":locks.duplicate(),"seal_types":seal_types.duplicate(),
        "powers":powers.duplicate(),"boosters_used":boosters_used,
        "score": score, "moves": moves_left, "moves_used": moves_used,
        "collected": collected, "hints": hints_left,
        "shuffles": shuffles_left, "hammers": hammers_left
    }


func _push_undo() -> void:
    undo_history.append(_snapshot())
    if undo_history.size() > 3:
        undo_history.pop_front()


func _undo_last() -> void:
    if state != "playing":
        return
    if undo_left <= 0 or undo_history.is_empty():
        status_message = "No Undo charges or moves to restore."
        return
    var before_board:=board.duplicate()
    var before_locks:=locks.duplicate()
    var before_powers:=powers.duplicate()
    var last: Dictionary = undo_history.pop_back()
    var restored: Array = last["board"]
    board.clear()
    for item in restored:
        board.append(int(item))
    locks.clear()
    for item in last.get("locks",[]):
        locks.append(int(item))
    if locks.size()!=64:locks.resize(64);locks.fill(0)
    seal_types.clear()
    for item in last.get("seal_types",[]):
        seal_types.append(int(item))
    if seal_types.size()!=64:seal_types.resize(64);seal_types.fill(0)
    powers.clear()
    for value in last.get("powers",[]):
        powers.append(clampi(int(value),0,4))
    if powers.size()!=64:powers.resize(64);powers.fill(0)
    boosters_used=int(last.get("boosters_used",0))
    score = int(last["score"])
    moves_left = int(last["moves"])
    moves_used = int(last["moves_used"])
    collected = int(last["collected"])
    hints_left = int(last["hints"])
    shuffles_left = int(last["shuffles"])
    hammers_left = int(last["hammers"])
    undo_left -= 1
    fall_ghosts.clear()
    fall_age = 1.0
    swap_ghosts.clear()
    swap_age=1.0
    impact_fx.clear()
    threshold_flash_age=0.0
    hint_cells.clear()
    hammer_mode = false
    rewind_cells.clear()
    rewind_previous.assign(before_board)
    for i in range(board.size()):
        if before_board[i]!=board[i] or (i<before_locks.size() and before_locks[i]!=locks[i]) or (i<before_powers.size() and before_powers[i]!=powers[i]):
            rewind_cells.append(i)
    booster_fx="undo"
    booster_age=0.0
    status_message = "Last move restored. Choose carefully!"
    _reset_idle()
    _save_current()
    _play_sound("undo")
    queue_redraw()


func _start_fall_animation(hits: Dictionary) -> void:
    if save.pref("reduce_motion"):
        return
    # Animate surviving gems falling into their final sockets.
    fall_ghosts.clear()
    for col in range(COLS):
        var bottom := ROWS - 1
        while bottom >= 0:
            if board[bottom * COLS + col] in [QuestRules.WALL,QuestRules.CRACK]:
                bottom -= 1
                continue
            var top := bottom
            while top >= 0 and board[top * COLS + col] not in [QuestRules.WALL,QuestRules.CRACK]:
                top -= 1
            var active: Array[int] = []
            for row in range(top + 1, bottom + 1):
                var idx := row * COLS + col
                if board[idx] >= 0 and not hits.has(idx):
                    active.append(row)
            for k in range(active.size()):
                var from_row := active[k]
                var to_row := bottom - active.size() + k + 1
                if from_row != to_row:
                    fall_ghosts.append({
                        "from": Vector2(col, from_row),
                        "to": Vector2(col, to_row),
                        "value": board[from_row * COLS + col],
                        "target": to_row * COLS + col
                    })
            bottom = top - 1
    fall_age = 0.0 if not fall_ghosts.is_empty() else 1.0
    if not fall_ghosts.is_empty():_play_sound("land")


func _draw_nav_icons() -> void:
    # Minimal buttons are separated from the illustrated title.
    _rect(Rect2(14,65,63,59),Color("#352151"),12,Color("#ecc780"),3)
    draw_line(Vector2(25,93),Vector2(44,75),CREAM,4,true)
    draw_line(Vector2(44,75),Vector2(64,93),CREAM,4,true)
    draw_line(Vector2(31,91),Vector2(31,110),CREAM,3,true)
    draw_line(Vector2(56,91),Vector2(56,110),CREAM,3,true)
    draw_line(Vector2(31,110),Vector2(56,110),CREAM,3,true)
    _rect(Rect2(645,183,65,72),Color("#38204d"),15,Color("#efc983"),4)
    draw_line(Vector2(666,201),Vector2(666,236),CREAM,7,true)
    draw_line(Vector2(689,201),Vector2(689,236),CREAM,7,true)

func _draw_booster(index: int,count: int,label: String,key: String) -> void:
    var x:=12.0+float(index)*175.0
    _tex("booster_plate",Rect2(x,1165,164,156),Color.WHITE if count>0 else Color(.55,.55,.63,.8))
    _tex(key,Rect2(x+34,1177,98,91))
    _rect(Rect2(x+115,1180,38,34),Color("#281940"),15,GOLD,2)
    _label(str(count),x+134,1203,19,GOLD,true)
    _label(label,x+81,1303,18,CREAM,true,display_font)
    if index==2 and hammer_mode:
        _rect(Rect2(x+5,1170,154,145),Color.TRANSPARENT,18,Color("#b4fff9"),3)

func _draw_live_gem(rect: Rect2, tile: int, index: int) -> void:
    if tile < 0 or tile >= 6:
        return
    var gem: Texture2D = gems[tile]
    var colored := Color.WHITE
    # Small world-specific tint; preserve the original gem colors.
    var world_tints := [
        Color(0.96, 0.96, 1.0),
        Color(1.0, 0.95, 0.87),
        Color(0.92, 1.0, 0.96),
        Color(1.0, 0.94, 1.0)
    ]
    colored = world_tints[world_index]
    if gem != null:
        draw_texture_rect(gem, rect, false, colored)
    else:
        _rect(rect, GEM_COLORS[tile], 12)
    # Avoid unreadable small numbers in the normal view.
    var glyph: String = SYMBOLS[world_index][tile]
    var gx:=rect.get_center().x
    var gy:=rect.position.y+50
    # One sharp glyph pass over a thin outline: overlapping 3 label passes
    # created apparent blur around rune strokes on high-DPI tablets.
    var rune_font:Font=_glyph_font(tile)
    var rune_size:=41
    var runewidth:=rune_font.get_string_size(glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,rune_size).x
    var rune_pos:=Vector2(gx-runewidth*.5,gy)
    draw_string_outline(rune_font,rune_pos,glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,rune_size,2,
        Color(.025,.018,.10,.9))
    draw_string(rune_font,rune_pos,glyph,HORIZONTAL_ALIGNMENT_LEFT,-1,rune_size,
        Color("#fff9ec"))
    if save.pref("gem_shimmer") and not save.pref("reduce_motion"):
        var reflected:=V07Visuals.gem_specular(clock,index,save.pref("low_effects"),save.pref("reduce_motion"))
        if reflected>.10:
            _tex("gem_glint",rect.grow(-4),
                Color(1,1,1,reflected*.75))
            if reflected>.58 and not save.pref("low_effects"):
                _tex("spark_star",Rect2(rect.position+Vector2(15,12),Vector2(30,30)),
                    Color(1,.94,.71,reflected*.76))
    if powers.size()==64 and powers[index]>0:
        var icon:String=["","↔","↕","✦","✷"][powers[index]]
        _rect(rect.grow(-3),Color.TRANSPARENT,12,Color("#ffe29e"),3)
        _rect(Rect2(rect.end.x-31,rect.position.y+5,27,27),Color("#513372"),12,GOLD,2)
        _label(icon,rect.end.x-17,rect.position.y+25,20,GOLD,true,ui_font)
    if save.pref("color_assist"):
        _label(str(tile + 1), rect.position.x + rect.size.x - 13, rect.position.y + 18, 14, Color("#ffedac"), true)
    if save.pref("gem_shimmer") and not save.pref("reduce_motion") and not save.pref("low_effects"):
        var shimmer:=pow(maxf(0.0,sin(clock*.95+float(index)*2.37)),9)
        if shimmer>.12:
            draw_line(rect.position+Vector2(12,15),rect.position+Vector2(rect.size.x*.55,15),
                Color(1,.96,.88,shimmer*.25),2.0,true)


func _draw_seal(rect: Rect2,idx: int) -> void:
    var kind: int=seal_types[idx] if seal_types.size()==64 else 1
    if kind==3:
        # Frozen rune: solid frosted blue overlay + crystalline fractures.
        _rect(rect.grow(-4),Color(.45,.88,1,.27),13,Color(.75,.96,1,.85),3)
        draw_line(rect.position+Vector2(11,10),rect.get_center(),Color(.8,1,1,.75),3,true)
        draw_line(rect.get_center(),rect.end-Vector2(10,14),Color(.8,1,1,.75),2,true)
    elif kind==2:
        # Two-hit chain: crossing gold runic bindings, plus remaining charge.
        draw_line(rect.position+Vector2(12,10),rect.end-Vector2(12,10),GOLD,5,true)
        draw_line(rect.position+Vector2(12,rect.size.y-10),rect.position+Vector2(rect.size.x-12,10),GOLD,4,true)
        _label(str(locks[idx]),rect.end.x-12,rect.position.y+25,18,GOLD,true)
    else:
        _tex("lock",rect)

func _offer_relic_reward(transition:String="next") -> bool:
    var reward:Dictionary=save.next_relic_reward()
    if reward.is_empty():return false
    pending_transition=transition
    world_index=clampi(int(reward.get("world",0)),0,3)
    state="relic_reveal"
    reveal_started=clock
    _play_sound("relic")
    _vibrate(110)
    queue_redraw()
    return true

func _finish_relic_reward(open_collection:bool=false) -> void:
    var reward:Dictionary=save.next_relic_reward()
    if not reward.is_empty():
        save.acknowledge_relic(int(reward.get("world",0)),int(reward.get("slot",0)))
    if open_collection:
        album_world=world_index
        state="collection"
    else:
        match pending_transition:
            "next":
                if mode=="quest" and level<LEVEL_COUNT:
                    _start_level(world_index,level+1)
                else:state="menu"
            "replay":_start_level(world_index,level)
            _:state="menu"
    pending_transition="home"
    _music_state()
    queue_redraw()

func _collection_tab_rect(world:int,wide:bool=false)->Rect2:
    return Rect2(360+world*288,129,269,72) if wide else Rect2(47+world*158,320,146,72)

func _collection_item_rect(slot:int,wide:bool=false)->Rect2:
    return Rect2(105+slot*375,300,345,460) if wide else Rect2(65+(slot%2)*296,616+int(slot/2)*244,278,237)

func _touch_collection(p:Vector2,wide:bool)->void:
    for w in range(4):
        if _collection_tab_rect(w,wide).has_point(p):
            album_world=w
            return
    for i in range(4):
        if _collection_item_rect(i,wide).has_point(p) and save.has_relic(album_world,i):
            save.acknowledge_relic(album_world,i)
            detail_world=album_world
            detail_slot=i
            state="relic_detail"
            return

func _fit_label(value:String,x:float,y:float,size:int,max_width:float,color:Color=CREAM)->void:
    var f:Font=ui_font if ui_font!=null else ThemeDB.fallback_font
    var point_size:=size
    while point_size>12 and f.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size+(2 if save.pref("large_text") else 0)).x>max_width:
        point_size-=1
    _label(value,x,y,point_size,color,true)

func _wrapped_history(value:String,rect:Rect2,size:int)->void:
    var f:Font=ui_font if ui_font!=null else ThemeDB.fallback_font
    var paragraph:=TextParagraph.new()
    paragraph.width=rect.size.x
    paragraph.alignment=HORIZONTAL_ALIGNMENT_LEFT
    paragraph.add_string(value,f,size+(2 if save.pref("large_text") else 0))
    paragraph.draw(get_canvas_item(),rect.position,CREAM)

func _relic_action_rect(index:int,wide:bool)->Rect2:
    if wide:return Rect2(430+index*251,743,238,64)
    return Rect2(88,1080+index*74,544,66)

func _draw_relic_photo(world:int,slot:int,rect:Rect2,owned:bool)->void:
    if not owned:
        _label("?",rect.get_center().x,rect.position.y+rect.size.y*.70,int(rect.size.y*.54),MUTED,true)
        return
    var entry:=RelicCatalog.entry(world,slot)
    var path:String=entry.get("image_path","")
    if not relic_textures.has(path):
        relic_textures[path]=load(path) if ResourceLoader.exists(path) else null
    var photo:=relic_textures[path] as Texture2D
    if photo==null:
        _label("?",rect.get_center().x,rect.position.y+rect.size.y*.70,int(rect.size.y*.54),MUTED,true)
        return
    var size:=photo.get_size()
    var fit:=minf(rect.size.x/size.x,rect.size.y/size.y)
    size*=fit
    draw_texture_rect(photo,Rect2(rect.get_center()-size*.5,size),false)

func _draw_relic_entry(world:int,slot:int,wide:bool,revealing:bool)->void:
    var entry:=RelicCatalog.entry(world,slot)
    if entry.is_empty():return
    var cx:=800.0 if wide else 360.0
    var r:=Rect2(370,45,860,800) if wide else Rect2(45,184,630,1140)
    _panel(r,BrandTheme.SURFACE,true)
    var top:=r.position.y
    _label("RELIC DISCOVERED" if revealing else "RELIC JOURNAL",cx,top+63,25,GOLD,true)
    var photo_size:=165.0 if wide else 230.0
    var shift:=0 if wide else 82
    _draw_relic_photo(world,slot,Rect2(cx-photo_size/2,top+76,photo_size,photo_size),true)
    _fit_label(entry.name,cx,top+282+shift,35,r.size.x-68)
    _fit_label(entry.period,cx,top+322+shift,21,r.size.x-68,MUTED)
    _fit_label(entry.kind,cx,top+354+shift,21,r.size.x-68)
    _wrapped_history(entry.history,Rect2(r.position.x+52,top+395+shift,r.size.x-104,200 if wide else 277),25 if wide else 25)
    _fit_label(entry.image_credit,cx,top+(624 if wide else 766),18,r.size.x-68,MUTED)
    if world==0:_fit_label("creativecommons.org/licenses/by/4.0/",cx,top+(646 if wide else 794),16,r.size.x-68,MUTED)
    _fit_label("Source: "+entry.source,cx,top+(664 if wide else 820),20,r.size.x-68,MUTED)
    _button(_relic_action_rect(0,wide),"CONTINUE" if revealing else "BACK TO RELICS",true,22)
    _button(_relic_action_rect(1,wide),"VIEW RELICS" if revealing else "MUSEUM SOURCE",false,21)
    if revealing:_button(_relic_action_rect(2,wide),"MUSEUM SOURCE",false,21)

func _draw_relic_reveal(wide:bool=false) -> void:
    var reward:Dictionary=save.next_relic_reward()
    if reward.is_empty():return
    _draw_relic_entry(int(reward.get("world",0)),int(reward.get("slot",0)),wide,true)

func _draw_relic_detail(wide:bool=false)->void:
    _draw_relic_entry(detail_world,detail_slot,wide,false)

func _open_relic_source(world:int,slot:int)->void:
    var entry:=RelicCatalog.entry(world,slot)
    if not entry.is_empty():OS.shell_open(entry.url)

func _touch_relic_detail(p:Vector2,wide:bool)->void:
    if _relic_action_rect(0,wide).has_point(p):state="collection"
    elif _relic_action_rect(1,wide).has_point(p):_open_relic_source(detail_world,detail_slot)

func _touch_relic_reveal(p:Vector2,wide:bool=false)->void:
    if _relic_action_rect(0,wide).has_point(p):_finish_relic_reward(false)
    elif _relic_action_rect(1,wide).has_point(p):_finish_relic_reward(true)
    elif _relic_action_rect(2,wide).has_point(p):
        var reward:Dictionary=save.next_relic_reward()
        if not reward.is_empty():_open_relic_source(int(reward.world),int(reward.slot))

func _draw_collection() -> void:
    _title("RELIC COLLECTION","Discover real objects from history")
    _button(Rect2(48,225,154,64),"BACK")
    for w in range(4):
        _button(_collection_tab_rect(w),WORLD_SHORT[w],album_world==w,18)
    _panel(Rect2(40,422,640,785),BrandTheme.SURFACE,false)
    _fancy(WORLD_NAMES[album_world],360,505,29)
    var stage: int=save.world_stage(album_world)
    _label("WORLD RESTORATION: %s / 4" % stage,360,558,23,CREAM,true)
    _rect(Rect2(100,578,520,18),BrandTheme.BACKGROUND,8)
    _rect(Rect2(100,578,130.0*stage,18),BrandTheme.ACCENT,8)
    for i in range(4):
        _draw_collection_item(i,false)
    _label("RELICS: %s / 16  •  Tap an unlocked relic to learn its story" % save.relic_total(),360,1314,17,MUTED,true)

func _draw_collection_item(slot:int,wide:bool)->void:
    var rect:=_collection_item_rect(slot,wide)
    var owned:=save.has_relic(album_world,slot)
    _panel(rect,BrandTheme.SURFACE,false)
    var cx:=rect.get_center().x
    var size:=188.0 if wide else 125.0
    _draw_relic_photo(album_world,slot,Rect2(cx-size/2,rect.position.y+15,size,size),owned)
    var entry:=RelicCatalog.entry(album_world,slot)
    _fit_label(entry.name if owned else "UNDISCOVERED",cx,rect.position.y+(259 if wide else 156),24 if wide else 20,rect.size.x-18,CREAM if owned else MUTED)
    _fit_label("COMPLETE LEVEL %s" % ((slot+1)*3) if not owned else "READ HISTORY",cx,rect.position.y+(306 if wide else 200),19,rect.size.x-18,GOLD if owned else MUTED)
    if save.relic_is_new(album_world,slot):
        _label("NEW",cx,rect.position.y+23,15,BrandTheme.MAGENTA,true)

func _draw_portrait_tablet_game() -> void:
    _draw_logo(110,8,680,174)
    _rect(Rect2(15,98,82,72),Color("#302046"),13,GOLD,3)
    _label("HOME",56,145,18,CREAM,true)
    _rect(Rect2(803,187,82,72),Color("#302046"),13,GOLD,3)
    _label("II",844,241,35,CREAM,true)
    _tex("medallion",Rect2(33,190,194,88))
    _tex("ribbon",Rect2(238,191,413,77))
    _tex("medallion",Rect2(662,190,134,88))
    _label("SCORE",130,215,19,GOLD,true)
    _fancy(str(score),130,262,33)
    _label("MOVES",728,215,19,GOLD,true)
    _fancy(str(moves_used) if mode=="quest" else str(moves_left),728,262,32)
    _fit_label("LEVEL %s • %s" % [level,LocationCatalog.title(world_index,level)] if mode=="quest" else "ARCADE • %s" % WORLD_SHORT[world_index],448,246,24,290,INK)
    _tex("parchment",Rect2(30,299,840,104))
    var hud:=_goal_hud()
    _label(hud.title,177,347,25,INK,false,display_font)
    if hud.collect:
        _label(SYMBOLS[world_index][target_glyph],100,370,42,INK,true,_glyph_font(target_glyph))
    _rect(Rect2(195,357,481,20),Color("#4e4356"),9)
    _rect(Rect2(195,357,481.0*hud.ratio,20),BrandTheme.ACCENT,9)
    if mode=="quest":
        _draw_star_checkpoints(Rect2(195,357,481,20),hud.ratio)
    _label("%s / %s" % [hud.display_amount,hud.target],764,378,23,INK,true)
    _tex("board_frame",Rect2(24,376,854,844))
    _draw_board_scene()
    _draw_tiles()
    _label(status_message,450,1223,21,CREAM,true)
    for i in range(4):
        var x:=27+i*215
        _tex("booster_plate",Rect2(x,1240,198,149))
        _tex(["booster_0","booster_2","booster_1","undo"][i],Rect2(x+49,1248,100,89))
        _label(str([hints_left,shuffles_left,hammers_left,undo_left][i]),x+172,1274,20,GOLD,true)
        _label(["HINT","SHUFFLE","HAMMER","UNDO"][i],x+99,1373,18,CREAM,true,display_font)
    if state=="playing" and _eligible_stars()>0:
        _button(Rect2(263,1391,374,46),"CLAIM %s ★ NOW" % _eligible_stars(),true,19)
    _draw_fx()

func _draw_portrait_tablet_overlay()->void:
    _rect(Rect2(0,0,900,1440),Color(.02,.01,.07,.75),0)
    _panel(Rect2(111,390,678,624),Color("#37214c"),true)
    _fancy("NO MATCHES REMAIN" if state=="recovery" else "QUEST PAUSED" if state=="paused" else ("PERFECT CLEAR" if earned_stars==3 else "LEVEL COMPLETE") if state=="victory" else "NO MOVES LEFT" if state=="failure" else "HOW TO PLAY",450,482,40)
    if state=="paused":
        _button(Rect2(200,564,500,85),"RESUME",true,28)
        _button(Rect2(200,693,500,85),"SETTINGS")
        _button(Rect2(200,823,500,85),"SAVE & HOME")
    elif state=="tutorial":
        _label("MATCH 4/5 TO CHARGE A SPECIAL RUNE",450,608,20,CREAM,true)
        _label("CLEAR 75% TO PASS, 85% FOR 2 ★, ALL FOR 3 ★",450,675,18,GOLD,true)
        _button(Rect2(200,822,500,84),"LET'S PLAY!",true,27)
    elif state=="recovery":
        _label(_rescue_description(),450,551,22,CREAM,true)
        _label("CLEAR RATE: %.0f%%  •  TARGET: 75%%" % QuestProgress.clear_rate(start_gems,QuestRules.remaining(board)),450,630,22,CREAM,true)
        _button(Rect2(200,733,500,84),_rescue_action_label(),true,28)
        _button(Rect2(200,853,500,84),_rescue_secondary_label())
    else:
        _draw_result_stars(450,561,earned_stars if state=="victory" else 0,44)
        _label("CLEAR RATE: %.0f%%" % QuestProgress.clear_rate(start_gems,QuestRules.remaining(board)) if mode=="quest" else "SCORE: %s" % score,450,651,24,GOLD,true)
        _button(Rect2(200,733,500,84),_result_primary_label(),true,28)
        _button(Rect2(200,853,500,84),"HOME")

func _gesture_portrait_tablet(start:Vector2,p:Vector2)->void:
    if state=="playing":
        if mode=="quest" and _eligible_stars()>0 and _inside(p,263,1391,374,46):
            _claim_qualified()
            return
        if _inside(p,15,98,82,72):_save_current();state="menu";return
        if _inside(p,803,187,82,72):_save_current();state="paused";return
        for i in range(4):
            if _inside(p,27+i*215,1240,198,149):
                match i:
                    0:
                        if hints_left>0:
                            hints_left-=1
                            boosters_used+=1
                            _show_hint()
                            _save_current()
                    1:_shuffle()
                    2:_toggle_hammer()
                    3:_undo_last()
                return
        _tablet_touch_board(start,p)
    elif state=="paused":
        if _inside(p,200,564,500,85):state="playing"
        elif _inside(p,200,693,500,85):settings_return="paused";state="settings"
        elif _inside(p,200,823,500,85):_save_current();state="menu"
    elif state=="tutorial":
        if _inside(p,200,822,500,84):
            save.data["tutorial_done_v06"]=true
            save.mark_tutorial()
            state="playing"
            _save_current()
    elif state=="recovery":
        if _inside(p,200,733,500,84):_rescue_action()
        elif _inside(p,200,853,500,84):_rescue_secondary_action()
    elif state in ["victory","failure"]:
        if _inside(p,200,733,500,84):_result_action("next")
        elif _inside(p,200,853,500,84):_result_action("home")

func _draw_tablet_game() -> void:
    _tex("board_frame",Rect2(17,111,679,697))
    _draw_board_scene()
    _draw_tiles()
    # Landscape HUD independent from board scale, with a usable right column.
    _draw_logo(825,3,640,190)
    _rect(Rect2(705,121,88,69),Color("#352151"),12,GOLD,3)
    _label("HOME",749,165,19,CREAM,true)
    _rect(Rect2(1470,124,87,69),Color("#352151"),12,GOLD,3)
    _label("II",1514,166,28,CREAM,true)
    _tex("ribbon",Rect2(825,198,611,78))
    _fit_label("LEVEL %s • %s" % [level,LocationCatalog.title(world_index,level)] if mode=="quest" else "ARCADE • %s" % WORLD_SHORT[world_index],1136,248,26,290,INK)
    _tex("medallion",Rect2(799,289,282,90))
    _tex("medallion",Rect2(1152,289,282,90))
    _label("SCORE",940,317,19,CREAM,true)
    _fancy(str(score),940,356,32)
    _label("MOVES",1290,317,19,CREAM,true)
    _fancy(str(moves_used) if mode=="quest" else str(moves_left),1290,356,32)
    _tex("parchment",Rect2(803,387,638,137))
    var hud:=_goal_hud()
    _label(hud.title,1119,441,27,INK,true,display_font)
    if hud.collect:
        _label(SYMBOLS[world_index][target_glyph],844,482,38,INK,true,_glyph_font(target_glyph))
    _rect(Rect2(885,466,397,21),Color("#3b3852"),12)
    _rect(Rect2(885,466,397.0*hud.ratio,21),BrandTheme.ACCENT,12)
    if mode=="quest":
        _draw_star_checkpoints(Rect2(885,466,397,21),hud.ratio)
    _label("%s / %s" % [hud.display_amount,hud.target],1373,484,20,INK,true)
    _label(status_message,1159,577,19,CREAM,true)
    for i in range(4):
        var bx:=801+(i%4)*174
        _tex("booster_plate",Rect2(bx,630,159,167))
        var key: String=["booster_0","booster_2","booster_1","undo"][i]
        var count: int=[hints_left,shuffles_left,hammers_left,undo_left][i]
        _tex(key,Rect2(bx+33,640,95,94),Color.WHITE if count>0 else Color(.5,.5,.5,.85))
        _label(str(count),bx+138,666,22,GOLD,true)
        _label(["HINT","SHUFFLE","HAMMER","UNDO"][i],bx+79,777,16,CREAM,true)
    if state=="playing" and _eligible_stars()>0:
        _button(Rect2(952,813,383,69),"CLAIM %s ★ NOW" % _eligible_stars(),true,25)
    else:
        _label("WORLD RESTORED: %s / 4   •   RELICS: %s / 16" % [save.world_stage(world_index),save.relic_total()],1120,858,19,GOLD,true)
    _draw_fx()

func _draw_tablet_menu() -> void:
    _draw_logo(420,2,760,193)
    _gear_icon(Rect2(1475,24,82,82))
    _label(Brand.TAGLINE,800,223,23,CREAM,true)
    _fancy("CHOOSE YOUR WORLD",800,274,32)
    for i in range(4):
        var xx:=50+i*384
        _panel(Rect2(xx,305,356,323),Color("#392551") if i==world_index else Color("#261b45"),true)
        _tex("world_%d" % i,Rect2(xx+42,337,269,191))
        _fancy(WORLD_SHORT[i],xx+178,567,26)
        _label("LEVEL %s / 12  •  RELICS %s / 4" % [save.unlocked_level(i),save.world_stage(i)],xx+178,603,17,CREAM,true)
    _button(Rect2(390,664,400,67),"QUEST",mode=="quest",26)
    _button(Rect2(818,664,400,67),"ARCADE",mode=="arcade",26)
    _button(Rect2(384,747,834,79),"CONTINUE ADVENTURE",true,32)
    _button(Rect2(122,835,360,57),"LEVEL MAP",false,21)
    _button(Rect2(616,835,360,57),"PROGRESS",false,21)
    _button(Rect2(1110,835,360,57),"RELICS",false,21)
    if save.unseen_relic_count()>0:
        _label("NEW %s" % save.unseen_relic_count(),1410,829,18,Color("#ffa0b2"),true)

func _draw_tablet_levels() -> void:
    _fancy("THE WORLD MAP",800,84,44)
    _label(WORLD_NAMES[world_index]+"  •  RELICS "+str(save.world_stage(world_index))+"/4   •   "+_next_relic(),
        800,130,22,CREAM,true)
    _button(Rect2(40,28,200,72),"BACK",false,24)
    _draw_map_links(true)
    for idx in range(LEVEL_COUNT):
        var lvl:int=idx+1
        var rect:Rect2=_map_rect(idx,true)
        var unlocked:bool=lvl<=save.unlocked_level(world_index)
        var stars:int=int(save.best_result(world_index,lvl).get("stars",0))
        _panel(rect,Color("#402a62") if unlocked else Color("#272039"),true)
        _label(str(lvl),rect.get_center().x,rect.position.y+70,42,CREAM if unlocked else MUTED,true)
        _fit_label(LocationCatalog.title(world_index,lvl),rect.get_center().x,rect.position.y+121,24,rect.size.x-20,CREAM if unlocked else MUTED)
        _label("★".repeat(stars) if stars>0 else ("PLAY" if unlocked else "LOCKED"),
            rect.get_center().x,rect.position.y+167,20,GOLD if unlocked else MUTED,true)
        if lvl%3==0:
            var slot:int=int(lvl/3)-1
            _draw_relic_photo(world_index,slot,Rect2(rect.end.x-51,rect.position.y+5,44,44),save.has_relic(world_index,slot))
    _label("Milestone relics: 3  •  6  •  9  •  12",800,816,25,GOLD,true)


func _draw_tablet_collection() -> void:
    _fancy("THE RELIC COLLECTION",800,82,48)
    _button(Rect2(50,30,200,75),"BACK")
    for w in range(4):
        _button(_collection_tab_rect(w,true),WORLD_SHORT[w],w==album_world,20)
    _label("WORLD RESTORATION: %s / 4" % save.world_stage(album_world),800,254,30,GOLD,true)
    for i in range(4):
        _draw_collection_item(i,true)
    _label("Tap an unlocked relic to discover its history",800,829,23,MUTED,true)

func _draw_tablet_progress() -> void:
    _fancy("YOUR ADVENTURE",800,93,47)
    _button(Rect2(50,30,200,75),"BACK")
    for w in range(4):
        var x:=80+w*375
        _tex("world_%d" % w,Rect2(x,240,308,280))
        _fancy(WORLD_SHORT[w],x+153,569,26)
        _label("LEVEL %s / 12" % save.unlocked_level(w),x+153,615,21,CREAM,true)
        _label("RESTORATION %s / 4" % save.world_stage(w),x+153,666,20,GOLD,true)
    _label("TOTAL STARS: %s     •     RELICS: %s / 16" % [save.total_stars(),save.relic_total()],800,742,28,GOLD,true)
    var count:=0
    for id in ACHIEVEMENT_IDS:
        if save.data["achievements"].get(id,false):count+=1
    _label("LEVELS: %s / 48     •     ACHIEVEMENTS: %s / %s" % [save.completion_count(),count,ACHIEVEMENT_IDS.size()],800,794,21,CREAM,true)
    _button(Rect2(614,832,400,64),"ACHIEVEMENTS",false,23)

func _draw_tablet_settings() -> void:
    _fancy("SETTINGS",800,85,49)
    _button(Rect2(50,26,205,75),"BACK")
    _button(Rect2(1195,26,320,75),"IMAGE CREDITS",false,21)
    var keys:=["music","sfx","haptics","reduce_motion","color_assist","auto_hints","large_text",
    "ambient_motion","gem_shimmer","reactive_light","screen_shake","low_effects"]
    var labels:=["MUSIC","SOUND EFFECTS","VIBRATION","REDUCE MOTION","HIGH CONTRAST","AUTO HINTS","LARGE TEXT",
    "AMBIENT MOTION","GEM SHIMMER","REACTIVE LIGHT","SCREEN SHAKE","LOW EFFECTS"]
    for i in range(keys.size()):
        var x:=110+int(i/6)*720
        var y:=142+(i%6)*91
        _panel(Rect2(x,y,665,80),Color("#33214d"),false)
        _label(labels[i],x+31,y+50,22,CREAM)
        _rect(Rect2(x+522,y+12,119,56),Color("#396c59") if save.pref(keys[i]) else Color("#4c3450"),17,GOLD,2)
        _label("ON" if save.pref(keys[i]) else "OFF",x+582,y+48,21,CREAM,true)
    for i in range(2):
        var x:=105.0+i*490.0
        var key:="music_volume" if i==0 else "sfx_volume"
        var val:=save.setting_int(key,80)
        _label(("Music volume" if i==0 else "Effects volume")+"  %s%%" % val,x,751,22,CREAM)
        _rect(Rect2(x,775,360,20),BrandTheme.BACKGROUND,9,BrandTheme.OUTLINE,2)
        _rect(Rect2(x,775,360.0*val/100.0,20),BrandTheme.ACCENT,9)
        draw_circle(Vector2(x+360.0*val/100.0,785),12,CREAM)
    _button(Rect2(1090,743,425,74),"RESET SAVED PROGRESS",false,21)

func _draw_tablet_overlay() -> void:
    _rect(Rect2(0,0,1600,900),Color(.02,.01,.07,.78),0)
    _panel(Rect2(457,107,686,705),Color("#32214c"),true)
    if state=="paused":
        _fancy("QUEST PAUSED",800,214,45)
        _button(Rect2(555,270,490,92),"RESUME",true,31)
        _button(Rect2(555,391,490,92),"SETTINGS",false,29)
        _button(Rect2(555,512,490,92),"SAVE & HOME",false,29)
    elif state=="tutorial":
        _fancy("HOW TO PLAY",800,214,41)
        _label("MATCH THREE. CLEAR 75% TO PASS.",800,310,25,CREAM,true)
        _label("85% = 2 ★  •  100% = 3 ★",800,367,24,GOLD,true)
        _label("WATCH FOR CRACKED STONES AND SEALED GEMS.",800,423,21,CREAM,true)
        _button(Rect2(560,548,480,93),"BEGIN QUEST",true,29)
    elif state=="recovery":
        _fancy("NO MATCHES REMAIN",800,215,43)
        _label(_rescue_description(),800,302,23,CREAM,true)
        _label("CLEAR RATE: %.0f%%  •  TARGET: 75%%" % QuestProgress.clear_rate(start_gems,QuestRules.remaining(board)),800,380,23,GOLD,true)
        _button(Rect2(550,438,500,88),_rescue_action_label(),true,29)
        _button(Rect2(550,547,500,88),_rescue_secondary_label(),false,26)
    else:
        _fancy("PERFECT CLEAR!" if earned_stars==3 else "LEVEL COMPLETE!" if state=="victory" else "NO MATCHES LEFT",800,215,39)
        _draw_result_stars(800,302,earned_stars if state=="victory" else 0,48)
        _label("CLEAR RATE: %.0f%%" % QuestProgress.clear_rate(start_gems,QuestRules.remaining(board)) if mode=="quest" else "SCORE: %s" % score,800,380,23,CREAM,true)
        _button(Rect2(550,438,500,88),_result_primary_label(),true,29)
        _button(Rect2(550,547,500,88),"HOME",false,26)

func _gesture_tablet(start:Vector2,p:Vector2) -> void:
    match state:
        "menu":
            if _inside(p,1475,24,82,82):
                settings_return="menu";state="settings";return
            for i in range(4):
                if _inside(p,50+i*384,305,356,323):
                    world_index=i
                    return
            if _inside(p,390,664,400,67):
                mode="quest";save.data["mode"]=mode;save.save_all()
            elif _inside(p,818,664,400,67):
                mode="arcade";save.data["mode"]=mode;save.save_all()
            elif _inside(p,384,747,834,79):
                var current:Dictionary=save.data.get("current",{})
                if current.get("mode","")==mode and int(current.get("world",-1))==world_index and _resume_saved():
                    return
                _start_level(world_index,save.unlocked_level(world_index) if mode=="quest" else 1)
            elif _inside(p,122,835,360,57):
                _open_level_map()
            elif _inside(p,616,835,360,57):
                state="progress"
            elif _inside(p,1110,835,360,57):
                album_world=world_index;state="collection"
        "playing":
            if mode=="quest" and _eligible_stars()>0 and _inside(p,952,813,383,69):
                _claim_qualified()
                return
            if _inside(p,705,121,88,69):
                _save_current();state="menu";return
            if _inside(p,1470,124,87,69):
                _save_current();state="paused";return
            for i in range(4):
                if _inside(p,801+i*174,630,159,167):
                    match i:
                        0:
                            if hints_left>0:
                                hints_left-=1;boosters_used+=1;_show_hint();_save_current()
                        1:_shuffle()
                        2:
                            _toggle_hammer()
                        3:_undo_last()
                    return
            _tablet_touch_board(start,p)
        "relic_reveal":
            _touch_relic_reveal(p,true)
        "recovery":
            if _inside(p,550,438,500,88):_rescue_action()
            elif _inside(p,550,547,500,88):_rescue_secondary_action()
        "paused":
            if _inside(p,555,270,490,92):state="playing"
            elif _inside(p,555,391,490,92):settings_return="paused";state="settings"
            elif _inside(p,555,512,490,92):_save_current();state="menu"
        "victory","failure":
            if _inside(p,550,438,500,88):_result_action("next")
            elif _inside(p,550,547,500,88):_result_action("home")
        "tutorial":
            if _inside(p,560,548,480,93):
                save.data["tutorial_done_v06"]=true
                save.mark_tutorial()
                state="playing"
                _save_current()
        "levels":
            if _inside(p,40,28,200,72):state="menu";return
            for i in range(LEVEL_COUNT):
                if _map_rect(i,true).has_point(p) and i+1<=save.unlocked_level(world_index):
                    _start_level(world_index,i+1);return
        "collection":
            if _inside(p,50,30,200,75):state="menu"
            else:
                _touch_collection(p,true)
        "relic_detail":
            _touch_relic_detail(p,true)
        "progress":
            if _inside(p,50,30,200,75):state="menu"
            elif _inside(p,614,832,400,64):
                state="achievements"
                save.mark_achievements_seen()
        "achievements":
            if _inside(p,50,30,200,75):state="progress"
        "image_credits":
            _touch_image_credits(p,true)
        "settings","settings_fx":
            if _inside(p,1195,26,320,75):
                image_credit_index=0
                state="image_credits"
            elif _inside(p,50,26,205,75):
                state="settings" if state=="settings_fx" else settings_return
            else:
                for i in range(2):
                    var x:=105.0+i*490.0
                    if Rect2(x-14,752,388,73).has_point(p):
                        save.set_int("music_volume" if i==0 else "sfx_volume",clampi(int(round((p.x-x)/36.0))*10,0,100))
                        return
                if Rect2(1090,743,425,74).has_point(p):
                    state="reset_confirm"
                    return
                var keys:=["music","sfx","haptics","reduce_motion","color_assist","auto_hints","large_text",
                    "ambient_motion","gem_shimmer","reactive_light","screen_shake","low_effects"]
                for i in range(keys.size()):
                    var x:=110+int(i/6)*720
                    var y:=142+(i%6)*91
                    if _inside(p,x,y,665,80):
                        save.toggle_pref(keys[i]);return
        "reset_confirm":
            _touch_reset(p,true)

func _tablet_touch_board(start:Vector2,p:Vector2) -> void:
    if fall_age<.26:return
    var first:=_board_index(start)
    if first<0:return
    if hammer_mode:
        hammer_mode=false
        _hammer(first)
        return
    var second:=_board_index(p)
    var delta:=p-start
    if delta.length()>=25 and (second==first or second<0):
        if absf(delta.x)>absf(delta.y):
            second=_neighbor(first,1 if delta.x>0 else -1,0)
        else:
            second=_neighbor(first,0,1 if delta.y>0 else -1)
    if second>=0 and second!=first and _adjacent(first,second):
        selected=-1;_attempt_swap(first,second)
    elif selected>=0 and selected!=first and _adjacent(selected,first):
        _attempt_swap(selected,first);selected=-1
    else:
        if selected==first and powers.size()==64 and powers[first]>0:
            _activate_special(first)
        else:
            selected=-1 if selected==first else first

func _draw_effects_settings() -> void:
    _title("MAGICAL EFFECTS","Choose how much motion and lighting you want")
    _button(Rect2(48,223,154,67),"BACK")
    _panel(Rect2(53,310,614,835),Color("#312348"),true)
    var keys:=["ambient_motion","gem_shimmer","reactive_light","screen_shake","low_effects"]
    var labels:=["AMBIENT WORLD MOTION","GEMSTONE SHIMMER","MATCH REACTIVE LIGHT","SCREEN SHAKE","LOW EFFECTS PROFILE"]
    for i in range(keys.size()):
        var yy:=370+i*135
        _label(labels[i],83,yy,21,CREAM)
        _rect(Rect2(503,yy-38,121,56),Color("#396c59") if save.pref(keys[i]) else Color("#513551"),16,GOLD,2)
        _label("ON" if save.pref(keys[i]) else "OFF",563,yy-1,22,CREAM,true)
        draw_line(Vector2(84,yy+51),Vector2(623,yy+51),Color("#97749f"),1)
    _label("Reduce Motion overrides extra animation.",360,1072,19,GOLD,true)

func _touch_effects_settings(p:Vector2) -> void:
    if _inside(p,48,223,154,67):
        state="settings";return
    var keys:=["ambient_motion","gem_shimmer","reactive_light","screen_shake","low_effects"]
    for i in range(keys.size()):
        if _inside(p,75,326+i*135,565,101):
            save.toggle_pref(keys[i]);return


func _image_credit_rect(i:int,wide:bool)->Rect2:
    if wide:
        match i:
            0:return Rect2(50,26,205,75)
            1:return Rect2(180,744,260,68)
            2:return Rect2(1160,744,260,68)
            3:return Rect2(470,744,310,68)
            _:return Rect2(820,744,310,68)
    match i:
        0:return Rect2(48,225,154,64)
        1:return Rect2(65,1190,275,62)
        2:return Rect2(380,1190,275,62)
        3:return Rect2(65,1270,275,62)
        _:return Rect2(380,1270,275,62)

func _draw_image_credits(wide:bool)->void:
    var row:Dictionary=LocationCredits.RECORDS[image_credit_index]
    var cx:=800.0 if wide else 360.0
    if wide:
        _fancy("ENVIRONMENT IMAGE CREDITS",800,84,42)
    else:
        _title("IMAGE CREDITS","Environment artwork sources")
    _button(_image_credit_rect(0,wide),"BACK")
    var panel:=Rect2(150,130,1300,580) if wide else Rect2(42,320,636,830)
    _panel(panel,BrandTheme.SURFACE,false)
    var top:=panel.position.y
    _fit_label("%s — %s" % [WORLD_SHORT[int(row.world)],str(row.name)],cx,top+48,32,panel.size.x-60)
    _fit_label("%d / %d • %s" % [image_credit_index+1,LocationCredits.RECORDS.size(),row.license],cx,top+82,21,panel.size.x-60,GOLD)
    _wrapped_history(row.title,Rect2(panel.position.x+35,top+103,panel.size.x-70,100),19)
    _wrapped_history("Creator: "+row.artist,Rect2(panel.position.x+35,top+185,panel.size.x-70,100),21)
    if row.license=="BSD 3-Clause":
        _wrapped_history(LocationCredits.BSD_NOTICE,Rect2(panel.position.x+35,top+240,panel.size.x-70,panel.size.y-245),15 if wide else 17)
    else:
        _wrapped_history("Source: Wikimedia Commons. Cropped and resized to WebP. "+("Fictional location visual reference; not a historical claim." if int(row.world)==3 else "Modern photograph of a site, object, or reconstruction; not an exact ancient reconstruction."),Rect2(panel.position.x+35,top+255,panel.size.x-70,180),22)
        if str(row.license).begins_with("CC BY-SA"):
            _wrapped_history("The adapted image retains its original ShareAlike license.",Rect2(panel.position.x+35,top+410,panel.size.x-70,100),19)
    _button(_image_credit_rect(1,wide),"PREVIOUS",false,19)
    _button(_image_credit_rect(2,wide),"NEXT",true,19)
    _button(_image_credit_rect(3,wide),"SOURCE",false,19)
    _button(_image_credit_rect(4,wide),"LICENSE",false,19)

func _touch_image_credits(p:Vector2,wide:bool)->void:
    var row:Dictionary=LocationCredits.RECORDS[image_credit_index]
    if _image_credit_rect(0,wide).has_point(p):state="settings"
    elif _image_credit_rect(1,wide).has_point(p):image_credit_index=posmod(image_credit_index-1,LocationCredits.RECORDS.size())
    elif _image_credit_rect(2,wide).has_point(p):image_credit_index=posmod(image_credit_index+1,LocationCredits.RECORDS.size())
    elif _image_credit_rect(3,wide).has_point(p):OS.shell_open(row.source)
    elif _image_credit_rect(4,wide).has_point(p):OS.shell_open(row.license_url)
