class_name LexifoldPracticeScreen
extends Control

const Score := preload("res://scripts/core/score_number.gd")

const Codes := LexifoldMoveEvaluation.ErrorCode
const PresentationAudio := preload("res://scripts/ui/presentation_audio.gd")
const PresentationTheme := preload("res://scripts/ui/presentation_theme.gd")
const INK := Color("#e3edf5")
const DIM := Color("#b0c0d0")
const MINT := Color("#51d9e8")
const GOLD := Color("#ffc36b")
const PAPER := Color("#f4dec0")
const BACK := Color("#090e17")
const SETTINGS_PATH := "user://lexifold_presentation.cfg"

var session: LexifoldPlaySession
var view: LexifoldSpatialView
var minimap: LexifoldSpatialView
var _minimap_panel: PanelContainer
var _minimap_toggle: Button
var _map_pick: Button
var _map_next: Button
var _map_title: Label
var _values_control: CheckBox
var _menu_values: CheckBox
var _show_values := true
var settings_path := SETTINGS_PATH
var _map_visible := true
var _previous_board_size := -1
var _rotation_caption := ""
var _preset_buttons: Array[LexifoldCameraButton] = []
var rack_buttons: Array[LexifoldLetterTileButton] = []
var confirm_button: Button

var _rules: LexifoldRulesContent
var _formats: Dictionary[String, LexifoldRulesContent] = {}
var _format_picker: OptionButton
var _lexicon: LexifoldLexicon
var _menu_page: Control
var _game_page: Control
var _hud: Label
var _stage_meter: Control
var _stage_confirmed: ProgressBar
var _stage_projected: ProgressBar
var _stage_event: Label
var _urgency_frame: PanelContainer
var _urgency_style: StyleBoxFlat
var _urgency_rank := 0
var _urgency_time := 0.0
const URGENCY_CONFIG := preload("res://data/stage_urgency.tres")
const DisplayPreferences := preload("res://scripts/ui/display_preferences.gd")
var _display_preferences := DisplayPreferences.new()
var _display_choice: OptionButton
var _target_crossed := false
var enable_roguelike := true
var _boon_strip: HFlowContainer
var _boon_scroll: ScrollContainer
var _shown_boons: Array[String] = []
var _shown_boon_levels: Dictionary[String, int] = {}
var _move_status: Label
var _hint_toggle: Button
var _hint_details: VBoxContainer
var _hint_text: Label
var _hint_go: Button
var _hint_visible := false
var _hint_pending := false
var _hint_requested_revision := -1
var _hint_notice := ""
var _hint_notice_revision := -1
var _solver := LexifoldSolverWorker.new()
var _solver_owner: LexifoldRunController
var _solver_purpose := ""
var _search_revision := -1
var _availability_revision := -1
var _availability: Dictionary = {}
var _insight_label: Label
var _powers_button: Button
var _powers_dialog: ConfirmationDialog
var _powers_box: VBoxContainer
var _progress_overlay: PanelContainer
var _progress_box: VBoxContainer
var _progress_revision := -1
const Economy := preload("res://scripts/systems/xp_economy.gd")
const TurnsPanel := preload("res://scripts/ui/turns_panel.gd")
var _turns_panel: TurnsPanel
var _guide_card: PanelContainer
var _guide_heading: Label
var _guide_outline: Panel
var _guide_target: Control
var _guide_key := ""
var _guidance_dismissed := PackedStringArray()
var _exchange_page := false
var _selected_reward: Dictionary = {}
const RunStatistics := preload("res://scripts/ui/run_statistics.gd")
var _terminal_seen := false
const LocalRecords := preload("res://scripts/systems/local_records.gd")
var _records := LocalRecords.new()
var _records_dialog: AcceptDialog
var _records_body: VBoxContainer
var _show_summary_button: Button
var _turn_started := -1
var _active_turn_ms := 0
var _timed_turn := -1
var _share_pending := false
var _crown_icon: Control
var _crown_rank := 0
var _crown_text := ["Unranked", "♛ Bronze · I", "♛ Silver · II", "♛ Gold · III"]
var _difficulty_note: Label
var _new_run_button: Button
var _score_total: Label
var _score_accent: Control
var _score_flight: Label
var _score_config: Dictionary
var _score_tier := 0
var _score_tween: Tween
var _visibility_buttons: Array[Button] = []
var _visibility_mode := LexifoldSpatialView.Visibility.SHOW_ALL
var _scoring := false
var _score_clock := 0.0
var _result_actions: HBoxContainer
var _plane_heading: Label
var _status: Label
var _preview_title: Label
var _preview: RichTextLabel
var _score_panel: PanelContainer
var _details_button: Button
var _details_space: Control
var _compact_layout := false
var _sidebar: VBoxContainer
var _body: HBoxContainer
var _view_tool_bar: HBoxContainer
var _view_display_bar: HBoxContainer
var _touch_dock: HBoxContainer
var _touch_status: Label
var _document_pending := false
var _board_tools_button: Button
var _board_tools_drawer: PanelContainer
var _board_tools_content: VBoxContainer
var _preview_actions: VBoxContainer
var _progress_scroll: ScrollContainer
var _progress_card: PanelContainer
var _phone_layout := false
var _mobile_layout := false
var mobile_short_edge_override := 0.0
var _reward_target_id := 0
var _reward_deck_scroll := 0
var _reward_scroll: ScrollContainer
var _slice_previous: Button
var _slice_next: Button
var _axis_button: Button
var _undo_button: Button
var _clear_button: Button
var _pass_button: Button
var _exchange_button: Button
var _nudge_left: Button
var _nudge_right: Button
var _rack_title: Label
var _rack_panel: LexifoldRackDropZone
var _rack_drag_id := 0
var _rack_drag_slot := -1
var _inspect: AcceptDialog
var _inspect_text: TextEdit
var _pointer_line: Label
enum Action { SELECT_TILE, SELECT_CELL, PLACE, RETURN_TILE, REORDER, SHUFFLE,
	DIRECTION, SLICE, MOVE, ORBIT, PAN, ZOOM, FIT, UNDO, CLEAR, CONFIRM, PASS,
	EXCHANGE, POWERS, FINDER, REVEAL, ADOPT, PAUSE }

var input_device := "keyboard"
var _suspended := false
var _practice_persistent := false
var _resume_practice_button: Button
var _motion_setting: CheckBox
var practice_checkpoint_path := "user://practice_run.dat"
var _developer := false
var _report_result_button: Button
var _playtest_dialog: ConfirmationDialog
var _playtest_text: TextEdit
var _playtest_status: Label
var _reduced_motion := false
var _seed_field: LineEdit
var _mode_picker: OptionButton
var _fixtures: Array
var _pause: PopupPanel
var _modal: ConfirmationDialog
var _assign: ConfirmationDialog
var _blank_choice: OptionButton
var _pad_repeat := 0.0
var _touch_id := -1
var _native_fingers: Dictionary = {}
var _touch_release_guard := false
var _touch_start := Vector2.ZERO
var _touch_tile: Dictionary = {}
var _touch_preview: Control
var _touch_blocked := false
var _touch_camera_transfer := false
var _touch_latest := Vector2.ZERO
var _touch_rack_slot := -1
var _direction_wheel: PanelContainer
var _direction_buttons: Array[Button] = []
var _direction_steps: Array[Vector3i] = []
var _direction_touch := -1
var _direction_touch_position := Vector2.ZERO
var _direction_touch_age := 0.0
var _direction_release := -1
var _pad_device := -1
var _pad_primary_held := false
var _pad_pan_used := false
const PAD_DIRECTIONS := {
	JOY_BUTTON_DPAD_UP: Vector2i.UP, JOY_BUTTON_DPAD_DOWN: Vector2i.DOWN,
	JOY_BUTTON_DPAD_LEFT: Vector2i.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2i.RIGHT,
}
var _pad_direction := Vector2i.ZERO
var _menu_stick := Vector2i.ZERO
var _rack_face_size := Vector2(54, 57)
var _pad_glyphs: Dictionary[String, Texture2D] = {}
var _exchange_dialog: ConfirmationDialog
var _exchange_options: HFlowContainer
var _blank_input: LineEdit
var _pending_blank_id: int = 0
var _pending_blank_cell := Vector3i.ZERO
var _action: Callable
var _return_to_pause := false
var _notice := ""
var _animate_from := -1
var _focus_zone := 0
var _pad_slot := 0
var _finder_panel: PanelContainer
var _finder_status: Label
var _finder_buttons: Dictionary[String, Button] = {}
var _finder_snapshot: LexifoldBoard
var _finder_cells: Dictionary[String, Array] = {}
var _finder_letter := ""
var _finder_index := -1
var _finder_previous: Button
var _finder_next: Button
var _finder_go: Button
var _finder_time := 0.0
const STANDARD_CHECKPOINT := "user://standard_run.dat"
var standard_checkpoint_path := STANDARD_CHECKPOINT
var _resume_standard_button: Button
var _standard_seed: LineEdit
var _run_options: VBoxContainer
var _new_run_panel: PanelContainer
var _main_menu_panel: PanelContainer
var _menu_new_run_button: Button
var _settings_dialog: AcceptDialog
var _credits_dialog: AcceptDialog
var _audio: PresentationAudio
var _guidance_status := "pending"
var _guide: Label
var _guide_panel: VBoxContainer
var _title_view: LexifoldSpatialView
var _difficulty_picker: OptionButton
var _standard_error: Label
var _continue_stage_button: Button
var _restart_result_button: Button
var _abandon_button: Button
var _seed: int = 0
var _fixture: int = -1


func _ready() -> void:
	if OS.has_feature("mobile") or mobile_short_edge_override > 0.0:
		input_device = "touch"
	_score_config = JSON.parse_string(FileAccess.get_file_as_string("res://data/score_feedback.json"))
	theme = _make_theme()
	_audio = PresentationAudio.new()
	add_child(_audio)
	_audio.configure(settings_path)
	var settings := ConfigFile.new()
	if settings.load(settings_path) == OK:
		_guidance_status = settings.get_value("onboarding", "status", "pending")
		_show_values = settings.get_value("board", "show_tile_values", true)
		var saved: Variant = settings.get_value("board", "visibility", LexifoldSpatialView.Visibility.SHOW_ALL)
		if saved is int and saved >= 0 and saved < LexifoldSpatialView.Visibility.size():
			_visibility_mode = saved
	_rules = LexifoldRulesContent.load_bundled()
	if _rules != null:
		for id in ["classic", "standard", "extended", "infinite"]:
			var format := _rules.formatted(id)
			if format != null:
				_formats[id] = format
		var legacy := _rules.formatted("infinite", "ascension-v1")
		if legacy != null:
			_formats["ascension-v1"] = legacy
	_lexicon = LexifoldLexicon.load_bundled()
	if not OS.has_feature("closed_alpha"):
		_fixtures = LexifoldBoardFixtures.load_specs()
	var backdrop := ColorRect.new()
	backdrop.color = BACK
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	child_entered_tree.connect(_attach_dialog_controller)
	_build_menu()
	_build_game()
	_build_dialogs()
	_build_direction_wheel()
	for action in ["ui_accept", "ui_cancel"]:
		var binding := InputEventJoypadButton.new()
		binding.device = -1
		binding.button_index = JOY_BUTTON_A if action == "ui_accept" else JOY_BUTTON_B
		if not InputMap.action_has_event(action, binding):
			InputMap.action_add_event(action, binding)
	Input.joy_connection_changed.connect(_joy_connection_changed)
	_display_preferences.configure(get_window(), settings_path)
	get_window().size_changed.connect(_layout_for_window)
	_layout_for_window()
	_layout_for_window.call_deferred()
	_game_page.hide()
	_menu_page.show()


func start_practice(seed_value: int, fixture: int = -1, persist := false) -> void:
	_finish_scoring(false)
	if _rules == null or _lexicon == null:
		return
	_rules = _formats.get("classic", _rules)
	_seed = seed_value
	_fixture = fixture
	var run: LexifoldRunController
	if fixture >= 0 and fixture < _fixtures.size():
		run = LexifoldBoardFixtures.start(_fixtures[fixture], seed_value, _rules, _lexicon)
	else:
		run = LexifoldRunController.start(seed_value, _rules, _lexicon, LexifoldRunState.Mode.PRACTICE)
	_practice_persistent = persist and fixture < 0
	if _practice_persistent and not _initialize_checkpoint(run, practice_checkpoint_path):
		_show_checkpoint_failure()
		return
	_begin_session(run)


func _initialize_checkpoint(run: LexifoldRunController, path: String) -> bool:
	if not run.set_autosave(path, true):
		return false
	# Do not let a previous run become the recovery candidate of a new run.
	if FileAccess.file_exists(path + ".backup"):
		run.write_checkpoint(path + ".backup")
	return true


func _resume_practice() -> void:
	var content: LexifoldRulesContent = _formats.get("classic", _rules)
	for path in [practice_checkpoint_path, practice_checkpoint_path + ".backup"]:
		var run := LexifoldRunController.read_checkpoint(path, content, _lexicon)
		if run != null and run.read_state().mode == LexifoldRunState.Mode.PRACTICE:
			_seed = run.read_state().seed
			_fixture = -1
			_practice_persistent = true
			run.set_autosave(practice_checkpoint_path, false)
			_begin_session(run)
			return
	_standard_error.text = "No compatible Practice checkpoint was found."
	_standard_error.show()


func start_standard(seed_value: int, difficulty: LexifoldRunState.Difficulty,
		replay_policy := false, format := "", xp_enabled := false) -> void:
	if _rules == null or _lexicon == null:
		return
	var content: LexifoldRulesContent = _formats.get(format, _rules) if not format.is_empty() else _rules
	var run := LexifoldRunController.start(seed_value, content, _lexicon,
		LexifoldRunState.Mode.STANDARD, difficulty, session.state.roguelike if replay_policy else enable_roguelike,
		session.state.solver_rules if replay_policy else true,
		not session.state.economy.is_empty() if replay_policy else xp_enabled,
		Economy.revised(session.state.economy) if replay_policy else xp_enabled,
		Crypto.new().generate_random_bytes(16).hex_encode() if xp_enabled or replay_policy else "")
	if not _initialize_checkpoint(run, standard_checkpoint_path):
		_show_checkpoint_failure()
		return
	_seed = seed_value
	_fixture = -1
	_begin_session(run)


func _read_standard_checkpoint() -> LexifoldRunController:
	if _rules == null or _lexicon == null:
		return null
	for path in [standard_checkpoint_path, standard_checkpoint_path + ".backup"]:
		if not FileAccess.file_exists(path):
			continue
		for content in _formats.values():
			var run := LexifoldRunController.read_checkpoint(path, content, _lexicon)
			if run != null:
				var state := run.read_state()
				if state.mode == LexifoldRunState.Mode.STANDARD and state.difficulty >= 0:
					return run
	return null


func _has_resumable_standard() -> bool:
	var run := _read_standard_checkpoint()
	return run != null and run.read_state().phase in [
		LexifoldRunState.Phase.PLAYING, LexifoldRunState.Phase.STAGE_RESULT,
		LexifoldRunState.Phase.REWARD]


func _resume_standard() -> void:
	var run := _read_standard_checkpoint()
	if run == null:
		_standard_error.text = "No compatible Standard checkpoint was found."
		_standard_error.show()
		return
	_seed = run.read_state().seed
	_fixture = -1
	run.set_autosave(standard_checkpoint_path, false)
	_begin_session(run)


func _menu_from_game() -> void:
	if _progress_overlay.visible:
		return
	_game_page.hide()
	if _title_view != null:
		_title_view.show()
	_resume_standard_button.disabled = not _has_resumable_standard()
	_update_practice_resume()
	_standard_error.hide()
	_menu_page.show()
	_show_new_run(false)


func _show_checkpoint_failure() -> void:
	var message := "Could not save the run. Check storage and try again."
	if _game_page.visible:
		_notice = message
		_refresh()
	else:
		_standard_error.text = message
		_standard_error.show()


func _restart_session() -> void:
	if _progress_overlay.visible:
		return
	if session.state.mode == LexifoldRunState.Mode.STANDARD:
		start_standard(_seed, session.state.difficulty, true)
	else:
		start_practice(_seed, _fixture, _practice_persistent)


func _begin_session(run: LexifoldRunController) -> void:
	_finish_scoring(false)
	_solver.cancel()
	_availability_revision = -1
	_availability.clear()
	_hint_visible = false
	_hint_pending = false
	_hint_notice = ""
	if session != null:
		session.updated.disconnect(_refresh)
	_notice = ""
	_animate_from = -1
	_close_direction(false)
	_focus_zone = 0
	_pad_slot = 0
	view.overview = false
	view.angled = false
	_previous_board_size = -1
	_progress_revision = -1
	_terminal_seen = false
	_exchange_page = false
	_selected_reward.clear()
	_reward_target_id = 0
	_reward_deck_scroll = 0
	_board_tools_drawer.hide()
	_turn_started = -1
	_active_turn_ms = 0
	_timed_turn = -1
	_progress_overlay.hide()
	_finder_snapshot = null
	_finder_letter = ""
	_finder_index = -1
	_finder_panel.hide()
	view.set_finder_letter("")
	minimap.set_finder_letter("")
	_rotation_caption = ""
	minimap.allow_anchor_pick = false
	_map_pick.set_pressed_no_signal(false)
	view.reduced_motion = _reduced_motion
	view.show_values = _show_values
	_rules = run.content()
	session = LexifoldPlaySession.new(run, _rules)
	if session.state.mode == LexifoldRunState.Mode.STANDARD and session.state.board.size() == 0:
		session.focus_cell(Vector3i.ZERO)
	session.updated.connect(_refresh)
	_menu_page.hide()
	if _title_view != null:
		_title_view.hide()
	_game_page.show()
	_refresh()
	view.grab_focus()


func _build_menu() -> void:
	if _rules != null and _lexicon != null and DisplayServer.get_name() != "headless":
		var title_board := {"words": [["CAT", 0, [-1, 0, 0]], ["BAT", 2, [0, 0, -1]],
			["MAP", 1, [0, -1, 0]], ["TOP", 1, [1, 0, 0]], ["CUP", 2, [-1, 0, 0]]]}
		var title_run := LexifoldBoardFixtures.start(title_board, 1, _rules, _lexicon)
		_title_view = LexifoldSpatialView.new()
		_title_view.minimap = true
		_title_view.overview = true
		_title_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_title_view.modulate = Color(0.63, 0.75, 0.92, 0.8)
		add_child(_title_view)
		_title_view.focus_mode = Control.FOCUS_NONE
		_title_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_title_view.present(LexifoldPlaySession.new(title_run, _rules))
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_menu_page = center
	if _title_view != null:
		center.anchor_right = 0.48
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 478
	center.add_child(panel)
	var box := _inside(panel, 28)
	var wordmark := Label.new()
	wordmark.text = "L E X I F O L D"
	wordmark.accessibility_name = "Lexifold"
	wordmark.add_theme_font_size_override("font_size", 48)
	wordmark.add_theme_color_override("font_color", MINT)
	var branding := HBoxContainer.new()
	box.add_child(branding)
	var icon := TextureRect.new()
	icon.texture = load("res://assets/branding/lexifold.svg")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(64, 64)
	branding.add_child(icon)
	branding.add_child(wordmark)
	_text(box, "Build words across three planes.", 18, DIM)
	_text(box, LexifoldPlaytestReport.build_info().version, 14, DIM)
	var help_row := HBoxContainer.new()
	box.add_child(help_row)
	_button(help_row, "How to play", _show_quick_start)
	_button(help_row, "Settings", func() -> void: _settings_dialog.popup_centered())
	_button(help_row, "Records", _show_records)
	_button(help_row, "Credits", func() -> void: _credits_dialog.popup_centered())
	_gap(box, 10)
	_main_menu_panel = panel
	_menu_new_run_button = _button(box, "New Run", func() -> void: _show_new_run(true))
	_new_run_panel = PanelContainer.new()
	_new_run_panel.custom_minimum_size.x = 478
	center.add_child(_new_run_panel)
	_run_options = _inside(_new_run_panel, 28)
	_text(_run_options, "New Run", 32, INK)
	_new_run_panel.hide()
	var standard_options := HBoxContainer.new()
	_run_options.add_child(standard_options)
	_difficulty_picker = OptionButton.new()
	for difficulty in ["Easy", "Normal", "Hard"]:
		_difficulty_picker.add_item(difficulty)
	_difficulty_picker.select(LexifoldRunState.Difficulty.NORMAL)
	standard_options.add_child(_difficulty_picker)
	_standard_seed = LineEdit.new()
	_standard_seed.placeholder_text = "Optional integer seed"
	_standard_seed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	standard_options.add_child(_standard_seed)
	_format_picker = OptionButton.new()
	for format_id in ["standard", "extended", "classic", "infinite"]:
		if _formats.has(format_id):
			var label := "Infinite"
			if format_id != "infinite":
				label = {"standard": "Standard · %d stages", "extended": "Extended · %d stages (experimental)",
					"classic": "Classic · %d stages (M3.3 rules)"}[format_id] % _formats[format_id].stages.size()
			_format_picker.add_item(label)
			_format_picker.set_item_metadata(_format_picker.item_count - 1, format_id)
			if format_id == "infinite":
				_format_picker.select(_format_picker.item_count - 1)
	_run_options.add_child(_format_picker)
	_difficulty_note = _text(_run_options, "", 14, DIM)
	_difficulty_picker.item_selected.connect(_describe_difficulty)
	_describe_difficulty(_difficulty_picker.selected)
	_standard_error = _text(_run_options, "", 15, GOLD)
	_standard_error.hide()
	var actions := HBoxContainer.new()
	_run_options.add_child(actions)
	_button(actions, "Back", func() -> void: _show_new_run(false))
	var standard := _button(actions, "Start", _start_standard_from_menu)
	standard.disabled = _rules == null or _lexicon == null
	_resume_standard_button = _button(box, "Continue Run", _resume_standard)
	_resume_standard_button.disabled = not _has_resumable_standard()
	var start := _button(box, "Start practice", _start_from_menu)
	_resume_practice_button = _button(box, "Resume Practice", _resume_practice)
	_update_practice_resume()
	start.add_theme_stylebox_override("normal", _style(Color("#175361"), Color("#51d9e8"), 8))
	if _rules == null or _lexicon == null:
		start.disabled = true
		_text(box, "The rules or offline dictionary could not be loaded.", 15, GOLD)
	var motion_config := ConfigFile.new()
	motion_config.load(settings_path)
	_reduced_motion = bool(motion_config.get_value("display", "reduced_motion", false))
	if not OS.has_feature("mobile"):
		_button(box, "Quit", func() -> void: get_tree().quit())
	if OS.has_feature("closed_alpha"):
		if not start.disabled:
			start.grab_focus()
		return
	var dev := CheckBox.new()
	dev.text = "Developer diagnostics"
	dev.custom_minimum_size.y = 44
	box.add_child(dev)
	var developer_box := VBoxContainer.new()
	developer_box.hide()
	box.add_child(developer_box)
	dev.toggled.connect(func(value: bool) -> void:
		_developer = value
		developer_box.visible = value)
	_seed_field = LineEdit.new()
	_seed_field.placeholder_text = "Integer seed (empty for random)"
	developer_box.add_child(_seed_field)
	_mode_picker = OptionButton.new()
	_mode_picker.add_item("Empty board")
	for spec in _fixtures:
		_mode_picker.add_item(spec.label)
	developer_box.add_child(_mode_picker)
	_button(developer_box, "Use CAT / BAT / MAP seed", func() -> void:
		_seed_field.text = "71089728"
		_mode_picker.select(0))
	if not start.disabled:
		start.grab_focus()


func _describe_difficulty(index: int) -> void:
	_difficulty_note.text = ["Strong draw assistance", "Moderate draw assistance", "Unassisted draws"][index]
	_difficulty_note.tooltip_text = "Assistance fades across stages. Score targets are shared."


func _build_game() -> void:
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	_game_page = margin
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 10)
	margin.add_child(page)
	var header := HBoxContainer.new()
	page.add_child(header)
	_text(header, "Lexifold", 27, INK)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var stage_display := VBoxContainer.new()
	stage_display.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	stage_display.alignment = BoxContainer.ALIGNMENT_CENTER
	_urgency_frame = PanelContainer.new()
	_urgency_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_urgency_style = _style(Color.TRANSPARENT, Color.TRANSPARENT, 8)
	_urgency_style.set_border_width_all(2)
	_urgency_frame.add_theme_stylebox_override("panel", _urgency_style)
	header.add_child(_urgency_frame)
	_urgency_frame.add_child(stage_display)
	_hud = _text(stage_display, "", 17, DIM)
	_stage_meter = Control.new()
	_stage_meter.custom_minimum_size = Vector2(175, 13)
	_stage_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_display.add_child(_stage_meter)
	_stage_projected = _make_stage_bar(Color("#b87e42"), Color("#183337"))
	_stage_confirmed = _make_stage_bar(MINT, Color.TRANSPARENT)
	var mastery_line := HBoxContainer.new()
	stage_display.add_child(mastery_line)
	_crown_icon = Control.new()
	_crown_icon.custom_minimum_size = Vector2(28, 19)
	_crown_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crown_icon.draw.connect(_draw_crown)
	mastery_line.add_child(_crown_icon)
	_crown_icon.hide()
	_stage_event = _text(mastery_line, "", 13, GOLD)
	_stage_event.hide()
	var score_badge := PanelContainer.new()
	score_badge.custom_minimum_size.x = 150
	score_badge.add_theme_stylebox_override("panel", _style(Color("#162b3a"), Color("#427384"), 9))
	header.add_child(score_badge)
	var score_stack := _inside(score_badge, 5)
	var score_caption := _text(score_stack, "RUN SCORE", 12, MINT)
	score_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_total = _text(score_stack, "", 38, INK)
	_score_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	set_process(true)
	_score_flight = _text(header, "", 21, MINT)
	header.remove_child(_score_flight)
	add_child(_score_flight)
	_score_flight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_score_flight.z_index = 3
	_score_flight.hide()
	var powers := VBoxContainer.new()
	powers.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(powers)
	_insight_label = _text(powers, "", 19, MINT)
	_powers_button = _button(powers, "Powers", _show_powers)
	powers.hide()
	_controller_glyph(_button(header, "Pause", func() -> void: dispatch(Action.PAUSE), "Pause (Esc / Menu)"), "Menu")

	_boon_strip = HFlowContainer.new()
	_boon_scroll = ScrollContainer.new()
	_boon_scroll.custom_minimum_size.y = 44
	_boon_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(_boon_scroll)
	_boon_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boon_scroll.add_child(_boon_strip)
	_boon_scroll.hide()
	var body := HBoxContainer.new()
	_body = body
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	page.add_child(body)

	var play := VBoxContainer.new()
	play.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(play)
	var tools := HBoxContainer.new()
	_view_tool_bar = tools
	_plane_heading = _text(tools, "", 16, INK)
	_plane_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slice_previous = _button(tools, "‹", func() -> void: _slice_step(-1), "Previous slice ([)")
	_controller_glyph(_slice_previous, "LB")
	_slice_next = _button(tools, "›", func() -> void: _slice_step(1), "Next slice (])")
	_controller_glyph(_slice_next, "RB")
	_axis_button = _button(tools, "Direction", _direction_control)
	_controller_glyph(_axis_button, "D-pad")
	view = LexifoldSpatialView.new()
	view.custom_minimum_size = Vector2(310, 235)
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	play.add_child(view)
	_turns_panel = TurnsPanel.new()
	view.add_child(_turns_panel)
	_turns_panel.hide()
	view.add_child(tools)
	tools.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	tools.offset_left = 84
	tools.offset_top = 8
	tools.offset_right = -8
	tools.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for preset in 4:
		var control := LexifoldCameraButton.new()
		control.preset = preset
		control.tooltip_text = ["Face-on construction", "Angled orthographic", "Isometric inspection", "Fit board"][preset]
		control.accessibility_name = control.tooltip_text
		control.custom_minimum_size = Vector2(44, 44)
		tools.add_child(control)
		control.pressed.connect(func() -> void:
			if _can_camera():
				_finish_scoring()
				if preset == 3:
					view.recenter()
				else:
					view.select_preset(preset)
				view.grab_focus()
				_refresh())
		_preset_buttons.append(control)
	view.cell_chosen.connect(func(cell: Vector3i) -> void: dispatch(Action.SELECT_CELL, cell))
	view.tile_dropped.connect(func(tile: Dictionary, cell: Vector3i) -> void: dispatch(Action.PLACE, {"tile": tile, "cell": cell}))
	view.transition_finished.connect(_refresh)
	view.camera_changed.connect(_refresh)
	var aids := HBoxContainer.new()
	_view_display_bar = aids
	view.add_child(aids)
	aids.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	aids.offset_left = 10
	aids.offset_right = -8
	aids.offset_bottom = -5
	aids.offset_top = -49
	aids.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pointer_line = _text(aids, "", 14, DIM)
	_pointer_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var segments := HBoxContainer.new()
	segments.add_theme_constant_override("separation", 1)
	aids.add_child(segments)
	var visibility_group := ButtonGroup.new()
	var names := ["Active only", "Ghost others", "Show all"]
	var tips := ["Hide cubes outside the slice.", "Fade cubes outside the slice.",
		"Show the whole board at full opacity."]
	for mode in names.size():
		var segment := _button(segments, names[mode], func() -> void: set_visibility(mode), tips[mode] + " F4 focuses visibility.")
		segment.accessibility_name = names[mode]
		segment.toggle_mode = true
		segment.button_group = visibility_group
		segment.add_theme_font_size_override("font_size", 14)
		_visibility_buttons.append(segment)
	set_visibility(_visibility_mode, false)

	_values_control = _value_checkbox(aids)
	var sidebar := VBoxContainer.new()
	_sidebar = sidebar
	sidebar.custom_minimum_size.x = 319
	sidebar.add_theme_constant_override("separation", 8)
	body.add_child(sidebar)
	_build_letter_finder()
	_build_progress_overlay()
	_build_minimap(sidebar)
	_build_hint_panel(sidebar)
	_score_panel = PanelContainer.new()
	_score_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebar.add_child(_score_panel)
	var score := _inside(_score_panel, 15)
	_preview_actions = score
	_build_guidance()
	_preview_title = _text(score, "Placement", 19, INK)
	_status = _text(score, "", 16, MINT)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_score_accent = Control.new()
	_score_accent.custom_minimum_size.y = 20
	_score_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_score_accent.draw.connect(_draw_score_accent)
	score.add_child(_score_accent)
	_score_accent.hide()
	_preview = RichTextLabel.new()
	_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview.add_theme_color_override("default_color", INK)
	_preview.add_theme_font_size_override("normal_font_size", 16)
	_preview.selection_enabled = true
	_preview.scroll_active = true
	_details_button = _button(score, "Show details", _toggle_details)
	_details_button.hide()
	score.add_child(_preview)
	_result_actions = HBoxContainer.new()
	score.add_child(_result_actions)
	_continue_stage_button = _button(_result_actions, "Continue", _continue_standard_stage)
	_restart_result_button = _button(_result_actions, "Restart", _restart_session)
	_new_run_button = _button(_result_actions, "New run", func() -> void:
		_standard_seed.clear()
		_menu_from_game())
	_button(_result_actions, "Main menu", _menu_from_game)
	_button(score, "Playtest report", _show_playtest_report).hide()
	_report_result_button = score.get_child(-1)
	_show_summary_button = _button(_result_actions, "Run Summary", func() -> void: _show_terminal(session.state))
	_show_summary_button.hide()
	_result_actions.hide()
	_details_space = Control.new()
	_details_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	score.add_child(_details_space)
	_details_space.hide()
	_hint_details.reparent(score)
	confirm_button = _button(score, "Confirm", _confirm, "Confirm placement (Enter or Y)")
	_controller_glyph(confirm_button, "Y")
	confirm_button.add_theme_stylebox_override("normal", _style(Color("#175361"), Color("#51d9e8"), 8))
	var rack_panel := LexifoldRackDropZone.new()
	_rack_panel = rack_panel
	rack_panel.tile_returned.connect(func(cell: Vector3i, id: int) -> void: dispatch(Action.RETURN_TILE, {"cell": cell, "id": id}))
	rack_panel.tile_reordered.connect(_drop_reorder)
	play.add_child(rack_panel)
	var rack_body := _inside(rack_panel, 10)
	var rack_head := HFlowContainer.new()
	rack_body.add_child(rack_head)
	_rack_title = _text(rack_head, "Rack", 17, INK)
	_rack_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(rack_head, "Shuffle", _shuffle, "Shuffle available rack tiles (Ctrl+S)")
	_button(rack_head, "Sort", func() -> void:
		if _can_edit():
			session.sort_rack())
	_pass_button = _button(rack_head, "Pass", _request_pass, "Pass (Ctrl+P)")
	_exchange_button = _button(rack_head, "Exchange", _exchange, "Exchange rack tiles once this stage (Ctrl+X)")
	_nudge_left = _button(rack_head, "Move ‹", func() -> void: _reorder(-1))
	_nudge_right = _button(rack_head, "Move ›", func() -> void: _reorder(1))
	_undo_button = _button(rack_head, "Undo", _undo, "Undo draft edit (Backspace)")
	_controller_glyph(_undo_button, "X")
	_clear_button = _button(rack_head, "Clear", _clear, "Clear draft (Ctrl+C)")
	var rack := HFlowContainer.new()
	rack.alignment = FlowContainer.ALIGNMENT_CENTER
	rack.add_theme_constant_override("separation", 6)
	var rack_row := HBoxContainer.new()
	rack_row.add_theme_constant_override("separation", 8)
	rack_body.add_child(rack_row)
	rack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rack_row.add_child(rack)
	_touch_status = _text(rack_body, "", 14, INK)
	_touch_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_touch_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_touch_status.hide()
	_touch_dock = HBoxContainer.new()
	_touch_dock.add_theme_constant_override("separation", 6)
	_touch_dock.hide()
	rack_row.add_child(_touch_dock)
	_board_tools_button = _button(_touch_dock, "Board tools", _toggle_board_tools, "Minimap, letter finder and move breakdown")
	_controller_glyph(_board_tools_button, "View")
	_board_tools_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(_touch_dock, "Cancel draft", _clear).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_board_tools_drawer = PanelContainer.new()
	_board_tools_drawer.add_theme_stylebox_override("panel", _style(Color("#162b3a"), Color("#427384"), 9))
	view.add_child(_board_tools_drawer)
	_board_tools_drawer.z_index = 6
	_board_tools_drawer.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_board_tools_drawer.offset_left = -360
	_board_tools_drawer.offset_top = 60
	_board_tools_drawer.offset_bottom = -54
	_board_tools_drawer.offset_right = -8
	var drawer_scroll := ScrollContainer.new()
	drawer_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_board_tools_drawer.add_child(drawer_scroll)
	_board_tools_content = VBoxContainer.new()
	_board_tools_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drawer_scroll.add_child(_board_tools_content)
	_button(_board_tools_content, "Close board tools", _toggle_board_tools)
	_board_tools_drawer.hide()
	for control in _touch_dock.get_children():
		control.custom_minimum_size.y = 56
	for slot in LexifoldRulesContent.MAX_RACK_CAPACITY if _rules != null else 0:
		var face := LexifoldLetterTileButton.new()
		rack.add_child(face)
		face.pressed.connect(func() -> void: dispatch(Action.SELECT_TILE, slot))
		face.tile_returned.connect(func(cell: Vector3i, id: int) -> void: dispatch(Action.RETURN_TILE, {"cell": cell, "id": id}))
		face.tile_reordered.connect(_drop_reorder)
		face.custom_minimum_size = Vector2(54, 57)
		face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		face.add_theme_font_size_override("font_size", 20)
		face.add_theme_color_override("font_color", Color("#1a282a"))
		face.add_theme_color_override("font_hover_color", Color("#1a282a"))
		face.add_theme_color_override("font_pressed_color", Color("#1a282a"))
		face.add_theme_color_override("font_focus_color", Color("#1a282a"))
		rack_buttons.append(face)


func _make_stage_bar(fill: Color, background: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("fill", _style(fill, Color.TRANSPARENT, 3))
	bar.add_theme_stylebox_override("background", _style(background, Color.TRANSPARENT, 3))
	_stage_meter.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return bar


func _build_hint_panel(parent: VBoxContainer) -> void:
	var controls := HBoxContainer.new()
	parent.add_child(controls)
	_move_status = _text(controls, "", 13, DIM)
	_move_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_move_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_toggle = _button(controls, "Reveal", _request_hint)
	_hint_toggle.custom_minimum_size.y = 34
	controls.hide()
	_hint_details = VBoxContainer.new()
	_hint_details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(_hint_details)
	_hint_text = _text(_hint_details, "", 14, INK)
	_hint_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var actions := HBoxContainer.new()
	_hint_details.add_child(actions)
	_hint_go = _button(actions, "Go to slice", _go_to_hint)
	_button(actions, "Dismiss", func() -> void:
		_hint_visible = false
		_refresh())
	_hint_details.hide()


func _update_boon_strip() -> void:
	if _shown_boons == session.state.boons and _shown_boon_levels == session.state.boon_levels:
		return
	_shown_boons = session.state.boons.duplicate()
	_shown_boon_levels = session.state.boon_levels.duplicate()
	for child in _boon_strip.get_children():
		_boon_strip.remove_child(child)
		child.queue_free()
	_boon_scroll.visible = not _phone_layout and not _shown_boons.is_empty()
	for id in _shown_boons:
		var level := session.state.boon_level(id)
		var description := _active_boon_description(id, level)
		var suffix := " · L%d" % level if _rules.boon_level_cap(id) > 1 else ""
		var button := _button(_boon_strip, _effect_icon(id) + " " + _effect_name(id) + suffix,
			func() -> void: _inspect_boon(id), description)
		button.custom_minimum_size.y = 32
		button.accessibility_name = "%s. %s" % [_effect_name(id), description]


func _flash_boons(result: LexifoldMoveEvaluation) -> void:
	if _reduced_motion:
		return
	for index in _shown_boons.size():
		var id := _shown_boons[index]
		var name := "Monogram" if id == "monogram" else _effect_name(id)
		var active := false
		for event in result.score_events:
			active = active or String(event.get("label", "")).begins_with(name) or event.get("source_deltas", {}).has(id)
		for event in result.resource_events:
			active = active or event.cause == id
		if active:
			var chip := _boon_strip.get_child(index) as Button
			chip.modulate = Color(1.5, 1.4, 0.8)
			chip.create_tween().tween_property(chip, "modulate", Color.WHITE, 0.5)


func _inspect_boon(id: String) -> void:
	if not _can_interact():
		return
	var dialog := AcceptDialog.new()
	dialog.title = _effect_name(id)
	dialog.dialog_text = _active_boon_description(id, session.state.boon_level(id))
	dialog.transient = true
	dialog.exclusive = true
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(500, 155))


func _effect_icon(id: String) -> String:
	return {
		"high_rise": "↑", "gravity_well": "◎", "crossroads": "✚", "vowel_harmony": "≋",
		"palindrome": "↔", "double_take": "↹", "providence": "✦", "deep_reserves": "▣",
		"lexicographer": "▰", "minimalist": "▪", "architect": "◇", "heavy_metal": "◆",
		"frontier": "↗", "compaction": "▦", "reserve_rack": "▤", "enchanter": "✧",
		"nexus_scholar": "✣", "steward": "−", "frugal": "◈", "revelation": "✦",
		"renewal": "↻", "transmutation": "⇄", "freedom": "⊹", "amplification": "×"
	}.get(id, "◇")


func _request_hint() -> void:
	if not _can_interact() or not session.state.solver_rules:
		return
	if _hint_pending:
		_hint_pending = false
		if _solver_purpose == "hint":
			_solver.cancel()
		_hint_notice = "Search cancelled"
		_hint_notice_revision = session.state.revision
	elif not session.draft.placements.is_empty():
		_hint_notice = "Confirm or clear your draft"
		_hint_notice_revision = session.state.revision
	elif session.run.hint_draft() != null:
		_hint_visible = true
	elif session.run.blessing_status("revelation").is_empty():
		_hint_pending = true
		_hint_requested_revision = session.state.revision
		_hint_notice = ""
		if _solver_purpose == "availability":
			_solver.cancel()
	_update_hint_ui()


func _tick_solver() -> void:
	if session == null:
		return
	if _suspended:
		_solver.take(-1)
		return
	var state := session.state
	var active := _game_page.visible and state.solver_rules and state.phase == LexifoldRunState.Phase.PLAYING
	if _hint_pending and _hint_requested_revision != state.revision:
		_hint_pending = false
		_hint_notice = "Position changed. No Insight spent."
		_hint_notice_revision = state.revision
		if _solver_purpose == "hint":
			_solver.cancel()
		_update_hint_ui()
	var result := _solver.take(state.revision)
	if not result.is_empty():
		if active and _solver_owner == session.run and result.status != LexifoldPlacementSolver.Status.INVALIDATED:
			if _solver_purpose == "hint" and _hint_pending:
				_hint_pending = false
				if result.status == LexifoldPlacementSolver.Status.FOUND and _can_interact() and \
						session.deliver_hint(result.moves[0].draft, result.revision):
					_hint_visible = true
					_audio.cue("revelation")
				elif result.status == LexifoldPlacementSolver.Status.EXHAUSTIVE_NONE:
					_hint_notice = "No legal placement found. No Insight spent."
					_hint_notice_revision = state.revision
				else:
					_hint_notice = "No hint delivered. No Insight spent."
					_hint_notice_revision = state.revision
			elif _solver_purpose == "availability" and result.status != LexifoldPlacementSolver.Status.CANCELLED:
				_availability = result
				_availability_revision = state.revision
		_solver_purpose = ""
		_update_hint_ui()
	if not active:
		if _solver.busy():
			_solver.cancel()
		_hint_pending = false
		return
	if _solver.busy():
		if _solver_owner != session.run or _search_revision != state.revision:
			_solver.cancel()
			_hint_pending = false
		return
	if _hint_pending or _availability_revision != state.revision:
		_solver_purpose = "hint" if _hint_pending else "availability"
		_solver_owner = session.run
		_search_revision = state.revision
		var mode := LexifoldPlacementSolver.Mode.USEFUL if _hint_pending else LexifoldPlacementSolver.Mode.ANY
		if not _solver.start(session.run.read_state(), _rules, _lexicon, mode, 75000, 8):
			_hint_pending = false
			_availability_revision = state.revision


func _active_hint() -> LexifoldPlacementDraft:
	if not _hint_visible or session == null or not session.draft.placements.is_empty():
		return null
	var hint := session.run.hint_draft()
	return hint if hint != null and session.run.preview(hint).valid() else null


func _update_hint_ui() -> void:
	if session == null:
		return
	var active := session.state.solver_rules and session.state.phase == LexifoldRunState.Phase.PLAYING
	_move_status.get_parent().visible = active
	var hint := session.run.hint_draft() if active else null
	var clean := session.draft.placements.is_empty()
	_hint_toggle.disabled = not clean or (not _hint_pending and hint == null and
		not session.run.blessing_status("revelation").is_empty())
	_hint_toggle.text = "Cancel search" if _hint_pending else ("Show hint" if hint != null else
		"Reveal · %d" % session.run.blessing_cost("revelation"))
	if _hint_pending:
		_move_status.text = "Searching for Revelation…"
	elif not _hint_notice.is_empty() and _hint_notice_revision == session.state.revision:
		_move_status.text = _hint_notice
	elif _availability_revision != session.state.revision:
		_move_status.text = "Checking placements…"
	else:
		match _availability.get("status"):
			LexifoldPlacementSolver.Status.FOUND: _move_status.text = "Legal placement exists"
			LexifoldPlacementSolver.Status.EXHAUSTIVE_NONE: _move_status.text = "No legal placement with this rack and plane. Exchange, use a Blessing, or pass."
			_: _move_status.text = "Placement search incomplete"
	var shown := _active_hint() != null
	_hint_details.visible = shown
	_preview.visible = not shown and not _details_space.visible
	_status.visible = not shown
	confirm_button.visible = session.state.phase == LexifoldRunState.Phase.PLAYING
	if shown:
		confirm_button.disabled = not _can_interact()
		confirm_button.text = "Adopt Word"
		confirm_button.tooltip_text = "Adopt as an editable draft (Enter or Y)"
	else:
		confirm_button.disabled = not _can_edit() or not session.preview.valid() or not session.word_error.is_empty()
		confirm_button.text = "Confirm word   +%s" % Score.format(session.preview.total) if not confirm_button.disabled else "Confirm word"
		confirm_button.tooltip_text = "Confirm placement (Enter or Y)"
		_touch_status.text = _status.text
	_details_button.visible = not shown and _compact_layout and session.state.phase == LexifoldRunState.Phase.PLAYING
	view.show_hint(hint if shown else null)
	if shown:
		var evaluated := session.run.preview(hint)
		var reused := PackedStringArray()
		var rack := PackedStringArray()
		for cell in evaluated.primary.cells():
			var existing := session.state.board.tile_at(cell)
			if existing != null:
				reused.append(existing.letter)
		for placement in hint.placements:
			var tile := session.state.rack.tile_by_id(placement.tile_id)
			rack.append(tile.letter if not tile.is_blank else "blank→" + placement.blank_letter)
		_hint_text.text = "REVELATION · %s · +%s\nSlice %d · %s%s · reuse %s · rack %s" % [
			evaluated.primary.spelling, Score.format(evaluated.total), hint.slice, "+" if hint.reading_sign > 0 else "−",
			_axis(hint.axis), ", ".join(reused) if not reused.is_empty() else "none", ", ".join(rack)]
		_hint_go.visible = hint.slice != session.draft.slice
		_touch_status.text = "Revelation · %s · +%s" % [evaluated.primary.spelling, Score.format(evaluated.total)]


func _go_to_hint() -> void:
	var hint := session.run.hint_draft()
	if hint != null and _can_interact() and session.draft.placements.is_empty():
		var anchors := session.state.board.anchors(session.plane(), hint.slice)
		if not anchors.is_empty():
			session.select_anchor(anchors[0])


func _adopt_hint() -> void:
	if _can_interact() and session.adopt_hint(_active_hint()):
		_hint_visible = false
		_refresh()
		_focus_board()


func _exit_tree() -> void:
	_checkpoint_clock()
	_solver.close()


func _build_progress_overlay() -> void:
	_progress_overlay = PanelContainer.new()
	_progress_overlay.z_index = 10
	add_child(_progress_overlay)
	_progress_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_progress_overlay.add_theme_stylebox_override("panel", _style(Color(0.04, 0.10, 0.12, 0.82), Color.TRANSPARENT, 0))
	var center := CenterContainer.new()
	_progress_overlay.add_child(center)
	var card := PanelContainer.new()
	_progress_card = card
	card.custom_minimum_size.x = 475
	card.add_theme_stylebox_override("panel", _style(Color("#203a42"), MINT, 12))
	center.add_child(card)
	var scroll := ScrollContainer.new()
	_progress_scroll = scroll
	scroll.custom_minimum_size = Vector2(795, 525)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	card.add_child(scroll)
	var paper := PanelContainer.new()
	paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(paper)
	_progress_box = _inside(paper, 22)
	_progress_overlay.hide()


func _record_result(state: LexifoldRunState, stats: Dictionary) -> bool:
	var id := String(state.economy.get("run_id", ""))
	if id.is_empty() or _developer or state.phase not in [LexifoldRunState.Phase.WON, LexifoldRunState.Phase.LOST, LexifoldRunState.Phase.RETIRED]:
		return false
	return _records.append({"id": id, "score": state.total_score,
		"format": _rules.run_format, "outcome": LexifoldRunState.Phase.keys()[state.phase],
		"category": "%s · %s · XP v%d" % [["Easy", "Normal", "Hard"][state.difficulty],
			"Infinite · " + _rules.progression_id if _rules.is_infinite() and _rules.progression_id != "ascension-v1" else _rules.run_format.capitalize(),
			state.economy.get("revision", 1)],
		"won": state.phase == LexifoldRunState.Phase.WON, "stage": state.stage_index + 1,
		"cleared": stats.crowns.size(), "completed": stats.crowns.size(), "crowns": stats.crowns,
		"seed": str(state.seed), "ruleset": _rules.stage_hash, "multiplier": stats.get("largest_factor", 0), "duration": int(stats.ms) if stats.timed else -1,
		"longest": stats.longest, "longest_letters": stats.longest.length(), "best": stats.best,
		"junctions": stats.junctions, "nexuses": stats.nexuses,
		"boons": state.boons, "boon_levels": state.boon_levels,
		"xp_earned": state.economy.earned, "xp_spent": state.economy.spent,
		"date": Time.get_datetime_string_from_system(true), "build": LexifoldPlaytestReport.build_info().version})


func _show_records() -> void:
	if _records_dialog == null:
		_records_dialog = AcceptDialog.new()
		_records_dialog.title = "Records"
		add_child(_records_dialog)
		_records_body = VBoxContainer.new()
		_records_body.custom_minimum_size = Vector2(560, 380)
		_records_dialog.add_child(_records_body)
	for child in _records_body.get_children():
		_records_body.remove_child(child)
		child.queue_free()
	var data := _records.load_state()
	if data.is_empty():
		_text(_records_body, "Records could not be read. Your file was preserved.", 16, GOLD)
	else:
		var rows: Array = data.runs
		if rows.is_empty():
			_text(_records_body, "Finish a Standard run to see it here.", 16, DIM)
		else:
			rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				return a.category < b.category if a.category != b.category else LexifoldLocalRecords.ranks_before(a, b))
			var filters := OptionButton.new()
			var categories: Array[String] = []
			for row in rows:
				if row.category not in categories:
					categories.append(row.category)
			categories.sort()
			for category in categories:
				filters.add_item(category)
			_records_body.add_child(filters)
			var ranking := RichTextLabel.new()
			ranking.custom_minimum_size.y = 285
			_records_body.add_child(ranking)
			var fill := func(index: int) -> void:
				var matched := rows.filter(func(row: Dictionary) -> bool: return row.category == categories[index])
				ranking.clear()
				ranking.add_text("Personal best %s\n\n" % (("Stage %d cleared" % matched[0].get("cleared", 0)) if matched[0].get("format") == "infinite" else Score.format(matched[0].score)))
				for row in matched.slice(0, 10):
					ranking.add_text("%s points  ·  %s  ·  Stage %d  ·  %s  ·  %s\n" % [
						Score.format(row.score), String(row.get("outcome", "WON" if row.get("won", false) else "LOST")).capitalize(), row.get("stage", 0),
						RunStatistics.duration(row.get("duration", -1)), String(row.get("date", "")).left(10)])
			filters.item_selected.connect(fill)
			fill.call(0)
			_button(_records_body, "Clear local records…", func() -> void:
				_records_dialog.hide()
				_ask("Clear run records?", "Ranked local results will be erased.", func() -> void:
					_records.clear()
					_show_records()))
	_records_dialog.popup_centered()


func _show_terminal(state: LexifoldRunState) -> void:
	for child in _progress_box.get_children():
		_progress_box.remove_child(child)
		child.queue_free()
	_progress_overlay.show()
	var title: String = {LexifoldRunState.Phase.WON: "VICTORY", LexifoldRunState.Phase.LOST: "DEFEAT",
		LexifoldRunState.Phase.RETIRED: "RETIRED"}.get(state.phase, "RUN ENDED")
	var stats := RunStatistics.build(state)
	var descriptor := "%s · %s" % [["Easy", "Normal", "Hard"][state.difficulty], _rules.run_format.capitalize()]
	var crowns := _recent_crowns(stats.crowns)
	var details := RunStatistics.detail(stats)
	_text(_progress_box, title, 40, GOLD if state.phase == LexifoldRunState.Phase.WON else INK)
	if _record_result(state, stats):
		_text(_progress_box, "✦ New Personal Best", 22, GOLD)
	var reason := "All stages cleared." if state.phase == LexifoldRunState.Phase.WON else (
		"Stage %d ended below its target." % (state.stage_index + 1) if state.phase == LexifoldRunState.Phase.LOST else "You ended this run.")
	_text(_progress_box, reason, 16, DIM)
	_text(_progress_box, "%s · %s points" % [descriptor, Score.format(state.total_score)], 22, INK)
	_text(_progress_box, "%s stages cleared · %s" % [_stage_position(stats.crowns.size()), crowns], 15, DIM)
	_text(_progress_box, details, 16, INK)
	if not state.economy.is_empty():
		_text(_progress_box, "%s XP earned · %s spent" % [Score.format(state.economy.earned), Score.format(state.economy.spent)], 15, MINT)
	_text(_progress_box, "%d Blessings used · %d shop purchases" % [stats.blessings, stats.purchases], 14, DIM)
	if not stats.monogram.is_empty():
		var units := 0
		var gain := 0
		for level in stats.monogram:
			units += stats.monogram[level].tiles
			gain += stats.monogram[level].points
		_text(_progress_box, "Monogram · %d matching cubes · +%d points" % [units, gain], 14, MINT)
	_text(_progress_box, "Fastest %s · Best placement %s" % [RunStatistics.duration(stats.fastest), Score.format(stats.best)], 14, DIM)
	if not state.boons.is_empty():
		var owned := PackedStringArray()
		for id in state.boons:
			owned.append("%s Lv%d" % [_effect_name(id), state.boon_level(id)])
		var build_line := _text(_progress_box, ", ".join(owned), 14, DIM)
		build_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		build_line.custom_minimum_size.x = 410
	var status := _text(_progress_box, "", 13, DIM)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var summary := _share_lines(state, title, descriptor, stats)
	_button(_progress_box, "Save Share Image", func() -> void: _save_share_image(summary, status)).grab_focus()
	_button(_progress_box, "Export Playtest Report", _show_playtest_report)
	_button(_progress_box, "Inspect Final Board", _progress_overlay.hide)
	_button(_progress_box, "Replay Seed", func() -> void: _progress_overlay.hide(); _restart_session())
	_button(_progress_box, "New Run", func() -> void: _progress_overlay.hide(); _menu_from_game(); _show_new_run(true))
	_button(_progress_box, "Main Menu", func() -> void: _progress_overlay.hide(); _menu_from_game())


func _stage_position(number: int) -> String:
	return str(number) if _rules.is_infinite() else "%d/%d" % [number, session.run.stage_count()]


func _recent_crowns(crowns: Array) -> String:
	if crowns.is_empty():
		return "No crowns earned"
	var recent := ", ".join(crowns.slice(maxi(0, crowns.size() - 8)))
	return "Recent crowns · " + recent if crowns.size() > 8 else recent


func _share_lines(state: LexifoldRunState, title: String, descriptor: String, stats: Dictionary) -> Array:
	var crowns := _recent_crowns(stats.crowns)
	var owned := PackedStringArray()
	for id: String in state.boons.slice(0, 6):
		owned.append("%s Lv%d" % [_effect_name(id), state.boon_level(id)])
	var build := ", ".join(owned)
	if state.boons.size() > 6:
		build += " +%d more" % (state.boons.size() - 6)
	return [title, descriptor, "%s points" % Score.format(state.total_score),
		"Stage %s reached · %s cleared" % [_stage_position(state.stage_index + 1), _stage_position(stats.crowns.size())], crowns,
		"Best placement +%s" % Score.format(stats.best),
		RunStatistics.detail(stats), build, "Build " + LexifoldPlaytestReport.build_info().version]


func _save_share_image(lines: Array, status: Label) -> String:
	if _share_pending or DisplayServer.get_name() == "headless":
		return ""
	_share_pending = true
	var canvas := SubViewport.new()
	canvas.size = Vector2i(1080, 1350)
	canvas.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(canvas)
	var background := ColorRect.new()
	background.color = BACK
	background.size = Vector2(1080, 1350)
	canvas.add_child(background)
	var frame := PanelContainer.new()
	frame.position = Vector2(70, 95)
	frame.size = Vector2(940, 1160)
	frame.add_theme_stylebox_override("panel", _style(Color("#18232f"), MINT, 24))
	canvas.add_child(frame)
	var column := _inside(frame, 48)
	column.add_theme_constant_override("separation", 36)
	_text(column, "L E X I F O L D", 54, MINT)
	for index in lines.size():
		if String(lines[index]).is_empty():
			continue
		var line := _text(column, lines[index], (56 if String(lines[index]).length() > 16 else 82) if index == 2 else (54 if index == 0 else 32), GOLD if index == 0 else INK)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	await RenderingServer.frame_post_draw
	var image := canvas.get_texture().get_image()
	var folder := "user://share_images"
	var path := folder + "/lexifold-%d.png" % Time.get_ticks_usec()
	if OS.has_feature("android"):
		var bytes := image.save_png_to_buffer()
		canvas.queue_free()
		_share_pending = false
		_save_android_document("lexifold-run.png", "*.png;PNG image;image/png", bytes, status)
		return ""
	var ok := DirAccess.make_dir_recursive_absolute(folder) == OK and image.save_png(path) == OK
	canvas.queue_free()
	_share_pending = false
	if is_instance_valid(status):
		status.text = "Saved to " + ProjectSettings.globalize_path(path) if ok else "Could not save the share image."
	return path if ok else ""


func _show_progress() -> void:
	var state := session.state
	var phase := state.phase
	if state.mode == LexifoldRunState.Mode.STANDARD and phase in [LexifoldRunState.Phase.WON, LexifoldRunState.Phase.LOST, LexifoldRunState.Phase.ABANDONED, LexifoldRunState.Phase.RETIRED]:
		if not _terminal_seen:
			_terminal_seen = true
			_show_terminal(state)
		return
	if not state.roguelike or phase not in [LexifoldRunState.Phase.STAGE_RESULT, LexifoldRunState.Phase.REWARD]:
		_progress_overlay.hide()
		_progress_revision = -1
		return
	if _progress_overlay.visible and _progress_revision == state.revision:
		return
	_progress_revision = state.revision
	for child in _progress_box.get_children():
		_progress_box.remove_child(child)
		child.queue_free()
	_progress_overlay.show()
	if phase == LexifoldRunState.Phase.STAGE_RESULT:
		var target: Variant = session.run.stage_target()
		var achieved := Score.compare(state.stage_score, target) >= 0
		if achieved:
			_audio.cue("stage")
		if achieved and _rules.is_infinite() and _rules.infinite_milestone(state.stage_index + 1):
			_text(_progress_box, "✦ Milestone · Stage %d cleared" % (state.stage_index + 1), 22, GOLD)
		var tier := _rules.mastery(state.stage_score, target)
		_text(_progress_box, "Stage %d · %s" % [state.stage_index + 1, "Stage Complete" if achieved else ("Failsafe used" if state.stage_saved else "Stage Failed")], 28, INK)
		_text(_progress_box, _crown_text[tier], 26, GOLD)
		if _guidance_status == "pending" and state.stage_index == 0:
			var explanation := "Bronze starts at target, Silver at 120% and Gold at 150%. Points above target earn XP." if achieved else "The stage is over. The result below shows how far you were from the target."
			_text(_progress_box, explanation, 14, DIM).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if not state.economy.is_empty():
			_text(_progress_box, "+%s XP · %s available" % [Score.format(state.economy.award), Score.format(Economy.balance(state.economy))], 16, MINT)
		_text(_progress_box, RunStatistics.detail(RunStatistics.build(state, state.stage_index)), 14, DIM)
		_text(_progress_box, "%s / %s points · %s%% achieved · %d turns" % [
			Score.format(state.stage_score), Score.format(target), _score_percent(state.stage_score, target), session.run.stage_turn()], 16, INK)
		if achieved:
			var recovery := "Insight recovered +%d · %d / %d" % [state.stage_recovery, state.insight, state.insight_capacity]
			for entry in state.diagnostics:
				if entry.action == &"insight" and entry.stage == state.stage_index and entry.detail.cause == "stage_recovery":
					var overflow := int(entry.detail.requested) - state.stage_recovery
					if overflow > 0:
						recovery += " · %d over capacity" % overflow
			_text(_progress_box, recovery, 16, MINT)
		else:
			_text(_progress_box, "%s points short of the required score." % Score.format(Score.subtract(target, state.stage_score)), 16, GOLD)
		_button(_progress_box, "Choose reward" if not state.pending_offers.is_empty() else "Next",
			func() -> void:
				if session.continue_stage():
					if session.state.phase == LexifoldRunState.Phase.WON:
						_audio.cue("victory")
					elif session.state.phase == LexifoldRunState.Phase.LOST:
						_audio.cue("defeat")
				elif session.run.checkpoint_error != OK:
					_show_checkpoint_failure()).grab_focus()
	else:
		if not state.economy.is_empty():
			_write_intermission_progress(state)
			if _exchange_page:
				_show_exchange_inventory(state)
				return
		if state.economy.get("reward_locked", false):
			_text(_progress_box, "Reward locked in", 27, GOLD)
			_button(_progress_box, "Start Next Stage", func() -> void: session.start_next_stage()).grab_focus()
			_button(_progress_box, "▤ Go to Shop", func() -> void: _switch_exchange(true))
			return
		_text(_progress_box, "Choose one reward", 28, INK)
		if _guidance_status == "pending" and state.stage_index == 0:
			_text(_progress_box, "Inspect category and rarity. Enchantments need a rack tile. Select Boon locks your choice.", 14, DIM)
		if not state.boons.is_empty():
			var names := PackedStringArray()
			for id in state.boons:
				names.append(_effect_name(id))
			_text(_progress_box, "Active: " + ", ".join(names), 14, MINT).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if Economy.revised(state.economy):
			_build_reward_cards(state)
			return
		if not state.economy.is_empty():
			_button(_progress_box, "Open The Exchange", func() -> void: _switch_exchange(true))
		for index in state.pending_offers.size():
			var offer := state.pending_offers[index]
			var detail: String = _rules.roguelike.enchantments[offer.id] if offer.kind == "enchantment" else \
				_rules.boon_description(offer.id, offer.get("level", 1))
			var heading := "%s · %s" % [_effect_name(offer.id), offer.kind.capitalize()]
			if offer.has("category"):
				heading += " · " + String(offer.category).capitalize()
			if not String(offer.get("rarity", "")).is_empty():
				heading += " · " + String(offer.rarity).capitalize()
			if offer.kind == "upgrade":
				heading += " · Lv %d → %d" % [offer.level - 1, offer.level]
			_text(_progress_box, heading, 18, GOLD)
			var description := _text(_progress_box, detail, 15, INK)
			description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			var tiles: OptionButton
			if offer.kind == "enchantment":
				tiles = OptionButton.new()
				_progress_box.add_child(tiles)
				tiles.add_item("Select a rack tile")
				for id in offer.targets:
					var tile := state.rack.tile_by_id(id)
					if tile != null:
						tiles.add_item("%s · %d points · #%d" % [tile.letter, tile.printed_value, id], id)
			var revision := state.revision
			var take := _button(_progress_box, "Take %s" % _effect_name(offer.id), func() -> void:
				var id := tiles.get_selected_id() if offer.kind == "enchantment" else 0
				var next_target: Variant = _rules.stage_target(state.stage_index + 1, state.difficulty)
				_notice = "Stage %d · target %s points" % [state.stage_index + 2, Score.format(next_target)]
				if session.choose_reward(index, id, revision):
					_audio.cue("reward")
				elif session.run.checkpoint_error != OK:
					_show_checkpoint_failure())
			if offer.kind == "enchantment":
				take.disabled = true
				tiles.item_selected.connect(func(selected: int) -> void: take.disabled = selected <= 0)
	var controls: Array[Control] = []
	for child in _progress_box.get_children():
		if child is Button:
			controls.append(child)
	for index in controls.size():
		controls[index].focus_next = controls[index].get_path_to(controls[(index + 1) % controls.size()])
		controls[index].focus_previous = controls[index].get_path_to(controls[posmod(index - 1, controls.size())])
	if not controls.is_empty():
		controls[0].grab_focus()


func _build_reward_cards(state: LexifoldRunState) -> void:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 185)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	_progress_box.add_child(scroll)
	var row := Control.new()
	var width := 230.0
	var stride := width if _mobile_layout or state.pending_offers.size() <= 3 else 174.0
	_reward_scroll = scroll
	row.custom_minimum_size = Vector2(width + stride * maxi(0, state.pending_offers.size() - 1), 166)
	scroll.add_child(row)
	var target := OptionButton.new()
	var cards: Array[Button] = []
	var confirm := Button.new()
	confirm.text = "Select Boon"
	confirm.disabled = true
	var detail := Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var choose := func(index: int) -> void:
		var offer: Dictionary = state.pending_offers[index]
		if _selected_reward != offer:
			_reward_target_id = 0
		_selected_reward = offer.duplicate(true)
		for i in cards.size():
			cards[i].set_pressed_no_signal(i == index)
			if _mobile_layout:
				var caption := String(cards[i].get_meta("label"))
				cards[i].text = caption + "\n✓ Selected" if i == index else caption
			cards[i].z_index = 2 if i == index else 0
		detail.text = _rules.roguelike.enchantments[offer.id] if offer.kind == "enchantment" else _reward_description(offer)
		target.clear()
		target.visible = offer.kind == "enchantment"
		if target.visible:
			target.add_item("Choose a rack tile", 0)
			for id in offer.targets:
				var tile := state.rack.tile_by_id(id)
				if tile != null:
					target.add_item("%s · %d points" % [tile.letter, tile.printed_value], id)
			var retained := target.get_item_index(_reward_target_id)
			target.select(maxi(0, retained))
		confirm.disabled = target.visible and target.get_selected_id() == 0
	for index in state.pending_offers.size():
		var offer: Dictionary = state.pending_offers[index]
		var card := Button.new()
		var category := String(offer.get("category", "enchantment" if offer.kind == "enchantment" else "placement"))
		var emblem: String = {"placement": "◇", "rack": "▤", "enchantment": "✦"}.get(category, "◇")
		var rarity := String(offer.get("rarity", ""))
		var rank := "Common" if rarity.is_empty() else rarity.capitalize()
		var name_text := "Monogram: " + String(offer.get("consonant", "")) if offer.id == "monogram" else _effect_name(offer.id)
		var strategy: String = {"placement": "Shape your placements", "rack": "Manage your rack", "enchantment": "Empower one tile"}.get(category, "")
		card.text = "%s %s · %s\n%s\n%s\n%s" % [
			emblem, category.capitalize(), rank, emblem, name_text, strategy]
		if offer.kind == "upgrade":
			card.text += "\nLevel %d → %d" % [offer.level - 1, offer.level]
		card.set_meta("label", card.text)
		card.position = Vector2(index * stride, 4)
		card.size = Vector2(width - 5, 153)
		card.toggle_mode = true
		var accent := GOLD if rarity == "rare" else (MINT if rarity == "uncommon" else DIM)
		if rarity == "rare":
			accent = Color("#a38af5")
		card.add_theme_stylebox_override("normal", _style(Color("#18232f"), accent, 10))
		card.add_theme_stylebox_override("pressed", _style(Color("#263b51"), accent, 10))
		row.add_child(card)
		cards.append(card)
		card.pressed.connect(func() -> void: choose.call(index))
		card.mouse_entered.connect(func() -> void: card.z_index = 4; row.move_child(card, -1))
		card.mouse_exited.connect(func() -> void: card.z_index = 2 if card.button_pressed else 0)
		card.focus_entered.connect(func() -> void: card.z_index = 3; row.move_child(card, -1))
		card.focus_exited.connect(func() -> void: card.z_index = 2 if card.button_pressed else 0)
	_progress_box.add_child(detail)
	_progress_box.add_child(target)
	target.hide()
	_progress_box.add_child(confirm)
	if _mobile_layout:
		target.custom_minimum_size.y = 56
		confirm.custom_minimum_size.y = 56
		scroll.set_deferred("scroll_horizontal", _reward_deck_scroll)
	target.item_selected.connect(func(index: int) -> void:
		_reward_target_id = target.get_item_id(index)
		confirm.disabled = _reward_target_id == 0)
	confirm.pressed.connect(func() -> void:
		var index := state.pending_offers.find(_selected_reward)
		var tile := target.get_selected_id() if target.visible else 0
		if index >= 0 and session.choose_reward(index, tile, state.revision):
			_audio.cue("reward")
		elif session.run.checkpoint_error != OK:
			_show_checkpoint_failure())
	var prior := state.pending_offers.find(_selected_reward)
	if prior >= 0:
		choose.call(prior)
	else:
		_selected_reward.clear()
	if not state.economy.is_empty():
		_button(_progress_box, "▤ Go to Shop", func() -> void: _switch_exchange(true))
	for index in cards.size():
		if index > 0:
			cards[index].focus_neighbor_left = cards[index].get_path_to(cards[index - 1])
		if index + 1 < cards.size():
			cards[index].focus_neighbor_right = cards[index].get_path_to(cards[index + 1])
		cards[index].focus_neighbor_bottom = cards[index].get_path_to(confirm)
	if not cards.is_empty():
		cards[maxi(0, prior)].grab_focus()


func _write_intermission_progress(state: LexifoldRunState) -> void:
	_text(_progress_box, "After Stage %s · Next: %d" % [_stage_position(state.stage_index + 1), state.stage_index + 2], 18, INK)
	var stats := RunStatistics.build(state)
	if not stats.crowns.is_empty():
		_text(_progress_box, _recent_crowns(stats.crowns), 14, GOLD)
	var balance := "%s XP" % Score.format(Economy.balance(state.economy))
	if not _rules.is_infinite():
		balance += " · %d stages remaining" % [session.run.stage_count() - state.stage_index - 1]
	_text(_progress_box, balance, 16, MINT)


func _switch_exchange(value: bool) -> void:
	if value and is_instance_valid(_reward_scroll):
		_reward_deck_scroll = _reward_scroll.scroll_horizontal
	_exchange_page = value
	_progress_revision = -1
	_show_progress()


func _show_exchange_inventory(state: LexifoldRunState) -> void:
	_text(_progress_box, "The Exchange", 30, INK)
	if _guidance_status == "pending" and state.stage_index == 0:
		_text(_progress_box, "XP is earned above target. Tile packs go into the bag. Rerolls replace unclaimed offers. Revised runs allow one permanent upgrade per intermission.", 14, DIM)
	if not state.boons.is_empty():
		_text(_progress_box, "Active Boons: " + ", ".join(state.boons), 14, DIM).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if Economy.revised(state.economy):
		var used := String(state.economy.upgrade_this_stage)
		_text(_progress_box, "One permanent upgrade available" if used.is_empty() else "Permanent upgrade purchased: " + _effect_name(used), 14, GOLD)
	var back := _button(_progress_box, "Back to rewards", func() -> void: _switch_exchange(false))
	var goods := {
		"letter_pack": "Letter pack · %s ×5" % state.economy.letter,
		"blank_pack": "Ordinary blanks · ? ×2",
		"catalyst_pack": "Catalyst %s ×2 · Doubles new milestones on this cube" % state.economy.catalyst,
		"slots": "Expanded Selection · %d/3 · +1 offer" % state.economy.slots,
		"amplifier": "Score Amplifier · %d/2 · +10%% per level" % state.economy.amplifier,
		"reservoir": "Insight Reservoir · %d/2 · +1 capacity" % state.economy.reservoir,
		"reroll": "Reroll reward choices",
	}
	for id: String in goods:
		var cost := Economy.price(state.economy, id)
		var reason := "Sold out" if cost < 0 else "%d XP" % cost
		if cost < 0 and Economy.is_permanent(id) and not String(state.economy.get("upgrade_this_stage", "")).is_empty():
			reason = "Stage upgrade used"
		elif id == "reroll" and state.economy.get("reward_locked", false):
			reason = "Reward locked"
		if cost >= 0 and Score.compare(cost, Economy.balance(state.economy)) > 0:
			reason += " · Insufficient XP"
		var button := _button(_progress_box, "%s · %s" % [goods[id], reason], func() -> void:
			_ask("Confirm purchase", "%s for %d XP?" % [goods[id], cost], func() -> void:
				if id == "reroll":
					_selected_reward.clear()
				if session.buy_exchange_item(id, state.revision):
					_audio.cue("reward")
				elif session.run.checkpoint_error != OK:
					_show_checkpoint_failure()))
		if _mobile_layout:
			button.custom_minimum_size.y = 56
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.disabled = cost < 0 or Score.compare(cost, Economy.balance(state.economy)) > 0
	back.grab_focus()


func _active_boon_description(id: String, level: int) -> String:
	var description := _reward_description({"id": id, "level": level, "consonant": session.state.economy.get("monogram", "")})
	var effect: Dictionary = session.state.boon_state.get(id, {})
	if effect.has("points"):
		description += "\nCurrent bonus +" + Score.format(effect.points)
	if effect.has("factor"):
		var whole: Variant = Score.divide(effect.factor, LexifoldAscensionEffects.FACTOR_SCALE)
		var fractional: Variant = Score.subtract(effect.factor, Score.multiply(whole, LexifoldAscensionEffects.FACTOR_SCALE))
		var factor := "%s.%04d" % [whole, fractional] if whole is int and whole < 1000 else Score.format(whole)
		description += "\nCurrent multiplier ×" + factor
	if effect.has("target"):
		description += "\nCopying " + _effect_name(effect.target)
	if id == "failsafe" and session.state.failsafe_spent:
		description += "\nAlready used in this run."
	if id == "supercharger":
		description += "\n%d placements remaining." % (3 - int(effect.get("uses", 0)))
	return description


func _reward_description(offer: Dictionary) -> String:
	if offer.id == "monogram":
		return "Specialize in %s. Earn +%d points per new matching cube." % [
			offer.consonant, int(Economy.config.revision_2.monogram_points[offer.get("level", 1) - 1])]
	return _rules.boon_description(offer.id, offer.get("level", 1))


func _effect_name(id: String) -> String:
	if id == "monogram" and session != null and not String(session.state.economy.get("monogram", "")).is_empty():
		return "Monogram: " + session.state.economy.monogram
	return id.replace("_", " ").capitalize()


func _build_letter_finder() -> void:
	_finder_panel = PanelContainer.new()
	view.add_child(_finder_panel)
	_finder_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_finder_panel.offset_left = -316
	_finder_panel.offset_right = -8
	_finder_panel.offset_top = 53
	_finder_panel.z_index = 2
	var box := _inside(_finder_panel, 8)
	var alphabet := GridContainer.new()
	alphabet.columns = 7
	box.add_child(alphabet)
	for letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split(""):
		var button := _button(alphabet, letter, func() -> void:
			_set_finder_letter("" if _finder_letter == letter else letter))
		button.custom_minimum_size = Vector2(37, 37)
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_finder_buttons[letter] = button
	_finder_status = _text(box, "Choose a letter", 14, INK)
	var actions := HBoxContainer.new()
	box.add_child(actions)
	_finder_previous = _button(actions, "‹", func() -> void: _step_finder(-1), "Previous match")
	_finder_next = _button(actions, "›", func() -> void: _step_finder(1), "Next match")
	_finder_go = _button(actions, "Go to", _go_to_finder_match, "Navigate to the chosen match")
	_button(actions, "Clear", func() -> void: _set_finder_letter(""))
	_button(actions, "Close", func() -> void: _finder_panel.hide())
	_finder_panel.hide()


func _set_finder_letter(letter: String) -> void:
	_finder_letter = letter
	_finder_index = 0 if not _finder_cells.get(letter, []).is_empty() else -1
	view.set_finder_letter(letter)
	minimap.set_finder_letter(letter)
	_refresh_letter_finder()


func _step_finder(step: int) -> void:
	var matches: Array = _finder_cells.get(_finder_letter, [])
	if not matches.is_empty():
		_finder_index = posmod(_finder_index + step, matches.size())
		_refresh_letter_finder()


func _go_to_finder_match() -> void:
	var matches: Array = _finder_cells.get(_finder_letter, [])
	if _finder_index >= 0 and _finder_index < matches.size():
		_choose_cell(matches[_finder_index])


func _refresh_letter_finder() -> void:
	var board := session.state.board
	if _finder_snapshot != board:
		_finder_snapshot = board
		_finder_cells.clear()
		for cell in board.sorted_cells():
			var letter := board.tile_at(cell).letter
			if not _finder_cells.has(letter):
				_finder_cells[letter] = []
			_finder_cells[letter].append(cell)
		for letter in _finder_buttons:
			var count: int = _finder_cells.get(letter, []).size()
			var button := _finder_buttons[letter]
			button.modulate.a = 1.0 if count > 0 else 0.60
			button.tooltip_text = "%s: %d committed cubes" % [letter, count]
			button.accessibility_name = button.tooltip_text
	for letter in _finder_buttons:
		var button := _finder_buttons[letter]
		button.set_pressed_no_signal(letter == _finder_letter)
		button.text = "✓" + letter if letter == _finder_letter else letter
	var matches: Array = _finder_cells.get(_finder_letter, [])
	_finder_index = clampi(_finder_index, 0, matches.size() - 1) if not matches.is_empty() else -1
	_finder_previous.disabled = matches.size() < 2
	_finder_next.disabled = matches.size() < 2
	_finder_go.disabled = matches.is_empty()
	_finder_status.text = "Choose a letter" if _finder_letter.is_empty() else "%s · %d/%d matches" % [
		_finder_letter, _finder_index + 1, matches.size()]
	if view.visibility_mode == LexifoldSpatialView.Visibility.ACTIVE_ONLY:
		var normal := LexifoldGrid.SLICE_NORMALS[session.plane()]
		var outside := 0
		for cell: Vector3i in matches:
			if cell[normal] != session.draft.slice:
				outside += 1
		if outside > 0:
			_finder_status.text += " · %d on other slices" % outside


func _build_minimap(parent: VBoxContainer) -> void:
	var heading := HBoxContainer.new()
	parent.add_child(heading)
	_map_title = _text(heading, "Structure", 14, INK)
	_map_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var finder_toggle := _button(heading, "Find letter", func() -> void:
		_finder_panel.visible = not _finder_panel.visible, "Find committed letters across the structure")
	finder_toggle.custom_minimum_size.y = 34
	_minimap_toggle = _button(heading, "Hide map", _toggle_minimap)
	_minimap_toggle.custom_minimum_size.y = 34
	_minimap_panel = PanelContainer.new()
	parent.add_child(_minimap_panel)
	var box := _inside(_minimap_panel, 8)
	minimap = LexifoldSpatialView.new()
	minimap.minimap = true
	minimap.overview = true
	minimap.accessibility_name = "Structure camera"
	minimap.focus_mode = Control.FOCUS_ALL
	minimap.custom_minimum_size = Vector2(0, 185)
	minimap.cell_chosen.connect(_minimap_pick)
	box.add_child(minimap)
	var tools := HBoxContainer.new()
	box.add_child(tools)
	_map_next = _button(tools, "Next", func() -> void: minimap.show_next_slice(not minimap.next_slice); _refresh(),
		"Inspect the next construction plane without changing this turn")
	_map_pick = _button(tools, "Pick", func() -> void: minimap.allow_anchor_pick = _map_pick.button_pressed,
		"Arm one click on the map to select a construction slice")
	_map_pick.toggle_mode = true
	_button(tools, "Fit", func() -> void: minimap.recenter())
	_button(tools, "Expand", _toggle_overview, "Open the full-size structure view")


func _toggle_minimap() -> void:
	_map_visible = not _map_visible
	_minimap_panel.visible = _map_visible
	_minimap_toggle.text = "Hide map" if _map_visible else "Show map"
	if _map_visible and session != null:
		minimap.recenter()
		_refresh()


func _minimap_pick(cell: Vector3i) -> void:
	minimap.allow_anchor_pick = false
	_map_pick.set_pressed_no_signal(false)
	if not _can_interact():
		return
	if not session.select_anchor(cell):
		_notice = "Confirm or clear your draft before changing slices."
		_refresh()


func _value_checkbox(parent: Container) -> CheckBox:
	var setting := CheckBox.new()
	setting.text = "Show tile values"
	setting.custom_minimum_size.y = 44
	setting.button_pressed = _show_values
	setting.toggled.connect(set_tile_values)
	parent.add_child(setting)
	return setting


func set_visibility(mode: LexifoldSpatialView.Visibility, persist := true) -> void:
	_visibility_mode = mode
	view.set_visibility_mode(mode)
	for index in _visibility_buttons.size():
		var segment := _visibility_buttons[index]
		segment.set_pressed_no_signal(index == mode)
		segment.text = (String.chr(10003) + " " if index == mode else "") + segment.accessibility_name
	if persist:
		var settings := ConfigFile.new()
		settings.load(settings_path)
		settings.set_value("board", "visibility", int(mode))
		settings.save(settings_path)
	if session != null:
		_refresh_letter_finder()


func set_tile_values(value: bool, persist := true) -> void:
	_show_values = value
	_menu_values.set_pressed_no_signal(value)
	_values_control.set_pressed_no_signal(value)
	view.set_tile_values(value)
	if persist:
		var settings := ConfigFile.new()
		settings.load(settings_path)
		settings.set_value("board", "show_tile_values", value)
		settings.save(settings_path)
	_refresh()


func _show_quick_start() -> void:
	_pause.hide()
	var dialog := AcceptDialog.new()
	dialog.title = "How to play"
	dialog.transient = true
	dialog.exclusive = true
	add_child(dialog)
	var guide := RichTextLabel.new()
	guide.custom_minimum_size = Vector2(530, 395)
	guide.text = """Build words across three planes. For a first run, choose Normal and Standard, or use Practice to explore without stage targets.

1. Start through the centre square. Click a board cell and type a word, or drag tiles from your rack. Arrow keys choose a direction and Tab cycles directions. Backspace undoes an edit. Enter or Confirm word plays a valid draft.
2. Reuse at least one cube in later words. Every new cross-word must also be valid. A cube that connects words on two axes earns a Junction. Connecting all three earns a Nexus.
3. The construction plane rotates after each word or pass. Click a placed cube to select its slice or use the slice arrows. Drag empty space to orbit, middle-drag to pan and scroll to zoom. The map shows the full structure and the next plane.
4. Standard gives you six turns to meet each stage target. The board carries forward. Between successful stages, choose a reward. Boons stay active; Blessings spend Insight. Revelation can suggest a legal draft.
5. Meet the final target to win. A missed stage target ends the run. Esc cancels a draft or opens Pause. Standard saves committed actions automatically."""
	var help_box := VBoxContainer.new()
	dialog.add_child(help_box)
	help_box.add_child(guide)
	_button(help_box, "Replay first-run guidance", func() -> void: _set_guidance("pending"); dialog.hide(); dialog.queue_free())
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	_controller_glyph(dialog.get_ok_button(), "A")
	dialog.popup_centered(Vector2i(570, 460))
	dialog.get_ok_button().grab_focus.call_deferred()


func _show_playtest_report() -> void:
	_pause.hide()
	if _playtest_dialog == null:
		_playtest_dialog = ConfirmationDialog.new()
		_playtest_dialog.title = "Inspect playtest report"
		_playtest_dialog.ok_button_text = "Save report to device" if OS.has_feature("android") else "Save local report"
		_playtest_dialog.transient = true
		_playtest_dialog.exclusive = true
		add_child(_playtest_dialog)
		var box := VBoxContainer.new()
		_playtest_dialog.add_child(box)
		_text(box, "Review the data below before saving. Share the file only if you choose.", 14, INK)
		_playtest_text = TextEdit.new()
		_playtest_text.editable = false
		_playtest_text.custom_minimum_size = Vector2(560, 305)
		_playtest_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box.add_child(_playtest_text)
		_playtest_status = _text(box, "", 14, INK)
		_playtest_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_playtest_dialog.dialog_hide_on_ok = false
		_playtest_dialog.confirmed.connect(func() -> void:
			if OS.has_feature("android"):
				_save_android_document("lexifold-playtest.json", "*.json;JSON report;application/json",
					_playtest_text.text.to_utf8_buffer(), _playtest_status)
				return
			var path := LexifoldPlaytestReport.save_local(_playtest_text.text)
			_playtest_status.text = "Could not save the report." if path.is_empty() else "Saved to " + path)
	_playtest_status.text = ""
	_playtest_text.text = JSON.stringify(LexifoldPlaytestReport.collect(session, _availability), "  ")
	_playtest_dialog.popup_centered(Vector2i(600, 420))


func _save_android_document(filename: String, filter: String, bytes: PackedByteArray, status: Label) -> void:
	if _document_pending or not is_instance_valid(status):
		return
	if bytes.is_empty() or not DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		status.text = "The Android file picker is unavailable."
		return
	_document_pending = true
	status.text = "Choose where to save the file."
	var complete := func(accepted: bool, paths: PackedStringArray, _filter: int) -> void:
		_document_pending = false
		var message := "Export cancelled."
		if accepted:
			var saved := not paths.is_empty() and _write_document(paths[0], bytes)
			message = "Saved to the location you chose." if saved else "Could not write the selected file."
		if is_instance_valid(status):
			status.text = message
	var error := DisplayServer.file_dialog_show("Save Lexifold export", "", filename, false,
		DisplayServer.FILE_DIALOG_MODE_SAVE_FILE, PackedStringArray([filter]), complete)
	if error != OK:
		_document_pending = false
		status.text = "Could not open the Android file picker."


static func _write_document(path: String, bytes: PackedByteArray) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var written := file.store_buffer(bytes)
	file.flush()
	var saved := written and file.get_error() == OK
	file.close()
	return saved


func _build_dialogs() -> void:
	_settings_dialog = AcceptDialog.new()
	_settings_dialog.title = "Settings"
	add_child(_settings_dialog)
	var settings_box := VBoxContainer.new()
	_settings_dialog.add_child(settings_box)
	var controller := AcceptDialog.new()
	controller.title = "Controller controls"
	controller.dialog_text = "A selects and places. B backs out. X undoes. Y adopts or confirms.\n" + \
		"Left stick moves the board cursor. D-pad sets writing direction. L3 switches rack and board.\n" + \
		"D-pad ←/→ selects tiles and ↑/↓ reorders in the rack. Bumpers change slice. Triggers zoom.\n" + \
		"Right stick orbits. Click it to fit, or hold the click while moving it to pan.\n" + \
		"View/Select opens board tools and HUD focus. On an empty cell, A opens the rack.\n" + \
		"Menu/Start pauses. Button labels follow the standard logical mapping."
	add_child(controller)
	_button(settings_box, "Controller controls", func() -> void:
		_settings_dialog.hide()
		controller.popup_centered())
	_text(settings_box, "Audio", 19, INK)
	for bus in ["Master", "Music", "Sound Effects"]:
		var row := HBoxContainer.new()
		settings_box.add_child(row)
		var name_label := _text(row, bus, 15, INK)
		name_label.custom_minimum_size.x = 100
		var level := HSlider.new()
		level.accessibility_name = bus + " volume"
		level.min_value = 0.0
		level.max_value = 1.0
		level.step = 0.05
		level.custom_minimum_size = Vector2(190, 30)
		level.value = _audio.level(bus)
		level.value_changed.connect(func(value: float) -> void: _audio.set_level(bus, value))
		row.add_child(level)
		if bus != "Master":
			var mute := CheckBox.new()
			mute.text = "Mute"
			mute.accessibility_name = "Mute " + bus
			mute.toggled.connect(func(value: bool) -> void: _audio.set_muted(bus, value))
			row.add_child(mute)
			_settings_dialog.about_to_popup.connect(func() -> void: mute.set_pressed_no_signal(_audio.muted(bus)))
		_settings_dialog.about_to_popup.connect(func() -> void: level.set_value_no_signal(_audio.level(bus)))
	if _display_preferences.supported():
		_text(settings_box, "Display", 19, INK)
		_display_choice = OptionButton.new()
		_display_choice.accessibility_name = "Display mode"
		_display_choice.add_item("Windowed")
		_display_choice.add_item("Borderless fullscreen")
		_display_choice.item_selected.connect(func(index: int) -> void: _set_fullscreen(index == 1))
		settings_box.add_child(_display_choice)
		_settings_dialog.about_to_popup.connect(func() -> void: _display_choice.select(int(_display_preferences.fullscreen())))
	_text(settings_box, "Accessibility", 19, INK)
	var reduced := CheckBox.new()
	_motion_setting = reduced
	reduced.text = "Reduce motion"
	reduced.button_pressed = _reduced_motion
	settings_box.add_child(reduced)
	reduced.toggled.connect(_set_reduced_motion)
	_settings_dialog.about_to_popup.connect(func() -> void: reduced.set_pressed_no_signal(_reduced_motion))
	_text(settings_box, "Board", 19, INK)
	_menu_values = _value_checkbox(settings_box)
	_settings_dialog.about_to_popup.connect(func() -> void: _menu_values.set_pressed_no_signal(_show_values))
	_button(settings_box, "Export Playtest Report", func() -> void: _settings_dialog.hide(); _show_playtest_report())
	_button(settings_box, "Restore defaults", func() -> void:
		_audio.restore_defaults()
		_set_fullscreen(false)
		_settings_dialog.hide()
		_settings_dialog.popup_centered()
		reduced.button_pressed = false
		set_tile_values(true)
		set_visibility(LexifoldSpatialView.Visibility.SHOW_ALL))
	_credits_dialog = AcceptDialog.new()
	_credits_dialog.title = "Credits"
	_credits_dialog.dialog_text = "Godot Engine · SCOWL English dictionary\nMusic: Lost Spaceship’s Signal by DavidKBD (CC BY 4.0).\nSee the notices supplied with the playtest package."
	add_child(_credits_dialog)
	_pause = PopupPanel.new()
	_pause.transient = true
	_pause.exclusive = true
	add_child(_pause)
	var pause_panel := PanelContainer.new()
	_pause.add_child(pause_panel)
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := _inside(pause_panel, 18)
	_text(box, "Paused", 25, INK)
	var resume := _button(box, "Resume", func() -> void: _pause.hide())
	_pause.about_to_popup.connect(func() -> void:
		if input_device == "controller":
			resume.grab_focus.call_deferred())
	_button(box, "Settings", func() -> void: _pause.hide(); _settings_dialog.popup_centered())
	_button(box, "How to Play", _show_quick_start)
	_button(box, "How to play", _show_quick_start)
	_button(box, "Export playtest report", _show_playtest_report)
	_button(box, "Restart same seed…", func() -> void:
		_ask("Restart session?", "The current board and draft will be cleared.",
			func() -> void: _pause.hide(); _restart_session()))
	_button(box, "Return to menu…", func() -> void:
		_ask("Return to menu?", "The current session will close.",
			func() -> void: _pause.hide(); _menu_from_game()))
	_abandon_button = _button(box, "Abandon Standard run…", func() -> void:
		_ask("Retire from Infinite run?" if _rules.is_infinite() else "Abandon run?",
			"This ends the run. You can still inspect the board.",
			func() -> void:
				if not session.abandon() and session.run.checkpoint_error != OK:
					_show_checkpoint_failure()))
	_pause.popup_hide.connect(func() -> void:
		if _game_page.visible and not _progress_overlay.visible:
			_focus_board())
	_powers_dialog = ConfirmationDialog.new()
	_powers_dialog.title = "Boons and Blessings"
	_powers_dialog.ok_button_text = "Close"
	_powers_dialog.get_cancel_button().hide()
	add_child(_powers_dialog)
	_controller_glyph(_powers_dialog.get_ok_button(), "B")
	var powers_scroll := ScrollContainer.new()
	powers_scroll.custom_minimum_size = Vector2(500, 365)
	powers_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	powers_scroll.follow_focus = true
	_powers_dialog.add_child(powers_scroll)
	_powers_box = VBoxContainer.new()
	_powers_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	powers_scroll.add_child(_powers_box)
	_modal = ConfirmationDialog.new()
	add_child(_modal)
	_modal.canceled.connect(func() -> void:
		if _return_to_pause:
			_pause.popup_centered.call_deferred(Vector2i(305, 235)))
	_modal.confirmed.connect(func() -> void:
		if _action.is_valid():
			_action.call())
	_assign = ConfirmationDialog.new()
	_assign.title = "Assign a blank"
	_assign.dialog_text = "Enter one letter from A to Z."
	add_child(_assign)
	_blank_input = LineEdit.new()
	_blank_input.placeholder_text = "Letter"
	_blank_input.max_length = 1
	_assign.add_child(_blank_input)
	_blank_choice = OptionButton.new()
	_blank_choice.accessibility_name = "Blank letter"
	for code in range(65, 91):
		_blank_choice.add_item(String.chr(code))
	_blank_choice.item_selected.connect(func(index: int) -> void:
		_blank_input.text = _blank_choice.get_item_text(index))
	_assign.add_child(_blank_choice)
	var blank_ok := _assign.get_ok_button()
	var blank_cancel := _assign.get_cancel_button()
	_blank_choice.focus_neighbor_bottom = _blank_choice.get_path_to(blank_ok)
	blank_ok.focus_neighbor_top = blank_ok.get_path_to(_blank_choice)
	blank_cancel.focus_neighbor_top = blank_cancel.get_path_to(_blank_choice)
	blank_ok.focus_neighbor_left = blank_ok.get_path_to(blank_cancel)
	blank_ok.focus_neighbor_right = blank_ok.get_path_to(blank_cancel)
	blank_cancel.focus_neighbor_left = blank_cancel.get_path_to(blank_ok)
	blank_cancel.focus_neighbor_right = blank_cancel.get_path_to(blank_ok)
	_controller_glyph(blank_ok, "A")
	_controller_glyph(blank_cancel, "B")
	_assign.confirmed.connect(_apply_blank)
	_blank_input.text_submitted.connect(func(_value: String) -> void:
		_assign.hide()
		_apply_blank())
	_assign.canceled.connect(func() -> void:
		_pending_blank_id = 0
		if input_device == "controller" and session != null:
			_focus_rack.call_deferred(_pad_slot))
	_exchange_dialog = ConfirmationDialog.new()
	_exchange_dialog.title = "Exchange rack tiles"
	_exchange_dialog.dialog_text = "Choose tiles to replace. This uses the stage’s exchange."
	_exchange_dialog.ok_button_text = "Exchange"
	add_child(_exchange_dialog)
	_exchange_options = HFlowContainer.new()
	_exchange_dialog.add_child(_exchange_options)
	_exchange_dialog.confirmed.connect(_apply_exchange)
	_inspect = AcceptDialog.new()
	_inspect.title = "Developer · engine state"
	add_child(_inspect)
	_inspect_text = TextEdit.new()
	_inspect_text.editable = false
	_inspect_text.custom_minimum_size = Vector2(560, 315)
	_inspect.add_child(_inspect_text)


func _toggle_board_tools() -> void:
	if not _phone_layout:
		return
	_board_tools_drawer.visible = not _board_tools_drawer.visible
	_board_tools_button.text = "Close tools" if _board_tools_drawer.visible else "Board tools"
	if not _board_tools_drawer.visible:
		_finder_panel.hide()
	_refresh()


static func _safe_insets(window_rect: Rect2i, safe: Rect2i, logical_size: Vector2) -> Vector4i:
	if not safe.has_area() or not window_rect.has_area():
		return Vector4i.ZERO
	var ratio := logical_size / Vector2(window_rect.size)
	var start := Vector2((safe.position - window_rect.position).max(Vector2i.ZERO)) * ratio
	var end := Vector2((window_rect.end - safe.end).max(Vector2i.ZERO)) * ratio
	return Vector4i(ceili(start.x), ceili(start.y), ceili(end.x), ceili(end.y))


func _layout_for_window() -> void:
	if _direction_wheel != null and _direction_wheel.visible:
		_position_direction.call_deferred()
	var window_size := get_window().size
	if _title_view != null:
		_menu_page.anchor_right = 0.48 if float(window_size.x) / maxf(1.0, window_size.y) >= 1.45 else 1.0
	_mobile_layout = OS.has_feature("mobile") or mobile_short_edge_override > 0.0
	var short_edge := mobile_short_edge_override
	if short_edge <= 0.0:
		var dpi := DisplayServer.screen_get_dpi()
		short_edge = minf(window_size.x, window_size.y) * 160.0 / maxf(dpi, 160.0)
	var phone := _mobile_layout and short_edge < 600.0
	if phone != _phone_layout:
		_phone_layout = phone
		_sidebar.reparent(_board_tools_content if phone else _body, false)
		confirm_button.reparent(_touch_dock if phone else _preview_actions, false)
		confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		confirm_button.custom_minimum_size.y = 56 if phone else 44
		_touch_dock.visible = phone
		_touch_status.visible = phone
		_finder_panel.z_index = 7 if phone else 2
		_board_tools_drawer.hide()
		_board_tools_button.text = "Board tools"
		_boon_scroll.visible = not phone and not _shown_boons.is_empty()
		_score_total.add_theme_font_size_override("font_size", 28 if phone else 38)
	var primary_target := clampf(ceilf(size.y * 48.0 / maxf(short_edge, 1.0)), 48.0, 96.0) if _mobile_layout else 44.0
	for control in _touch_dock.get_children():
		control.custom_minimum_size.y = primary_target
	var rack_target := primary_target
	if phone:
		rack_target = clampf((size.x - 442.0) / LexifoldRulesContent.MAX_RACK_CAPACITY, 48.0, primary_target)
	_rack_face_size = Vector2(rack_target, primary_target) if _mobile_layout else Vector2(54, 57)
	_update_rack_focus()
	confirm_button.custom_minimum_size.y = primary_target
	if _mobile_layout:
		var available := size - Vector2(56, 48)
		_progress_scroll.custom_minimum_size = Vector2(maxf(320, available.x), clampf(available.y, 320, 640))
		_progress_card.custom_minimum_size.x = 0
	if OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		var insets := _safe_insets(Rect2i(get_window().position, window_size),
			DisplayServer.get_display_safe_area(), size)
		var margin := _game_page as MarginContainer
		margin.add_theme_constant_override("margin_left", 16 + insets.x)
		margin.add_theme_constant_override("margin_top", 16 + insets.y)
		margin.add_theme_constant_override("margin_right", 16 + insets.z)
		margin.add_theme_constant_override("margin_bottom", 16 + insets.w)
		_progress_overlay.offset_left = insets.x
		_progress_overlay.offset_top = insets.y
		_progress_overlay.offset_right = -insets.z
		_progress_overlay.offset_bottom = -insets.w
		_progress_scroll.custom_minimum_size.x = maxf(320, size.x - float(insets.x + insets.z) - 56.0)
		_progress_scroll.custom_minimum_size.y = clampf(size.y - float(insets.y + insets.w) - 48.0, 240, 640)
	var compact := phone or (not _mobile_layout and window_size.x < 1000)
	if compact == _compact_layout:
		return
	_compact_layout = compact
	_sidebar.custom_minimum_size.x = 250 if compact else 319
	_pointer_line.visible = not compact
	_map_visible = not compact
	_minimap_panel.visible = _map_visible
	_minimap_toggle.text = "Hide map" if _map_visible else "Show map"
	_details_button.visible = compact
	_set_details_visible(not compact)


func _toggle_details() -> void:
	_set_details_visible(not _preview.visible)


func _set_details_visible(value: bool) -> void:
	_preview.visible = value
	_details_space.visible = not value
	_details_button.text = "Hide details" if value else "Show details"


func _show_new_run(value: bool) -> void:
	_new_run_panel.visible = value
	_main_menu_panel.visible = not value
	_standard_error.hide()
	if value:
		_difficulty_picker.grab_focus()
	else:
		_menu_new_run_button.grab_focus()


func _start_standard_from_menu() -> void:
	if _game_page.visible or _modal.visible:
		return
	var input_seed := _standard_seed.text.strip_edges()
	if not input_seed.is_empty() and (not input_seed.is_valid_int() or
			str(input_seed.to_int()) != input_seed):
		_standard_error.text = "Enter a signed 64-bit integer or leave the seed blank."
		_standard_error.show()
		_standard_seed.grab_focus()
		return
	_standard_error.hide()
	var seed_value := randi() if input_seed.is_empty() else input_seed.to_int()
	var difficulty := _difficulty_picker.selected as LexifoldRunState.Difficulty
	var chosen_format: String = _format_picker.get_selected_metadata() if enable_roguelike else "classic"
	var existing := _read_standard_checkpoint()
	var has_file := FileAccess.file_exists(standard_checkpoint_path) or \
		FileAccess.file_exists(standard_checkpoint_path + ".backup")
	if has_file and existing == null:
		_standard_error.text = "Standard checkpoint is unreadable. Preserve or move it before starting a new run."
		_standard_error.show()
		return
	if existing != null and existing.read_state().phase in [
			LexifoldRunState.Phase.PLAYING, LexifoldRunState.Phase.STAGE_RESULT, LexifoldRunState.Phase.REWARD]:
		_ask("Replace Standard run?", "Starting a new run replaces your saved Standard run.",
			func() -> void: start_standard(seed_value, difficulty, false, chosen_format, true))
	else:
		start_standard(seed_value, difficulty, false, chosen_format, true)


func _start_from_menu() -> void:
	if _developer and not _seed_field.text.strip_edges().is_empty() and \
			not _seed_field.text.strip_edges().is_valid_int():
		_seed_field.grab_focus()
		return
	view.show_coordinates(false)
	var seed_value := _seed_field.text.strip_edges().to_int() if _developer and \
		_seed_field.text.strip_edges().is_valid_int() else randi()
	var fixture := _mode_picker.selected - 1 if _developer else -1
	if fixture < 0 and _resume_practice_button.visible and not _developer:
		_ask("Replace Practice run?", "Starting new Practice replaces the saved Practice run.",
			func() -> void: start_practice(seed_value, -1, true))
	else:
		start_practice(seed_value, fixture, not _developer)


func _set_guidance(value: String) -> void:
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("onboarding", "status", value)
	config.save(settings_path)
	if value == "pending":
		_guidance_dismissed.clear()
		config.set_value("onboarding", "dismissed", _guidance_dismissed)
		config.save(settings_path)
	_guidance_status = value
	_update_guidance()


func _build_guidance() -> void:
	_guide_outline = Panel.new()
	_guide_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guide_outline.add_theme_stylebox_override("panel", _style(Color.TRANSPARENT, GOLD, 9))
	_guide_outline.z_index = 7
	add_child(_guide_outline)
	_guide_outline.hide()
	_guide_card = PanelContainer.new()
	_guide_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guide_card.z_index = 8
	_guide_card.custom_minimum_size.x = 295
	_guide_card.add_theme_stylebox_override("panel", _style(Color("#152738"), GOLD, 10))
	add_child(_guide_card)
	_guide_panel = _inside(_guide_card, 12)
	_guide_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_guide_heading = _text(_guide_panel, "", 22, GOLD)
	_guide = _text(_guide_panel, "", 16, INK)
	_guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var actions := HBoxContainer.new()
	_guide_panel.add_child(actions)
	_button(actions, "Got it", _dismiss_guidance)
	_button(actions, "Skip guidance", func() -> void: _set_guidance("skipped"))
	var config := ConfigFile.new()
	config.load(settings_path)
	_guidance_dismissed = config.get_value("onboarding", "dismissed", PackedStringArray())
	_guide_panel.hide()
	_guide_card.hide()


func _dismiss_guidance() -> void:
	if not _guide_key in _guidance_dismissed:
		_guidance_dismissed.append(_guide_key)
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("onboarding", "dismissed", _guidance_dismissed)
	config.save(settings_path)
	_update_guidance()
	view.grab_focus()


func _update_guidance() -> void:
	if _guide_panel == null:
		return
	var shown := session != null and _game_page.visible and session.state.mode == LexifoldRunState.Mode.STANDARD and _guidance_status == "pending"
	shown = shown and session.state.phase == LexifoldRunState.Phase.PLAYING
	_guide_key = ""
	if shown:
		var state := session.state
		if state.board.size() == 0:
			if session.preview.valid():
				_guide_key = "confirm"
				_guide_heading.text = "Confirm your word"
				_guide.text = "Check the projected score, then Confirm to lock in the word."
				_guide_target = confirm_button
			else:
				_guide_key = "opening"
				_guide_heading.text = "Build through the centre"
				var instructions := "Move with the left stick and aim with the D-pad. On a cell, press A to open the rack, then press A to place a tile." if input_device == "controller" else (
					"Tap or drag a tile to the grid. Hold the selected cell to choose the writing direction." if input_device == "touch" else "The centre cell is selected. Type or drag tiles from the rack.")
				_guide.text = "Build words to meet your stage target. " + instructions
				_guide_target = view
		elif state.score_history.size() <= 1:
			_guide_key = "anchor"
			_guide_heading.text = "The plane rotated"
			_guide.text = "Reuse an existing letter to anchor your word. Use the slice arrows to reach another layer. The map previews the next plane."
			_guide_target = _plane_heading
		elif not "crosswords" in _guidance_dismissed:
			_guide_key = "crosswords"
			_guide_heading.text = "Check your crosswords"
			_guide.text = "Your main word needs 3 letters. Dictionary-valid crosses can have 2. Intersections create Junctions and Nexuses."
			_guide_target = _board_tools_button if _phone_layout else _preview_title
		elif state.roguelike and not "powers" in _guidance_dismissed:
			_guide_key = "powers"
			_guide_heading.text = "Spend Insight on Blessings"
			_guide.text = "Open Powers to inspect costs. Revelation searches for a legal placement. Confirmed use can raise its future cost."
			_guide_target = _powers_button
		elif not "navigation" in _guidance_dismissed:
			_guide_key = "navigation"
			_guide_heading.text = "Inspect the structure"
			_guide.text = "Drag open board space to orbit. Use two fingers to pan or pinch to zoom. Board tools opens the map and letter finder." if _phone_layout else "Use the camera presets and visibility buttons to inspect other layers. Find letter locates matching cubes."
			_guide_target = _preset_buttons[0]
		else:
			_guide_key = "progress"
			_guide_heading.text = "Meet the stage target"
			_guide.text = "The HUD tracks confirmed score and mastery. The numbered panel shows how many turns you have left."
			_guide_target = _hud
	shown = shown and not _guide_key in _guidance_dismissed
	_guide_panel.visible = shown
	_guide_card.visible = shown
	_guide_outline.visible = shown
	_layout_guidance()


func _layout_guidance() -> void:
	if _guide_card == null or not _guide_panel.visible:
		return
	var active := _game_page.visible and _can_camera() and not _settings_dialog.visible
	_guide_card.visible = active
	_guide_outline.visible = active
	if not active:
		return
	var target := _guide_target.get_global_rect()
	if _guide_target == view:
		var point := view.get_global_rect().position + view.screen_at(Vector3i.ZERO)
		target = Rect2(point - Vector2(18, 18), Vector2(36, 36))
	var local := target.position - global_position
	_guide_outline.position = local - Vector2(4, 4)
	_guide_outline.size = target.size + Vector2(8, 8)
	var card_size := _guide_card.get_combined_minimum_size()
	_guide_card.size = card_size
	var bounds := (size - card_size - Vector2(8, 8)).max(Vector2(8, 8))
	var candidates := [Vector2(local.x - card_size.x - 14, local.y - card_size.y * 0.45),
		Vector2(local.x + target.size.x + 14, local.y - card_size.y * 0.45),
		Vector2(local.x, local.y + target.size.y + 14), Vector2(local.x, local.y - card_size.y - 14)]
	var counter := Rect2(_turns_panel.global_position - global_position, _turns_panel.size)
	var reserve := Rect2()
	if _guide_target == view:
		var board := view.get_global_rect()
		reserve = Rect2(board.position.x - global_position.x, local.y - 20, board.size.x, target.size.y + 40)
	elif _guide_target == confirm_button:
		reserve = Rect2(_score_panel.global_position - global_position, _score_panel.size)
	var best := INF
	for proposed: Vector2 in candidates:
		var position_try := proposed.clamp(Vector2(8, 8), bounds)
		var box := Rect2(position_try, card_size)
		var overlap := box.intersection(Rect2(local, target.size).grow(6)).get_area() * 3.0
		if _turns_panel.visible:
			overlap += box.intersection(counter.grow(6)).get_area()
		if reserve.has_area():
			overlap += box.intersection(reserve).get_area()
		if _mobile_layout:
			var rack_area := Rect2(_rack_panel.global_position - global_position, _rack_panel.size)
			overlap += 3.0 * box.intersection(rack_area.grow(4)).get_area()
		var penalty := overlap + position_try.distance_to(proposed)
		if penalty < best:
			best = penalty
			_guide_card.position = position_try


func _update_turns_panel() -> void:
	if _turns_panel == null or session == null:
		return
	var state := session.state
	var allowance := session.run.stage_allowance()
	_turns_panel.visible = _game_page.visible and state.mode == LexifoldRunState.Mode.STANDARD and state.phase == LexifoldRunState.Phase.PLAYING
	if _turns_panel.visible:
		_turns_panel.present(maxi(0, allowance - session.run.stage_turn()), allowance, _reduced_motion)


func _refresh() -> void:
	_update_guidance()
	if _scoring or session == null or not _game_page.visible:
		return
	var animate := _animate_from >= 0 and _animate_from != session.plane()
	if animate:
		_audio.cue("rotation")
		_rotation_caption = "%s → %s" % [_plane(_animate_from), _plane(session.plane())]
	if _previous_board_size <= 0 and session.state.board.size() > 0:
		view.angled = true
	_previous_board_size = session.state.board.size()
	_animate_from = -1
	view.present(session, animate)
	minimap.rotation_from = LexifoldSpatialView.construction_basis(session.plane(), false)
	minimap.rotation_to = LexifoldSpatialView.construction_basis(
		session.state.turn.next_plane(_rules), false)
	minimap.present(session)
	_refresh_letter_finder()
	if not view.busy:
		_rotation_caption = ""
	var plane := session.plane()
	var normal: int = LexifoldGrid.SLICE_NORMALS[plane]
	var state := session.state
	_insight_label.get_parent().visible = state.roguelike
	_insight_label.text = "Insight %d/%d" % [state.insight, state.insight_capacity]
	_powers_button.text = "Powers · %d" % state.boons.size()
	if "amplification" in state.used_blessings:
		_powers_button.text += " · ×2"
		_powers_button.tooltip_text = "Amplification armed"
	else:
		_powers_button.tooltip_text = "Inspect Boons and activate Blessings"
	var ended := state.phase != LexifoldRunState.Phase.PLAYING
	var editable := not ended and view.can_pick_plane() and not view.busy
	var has_draft := not session.draft.placements.is_empty()
	var slices := state.board.occupied_slices(plane)
	var slice_index := slices.find(session.draft.slice)
	var remaining := _rules.number("practice_turn_cap") - state.turn.index
	_stage_meter.visible = state.mode == LexifoldRunState.Mode.STANDARD
	_crown_icon.visible = state.roguelike
	_stage_event.visible = false
	_set_urgency(0)
	if state.mode == LexifoldRunState.Mode.STANDARD:
		_update_stage_meter(ended, has_draft)
	else:
		_hud.text = "Practice   |   %d turns left" % remaining if not ended else "Practice complete"
	_score_total.text = Score.format(state.total_score)
	_score_total.tooltip_text = str(state.total_score)
	_result_actions.visible = ended
	_show_summary_button.visible = state.mode == LexifoldRunState.Mode.STANDARD and state.phase in [LexifoldRunState.Phase.WON, LexifoldRunState.Phase.LOST, LexifoldRunState.Phase.ABANDONED, LexifoldRunState.Phase.RETIRED]
	_report_result_button.visible = ended
	_continue_stage_button.visible = state.phase == LexifoldRunState.Phase.STAGE_RESULT
	_restart_result_button.visible = not _continue_stage_button.visible
	_restart_result_button.text = "Replay seed" if state.mode == LexifoldRunState.Mode.STANDARD else "Restart"
	_new_run_button.visible = ended and state.mode == LexifoldRunState.Mode.STANDARD and not _continue_stage_button.visible
	_details_button.visible = _compact_layout and not ended
	if ended:
		_set_details_visible(true)
	confirm_button.visible = not ended
	_set_score_tier(score_tier(session.preview.total) if not ended and session.preview.valid()
		and session.word_error.is_empty() else 0)
	var fixed_axis := _axis(normal).to_lower()
	_plane_heading.text = "%s · %s=%d   %d/%d   Next %s" % [
		_plane(plane), fixed_axis, session.draft.slice, slice_index + 1,
		slices.size(), _plane(state.turn.next_plane(_rules))]
	if not _rotation_caption.is_empty():
		_plane_heading.text = "Rotating  " + _rotation_caption
	_slice_previous.tooltip_text = "Slice %s=%d ([)" % [fixed_axis, slices[slice_index - 1]] if slice_index > 0 else "No previous occupied slice"
	_slice_next.tooltip_text = "Slice %s=%d (])" % [fixed_axis, slices[slice_index + 1]] if slice_index + 1 < slices.size() else "No next occupied slice"
	_map_title.text = "Up next %s" % _plane(state.turn.next_plane(_rules))
	
	_map_next.text = "Active" if minimap.next_slice else "Next"
	_slice_previous.disabled = view.busy or has_draft or slice_index <= 0
	_slice_next.disabled = view.busy or has_draft or slice_index >= slices.size() - 1
	_axis_button.text = ("%s%s  Direction" if input_device in ["controller", "touch"] else "%s%s  Tab") % ["+" if session.entry_sign > 0 else "-", _axis(session.entry_axis())]
	_axis_button.disabled = not editable
	for index in _preset_buttons.size():
		_preset_buttons[index].highlighted = index == view.preset_index()
		_preset_buttons[index].queue_redraw()
	_undo_button.disabled = not editable or not session.can_undo()
	_clear_button.disabled = not editable or (not has_draft and _active_hint() == null)
	_pass_button.disabled = not editable or has_draft
	_exchange_button.disabled = not editable or has_draft or session.run.exchanges_left() == 0
	_nudge_left.disabled = not editable or session.rack_order.find(session.selected_id) <= 0
	var order_index := session.rack_order.find(session.selected_id)
	_nudge_right.disabled = not editable or order_index < 0 or order_index >= session.rack_order.size() - 1
	_pointer_line.text = "Choose a construction preset to place" if not view.can_pick_plane() else (
		str(session.cursor) + _cell_status() if _developer and view.coordinate_labels else
		("Type or drag tiles" if session.cursor_selected else "Select a starting cell"))

	var capacity := _rules.rack_capacity(state)
	_rack_title.text = "Rack · %d/%d" % [state.rack.tiles.size(), capacity]
	_update_rack(editable)
	_show_preview(ended, has_draft)
	_touch_status.text = _status.text
	_show_progress()
	_update_boon_strip()
	_update_hint_ui()


func _draw_crown() -> void:
	var points := PackedVector2Array([Vector2(2, 4), Vector2(8, 9), Vector2(14, 1),
		Vector2(20, 9), Vector2(26, 4), Vector2(23, 16), Vector2(5, 16)])
	var palette := [Color("#496068"), Color("#d29363"), Color("#d3e4eb"), Color("#ffcf6b")]
	_crown_icon.draw_colored_polygon(points, palette[_crown_rank])
	_crown_icon.draw_line(Vector2(5, 18), Vector2(23, 18), palette[_crown_rank], 2.0)
	for index in _crown_rank:
		_crown_icon.draw_circle(Vector2(9 + 5 * index, 13), 1.3, Color("#263139"))


func _update_stage_meter(ended: bool, has_draft: bool) -> void:
	var score: Variant = session.state.stage_score
	var target: Variant = session.run.stage_target()
	var remaining := maxi(0, session.run.stage_allowance() - session.run.stage_turn())
	var turn_label := "1 turn left" if remaining == 1 else "%d turns left" % remaining
	_hud.text = "Stage %s   |   %s\nStage score %s / %s" % [
		_stage_position(session.state.stage_index + 1), turn_label, Score.format(score), Score.format(target)]
	var can_project := not ended and has_draft and session.word_error.is_empty() and session.preview.valid()
	var projected: Variant = Score.add(score, session.preview.total) if can_project else score
	var maximum: Variant = _rules.mastery_threshold(target, 3) if session.state.roguelike else target
	if Score.compare(maximum, 0) <= 0:
		maximum = 1
	if maximum is int and projected is int and score is int:
		_stage_projected.max_value = maximum
		_stage_confirmed.max_value = maximum
		_stage_projected.value = projected
		_stage_confirmed.value = score
	else:
		_stage_projected.max_value = 1000
		_stage_confirmed.max_value = 1000
		_stage_projected.value = _score_meter_value(projected, maximum)
		_stage_confirmed.value = _score_meter_value(score, maximum)
	_stage_event.visible = true
	_hud.tooltip_text = "%s · %s confirmed points" % [["Easy", "Normal", "Hard"][session.state.difficulty], str(score)]
	if can_project:
		_hud.tooltip_text += " · %s with this draft" % str(projected)
	if session.state.roguelike and Score.compare(target, 0) > 0:
		var tier := _rules.mastery(score, target)
		_crown_rank = tier
		_crown_icon.queue_redraw()
		var projected_tier := _rules.mastery(projected, target)
		_stage_event.text = _crown_text[tier] + " · %s%%" % _score_percent(score, target)
		if tier < 3:
			_stage_event.text += " · %s to %s" % [
				Score.format(Score.subtract(_rules.mastery_threshold(target, tier + 1), score)), ["Bronze", "Silver", "Gold"][tier]]
		if projected_tier > tier:
			_hud.tooltip_text += " · Draft reaches " + _crown_text[projected_tier]
			_stage_event.text += " · Draft → " + ["", "Bronze", "Silver", "Gold"][projected_tier]
	elif Score.compare(score, target) >= 0:
		_stage_event.text = "✓ Target achieved"
	elif Score.compare(projected, target) >= 0:
		_stage_event.text = "Draft reaches target"
	else:
		_stage_event.text = "%s points needed" % Score.format(Score.subtract(target, score))

	var rank := 0
	if not ended and session.state.phase == LexifoldRunState.Phase.PLAYING and Score.compare(score, target) < 0 and remaining > 0:
		rank = 2 if remaining <= URGENCY_CONFIG.critical_turns else (1 if remaining <= URGENCY_CONFIG.warning_turns else 0)
	if rank > 0:
		_stage_event.text = ("%s · %s points needed" % ["! Final Turn" if rank == 2 else "! Stage at Risk", Score.format(Score.subtract(target, score))])
		if can_project and Score.compare(projected, target) >= 0:
			_stage_event.text += " · Draft reaches target"
	_set_urgency(rank)
	_update_turns_panel()


func _set_urgency(rank: int) -> void:
	_urgency_rank = rank
	_hud.add_theme_font_size_override("font_size", 19 if rank == 2 else 17)
	_stage_event.add_theme_font_size_override("font_size", 16 if rank > 0 else 13)
	_urgency_style.border_color = Color("#ff9f83") if rank else Color.TRANSPARENT
	_hud.scale = Vector2.ONE


func _animate_urgency(delta: float) -> void:
	if _urgency_rank == 0 or _reduced_motion or _suspended:
		_hud.scale = Vector2.ONE
		if _urgency_rank > 0:
			_urgency_style.border_color.a = 1.0
		return
	_urgency_time += delta
	var wave := 0.5 + 0.5 * sin(TAU * _urgency_time / URGENCY_CONFIG.pulse_period)
	_urgency_style.border_color.a = lerpf(0.52, 1.0, wave)
	_hud.pivot_offset = Vector2(0, _hud.size.y * 0.5)
	var amount: float = URGENCY_CONFIG.critical_scale if _urgency_rank == 2 else URGENCY_CONFIG.warning_scale
	_hud.scale = Vector2.ONE * (1.0 + amount * wave)


func _set_fullscreen(value: bool) -> void:
	_display_preferences.set_fullscreen(value)
	if _display_choice != null:
		_display_choice.select(int(_display_preferences.fullscreen()))


func _update_rack(editable: bool) -> void:
	var shown_order := session.rack_insertion(_rack_drag_id, _rack_drag_slot)
	for index in rack_buttons.size():
		var button := rack_buttons[index]
		button.visible = index < session.rack_order.size()
		if not button.visible:
			continue
		var id := shown_order[index]
		button.insertion = index == _rack_drag_slot
		var tile := session.state.rack.tile_by_id(id)
		button.enchanted = tile != null and not tile.enchantment_id.is_empty()
		var held := session.reserved(id)
		var selected := session.selected_id == id
		button.tile_id = id
		button.face = "?" if tile.is_blank else tile.letter
		if tile.instance_id == session.state.hoarder_tile_id:
			button.face += "◇"
		button.points = tile.current_value()
		button.show_value = _show_values
		button.selected = selected
		button.reserved = held
		button.disabled = not editable or held
		button.queue_redraw()
		button.tooltip_text = "%d · %s%s" % [index + 1, "Blank" if tile.is_blank else tile.letter,
			" · reserved in draft" if held else (" · selected" if selected else "")]
		if button.enchanted:
			var key := String(tile.enchantment_id)
			button.tooltip_text += "\n%s · %s" % [_effect_name(key), _rules.roguelike.enchantments.get(key, "")]
		button.add_theme_stylebox_override("normal", _style(MINT if selected else PAPER,
			Color("#83d0b9") if selected else Color("#bdab8c"), 6))
		button.add_theme_stylebox_override("hover", _style(Color("#fff0d7"), MINT, 6))
		button.add_theme_stylebox_override("pressed", _style(Color("#99d3bf"), MINT, 6))
		button.add_theme_stylebox_override("disabled", _style(Color("#2d4147"), Color("#4b6669"), 6))
	_update_rack_focus()


func _continue_standard_stage() -> void:
	if not _can_interact():
		return
	if session.continue_stage():
		view.grab_focus()
	elif session.run.checkpoint_error != OK:
		_show_checkpoint_failure()


func _show_preview(ended: bool, has_draft: bool) -> void:
	_preview.clear()
	_preview_title.text = "Move preview"
	if ended:
		_preview_title.text = "Session summary"
		_status.text = "Practice complete"
		if session.state.mode == LexifoldRunState.Mode.STANDARD:
			var phase := session.state.phase
			var target: Variant = session.run.stage_target()
			var qualified := Score.compare(session.state.stage_score, target) >= 0
			_preview_title.text = "Stage result" if phase == LexifoldRunState.Phase.STAGE_RESULT else "Run summary"
			match phase:
				LexifoldRunState.Phase.ABANDONED: _status.text = "Run abandoned"
				LexifoldRunState.Phase.RETIRED: _status.text = "Run retired"
				LexifoldRunState.Phase.WON: _status.text = "Victory"
				LexifoldRunState.Phase.LOST: _status.text = "Defeat"
				_: _status.text = "Target met" if qualified else ("Failsafe used" if session.state.stage_saved else "Target missed")
			_continue_stage_button.text = "Next stage" if (qualified or session.state.stage_saved) and session.run.has_next_stage() else "View result"
			_preview.add_text("Stage %d   |   %s / %s points\n%s difficulty\n" % [
				session.state.stage_index + 1, Score.format(session.state.stage_score), Score.format(target),
				["Easy", "Normal", "Hard"][session.state.difficulty]])
			var difference: Variant = Score.subtract(session.state.stage_score, target) if qualified else Score.subtract(target, session.state.stage_score)
			_preview.add_text("%d turns used · %s point %s\n" % [
				session.run.stage_turn(), Score.format(difference), "surplus" if qualified else "shortfall"])
			if phase == LexifoldRunState.Phase.STAGE_RESULT:
				var placements := 0
				var first_turn := session.state.turn.index - session.run.stage_turn()
				for record in session.state.score_history:
					if record.turn >= first_turn and not record.events.is_empty():
						placements += 1
				_preview.add_text("%d placements · %d passes\n" % [placements, session.run.stage_turn() - placements])
		_status.modulate = MINT
		var stats := session.summary()
		if session.state.mode == LexifoldRunState.Mode.STANDARD:
			_preview.add_text("Stages cleared %s · Longest word %s\n" % [
				_stage_position(stats.stages),
				stats.longest if not stats.longest.is_empty() else "—"])
		_preview.add_text(("Final score %s   |   %d turns\nWords %d   |   Best move +%s\n%d cubes   |   %d Junctions   |   %d Nexuses\nSeed %d\n\nInspect the completed board anytime." % [
			Score.format(stats.score), stats.turns, stats.words, Score.format(stats.best), stats.cubes, stats.junctions, stats.nexuses, stats.seed]))
		return
	if not session.word_error.is_empty():
		_status.text = session.word_error
		_status.modulate = GOLD
		return
	if not has_draft:
		_status.text = "Ready to place" if _notice.is_empty() else _notice
		_status.modulate = MINT
		if session.state.board.size() == 0:
			_preview.add_text("Build through (0, 0, 0).\nChoose an empty cell, then choose a rack tile.")
		else:
			_preview.add_text("Reuse a placed cube in the primary word.\nSelect an anchor or choose an empty start cell.")
		_preview.add_text("\n\n◇◇ Junction     ◇◇◇ Nexus")
		return
	var result := session.preview
	var incomplete := _only_incomplete(result)
	if result.valid():
		_status.text = ("✓ +%s" if str(result.total).length() >= 9 else "✓ Valid · +%s") % Score.format(result.total)
	else:
		_status.text = "… Incomplete" if incomplete else "× Cannot confirm"
	if not _notice.is_empty() and (_notice.begins_with("Confirm or clear") or _notice.begins_with("Keep the draft")):
		_status.text = _notice
	_status.modulate = MINT if result.valid() else GOLD
	if result.primary != null:
		_preview.add_text("Primary   %s  +%s\n" % [result.primary.spelling, _axis(result.primary.axis)])
	for word in result.changed_runs:
		if word != result.primary:
			_preview.add_text("Crossword   %s  +%s\n" % [word.spelling, _axis(word.axis)])
	_preview.add_text("\n")
	if not result.valid():
		for message in validation_messages(result):
			_preview.add_text("• %s\n" % message)
		return
	for event in result.score_events:
		var description: String = {
			&"word": "Word score", &"length": "Length bonus", &"rack_clearance": "Rack clearance",
			&"junction": "◇◇ Junction", &"nexus": "◇◇◇ Nexus",
		}.get(event.kind, "Score")
		if event.has("label"):
			description = event.label
		if event.has("word"):
			description = event.word
		if not event.get("sources", []).is_empty():
			description += " · " + ", ".join(event.sources)
		if event.kind == &"effect_detail":
			_preview.add_text("  %s (included)\n" % description)
			continue
		if event.has("cell"):
			description += " %s" % str(event.cell)
		_preview.add_text("%s   +%s\n" % [description, Score.format(event.points)])
	for resource in result.resource_events:
		_preview.add_text("%s · +%d Insight\n" % [_effect_name(resource.cause), resource.amount])


func _only_incomplete(result: LexifoldMoveEvaluation) -> bool:
	for issue in result.errors:
		if issue.code not in [Codes.PRIMARY_TOO_SHORT, Codes.ORIGIN_REQUIRED, Codes.ANCHOR_REQUIRED, Codes.GAP]:
			return false
	return true


func validation_messages(result: LexifoldMoveEvaluation) -> PackedStringArray:
	var messages := PackedStringArray()
	for issue in result.errors:
		var message := _issue(issue)
		if message not in messages:
			messages.append(message)
	return messages


func _issue(issue: LexifoldMoveEvaluation.Issue) -> String:
	match issue.code:
		Codes.INVALID_WORD:
			if issue.word == session.preview.primary and session.draft.reading_sign != 0:
				return "%s is not in the accepted word list." % issue.word.spelling
			return "Neither reading of %s is in the accepted word list." % issue.word.spelling
		Codes.PRIMARY_TOO_SHORT:
			return "Build a primary word with at least %d letters." % _rules.primary_minimum(session.state)
		Codes.ORIGIN_REQUIRED:
			return "The first word must include the origin."
		Codes.ANCHOR_REQUIRED:
			return "Reuse a placed cube on the same physical line. Letters on other slices may only look connected."
		Codes.GAP:
			return "Fill the gap before confirming."
		Codes.NON_COLLINEAR:
			return "Place the new cubes on one straight row or column."
		Codes.OUTSIDE_SLICE, Codes.INVALID_SLICE:
			return "Place within the selected construction slice."
		Codes.WRONG_AXIS:
			return "Choose a direction on the active plane."
		Codes.OCCUPIED_CELL, Codes.DUPLICATE_CELL:
			return "That cell already contains a cube."
		Codes.INVALID_BLANK:
			return "Assign the blank a letter from A to Z."
		Codes.DUPLICATE_TILE, Codes.TILE_NOT_IN_RACK:
			return "Use each available rack tile only once."
		_:
			return "Refresh the draft before confirming."


func _cell_status() -> String:
	if session.provisional_at(session.cursor) != null:
		return " · provisional"
	if session.state.board.occupied(session.cursor):
		return " · occupied"
	return " · start selected" if session.cursor_armed else ""


func _choose_cell(cell: Vector3i) -> void:
	if not _can_interact():
		return
	view.grab_focus()
	_notice = ""
	if session.provisional_at(cell) != null:
		session.remove_at(cell)
	elif session.state.board.occupied(cell):
		if not session.select_anchor(cell):
			_notice = "Confirm or clear your draft before changing slices."
			_refresh()
			return
	elif not view.can_pick_plane():
		return
	elif session.selected_id != 0:
		_place_id(session.selected_id, cell)
	else:
		session.focus_cell(cell, true)


func _rack_clicked(slot: int) -> void:
	if not _can_edit() or slot >= session.rack_order.size():
		return
	var id := session.rack_order[slot]
	if session.reserved(id):
		return
	if session.cursor_armed:
		_place_id(id, session.cursor)
	else:
		session.select_tile(id)


func _drop_on_board(data: Dictionary, cell: Vector3i) -> void:
	if not _can_edit():
		return
	if data.has("source"):
		session.relocate(data.lexifold_tile, data.source, cell)
	else:
		_place_id(data.lexifold_tile, cell)


func _rack_slot_at(point: Vector2) -> int:
	if not _rack_panel.get_global_rect().has_point(point):
		return -1
	var closest := -1
	var distance := INF
	for index in rack_buttons.size():
		if not rack_buttons[index].visible:
			continue
		var delta := point.distance_to(rack_buttons[index].get_global_rect().get_center())
		if delta < distance:
			closest = index
			distance = delta
	return closest


func _drop_reorder(point: Vector2, id: int) -> void:
	if _can_edit():
		var destination := _rack_slot_at(point)
		_rack_drag_id = 0
		_rack_drag_slot = -1
		if session.move_rack_tile(id, destination):
			_audio.cue("reorder")
		_update_rack(true)


func _track_rack_drag() -> void:
	var id := 0
	var slot := -1
	var data: Variant = get_viewport().gui_get_drag_data()
	if _can_edit() and LexifoldRackDropZone.is_rack_drag(data):
		slot = _rack_slot_at(get_global_mouse_position())
		id = data.lexifold_tile
	if id != _rack_drag_id or slot != _rack_drag_slot:
		_rack_drag_id = id
		_rack_drag_slot = slot
		_update_rack(_can_edit())


func _drop_on_rack(cell: Vector3i, id: int) -> void:
	if _can_edit() :
		var placement := session.provisional_at(cell)
		if placement != null and placement.tile_id == id:
			session.remove_at(cell)
			_audio.cue("remove")


func _place_id(id: int, cell: Vector3i) -> void:
	var tile := session.state.rack.tile_by_id(id)
	if tile.is_blank:
		_pending_blank_id = id
		_pending_blank_cell = cell
		_blank_input.clear()
		var use_picker := input_device in ["touch", "controller"]
		_blank_input.visible = not use_picker
		_blank_choice.visible = use_picker
		_assign.dialog_text = "Choose a letter." if use_picker else "Enter one letter from A to Z."
		_assign.popup_centered(Vector2i(300, 145))
		if use_picker:
			_blank_choice.select(0)
			_blank_input.text = "A"
			_blank_choice.grab_focus.call_deferred()
		else:
			_blank_input.grab_focus()
	else:
		_notice = ""
		if session.place(id, cell):
			_audio.cue("place")


func _apply_blank() -> void:
	var letter := _blank_input.text.strip_edges().to_upper()
	if _pending_blank_id != 0 and letter.length() == 1 and LexifoldLexicon.ascii_letters(letter):
		_notice = ""
		session.place(_pending_blank_id, _pending_blank_cell, letter)
	elif _pending_blank_id != 0:
		_notice = "Blank needs one letter from A to Z."
	_pending_blank_id = 0
	_refresh()
	view.grab_focus()


func _slice_step(direction: int) -> void:
	if _can_interact():
		session.step_slice(direction)


func _change_axis() -> void:
	if _can_edit():
		session.choose_axis()


func _toggle_overview() -> void:
	if _can_camera():
		_finish_scoring()
		view.toggle_overview()
		_refresh()


func _toggle_angle() -> void:
	if _can_camera():
		_finish_scoring()
		view.toggle_angle()
		_refresh()


func _fit_view() -> void:
	if _can_interact():
		view.recenter()


func _inspect_engine() -> void:
	if OS.has_feature("closed_alpha") or not _developer or not _can_interact():
		return
	var state := session.state
	var lines := PackedStringArray()
	lines.append("Seed %d | Revision %d | Turn %d | Stage %d" % [
		state.seed, state.revision, state.turn.index, state.stage_index])
	lines.append("Draw RNG %d | Reward RNG %d | %d recipes | Next ID %d" % [
		state.draw_rng.state, state.reward_rng.state, state.bag.remaining_recipes.size(), state.next_tile_id])
	lines.append("Plane %s | Slice %d | Axis +%s | Anchor %s" % [
		_plane(session.plane()), session.draft.slice, _axis(session.draft.axis), str(session.anchor)])
	lines.append("Rack IDs %s | Total %d | Stage score %d" % [
		str(session.rack_order), state.total_score, state.stage_score])
	lines.append("")
	for placement in session.draft.placements:
		lines.append("Draft %s: ID %d (%s)" % [str(placement.cell), placement.tile_id, placement.blank_letter])
	for issue in session.preview.errors:
		lines.append("Issue %s: %s" % [Codes.keys()[issue.code], _issue(issue)])
	for cell in state.board.sorted_cells():
		var tile := state.board.tile_at(cell)
		lines.append("%s: %s#%d | value %d | axes %d | mask %d" % [
			str(cell), tile.letter, tile.instance_id, tile.printed_value,
			state.board.axis_count(cell), tile.milestone_mask])
	if not state.diagnostics.is_empty():
		lines.append("")
		lines.append("Solver nodes %d · verified %d · %d μs" % [
			_availability.get("nodes", 0), _availability.get("validated", 0), _availability.get("elapsed_us", 0)])
		lines.append("Local action journal")
		lines.append(JSON.stringify(state.diagnostics, "  "))
	_inspect_text.text = "\n".join(lines)
	_inspect.popup_centered()


func _undo() -> void:
	if _can_edit():
		session.undo()


func _clear() -> void:
	if _active_hint() != null and _can_interact():
		_hint_visible = false
		_refresh()
		return
	if _can_edit():
		_notice = ""
		session.clear()


func _shuffle() -> void:
	if _can_interact() and session.state.phase == LexifoldRunState.Phase.PLAYING:
		session.shuffle_rack()
		_audio.cue("shuffle")


func _reorder(direction: int) -> void:
	if _can_edit():
		session.reorder_selected(direction)


func _exchange() -> void:
	if not _can_edit() or not session.draft.placements.is_empty() or session.run.exchanges_left() == 0:
		return
	for old_option in _exchange_options.get_children():
		_exchange_options.remove_child(old_option)
		old_option.queue_free()
	for id in session.rack_order:
		var tile := session.state.rack.tile_by_id(id)
		var option := CheckButton.new()
		option.text = "?" if tile.is_blank else tile.letter
		if not tile.enchantment_id.is_empty():
			option.text += " · loses " + _effect_name(String(tile.enchantment_id))
		option.custom_minimum_size.y = 44
		option.button_pressed = id == session.selected_id
		option.set_meta("tile_id", id)
		option.toggled.connect(func(_pressed: bool) -> void: _update_exchange_button())
		_exchange_options.add_child(option)
	_update_exchange_button()
	_exchange_dialog.popup_centered(Vector2i(460, 165))


func _update_exchange_button() -> void:
	_exchange_dialog.get_ok_button().disabled = _exchange_ids().is_empty()


func _exchange_ids() -> Array[int]:
	var ids: Array[int] = []
	for option: CheckButton in _exchange_options.get_children():
		if option.button_pressed:
			ids.append(option.get_meta("tile_id"))
	return ids


func _apply_exchange() -> void:
	var ids := _exchange_ids()
	_notice = "Exchanged %d rack tile%s." % [ids.size(), "" if ids.size() == 1 else "s"]
	if not session.exchange(ids):
		if session.run.checkpoint_error != OK:
			_show_checkpoint_failure()
			return
		_notice = ""
		_refresh()


func _score_percent(score: Variant, target: Variant) -> String:
	return Score.format(Score.divide(Score.multiply(score, 100), target)) if Score.compare(target, 0) > 0 else "0"


func _score_meter_value(score: Variant, maximum: Variant) -> int:
	if Score.compare(score, maximum) >= 0:
		return 1000
	return int(Score.divide(Score.multiply(score, 1000), maximum))


func score_tier(points: Variant) -> int:
	if session != null and _rules.is_infinite() and session.state.stage_index >= 8:
		var allowance := session.run.stage_allowance()
		var expected: Variant = Score.divide(session.run.stage_target(), allowance, true)
		var relative: Variant = Score.divide(Score.multiply(points, 100), expected)
		var relative_tier := 0
		for percent in [75, 130, 220, 400]:
			relative_tier += int(Score.compare(relative, percent) >= 0)
		return relative_tier
	var tier := 0
	for threshold in _score_config.thresholds:
		if Score.compare(points, int(threshold)) >= 0:
			tier += 1
	return tier


func _set_score_tier(tier: int) -> void:
	if _score_tier != tier:
		_score_clock = 0.0
	_score_tier = tier
	_update_score_effect(0.0)


func _update_score_effect(delta: float) -> void:
	_score_clock += delta
	var wave := (1.0 + sin(_score_clock * 7.0)) * 0.5 if not _reduced_motion else 0.5
	var compact := _status.text.contains("× 10")
	var pulse := float(_score_config.pulse[_score_tier])
	var scale_amount := 1.0 + pulse * wave * (0.45 if compact else 1.0) if not _reduced_motion else 1.0
	_status.pivot_offset = _status.size * Vector2(0, 0.5)
	var font_size := int(_score_config.preview_font[_score_tier])
	_status.add_theme_font_size_override("font_size", mini(font_size, 23) if compact else font_size)
	_status.scale = Vector2.ONE * scale_amount
	_status.rotation = deg_to_rad(float(_score_config.sway[_score_tier]) * sin(_score_clock * 10.0)) if not _reduced_motion else 0.0
	var glow := float(_score_config.glow[_score_tier]) * (0.65 + wave * 0.35)
	var accent := Color("#eeb762")
	confirm_button.self_modulate = Color.WHITE.lerp(accent, glow)
	var title_color := INK.lerp(accent, glow * 3.0)
	_preview_title.add_theme_color_override("font_color", title_color)
	_status.add_theme_color_override("font_shadow_color", Color(1, 0.68, 0.27, glow * 2.0))
	_status.add_theme_constant_override("shadow_outline_size", mini(_score_tier, 2))
	if _score_tier >= 4:
		_status.modulate = Color("#ffd490")
	_score_accent.visible = int(_score_config.particles[_score_tier]) > 0
	if _score_accent.visible:
		_score_accent.queue_redraw()


func _draw_score_accent() -> void:
	var time := 0.0 if _reduced_motion else _score_clock
	var count := int(_score_config.particles[_score_tier])
	var energy := _score_tier >= int(_score_config.energy_tier)
	var center := _score_accent.size * Vector2(0.5, 0.86)
	for index in count:
		var phase := fposmod(float(index) * 0.31 + time * 0.58, 1.0)
		var offset := (float(index) - float(count - 1) / 2.0) * 8.0
		var point := center + Vector2(offset + sin(time * 2.0 + index) * 4.0,
			-phase * 14.0)
		var ink := Color(1.0, 0.67 + phase * 0.24, 0.25, 0.35 + phase * 0.48)
		if energy:
			_score_accent.draw_colored_polygon(PackedVector2Array([
				point + Vector2(-3, 2), point + Vector2(-1, -5),
				point + Vector2(1, -2), point + Vector2(4, 2)]), ink)
		else:
			_score_accent.draw_circle(point, 1.7, ink)




func _confirm() -> void:
	if _active_hint() != null:
		_adopt_hint()
		return
	if not _can_edit():
		return
	var placed_cells: Array[Vector3i] = []
	for placement in session.draft.placements:
		placed_cells.append(placement.cell)
	var score_before: Variant = session.state.total_score
	var stage_before: Variant = session.state.stage_score
	_animate_from = session.plane()
	_scoring = true
	session.run.elapsed_turn_ms = _active_turn_ms if DisplayServer.get_name() != "headless" else -1
	var result := session.confirm()
	if result == null or not result.valid():
		_animate_from = -1
		_finish_scoring()
		if session.run.checkpoint_error != OK:
			_show_checkpoint_failure()
		_audio.cue("invalid")
		return
	_notice = "%s scored +%s" % [result.primary.spelling, Score.format(result.total)]
	_flash_boons(result)
	var cue := "confirm"
	for event in result.score_events:
		if event.kind == &"nexus":
			cue = "nexus"
			break
		if event.kind == &"junction":
			cue = "junction"
	_audio.cue(cue if cue != "confirm" or score_tier(result.total) < 2 else "high_score")
	var target: Variant = session.run.stage_target()
	var mastery_tier := result.mastery
	_target_crossed = mastery_tier > _rules.mastery(stage_before, target) if session.state.roguelike else (
		Score.compare(target, 0) > 0 and Score.compare(stage_before, target) < 0 and Score.compare(session.state.stage_score, target) >= 0)
	if _target_crossed:
		if cue == "confirm":
			_audio.cue("mastery")
		_update_stage_meter(false, false)
		_stage_event.text = ["", "★ BRONZE · TARGET ACHIEVED", "✦ SILVER MASTERY", "✦✦ GOLD MASTERY"][mastery_tier] if session.state.roguelike else "★ TARGET ACHIEVED"
	if _reduced_motion:
		_finish_scoring()
		return
	view.settle_tiles(placed_cells)
	view.busy = true
	confirm_button.disabled = true
	_plane_heading.text = "Rotating  %s %s %s" % [_plane(_animate_from), String.chr(8594), _plane(session.plane())]
	var contributions := PackedStringArray()
	for event in result.score_events:
		var label := ""
		match event.kind:
			&"word":
				label = ("Primary " if event.primary else "Crossword ") + event.word
			&"junction": label = "Junction"
			&"nexus": label = "Nexus"
			_: label = String(event.get("label", String(event.kind).capitalize()))
		if not event.get("sources", []).is_empty():
			label += " · " + ", ".join(event.sources)
		contributions.append("  %s (included)" % label if event.kind == &"effect_detail" else "%s +%s" % [label, Score.format(event.points)])
	for resource in result.resource_events:
		contributions.append("%s · +%d Insight" % [_effect_name(resource.cause), resource.amount])
	_status.text = "Awarded +%s" % Score.format(result.total)
	_preview.clear()
	_preview.add_text("\n".join(contributions))
	_score_flight.text = "%s +%s" % ["✦" if cue == "nexus" else ("◇" if cue == "junction" else ""), Score.format(result.total)]
	_score_flight.reset_size()
	_score_flight.position = _status.get_global_rect().position
	_score_flight.modulate.a = 1.0
	_score_flight.show()
	_score_tween = create_tween().set_parallel()
	var tier := score_tier(result.total)
	var duration := float(_score_config.transfer_seconds) + float(_score_config.transfer_bonus_seconds[tier])
	_score_total.pivot_offset = _score_total.size * 0.5
	_score_tween.tween_method(func(progress: float) -> void:
		var fraction := roundi(1000 * smoothstep(0.45, 1.0, progress))
		var displayed: Variant = Score.add(score_before, Score.divide(Score.multiply(result.total, fraction), 1000))
		_score_total.text = Score.format(displayed)
		_score_total.scale = Vector2.ONE * (1.0 + float(_score_config.receive_pulse) * sin(PI * smoothstep(0.45, 1.0, progress))),
		0.0, 1.0, duration)
	for cube in view.provisional.get_children():
		_score_tween.tween_property(cube, "scale", Vector3.ONE, duration).set_trans(Tween.TRANS_QUAD)
	_score_tween.tween_property(_score_flight, "position", _score_total.get_global_rect().position, duration)
	_score_tween.tween_property(_score_flight, "modulate:a", 0.25, duration)
	if _target_crossed:
		_stage_event.pivot_offset = Vector2(0, _stage_event.size.y * 0.5)
		_score_tween.tween_method(func(progress: float) -> void:
			_stage_event.scale = Vector2.ONE * (1.0 + (0.25 + 0.07 * mastery_tier) * sin(PI * progress)),
			0.0, 1.0, duration)
	_score_tween.finished.connect(_finish_scoring)


func _finish_scoring(refresh: bool = true) -> void:
	if not _scoring:
		return
	if _score_tween != null and _score_tween.is_running():
		_score_tween.kill()
	_scoring = false
	_score_flight.hide()
	_score_total.scale = Vector2.ONE
	_stage_event.scale = Vector2.ONE
	_target_crossed = false
	view.busy = false
	if refresh:
		_refresh()


func _show_powers() -> void:
	if not _can_interact() or not session.state.roguelike:
		return
	for child in _powers_box.get_children():
		_powers_box.remove_child(child)
		child.queue_free()
	var state := session.state
	_text(_powers_box, "Insight %d / %d" % [state.insight, state.insight_capacity], 22, MINT)
	if not _mobile_layout and not state.boons.is_empty():
		var names := PackedStringArray()
		for id in state.boons:
			names.append(_effect_name(id))
		_text(_powers_box, "Owned Boons · " + ", ".join(names), 14, INK).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for action in ["mirror", "assimilation"]:
		if action in state.boons:
			var target_button := _button(_powers_box, "Choose copy target…" if action == "mirror" else "Sacrifice a Boon…",
				func() -> void: _choose_boon_target(action), _active_boon_description(action, state.boon_level(action)))
			target_button.disabled = session.run.boon_targets(action).is_empty() or not session.draft.placements.is_empty()
	_text(_powers_box, "Blessings", 18, INK)
	if _guidance_status == "pending":
		_text(_powers_box, "Insight pays for Blessings. Revelation shows a legal move for you to inspect or adopt.", 14, DIM).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for id: String in _rules.roguelike.blessings.keys():
		if id == "revelation" and not state.solver_rules:
			continue
		var status := session.run.blessing_status(id)
		if not session.draft.placements.is_empty():
			status = "Confirm or clear your draft"
		var title := "%s %s · %d Insight\n%s" % [_effect_icon(id), _effect_name(id), session.run.blessing_cost(id),
			_rules.roguelike.blessings[id][1]]
		if Economy.revised(state.economy) and id in ["revelation", "amplification"]:
			title += "\nEach successful use adds 1 Insight to future base cost."
		if id == "amplification" and "amplification" in state.used_blessings:
			status = "Armed for this turn"
		var button := _button(_powers_box, title if status.is_empty() else title + " · " + status,
			func() -> void:
				if id == "revelation":
					_powers_dialog.hide()
					_request_hint()
				else:
					_target_blessing(id), _rules.roguelike.blessings[id][1])
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.y = 62
		button.disabled = not status.is_empty()
	if _mobile_layout and not state.boons.is_empty():
		_text(_powers_box, "Acquired Boons", 18, INK)
		for id in state.boons:
			var caption := "%s · Lv %d" % [_effect_name(id), state.boon_level(id)]
			_button(_powers_box, caption, func() -> void:
				_powers_dialog.hide()
				_inspect_boon(id)).custom_minimum_size.y = 56
	_powers_dialog.popup_centered(Vector2i(565, 498))
	_link_dialog_buttons(_powers_dialog, _powers_box, true)


func _choose_boon_target(action: String) -> void:
	var targets := session.run.boon_targets(action)
	if targets.is_empty() or not session.draft.placements.is_empty():
		return
	var revision := session.state.revision
	_powers_dialog.hide()
	var dialog := ConfirmationDialog.new()
	dialog.title = "Mirror" if action == "mirror" else "Assimilation"
	dialog.dialog_text = "Choose an owned scoring effect to copy." if action == "mirror" else \
		"Choose a Boon to lose permanently. Its bonus and levels will be replaced by a persistent multiplier."
	dialog.ok_button_text = "Copy effect" if action == "mirror" else "Sacrifice permanently"
	add_child(dialog)
	var picker := OptionButton.new()
	for id in targets:
		picker.add_item(_effect_name(id))
	dialog.add_child(picker)
	dialog.confirmed.connect(func() -> void:
		if session != null and session.target_boon(action, targets[picker.selected], revision):
			_refresh()
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(470, 180))


func _target_blessing(id: String) -> void:
	_powers_dialog.hide()
	var state := session.state
	var cost := session.run.blessing_cost(id)
	var dialog := ConfirmationDialog.new()
	dialog.transient = true
	dialog.exclusive = true
	dialog.title = _effect_name(id)
	dialog.dialog_text = "%s\nSpend %d Insight?" % [_rules.roguelike.blessings[id][1], session.run.blessing_cost(id)]
	add_child(dialog)
	var box := VBoxContainer.new()
	dialog.add_child(box)
	var choices: Array[CheckBox] = []
	var letters := OptionButton.new()
	var planes := OptionButton.new()
	var slices := OptionButton.new()
	if id == "renewal" or id == "transmutation":
		for tile in state.rack.tiles:
			var choice := CheckBox.new()
			choice.text = "%s · #%d" % ["Blank" if tile.is_blank else tile.letter, tile.instance_id]
			if not tile.enchantment_id.is_empty():
				choice.text += " · loses %s" % _effect_name(String(tile.enchantment_id))
			choice.disabled = id == "transmutation" and (tile.is_blank or not tile.enchantment_id.is_empty())
			choice.set_meta("id", tile.instance_id)
			box.add_child(choice)
			choices.append(choice)
	if id == "transmutation":
		box.add_child(letters)
		for letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split(""):
			if letter in state.bag.remaining_recipes:
				letters.add_item(letter)
	if id == "freedom":
		box.add_child(planes)
		box.add_child(slices)
		for plane in 3:
			if plane != state.turn.scheduled_plane:
				planes.add_item(_plane(plane), plane)
		var fill_slices := func(_index: int) -> void:
			slices.clear()
			for slice in state.board.occupied_slices(planes.get_selected_id()):
				slices.add_item("Slice %d" % slice)
		planes.item_selected.connect(fill_slices)
		fill_slices.call(0)
	var validate_target := func() -> void:
		var picked := 0
		for choice in choices:
			picked += int(choice.button_pressed)
		if id == "renewal":
			dialog.get_ok_button().disabled = picked == 0 or picked > _rules.effect("renewal_limit")
		elif id == "transmutation":
			var same := false
			for choice in choices:
				if choice.button_pressed and letters.selected >= 0:
					var tile := state.rack.tile_by_id(choice.get_meta("id"))
					same = tile.letter == letters.get_item_text(letters.selected)
			dialog.get_ok_button().disabled = picked != 1 or letters.selected < 0 or same
	for choice in choices:
		choice.toggled.connect(func(_value: bool) -> void: validate_target.call())
	letters.item_selected.connect(func(_index: int) -> void: validate_target.call())
	validate_target.call()
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(func() -> void:
		var ids: Array[int] = []
		for choice in choices:
			if choice.button_pressed:
				ids.append(choice.get_meta("id"))
		var letter := letters.get_item_text(letters.selected) if letters.selected >= 0 else ""
		var plane := planes.get_selected_id() if planes.selected >= 0 else -1
		var slice := slices.get_item_text(slices.selected).get_slice(" ", 1).to_int() if slices.selected >= 0 else 0
		if not session.activate_blessing(id, state.revision, ids, letter, plane, slice):
			_notice = "Blessing canceled: check the target and Insight."
			_refresh()
		else:
			_notice = "%s activated · −%d Insight" % [_effect_name(id), cost]
			_refresh()
		dialog.queue_free())
	for option in [letters, planes, slices]:
		if option.get_parent() == null:
			dialog.add_child(option)
			option.hide()
	_controller_glyph(dialog.get_ok_button(), "A")
	_controller_glyph(dialog.get_cancel_button(), "B")
	dialog.popup_centered(Vector2i(480, 220))
	_link_dialog_buttons(dialog, box, true)
	for choice in choices:
		choice.toggled.connect(func(_value: bool) -> void: _link_dialog_buttons(dialog, box))
	letters.item_selected.connect(func(_index: int) -> void: _link_dialog_buttons(dialog, box))


class DialogControllerInput extends Node:
	var route: Callable

	func _input(event: InputEvent) -> void:
		var dialog := get_parent() as Window
		if dialog.visible and route.call(dialog, event):
			dialog.set_input_as_handled()


func _attach_dialog_controller(child: Node) -> void:
	if child is AcceptDialog or child is PopupPanel:
		var adapter := DialogControllerInput.new()
		adapter.route = _route_dialog_pad
		child.add_child.call_deferred(adapter)


func _route_dialog_pad(dialog: Window, event: InputEvent) -> bool:
	_observe_dialog_input(event)
	var direction := Vector2i.ZERO
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_B:
			dialog.hide()
			if dialog is AcceptDialog:
				dialog.canceled.emit()
			return true
		direction = PAD_DIRECTIONS.get(event.button_index, Vector2i.ZERO)
	elif event is InputEventJoypadMotion and event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var stick: Vector2i = dialog.get_meta("navigation_stick", Vector2i.ZERO)
		var axis := 0 if event.axis == JOY_AXIS_LEFT_X else 1
		var value := int(signf(event.axis_value)) if absf(event.axis_value) >= 0.48 else 0
		if stick[axis] != value:
			direction[axis] = value
			stick[axis] = value
			dialog.set_meta("navigation_stick", stick)
		if direction == Vector2i.ZERO:
			return true
	if direction == Vector2i.ZERO:
		return false
	var focus := dialog.gui_get_focus_owner()
	if focus == null:
		return false
	var side: Side = {Vector2i.UP: SIDE_TOP, Vector2i.DOWN: SIDE_BOTTOM,
		Vector2i.LEFT: SIDE_LEFT, Vector2i.RIGHT: SIDE_RIGHT}[direction]
	var next := focus.find_valid_focus_neighbor(side)
	if next == null:
		return false
	next.grab_focus()
	return true


func _observe_dialog_input(event: InputEvent) -> void:
	var previous := input_device
	if (event is InputEventJoypadButton and event.pressed) or \
			(event is InputEventJoypadMotion and absf(event.axis_value) >= 0.48):
		_activate_pad(event.device)
	elif event is InputEventKey and event.pressed:
		input_device = "keyboard"
	elif event is InputEventScreenTouch and event.pressed:
		input_device = "touch"
	elif event is InputEventMouseButton and event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		input_device = "mouse"
	if previous != input_device:
		_refresh_controller_glyphs()


func _link_dialog_buttons(dialog: AcceptDialog, content: Control, start := false) -> void:
	var controls: Array[BaseButton] = []
	for child in content.find_children("*", "BaseButton", true, false):
		if child.is_visible_in_tree() and not child.disabled:
			controls.append(child)
	var ok := dialog.get_ok_button()
	var cancel: Button = dialog.get_cancel_button() if dialog is ConfirmationDialog else null
	if not ok.disabled:
		controls.append(ok)
	if cancel != null and cancel.visible:
		controls.append(cancel)
	for index in controls.size():
		var button := controls[index]
		button.focus_neighbor_top = button.get_path_to(controls[posmod(index - 1, controls.size())])
		button.focus_neighbor_bottom = button.get_path_to(controls[(index + 1) % controls.size()])
	if start and not controls.is_empty():
		controls[0].grab_focus.call_deferred()


func _request_pass() -> void:
	if not _can_edit() or not session.draft.placements.is_empty():
		return
	_ask("Pass this turn?", "The construction plane will rotate without scoring.",
		func() -> void:
			_animate_from = session.plane()
			_notice = "Turn passed."
			session.run.elapsed_turn_ms = _active_turn_ms if DisplayServer.get_name() != "headless" else -1
			if not session.pass_turn():
				_animate_from = -1
				if session.run.checkpoint_error != OK:
					_show_checkpoint_failure())


func _open_pause() -> void:
	_finish_scoring()
	_abandon_button.text = "Retire from Infinite run…" if _rules.is_infinite() else "Abandon run…"
	_abandon_button.visible = session != null and session.state.mode == LexifoldRunState.Mode.STANDARD and \
		session.state.phase in [LexifoldRunState.Phase.PLAYING, LexifoldRunState.Phase.STAGE_RESULT]
	if _game_page.visible and not _modal.visible and not _assign.visible:
		_checkpoint_clock()
		_pause.popup_centered(Vector2i(305, 235))


func _ask(title_text: String, body: String, callback: Callable) -> void:
	_return_to_pause = _pause.visible
	if _return_to_pause:
		_pause.hide()
	_action = callback
	_modal.title = title_text
	_modal.dialog_text = body
	_modal.popup_centered(Vector2i(390, 150))


func _can_edit() -> bool:
	return _can_interact() and view.can_pick_plane() and session.state.phase == LexifoldRunState.Phase.PLAYING


func _can_interact() -> bool:
	return _can_camera() and not view.busy and not _scoring


func _can_camera() -> bool:
	if _suspended or session == null or not _game_page.visible or _progress_overlay.visible or _document_pending:
		return false
	for child in get_children():
		if child is Window and child.visible:
			return false
	return true


func _update_practice_resume() -> void:
	_resume_practice_button.visible = FileAccess.file_exists(practice_checkpoint_path) or \
		FileAccess.file_exists(practice_checkpoint_path + ".backup")


func _set_reduced_motion(value: bool) -> void:
	_reduced_motion = value
	_update_rack_focus()
	_motion_setting.set_pressed_no_signal(value)
	view.reduced_motion = value
	minimap.reduced_motion = value
	if value:
		_finish_scoring()
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("display", "reduced_motion", value)
	config.save(settings_path)


func dispatch(action: Action, data: Variant = null) -> void:
	if _suspended or session == null:
		return
	match action:
		Action.SELECT_TILE:
			if _can_edit():
				_audio.cue("select")
			_rack_clicked(data)
		Action.SELECT_CELL: _choose_cell(data)
		Action.PLACE: _drop_on_board(data.tile, data.cell)
		Action.RETURN_TILE: _drop_on_rack(data.cell, data.id)
		Action.REORDER: _drop_reorder(data.point, data.id)
		Action.SHUFFLE: _shuffle()
		Action.DIRECTION: _change_axis()
		Action.SLICE: _slice_step(data)
		Action.MOVE: _move_focus(data)
		Action.ORBIT:
			if _can_camera(): view.orbit(data)
		Action.PAN:
			if _can_camera(): view.pan_by(data)
		Action.ZOOM:
			if _can_camera(): view.zoom_by(data)
		Action.FIT: _fit_view()
		Action.UNDO: _undo()
		Action.CLEAR: _clear()
		Action.CONFIRM: _confirm()
		Action.PASS: _request_pass()
		Action.EXCHANGE: _exchange()
		Action.POWERS: _show_powers()
		Action.FINDER: _finder_panel.visible = not _finder_panel.visible
		Action.REVEAL: _request_hint()
		Action.ADOPT: _adopt_hint()
		Action.PAUSE: _open_pause()


func _set_suspended(value: bool) -> void:
	if value:
		_checkpoint_clock()
	if _audio != null:
		_audio.suspend(value)
	if _suspended == value:
		return
	_suspended = value
	if value:
		_close_direction(false)
		_direction_release = -1
		_pad_primary_held = false
		_cancel_touch_drag()
		_native_fingers.clear()
		_touch_camera_transfer = false
		_touch_release_guard = false
		_hint_pending = false
		_solver.cancel()
		_availability_revision = -1
		if view != null:
			view.cancel_pointer()
		if minimap != null:
			minimap.cancel_pointer()
		_finish_scoring()
	elif _game_page != null and _game_page.visible and session != null:
		_layout_for_window()
		_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _game_page != null:
		_mobile_back()
	elif what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		_set_suspended(true)
	elif what in [NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN]:
		_set_suspended(false)


func _mobile_back() -> void:
	# Let the system file picker consume its own Back action.
	if _document_pending:
		return
	if _direction_wheel.visible:
		_close_direction()
		return
	var children := get_children()
	children.reverse()
	for child in children:
		if child is AcceptDialog and child.visible:
			child.hide()
			child.canceled.emit()
			return
	if _pause.visible:
		_pause.hide()
		return
	if _exchange_page and _progress_overlay.visible:
		_switch_exchange(false)
	elif _progress_overlay.visible:
		if session != null and session.state.phase in [LexifoldRunState.Phase.REWARD, LexifoldRunState.Phase.STAGE_RESULT]:
			_open_pause()
		else:
			_progress_overlay.hide()
	elif _finder_panel.visible:
		_finder_panel.hide()
	elif _board_tools_drawer.visible:
		_toggle_board_tools()
	elif _game_page.visible:
		_open_pause()
	elif _new_run_panel.visible:
		_show_new_run(false)


func _build_direction_wheel() -> void:
	_direction_wheel = PanelContainer.new()
	_direction_wheel.z_index = 8
	_direction_wheel.add_theme_stylebox_override("panel", _style(BACK, MINT, 8))
	add_child(_direction_wheel)
	var column := _inside(_direction_wheel, 8)
	var title := _text(column, "Writing direction", 16, INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var grid := GridContainer.new()
	grid.columns = 3
	column.add_child(grid)
	for slot in 9:
		var index := [1, 3, 5, 7].find(slot)
		if index == -1:
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(48, 44)
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			grid.add_child(spacer)
		else:
			var choice := _button(grid, "", func() -> void: _select_direction(index))
			choice.custom_minimum_size = Vector2(55, 44)
			_direction_buttons.append(choice)
	_button(column, "Cancel", _close_direction)
	_direction_wheel.hide()


func _direction_control() -> void:
	if input_device in ["touch", "controller"]:
		_open_direction()
	else:
		_change_axis()


func _projected_direction_steps() -> Array[Vector3i]:
	var cell := session.cursor
	var axes := LexifoldGrid.legal_axes(session.plane())
	var first: Vector3i = LexifoldGrid.POSITIVE_STEPS[axes[0]]
	var second: Vector3i = LexifoldGrid.POSITIVE_STEPS[axes[1]]
	var origin := view.screen_at(cell)
	var a := (view.screen_at(cell + first) - origin).normalized()
	var b := (view.screen_at(cell + second) - origin).normalized()
	if absf(a.x) + absf(b.y) < absf(b.x) + absf(a.y):
		var swap := a
		a = b
		b = swap
		var step := first
		first = second
		second = step
	var right := first if a.x >= 0.0 else -first
	var down := second if b.y >= 0.0 else -second
	return [-down, -right, right, down]


func _choose_pad_direction(direction: Vector2i) -> void:
	var index := [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN].find(direction)
	if not session.choose_direction(_projected_direction_steps()[index]):
		_notice = "Keep the draft on one line, or clear it to turn."
		_refresh()


func _open_direction() -> void:
	if not _can_edit() or not session.cursor_selected:
		return
	_direction_steps = _projected_direction_steps()
	for index in _direction_buttons.size():
		var step := _direction_steps[index]
		var axis_name := "X" if step.x else ("Y" if step.y else "Z")
		_direction_buttons[index].text = ["↑", "←", "→", "↓"][index] + " " + ("+" if step.x + step.y + step.z > 0 else "−") + axis_name
	_direction_wheel.show()
	_position_direction()
	if input_device == "controller":
		_direction_buttons[0].grab_focus()


func _position_direction() -> void:
	if not _direction_wheel.visible or session == null:
		return
	var safe := view.get_global_rect().grow(-8)
	var panel_size := _direction_wheel.get_combined_minimum_size()
	_direction_wheel.size = panel_size
	var point := view.get_global_transform_with_canvas() * view.screen_at(session.cursor)
	var desired := point - Vector2(panel_size.x * 0.5, panel_size.y + 12.0)
	if desired.y < safe.position.y:
		desired.y = point.y + 12.0
	var end := (safe.end - panel_size).max(safe.position)
	_direction_wheel.global_position = desired.clamp(safe.position, end)


func _close_direction(restore_focus := true) -> void:
	_direction_touch = -1
	_direction_wheel.hide()
	if restore_focus and session != null and _game_page.visible:
		_focus_board()


func _select_direction(index: int) -> void:
	if not _direction_wheel.visible or not _can_edit():
		return
	if not session.choose_direction(_direction_steps[index]):
		_notice = "Keep the draft on one line, or clear it to turn."
		_refresh()
	_close_direction()


func _track_direction_touch(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		if not event.pressed:
			if event.index == _direction_touch:
				_direction_touch = -1
			if event.index == _direction_release:
				_direction_release = -1
				_native_fingers.erase(event.index)
				return true
		elif _direction_touch >= 0 or not _native_fingers.is_empty():
			_direction_touch = -1
		elif not _direction_wheel.visible and _can_edit() and session.cursor_selected and session.selected_id == 0 \
				and view.get_global_rect().has_point(event.position) and not _over_board_drawer(event.position):
			var local: Vector2 = view.get_global_transform_with_canvas().affine_inverse() * event.position
			if view.cell_at(local) == session.cursor:
				_direction_touch = event.index
				_direction_touch_position = event.position
				_direction_touch_age = 0.0
	elif event is InputEventScreenDrag and event.index == _direction_touch \
			and event.position.distance_to(_direction_touch_position) > 9.0:
		_direction_touch = -1
	return false


func _advance_direction_hold(delta: float) -> void:
	if _direction_touch < 0:
		return
	if not _can_edit() or _touch_camera_transfer or _touch_preview != null or input_device != "touch":
		_direction_touch = -1
		return
	_direction_touch_age += delta
	if _direction_touch_age < 0.4:
		return
	_direction_release = _direction_touch
	_direction_touch = -1
	_cancel_touch_drag()
	view.cancel_pointer()
	_open_direction()


func _over_board_drawer(point: Vector2) -> bool:
	for overlay in [_board_tools_drawer, _finder_panel, _view_tool_bar, _view_display_bar, _direction_wheel]:
		if overlay.is_visible_in_tree() and overlay.get_global_rect().has_point(point):
			return true
	return false


func _touch_source(point: Vector2) -> Dictionary:
	for button in rack_buttons:
		if button.is_visible_in_tree() and not button.disabled and button.tile_id != 0 and button.get_global_rect().has_point(point):
			return {"lexifold_tile": button.tile_id}
	if _over_board_drawer(point):
		return {}
	if view.get_global_rect().has_point(point):
		var cell: Variant = view.cell_at(view.get_global_transform_with_canvas().affine_inverse() * point)
		if cell is Vector3i:
			var placement := session.provisional_at(cell)
			if placement != null:
				return {"lexifold_tile": placement.tile_id, "source": cell}
	return {}


func _cancel_touch_drag() -> void:
	if _touch_preview != null:
		_touch_preview.queue_free()
		_touch_preview = null
	if not _touch_tile.is_empty() and view != null:
		view.cancel_pointer()
	_touch_tile.clear()
	_touch_id = -1
	_touch_rack_slot = -1
	_touch_blocked = false
	_rack_drag_id = 0
	_rack_drag_slot = -1


func _touch_drag(event: InputEvent) -> bool:
	if _touch_camera_transfer:
		if event is InputEventScreenTouch or event is InputEventScreenDrag:
			var local := view.get_global_transform_with_canvas().affine_inverse()
			view.route_touch_camera(event.xformed_by(local))
			if event is InputEventScreenTouch:
				if event.pressed:
					_native_fingers[event.index] = event.position
				else:
					_native_fingers.erase(event.index)
					if _native_fingers.is_empty():
						_touch_camera_transfer = false
						_touch_release_guard = true
						view.cancel_pointer()
			return true
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return true
	if event is InputEventMouseMotion and event.device == InputEvent.DEVICE_ID_EMULATION:
		return _touch_id >= 0
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		if _touch_id >= 0 or (not event.pressed and _touch_release_guard):
			_touch_release_guard = false
			return true
		if event.pressed:
			_touch_release_guard = false
			return not _touch_source(event.position).is_empty()
		return false
	if event is InputEventScreenTouch:
		if event.pressed:
			_native_fingers[event.index] = true
			if _touch_id >= 0:
				if view.get_global_rect().has_point(event.position) and not _over_board_drawer(event.position):
					var primary := _touch_id
					var position := _touch_latest
					_cancel_touch_drag()
					_touch_camera_transfer = true
					var local := view.get_global_transform_with_canvas().affine_inverse()
					view.seed_touch_camera(primary, local * position, event.index, local * event.position)
					_update_rack(_can_edit())
					return true
				_touch_blocked = true
				if _touch_preview != null:
					_touch_preview.hide()
				view.cancel_pointer()
				return true
			if _native_fingers.size() > 1:
				return false
			_touch_tile = _touch_source(event.position)
			if _touch_tile.is_empty():
				return false
			_touch_id = event.index
			_touch_start = event.position
			_touch_latest = event.position
			return true
		_native_fingers.erase(event.index)
		if event.index != _touch_id:
			return _touch_id >= 0
		var data := _touch_tile.duplicate()
		var was_drag := _touch_preview != null
		var slot := _touch_rack_slot
		var allowed: bool = _can_edit() and not _touch_blocked and not event.canceled
		var point: Vector2 = event.position
		if allowed and was_drag:
			if _rack_panel.get_global_rect().has_point(point):
				if data.has("source"):
					dispatch(Action.RETURN_TILE, {"cell": data.source, "id": data.lexifold_tile})
				elif slot >= 0:
					dispatch(Action.REORDER, {"point": point, "id": data.lexifold_tile})
			else:
				var target := view.get_global_transform_with_canvas().affine_inverse() * (point - Vector2(0, 52))
				if Rect2(Vector2.ZERO, view.size).has_point(target) and not _over_board_drawer(point) and view._can_drop_data(target, data):
					view._drop_data(target, data)
		elif allowed:
			if data.has("source"):
				dispatch(Action.SELECT_CELL, data.source)
			else:
				dispatch(Action.SELECT_TILE, session.rack_order.find(data.lexifold_tile))
		_cancel_touch_drag()
		_touch_release_guard = true
		_update_rack(_can_edit())
		return true
	if event is InputEventScreenDrag and event.index == _touch_id:
		_touch_latest = event.position
		if _touch_blocked:
			return true
		if _touch_preview == null and event.position.distance_to(_touch_start) >= 12.0:
			var tile := session.state.rack.tile_by_id(_touch_tile.lexifold_tile)
			var face := tile.letter
			if _touch_tile.has("source") and tile.is_blank:
				face = session.provisional_at(_touch_tile.source).blank_letter
			_touch_preview = LexifoldLetterTileButton.drag_label(face, tile.printed_value, view.show_values)
			_touch_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_touch_preview.z_index = 20
			add_child(_touch_preview)
		if _touch_preview != null:
			var offset: Vector2 = event.position - Vector2(0, 52)
			_touch_preview.position = offset - Vector2(24, 24)
			var target := view.get_global_transform_with_canvas().affine_inverse() * offset
			if Rect2(Vector2.ZERO, view.size).has_point(target) and not _over_board_drawer(event.position) and not _rack_panel.get_global_rect().has_point(event.position):
				view._can_drop_data(target, _touch_tile)
			else:
				view.cancel_pointer()
			_touch_rack_slot = _rack_slot_at(event.position)
			_rack_drag_id = _touch_tile.lexifold_tile if not _touch_tile.has("source") else 0
			_rack_drag_slot = _touch_rack_slot if _rack_drag_id != 0 else -1
			_update_rack(_can_edit())
		return true
	return false


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and not event.pressed:
		if event.device == _pad_device and event.button_index == JOY_BUTTON_Y:
			_pad_primary_held = false
		elif event.device == _pad_device and event.button_index == JOY_BUTTON_RIGHT_STICK:
			if not _pad_pan_used and _can_camera() and not _direction_wheel.visible:
				(minimap if minimap.has_focus() and _map_visible else view).recenter()
		return
	var previous_device := input_device
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11 and _display_preferences.supported():
		_set_fullscreen(not _display_preferences.fullscreen())
		get_viewport().set_input_as_handled()
		return
	if _suspended:
		return
	if event is InputEventKey and event.pressed:
		if input_device == "controller":
			_focus_zone = 0
		input_device = "keyboard"
	elif event is InputEventMouseButton and event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		if input_device == "controller":
			_focus_zone = 0
		input_device = "mouse"
	elif event is InputEventJoypadButton and event.pressed:
		_activate_pad(event.device)
		if event.button_index == JOY_BUTTON_Y:
			if _pad_primary_held:
				get_viewport().set_input_as_handled()
				return
			_pad_primary_held = true
	elif event is InputEventScreenTouch and event.pressed:
		if input_device == "controller":
			_focus_zone = 0
		input_device = "touch"
	if input_device != previous_device:
		_refresh_controller_glyphs()
		_update_rack_focus()
		_update_guidance()
		if session != null and _game_page.visible:
			_refresh()
	if _menu_page.visible and _route_title_pad(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.pressed and not _direction_wheel.visible:
		if event.button_index == JOY_BUTTON_B and (_pause.visible or _progress_overlay.visible or _new_run_panel.visible):
			_mobile_back()
			_sync_pad_focus()
			get_viewport().set_input_as_handled()
			return
		_sync_pad_focus()
	if _game_page == null or not _game_page.visible or _settings_dialog.visible or _credits_dialog.visible:
		return
	if _progress_overlay.visible or _powers_dialog.visible or _assign.visible or _modal.visible or _exchange_dialog.visible or _inspect.visible:
		return
	if _track_direction_touch(event):
		get_viewport().set_input_as_handled()
		return
	if _direction_wheel.visible:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			_close_direction()
			get_viewport().set_input_as_handled()
		elif event is InputEventJoypadButton and event.pressed:
			var index := [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN].find(event.button_index)
			if index >= 0:
				_select_direction(index)
				get_viewport().set_input_as_handled()
			elif event.button_index == JOY_BUTTON_B:
				_close_direction()
				get_viewport().set_input_as_handled()
		elif event is InputEventScreenTouch and event.pressed and not _direction_wheel.get_global_rect().has_point(event.position):
			_close_direction()
			get_viewport().set_input_as_handled()
		return
	if not _pause.visible and (_can_edit() or _touch_id >= 0 or _touch_camera_transfer) and _touch_drag(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE and not event.echo:
			var owner := get_viewport().gui_get_focus_owner()
			if _finder_panel.visible and owner != null and _finder_panel.is_ancestor_of(owner):
				_finder_panel.hide()
				view.grab_focus()
				get_viewport().set_input_as_handled()
				return
			_finish_scoring()
			if _pause.visible:
				_pause.hide()
			elif session.can_undo() or not session.draft.placements.is_empty():
				_notice = ""
				session.clear()
				session.finish_editing()
			else:
				_open_pause()
			get_viewport().set_input_as_handled()
			return
		if _pause.visible or get_viewport().gui_get_focus_owner() is LineEdit or get_viewport().gui_get_focus_owner() is TextEdit:
			return
		if event.echo and event.keycode not in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			get_viewport().set_input_as_handled()
			return
		var segment_index := _visibility_buttons.find(get_viewport().gui_get_focus_owner() as Button)
		if segment_index >= 0 and not event.alt_pressed and not event.ctrl_pressed:
			if event.keycode in [KEY_LEFT, KEY_RIGHT]:
				var next := posmod(segment_index + (1 if event.keycode == KEY_RIGHT else -1), _visibility_buttons.size())
				set_visibility(next)
				_visibility_buttons[next].grab_focus()
				get_viewport().set_input_as_handled()
				return
			if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_TAB]:
				return
		var focus := get_viewport().gui_get_focus_owner()
		if focus != null and _finder_panel.is_ancestor_of(focus):
			return
		if focus != null and _result_actions.is_ancestor_of(focus):
			if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
				return
		if _key(event):
			get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_START:
			if _pause.visible:
				_pause.hide()
			else:
				_open_pause()
			get_viewport().set_input_as_handled()
		elif not _pause.visible and _pad(event.button_index):
			get_viewport().set_input_as_handled()


func _key(event: InputEventKey) -> bool:
	var key := event.keycode
	if key >= KEY_1 and key < KEY_1 + session.rack_order.size():
		dispatch(Action.SELECT_TILE, key - KEY_1)
		return true
	if key >= KEY_A and key <= KEY_Z and not event.ctrl_pressed:
		if not event.alt_pressed and not event.meta_pressed and _can_edit() and session.cursor_selected:
			_notice = ""
			session.type_letter(String.chr(key))
			return true
		return false
	match key:
		KEY_TAB: dispatch(Action.DIRECTION)
		KEY_BRACKETLEFT: dispatch(Action.SLICE, -1)
		KEY_BRACKETRIGHT: dispatch(Action.SLICE, 1)
		KEY_SPACE: _toggle_overview()
		KEY_V: _toggle_angle()
		KEY_BACKSPACE: dispatch(Action.UNDO)
		KEY_C: dispatch(Action.CLEAR)
		KEY_ENTER, KEY_KP_ENTER: dispatch(Action.CONFIRM)
		KEY_R: dispatch(Action.FIT)
		KEY_P: dispatch(Action.PASS)
		KEY_S: dispatch(Action.SHUFFLE)
		KEY_X: dispatch(Action.EXCHANGE)
		KEY_F: dispatch(Action.SELECT_CELL, session.cursor)
		KEY_DELETE:
			if _can_edit():
				session.focus_cell(session.cursor)
				session.select_tile(0)
		KEY_F4: _visibility_buttons[_visibility_mode].grab_focus()
		KEY_F2: _inspect_engine()
		KEY_F3:
			if _developer:
				view.show_coordinates(not view.coordinate_labels)
		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
			var delta := _directions(key)
			if event.shift_pressed:
				_reorder(delta.x)
			elif not event.alt_pressed and session.cursor_selected and _can_edit():
				if not session.choose_direction(view.grid_step(session.cursor, Vector2(delta))):
					_notice = "Keep the draft on one line, or clear it to turn."
					_refresh()
			else:
				dispatch(Action.MOVE, delta)
		_: return false
	return true


func _focus_board() -> void:
	_focus_zone = 0
	view.grab_focus()
	_update_rack_focus()


func _focus_rack(slot: int, step := 1) -> void:
	var count := session.rack_order.size()
	if count == 0:
		return
	var next := clampi(slot, 0, count - 1)
	while next >= 0 and next < count:
		if not rack_buttons[next].disabled:
			_focus_zone = 1
			_pad_slot = next
			rack_buttons[next].grab_focus()
			_update_rack_focus()
			return
		next += step
	if _focus_zone != 1 and step == 1 and slot > 0:
		_focus_rack(mini(slot - 1, count - 1), -1)


func _update_rack_focus() -> void:
	for index in rack_buttons.size():
		var tile := rack_buttons[index]
		var focused := input_device == "controller" and _focus_zone == 1 and index == _pad_slot and not tile.disabled and _game_page.visible
		tile.set_controller_focus(focused, _rack_face_size, _reduced_motion)


func _activate_pad(id: int) -> void:
	if id != _pad_device:
		_pad_device = id
		_pad_primary_held = false
		_pad_pan_used = false
		_pad_direction = Vector2i.ZERO
		_pad_repeat = 0.0
	input_device = "controller"


func _joy_connection_changed(id: int, connected: bool) -> void:
	if not connected and id == _pad_device:
		_pad_device = -1
		_menu_stick = Vector2i.ZERO
		_pad_primary_held = false
		_pad_pan_used = false
		_pad_direction = Vector2i.ZERO
		_pad_repeat = 0.0
		if _direction_wheel.visible and input_device == "controller":
			_close_direction()


func _first_pad_control(parent: Node) -> Control:
	for child in parent.get_children():
		if child is Control and child.is_visible_in_tree():
			if child.focus_mode == Control.FOCUS_ALL and not (child is BaseButton and child.disabled):
				return child
			var nested := _first_pad_control(child)
			if nested != null:
				return nested
	return null


func _route_title_pad(event: InputEvent) -> bool:
	var direction := Vector2i.ZERO
	if event is InputEventJoypadMotion and event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var previous := _menu_stick
		var axis := 0 if event.axis == JOY_AXIS_LEFT_X else 1
		_menu_stick[axis] = int(signf(event.axis_value)) if absf(event.axis_value) >= 0.48 else 0
		if _menu_stick[axis] == 0 or _menu_stick[axis] == previous[axis]:
			return true
		direction[axis] = _menu_stick[axis]
		_activate_pad(event.device)
		_refresh_controller_glyphs()
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_B:
			var root_menu := not _new_run_panel.visible
			for child in get_children():
				if child is Window and child.visible:
					root_menu = false
					break
			_mobile_back()
			if root_menu:
				_menu_new_run_button.grab_focus()
			return true
		direction = PAD_DIRECTIONS.get(event.button_index, Vector2i.ZERO)
	if direction == Vector2i.ZERO:
		return false
	_sync_pad_focus()
	var scope := _new_run_panel if _new_run_panel.visible else _main_menu_panel
	var focus := get_viewport().gui_get_focus_owner()
	if focus == null or not scope.is_ancestor_of(focus):
		return true
	var next: Control
	var nearest := INF
	var origin := focus.get_global_rect().get_center()
	for candidate in scope.find_children("*", "Control", true, false):
		if candidate == focus or candidate.focus_mode != Control.FOCUS_ALL or not candidate.is_visible_in_tree() \
				or (candidate is BaseButton and candidate.disabled):
			continue
		var delta: Vector2 = candidate.get_global_rect().get_center() - origin
		var forward := delta.dot(Vector2(direction))
		if forward <= 2.0:
			continue
		var cost := forward + absf(delta.cross(Vector2(direction))) * 4.0
		if cost < nearest:
			nearest = cost
			next = candidate
	if next != null:
		next.grab_focus()
	return true


func _sync_pad_focus() -> void:
	if input_device != "controller" or _direction_wheel.visible:
		return
	var scope: Control
	if _progress_overlay.visible:
		scope = _progress_overlay
	elif _menu_page.visible:
		scope = _new_run_panel if _new_run_panel.visible else _main_menu_panel
	if scope == null:
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus == null or not focus.is_visible_in_tree() or not scope.is_ancestor_of(focus) \
			or (focus is BaseButton and focus.disabled):
		var first := _first_pad_control(scope)
		if first != null:
			first.grab_focus()


func _pad(button: int) -> bool:
	if not _can_interact() or not _native_fingers.is_empty():
		return false
	if button == JOY_BUTTON_BACK:
		if _focus_zone == 2:
			if _board_tools_drawer.visible:
				_toggle_board_tools()
			_focus_board()
		else:
			_focus_zone = 2
			if _phone_layout and not _board_tools_drawer.visible:
				_toggle_board_tools()
			_visibility_buttons[_visibility_mode].grab_focus()
		return true
	if button == JOY_BUTTON_Y:
		dispatch(Action.CONFIRM)
		return true
	if button == JOY_BUTTON_RIGHT_STICK:
		_pad_pan_used = false
		return true
	if button in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		dispatch(Action.SLICE, -1 if button == JOY_BUTTON_LEFT_SHOULDER else 1)
		return true
	if button == JOY_BUTTON_X:
		dispatch(Action.UNDO)
		return true
	if _focus_zone == 2:
		if button == JOY_BUTTON_B or button == JOY_BUTTON_LEFT_STICK:
			if _board_tools_drawer.visible:
				_toggle_board_tools()
			_focus_board()
			return true
		return false
	match button:
		JOY_BUTTON_A:
			if not _can_edit():
				return true
			if _focus_zone == 1:
				if _pad_slot < session.rack_order.size() and not rack_buttons[_pad_slot].disabled:
					_focus_board()
					dispatch(Action.SELECT_TILE, _pad_slot)
			elif session.selected_id != 0 or session.state.board.occupied(session.cursor) or session.provisional_at(session.cursor) != null:
				dispatch(Action.SELECT_CELL, session.cursor)
			else:
				session.focus_cell(session.cursor, true)
				_focus_rack(_pad_slot)
		JOY_BUTTON_B:
			if _focus_zone == 1:
				_focus_board()
				session.focus_cell(session.cursor)
			elif session.selected_id != 0:
				session.select_tile(0)
			elif session.provisional_at(session.cursor) != null:
				dispatch(Action.RETURN_TILE, {"cell": session.cursor,
					"id": session.provisional_at(session.cursor).tile_id})
			else:
				dispatch(Action.CLEAR)
		JOY_BUTTON_LEFT_STICK: _cycle_focus()
		JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN:
			var direction: Vector2i = PAD_DIRECTIONS[button]
			if _focus_zone == 1:
				if direction.x != 0:
					dispatch(Action.MOVE, direction)
				elif not session.rack_order.is_empty():
					var target := clampi(_pad_slot - direction.y, 0, session.rack_order.size() - 1)
					if target != _pad_slot and session.move_rack_tile(session.rack_order[_pad_slot], target):
						_focus_rack(target)
			elif _can_edit():
				_choose_pad_direction(direction)
		_: return false
	return true


func _checkpoint_clock() -> void:
	if session != null and _timed_turn == session.state.turn.index:
		session.run.checkpoint_playable_elapsed(_active_turn_ms)
	_turn_started = -1


func _update_run_clock() -> void:
	if session == null or DisplayServer.get_name() == "headless":
		return
	if _timed_turn != session.state.turn.index:
		_timed_turn = session.state.turn.index
		_active_turn_ms = session.state.active_turn_ms
		_turn_started = -1
	var now := Time.get_ticks_msec()
	if _can_interact() and session.state.phase == LexifoldRunState.Phase.PLAYING and not _settings_dialog.visible and not _credits_dialog.visible:
		if _turn_started >= 0:
			_active_turn_ms += now - _turn_started
		_turn_started = now
	else:
		_turn_started = -1


func _process(delta: float) -> void:
	_advance_direction_hold(delta)
	_update_turns_panel()
	_layout_guidance()

	_update_run_clock()
	if _title_view != null and _title_view.visible and not _reduced_motion and not _suspended:
		_title_view.orbit(Vector2(5.0 * delta, 0))
	_tick_solver()
	if session != null and _game_page.visible:
		if _touch_id < 0:
			_track_rack_drag()
		_finder_time += delta
		view.update_finder_pulse(_finder_time)
		minimap.reduced_motion = _reduced_motion
		minimap.update_finder_pulse(_finder_time)
	if _status != null and _game_page.visible:
		_update_score_effect(delta)
		_animate_urgency(delta)
	_sync_pad_focus()
	if _game_page == null or not _can_interact() or _direction_wheel.visible or not _native_fingers.is_empty():
		_pad_direction = Vector2i.ZERO
		_pad_repeat = 0.0
		return
	_poll_gamepad(delta)


func _poll_gamepad(delta: float) -> void:
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		return
	var id := _pad_device
	for candidate in pads:
		if _pad_axis(candidate, JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y).length() > 0.48 or \
				_pad_axis(candidate, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y).length() > 0.24 or \
				absf(Input.get_joy_axis(candidate, JOY_AXIS_TRIGGER_LEFT) - Input.get_joy_axis(candidate, JOY_AXIS_TRIGGER_RIGHT)) > 0.18:
			id = candidate
			break
	if id not in pads:
		return
	var left := _pad_axis(id, JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
	var right := _pad_axis(id, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
	var zoom := Input.get_joy_axis(id, JOY_AXIS_TRIGGER_LEFT) - Input.get_joy_axis(id, JOY_AXIS_TRIGGER_RIGHT)
	if left.length() > 0.48 or right.length() > 0.24 or absf(zoom) > 0.18:
		var changed := input_device != "controller"
		_activate_pad(id)
		if changed:
			_refresh_controller_glyphs()
			_update_rack_focus()
			_update_guidance()
	var active_camera := minimap if minimap.has_focus() and _map_visible else view
	if _focus_zone != 2 or active_camera == minimap:
		if right.length() > 0.24:
			if Input.is_joy_button_pressed(id, JOY_BUTTON_RIGHT_STICK):
				_pad_pan_used = true
				active_camera.pan_by(right * delta * 270.0)
			else:
				active_camera.orbit(right * delta * 155.0)
		if absf(zoom) > 0.18:
			active_camera.zoom_by(exp(zoom * delta))
	_pad_cursor(left, delta)


func _pad_axis(id: int, horizontal: JoyAxis, vertical: JoyAxis) -> Vector2:
	return Vector2(Input.get_joy_axis(id, horizontal), Input.get_joy_axis(id, vertical))


func _pad_cursor(left: Vector2, delta: float) -> void:
	var direction := Vector2i.ZERO
	if left.length() > 0.48:
		direction = Vector2i(int(signf(left.x)), 0) if absf(left.x) > absf(left.y) else Vector2i(0, int(signf(left.y)))
	_pad_repeat -= delta
	if direction != _pad_direction or _pad_repeat <= 0.0:
		if direction != Vector2i.ZERO and _focus_zone != 2:
			dispatch(Action.MOVE, direction)
		_pad_repeat = 0.32 if direction != _pad_direction else 0.11
		_pad_direction = direction


func _cycle_focus() -> void:
	if _focus_zone == 0:
		_focus_rack(_pad_slot)
	else:
		_focus_board()


func _move_focus(direction: Vector2i) -> void:
	if not _can_interact():
		return
	if _focus_zone == 1:
		if session.rack_order.is_empty():
			return
		if direction.x != 0:
			_focus_rack(_pad_slot + direction.x, direction.x)
		return
	if not view.can_pick_plane():
		return
	var next := session.cursor + view.grid_step(session.cursor, Vector2(direction))
	var point := view.screen_at(next)
	var inner := Rect2(Vector2(55, 55), view.size - Vector2(110, 110))
	if not inner.has_point(point):
		view.pan_by(view.size * 0.5 - point)
	if Rect2(Vector2.ZERO, view.size).has_point(view.screen_at(next)):
		session.focus_cell(next)


func _directions(key: Key) -> Vector2i:
	return {KEY_LEFT: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT,
		KEY_UP: Vector2i.UP, KEY_DOWN: Vector2i.DOWN}[key]


func _axis(index: int) -> String:
	return LexifoldGrid.Axis.keys()[index]


func _plane(index: int) -> String:
	return LexifoldGrid.PlacementPlane.keys()[index]


func _axis_for_vector(vector: Vector3i) -> String:
	return _axis(vector.max_axis_index())


func _inside(parent: Container, amount: int) -> VBoxContainer:
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, amount)
	parent.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	margin.add_child(box)
	return box


func _text(parent: Container, value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


func _gap(parent: Container, height: float) -> void:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	parent.add_child(gap)


func _button(parent: Container, value: String, callback: Callable, tip := "") -> Button:
	var button := Button.new()
	button.text = value
	button.tooltip_text = tip
	button.custom_minimum_size = Vector2(44, 44)
	parent.add_child(button)
	button.pressed.connect(callback)
	_controller_glyph(button)
	return button


func _controller_glyph(button: Button, binding := "") -> void:
	if not button.is_in_group("controller_glyphs"):
		button.add_to_group("controller_glyphs")
		button.focus_entered.connect(func() -> void: _sync_controller_glyph(button))
		button.focus_exited.connect(func() -> void: _sync_controller_glyph(button))
	if not binding.is_empty():
		button.set_meta("controller_binding", binding)
	_sync_controller_glyph(button)


func _refresh_controller_glyphs() -> void:
	for node in get_tree().get_nodes_in_group("controller_glyphs"):
		if is_ancestor_of(node):
			_sync_controller_glyph(node)


func _sync_controller_glyph(button: Button) -> void:
	var binding: String = button.get_meta("controller_binding", "")
	if binding.is_empty() and button.has_focus():
		binding = "A"
	if input_device != "controller" or binding.is_empty():
		button.icon = null
		return
	if not _pad_glyphs.has(binding):
		var path: String = {
			"A": "M 6,15 L 10,5 L 14,15 M 8,11 H 12",
			"B": "M 7,15 V 5 H 10 Q 15,5 13,10 Q 16,15 10,15 Z M 7,10 H 12",
			"X": "M 6,6 L 14,14 M 6,14 L 14,6",
			"Y": "M 6,5 L 10,10 L 14,5 M 10,10 V 15",
			"LB": "M 7,6 V 14 H 11 M 14,14 V 6 H 17 Q 21,6 19,10 Q 22,14 17,14 Z M 14,10 H 18",
			"RB": "M 6,14 V 6 H 9 Q 14,6 12,10 H 6 M 9,10 L 12,14 M 15,14 V 6 H 18 Q 22,6 20,10 Q 23,14 18,14 Z M 15,10 H 19",
			"D-pad": "M 8,4 H 12 V 8 H 16 V 12 H 12 V 16 H 8 V 12 H 4 V 8 H 8 Z",
			"View": "M 7,12 H 4 V 5 H 13 V 8 M 8,8 H 16 V 15 H 8 Z",
			"Menu": "M 5,6 H 15 M 5,10 H 15 M 5,14 H 15",
		}[binding]
		var width := 26 if binding in ["LB", "RB"] else 20
		var shape := '<rect x="1" y="1" width="%d" height="18" rx="%d" fill="#0d1821" stroke="#8ce8ef"/>' % [width - 2, 4 if width == 26 else 9]
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="20">%s<path d="%s" fill="none" stroke="#f1f6ff" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/></svg>' % [width, shape, path]
		var image := Image.new()
		if image.load_svg_from_string(svg) == OK:
			_pad_glyphs[binding] = ImageTexture.create_from_image(image)
	button.icon = _pad_glyphs.get(binding)


func _style(fill: Color, stroke: Color, radius: int) -> StyleBoxFlat:
	return PresentationTheme.style(fill, stroke, radius)


func _make_theme() -> Theme:
	return PresentationTheme.create()
