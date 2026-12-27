class_name OrePatch extends Resource

@export var value := 1
# The numbers a miner digs one after another, starting over at the end; empty means `value` every time.
@export var sequence: Array[int] = []
# Written on the ore in place of its number, as the name of the variable that runs through `sequence`.
@export var label := ""
@export var cell := Vector2i.ZERO
@export var size := Vector2i(3, 3)
