class_name StudentRegistry
extends RefCounted
## Cadastro acadêmico: Tabela Hash (CPF) + Árvore Rubro-Negra (matrícula).

const FIRST_NAMES := ["Ana", "Beatriz", "Caio", "Davi", "Elisa", "Felipe", "Giovana", "Heitor", "Isadora", "João", "Karina", "Lucas", "Marina", "Nicolas", "Olívia", "Pedro", "Quitéria", "Rafael", "Sofia", "Tiago", "Valentina", "Yasmin", "Raimundo", "Francisca", "Antônio", "Luana", "Matheus", "Letícia", "Gabriel", "Camila"]
const LAST_NAMES := ["Silva", "Oliveira", "Santos", "Pereira", "Lima", "Costa", "Almeida", "Ribeiro", "Carvalho", "Gomes", "Martins", "Araújo", "Barbosa", "Cavalcante", "Nogueira", "Moreira", "Rocha", "Teixeira", "Pinheiro", "Albuquerque", "Bezerra", "Menezes", "Sampaio", "Aragão"]
const COURSES := ["Direito", "Medicina", "Ciência da Computação", "Arquitetura e Urbanismo", "Psicologia", "Engenharia Civil", "Design", "Nutrição", "Letras", "Administração"]
const INACTIVE_STATUS := ["TRANCADA", "CANCELADA", "FORMADO"]

var students: Array[Dictionary] = []
var cpf_index: HashTable
var matricula_index: RedBlackTree
var _catalog: BookCatalog

func _init(catalog: BookCatalog, count: int = 72) -> void:
	_catalog = catalog
	cpf_index = HashTable.new(32)
	matricula_index = RedBlackTree.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260926
	var used_names := {}
	for i in count:
		var full := ""
		while true:
			full = "%s %s %s" % [FIRST_NAMES[rng.randi_range(0, FIRST_NAMES.size() - 1)], LAST_NAMES[rng.randi_range(0, LAST_NAMES.size() - 1)], LAST_NAMES[rng.randi_range(0, LAST_NAMES.size() - 1)]]
			if not used_names.has(full):
				used_names[full] = true
				break
		var status := "ATIVA"
		if rng.randf() < 0.18:
			status = INACTIVE_STATUS[rng.randi_range(0, INACTIVE_STATUS.size() - 1)]
		var cpf := ""
		while true:
			cpf = BrDocuments.make_cpf(rng)
			if not cpf_index.has_key(cpf):
				break
		var s := {
			"name": full,
			"cpf": cpf,
			"matricula": "%d%06d" % [rng.randi_range(2022, 2026), 101 + i],
			"course": COURSES[rng.randi_range(0, COURSES.size() - 1)],
			"status": status,
			"semester": "2026.2",
			"reserved_barcode": catalog.random_book(rng)["barcode"],
		}
		students.append(s)
		cpf_index.put(s["cpf"], s)
		matricula_index.insert(s["matricula"], s)

func database_count() -> int:
	return cpf_index.size()

func find_by_cpf(cpf: String) -> Dictionary:
	var r = cpf_index.get_value(cpf)
	return r if r != null else {}

func find_by_matricula(matricula: String) -> Dictionary:
	var r = matricula_index.find(matricula)
	return r if r != null else {}

func random_student(rng: RandomNumberGenerator, active: bool) -> Dictionary:
	var pool: Array[Dictionary] = []
	for s in students:
		if (s["status"] == "ATIVA") == active:
			pool.append(s)
	return pool[rng.randi_range(0, pool.size() - 1)]

func unused_matricula(rng: RandomNumberGenerator) -> String:
	while true:
		var m := "%d%06d" % [rng.randi_range(2022, 2026), rng.randi_range(500, 999)]
		if matricula_index.find(m) == null:
			return m
	return ""

func unused_cpf(rng: RandomNumberGenerator) -> String:
	while true:
		var c := BrDocuments.make_cpf(rng)
		if not cpf_index.has_key(c):
			return c
	return ""

func variant_name(full_name: String, rng: RandomNumberGenerator) -> String:
	var parts: PackedStringArray = full_name.split(" ")

	var last: String = str(LAST_NAMES[rng.randi_range(0, LAST_NAMES.size() - 1)])

	while last == parts[parts.size() - 1]:
		last = str(LAST_NAMES[rng.randi_range(0, LAST_NAMES.size() - 1)])

	parts[parts.size() - 1] = last

	return " ".join(parts)

func search(query: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var q := query.strip_edges()
	if q.is_empty():
		return out
	var digits := BrDocuments.digits_only(q)
	if digits.length() == 11 and q.to_upper() == q.to_lower():
		var r := find_by_cpf(BrDocuments.format_cpf(digits))
		if not r.is_empty():
			out.append(r)
		return out
	if digits.length() == 10 and q.to_upper() == q.to_lower():
		var m := find_by_matricula(digits)
		if not m.is_empty():
			out.append(m)
		return out
	var ql := q.to_lower()
	if ql.length() >= 3:
		for s in students:
			if str(s["name"]).to_lower().contains(ql):
				out.append(s)
				if out.size() >= 4:
					break
	return out

func stats_text() -> String:
	return "Tabela Hash: %d chaves, %d buckets, cadeia máx. %d • Árvore Rubro-Negra: altura %d" % [cpf_index.size(), cpf_index.capacity(), cpf_index.longest_chain(), matricula_index.height()]
