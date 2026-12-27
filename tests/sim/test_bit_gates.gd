extends GutTest

const UP := 0
const RIGHT := 1
const DOWN := 2

var ops := Operations.new()
var sim: Simulation


func test_and_gives_1_only_for_two_ones() -> void:
	assert_eq(ops.bit_and(1, 1), 1)
	assert_eq(ops.bit_and(1, 0), 0)
	assert_eq(ops.bit_and(0, 1), 0)
	assert_eq(ops.bit_and(0, 0), 0)


func test_or_gives_0_only_for_two_zeros() -> void:
	assert_eq(ops.bit_or(0, 0), 0)
	assert_eq(ops.bit_or(1, 0), 1)
	assert_eq(ops.bit_or(0, 1), 1)
	assert_eq(ops.bit_or(1, 1), 1)


func test_not_flips_a_bit() -> void:
	assert_eq(ops.bit_not(1), 0)
	assert_eq(ops.bit_not(0), 1)


func test_gates_drop_numbers_that_are_not_bits() -> void:
	assert_null(ops.bit_and(2, 1))
	assert_null(ops.bit_or(1, 3))
	assert_null(ops.bit_not(2))


func test_bits_level_offers_the_three_gates() -> void:
	var level: LevelDef = Registry.levels[&"bit_01"]
	for id in [&"bit_not", &"bit_and", &"bit_or"]:
		assert_has(level.buildable, Registry.buildings[id])
	assert_eq(level.goals, {0: 3, 1: 3} as Dictionary[int, int])
	assert_eq(LevelGroups.group_title(level.grade, [level]), "Bitna matematika")


# The level's own ore holds only ones, so its first goal (0) needs the NOT gate.
func test_not_gate_turns_mined_ones_into_the_zeros_the_level_asks_for() -> void:
	sim = Simulation.from_level(Registry.levels[&"bit_01"], Registry.buildings)
	sim.place(&"miner", Vector2i(0, 8), UP)
	assert_true(sim.place(&"bit_not", Vector2i(0, 7), UP))
	for y in range(6, 3, -1):
		sim.place(&"conveyor", Vector2i(0, y), UP)
	for i in 200:
		sim.step()
	assert_gt(sim.tracker.received.get(0, 0), 0)
	assert_eq(sim.tracker.received.keys(), [0])


# --- Wider gates: a level can put whole numbers through them, not just single bits. ---

func test_wide_gates_work_on_whole_numbers() -> void:
	var wide := Operations.new()
	wide.bit_width = 4
	assert_eq(wide.bit_and(0b1100, 0b0110), 0b0100)
	assert_eq(wide.bit_or(0b1100, 0b0110), 0b1110)
	assert_eq(wide.bit_not(0b1100), 0b0011)
	assert_eq(wide.bit_not(0b0110), 0b1001)


func test_wide_gates_drop_numbers_that_do_not_fit() -> void:
	var wide := Operations.new()
	wide.bit_width = 4
	assert_eq(wide.bit_not(0b1111), 0)
	assert_null(wide.bit_and(0b10000, 1))
	assert_null(wide.bit_or(1, 0b10000))
	assert_null(wide.bit_not(0b10000))


# One bit stays exactly as it was, so the first bits level is untouched by the widening.
func test_one_bit_wide_gates_keep_the_old_behaviour() -> void:
	var narrow := Operations.new()
	assert_eq(narrow.bit_width, 1)
	assert_eq(narrow.bit_not(1), 0)
	assert_eq(narrow.bit_not(0), 1)
	assert_null(narrow.bit_and(2, 1))


func test_levels_are_single_bit_unless_they_say_otherwise() -> void:
	assert_eq(Registry.levels[&"bit_01"].bit_width, 1)
	var sim := Simulation.from_level(Registry.levels[&"bit_01"], Registry.buildings)
	assert_eq(sim.operations.bit_width, 1)
