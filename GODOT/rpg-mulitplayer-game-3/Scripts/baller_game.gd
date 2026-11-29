extends SubViewport

@export var Levels: Array[PackedScene]
var level_finished:bool = false

var level:int = 0

var currentScene: Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	currentScene = get_child(0);


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func next_level():
	if !level_finished:
		level_finished = true
		level += 1
		replace_scene(Levels[level])
		await get_tree().create_timer(0.1).timeout
		level_finished = false

func reload_level():
	replace_scene(Levels[level])

func get_level() -> int:
	return level

func replace_scene(new_scene: PackedScene):
	if is_instance_valid(currentScene):
		remove_child(currentScene)
		currentScene.queue_free()
	currentScene = new_scene.instantiate()
	add_child(currentScene)
