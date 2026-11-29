class_name Arcade
extends StaticBody3D

@export var arcadeSubviewport: SubViewport
@export var screenQuad: MeshInstance3D

var player: Player = null
var lastMousePos := Vector2.ZERO

func startArcade(player: Player):
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	player.process_mode = Node.PROCESS_MODE_DISABLED
	self.player = player
	arcadeSubviewport.propagate_call("on_arcade_interact", [true])

func stopArcade():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	player.process_mode = Node.PROCESS_MODE_INHERIT
	player = null
	arcadeSubviewport.propagate_call("on_arcade_interact", [false])

func _input(event: InputEvent) -> void:
	if not player:
		return
	
	if event.is_action_pressed("exit_arcade"):
		stopArcade()
		get_viewport().set_input_as_handled()
		return
	
	if event is InputEventMouse:
		var e := event.duplicate() as InputEventMouse
		
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var center := Vector2(arcadeSubviewport.size) / 2.0
			e.position = center
			e.global_position = center
		else:
			var pos = screenToViewport(event.position)
			if pos == null:
				get_viewport().set_input_as_handled()
				return
			e.position = pos
			e.global_position = pos
			if e is InputEventMouseMotion:
				e.relative = pos - lastMousePos
			lastMousePos = pos
		arcadeSubviewport.push_input(e, true)
	else:
		arcadeSubviewport.push_input(event)

func screenToViewport(screenPos: Vector2):
	var from := player.camera.project_ray_origin(screenPos)
	var dir := player.camera.project_ray_normal(screenPos)
	
	var inv := screenQuad.global_transform.affine_inverse()
	var o := inv * from
	var d := inv.basis * dir
	if is_zero_approx(d.z):
		return null
	var t := -o.z / d.z
	if t < 0.0:
		return null
	var hit := o + d * t

	var size := (screenQuad.mesh as QuadMesh).size
	var uv := Vector2(hit.x / size.x + 0.5, 0.5 - hit.y / size.y)
	return uv * Vector2(arcadeSubviewport.size)
