class_name BuildingDef extends Resource

enum Behavior { PROCESSOR, CONVEYOR, MOTHERSHIP, WHILE }

@export var display_name := ""
# What the block does, shown above the hotbar while it is the tool.
@export_multiline var description := ""
@export var symbol := ""
@export var sprite: Texture2D
@export_range(0, 3) var sprite_turns := 0
@export var behavior := Behavior.PROCESSOR
@export var size := Vector2i.ONE
# Cells inside `size` the block leaves free, like the mouth of a while block where its body goes.
@export var holes: Array[Vector2i] = []
@export var inputs: Array[PortDef] = []
@export var outputs: Array[PortDef] = []
@export var operation: StringName
# The number a while block compares x with: `while x > compare_to`.
@export var compare_to := 0
@export var duration := 0.5
@export var keep_selected := false

# World saves store this id; renaming the .tres drops saved buildings of this type.
var id: StringName
