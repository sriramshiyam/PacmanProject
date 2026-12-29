extends Area2D


var speed: float = 150.0
var direction: Vector2 = Vector2.ZERO # currect direction applied to position to move
var current_junction: Junction = null # store the entered junction to check for change in direction
var move_buffer: Vector2 = Vector2.ZERO # store the input in buffer and apply the change while in a junction
var movable_direciton: Dictionary # direction variable is changed based on the valid movable directions (left, right, up, down)
var checked_with_junction: bool = false # bool check for not changing the direction immediately after once changed in a junction


func _ready() -> void:
	# move the player to a junction
	var junctions: Node2D = get_tree().get_first_node_in_group("junctions")
	var junction: Junction = junctions.get_child(0) as Junction
	global_position = junction.global_position
	movable_direciton = junction.directions

func _process(delta: float) -> void:
	movement(delta)
	check_with_junction()

func movement(delta: float) -> void:
	# change to a direction if its valid in movable direction 
	# and store it in buffer for applying the direction in a junction
	if Input.is_action_just_pressed("down"):
		if movable_direciton.has("down"):
			direction = Vector2.DOWN
		move_buffer = Vector2.DOWN
	elif Input.is_action_just_pressed("up"):
		if movable_direciton.has("up"):
			direction = Vector2.UP
		move_buffer = Vector2.UP
	elif Input.is_action_just_pressed("left"):
		if movable_direciton.has("left"):
			direction = Vector2.LEFT
		move_buffer = Vector2.LEFT
	elif Input.is_action_just_pressed("right"):
		if movable_direciton.has("right"):
			direction = Vector2.RIGHT
		move_buffer = Vector2.RIGHT
	position += direction * speed * delta

func check_with_junction() -> void:
	# if junction is not null and distance to it less than 3 proceed to check
	if current_junction and current_junction.global_position\
			.distance_squared_to(global_position) < 9 and not checked_with_junction:
		var junction_directions: Dictionary = current_junction.directions
		if move_buffer != Vector2.ZERO:
			# if move buffer is not ZERO then check if it has valid direction same as in junction directions
			# then change the direction and set position to junction for a aligned uniform movement
			if (move_buffer.y == 1 and junction_directions.has("down")) or\
			   (move_buffer.y == -1 and junction_directions.has("up")) or\
			   (move_buffer.x == 1 and junction_directions.has("right")) or\
			   (move_buffer.x == -1 and junction_directions.has("left")):
					checked_with_junction = true
					global_position = current_junction.global_position
					direction = move_buffer
					move_buffer = Vector2.ZERO
					# set movable direciton determined from direction variable
					if direction.x != 0:
						movable_direciton = {left = true, right = true}
					elif direction.y != 0:
						movable_direciton = {up = true, down = true}
			# else stop if it's a dead end
			elif (direction.y == 1 and not junction_directions.has("down")) or\
			 	 (direction.y == -1 and not junction_directions.has("up")) or\
			 	 (direction.x == 1 and not junction_directions.has("right")) or\
			 	 (direction.x == -1 and not junction_directions.has("left")):
					global_position = current_junction.global_position
					direction = Vector2.ZERO
					move_buffer = Vector2.ZERO
					movable_direciton = junction_directions # update movable direciton to junction directions on a dead end
		# stop if it's a dead end
		elif (direction.y == 1 and not junction_directions.has("down")) or\
			 (direction.y == -1 and not junction_directions.has("up")) or\
			 (direction.x == 1 and not junction_directions.has("right")) or\
			 (direction.x == -1 and not junction_directions.has("left")):
				global_position = current_junction.global_position
				direction = Vector2.ZERO
				movable_direciton = junction_directions # update movable direciton to junction directions on a dead end

func _on_area_entered(area: Area2D) -> void:
	# store the junction instance in variable to check
	if area is Junction:
		current_junction = area

func _on_area_exited(area: Area2D) -> void:
	# set null to the junction variable on exiting the junction
	# set movable direciton determined from direction variable
	if area is Junction:
		current_junction = null
		checked_with_junction = false
		if direction.x != 0:
			movable_direciton = {left = true, right = true}
		elif direction.y != 0:
			movable_direciton = {up = true, down = true}
