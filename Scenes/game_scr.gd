extends Control


@onready var sound: AudioStreamPlayer = $Sound
@onready var grid: GridContainer = $MarginContainer/HBoxContainer/GRID
@onready var scorer: Scorer = $Scorer
@onready var moves_label: Label = $MarginContainer/HBoxContainer/MC/VB/HB/MovesLabel
@onready var pairs_label: Label = $MarginContainer/HBoxContainer/MC/VB/HB2/PairsLabel

const MEMORY_TILE = preload("res://Scenes/memory_tile.tscn")

func _ready() -> void:
	pass 

func add_memory_tile(image: Texture2D, frame: Texture2D) -> void:
	var mt: MemoryTile = MEMORY_TILE.instantiate()
	grid.add_child(mt)
	mt.setup(image, frame)


func _enter_tree() -> void:
	SignalHub.on_level_selected.connect(on_level_selected)

func on_level_selected(level_num: int) -> void:
	var lds: LevelDataSelector = LevelDataSelector.get_level_selection(level_num)
	
	var fi: Texture2D = ImageManager.get_random_frame_image()
	
	grid.columns = lds.get_num_cols()
	
	for im in lds.get_selected_images():
		add_memory_tile(im, fi)
	
	scorer.clear_new_game(lds.get_target_pairs())
	
func _process(delta: float) -> void:
	moves_label.text = scorer.get_moves_made_str()
	pairs_label.text = scorer.get_pairs_made_str()


func _on_exit_button_pressed() -> void:
	for t in grid.get_children():
		t.queue_free()
	SoundManager.play_button_click(sound)
	SignalHub.emit_on_game_exit_pressed()
