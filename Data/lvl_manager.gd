extends Node2D

## Number of items that affect the rocket builder before the level ends.
@export var ROCKET_SLOTS: int = 5

var rocket_part_count: int = 0 # visible rocket pieces
var trash_part_count: int = 0 # visible trash in rocket ports
var delivered_item_count: int = 0
var correctly_sorted_rocket_parts: int = 0

@onready var _rocket_label: Label = %RocketCount
@onready var _trash_label: Label = %TrashCount
@onready var progress_label: Label = $CanvasLayer/ProgressLabel

func _ready() -> void:
	var rocket_builder := get_tree().current_scene.get_node("RocketBuilder")
	rocket_builder.connect("build_changed", _on_rocket_builder_changed)
	find_item_nodes(get_tree().current_scene)
	_update_labels()

func find_item_nodes(node: Node) -> void:
	if node.get_script() == preload("res://Data/Conveyor/receiving_port.gd"):
		if node.has_signal("item_fed"):
			node.item_fed.connect(_on_builder_item_fed.bind(node.port_type))

	# Search all children recursively
	for child in node.get_children():
		find_item_nodes(child)


func _on_builder_item_fed(item_type: int, _visual_index: int, port_type: String) -> void:
	if port_type == "trash" and item_type != Item.Type.METAL:
		return

	if port_type == "metal" and item_type == Item.Type.METAL:
		correctly_sorted_rocket_parts += 1

	print("incrementing")
	delivered_item_count += 1
	print("rocket", rocket_part_count)
	print("trash", trash_part_count)
	_update_labels()
	if delivered_item_count >= ROCKET_SLOTS:
		LevelFlow.complete_level(calculate_score())

func _on_rocket_builder_changed(visible_parts: int, rocket_parts: int) -> void:
	rocket_part_count = rocket_parts
	trash_part_count = visible_parts - rocket_parts
	_update_labels()

func _update_labels() -> void:
	progress_label.text = "{}/{}".format([str(delivered_item_count),ROCKET_SLOTS], "{}")
	_rocket_label.text = str(rocket_part_count)
	_trash_label.text = str(trash_part_count)


func calculate_score() -> int:
	return correctly_sorted_rocket_parts
