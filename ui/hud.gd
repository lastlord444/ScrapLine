class_name HUD
extends CanvasLayer

signal purchase_automation_requested(machine_id: String)

@onready var credits_label: Label = $TopBar/MarginContainer/HBoxContainer/CreditsContainer/CreditsLabel
@onready var magnet_button: Button = $TopBar/MarginContainer/HBoxContainer/ActionsContainer/MagnetButton
@onready var hint_label: Label = $HintLabel
@onready var status_badge: Label = $TopBar/MarginContainer/HBoxContainer/StatusBadge

var current_credits: int = 0

func _ready() -> void:
	magnet_button.pressed.connect(_on_magnet_button_pressed)
	update_credits(0, 0)
	update_magnet_button(false, 0)

func update_credits(new_credits: int, delta: int) -> void:
	current_credits = new_credits
	credits_label.text = "CREDITS: $" + str(new_credits)
	
	if delta != 0:
		var tween = create_tween()
		credits_label.scale = Vector2(1.2, 1.2)
		tween.tween_property(credits_label, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)

func update_magnet_button(unlocked: bool, credits: int) -> void:
	if unlocked:
		magnet_button.text = "MAGNET: ACTIVE [AUTO]"
		magnet_button.disabled = true
	else:
		var cost = EconomyConfig.MAGNET_COST
		magnet_button.text = "BUY MAGNET ($" + str(cost) + ")"
		magnet_button.disabled = (credits < cost)

func _on_magnet_button_pressed() -> void:
	purchase_automation_requested.emit("magnet")

func show_notice(text: String, duration: float = 3.0) -> void:
	hint_label.text = text
	var tween = create_tween()
	hint_label.modulate.a = 1.0
	tween.tween_property(hint_label, "modulate:a", 0.0, 0.5).set_delay(duration)
