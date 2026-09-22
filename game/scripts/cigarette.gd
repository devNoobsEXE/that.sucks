extends Area3D

## Wird von main.gd vor dem Hinzufügen zur Szene gesetzt - erlaubt unterschiedlich
## wertvollen Müll (Stummel, aber auch Essensreste usw.) über dieselbe Szene.
var value: int = 1

## Entscheidung 2026-09-20: Standard ist manuelles Aufheben mit F (main.gd:find_nearby_litter()
## ruft dafür collect() direkt auf, unabhängig von diesem Flag). Die Area3D-Überlappung hier
## sammelt nur noch automatisch ein, wenn das "Ladungsballon"-Upgrade gekauft wurde - main.gd
## setzt dieses Flag beim Spawnen (spawn_single_cigarette()) bzw. beim Kauf für schon
## liegenden Müll nach (apply_upgrade("balloon")).
var auto_collect_enabled: bool = false

signal collected(pos: Vector3, value: int)

func _ready():
	add_to_group("cigarette")
	area_entered.connect(_on_area_entered)

func _on_area_entered(area):
	if auto_collect_enabled and "PickupArea" in area.name:
		collect()

func collect():
	collected.emit(global_position, value)
	queue_free()
