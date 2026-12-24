extends SceneTree

const Game = preload("res://scripts/main.gd")
const Rules = preload("res://scripts/quest_rules.gd")

func deadlock(game: Node) -> void:
    game.board.fill(Rules.EMPTY)
    game.locks.fill(0)
    game.powers.fill(0)
    game.seal_types.fill(0)
    for row in range(8):
        for col in range(3):
            game.board[row*8+col]=(row+col)%6
    game.start_gems=60
    game.state="playing"
    game._finish_or_save()

func check(ok: bool, reason: String) -> bool:
    if not ok:
        push_error(reason)
        quit(1)
    return ok

class FakeAd extends RefCounted:
    func requestRescue(_ticket:int):pass
    func cancelRescue():pass

func _initialize() -> void:
    var game := Game.new()
    game.ad_activity=FakeAd.new()
    game.save.data["tutorial_done_v06"]=true
    game._start_level(0,1)
    game.rescue_preview_enabled=true
    deadlock(game)
    if not check(game._rescue_action_label()=="FREE RESCUE","Free rescue must come first"):return
    game._touch_recovery(Vector2(360,790))
    if not check(game.recovery_used and not game.bonus_rescue_used,"Free rescue consumed bonus"):return
    deadlock(game)
    var initial := game.board.duplicate()
    game._gesture_portrait_tablet(Vector2.ZERO,Vector2(450,765))
    game._reward_result(-game.reward_ticket)
    if not check(game.state=="recovery" and not game.confirming_test_reward and game.board==initial,"Cancel changed board"):return
    game._touch_recovery(Vector2(360,790))
    game._back()
    if not check(not game.confirming_test_reward and game.state=="recovery","Back did not cancel"):return
    game._touch_recovery(Vector2(360,790))
    var reopened := Game.new()
    reopened.ad_activity=FakeAd.new()
    reopened.rescue_preview_enabled=true
    reopened.save.load_all()
    if not check(reopened._resume_saved() and reopened.board==initial and not reopened.confirming_test_reward and not reopened.bonus_rescue_used,"Interrupted reward was credited"):return
    reopened._gesture_tablet(Vector2.ZERO,Vector2(800,470))
    reopened._gesture_tablet(Vector2.ZERO,Vector2(800,470))
    if not check(not reopened.bonus_rescue_used,"Double tap granted rescue"):return
    reopened._reward_result(reopened.reward_ticket)
    reopened._reward_result(reopened.reward_ticket)
    if not check(reopened.bonus_rescue_used and reopened.state=="playing" and Rules.remaining(reopened.board)==24,"Completed reward failed"):return
    var after := reopened.board.duplicate()
    reopened._rescue_action()
    if not check(reopened.board==after and reopened.boosters_used==2,"Duplicate reward"):return
    game.save.load_all()
    if not check(game._resume_saved() and game.bonus_rescue_used and game.board==after,"Spent reward lost on restore"):return
    deadlock(game)
    if not check(game.state=="failure","Third rescue offered"):return
    game._start_level(0,1)
    game.rescue_preview_enabled=false
    game.recovery_used=true
    deadlock(game)
    if not check(game.state=="failure" and not game.bonus_rescue_used,"Ordinary build offered a test reward"):return
    # Pre-preview saves lack the optional field. A qualified deadlock must
    # still win automatically even when a second rescue could be offered.
    game.rescue_preview_enabled=true
    game._start_level(0,1)
    game.recovery_used=true
    deadlock(game)
    game.save.data["current"].erase("bonus_rescue_used")
    game.save.save_all()
    reopened.save.load_all()
    if not check(reopened._resume_saved() and reopened.state=="recovery" and not reopened.bonus_rescue_used,"Legacy save cannot resume"):return
    reopened.start_gems=96
    reopened._finish_or_save()
    if not check(reopened.state=="victory" and reopened.earned_stars==1,"Qualified victory was replaced by a rescue"):return

    # A sealed board cannot shuffle. Clear only existing cells and keep a
    # surviving sealed power attached to its gem as it falls.
    game._start_level(0,1)
    game.board.fill(Rules.EMPTY)
    game.powers.fill(0)
    game.locks.fill(0)
    game.seal_types.fill(0)
    for i in range(24):
        game.board[i]=i%6
        game.locks[i]=1
        game.seal_types[i]=1
    game.powers[3]=4
    game.start_gems=60
    game._finish_or_save()
    game._rescue_action()
    if not check(Rules.remaining(game.board)==21 and game.state=="recovery","Sealed-board free rescue failed"):return
    var moved_power := game.powers.find(4)
    if not check(moved_power>=0 and game.board[moved_power]==3 and game.locks[moved_power]==1,"Rescue detached sealed power"):return
    game._rescue_action()
    game._rescue_secondary_action()
    if not check(game.state=="playing" and not game.recovery_used and not game.bonus_rescue_used,"Retry did not start a fresh attempt"):return
    reopened.free()
    game.free()
    print("PASS: REWARDED RESCUE")
    quit(0)
