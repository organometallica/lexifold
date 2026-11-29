class_name LexifoldRunState
extends RefCounted

enum Mode { STANDARD, PRACTICE, TUTORIAL }
enum Difficulty { LEGACY = -1, EASY = 0, NORMAL = 1, HARD = 2 }
enum Phase { PLAYING, STAGE_RESULT, REWARD, WON, LOST, ABANDONED, RETIRED }

var mode: Mode = Mode.STANDARD
var difficulty: Difficulty = Difficulty.LEGACY
var phase: Phase = Phase.PLAYING
var stage_index: int = 0
var stage_score: Variant = 0
var total_score: Variant = 0
var revision: int = 0
var exchange_used: bool = false
var next_tile_id: int = 1
var seed: int
var draw_rng: LexifoldStableRng
var reward_rng: LexifoldStableRng
var roguelike := false
var solver_rules := false
var revelation: Dictionary = {}
var insight := 0
var insight_capacity := 0
var boon_state: Dictionary = {}
var ascension_exchanges := 0
var ascension_placements := 0
var stage_exchanges := 0
var stage_used_blessings: Array[String] = []
var stage_saved := false
var failsafe_spent := false
var generated_recipes := 0
var paid_rerolls := 0
var previous_stage := -1
var previous_length := 0
var boons: Array[String] = []
var boon_levels: Dictionary[String, int] = {}
var stage_blessing_used := false
var used_blessings: Array[String] = []
var nexus_insight_used := false
var pending_offers: Array[Dictionary] = []
var stage_recovery := 0
var hoarder_tile_id := 0
var override_slice := 0
var diagnostics: Array[Dictionary] = []
var economy: Dictionary = {}
var active_turn_ms := 0
var timing: Array[Dictionary] = []
var score_history: Array[Dictionary] = []
var board: LexifoldBoard = LexifoldBoard.new()
var rack: LexifoldRack = LexifoldRack.new()
var bag: LexifoldTileBag = LexifoldTileBag.new()
var turn: LexifoldTurnState = LexifoldTurnState.new()


func _init(run_seed: int = 0) -> void:
	seed = run_seed
	draw_rng = LexifoldStableRng.new(seed, 0)
	reward_rng = LexifoldStableRng.new(seed, 1)


func boon_level(id: String) -> int:
	return boon_levels.get(id, 1) if id in boons else 0
