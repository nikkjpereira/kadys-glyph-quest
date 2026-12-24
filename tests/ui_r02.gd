extends SceneTree
## Source-only tests intentionally avoid _ready and audio/device dependencies.
const Game=preload("res://scripts/main.gd")
const Catalog=preload("res://scripts/relic_catalog.gd")
const SaveData=preload("res://scripts/save_data.gd")
var failures:=0
func _initialize()->void:
    call_deferred("_run")
func check(ok:bool,why:String)->void:
    if not ok:
        failures+=1
        push_error("R02 FAIL: "+why)
func _run()->void:
    var game=Game.new()
    game.save.reset_progress()
    # Background and header selection are independent of the gameplay world.
    var menu_texture:=ImageTexture.create_from_image(Image.create(2,2,false,Image.FORMAT_RGBA8))
    var play_texture:=ImageTexture.create_from_image(Image.create(2,2,false,Image.FORMAT_RGBA8))
    game.scene_bg=menu_texture
    for w in range(4):game.backgrounds.append(play_texture)
    for w in range(4):
        game.world_index=w
        for screen in ["relic_reveal","relic_detail","menu"]:
            game.state=screen
            check(game._screen_background()==menu_texture,"relic and menu use only Lost Ages backdrop")
        game.state="playing"
        check(game._screen_background()==play_texture,"world gameplay keeps its background")
    game.world_index=0
    var bounds:=Rect2(85,20,550,250)
    var logo:Rect2=game._logo_rect(bounds,game.LOGO_SOURCE.size)
    check(bounds.encloses(logo) and logo.size.x>520 and is_equal_approx(logo.size.aspect(),game.LOGO_SOURCE.size.aspect()),"large proportional phone logo inside safe header")
    # All gameplay/logo header boxes leave space for nearby navigation and HUD.
    for box in [Rect2(90,4,540,166),Rect2(110,8,680,174),Rect2(825,3,640,190),Rect2(420,2,760,193)]:
        var fitted:Rect2=game._logo_rect(box,game.LOGO_SOURCE.size)
        check(box.grow(.01).encloses(fitted) and fitted.size.x>340,"proportionate responsive header")
    for w in range(4):
        for slot in range(4):
            var entry:=Catalog.entry(w,slot)
            check(entry.id=="%s-%s" % [w,slot] and entry.level==(slot+1)*3,"stable catalog identity")
            check(not entry.history.is_empty() and entry.url.begins_with("https://"),"historical source missing")
            game.save.record_victory(w,(slot+1)*3,1500,2)
            check(game.save.has_relic(w,slot),"existing milestone award")
    check(game.save.relic_total()==16,"all relics counted")
    var loaded=SaveData.new()
    loaded.load_all()
    check(loaded.relic_total()==16 and loaded.data.schema==4,"catalog left save schema intact")
    game.mode="arcade"
    game.objective_type="collect"
    game.target_amount=8
    game.collected=3
    game.score=5000
    var hud=game._goal_hud()
    check(hud.collect and hud.display_amount==3 and hud.target==8 and is_equal_approx(hud.ratio,0.375),"arcade collect uses collected not score")
    game.objective_type="score"
    game.score_target=1000
    hud=game._goal_hud()
    check(hud.ratio==1.0 and hud.display_amount==1000,"arcade score clamps overflow")
    for wide in [false,true]:
        game.state="menu"
        game.mode="arcade"
        game.save.data.mode="arcade"
        if wide:game._gesture_tablet(Vector2.ZERO,Vector2(300,862))
        else:game._touch_menu(Vector2(550,550))
        loaded.load_all()
        check(game.mode=="quest" and loaded.data.mode=="quest" and game.state=="levels","map mode persists")
        game.state="collection"
        game.album_world=0
        var tab:Rect2=game._collection_tab_rect(1,wide)
        var p:=tab.position+Vector2(1,1)
        if wide:game._gesture_tablet(p,p)
        else:game._gesture(p,p)
        check(game.album_world==1,"collection visual left edge matches touch")
        p=game._collection_item_rect(1,wide).get_center()
        if wide:game._gesture_tablet(p,p)
        else:game._gesture(p,p)
        check(game.state=="relic_detail" and game.detail_world==1 and game.detail_slot==1,"collection opens detail for owned object")
        game._back()
        check(game.state=="collection","detail back returns collection")
        game.state="relic_reveal"
        p=game._relic_action_rect(1,wide).get_center()
        game._touch_relic_reveal(p,wide)
        check(game.state=="collection","reward View Relics action")
    game.state="playing"
    game.hammers_left=0
    game._touch_game(Vector2.ZERO,Vector2(410,1200))
    check(not game.hammer_mode,"phone empty hammer")
    game._gesture_portrait_tablet(Vector2.ZERO,Vector2(520,1300))
    check(not game.hammer_mode,"portrait empty hammer")
    game._gesture_tablet(Vector2.ZERO,Vector2(1200,700))
    check(not game.hammer_mode,"landscape empty hammer")
    game.hammers_left=1
    game._toggle_hammer()
    check(game.hammer_mode,"available hammer activates")
    game._toggle_hammer()
    check(not game.hammer_mode,"hammer can cancel")
    game.state="settings_fx"
    game.settings_return="paused"
    game._gesture_tablet(Vector2.ZERO,Vector2(100,55))
    check(game.state=="settings","rotated effects back")
    game._gesture_tablet(Vector2.ZERO,Vector2(105,785))
    check(game.save.setting_int("music_volume")==0,"landscape music volume")
    game._gesture_tablet(Vector2.ZERO,Vector2(955,785))
    check(game.save.setting_int("sfx_volume")==100,"landscape effects volume")
    game._gesture_tablet(Vector2.ZERO,Vector2(1250,785))
    check(game.state=="reset_confirm","landscape reset available")
    game._gesture_tablet(Vector2.ZERO,Vector2(50,50))
    check(game.state=="reset_confirm" and game.save.relic_total()==16,"outside reset tap does not reset")
    var p:Vector2=game._reset_rect(false,true).get_center()
    game._gesture_tablet(p,p)
    check(game.state=="settings" and game.save.relic_total()==16,"reset cancel preserves data")
    game.state="reset_confirm"
    p=game._reset_rect(true,true).get_center()
    game._gesture_tablet(p,p)
    check(game.state=="menu" and game.save.relic_total()==0 and game.save.setting_int("sfx_volume")==100,"confirmed reset preserves preferences")
    game.free()
    if failures==0:print("PASS: R02 UI FOUNDATION — 16 sourced relics, 3 layout handlers, arcade goals, save continuity and reset")
    quit(0 if failures==0 else 1)
