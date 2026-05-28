class_name CollisionProfile2D
extends Resource

@export_enum("Rectangle", "Circle") var shape_type := "Rectangle"
@export var size := Vector2(48.0, 32.0)
@export var radius := 24.0
@export var graze_padding := Vector2(36.0, 32.0)


func make_shape() -> Shape2D:
	if shape_type == "Circle":
		var circle := CircleShape2D.new()
		circle.radius = radius
		return circle
	var rect := RectangleShape2D.new()
	rect.size = size
	return rect
