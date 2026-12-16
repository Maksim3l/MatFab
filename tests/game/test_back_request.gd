extends GutTest

const GameScript := preload("res://game/game.gd")


func test_one_android_back_press_is_taken_once() -> void:
	var game: Node = autofree(GameScript.new())
	assert_true(game.take_back_request(1000))
	assert_false(game.take_back_request(1000), "the same press, sent again as the back key")
	assert_false(game.take_back_request(1000 + Game.BACK_REPEAT_MSEC - 1))
	assert_true(game.take_back_request(1000 + Game.BACK_REPEAT_MSEC), "the next press")
