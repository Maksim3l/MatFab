extends GutTest

const UP := 0

const X := 17
const Y := 5

var level: LevelDef
var sim: Simulation


func before_each() -> void:
	level = Registry.levels[&"p1_01"]
	sim = Simulation.from_level(level, Registry.buildings)


func test_the_level_is_under_programiranje_1() -> void:
	assert_eq(LevelGroups.group_title(level.grade, [level]), "Programiranje 1")
	for other in Registry.levels_sorted:
		if other.grade == level.grade:
			assert_eq(other.group_title, "Programiranje 1", "%s shares the group" % other.id)


# The code, the ores and the goals are written separately in the level, so this holds them together.
func test_the_goals_are_what_the_program_prints() -> void:
	assert_eq(level.code, "x = %d\ny = %d\nprint(x %% y)" % [X, Y])
	assert_eq(level.goals.keys(), [X % Y])
	assert_eq(sim.ore[Vector2i(0, 9)], X)
	assert_eq(sim.ore[Vector2i(1, 9)], Y)


# 5 % 17 is 5, so only x on the left gives the goal.
func test_the_order_of_the_inputs_matters() -> void:
	assert_ne(Operations.new().modulo(Y, X), X % Y)


func test_the_factory_the_tutorial_describes_finishes_the_level() -> void:
	for step: Array in [
		[&"miner", Vector2i(0, 9), UP], [&"miner", Vector2i(1, 9), UP],
		[&"modulo", Vector2i(0, 8), UP],
		[&"conveyor", Vector2i(0, 7), UP], [&"conveyor", Vector2i(0, 6), UP],
		[&"conveyor", Vector2i(0, 5), UP], [&"conveyor", Vector2i(0, 4), UP],
	]:
		assert_true(sim.place(step[0], step[1], step[2]), "placing %s at %s" % [step[0], step[1]])
	for i in 400:
		sim.step()
	assert_true(sim.tracker.is_complete())
