extends StaticBody

export(String, "mesa", "computador") var tipo_assento = "mesa"
var ocupado = false
var reservado = false
var cliente_atual = null
onready var ponto_sentar = $PontoSentar

func _input_event(camera, event, position, normal, shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		if not ocupado and not reservado and GameManager.cliente_selecionado != null:
			var cliente = GameManager.cliente_selecionado
			if cliente.estado == "esperando_lugar" and cliente.preferencia_lugar == tipo_assento:
				reservado = true
				cliente_atual = cliente
				cliente.ir_para_assento(self)
				GameManager.cliente_selecionado = null
				GameManager.abrir_dialogo_cliente(cliente)
				GameManager.emit_signal("estado_atualizado")

func confirmar_ocupacao(cliente):
	ocupado = true
	reservado = false
	cliente_atual = cliente

func liberar():
	ocupado = false
	reservado = false
	cliente_atual = null