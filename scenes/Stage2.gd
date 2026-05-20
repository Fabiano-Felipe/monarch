## Stage 2 — Destroyed Tokyo
## Dark concrete, neon pink/cyan graffiti accents, broken building platforms,
## one moving subway-car platform, 9 Monarch canisters.
extends StageBase

const CONCRETE  := Color(0.12, 0.12, 0.14)
const GRAFFITI_P := Color(1.00, 0.00, 0.47)   # neon pink accent
const GRAFFITI_C := Color(0.00, 1.00, 0.93)   # neon cyan accent
const BG_COLOR   := Color(0.08, 0.08, 0.10)

const GY := 900.0   # ground Y


func _ready() -> void:
	stage_number   = 2
	canister_count = 9
	super._ready()


func _build_level() -> void:
	# ── background ──────────────────────────────────────────────────────────
	var bg := ColorRect.new()
	bg.position = Vector2(world_left(), world_top())
	bg.size     = Vector2(world_right() - world_left(), world_bottom() - world_top())
	bg.color    = BG_COLOR
	_level.add_child(bg)

	# Neon horizon strip
	var strip := ColorRect.new()
	strip.position = Vector2(world_left(), GY - 4.0)
	strip.size     = Vector2(world_right() - world_left(), 4.0)
	strip.color    = GRAFFITI_P
	_level.add_child(strip)

	# ── ground ───────────────────────────────────────────────────────────────
	_make_platform(world_left(), GY, world_right() - world_left(), 60.0, CONCRETE)

	# ── building floors (left → right) ───────────────────────────────────────
	# section 1 — left rubble
	_make_platform(  80.0, 660.0, 320.0, 28.0, CONCRETE)
	_make_platform(  80.0, 460.0, 180.0, 28.0, GRAFFITI_P)   # accent ledge

	# section 2 — mid-left block
	_make_platform( 500.0, 560.0, 280.0, 28.0, CONCRETE)
	_make_platform( 620.0, 380.0, 220.0, 28.0, CONCRETE)

	# moving platform — subway car between sections 2 and 3
	_make_moving_platform(
		Vector2(830.0, 510.0),
		Vector2(1180.0, 510.0),
		220.0, GRAFFITI_C, 3.8)

	# section 3 — centre tower
	_make_platform(1100.0, 630.0, 300.0, 28.0, CONCRETE)
	_make_platform(1150.0, 440.0, 260.0, 28.0, GRAFFITI_P)
	_make_platform(1200.0, 260.0, 200.0, 28.0, CONCRETE)

	# section 4 — right-centre
	_make_platform(1600.0, 580.0, 310.0, 28.0, CONCRETE)
	_make_platform(1700.0, 390.0, 240.0, 28.0, CONCRETE)

	# section 5 — far right approach
	_make_platform(2100.0, 660.0, 340.0, 28.0, CONCRETE)
	_make_platform(2250.0, 470.0, 260.0, 28.0, GRAFFITI_C)

	# boss arena
	_make_platform(2650.0, 650.0, 700.0, 28.0, CONCRETE)
	_make_platform(2700.0, 470.0, 200.0, 28.0, GRAFFITI_P)
	_make_platform(3050.0, 470.0, 200.0, 28.0, GRAFFITI_P)

	# ── enemies ──────────────────────────────────────────────────────────────
	_place_enemy( 300.0, GY - 40.0)
	_place_enemy( 680.0, 560.0 - 40.0)
	_place_enemy(1300.0, GY - 40.0)
	_place_enemy(1820.0, 390.0 - 40.0)
	_place_enemy(2250.0, GY - 40.0)
	_place_enemy(2800.0, 650.0 - 40.0)

	# ── canisters ────────────────────────────────────────────────────────────
	_place_canister( 200.0, 640.0)
	_place_canister( 560.0, 540.0)
	_place_canister( 710.0, 360.0)
	_place_canister(1000.0, 490.0)   # on moving platform path
	_place_canister(1270.0, 420.0)
	_place_canister(1280.0, 240.0)
	_place_canister(1780.0, 560.0)
	_place_canister(2310.0, 450.0)
	_place_canister(2900.0, 630.0)

	# ── boss trigger ─────────────────────────────────────────────────────────
	_add_boss_trigger(Vector2(2640.0, GY - 40.0), 15)


func _player_spawn() -> Vector2:
	return Vector2(120.0, GY - 60.0)

func world_left()   -> float: return -200.0
func world_right()  -> float: return 3750.0
func world_top()    -> float: return -300.0
func world_bottom() -> float: return GY + 60.0
