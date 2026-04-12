extends Panel

@onready var sprite = $Sprite

func set_texture(tex):
	if sprite and tex:
		sprite.texture = tex
