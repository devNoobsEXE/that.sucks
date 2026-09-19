extends Area3D

## Wird von main.gd vor dem Hinzufügen zur Szene gesetzt - erlaubt unterschiedlich
## wertvollen Müll (Stummel, aber auch Essensreste usw.) über dieselbe Szene.
var value: int = 1

signal collected(pos: Vector3, value: int)

func _ready():
	add_to_group("cigarette")
	area_entered.connect(_on_area_entered)

func _on_area_entered(area):
	if "PickupArea" in area.name:
		collect()

func collect():
	collected.emit(global_position, value)
	queue_free()
