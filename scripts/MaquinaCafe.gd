extends StaticBody

export var tempo_preparo = 3.0
var estado = "livre"
var cronometro = 0.0

onready var copo_visual = $CopoVisual
onready var liquido_visual = $CopoVisual/Liquido
onready var barra_progresso = $BarraProgresso

func _ready():
	copo_visual.visible = false
	barra_progresso.visible = false

func _process(delta):
	if estado == "preparando":
		cronometro -= delta
		var frac = clamp(1.0 - (cronometro / tempo_preparo), 0.05, 1.0)
		barra_progresso.scale.x = frac
		liquido_visual.scale.y = frac
		if cronometro <= 0.0:
			estado = "pronto"
			barra_progresso.scale.x = 1.0
			liquido_visual.scale.y = 1.0

func _input_event(camera, event, position, normal, shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT:
		if estado == "livre" and GameManager.item_na_mao == "copo" and GameManager.estoque_cafe > 0:
			GameManager.estoque_cafe -= 1
			GameManager.item_na_mao = ""
			estado = "preparando"
			cronometro = tempo_preparo
			copo_visual.visible = true
			liquido_visual.scale.y = 0.05
			barra_progresso.visible = true
			barra_progresso.scale.x = 0.05
			GameManager.verificar_estoques()
			GameManager.emit_signal("estado_atualizado")
		elif estado == "pronto" and GameManager.item_na_mao == "":
			GameManager.item_na_mao = "cafe"
			estado = "livre"
			copo_visual.visible = false
			barra_progresso.visible = false
			GameManager.emit_signal("estado_atualizado")