extends Node
class_name ShipPart

## Amount of cells each part takes on the grid
var part_size: Vector2 = Vector2.ONE:
	set(value):
		part_size.x = max(1, value.x)
		part_size.y = max(1, value.y)
var color: Color = Color.BLUE
var texture: Texture
var ship_part_setting: ShipPartSetting

func _init(color: Color, part_size: Vector2 = Vector2.ONE, ship_part_setting: ShipPartSetting = null) -> void:
	self.color = color
	self.part_size = part_size
	self.ship_part_setting = ship_part_setting
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
