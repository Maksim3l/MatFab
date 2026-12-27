extends GutTest

const UP := 0
const RIGHT := 1

const X := 17
const Y := 5

var level: LevelDef
var sim: Simulation


func before_each() -> void:
	level = Registry.levels[&"p1_01"]
	sim = Simulation.from_level(level, Registry.buildings)


func place_all(plan: Array) -> void:
	for step: Array in plan:
		assert_true(sim.place(step[0], step[1], step[2]), "placing %s at %s" % [step[0], step[1]])


func run_steps(count: int) -> void:
	for i in count:
		sim.step()


func build_first_print() -> void:
	place_all([
		[&"miner", Vector2i(0, 9), UP], [&"miner", Vector2i(1, 9), UP],
		[&"modulo", Vector2i(0, 8), UP],
		[&"conveyor", Vector2i(0, 7), UP], [&"conveyor", Vector2i(0, 6), UP],
		[&"conveyor", Vector2i(0, 5), UP], [&"conveyor", Vector2i(0, 4), UP],
	])


# The sum takes the place of the belt right above the modulo block.
func change_to_second_print() -> void:
	assert_true(sim.remove(Vector2i(0, 7)))
	place_all([
		[&"miner", Vector2i(-1, 9), UP], [&"conveyor", Vector2i(-1, 8), UP],
		[&"sum", Vector2i(-1, 7), UP],
		[&"conveyor", Vector2i(-1, 6), RIGHT],
	])


func test_the_level_is_under_programiranje_1() -> void:
	assert_eq(LevelGroups.group_title(level.grade, [level]), "Programiranje 1")
	for other in Registry.levels_sorted:
		if other.grade == level.grade:
			assert_eq(other.group_title, "Programiranje 1", "%s shares the group" % other.id)


# The code, the ores and the goals are written separately in the level, so this holds them together.
func test_the_goals_are_what_the_program_prints() -> void:
	assert_eq(level.code, "x = %d\ny = %d\nprint(x %% y)\nprint(x + x %% y)" % [X, Y])
	assert_eq(level.goals.keys(), [X % Y, X + X % Y])
	assert_eq(sim.ore[Vector2i(0, 9)], X)
	assert_eq(sim.ore[Vector2i(1, 9)], Y)


# The first print needs the modulo block, and the second needs both blocks.
func test_no_shortcut_prints_the_goals() -> void:
	var ops := Operations.new()
	var one_block: Array = []
	for a: int in [X, Y]:
		for b: int in [X, Y]:
			assert_does_not_have(level.goals.keys(), ops.sum(a, b), "a sum alone")
			one_block.append(ops.sum(a, b))
			one_block.append(ops.modulo(a, b))
	assert_does_not_have(level.goals.keys(), X)
	assert_does_not_have(level.goals.keys(), Y)
	assert_does_not_have(one_block, X + X % Y, "one block must not reach the second print")


func test_the_factory_the_tutorial_describes_finishes_the_level() -> void:
	build_first_print()
	run_steps(400)
	assert_eq(sim.tracker.received.keys(), [2], "only x % y reaches the ship")
	assert_eq(sim.tracker.current_goal(), 19)
	change_to_second_print()
	run_steps(600)
	assert_eq(sim.tracker.received.keys(), [2, 19])
	assert_true(sim.tracker.is_complete())
