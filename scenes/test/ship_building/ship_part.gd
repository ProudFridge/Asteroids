extends Node
class_name ShipPart

## Amount of cells each part takes on the grid
var part_size: Vector2 = Vector2.ONE
var color: Color = Color.BLUE

func _init(color: Color) -> void:
	self.color = color
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
