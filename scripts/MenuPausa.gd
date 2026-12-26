extends Control

onready var btn_continuar = $Painel/VBox/BtnContinuar
onready var btn_config = $Painel/VBox/BtnConfig
onready var btn_inicio = $Painel/VBox/BtnInicio
onready var btn_sair = $Painel/VBox/BtnSair
onready var painel_config = $PainelConfig
onready var slider_vol = $PainelConfig/VBox/SliderVolume
onready var check_tela = $PainelConfig/VBox/CheckTelaCheia
onready var btn_fechar_config = $PainelConfig/VBox/BtnFecharConfig

func _ready():
	btn_continuar.connect("pressed", self, "_on_continuar")
	btn_config.connect("pressed", self, "_on_config")
	btn_inicio.connect("pressed", self, "_on_inicio")
	btn_sair.connect("pressed", self, "_on_sair")
	btn_fechar_config.connect("pressed", self, "_on_fechar_config")
	slider_vol.value = GameManager.volume_geral
	check_tela.pressed = GameManager.tela_cheia
	painel_config.visible = false

func _on_continuar():
	visible = false
	get_tree().paused = false

func _on_config():
	painel_config.visible = true

func _on_fechar_config():
	GameManager.volume_geral = slider_vol.value
	GameManager.tela_cheia = check_tela.pressed
	GameManager.salvar_configuracoes()
	painel_config.visible = false

func _on_inicio():
	GameManager.salvar_jogo()
	get_tree().paused = false
	get_tree().change_scene("res://cenas/ui/MenuInicial.tscn")

func _on_sair():
	GameManager.salvar_jogo()
	get_tree().quit()