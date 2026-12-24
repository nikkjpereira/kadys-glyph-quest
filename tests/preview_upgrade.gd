extends SceneTree

# The workflow runs seed against the old tag, then resumes that file on develop.
func _initialize()->void:
    var game:=preload("res://scripts/main.gd").new()
    if OS.get_cmdline_user_args().has("seed"):
        game.save.data["tutorial_done_v06"]=true
        for level in range(1,4):
            game.save.record_victory(0,level,1200,level)
        game.save.acknowledge_relic(0,0)
        game.save.data["prefs"]["reduce_motion"]=true
        game._start_level(0,4)
        for i in range(64):
            if game.board[i]>=0 and game.locks[i]==0:
                game.powers[i]=3
                break
        game.hints_left=1
        game.hammers_left=0
        game.shuffles_left=1
        game.undo_left=2
        game.recovery_used=true
        game.bonus_rescue_used=true
        game.boosters_used=6
        game._save_current()
        var out:=FileAccess.open(OS.get_environment("FIXTURE"),FileAccess.WRITE)
        out.store_string(FileAccess.get_file_as_string("user://glyph_quest_v2.json"))
        out.close()
    else:
        game.save.load_all()
        if not (game._resume_saved() and game.level==4 and game.state=="playing"
            and game.powers.has(3) and game.recovery_used and game.bonus_rescue_used
            and game.hints_left==1 and game.hammers_left==0 and game.shuffles_left==1
            and game.undo_left==2 and game.save.total_stars()==6
            and game.save.has_relic(0,0) and game.save.pref("reduce_motion")):
            push_error("Upgrade lost progress")
            quit(1)
            return
        game._save_current()
        print("PASS: Preview 1 saved quest restored")
    game.free()
    quit()
