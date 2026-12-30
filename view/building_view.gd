class_name BuildingView extends Node2D

const FILL_COLOR := Color("3c4a63")
const BORDER_COLOR := Color("8fa3c7")
const SYMBOL_COLOR := Color.WHITE
const SYMBOL_FONT_SIZE := 34

const BELT_STRAIGHT := preload("res://assets/real/belt_gor_dol.png")
const BELT_TURN_RIGHT := preload("res://assets/real/belt_zavoj_desno.png")
const BELT_TURN_LEFT := preload("res://assets/real/belt_zavoj_levo.png")
const PORT_COLOR := Color("f0c35a")
const PORT_FONT_SIZE := 13
const GOAL_RADIUS := 0.62
const GOAL_FONT_SIZE := 72
const GOAL_PROGRESS_FONT_SIZE := 34

var sim: Simulation


func show_sim(simulation: Simulation) -> void:
	sim = simulation


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if sim == null:
		return
	for building in sim.buildings:
		if building.def.behavior == BuildingDef.Behavior.CONVEYOR:
			draw_conveyor(building.origin, ConveyorPath.input_side(sim, building), building.front_side(), 1.0)
		elif building.def.behavior == BuildingDef.Behavior.MOTHERSHIP and sim.tracker != null and not sim.tracker.is_complete():
			draw_mothership_goal(building)
		else:
			draw_placeholder(building.def, building.origin, building.rotation, 1.0)


func draw_placeholder(def: BuildingDef, origin: Vector2i, rotation: int, alpha: float, tint := Color.WHITE) -> void:
	var size := Ports.rotated_size(def.size, rotation)
	if def.sprite != null:
		draw_sprite(def, Grid.cells_rect(origin, size).get_center(), rotation, Color(tint, alpha))
	elif not def.holes.is_empty():
		draw_frame(def, origin, rotation, alpha, tint)
	else:
		var rect := Grid.cells_rect(origin, size).grow(-4)
		draw_rect(rect, FILL_COLOR * tint * Color(1, 1, 1, alpha))
		draw_rect(rect, BORDER_COLOR * tint * Color(1, 1, 1, alpha), false, 3.0)
		# Port labels need room on both sides of the symbol.
		var has_labels := (def.inputs + def.outputs).any(func(port: PortDef) -> bool: return port.label != "")
		var symbol_width := rect.size.x - (56 if has_labels else 12)
		var font_size := NumberText.fitted_font_size(ThemeDB.fallback_font, def.symbol, SYMBOL_FONT_SIZE * mini(size.x, size.y), symbol_width)
		var baseline := rect.position + Vector2(0, rect.size.y * 0.5 + font_size * 0.35)
		draw_string(ThemeDB.fallback_font, baseline, def.symbol, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, font_size, Color(SYMBOL_COLOR, alpha))
	var probe := BuildingState.new(def, origin, rotation)
	for port in def.inputs:
		if port.source == PortDef.Source.NEIGHBOR:
			draw_port_mark(Ports.world_cell(probe, port), Ports.world_side(probe, port), false, alpha)
			draw_port_label(probe, port, alpha)
	for port in def.outputs:
		draw_port_mark(Ports.world_cell(probe, port), Ports.world_side(probe, port), true, alpha)
		draw_port_label(probe, port, alpha)


# A block with holes, cell by cell, with its outline only where it borders a cell it leaves free. The symbol goes
# on the block's top row, the bar above the mouth of a while block.
func draw_frame(def: BuildingDef, origin: Vector2i, rotation: int, alpha: float, tint: Color) -> void:
	var covered := Ports.covered_cells(def.size, origin, rotation, def.holes)
	var fill := FILL_COLOR * tint * Color(1, 1, 1, alpha)
	var border := BORDER_COLOR * tint * Color(1, 1, 1, alpha)
	for cell in covered:
		draw_rect(Grid.cells_rect(cell, Vector2i.ONE), fill)
	for cell in covered:
		var rect := Grid.cells_rect(cell, Vector2i.ONE).grow(-1.5)
		var corners := [rect.position, rect.position + Vector2(rect.size.x, 0), rect.end, rect.position + Vector2(0, rect.size.y)]
		for side in 4:
			if not covered.has(cell + Ports.direction(side)):
				draw_line(corners[side], corners[(side + 1) % 4], border, 3.0)
	var first := origin + Ports.rotate_cell(Vector2i.ZERO, def.size, rotation)
	var last := origin + Ports.rotate_cell(Vector2i(def.size.x - 1, 0), def.size, rotation)
	var top_left := Vector2i(mini(first.x, last.x), mini(first.y, last.y))
	var bar := Grid.cells_rect(top_left, (first - last).abs() + Vector2i.ONE).grow(-4)
	var font_size := NumberText.fitted_font_size(ThemeDB.fallback_font, def.symbol, SYMBOL_FONT_SIZE, bar.size.x - 12)
	var baseline := bar.position + Vector2(0, bar.size.y * 0.5 + font_size * 0.35)
	draw_string(ThemeDB.fallback_font, baseline, def.symbol, HORIZONTAL_ALIGNMENT_CENTER, bar.size.x, font_size, Color(SYMBOL_COLOR, alpha))


# Just inside the edge the port is on; on the left and right edges the text starts and ends there.
func draw_port_label(building: BuildingState, port: PortDef, alpha: float) -> void:
	if port.label == "":
		return
	var side := Ports.world_side(building, port)
	var width := float(Grid.CELL_SIZE)
	var at := Grid.cell_center(Ports.world_cell(building, port)) + Vector2(-width * 0.5, PORT_FONT_SIZE * 0.35)
	var alignment := HORIZONTAL_ALIGNMENT_CENTER
	match side:
		PortDef.Side.UP:
			at.y -= width * 0.27
		PortDef.Side.DOWN:
			at.y += width * 0.27
		PortDef.Side.LEFT:
			at.x += width * 0.2
			alignment = HORIZONTAL_ALIGNMENT_LEFT
		PortDef.Side.RIGHT:
			at.x -= width * 0.2
			alignment = HORIZONTAL_ALIGNMENT_RIGHT
	draw_string(ThemeDB.fallback_font, at, port.label, alignment, width, PORT_FONT_SIZE, Color(PORT_COLOR, alpha))


# A small triangle on the port edge, pointing out of the building for outputs and into it for inputs.
func draw_port_mark(cell: Vector2i, side: int, outward: bool, alpha: float) -> void:
	var center := Grid.cell_center(cell)
	var direction := Vector2(Ports.direction(side))
	var edge := center + direction * Grid.CELL_SIZE * 0.5
	var across := direction.orthogonal() * Grid.CELL_SIZE * 0.14
	var depth := direction * Grid.CELL_SIZE * 0.16 * (1.0 if outward else -1.0)
	var base := edge - depth * 0.5
	draw_colored_polygon(PackedVector2Array([base + across, base - across, base + depth]), Color(PORT_COLOR, alpha))


func draw_sprite(def: BuildingDef, center: Vector2, rotation: int, color: Color) -> void:
	var footprint := Vector2(def.size * Grid.CELL_SIZE)
	if def.sprite_turns % 2 == 1:
		footprint = Vector2(footprint.y, footprint.x)
	var texture_size := def.sprite.get_size()
	var fit := minf(footprint.x / texture_size.x, footprint.y / texture_size.y)
	draw_turned_texture(def.sprite, center, texture_size * fit, rotation + def.sprite_turns, color)


func draw_turned_texture(texture: Texture2D, center: Vector2, size: Vector2, quarter_turns: int, color: Color) -> void:
	draw_set_transform(center, quarter_turns * PI / 2.0)
	draw_texture_rect(texture, Rect2(-size / 2.0, size), false, color)
	draw_set_transform(Vector2.ZERO)


func draw_conveyor(cell: Vector2i, input_side: int, front_side: int, alpha: float, tint := Color.WHITE) -> void:
	var texture := BELT_STRAIGHT
	var art_front := PortDef.Side.UP
	match posmod(input_side - front_side, 4):
		1:
			texture = BELT_TURN_RIGHT
			art_front = PortDef.Side.RIGHT
		3:
			texture = BELT_TURN_LEFT
			art_front = PortDef.Side.LEFT
	var size := Vector2.ONE * Grid.CELL_SIZE
	draw_turned_texture(texture, Grid.cell_center(cell), size, front_side - art_front, Color(tint, alpha))


# The mothership shows the one number it asks for now, big, with how many of it have arrived.
func draw_mothership_goal(mothership: BuildingState) -> void:
	var rect := Grid.cells_rect(mothership.origin, mothership.size()).grow(-4)
	draw_rect(rect, FILL_COLOR)
	draw_rect(rect, BORDER_COLOR, false, 3.0)
	var goal := sim.tracker.current_goal()
	var center := rect.get_center() - Vector2(0, rect.size.y * 0.1)
	var radius := GOAL_RADIUS * Grid.CELL_SIZE
	draw_circle(center, radius + 3.0, Color(0, 0, 0, 0.55))
	draw_circle(center, radius, ItemView.number_color(goal))
	var font := ThemeDB.fallback_font
	var goal_text := NumberText.format(goal, sim.operations.bit_width)
	# Inside a circle, so the text gets a little less than the full diameter.
	var goal_font_size := NumberText.fitted_font_size(font, goal_text, GOAL_FONT_SIZE, radius * 1.8)
	draw_string(font, center + Vector2(-radius, goal_font_size * 0.35), goal_text, HORIZONTAL_ALIGNMENT_CENTER, radius * 2.0, goal_font_size, SYMBOL_COLOR)
	var progress := "%d / %d" % [sim.tracker.progress(goal), sim.tracker.goals[goal]]
	var progress_baseline := Vector2(rect.position.x, rect.end.y - rect.size.y * 0.1)
	draw_string(font, progress_baseline, progress, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, GOAL_PROGRESS_FONT_SIZE, SYMBOL_COLOR)
