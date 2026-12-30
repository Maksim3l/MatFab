class_name BuildingState extends RefCounted

var def: BuildingDef
var origin: Vector2i
var rotation: int
# One slot per port, each an int or null. A conveyor has one input slot and no ports.
var inputs: Array = []
var outputs: Array = []
var timer := 0
# How many numbers this building has dug; picks the next one on ore that holds a sequence and for
# the miner that counts.
var mined := 0
# A loop block whose number is out in the loop body.
var looping := false


func _init(building_def: BuildingDef, at: Vector2i, quarter_turns: int) -> void:
	def = building_def
	origin = at
	rotation = posmod(quarter_turns, 4)
	inputs.resize(1 if def.behavior == BuildingDef.Behavior.CONVEYOR else def.inputs.size())
	outputs.resize(def.outputs.size())


# True while a loop block has a number on its way through its body.
func in_loop() -> bool:
	return looping


func size() -> Vector2i:
	return Ports.rotated_size(def.size, rotation)


func covered_cells() -> Array[Vector2i]:
	return Ports.covered_cells(def.size, origin, rotation, def.holes)


func front_side() -> int:
	return Ports.rotate_side(PortDef.Side.UP, rotation)


func duration_ticks() -> int:
	return Simulation.ticks_for(def.duration)
