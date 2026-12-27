extends GutTest

const UP := 0
const RIGHT := 1
const DOWN := 2

# The two ores and what the ship asks for: 1100 and 0110 differ exactly where 1010 has its ones.
const ORE_A := 0b1100
const ORE_B := 0b0110
const WANTED := 0b1010

var sim: Simulation


func wide_gates() -> Operations:
	var ops := Operations.new()
	ops.bit_width = 4
	return ops


# (A ALI B) IN NE (A IN B): what the level asks the player to build out of the three gates.
func xor_from_gates(a: int, b: int) -> Variant:
	var ops := wide_gates()
	return ops.bit_and(ops.bit_or(a, b), ops.bit_not(ops.bit_and(a, b)))


func test_the_rule_the_level_teaches_is_exclusive_or() -> void:
	for a in 16:
		for b in 16:
			assert_eq(xor_from_gates(a, b), a ^ b, "%d XOR %d" % [a, b])


func test_level_offers_the_three_gates_over_four_bit_numbers() -> void:
	var level: LevelDef = Registry.levels[&"bit_02"]
	for id in [&"bit_not", &"bit_and", &"bit_or"]:
		assert_has(level.buildable, Registry.buildings[id])
	assert_eq(level.bit_width, 4)
	assert_eq(level.goals, {WANTED: 4} as Dictionary[int, int])
	assert_eq(LevelGroups.group_title(level.grade, [level]), "Bitna matematika")


# The whole point of the level: what the ship wants is not lying on the ground, so it has to be built.
func test_neither_ore_already_holds_the_number_the_ship_wants() -> void:
	sim = Simulation.from_level(Registry.levels[&"bit_02"], Registry.buildings)
	assert_eq(sim.ore[Vector2i(0, 9)], ORE_A)
	assert_eq(sim.ore[Vector2i(1, 9)], ORE_B)
	assert_eq(sim.ore[Vector2i(-3, 12)], ORE_A)
	assert_eq(sim.ore[Vector2i(4, 12)], ORE_B)
	assert_false(sim.ore.has(Vector2i(5, 9)))
	for value: int in sim.ore.values():
		assert_ne(value, WANTED, "a miner alone would finish the level")


# Every number the gates can reach from the two ores with at most this many gates one after another.
func reachable_with(gates: int) -> Dictionary:
	var ops := wide_gates()
	var known := {ORE_A: true, ORE_B: true}
	for depth in gates:
		var found := {}
		for a: int in known:
			var flipped: Variant = ops.bit_not(a)
			if flipped != null:
				found[flipped] = true
			for b: int in known:
				var both: Variant = ops.bit_and(a, b)
				if both != null:
					found[both] = true
				var either: Variant = ops.bit_or(a, b)
				if either != null:
					found[either] = true
		known.merge(found)
	return known


# Guards the design of the level: the ores are chosen so that no cheap trick gets to 1010, and the
# shortest way there is the three-gate XOR rule. Change either ore and this test should say so.
func test_no_short_circuit_reaches_the_number_the_ship_wants() -> void:
	assert_false(reachable_with(1).has(WANTED), "one gate must not be enough")
	assert_false(reachable_with(2).has(WANTED), "two gates must not be enough")
	assert_true(reachable_with(3).has(WANTED), "three gates are, by the XOR rule")


# Builds the whole circuit the tutorial walks through, to prove the level can be finished as laid out.
func build_xor() -> void:
	sim = Simulation.from_level(Registry.levels[&"bit_02"], Registry.buildings)
	var plan := [
		# A and B straight into the OR gate.
		[&"miner", Vector2i(0, 9), UP], [&"miner", Vector2i(1, 9), UP],
		[&"bit_or", Vector2i(0, 8), UP],
		# The OR result over to the final gate.
		[&"conveyor", Vector2i(0, 7), RIGHT], [&"conveyor", Vector2i(1, 7), UP],
		[&"conveyor", Vector2i(1, 6), UP],
		# A second A, the long way round, and a second B straight up into the AND gate.
		[&"miner", Vector2i(-1, 11), DOWN], [&"miner", Vector2i(3, 10), UP],
		[&"conveyor", Vector2i(-1, 12), RIGHT], [&"conveyor", Vector2i(0, 12), RIGHT],
		[&"conveyor", Vector2i(1, 12), RIGHT], [&"conveyor", Vector2i(2, 12), UP],
		[&"conveyor", Vector2i(2, 11), UP], [&"conveyor", Vector2i(2, 10), UP],
		[&"bit_and", Vector2i(2, 9), UP],
		# NE over the AND result, then up to the final gate.
		[&"bit_not", Vector2i(2, 8), UP],
		[&"conveyor", Vector2i(2, 7), UP], [&"conveyor", Vector2i(2, 6), UP],
		# The two halves meet, and the result goes to the ship.
		[&"bit_and", Vector2i(1, 5), UP],
		[&"conveyor", Vector2i(1, 4), UP],
	]
	for step: Array in plan:
		assert_true(sim.place(step[0], step[1], step[2]), "placing %s at %s" % [step[0], step[1]])


func test_the_circuit_delivers_the_four_numbers_the_level_asks_for() -> void:
	build_xor()
	for i in 3000:
		sim.step()
	assert_eq(sim.tracker.received.keys(), [WANTED], "only XOR results reach the ship")
	assert_true(sim.tracker.is_complete(), "the level finishes")


# Taking the NOT gate out leaves the AND gate with nothing on one side, so nothing reaches the ship.
# This pins down that the gate is load-bearing rather than decoration.
func test_without_the_not_gate_the_and_gate_never_fires() -> void:
	build_xor()
	sim.remove(Vector2i(2, 8))
	for i in 3000:
		sim.step()
	assert_eq(sim.tracker.received.get(WANTED, 0), 0)
