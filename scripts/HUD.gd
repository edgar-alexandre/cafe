extends Control

signal abrir_compra
signal abrir_pausa

onready var lbl_clientes = $PainelTopo/HBox/LblClientes
onready var lbl_dinheiro = $PainelTopo/HBox/LblDinheiro
onready var lbl_mao = $PainelTopo/HBox/LblMao
onready var lbl_alerta_produto = $PainelAlertas/VBox/LblAlertaProduto
onready var lbl_alerta_fila = $PainelAlertas/VBox/LblAlertaFila
onready var btn_compra = $PainelTopo/HBox/BtnCompra
onready var btn_pausa = $PainelTopo/HBox/BtnPausa

onready var caixa_dialogo = $CaixaDialogo
onready var lbl_dialogo = $CaixaDialogo/VBox/LblDialogo
onready var btn_fechar_dialogo = $CaixaDialogo/VBox/BtnFecharDialogo

func _ready():
	GameManager.connect("estado_atualizado", self, "atualizar_hud")
	GameManager.connect("alerta_produto", self, "_on_alerta_produto")
	GameManager.connect("alerta_fila", self, "_on_alerta_fila")
	GameManager.connect("cliente_inspecionado", self, "_on_cliente_inspecionado")
	btn_compra.connect("pressed", self, "_on_btn_compra")
	btn_pausa.connect("pressed", self, "_on_btn_pausa")
	btn_fechar_dialogo.connect("pressed", self, "_on_fechar_dialogo")
	lbl_alerta_fila.visible = false
	caixa_dialogo.visible = false
	atualizar_hud()

func _process(delta):
	if caixa_dialogo.visible:
		if is_instance_valid(GameManager.cliente_em_dialogo):
			lbl_dialogo.text = GameManager.cliente_em_dialogo.obter_texto_dialogo()
		else:
			caixa_dialogo.visible = false

func atualizar_hud():
	lbl_clientes.text = "Clientes: " + str(GameManager.clientes_no_cafe)
	lbl_dinheiro.text = "Dinheiro: $" + str(GameManager.dinheiro)
	var mao = GameManager.item_na_mao
	if mao == "":
		mao = "Nenhuma"
	lbl_mao.text = "Na mao: " + mao

func _on_cliente_inspecionado(cliente):
	if cliente != null and is_instance_valid(cliente):
		caixa_dialogo.visible = true
		lbl_dialogo.text = cliente.obter_texto_dialogo()
	else:
		caixa_dialogo.visible = false

func _on_fechar_dialogo():
	GameManager.fechar_dialogo_cliente()

func _on_alerta_produto(texto):
	lbl_alerta_produto.text = texto
	lbl_alerta_produto.visible = texto != ""

func _on_alerta_fila(ativo):
	lbl_alerta_fila.visible = ativo

func _on_btn_compra():
	emit_signal("abrir_compra")

func _on_btn_pausa():
	emit_signal("abrir_pausa")