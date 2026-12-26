extends StaticBody

func _input_event(camera, event, position, normal, shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		if GameManager.item_na_mao == "" and GameManager.estoque_sandes > 0:
			GameManager.estoque_sandes -= 1
			GameManager.item_na_mao = "sandes"
			GameManager.verificar_estoques()
			GameManager.emit_signal("estado_atualizado")