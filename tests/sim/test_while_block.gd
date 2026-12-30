extends GutTest

const UP := 0
const RIGHT := 1
const DOWN := 2
const LEFT := 3
const PLAN: Array = [
	[&"miner", Vector2i(1, 10), UP],
	[&"while_loop", Vector2i(1, 7), UP],
	# The body in the mouth: x - 5.
	[&"subtract", Vector2i(2, 8), UP], [&"miner", Vector2i(3, 9), UP],
	# print(x)
	[&"conveyor", Vector2i(1, 6), UP], [&"conveyor", Vector2i(1, 5), UP], [&"conveyor", Vector2i(1, 4), UP],
]

var sim: Simulation


func before_each() -> void:
	sim = Simulation.from_level(Registry.levels[&"p1_03"], Registry.buildings)
	watch_signals(sim.tracker)


func finishes(plan: Array) -> void:
	for step: Array in plan:
		assert_true(sim.place(step[0], step[1], step[2]), "placing %s at %s" % [step[0], step[1]])
	var ticks := 0
	while ticks < 4000 and not sim.tracker.is_complete():
		sim.step()
		ticks += 1
	assert_true(sim.tracker.is_complete())
	assert_signal_not_emitted(sim.tracker, "rejected")
	gut.p("finished after %.1f s" % (ticks / 20.0))


func test_the_loop_prints_what_the_program_prints() -> void:
	finishes(PLAN)


func test_the_build_order_does_not_matter() -> void:
	var reversed := PLAN.duplicate()
	reversed.reverse()
	finishes(reversed)


func test_any_random_build_order_finishes() -> void:
	seed(1)
	for i in 30:
		sim = Simulation.from_level(Registry.levels[&"p1_03"], Registry.buildings)
		watch_signals(sim.tracker)
		var plan := PLAN.duplicate()
		plan.shuffle()
		finishes(plan)


# The block covers its bars and leaves the mouth and the cell under the right half of the mouth free.
func test_the_body_fits_in_the_mouth() -> void:
	var alone := SimFixture.empty_sim()
	assert_true(alone.place(&"while_loop", Vector2i(5, 5), UP))
	var block := alone.building_at(Vector2i(5, 5))
	for cell: Vector2i in [Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(5, 6), Vector2i(5, 7), Vector2i(6, 7)]:
		assert_eq(alone.building_at(cell), block, "covers %s" % cell)
	for cell: Vector2i in [Vector2i(6, 6), Vector2i(7, 6), Vector2i(7, 7)]:
		assert_null(alone.building_at(cell), "leaves %s free" % cell)
	assert_true(alone.place(&"subtract", Vector2i(6, 6), UP), "the body goes in the mouth")
	assert_false(alone.place(&"subtract", Vector2i(5, 6), UP), "nothing goes on the wall")


# Turned, the mouth turns with the block.
func test_a_turned_block_turns_its_mouth() -> void:
	var alone := SimFixture.empty_sim()
	assert_true(alone.place(&"while_loop", Vector2i(5, 5), RIGHT))
	assert_null(alone.building_at(Vector2i(6, 6)))
	assert_null(alone.building_at(Vector2i(6, 7)))
	assert_null(alone.building_at(Vector2i(5, 7)))
	assert_not_null(alone.building_at(Vector2i(5, 5)))
	assert_not_null(alone.building_at(Vector2i(7, 7)))


# The block alone, with the test sending x and what comes back from the body.
func test_the_block_checks_x_before_every_pass() -> void:
	var alone := SimFixture.empty_sim()
	alone.place(&"while_loop", Vector2i(5, 5), UP)
	var block := alone.building_at(Vector2i(5, 5))
	alone.offer(Vector2i(5, 8), PortDef.Side.UP, 9)
	for i in 20:
		alone.step()
	assert_eq(block.outputs, [9, null], "9 > 4 sends 9 into the body")
	block.outputs[0] = null
	alone.offer(Vector2i(5, 8), PortDef.Side.UP, 8)
	for i in 20:
		alone.step()
	assert_eq(block.outputs, [null, null], "8 waits while 9 is in the body")
	alone.offer(Vector2i(6, 6), PortDef.Side.UP, 3)
	for i in 20:
		alone.step()
	assert_eq(block.outputs, [null, 3], "3 > 4 does not hold, so 3 goes out")
	block.outputs[1] = null
	for i in 20:
		alone.step()
	assert_eq(block.outputs, [8, null], "then the next x goes in")


# A block that waits for a number lost with a removed body would never move again.
func test_removing_the_body_in_the_middle_of_the_loop_does_not_stop_it() -> void:
	for step: Array in PLAN:
		sim.place(step[0], step[1], step[2])
	while not sim.building_at(Vector2i(1, 7)).looping:
		sim.step()
	sim.remove(Vector2i(2, 8))
	finishes([[&"subtract", Vector2i(2, 8), UP]])
