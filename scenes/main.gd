class_name GameSession
extends Node2D

const ScrapItemScene = preload("res://scenes/scrap_item.tscn")
const FloatingTextScene = preload("res://scenes/floating_text.tscn")
const ScrapMagnet = preload("res://scenes/magnet.gd")

var game_state: GameState = GameState.new()

@onready var hud: HUD = $HUD
@onready var scrap_container: Node2D = $ScrapContainer
@onready var bins_container: Node2D = $BinsContainer
@onready var spawn_timer: Timer = $SpawnTimer
@onready var background_table: ColorRect = $Workbench/TableBackground
@onready var magnet: ScrapMagnet = $ScrapMagnet
@onready var iron_bin: ScrapBin = $BinsContainer/IronBin

# Boundary for scrap settling
const WORKBENCH_RECT: Rect2 = Rect2(100.0, 100.0, 1080.0, 380.0)

func _ready() -> void:
	print("[ScrapLine] Initializing GameSession...")
	game_state.credits_changed.connect(_on_credits_changed)
	game_state.automation_unlocked.connect(_on_automation_unlocked)
	
	if magnet and iron_bin:
		magnet.setup(self, scrap_container, iron_bin)
		if game_state.is_unlocked("magnet"):
			magnet.activate()
	
	if hud:
		hud.purchase_automation_requested.connect(_on_purchase_automation_requested)
		hud.update_credits(game_state.credits, 0)
		hud.update_magnet_button(game_state.is_unlocked("magnet"), game_state.credits)
	
	spawn_timer.wait_time = EconomyConfig.SPAWN_INTERVAL_SECONDS
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.start()
	
	# Spawn initial batch of scrap items so player has immediate action in the first 5 seconds
	for i in range(4):
		spawn_scrap_item()

func _on_spawn_timer_timeout() -> void:
	var active_count: int = scrap_container.get_child_count()
	if active_count < EconomyConfig.MAX_SPAWNED_SCRAP:
		spawn_scrap_item()

func select_random_material() -> String:
	var roll = randf()
	var cumulative: float = 0.0
	for mat_name in EconomyConfig.MATERIAL_SPAWN_WEIGHTS:
		cumulative += EconomyConfig.MATERIAL_SPAWN_WEIGHTS[mat_name]
		if roll <= cumulative:
			return mat_name
	return "iron"

func spawn_scrap_item(force_type: String = "") -> ScrapItem:
	var item: ScrapItem = ScrapItemScene.instantiate()
	var chosen_type: String = force_type if force_type != "" else select_random_material()
	item.material_type = chosen_type
	
	var spawn_pos = Vector2(
		randf_range(WORKBENCH_RECT.position.x + 50.0, WORKBENCH_RECT.end.x - 50.0),
		randf_range(WORKBENCH_RECT.position.y + 40.0, WORKBENCH_RECT.end.y - 40.0)
	)
	item.position = spawn_pos
	item.origin_position = spawn_pos
	
	item.drag_ended.connect(_on_scrap_drag_ended)
	scrap_container.add_child(item)
	return item

func _on_scrap_drag_ended(item: ScrapItem, target_bin: ScrapBin) -> void:
	deliver_scrap(item, target_bin)

## Authoritative scrap delivery function
## Single entry point for both manual drag-and-drop and automated magnet routing
func deliver_scrap(item: ScrapItem, bin: ScrapBin) -> bool:
	if not is_instance_valid(item) or item.is_collected:
		return false
	
	if bin == null:
		# Dropped in empty space: settle if inside workbench, else snap back safely
		if WORKBENCH_RECT.has_point(item.position):
			item.settle_at(item.position)
		else:
			item.reject()
		return false
	
	if item.material_type == bin.accepted_type:
		# Correct delivery: Authoritative payout
		var payout: int = item.base_value
		item.mark_collected()
		bin.flash_accept()
		
		# Mutate state
		game_state.add_credits(payout)
		
		# Visual feedback
		spawn_floating_text("+$" + str(payout), bin.global_position + Vector2(0, -30.0))
		return true
	else:
		# Incorrect delivery: Reject without financial penalty
		bin.flash_reject()
		item.reject()
		return false

func spawn_floating_text(text: String, global_pos: Vector2) -> void:
	var ft: FloatingText = FloatingTextScene.instantiate()
	ft.global_position = global_pos
	add_child(ft)
	ft.setup(text)

func _on_credits_changed(new_credits: int, delta: int) -> void:
	if hud:
		hud.update_credits(new_credits, delta)
		hud.update_magnet_button(game_state.is_unlocked("magnet"), new_credits)

func _on_purchase_automation_requested(machine_id: String) -> void:
	if machine_id == "magnet":
		var cost = EconomyConfig.MAGNET_COST
		var success = game_state.try_purchase("magnet", cost)
		if success:
			if hud:
				hud.show_notice("Automated Scrap Magnet activated! Sorting iron autonomously.")
		else:
			if hud:
				hud.show_notice("Insufficient credits for Scrap Magnet!")

func _on_automation_unlocked(machine_id: String) -> void:
	if machine_id == "magnet":
		if magnet:
			magnet.activate()
	if hud:
		hud.update_magnet_button(true, game_state.credits)
	print("[ScrapLine] Automation unlocked: ", machine_id)
