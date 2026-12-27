extends GutTest

const UP := 0
const RIGHT := 1
const NUMBERS: Array[int] = [4, 12, 7, 15]

var level: LevelDef
var sim: Simulation


func before_each() -> void:
	level = Registry.levels[&"p1_02"]
	sim = Simulation.from_level(level, Registry.buildings)
	watch_signals(sim.tracker)


func place_all(plan: Array) -> void:
	for step: Array in plan:
		assert_true(sim.place(step[0], step[1], step[2]), "placing %s at %s" % [step[0], step[1]])


func place_belt_up(x: int, from_y: int, to_y: int) -> void:
	for y in range(from_y, to_y - 1, -1):
		assert_true(sim.place(&"conveyor", Vector2i(x, y), UP))


func run_steps(count: int) -> void:
	for i in count:
		sim.step()


# The code, the ore and the goals are written separately in the level, so this holds them together.
func test_the_goals_are_what_the_program_prints() -> void:
	assert_eq(level.code, "for x in [4, 12, 7, 15]:\n    if x < 10:\n        print(x + 10)\n    else:\n        print(x)")
	assert_eq(sim.sequence_ore[Vector2i(1, 11)].sequence, NUMBERS)
	assert_eq(level.goals.keys(), NUMBERS.map(func(x: int) -> int: return x + 10 if x < 10 else x))


func test_the_factory_the_tutorial_describes_finishes_the_level() -> void:
	place_all([
		[&"miner", Vector2i(1, 11), UP], [&"copy", Vector2i(1, 10), UP],
		[&"conveyor", Vector2i(1, 9), UP],
		[&"miner", Vector2i(3, 10), UP], [&"less", Vector2i(2, 9), UP],
		[&"if_else", Vector2i(1, 8), UP],
		[&"miner", Vector2i(-2, 8), RIGHT], [&"conveyor", Vector2i(-1, 8), RIGHT],
		[&"conveyor", Vector2i(0, 8), UP], [&"sum", Vector2i(0, 7), UP],
	])
	place_belt_up(0, 6, 4)
	place_belt_up(2, 7, 4)
	run_steps(1200)
	assert_signal_not_emitted(sim.tracker, "rejected")
	assert_true(sim.tracker.is_complete())


# Without the if, every way to send the numbers on also sends one the program does not print.
func test_sending_every_number_straight_to_the_ship_does_not_finish() -> void:
	place_all([[&"miner", Vector2i(1, 11), UP]])
	place_belt_up(1, 10, 4)
	run_steps(4000)
	assert_signal_emitted(sim.tracker, "rejected")
	assert_false(sim.tracker.is_complete())


func test_adding_ten_to_every_number_does_not_finish() -> void:
	place_all([
		[&"miner", Vector2i(2, 11), UP], [&"miner", Vector2i(3, 11), UP],
		[&"sum", Vector2i(2, 10), UP],
	])
	place_belt_up(2, 9, 4)
	run_steps(4000)
	assert_signal_emitted(sim.tracker, "rejected")
	assert_false(sim.tracker.is_complete())


func test_doing_both_without_the_if_does_not_finish() -> void:
	place_all([
		[&"miner", Vector2i(0, 11), UP],
		[&"miner", Vector2i(2, 11), UP], [&"miner", Vector2i(3, 11), UP],
		[&"sum", Vector2i(2, 10), UP],
	])
	place_belt_up(0, 10, 4)
	place_belt_up(2, 9, 4)
	run_steps(4000)
	assert_false(sim.tracker.is_complete())
