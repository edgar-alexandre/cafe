extends Node

signal estado_atualizado
signal alerta_produto(texto)
signal alerta_fila(ativo)
signal cliente_inspecionado(cliente)

var dinheiro = 200.0
var estoque_copo = 8
var estoque_cafe = 8
var estoque_agua = 8
var estoque_sandes = 8

var preco_compra_copo = 2.0
var preco_compra_cafe = 5.0
var preco_compra_agua = 3.0
var preco_compra_sandes = 10.0

var clientes_no_cafe = 0
var cliente_selecionado = null
var cliente_em_dialogo = null
var item_na_mao = ""

var caminho_save = "user://cybercafe_save.cfg"
var volume_geral = 1.0
var tela_cheia = false

func _ready():
	carregar_configuracoes()

func obter_preco_venda(tipo):
	if tipo == "cafe":
		return round((preco_compra_cafe + preco_compra_copo) * 1.10 * 100.0) / 100.0
	if tipo == "agua":
		return round((preco_compra_agua + preco_compra_copo) * 1.10 * 100.0) / 100.0
	if tipo == "sandes":
		return round(preco_compra_sandes * 1.10 * 100.0) / 100.0
	return 0.0

func adicionar_dinheiro(valor):
	dinheiro = round((dinheiro + valor) * 100.0) / 100.0
	emit_signal("estado_atualizado")

func comprar_produto(tipo, quantidade):
	var custo = 0.0
	if tipo == "copo":
		custo = preco_compra_copo * quantidade
		if dinheiro >= custo:
			dinheiro = round((dinheiro - custo) * 100.0) / 100.0
			estoque_copo += quantidade
			emit_signal("estado_atualizado")
			verificar_estoques()
			return true
	elif tipo == "cafe":
		custo = preco_compra_cafe * quantidade
		if dinheiro >= custo:
			dinheiro = round((dinheiro - custo) * 100.0) / 100.0
			estoque_cafe += quantidade
			emit_signal("estado_atualizado")
			verificar_estoques()
			return true
	elif tipo == "agua":
		custo = preco_compra_agua * quantidade
		if dinheiro >= custo:
			dinheiro = round((dinheiro - custo) * 100.0) / 100.0
			estoque_agua += quantidade
			emit_signal("estado_atualizado")
			verificar_estoques()
			return true
	elif tipo == "sandes":
		custo = preco_compra_sandes * quantidade
		if dinheiro >= custo:
			dinheiro = round((dinheiro - custo) * 100.0) / 100.0
			estoque_sandes += quantidade
			emit_signal("estado_atualizado")
			verificar_estoques()
			return true
	return false

func verificar_estoques():
	var baixos = []
	if estoque_copo <= 2:
		baixos.append("Copos: " + str(estoque_copo))
	if estoque_cafe <= 2:
		baixos.append("Cafe: " + str(estoque_cafe))
	if estoque_agua <= 2:
		baixos.append("Agua: " + str(estoque_agua))
	if estoque_sandes <= 2:
		baixos.append("Sandes: " + str(estoque_sandes))
	if baixos.size() > 0:
		emit_signal("alerta_produto", "A terminar: " + ", ".join(baixos))
	else:
		emit_signal("alerta_produto", "")

func registrar_cliente():
	clientes_no_cafe += 1
	emit_signal("estado_atualizado")

func remover_cliente():
	clientes_no_cafe = max(0, clientes_no_cafe - 1)
	if cliente_selecionado == null:
		emit_signal("estado_atualizado")

func definir_alerta_fila(ativo):
	emit_signal("alerta_fila", ativo)

func abrir_dialogo_cliente(cliente):
	cliente_em_dialogo = cliente
	emit_signal("cliente_inspecionado", cliente)

func fechar_dialogo_cliente():
	cliente_em_dialogo = null
	emit_signal("cliente_inspecionado", null)

func salvar_jogo():
	var cfg = ConfigFile.new()
	cfg.set_value("jogo", "dinheiro", dinheiro)
	cfg.set_value("jogo", "estoque_copo", estoque_copo)
	cfg.set_value("jogo", "estoque_cafe", estoque_cafe)
	cfg.set_value("jogo", "estoque_agua", estoque_agua)
	cfg.set_value("jogo", "estoque_sandes", estoque_sandes)
	cfg.set_value("config", "volume", volume_geral)
	cfg.set_value("config", "tela_cheia", tela_cheia)
	cfg.save(caminho_save)

func carregar_jogo():
	var cfg = ConfigFile.new()
	var err = cfg.load(caminho_save)
	if err == OK:
		dinheiro = cfg.get_value("jogo", "dinheiro", 200.0)
		estoque_copo = cfg.get_value("jogo", "estoque_copo", 8)
		estoque_cafe = cfg.get_value("jogo", "estoque_cafe", 8)
		estoque_agua = cfg.get_value("jogo", "estoque_agua", 8)
		estoque_sandes = cfg.get_value("jogo", "estoque_sandes", 8)
		clientes_no_cafe = 0
		cliente_selecionado = null
		cliente_em_dialogo = null
		item_na_mao = ""
		emit_signal("estado_atualizado")
		return true
	return false

func tem_save():
	var cfg = ConfigFile.new()
	return cfg.load(caminho_save) == OK

func novo_jogo():
	dinheiro = 200.0
	estoque_copo = 8
	estoque_cafe = 8
	estoque_agua = 8
	estoque_sandes = 8
	clientes_no_cafe = 0
	cliente_selecionado = null
	cliente_em_dialogo = null
	item_na_mao = ""
	emit_signal("estado_atualizado")

func salvar_configuracoes():
	var cfg = ConfigFile.new()
	cfg.load(caminho_save)
	cfg.set_value("config", "volume", volume_geral)
	cfg.set_value("config", "tela_cheia", tela_cheia)
	cfg.save(caminho_save)
	aplicar_configuracoes()

func carregar_configuracoes():
	var cfg = ConfigFile.new()
	if cfg.load(caminho_save) == OK:
		volume_geral = cfg.get_value("config", "volume", 1.0)
		tela_cheia = cfg.get_value("config", "tela_cheia", false)
		aplicar_configuracoes()

func aplicar_configuracoes():
	OS.window_fullscreen = tela_cheia
	var db = linear2db(max(0.001, volume_geral))
	AudioServer.set_bus_volume_db(0, db)