extends TextureRect

@onready var mus_index := AudioServer.get_bus_index("Music")
@onready var sfx_index := AudioServer.get_bus_index("SFX")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(db_to_linear(1.8))
	var m_volume := AudioServer.get_bus_volume_linear(mus_index)
	$MSlider.value = m_volume

	var sfx_volume := AudioServer.get_bus_volume_linear(sfx_index)
	$SFXSlider.value = sfx_volume


func _on_m_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(mus_index, value)


func _on_sfx_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(sfx_index, value)
