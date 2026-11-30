extends Node2D
class_name ShipBuilding

var ship: Player

# TODO: change to a ressource that contaisn the texture of the block and the size and its own grid size
# also enum for grid sizes or maybe base it off the item size
var chosen_block: int = 0
var current_grid_position: Vector2 = Vector2.ZERO
var current_smaller_grid_position: Vector2 = Vector2.ZERO

@export var texture: Texture
@export var grid_size: Vector2 = Vector2(50, 50)
var original_grid_size: Vector2 = grid_size
#var grid_size_modifier: Vector2 = Vector2.ONE:
	#set(new_value):
		#grid_size_modifier = new_value
		#grid_size *= grid_size_modifier
@export var smaller_grid_size: Vector2 = Vector2(13, 50)
@export var ship_part_settings: Array[ShipPartSetting] = []

#var grid: Dictionary[Vector2, Color] = {}
var grid: Dictionary[Vector2, ShipPart] = {}
var smaller_grid: Dictionary[Vector2, ShipPart] = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grid[Vector2(0,0)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(0,1)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(0,2)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(0,3)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(0,4)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(1,1)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(1,2)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(2,2)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(2,3)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(3,3)] = ShipPart.new(Color.ALICE_BLUE)
	grid[Vector2(3,4)] = ShipPart.new(Color.ALICE_BLUE)

func _draw() -> void:
	var drawing_position: Vector2 = current_grid_position * grid_size
	
	draw_circle(drawing_position + grid_size / 2, 10, Color.WHITE, true)
	draw_texture_rect(texture, Rect2(drawing_position, grid_size), false)
	draw_rect(Rect2(drawing_position, grid_size), Color.WHITE, false)
	
	for coords: Vector2 in grid:
		var ship_part: ShipPart = grid.get(coords)
		if ship_part.ship_part_setting != null:
			draw_texture_rect(ship_part.ship_part_setting.texture, Rect2(coords * grid_size, Vector2(ship_part.part_size.x * grid_size.x, ship_part.part_size.y * grid_size.y)), false)
		else:
		#draw_rect(Rect2(coords * grid_size, Vector2(grid_size.x + ship_part.part_size.x * grid_size.x, grid_size.y + ship_part.part_size.y * grid_size.y)), ship_part.color, false)
			draw_rect(Rect2(coords * grid_size, Vector2(ship_part.part_size.x * grid_size.x, ship_part.part_size.y * grid_size.y)), ship_part.color, false)
		#for i: int in ship_part.part_size.x:
			#print(i)
			#for j: int in ship_part.part_size.y:
				#draw_rect(Rect2(coords * grid_size, Vector2(grid_size.x + i * grid_size.x, grid_size.y + j * grid_size.y)), ship_part.color, false)
	
	for vec: Vector2 in smaller_grid:
		draw_rect(Rect2(vec * smaller_grid_size, smaller_grid_size), smaller_grid.get(vec).color, false)
		
	if Input.is_action_pressed("left_click"):
		if !grid.has(current_grid_position) and _check_surrounding_cells(current_grid_position):
			var ship_part_set: ShipPartSetting = ship_part_settings.get(randi_range(0, ship_part_settings.size() - 1))
			#grid[current_grid_position] = ShipPart.new(Color.RED, Vector2(4, 5))
			grid[current_grid_position] = ShipPart.new(Color.RED, Vector2.ONE, ship_part_set)
			
		if !smaller_grid.has(current_smaller_grid_position):
			smaller_grid[current_smaller_grid_position] = ShipPart.new(Color.BLUE)
	
	if Input.is_action_pressed("right_click"):
		if grid.has(current_grid_position):
			grid.erase(current_grid_position)


#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("decrease_grid_size"):
		##grid_size *= 0.5
		#grid_size_modifier *= 0.5
		#print(grid_size)
		#print(grid_size_modifier)
	#
	#if event.is_action_pressed("increase_grid_size"):
		##grid_size *= 2
		#grid_size_modifier *= 1.5
		#print(grid_size)
		#print(grid_size_modifier)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()
	var mouse_position: Vector2 = get_local_mouse_position()
	current_grid_position = Vector2(floor((mouse_position.x) / grid_size.x) , floor((mouse_position.y) / grid_size.y))
	current_smaller_grid_position = Vector2(floor((mouse_position.x) / smaller_grid_size.x) , floor((mouse_position.y) / smaller_grid_size.y))
	pass


func _set_grid_size(grid_sizes: GRID_SIZES) -> void:
	match GRID_SIZES:
		GRID_SIZES.HALF:
			grid_size *= 0.5


## Check if any of the surrounding cells has a part
## Returns true if any of them do, otherwise false
func _check_surrounding_cells(grid_position: Vector2) -> bool:
	if grid.has(grid_position + Vector2.RIGHT) or grid.has(grid_position + Vector2.LEFT) or grid.has(grid_position + Vector2.UP) or grid.has(grid_position + Vector2.DOWN):
		return true
	else:
		return false
	
func _generate_collision_shape() -> PackedVector2Array:
	var polygon: PackedVector2Array = []
	
	# Assume (0,0) is always taken
	var pointer: Vector2 = Vector2.ZERO
	
	# Start from the center and go up until the pointer hits the edge
	while grid.has(pointer + Vector2.UP):
		pointer += Vector2.UP
	polygon.append(pointer)
	
	# Store the original pointer value and find the first cell to the right
	var original_pointer_position: Vector2 = pointer
	pointer = _find_next_clockwise(pointer)
	polygon.append(pointer)
	
	while original_pointer_position != _find_next_clockwise(pointer):
		pointer = +_find_next_clockwise(pointer)
		polygon.append(pointer)
	
	return polygon

# Traverses the cells around another cell and returns the first cell that the method meets
# Returns the original grid_position if there's nothing around it
# TODO: maybe add bool to etermine if its either clockwise or anticlockwise
func _find_next_clockwise(grid_position: Vector2) -> Vector2:
	if grid.has(grid_position + Vector2.RIGHT):
		return grid_position + Vector2.RIGHT
	elif grid.has(grid_position + Vector2.RIGHT + Vector2.DOWN):
		return grid_position + Vector2.RIGHT + Vector2.DOWN
	elif grid.has(grid_position + Vector2.DOWN):
		return grid_position + Vector2.DOWN
	elif grid.has(grid_position + Vector2.DOWN + Vector2.LEFT):
		return grid_position + Vector2.DOWN + Vector2.LEFT
	elif grid.has(grid_position + Vector2.LEFT):
		return grid_position + Vector2.LEFT
	elif grid.has(grid_position + Vector2.LEFT + Vector2.UP):
		return grid_position + Vector2.LEFT + Vector2.UP
	elif grid.has(grid_position + Vector2.UP):
		return grid_position + Vector2.UP
	elif grid.has(grid_position + Vector2.UP + Vector2.RIGHT):
		return grid_position + Vector2.UP + Vector2.RIGHT
	else:
		return grid_position
		
enum GRID_SIZES {
	HALF
}
