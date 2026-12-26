extends Spatial

export(PackedScene) var cena_cliente
export var intervalo_spawn = 14.0
export var tempo_alerta_porta = 22.0

onready var ponto_porta = $PontoPorta
onready var menu_pausa = $UI/MenuPausa
onready var menu_compra = $UI/MenuCompra
onready var hud = $UI/HUD

var assentos = []
var timer_spawn = 5.0
var clientes_ativos = []

func _ready():
	coletar_assentos(self)
	hud.connect("abrir_compra", self, "_on_abrir_compra")
	hud.connect("abrir_pausa", self, "_on_abrir_pausa")
	menu_pausa.visible = false
	menu_compra.visible = false
	GameManager.verificar_estoques()

func coletar_assentos(no):
	for filho in no.get_children():
		if filho.has_method("liberar") and filho.has_method("confirmar_ocupacao"):
			assentos.append(filho)
		coletar_assentos(filho)

func _process(delta):
	if Input.is_action_just_pressed("ui_cancel"):
		_on_abrir_pausa()

	var ha_fila_atrasada = false
	for c in clientes_ativos:
		if is_instance_valid(c) and c.estado == "esperando_lugar" and c.tempo_espera_porta >= tempo_alerta_porta:
			ha_fila_atrasada = true
	GameManager.definir_alerta_fila(ha_fila_atrasada)

	if not cafe_esta_cheio():
		timer_spawn -= delta
		if timer_spawn <= 0.0:
			spawn_cliente()
			timer_spawn = intervalo_spawn

func cafe_esta_cheio():
	var vagas_livres = 0
	for a in assentos:
		if not a.ocupado and not a.reservado:
			vagas_livres += 1
	return clientes_ativos.size() >= assentos.size() or vagas_livres == 0

func spawn_cliente():
	if cena_cliente == null:
		return
	var cliente = cena_cliente.instance()
	add_child(cliente)
	var offset = Vector3((clientes_ativos.size() % 3) * 1.15 - 1.15, 0.0, 0.0)
	cliente.global_transform.origin = ponto_porta.global_transform.origin + offset
	cliente.connect("saiu", self, "_on_cliente_saiu")
	clientes_ativos.append(cliente)
	GameManager.registrar_cliente()

func _on_cliente_saiu(cliente):
	clientes_ativos.erase(cliente)
	GameManager.remover_cliente()

func _on_abrir_compra():
	menu_compra.visible = not menu_compra.visible
	menu_compra.atualizar_valores()

func _on_abrir_pausa():
	menu_pausa.visible = not menu_pausa.visible
	get_tree().paused = menu_pausa.visible
