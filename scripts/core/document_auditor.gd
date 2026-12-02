class_name DocumentAuditor
extends RefCounted
## Valida a cadeia RG → MATRÍCULA → CADASTRO → CATÁLOGO → EXEMPLAR usando um grafo de dependências.
## Uma etapa só é avaliada se todas as suas dependências foram aprovadas (causa-raiz primeiro).

const N_RG := "RG"
const N_MATRICULA := "MATRICULA"
const N_CADASTRO := "CADASTRO"
const N_CATALOGO := "CATALOGO"
const N_EXEMPLAR := "EXEMPLAR"

const NODE_LABELS := {"RG": "RG", "MATRICULA": "MATRÍCULA", "CADASTRO": "CADASTRO", "CATALOGO": "CATÁLOGO", "EXEMPLAR": "EXEMPLAR"}

var graph: DependencyGraph
var registry: StudentRegistry
var catalog: BookCatalog

func _init(p_registry: StudentRegistry, p_catalog: BookCatalog) -> void:
	registry = p_registry
	catalog = p_catalog
	graph = DependencyGraph.new()
	graph.add_edge(N_RG, N_MATRICULA)
	graph.add_edge(N_MATRICULA, N_CADASTRO)
	graph.add_edge(N_CADASTRO, N_CATALOGO)
	graph.add_edge(N_CATALOGO, N_EXEMPLAR)

func flow_is_valid() -> bool:
	return not graph.has_cycle() and graph.topological_order().size() == 5

func flow_text() -> String:
	var parts: Array[String] = []
	for n in graph.topological_order():
		parts.append(NODE_LABELS.get(n, n))
	return "  →  ".join(parts)

func audit(customer: Dictionary) -> Dictionary:
	var issues: Array[String] = []
	var passed := {}
	for node in graph.topological_order():
		var ready := true
		for dep in graph.predecessors(node):
			if not passed.get(dep, false):
				ready = false
		if not ready:
			continue
		var node_issues := _check(node, customer)
		passed[node] = node_issues.is_empty()
		issues.append_array(node_issues)
	return {"valid": issues.is_empty(), "issues": issues}

func _check(node: String, c: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	var rg: Dictionary = c.get("rg", {})
	var card: Dictionary = c.get("card", {})
	var book: Dictionary = c.get("book", {})
	match node:
		N_RG:
			if not BrDocuments.is_valid_cpf(str(rg.get("cpf", ""))):
				issues.append("CPF do RG inválido: os dígitos verificadores não conferem.")
			if str(rg.get("signature", "")) != "assinado":
				issues.append("RG sem a assinatura do titular.")
			if str(rg.get("photo_look", "")) != str(c.get("look", "")):
				issues.append("A fotografia do RG não corresponde ao visitante.")
		N_MATRICULA:
			if str(card.get("name", "")) != str(rg.get("name", "")):
				issues.append("Nome do cartão (%s) difere do RG (%s)." % [card.get("name", "—"), rg.get("name", "—")])
			var rec := registry.find_by_matricula(str(card.get("matricula", "")))
			if rec.is_empty():
				issues.append("A matrícula %s não existe no cadastro." % card.get("matricula", "—"))
			else:
				if rec["cpf"] != rg.get("cpf", ""):
					issues.append("A matrícula %s pertence a outro CPF." % card.get("matricula", "—"))
				if rec["status"] != "ATIVA":
					issues.append("Matrícula %s consta como %s no cadastro." % [card.get("matricula", "—"), rec["status"]])
			if str(card.get("status", "")) != "ATIVA":
				issues.append("O cartão informa a situação %s." % card.get("status", "—"))
		N_CADASTRO:
			var rec_c := registry.find_by_cpf(str(rg.get("cpf", "")))
			if rec_c.is_empty():
				issues.append("O CPF não consta no cadastro institucional.")
			else:
				if rec_c["matricula"] != card.get("matricula", ""):
					issues.append("O CPF está vinculado a outra matrícula (%s)." % rec_c["matricula"])
				if rec_c["course"] != card.get("course", ""):
					issues.append("O curso do cartão (%s) difere do cadastro (%s)." % [card.get("course", "—"), rec_c["course"]])
		N_CATALOGO:
			var entry := catalog.find_by_barcode(str(book.get("barcode", "")))
			if entry.is_empty():
				issues.append("O código de barras %s não existe no acervo." % book.get("barcode", "—"))
			else:
				if entry["title"] != book.get("title", ""):
					issues.append("O título da ficha difere do catálogo (%s)." % entry["title"])
				if entry["isbn"] != book.get("isbn", ""):
					issues.append("O ISBN diverge do catálogo (esperado %s)." % entry["isbn"])
				if entry["abnt"] != book.get("abnt", ""):
					issues.append("A referência ABNT está fora do padrão.")
		N_EXEMPLAR:
			if str(book.get("condition", "")) != "BOM":
				issues.append("O exemplar está em condição: %s." % book.get("condition", "—"))
			var rec_e := registry.find_by_cpf(str(rg.get("cpf", "")))
			if not rec_e.is_empty() and rec_e["reserved_barcode"] != book.get("barcode", ""):
				issues.append("A obra não é a reservada em nome do aluno.")
	return issues
