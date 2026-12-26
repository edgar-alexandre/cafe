extends KinematicBody

signal saiu(cliente)

export var velocidade_andar = 2.6
export var tempo_alerta_porta = 22.0
export var tempo_consumo = 8.0

var preferencia_lugar = "mesa"
var estado = "esperando_lugar"
var pedidos = []
var tempo_espera_porta = 0.0
var tempo_caminhada = 0.0
var assento_atual = null
var destino_andar = Vector3.ZERO
var fase_passo = 0.0

onready var tronco = $Tronco
onready var perna_e = $PernaE
onready var perna_d = $PernaD

func _ready():
	randomize()
	if randi() % 2 == 0:
		preferencia_lugar = "mesa"
	else:
		preferencia_lugar = "computador"

func _process(delta):
	if estado == "esperando_lugar":
		tempo_espera_porta += delta
		if tempo_espera_porta >= tempo_alerta_porta:
			GameManager.definir_alerta_fila(true)
	elif estado == "indo_sentar":
		tempo_caminhada += delta
		var pos_atual = global_transform.origin
		var alvo = Vector3(destino_andar.x, pos_atual.y, destino_andar.z)
		var direcao = alvo - pos_atual
		direcao.y = 0.0
		if direcao.length() > 0.35 and tempo_caminhada < 4.5:
			var dir_norm = direcao.normalized()
			global_transform.origin += dir_norm * velocidade_andar * delta
			look_at(pos_atual + dir_norm, Vector3.UP)
			fase_passo += delta * 10.0
			var osc = sin(fase_passo) * 0.14
			perna_e.translation.z = osc
			perna_d.translation.z = -osc
			tronco.translation.y = 0.92 + abs(sin(fase_passo)) * 0.04
		else:
			concluir_assento()
	elif estado == "consumindo":
		tempo_consumo -= delta
		if tempo_consumo <= 0.0:
			pagar_e_sair()

func _input_event(camera, event, position, normal, shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		if estado == "esperando_lugar":
			GameManager.cliente_selecionado = self
		elif estado == "esperando_pedido":
			if GameManager.item_na_mao != "" and pedidos.has(GameManager.item_na_mao):
				var entregue = GameManager.item_na_mao
				pedidos.erase(entregue)
				GameManager.item_na_mao = ""
				var valor = GameManager.obter_preco_venda(entregue)
				GameManager.adicionar_dinheiro(valor)
				if pedidos.size() == 0:
					estado = "consumindo"
					tempo_consumo = 8.0
		GameManager.abrir_dialogo_cliente(self)
		GameManager.emit_signal("estado_atualizado")

func ir_para_assento(assento):
	assento_atual = assento
	destino_andar = assento.ponto_sentar.global_transform.origin
	tempo_espera_porta = 0.0
	tempo_caminhada = 0.0
	estado = "indo_sentar"

func concluir_assento():
	if assento_atual == null:
		return
	global_transform.origin = assento_atual.ponto_sentar.global_transform.origin
	rotation = assento_atual.rotation
	perna_e.translation.z = 0.0
	perna_d.translation.z = 0.0
	tronco.translation.y = 0.82
	assento_atual.confirmar_ocupacao(self)
	estado = "esperando_pedido"
	gerar_pedidos()
	if GameManager.cliente_em_dialogo == self:
		GameManager.abrir_dialogo_cliente(self)
	GameManager.emit_signal("estado_atualizado")

func gerar_pedidos():
	pedidos.clear()
	var opcoes = ["cafe", "agua", "sandes"]
	var qtd = (randi() % 3) + 1
	for i in range(qtd):
		var escolha = opcoes[randi() % opcoes.size()]
		pedidos.append(escolha)

func pagar_e_sair():
	if GameManager.cliente_em_dialogo == self:
		GameManager.fechar_dialogo_cliente()
	if GameManager.cliente_selecionado == self:
		GameManager.cliente_selecionado = null
	if assento_atual != null:
		assento_atual.liberar()
		assento_atual = null
	emit_signal("saiu", self)
	queue_free()

func obter_texto_dialogo():
	if estado == "esperando_lugar":
		var marca = ""
		if GameManager.cliente_selecionado == self:
			marca = " (Selecionado - clique num lugar)"
		return "Cliente na porta" + marca + "\nPrefere: " + preferencia_lugar
	elif estado == "indo_sentar":
		return "A caminhar ate o lugar..."
	elif estado == "esperando_pedido":
		return "A pedir: " + ", ".join(pedidos)
	elif estado == "consumindo":
		return "A degustar o pedido..."
	return "Cliente"