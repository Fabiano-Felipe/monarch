## Stage 3 — Arctic Wasteland
## Ice-blue crystalline platforms (friction = 0.05), ambient snow particles,
## 10 Monarch canisters, final boss HP = 20.
extends StageBase

const ICE_TILE    := Color(0.55, 0.82, 1.00)
const ICE_DARK    := Color(0.30, 0.58, 0.88)
const ICE_CRYSTAL := Color(0.78, 0.94, 1.00)
const BG_COLOR    := Color(0.10, 0.16, 0.28)
const ICE_FRICTION := 0.05

const GY := 900.0


func _ready() -> void:
	stage_number   = 3
	canister_count = 10
	super._ready()
	_add_snow()


func _build_level() -> void:
	# ── background ──────────────────────────────────────────────────────────
	var bg := ColorRect.new()
	bg.position = Vector2(world_left(), world_top())
	bg.size     = Vector2(world_right() - world_left(), world_bottom() - world_top())
	bg.color    = BG_COLOR
	_level.add_child(bg)

	# Horizon ice-glow strip
	var glow := ColorRect.new()
	glow.position = Vector2(world_left(), GY - 6.0)
	glow.size     = Vector2(world_right() - world_left(), 6.0)
	glow.color    = ICE_CRYSTAL
	_level.add_child(glow)

	# ── ground (slippery ice) ────────────────────────────────────────────────
	_make_platform(world_left(), GY, world_right() - world_left(), 60.0,
			ICE_DARK, ICE_FRICTION)

	# ── ice formations (left → right) ────────────────────────────────────────
	# spire 1
	_make_platform(  60.0, 680.0, 280.0, 30.0, ICE_TILE, ICE_FRICTION)
	_make_platform( 100.0, 500.0, 180.0, 30.0, ICE_CRYSTAL, ICE_FRICTION)

	# glacier shelf
	_make_platform( 450.0, 610.0, 350.0, 30.0, ICE_TILE, ICE_FRICTION)
	_make_platform( 520.0, 420.0, 220.0, 30.0, ICE_TILE, ICE_FRICTION)

	# floating ice sheet (moving) — drifts over crevasse
	_make_moving_platform(
		Vector2(900.0, 560.0),
		Vector2(1250.0, 560.0),
		240.0, ICE_CRYSTAL, 4.2)

	# central glacier
	_make_platform(1100.0, 650.0, 320.0, 30.0, ICE_TILE, ICE_FRICTION)
	_make_platform(1150.0, 460.0, 250.0, 30.0, ICE_DARK, ICE_FRICTION)
	_make_platform(1220.0, 280.0, 180.0, 30.0, ICE_CRYSTAL, ICE_FRICTION)

	# right glacier
	_make_platform(1650.0, 600.0, 300.0, 30.0, ICE_TILE, ICE_FRICTION)
	_make_platform(1750.0, 400.0, 240.0, 30.0, ICE_TILE, ICE_FRICTION)

	# far right approach
	_make_platform(2150.0, 670.0, 320.0, 30.0, ICE_DARK, ICE_FRICTION)
	_make_platform(2250.0, 480.0, 260.0, 30.0, ICE_CRYSTAL, ICE_FRICTION)

	# boss arena — wide flat ice floor
	_make_platform(2700.0, 660.0, 750.0, 30.0, ICE_TILE, ICE_FRICTION)
	_make_platform(2780.0, 480.0, 200.0, 30.0, ICE_CRYSTAL, ICE_FRICTION)
	_make_platform(3100.0, 480.0, 200.0, 30.0, ICE_CRYSTAL, ICE_FRICTION)

	# ── enemies ──────────────────────────────────────────────────────────────
	_place_enemy( 320.0, GY - 40.0)
	_place_enemy( 660.0, 610.0 - 40.0)
	_place_enemy(1350.0, GY - 40.0)
	_place_enemy(1860.0, 400.0 - 40.0)
	_place_enemy(2300.0, GY - 40.0)
	_place_enemy(2850.0, 660.0 - 40.0)
	_place_enemy(3200.0, 660.0 - 40.0)

	# ── canisters ────────────────────────────────────────────────────────────
	_place_canister( 180.0, 660.0)
	_place_canister( 220.0, 480.0)
	_place_canister( 590.0, 590.0)
	_place_canister( 620.0, 400.0)
	_place_canister(1050.0, 470.0)   # floating platform path
	_place_canister(1230.0, 440.0)
	_place_canister(1280.0, 260.0)
	_place_canister(1820.0, 580.0)
	_place_canister(2310.0, 460.0)
	_place_canister(2900.0, 640.0)

	# ── final boss trigger (HP = 20) ─────────────────────────────────────────
	_add_boss_trigger(Vector2(2690.0, GY - 40.0), 20)


func _add_snow() -> void:
	var snow := CPUParticles2D.new()
	snow.position           = Vector2((world_right() - world_left()) * 0.5 + world_left(),
	                                  world_top() + 10.0)
	snow.amount             = 120
	snow.lifetime           = 10.0
	snow.explosiveness      = 0.0
	snow.randomness         = 1.0
	snow.emission_shape     = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snow.emission_rect_extents = Vector2((world_right() - world_left()) * 0.5, 10.0)
	snow.direction          = Vector2(0.15, 1.0)
	snow.spread             = 12.0
	snow.gravity            = Vector2(0.0, 0.0)
	snow.initial_velocity_min = 40.0
	snow.initial_velocity_max = 90.0
	snow.scale_amount_min   = 1.5
	snow.scale_amount_max   = 4.0
	snow.color              = Color(1.0, 1.0, 1.0, 0.7)
	_level.add_child(snow)


func _player_spawn() -> Vector2:
	return Vector2(120.0, GY - 60.0)

func world_left()   -> float: return -200.0
func world_right()  -> float: return 3850.0
func world_top()    -> float: return -300.0
func world_bottom() -> float: return GY + 60.0
