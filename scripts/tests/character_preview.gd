extends Node2D
@export var background_texture: Texture2D

func _ready() -> void:
	var background := Sprite2D.new()
	background.name = "GeneratedKolkataBackground"
	background.texture = background_texture
	background.centered = false
	background.scale = Vector2(1280.0 / background_texture.get_width(), 720.0 / background_texture.get_height())
	background.position = Vector2.ZERO
	add_child(background)
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(24, 20)
	layer.add_child(panel)
	var text := Label.new()
	text.add_theme_font_size_override("font_size", 22)
	text.text = "KOLKATA ART PREVIEW  •  ENVIRONMENT CONCEPT\nCharacter art pending: source images are references, not sprites.\nNo generated Shinchan, Shiro or Action Kamen art is shown.\nWASD / arrows: test movement   •   Esc: pause\nBackground: fictional North Kolkata lane; generated concept, unapproved."
	panel.add_child(text)
