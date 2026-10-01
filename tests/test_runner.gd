class_name TestRunner
extends SceneTree

const ScrapMagnet = preload("res://scenes/magnet.gd")
const ScrapItem = preload("res://scenes/scrap_item.gd")
const ScrapBin = preload("res://scenes/scrap_bin.gd")
const GameSession = preload("res://scenes/main.gd")
const GameState = preload("res://systems/game_state.gd")
const EconomyConfig = preload("res://data/economy_config.gd")

func _init() -> void:
	print("========================================")
	print("[ScrapLine TestRunner] Starting Automated Acceptance Tests...")
	print("========================================")
	
	var passed: int = 0
	var failed: int = 0
	
	# Test 1: GameState credit mutator and validation
	if test_game_state():
		print("PASS: test_game_state")
		passed += 1
	else:
		print("FAIL: test_game_state")
		failed += 1
		
	# Test 2: EconomyConfig values
	if test_economy_config():
		print("PASS: test_economy_config")
		passed += 1
	else:
		print("FAIL: test_economy_config")
		failed += 1
		
	# Test 3: Manual Sorting Delivery & Rejection Logic
	if test_delivery_logic():
		print("PASS: test_delivery_logic")
		passed += 1
	else:
		print("FAIL: test_delivery_logic")
		failed += 1

	# Test 4: Duplicate Delivery Idempotency Protection
	if test_duplicate_delivery():
		print("PASS: test_duplicate_delivery")
		passed += 1
	else:
		print("FAIL: test_duplicate_delivery")
		failed += 1
		
	# Test 5: Out of bounds clamp & settle
	if test_workbench_bounds():
		print("PASS: test_workbench_bounds")
		passed += 1
	else:
		print("FAIL: test_workbench_bounds")
		failed += 1

	# Test 6: Magnet Purchase and Single Charge Protection
	if test_magnet_purchase():
		print("PASS: test_magnet_purchase")
		passed += 1
	else:
		print("FAIL: test_magnet_purchase")
		failed += 1

	# Test 7: Magnet Material Selectivity (Iron Only, Ignore Copper/Plastic)
	if test_magnet_selectivity():
		print("PASS: test_magnet_selectivity")
		passed += 1
	else:
		print("FAIL: test_magnet_selectivity")
		failed += 1

	# Test 8: Magnet Player Precedence (No Theft while Dragged)
	if test_magnet_player_protection():
		print("PASS: test_magnet_player_protection")
		passed += 1
	else:
		print("FAIL: test_magnet_player_protection")
		failed += 1

	# Test 9: First Automation Progression & Pacing Telemetry
	var sim_seconds = test_first_automation_pacing()
	if sim_seconds > 0.0:
		print("PASS: test_first_automation_pacing (Simulated Time: ", sim_seconds, "s)")
		passed += 1
	else:
		print("FAIL: test_first_automation_pacing")
		failed += 1

	print("========================================")
	print("[ScrapLine TestRunner] Test Results: Passed: ", passed, " | Failed: ", failed)
	print("========================================")
	
	if failed == 0:
		print("ALL ACCEPTANCE TESTS PASSED!")
		quit(0)
	else:
		printerr("SOME ACCEPTANCE TESTS FAILED!")
		quit(1)

func test_game_state() -> bool:
	var state = GameState.new()
	if state.credits != 0:
		return false
	
	# Add valid credits
	state.add_credits(10)
	if state.credits != 10:
		return false
	
	# Negative credits should be rejected
	state.add_credits(-5)
	if state.credits != 10:
		return false
		
	# Zero credits rejected
	state.add_credits(0)
	if state.credits != 10:
		return false
		
	# Affordability check
	if state.can_afford(15):
		return false
	if not state.can_afford(10):
		return false
	if not state.can_afford(5):
		return false
		
	# Purchase failure due to insufficient funds
	if state.try_purchase("test_item", 15):
		return false
	if state.credits != 10:
		return false
		
	# Successful purchase
	if not state.try_purchase("test_item", 10):
		return false
	if state.credits != 0:
		return false
	if not state.is_unlocked("test_item"):
		return false
		
	# Double purchase prevention
	state.add_credits(20)
	if state.try_purchase("test_item", 10):
		return false
	if state.credits != 20: # Should not charge again
		return false
		
	return true

func test_economy_config() -> bool:
	if not EconomyConfig.MATERIAL_PROPERTIES.has("iron"):
		return false
	if not EconomyConfig.MATERIAL_PROPERTIES.has("copper"):
		return false
	if not EconomyConfig.MATERIAL_PROPERTIES.has("plastic"):
		return false
		
	var iron_val = EconomyConfig.MATERIAL_PROPERTIES["iron"]["value"]
	var copper_val = EconomyConfig.MATERIAL_PROPERTIES["copper"]["value"]
	var plastic_val = EconomyConfig.MATERIAL_PROPERTIES["plastic"]["value"]
	
	if iron_val != 2 or copper_val != 3 or plastic_val != 1:
		return false
		
	if EconomyConfig.MAGNET_COST != 30:
		return false
		
	return true

func test_delivery_logic() -> bool:
	var session = GameSession.new()
	var bin_scene = load("res://scenes/scrap_bin.tscn")
	var item_scene = load("res://scenes/scrap_item.tscn")
	
	var iron_bin: ScrapBin = bin_scene.instantiate()
	iron_bin.accepted_type = "iron"
	
	var copper_bin: ScrapBin = bin_scene.instantiate()
	copper_bin.accepted_type = "copper"
	
	var plastic_bin: ScrapBin = bin_scene.instantiate()
	plastic_bin.accepted_type = "plastic"
	
	# Test Iron -> Iron (Correct)
	var iron_item: ScrapItem = item_scene.instantiate()
	iron_item.material_type = "iron"
	iron_item.setup_material()
	
	var initial_credits = session.game_state.credits
	var success_iron = session.deliver_scrap(iron_item, iron_bin)
	if not success_iron:
		return false
	if session.game_state.credits != initial_credits + 2:
		return false
	if not iron_item.is_collected:
		return false
		
	# Test Copper -> Plastic Bin (Incorrect / Rejected)
	var copper_item: ScrapItem = item_scene.instantiate()
	copper_item.material_type = "copper"
	copper_item.setup_material()
	
	var credits_before_mismatch = session.game_state.credits
	var success_mismatch = session.deliver_scrap(copper_item, plastic_bin)
	if success_mismatch: # Should fail
		return false
	if session.game_state.credits != credits_before_mismatch: # No money given
		return false
	if copper_item.is_collected:
		return false
		
	# Clean up
	iron_bin.free()
	copper_bin.free()
	plastic_bin.free()
	copper_item.free()
	session.free()
	return true

func test_duplicate_delivery() -> bool:
	var session = GameSession.new()
	var bin_scene = load("res://scenes/scrap_bin.tscn")
	var item_scene = load("res://scenes/scrap_item.tscn")
	
	var iron_bin: ScrapBin = bin_scene.instantiate()
	iron_bin.accepted_type = "iron"
	
	var iron_item: ScrapItem = item_scene.instantiate()
	iron_item.material_type = "iron"
	iron_item.setup_material()
	
	# First delivery
	var first_delivery = session.deliver_scrap(iron_item, iron_bin)
	if not first_delivery:
		return false
	var credits_after_first = session.game_state.credits
	
	# Attempt second delivery on same item
	var second_delivery = session.deliver_scrap(iron_item, iron_bin)
	if second_delivery: # MUST BE FALSE
		return false
	if session.game_state.credits != credits_after_first: # MUST NOT CHANGE
		return false
		
	iron_bin.free()
	session.free()
	return true

func test_workbench_bounds() -> bool:
	var session = GameSession.new()
	var item_scene = load("res://scenes/scrap_item.tscn")
	var item: ScrapItem = item_scene.instantiate()
	item.position = Vector2(500, 250)
	item.origin_position = Vector2(500, 250)
	
	# Dropping without bin inside workbench settles
	session.deliver_scrap(item, null)
	if item.position != Vector2(500, 250):
		return false
		
	# Dropping outside workbench (e.g. Y=710) rejects safely
	item.position = Vector2(500, 710)
	session.deliver_scrap(item, null)
	# reject triggers tween back to origin
	if item.is_collected:
		return false
		
	item.free()
	session.free()
	return true

func test_magnet_purchase() -> bool:
	var state = GameState.new()
	var cost = EconomyConfig.MAGNET_COST
	
	# Insufficient credits
	state.add_credits(cost - 5)
	if state.try_purchase("magnet", cost):
		return false
	if state.is_unlocked("magnet"):
		return false
	if state.credits != (cost - 5):
		return false
		
	# Add remaining credits to meet exact cost
	state.add_credits(5)
	if not state.try_purchase("magnet", cost):
		return false
	if not state.is_unlocked("magnet"):
		return false
	if state.credits != 0:
		return false
		
	# Attempt double purchase (e.g. double click)
	state.add_credits(50)
	if state.try_purchase("magnet", cost):
		return false
	if state.credits != 50: # Must not charge again
		return false
		
	return true

func test_magnet_selectivity() -> bool:
	var session = GameSession.new()
	var magnet_scene = load("res://scenes/magnet.tscn")
	var bin_scene = load("res://scenes/scrap_bin.tscn")
	var item_scene = load("res://scenes/scrap_item.tscn")
	
	var magnet: ScrapMagnet = magnet_scene.instantiate()
	var iron_bin: ScrapBin = bin_scene.instantiate()
	iron_bin.accepted_type = "iron"
	var container = Node2D.new()
	
	magnet.setup(session, container, iron_bin)
	magnet.is_active = true
	magnet.current_state = ScrapMagnet.MagnetState.SEARCHING
	
	# Add Copper item
	var copper: ScrapItem = item_scene.instantiate()
	copper.material_type = "copper"
	copper.setup_material()
	container.add_child(copper)
	
	# Add Plastic item
	var plastic: ScrapItem = item_scene.instantiate()
	plastic.material_type = "plastic"
	plastic.setup_material()
	container.add_child(plastic)
	
	# Trigger magnet scan
	magnet._on_scan_timer_timeout()
	# Verify magnet did NOT pick copper or plastic
	if magnet.target_item != null:
		return false
		
	# Now add Iron item
	var iron: ScrapItem = item_scene.instantiate()
	iron.material_type = "iron"
	iron.setup_material()
	container.add_child(iron)
	
	# Trigger magnet scan
	magnet._on_scan_timer_timeout()
	# Verify magnet selected the iron item
	if magnet.target_item != iron:
		return false
		
	# Clean up
	iron.free()
	plastic.free()
	copper.free()
	container.free()
	iron_bin.free()
	magnet.free()
	session.free()
	return true

func test_magnet_player_protection() -> bool:
	var session = GameSession.new()
	var magnet_scene = load("res://scenes/magnet.tscn")
	var bin_scene = load("res://scenes/scrap_bin.tscn")
	var item_scene = load("res://scenes/scrap_item.tscn")
	
	var magnet: ScrapMagnet = magnet_scene.instantiate()
	var iron_bin: ScrapBin = bin_scene.instantiate()
	iron_bin.accepted_type = "iron"
	var container = Node2D.new()
	
	magnet.setup(session, container, iron_bin)
	magnet.is_active = true
	magnet.current_state = ScrapMagnet.MagnetState.SEARCHING
	
	var iron: ScrapItem = item_scene.instantiate()
	iron.material_type = "iron"
	iron.setup_material()
	iron.state = ScrapItem.State.DRAGGED # Actively held by player!
	container.add_child(iron)
	
	# Trigger magnet scan
	magnet._on_scan_timer_timeout()
	# Verify magnet did NOT steal player's dragged item!
	if magnet.target_item != null:
		return false
		
	# Player drops item back to IDLE
	iron.state = ScrapItem.State.IDLE
	magnet._on_scan_timer_timeout()
	if magnet.target_item != iron:
		return false
		
	iron.free()
	container.free()
	iron_bin.free()
	magnet.free()
	session.free()
	return true

func test_first_automation_pacing() -> float:
	# Simulates sorting progression based on material weights:
	# Iron: 50% ($2), Copper: 25% ($3), Plastic: 25% ($1)
	# Expected value per sort = 0.50*2 + 0.25*3 + 0.25*1 = 1.0 + 0.75 + 0.25 = 2.0 credits/sort
	# To reach 30 credits requires approx 15 sorts.
	# With a human sort speed of 4.5 seconds per item (including pickup, drag, delivery feedback):
	# 15 sorts * 4.5s = 67.5 seconds.
	var state = GameState.new()
	var target_cost = EconomyConfig.MAGNET_COST
	var elapsed_seconds: float = 0.0
	var rng = RandomNumberGenerator.new()
	rng.seed = 42 # deterministic seed
	
	while state.credits < target_cost and elapsed_seconds < 300.0:
		var roll = rng.randf()
		var item_val = 1
		if roll < 0.50:
			item_val = 2 # iron
		elif roll < 0.75:
			item_val = 3 # copper
		else:
			item_val = 1 # plastic
			
		# Player sorts item
		state.add_credits(item_val)
		# Average sort time: 3.5 to 5.0 seconds
		elapsed_seconds += rng.randf_range(3.5, 5.0)
		
	if state.credits >= target_cost and elapsed_seconds >= 50.0 and elapsed_seconds <= 180.0:
		return elapsed_seconds
	return 0.0

