class_name TestRunner
extends SceneTree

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
