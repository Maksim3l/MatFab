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


func test_a_wrong_output_resets_the_rows_and_says_why() -> void:
	var tracker := GoalTracker.new({2: 1, 3: 1} as Dictionary[int, int], true)
	hud.show_goals(tracker)
	tracker.receive(2)
	var count_label: Label = hud.goal_rows[2].get_child(0).get_child(1)
	assert_eq(count_label.text, "1 / 1")
	assert_false(hud.rejected_text.visible)
	tracker.receive(7)
	assert_eq(count_label.text, "0 / 1")
	assert_false(count_label.has_theme_color_override("font_color"), "the row is no longer done")
	assert_true(hud.rejected_text.visible)
	assert_string_contains(hud.rejected_text.text, "7")


# On a 1280 wide screen the tutorial panel starts 362 from the left, so the code has to end before that.
func test_the_code_of_every_level_stays_clear_of_the_tutorial() -> void:
	for level in Registry.levels_sorted:
		hud.show_code(level.code)
		assert_lt(16.0 + hud.code_panel.get_combined_minimum_size().x, 362.0, "%s" % level.id)
