extends GutTest

var hud: Hud


func before_each() -> void:
	hud = preload("res://ui/hud.tscn").instantiate()
	add_child_autofree(hud)


func test_a_level_with_code_shows_it() -> void:
	hud.show_code("x = 17\nprint(x)")
	assert_true(hud.code_panel.visible)
	assert_eq(hud.code_text.text, "x = 17\nprint(x)")


func test_a_level_without_code_shows_no_panel() -> void:
	hud.show_code("")
	assert_false(hud.code_panel.visible)
