extends GutTest


func test_modulo_gives_the_remainder() -> void:
	var ops := Operations.new()
	assert_eq(ops.modulo(17, 5), 2)
	assert_eq(ops.modulo(5, 17), 5, "the order of the inputs matters")
	assert_eq(ops.modulo(10, 5), 0, "nothing left is a remainder of 0, not a dropped number")
	assert_eq(ops.modulo(0, 5), 0)


func test_modulo_by_zero_gives_nothing() -> void:
	assert_null(Operations.new().modulo(17, 0))


func test_the_left_input_is_divided_by_the_right_one() -> void:
	var sim := SimFixture.empty_sim()
	sim.place(&"modulo", Vector2i(5, 5), 0)
	assert_true(sim.offer(Vector2i(5, 6), PortDef.Side.UP, 17))
	assert_true(sim.offer(Vector2i(6, 6), PortDef.Side.UP, 5))
	for i in Simulation.ticks_for(Registry.buildings[&"modulo"].duration):
		sim.step()
	assert_eq(sim.building_at(Vector2i(5, 5)).outputs, [2])
