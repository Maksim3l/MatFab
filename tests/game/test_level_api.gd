extends GutTest

const LevelApiScript := preload("res://game/level_api.gd")


func test_reads_each_argument_by_its_prefix() -> void:
	var args := PackedStringArray(["--verbose", "--matfab-level=bit_01", "--matfab-api=1", "--matfab-exit-label=Nazaj v Učko"])
	assert_eq(LevelApi.arg_value(args, LevelApi.LEVEL_ARG), "bit_01")
	assert_eq(LevelApi.arg_value(args, LevelApi.API_ARG), "1")
	assert_eq(LevelApi.arg_value(args, LevelApi.EXIT_LABEL_ARG), "Nazaj v Učko")


func test_no_level_argument_means_the_normal_game() -> void:
	assert_eq(LevelApi.arg_value(PackedStringArray(["--verbose"]), LevelApi.LEVEL_ARG), "")
	assert_false(LevelApi.is_embedded())


func test_a_host_on_another_api_version_gets_no_level() -> void:
	var level: LevelDef = Registry.levels[&"bit_01"]
	assert_eq(LevelApi.refusal(LevelApi.API_VERSION, level), &"")
	assert_eq(LevelApi.refusal(0, level), &"api_version", "a host that named no version")
	assert_eq(LevelApi.refusal(LevelApi.API_VERSION + 1, level), &"api_version")
	assert_eq(LevelApi.refusal(LevelApi.API_VERSION, null), &"level_not_found")


func test_the_leave_button_names_the_host_when_embedded() -> void:
	var api: Node = autofree(LevelApiScript.new())
	assert_eq(api.leave_label(), "Glavni meni")
	api.level_id = &"bit_01"
	assert_eq(api.leave_label(), "Končaj")
	api.exit_label = "Nazaj v Učko"
	assert_eq(api.leave_label(), "Nazaj v Učko")


func test_closing_reports_the_goal_numbers_delivered() -> void:
	var tracker := GoalTracker.new({0: 3, 1: 3} as Dictionary[int, int])
	for number in [0, 0, 1]:
		tracker.receive(number)
	assert_eq(LevelApi.closing_progress(tracker, false), [3, 6])
	assert_eq(LevelApi.closing_progress(tracker, true), [6, 6], "completed earlier in the run, then restarted")
