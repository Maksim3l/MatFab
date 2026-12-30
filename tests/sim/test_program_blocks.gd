extends GutTest


func test_less_gives_one_for_true_and_zero_for_false() -> void:
	var ops := Operations.new()
	assert_eq(ops.less(4, 10), 1)
	assert_eq(ops.less(12, 10), 0)
	assert_eq(ops.less(10, 10), 0, "10 is not less than 10")


func test_greater_gives_one_for_true_and_zero_for_false() -> void:
	var ops := Operations.new()
	assert_eq(ops.greater(17, 4), 1)
	assert_eq(ops.greater(2, 4), 0)
	assert_eq(ops.greater(4, 4), 0, "4 is not greater than 4")


# Runs one block on the given inputs, from left to right, and returns what waits on its outputs.
func outputs_of(id: StringName, inputs: Array) -> Array:
	var sim := SimFixture.empty_sim()
	sim.place(id, Vector2i(5, 5), 0)
	for i in inputs.size():
		assert_true(sim.offer(Vector2i(5 + i, 6), PortDef.Side.UP, inputs[i]))
	for i in Simulation.ticks_for(Registry.buildings[id].duration):
		sim.step()
	return sim.building_at(Vector2i(5, 5)).outputs


func test_copy_gives_the_number_on_both_outputs() -> void:
	assert_eq(outputs_of(&"copy", [7]), [7, 7])


func test_if_sends_the_value_left_when_true_and_right_when_false() -> void:
	assert_eq(outputs_of(&"if_else", [7, 1]), [7, null])
	assert_eq(outputs_of(&"if_else", [7, 0]), [null, 7])
	assert_eq(outputs_of(&"if_else", [0, 1]), [0, null], "0 is a value like any other")


func test_a_miner_digs_a_sequence_in_order_and_starts_over() -> void:
	var patch := OrePatch.new()
	patch.sequence = [4, 12, 7] as Array[int]
	patch.cell = Vector2i(0, 5)
	var level := LevelDef.new()
	level.ore_patches = [patch] as Array[OrePatch]
	var sim := Simulation.from_level(level, Registry.buildings)
	sim.place(&"miner", Vector2i(0, 5), 0)
	var miner := sim.building_at(Vector2i(0, 5))
	var dug: Array = []
	while dug.size() < 5 and sim.building_at(Vector2i(0, 5)).mined < 10:
		sim.step()
		if miner.outputs[0] != null:
			dug.append(miner.outputs[0])
			miner.outputs[0] = null
	assert_eq(dug, [4, 12, 7, 4, 12])
