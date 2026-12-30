class_name WhileBehavior extends ProcessorBehavior

# `while x > compare_to:`, a C-shaped block whose body stands in its mouth. Port order in the block's def:
enum In { X, BACK }
enum Out { BODY, DONE }


# Before every pass the block checks x: true sends x up into the body, false lets it out at the top. The body
# gives x back at the top of the mouth. The next x waits outside until this one is done.
func tick(building: BuildingState) -> void:
	var slot := In.BACK if building.looping else In.X
	if building.inputs[slot] != null and building.outputs.count(null) == building.outputs.size():
		building.timer += 1
		if building.timer >= building.duration_ticks():
			check(building, slot)
	send_outputs(building)


func check(building: BuildingState, slot: int) -> void:
	var def := building.def
	var x: int = building.inputs[slot]
	building.looping = sim().operations.call(def.operation, x, def.compare_to) != 0
	building.outputs[Out.BODY if building.looping else Out.DONE] = x
	building.inputs[slot] = null
	# Whatever came back while no number was in the body is not x.
	building.inputs[In.BACK] = null
	building.timer = 0
