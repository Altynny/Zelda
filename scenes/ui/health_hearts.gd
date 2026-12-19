extends Control

const ATLAS: Texture2D = preload("res://assets/interface/health_hearts.png")
const CELL_SIZE := 12
const HEART_SIZE := 24
const SPACING := 4
const HEALTH_PER_HEART := 2

var _current := 0
var _maximum := 0


func _ready() -> void:
	resized.connect(queue_redraw)


func update_health(current: int, maximum: int) -> void:
	_maximum = maximum
	_current = clampi(current, 0, maximum)
	queue_redraw()


func _draw() -> void:
	var slot := HEART_SIZE + SPACING
	var hearts_per_row := maxi(1, floori((size.x + SPACING) / slot))
	var heart_count := ceili(float(_maximum) / HEALTH_PER_HEART)

	for index in heart_count:
		var fill := clampi(_current - index * HEALTH_PER_HEART, 0, HEALTH_PER_HEART)
		var column := index % hearts_per_row
		var row := floori(float(index) / hearts_per_row)
		var destination := Rect2(column * slot, row * slot, HEART_SIZE, HEART_SIZE)
		var source := Rect2(fill * CELL_SIZE, 0, CELL_SIZE, CELL_SIZE)
		draw_texture_rect_region(ATLAS, destination, source)
