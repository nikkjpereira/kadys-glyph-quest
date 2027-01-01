extends SceneTree
const Game=preload("res://scripts/main.gd")
const Relics=preload("res://scripts/relic_catalog.gd")
const Locations=preload("res://scripts/location_catalog.gd")
const Rules=preload("res://scripts/quest_rules.gd")
var failures:=0

func _initialize()->void:call_deferred("_run")
func check(ok:bool,why:String)->void:
    if not ok:
        failures+=1
        push_error("R03 FAIL: "+why)

func _run()->void:
    var game=Game.new()
    game.save.reset_progress()
    game.save.data["tutorial_done_v06"]=true
    var names:Dictionary={}
    for w in range(4):
        for lvl in range(1,13):
            var title:=Locations.title(w,lvl)
            check(not title.is_empty() and not names.has(title),"unique named location")
            names[title]=true
        for slot in range(4):
            var entry:=Relics.entry(w,slot)
            check(entry.id=="%d-%d"%[w,slot] and entry.level==(slot+1)*3,"unchanged relic identity")
            check(not entry.image_credit.is_empty(),"image attribution")
            if not OS.get_cmdline_user_args().has("--source-only"):
                check(ResourceLoader.exists(entry.image_path),"offline relic image "+entry.id)
                if ResourceLoader.exists(entry.image_path):
                    check(load(entry.image_path) is Texture2D,"relic texture decodes")
    # Every stage now has a unique bundled stock or original environment.
    for w in range(4):
        for lvl in range(1,13):
            var scene_path:=Locations.image_path(w,lvl)
            check(ResourceLoader.exists(scene_path),"offline environment "+str(w)+"/"+str(lvl))
            if ResourceLoader.exists(scene_path):
                var scene:=load(scene_path) as Texture2D
                check(scene!=null and scene.get_size()==Vector2(1024,1024),"environment dimensions")
            var thumb_path:="res://assets/lost_ages/locations/thumbnails/%d_%02d.webp" % [w,lvl]
            check(ResourceLoader.exists(thumb_path),"offline map thumbnail "+str(w)+"/"+str(lvl))
            if ResourceLoader.exists(thumb_path):
                var thumb:=load(thumb_path) as Texture2D
                check(thumb!=null and thumb.get_size()==Vector2(320,320),"thumbnail dimensions")
    check(game.LocationCredits.RECORDS.size()==44,"stock attribution records")
    for cue in ["hammer","undo"]:
        var path:String="res://assets/lost_ages/sfx/"+cue+".wav"
        check(ResourceLoader.exists(path) and load(path) is AudioStream,"offline audio "+cue)
    game.mode="quest"
    game._start_level(0,1)
    var before:Array=game.board.duplicate()
    var score:int=game.score
    var idx:=0
    while idx<before.size() and before[idx]<0:idx+=1
    game._hammer(-1)
    check(game.booster_age>=1.0,"invalid hammer has no effect")
    game._hammer(idx)
    check(game.booster_fx=="hammer" and game.booster_cell==idx and game.booster_age==0.0,"hammer animation starts")
    check(game.hammers_left==1 and game.score>=score+75,"hammer mechanics")
    game._undo_last()
    check(game.booster_fx=="undo" and game.booster_age==0.0 and not game.rewind_cells.is_empty(),"rewind animation starts")
    check(game.board==before and game.score==score and game.hammers_left==2 and game.undo_left==2,"snapshot and charges restore exactly")
    game._start_level(1,1)
    check(game.booster_age==1.0,"effect not carried to next level")
    game.free()
    if failures==0:print("PASS: R03 EXPEDITIONS")
    quit(1 if failures else 0)
