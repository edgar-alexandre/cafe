extends Control

onready var lbl_copo = $Painel/VBox/LinhaCopo/LblCopo
onready var lbl_cafe = $Painel/VBox/LinhaCafe/LblCafe
onready var lbl_agua = $Painel/VBox/LinhaAgua/LblAgua
onready var lbl_sandes = $Painel/VBox/LinhaSandes/LblSandes

onready var btn_copo = $Painel/VBox/LinhaCopo/BtnCopo
onready var btn_cafe = $Painel/VBox/LinhaCafe/BtnCafe
onready var btn_agua = $Painel/VBox/LinhaAgua/BtnAgua
onready var btn_sandes = $Painel/VBox/LinhaSandes/BtnSandes
onready var btn_fechar = $Painel/VBox/BtnFechar

func _ready():
	btn_copo.connect("pressed", self, "_comprar", ["copo"])
	btn_cafe.connect("pressed", self, "_comprar", ["cafe"])
	btn_agua.connect("pressed", self, "_comprar", ["agua"])
	btn_sandes.connect("pressed", self, "_comprar", ["sandes"])
	btn_fechar.connect("pressed", self, "_fechar")
	atualizar_valores()

func atualizar_valores():
	lbl_copo.text = "Copo (Estoque: " + str(GameManager.estoque_copo) + ") - $" + str(GameManager.preco_compra_copo)
	lbl_cafe.text = "Cafe (Estoque: " + str(GameManager.estoque_cafe) + ") - $" + str(GameManager.preco_compra_cafe)
	lbl_agua.text = "Agua (Estoque: " + str(GameManager.estoque_agua) + ") - $" + str(GameManager.preco_compra_agua)
	lbl_sandes.text = "Sandes (Estoque: " + str(GameManager.estoque_sandes) + ") - $" + str(GameManager.preco_compra_sandes)

func _comprar(tipo):
	GameManager.comprar_produto(tipo, 5)
	atualizar_valores()

func _fechar():
	visible = false