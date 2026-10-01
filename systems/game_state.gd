class_name GameState
extends RefCounted

## Authoritative runtime state owner for ScrapLine.
## Pure data and rule validator. Not an Autoload singleton.

signal credits_changed(new_credits: int, delta: int)
signal automation_unlocked(machine_id: String)

var credits: int = 0
var automations: Dictionary = {
	"magnet": false
}

func add_credits(amount: int) -> void:
	if amount <= 0:
		return
	credits += amount
	credits_changed.emit(credits, amount)

func can_afford(cost: int) -> bool:
	return cost > 0 and credits >= cost

func try_purchase(item_id: String, cost: int) -> bool:
	if not can_afford(cost):
		return false
	if automations.get(item_id, false):
		return false # Prevent double purchase
	credits -= cost
	automations[item_id] = true
	credits_changed.emit(credits, -cost)
	automation_unlocked.emit(item_id)
	return true

func is_unlocked(item_id: String) -> bool:
	return automations.get(item_id, false)
