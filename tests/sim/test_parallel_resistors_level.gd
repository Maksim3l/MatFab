extends GutTest

const UP := 0
const RIGHT := 1

const R1 := 10
const R2 := 15
const WANTED := 6

var level: LevelDef
var sim: Simulation


func before_each() -> void:
	level = Registry.levels[&"el_01"]
	sim = Simulation.from_level(level, Registry.buildings)


func test_the_level_is_under_elektrotehnika() -> void:
	assert_eq(LevelGroups.group_title(level.grade, [level]), "Elektrotehnika")
	for other in Registry.levels_sorted:
		if other.grade == level.grade:
			assert_eq(other.group_title, "Elektrotehnika", "%s shares the group" % other.id)


# The ores and the goal are written separately in the level, so this holds them together.
func test_the_goal_is_the_resistance_of_the_two_ores_in_parallel() -> void:
	assert_eq(level.goals.keys(), [WANTED])
	assert_eq(R1 * R2, WANTED * (R1 + R2))
	assert_eq([sim.ore[Vector2i(0, 9)], sim.ore[Vector2i(1, 9)]], [R1, R2])
	assert_eq([sim.ore[Vector2i(2, 9)], sim.ore[Vector2i(3, 9)]], [R2, R1])


# Every number one more block can make out of the known ones.
func one_block_more(known: Array) -> Array:
	var ops := Operations.new()
	var found := {}
	for a: int in known:
		for b: int in known:
			for result: Variant in [ops.sum(a, b), ops.multiply(a, b), ops.divide(a, b)]:
				if result != null:
					found[result] = true
	return found.keys()


# Guards the design of the level: with ores like 6 and 3 a single division gives the goal. With these
# the only way in two blocks is the product divided by the sum.
func test_only_the_rule_gives_the_goal_in_two_blocks() -> void:
	var ops := Operations.new()
	var first := one_block_more([R1, R2])
	assert_does_not_have(first, WANTED, "one block must not be enough")
	var known := [R1, R2]
	for number: int in first:
		if not known.has(number):
			known.append(number)
	for a: int in known:
		for b: int in known:
			assert_ne(ops.sum(a, b), WANTED, "%d + %d" % [a, b])
			assert_ne(ops.multiply(a, b), WANTED, "%d * %d" % [a, b])
			if ops.divide(a, b) == WANTED:
				assert_eq([a, b], [R1 * R2, R1 + R2])


func test_the_factory_the_tutorial_describes_finishes_the_level() -> void:
	for step: Array in [
		[&"miner", Vector2i(0, 9), UP], [&"miner", Vector2i(1, 9), UP],
		[&"miner", Vector2i(2, 9), UP], [&"miner", Vector2i(3, 9), UP],
		[&"multiply", Vector2i(0, 8), UP], [&"sum", Vector2i(2, 8), UP],
		[&"conveyor", Vector2i(0, 7), RIGHT], [&"conveyor", Vector2i(1, 7), UP],
		[&"conveyor", Vector2i(2, 7), UP],
		[&"divide", Vector2i(1, 6), UP],
		[&"conveyor", Vector2i(1, 5), UP], [&"conveyor", Vector2i(1, 4), UP],
	]:
		assert_true(sim.place(step[0], step[1], step[2]), "placing %s at %s" % [step[0], step[1]])
	for i in 1000:
		sim.step()
	assert_eq(sim.tracker.received.keys(), [WANTED], "only the total resistance reaches the ship")
	assert_true(sim.tracker.is_complete())
