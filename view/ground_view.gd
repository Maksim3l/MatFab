class_name GroundView extends Node2D

const GROUND_TILE := preload("res://assets/real/background.png")
const ORE_TEXT_COLOR := Color(1, 1, 1, 0.85)
const ORE_FONT_SIZE := 30
# Ore whose numbers change has no number to take its color from.
const SEQUENCE_ORE_COLOR := Color("4b5468")

var sim: Simulation


func show_sim(simulation: Simulation) -> void:
	sim = simulation
	queue_redraw()


static func ore_color(value: int) -> Color:
	return Color.from_hsv(fposmod(0.08 + value * 0.17, 1.0), 0.45, 0.42)


func _draw() -> void:
	if sim == null:
		return
	
	for x in range(sim.bounds.position.x, sim.bounds.end.x):
		for y in range(sim.bounds.position.y, sim.bounds.end.y):
			draw_texture_rect(GROUND_TILE, Grid.cells_rect(Vector2i(x, y), Vector2i.ONE), false)
	for cell in sim.ore:
		var rect := Grid.cells_rect(cell, Vector2i.ONE).grow(-2)
		var patch: OrePatch = sim.sequence_ore.get(cell)
		draw_rect(rect, ore_color(sim.ore[cell]) if patch == null else SEQUENCE_ORE_COLOR)
		var ore_text := NumberText.format(sim.ore[cell], sim.operations.bit_width)
		if patch != null:
			ore_text = patch.label
		var ore_font_size := NumberText.fitted_font_size(ThemeDB.fallback_font, ore_text, ORE_FONT_SIZE, rect.size.x)
		draw_centered_text(rect, ore_text, ore_font_size, ORE_TEXT_COLOR)


func draw_centered_text(rect: Rect2, text: String, font_size: int, color: Color) -> void:
	var baseline := rect.position + Vector2(0, rect.size.y * 0.5 + font_size * 0.35)
	draw_string(ThemeDB.fallback_font, baseline, text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, font_size, color)
