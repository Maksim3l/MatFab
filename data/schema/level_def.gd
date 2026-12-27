class_name LevelDef extends Resource

@export var title := ""
@export var grade := 1
# Heading for this level's group in level select; empty uses the grade title.
@export var group_title := ""
@export var map_size := Vector2i(40, 30)
@export var ore_patches: Array[OrePatch] = []
@export var goals: Dictionary[int, int] = {}
# In a strict level a number that is no goal is a wrong output: the count of every goal starts over.
@export var strict := false
# How many bits the logic gates work on in this level; 1 keeps them on single bits.
@export var bit_width := 1
# The Python program the player builds as a factory, shown under the goals; empty shows no code.
@export_multiline var code := ""
@export var buildable: Array[BuildingDef] = []
# Shown one step at a time in the tutorial panel; shared steps live in data/tutorial/.
@export var tutorial: Array[TutorialStep] = []

# Progress and world saves store this id; renaming the .tres loses that level's progress and save.
var id: StringName
