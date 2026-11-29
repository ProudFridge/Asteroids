extends Node2D
class_name ShipBuilding

# TODO: change to a ressource that contaisn the texture of the block and the size and its own grid size
# also enum for grid sizes
var chosen_block: int = 0
var current_grid_position: Vector2 = Vector2.ZERO

@export var texture: Texture
@export var grid_size: Vector2 = Vector2(500, 500)

var grid: Dictionary[Vector2, Color] = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grid[Vector2(0,0)] = Color.WHITE
	grid[Vector2(0,1)] = Color.AQUA
	grid[Vector2(0,2)] = Color.AQUA
	grid[Vector2(0,3)] = Color.AQUA
	grid[Vector2(0,4)] = Color.AQUA
	grid[Vector2(1,1)] = Color.AQUA
	grid[Vector2(1,2)] = Color.AQUA
	grid[Vector2(2,2)] = Color.AQUA
	grid[Vector2(2,3)] = Color.AQUA
	grid[Vector2(3,3)] = Color.AQUA
	grid[Vector2(3,4)] = Color.AQUA

func _draw() -> void:
	var drawing_position: Vector2 = current_grid_position * grid_size
	
	print(current_grid_position)
	
	draw_circle(drawing_position + grid_size / 2, 10, Color.WHITE, true)
	draw_texture_rect(texture, Rect2(drawing_position, grid_size), false)
	draw_rect(Rect2(drawing_position, grid_size), Color.WHITE, false)
	
	for vec: Vector2 in grid:
		draw_rect(Rect2(vec * grid_size, grid_size), grid.get(vec), false)
		
		
	if Input.is_action_pressed("left_click"):
		if !grid.has(current_grid_position):
			grid[current_grid_position] = Color.BLUE
	
	if Input.is_action_pressed("right_click"):
		if grid.has(current_grid_position):
			grid.erase(current_grid_position)
		

#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("left_click"):
		#if !grid.has(current_grid_position):
			#grid[current_grid_position] = Color.BLUE
	#
	#if event.is_action_pressed("right_click"):
		#if grid.has(current_grid_position):
			#grid.erase(current_grid_position)
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()
	var mouse_position: Vector2 = get_local_mouse_position()
	current_grid_position = Vector2(floor((mouse_position.x) / grid_size.x) , floor((mouse_position.y) / grid_size.y))
	pass
