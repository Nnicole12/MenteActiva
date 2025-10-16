extends Control

const PATH_GAMESELECT := "res://scenes/MenuPrincipal.tscn"

# ------------------ Dificultades ------------------
const DIFFICULTIES: Dictionary = {
	"Facil":   { "spawn_interval": 1.5, "visible_duration": 1.2, "distractor_chance": 0.0,  "game_time": 30.0 },
	"Medio":   { "spawn_interval": 1.0, "visible_duration": 0.9, "distractor_chance": 0.20, "game_time": 45.0 },
	"Dificil": { "spawn_interval": 0.7, "visible_duration": 0.7, "distractor_chance": 0.35, "game_time": 60.0 }
}
@export var max_spawns: int = 30

# ------------------ Layout ------------------
const GRID_COLS_BY_DIFF := {"Facil": 3, "Medio": 3, "Dificil": 4}
const GRID_GAP  := 18
const PADDING_X := 24
const PADDING_Y := 24
const HUD_PAD   := 16
const CELL_MIN  := 96
const CELL_MAX  := 360
var   cell_size: Vector2 = Vector2(220, 220)

# Iconos (rutas)
const TEX_HOLE := "res://assets/ui/fondo.png"
const TEX_MOLE := "res://assets/ui/Topo.png"
const TEX_DIST := "res://assets/ui/Distractor.png"

var tex_hole: Texture2D
var tex_mole: Texture2D
var tex_dist: Texture2D

# ======== SFX (Fallo / Distractor) ========
const SFX_MISS_PATH := "res://audio/sfx/miss/buzz-buzz-95806.ogg"
var sfx_miss_stream: AudioStream
var sfx_miss_a: AudioStreamPlayer
var sfx_miss_b: AudioStreamPlayer
var _miss_toggle: bool = false

# ------------------ Nodos (HUD directo en el Control) ------------------
@onready var grid: GridContainer               = $Grid

@onready var panel_score: Control              = $PanelScore
@onready var score_label: Label                = $PanelScore/ScoreLabel

@onready var panel_errors: Control             = $PanelErrors
@onready var errors_label: Label               = $PanelErrors/ErrorLabel

@onready var panel_inicio: Control             = $PanelInicio
@onready var btn_start: Button                 = $PanelInicio/btnInicio

@onready var panel_volver: Control             = $PanelVolver
@onready var btn_back: Button                  = $PanelVolver/btnVolver

@onready var panel_tiempo: Control             = $PanelTiempo
@onready var time_label: Label                 = $PanelTiempo/TimeLabel

# Panel de setup simplificado
@onready var panel_setup: Control              = $PanelSetup
@onready var btn_facil: Button                 = $PanelSetup/Facil/btnFacil
@onready var btn_media: Button                 = $PanelSetup/Media/btnMedia  
@onready var btn_dificil: Button               = $PanelSetup/Dificil/btnDificil
@onready var btn_volver_setup: Button          = $PanelSetup/Volver/btnVolver

# Panel de resultados
@onready var panel_resultados: Control         = $PanelResultados
@onready var label_puntos: Label               = $PanelResultados/LabelPuntos
@onready var label_errores: Label              = $PanelResultados/LabelErrores
@onready var label_dificultad: Label           = $PanelResultados/LabelDificultad
@onready var btn_ok: TextureButton             = $PanelResultados/btnOk

# Timers
@onready var spawn_timer: Timer = $TopoTimer
@onready var game_timer: Timer  = $GameTimer
var visible_timer: Timer

# ------------------ Estado ------------------
var hole_buttons: Array[Button] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var session_active: bool = false
var current_hole_index: int = -1
var mole_visible: bool = false
var is_distractor: bool = false
var spawn_time_ms: int = 0

var score: int = 0
var errors: int = 0
var total_spawns: int = 0
var reactions_ms: Array[int] = []

var current_diff_key: String = "Facil"
var params: Dictionary = DIFFICULTIES["Facil"] as Dictionary

var _ui_ready: bool = false
var time_left: float = 0.0

# ----- Combo / feedback -----
var combo: int = 0
var max_combo: int = 0
var multiplier: int = 1
var success_fx: CPUParticles2D

# ==============================================================
# Ciclo de vida
# ==============================================================
func _ready() -> void:
	rng.randomize()

	# Colores de texto del HUD
	score_label.add_theme_color_override("font_color", Color.WHITE)
	errors_label.add_theme_color_override("font_color", Color.WHITE)
	time_label.add_theme_color_override("font_color", Color.WHITE)

	# Cargar texturas
	tex_hole = load(TEX_HOLE)
	tex_mole = load(TEX_MOLE)
	tex_dist = load(TEX_DIST)

	# --- SFX Miss (creamos dos reproductores para evitar cortes) ---
	sfx_miss_stream = load(SFX_MISS_PATH)
	sfx_miss_a = AudioStreamPlayer.new()
	sfx_miss_a.name = "SFXMissA"
	sfx_miss_a.bus = "SFX"
	sfx_miss_a.stream = sfx_miss_stream
	add_child(sfx_miss_a)

	sfx_miss_b = AudioStreamPlayer.new()
	sfx_miss_b.name = "SFXMissB"
	sfx_miss_b.bus = "SFX"
	sfx_miss_b.stream = sfx_miss_stream
	add_child(sfx_miss_b)

	# Timer visible (para el topo visible)
	spawn_timer.one_shot = true
	visible_timer = Timer.new()
	visible_timer.name = "VisibleTimer"
	visible_timer.one_shot = true
	add_child(visible_timer)

	# Partículas de acierto
	success_fx = CPUParticles2D.new()
	success_fx.name = "SuccessFX"
	success_fx.one_shot = true
	success_fx.amount = 24
	success_fx.lifetime = 0.4
	success_fx.spread = 180.0
	success_fx.initial_velocity_min = 220.0
	success_fx.initial_velocity_max = 300.0
	success_fx.gravity = Vector2(0, 700)
	add_child(success_fx)

	# Conexiones
	btn_start.pressed.connect(_on_start_pressed)
	btn_back.pressed.connect(_on_back_pressed)
	btn_ok.pressed.connect(_on_ok_pressed)
	
	# Conexiones de los botones de dificultad en el PanelSetup
	btn_facil.pressed.connect(_on_difficulty_selected.bind("Facil"))
	btn_media.pressed.connect(_on_difficulty_selected.bind("Medio"))
	btn_dificil.pressed.connect(_on_difficulty_selected.bind("Dificil"))
	btn_volver_setup.pressed.connect(_on_back_pressed)
	
	spawn_timer.timeout.connect(_on_spawn_timeout)
	visible_timer.timeout.connect(_on_visible_timeout)
	game_timer.timeout.connect(_on_game_timeout)

	# Los paneles (NinePatch) no bloquean mouse
	for p in [panel_inicio, panel_volver, panel_score, panel_errors, panel_tiempo, panel_setup]:
		if p:
			p.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Configurar dificultad inicial
	current_diff_key = "Facil"
	params = DIFFICULTIES.get(current_diff_key, DIFFICULTIES["Facil"]) as Dictionary

	_rebuild_grid_for_difficulty()
	_collect_holes()
	_apply_grid_style()
	_update_layout()
	_update_hud()
	_reset_holes_visual()

	# Estado inicial - Solo mostrar PanelSetup
	_set_topbar_visible(false)
	grid.visible = false
	panel_setup.visible = true  # Mostramos solo el panel de selección de dificultad
	panel_resultados.visible = false
	panel_inicio.visible = false  # Ocultamos el panel de inicio

	_ui_ready = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _ui_ready:
		_update_layout()

# ==============================================================
# Selección de Dificultad
# ==============================================================
func _on_difficulty_selected(difficulty: String) -> void:
	current_diff_key = difficulty
	params = DIFFICULTIES.get(current_diff_key, DIFFICULTIES["Facil"]) as Dictionary
	
	# Reconstruir grid para la nueva dificultad
	_rebuild_grid_for_difficulty()
	
	# Ocultar PanelSetup y mostrar juego
	panel_setup.visible = false
	_set_topbar_visible(true)
	grid.visible = true
	
	# Iniciar juego inmediatamente
	_on_start_pressed()

# ==============================================================
# Panel Resultados
# ==============================================================
func _show_results() -> void:
	panel_resultados.visible = true
	_set_topbar_visible(false)
	grid.visible = false
	label_puntos.text  = "%d" % score
	label_errores.text = "%d" % errors
	label_dificultad.text = "%s" % current_diff_key

func _on_ok_pressed() -> void:
	get_tree().change_scene_to_file(PATH_GAMESELECT)

# ==============================================================
# Lógica de juego
# ==============================================================
func _on_start_pressed() -> void:
	if session_active:
		return
	_reset_session()
	session_active = true

	# Ocultar panel completo de Inicio (NinePatch) + botón
	panel_inicio.visible = false
	btn_start.visible = false

	time_left = float(params.get("game_time", 30.0))
	game_timer.start(time_left)

	var countdown_timer := Timer.new()
	countdown_timer.wait_time = 1.0
	countdown_timer.one_shot = false
	countdown_timer.name = "CountdownTimer"
	add_child(countdown_timer)
	countdown_timer.timeout.connect(_on_countdown_tick)
	countdown_timer.start()

	_update_time_label()
	_schedule_next_spawn()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(PATH_GAMESELECT)

func _on_game_timeout() -> void:
	_finish_session()

func _reset_session() -> void:
	score = 0
	errors = 0
	total_spawns = 0
	reactions_ms.clear()
	current_hole_index = -1
	mole_visible = false
	is_distractor = false
	combo = 0
	max_combo = 0
	multiplier = 1
	_update_hud()
	_reset_holes_visual()
	spawn_timer.stop()
	visible_timer.stop()
	game_timer.stop()
	if has_node("CountdownTimer"):
		get_node("CountdownTimer").queue_free()

func _schedule_next_spawn() -> void:
	if not session_active:
		return
	spawn_timer.start(float(params["spawn_interval"]))

func _on_spawn_timeout() -> void:
	if not session_active:
		return
	_spawn_mole()

func _spawn_mole() -> void:
	_clear_current_mole_visual()
	var new_index: int = rng.randi_range(0, hole_buttons.size() - 1)
	if new_index == current_hole_index and hole_buttons.size() > 1:
		new_index = (new_index + 1 + rng.randi_range(0, hole_buttons.size() - 2)) % hole_buttons.size()
	current_hole_index = new_index
	is_distractor = (rng.randf() < float(params["distractor_chance"]))
	var b: Button = hole_buttons[current_hole_index]
	if is_distractor:
		b.icon = tex_dist if tex_dist != null else tex_mole
		if tex_dist == null and tex_mole != null:
			b.modulate = Color(1, 0.45, 0.45, 1)
	else:
		b.icon = tex_mole
		b.modulate = Color(1,1,1,1)
	spawn_time_ms = Time.get_ticks_msec()
	mole_visible = true
	total_spawns += 1
	visible_timer.start(float(params["visible_duration"]))

func _on_visible_timeout() -> void:
	if session_active and mole_visible:
		if not is_distractor:
			errors += 1
			combo = 0
			multiplier = 1
			_play_miss_sfx()                    # << sonido por no golpear a tiempo
			_screenshake(5.0, 0.08)
	_clear_current_mole_visual()
	_update_hud()
	_check_or_continue()

func _on_hole_pressed(index: int) -> void:
	if not session_active:
		return
	if not mole_visible:
		errors += 1
		combo = 0
		multiplier = 1
		_play_miss_sfx()                        # << clic al vacío
		_screenshake(5.0, 0.08)
		_update_hud()
		return

	if index == current_hole_index:
		if is_distractor:
			errors += 1
			combo = 0
			multiplier = 1
			_play_miss_sfx()                    # << golpe a distractor
			_screenshake(5.0, 0.08)
			_feedback_button(index, false)
		else:
			combo += 1
			multiplier = max(1, combo)   # +1 por acierto seguido
			score += 1 * multiplier
			max_combo = max(max_combo, combo)

			var reaction: int = Time.get_ticks_msec() - spawn_time_ms
			if reaction >= 0:
				reactions_ms.append(reaction)

			_emit_success_particles_at_button(index)
			_feedback_button(index, true)
	else:
		errors += 1
		combo = 0
		multiplier = 1
		_play_miss_sfx()                        # << se presionó otro agujero
		_screenshake(5.0, 0.08)

	_clear_current_mole_visual()
	visible_timer.stop()
	_update_hud()
	_check_or_continue()

func _check_or_continue() -> void:
	if total_spawns >= max_spawns:
		_finish_session()
	else:
		_schedule_next_spawn()

func _finish_session() -> void:
	session_active = false
	spawn_timer.stop()
	visible_timer.stop()
	game_timer.stop()
	if has_node("CountdownTimer"):
		get_node("CountdownTimer").queue_free()
	_clear_current_mole_visual()
	_update_hud()

	# Mostrar resultados en lugar de volver al inicio
	_show_results()

# ==============================================================
# Tiempo
# ==============================================================
func _on_countdown_tick() -> void:
	if not session_active:
		return
	time_left -= 1
	if time_left <= 0:
		time_left = 0
		_update_time_label()
		_on_game_timeout()
	else:
		_update_time_label()

func _update_time_label() -> void:
	time_label.text = "Tiempo: %d" % int(time_left)
	if time_left <= 10:
		time_label.add_theme_color_override("font_color", Color.RED)
	else:
		time_label.add_theme_color_override("font_color", Color.WHITE)

# ==============================================================
# Utilidades de layout
# ==============================================================
func _rebuild_grid_for_difficulty() -> void:
	var cols: int = int(GRID_COLS_BY_DIFF.get(current_diff_key, 3))
	grid.columns = cols
	var target: int = cols * cols
	while grid.get_child_count() > target:
		grid.get_child(grid.get_child_count() - 1).queue_free()
	while grid.get_child_count() < target:
		var b := Button.new()
		b.name = "Hole_%d" % grid.get_child_count()
		grid.add_child(b)
	_collect_holes()
	_apply_grid_style()
	_connect_hole_signals()
	_update_layout()

func _collect_holes() -> void:
	hole_buttons.clear()
	for child in grid.get_children():
		if child is Button:
			hole_buttons.append(child)

func _apply_grid_style() -> void:
	grid.add_theme_constant_override("h_separation", GRID_GAP)
	grid.add_theme_constant_override("v_separation", GRID_GAP)
	for b in hole_buttons:
		b.text = ""
		b.icon = tex_hole
		b.expand_icon = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_ALL

func _connect_hole_signals() -> void:
	for i in range(hole_buttons.size()):
		var b: Button = hole_buttons[i]
		for c in b.pressed.get_connections():
			var callable: Callable = c["callable"]
			if callable.get_object() == self and callable.get_method() == "_on_hole_pressed":
				b.pressed.disconnect(callable)
		b.pressed.connect(_on_hole_pressed.bind(i))

func _compute_topbar_height() -> float:
	var nodes: Array = [panel_score, panel_errors, panel_inicio, panel_volver, panel_tiempo]
	var h := 0.0
	for n in nodes:
		if n != null and n.visible:
			h = max(h, n.get_combined_minimum_size().y)
	if h <= 0.0:
		h = 72.0
	return h

func _update_layout() -> void:
	if grid == null:
		return
	var cols: int = max(1, grid.columns)
	var rows: int = cols

	var topbar_h: float = _compute_topbar_height()
	var top_pad: float = topbar_h + HUD_PAD

	var avail_w: float = max(1.0, size.x - PADDING_X * 2.0)
	var avail_h: float = max(1.0, size.y - top_pad - PADDING_Y)

	var cw: float = floor((avail_w - GRID_GAP * float(cols - 1)) / float(cols))
	var ch: float = floor((avail_h - GRID_GAP * float(rows - 1)) / float(rows))
	var s: float = clamp(min(cw, ch), CELL_MIN, CELL_MAX)
	cell_size = Vector2(s, s)

	for b in hole_buttons:
		b.custom_minimum_size = cell_size

	var board_size := Vector2(
		float(cols) * cell_size.x + float(cols - 1) * GRID_GAP,
		float(rows) * cell_size.y + float(rows - 1) * GRID_GAP
	)

	grid.anchor_left = 0.0
	grid.anchor_top = 0.0
	grid.anchor_right = 0.0
	grid.anchor_bottom = 0.0

	var left := (size.x - board_size.x) * 0.5
	var top  := top_pad + (avail_h - board_size.y) * 0.5
	grid.offset_left   = left
	grid.offset_top    = top
	grid.offset_right  = left + board_size.x
	grid.offset_bottom = top  + board_size.y

func _clear_current_mole_visual() -> void:
	if current_hole_index >= 0 and current_hole_index < hole_buttons.size():
		var b: Button = hole_buttons[current_hole_index]
		b.icon = tex_hole
		b.modulate = Color(1,1,1,1)
	mole_visible = false
	is_distractor = false

func _reset_holes_visual() -> void:
	for b in hole_buttons:
		b.text = ""
		b.icon = tex_hole
		b.modulate = Color(1,1,1,1)

func _avg_reaction_ms() -> int:
	if reactions_ms.is_empty():
		return 0
	var s: int = 0
	for r in reactions_ms:
		s += r
	return int(round(float(s) / float(reactions_ms.size())))

func _update_hud() -> void:
	score_label.text  = "%d" % score
	errors_label.text = "%d" % errors

func _feedback_button(index: int, success: bool) -> void:
	if index < 0 or index >= hole_buttons.size():
		return
	var b: Button = hole_buttons[index]
	var original: Color = b.modulate
	b.modulate = Color(0.6, 1.0, 0.6) if success else Color(1.0, 0.6, 0.6)
	await get_tree().create_timer(0.12).timeout
	b.modulate = original

# ======== Feedback visual extra ========
func _emit_success_particles_at_button(index: int) -> void:
	if index < 0 or index >= hole_buttons.size():
		return
	var b: Button = hole_buttons[index]
	var rect: Rect2 = b.get_global_rect()
	success_fx.global_position = rect.get_center()
	success_fx.emitting = true

func _screenshake(intensity: float = 5.0, duration: float = 0.08) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var original := position
	var steps := 4
	for i in range(steps):
		var dir := Vector2(rng.randf_range(-1, 1), rng.randf_range(0, 1)).normalized()
		var off := dir * intensity
		tween.tween_property(self, "position", original + off, duration / float(steps))
	tween.tween_property(self, "position", original, duration / float(steps))

# ======== Util ========
func _set_topbar_visible(v: bool) -> void:
	for n in [panel_score, panel_errors, panel_inicio, panel_volver, panel_tiempo]:
		if n:
			n.visible = v

# ======== Sonido de fallo/distractor ========
func _play_miss_sfx() -> void:
	if sfx_miss_stream == null:
		return
	var p: AudioStreamPlayer = sfx_miss_a if _miss_toggle else sfx_miss_b
	_miss_toggle = !_miss_toggle
	p.pitch_scale = randf_range(0.96, 1.04)
	p.volume_db = -4.0
	p.play()
