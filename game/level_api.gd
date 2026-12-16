extends Node

# Lets another app run one Matfab level: it starts Matfab with `--matfab-level=<level id>` and
# `--matfab-api=<version>`, and gets the outcome back through the `MatfabHost` engine singleton (an Android
# host plugin). docs/level_api.md describes the contract. Without a level argument Matfab runs as the
# normal game and this node does nothing.

const LEVEL_ARG := "--matfab-level="
const API_ARG := "--matfab-api="
const EXIT_LABEL_ARG := "--matfab-exit-label="
const HOST_SINGLETON := "MatfabHost"
# Goes up when an argument or a callback changes in a way an existing host would not understand.
# onLevelRefused is the one callback that never changes, so a host of any version learns about a mismatch.
const API_VERSION := 1
const DEFAULT_EXIT_LABEL := "Končaj"
const MENU_LABEL := "Glavni meni"

# The level the host asked for; empty when Matfab runs on its own.
var level_id := &""
# The API version the host speaks; 0 when it named none.
var host_api := 0
# The host's name for the button that leaves the level; empty uses DEFAULT_EXIT_LABEL.
var exit_label := ""
var host: Object
var completed := false
var started_msec := 0


func _ready() -> void:
	var args := OS.get_cmdline_args() + OS.get_cmdline_user_args()
	level_id = StringName(arg_value(args, LEVEL_ARG))
	if level_id == &"":
		return
	host_api = arg_value(args, API_ARG).to_int()
	exit_label = arg_value(args, EXIT_LABEL_ARG)
	if Engine.has_singleton(HOST_SINGLETON):
		host = Engine.get_singleton(HOST_SINGLETON)
	start.call_deferred()


static func arg_value(args: PackedStringArray, prefix: String) -> String:
	for arg in args:
		if arg.begins_with(prefix):
			return arg.trim_prefix(prefix)
	return ""


func is_embedded() -> bool:
	return level_id != &""


# The button that leaves a level names where it goes: the main menu, or back to the host app.
func leave_label() -> String:
	if not is_embedded():
		return MENU_LABEL
	return exit_label if exit_label != "" else DEFAULT_EXIT_LABEL


# Why the run cannot start, or empty when it can. A host on another API version would misread the other
# callbacks, so it gets no level at all.
static func refusal(host_version: int, level: LevelDef) -> StringName:
	if host_version != API_VERSION:
		return &"api_version"
	if level == null:
		return &"level_not_found"
	return &""


# The host's run starts from the level layout every time, so a level it already saw completed can be played again.
func start() -> void:
	var level: LevelDef = Registry.levels.get(level_id)
	var reason := refusal(host_api, level)
	if reason != &"":
		if reason == &"api_version":
			push_error("The host speaks Level API %d; this Matfab speaks %d." % [host_api, API_VERSION])
		notify_host(&"onLevelRefused", [String(level_id), String(reason)])
		get_tree().quit()
		return
	Game.level_completed.connect(_on_level_completed)
	Game.load_level(level, false)
	Game.open(&"play")
	started_msec = Time.get_ticks_msec()
	notify_host(&"onLevelStarted", [String(level_id)])


func _on_level_completed() -> void:
	completed = true
	notify_host(&"onLevelCompleted", [String(level_id), seconds_played()])


# Every way out of the level (the leave buttons, and back on the pause menu or the complete screen) ends here.
func close() -> void:
	var progress := closing_progress(Game.sim.tracker, completed)
	notify_host(&"onLevelClosed", [String(level_id), completed, progress[0], progress[1], seconds_played()])
	Game.close_level()
	get_tree().quit()


# [delivered, required] for onLevelClosed. A level completed during the run counts as fully delivered, even
# when the player restarted it afterwards and left the new world unfinished.
static func closing_progress(tracker: GoalTracker, was_completed: bool) -> Array:
	var required := tracker.required()
	return [required if was_completed else tracker.delivered(), required]


func seconds_played() -> int:
	@warning_ignore("integer_division")
	return (Time.get_ticks_msec() - started_msec) / 1000


# Without a host plugin (desktop runs, tests) the calls are printed, so a run from the command line shows them.
func notify_host(method: StringName, args: Array) -> void:
	# A Java plugin's methods are not in ClassDB, so has_method() cannot see them; the call goes straight through.
	if host != null:
		host.callv(method, args)
	else:
		print("MatfabHost.%s%s" % [method, args])
