class_name CaseFactory
extends RefCounted
## Gera os visitantes de cada noite: alunos válidos, alunos com documentos fraudados e entidades do folclore.
## Todas as inconsistências são detectadas pelo DocumentAuditor a partir dos dados reais do cadastro.

const STUDENT_LOOKS := 8
const FRAUD_DAY1 := ["nome_divergente", "matricula_inexistente", "matricula_inativa", "abnt", "livro_danificado", "assinatura"]
const FRAUD_ALL := ["nome_divergente", "matricula_inexistente", "matricula_inativa", "abnt", "livro_danificado", "assinatura",
		"cpf_invalido", "cpf_outro", "foto", "barcode_inexistente", "isbn_divergente", "titulo_divergente", "outra_obra", "curso_divergente"]

var catalog: BookCatalog
var registry: StudentRegistry
var auditor: DocumentAuditor
var _rng := RandomNumberGenerator.new()
var _plan: Array[Dictionary] = []
var _last_look := ""

func _init() -> void:
	_rng.randomize()
	catalog = BookCatalog.new()
	registry = StudentRegistry.new(catalog)
	auditor = DocumentAuditor.new(registry, catalog)

## Planeja a noite: quantas entidades, fraudes e visitantes válidos aparecem, em ordem embaralhada.
func begin_day(day: int, target: int) -> void:
	_plan.clear()
	var entity_ids: Array = FolkloreData.entities_for_day(day)
	var entity_n := mini(FolkloreData.entity_count_for_day(day), target - 1)
	for i in entity_n:
		var pick: String = entity_ids[0] if i == 0 else entity_ids[_rng.randi_range(0, entity_ids.size() - 1)]
		_plan.append({"type": "entity", "entity": pick})
	var fraud_n := clampi(roundi(float(target) * 0.35), 1, target - entity_n - 1)
	var pool: Array = FRAUD_DAY1 if day == 1 else FRAUD_ALL
	for i in fraud_n:
		_plan.append({"type": "fraud", "kind": pool[_rng.randi_range(0, pool.size() - 1)]})
	while _plan.size() < target:
		_plan.append({"type": "valid"})
	_plan.shuffle()
	if _plan[0]["type"] == "entity":
		for i in range(1, _plan.size()):
			if _plan[i]["type"] != "entity":
				var tmp := _plan[0]
				_plan[0] = _plan[i]
				_plan[i] = tmp
				break

func make_customer(index: int) -> Dictionary:
	var item: Dictionary = _plan[clampi(index, 0, _plan.size() - 1)]
	var customer: Dictionary
	match item["type"]:
		"entity":
			customer = _make_entity(item["entity"])
		"fraud":
			customer = _make_fraud(item["kind"])
		_:
			customer = _build_base(true)
			customer["dialogue"] = FolkloreData.student_line(customer["book"]["title"], customer["card"]["course"], false, _rng)
			customer["clue"] = FolkloreData.human_clue(_rng)
	var audit := auditor.audit(customer)
	customer["is_safe"] = (not customer["is_entity"]) and bool(audit["valid"])
	_last_look = customer["look"]
	return customer

# ------------------------------------------------------------------ construção
func _pick_look() -> String:
	var look := "student_%d" % _rng.randi_range(0, STUDENT_LOOKS - 1)
	while look == _last_look:
		look = "student_%d" % _rng.randi_range(0, STUDENT_LOOKS - 1)
	return look

func _random_date(y0: int, y1: int) -> String:
	return "%02d/%02d/%d" % [_rng.randi_range(1, 28), _rng.randi_range(1, 12), _rng.randi_range(y0, y1)]

func _build_base(active: bool) -> Dictionary:
	var s := registry.random_student(_rng, active)
	var b := catalog.find_by_barcode(s["reserved_barcode"])
	var look := _pick_look()
	return {
		"look": look, "is_entity": false, "entity_id": "", "entity_kind": "", "fraud_kind": "", "student": s,
		"rg": {"name": s["name"], "cpf": s["cpf"], "birth": _random_date(1996, 2006), "issue": _random_date(2015, 2024), "signature": "assinado", "photo_look": look},
		"card": {"name": s["name"], "matricula": s["matricula"], "course": s["course"], "status": "ATIVA", "semester": s["semester"]},
		"book": {"title": b["title"], "author": b["author"], "isbn": b["isbn"], "barcode": b["barcode"], "abnt": b["abnt"], "condition": "BOM"},
		"dialogue": "", "clue": "",
	}

func _make_entity(entity_id: String) -> Dictionary:
	var c := _build_base(true)
	c["is_entity"] = true
	c["entity_id"] = entity_id
	c["entity_kind"] = FolkloreData.entity_name(entity_id)
	c["look"] = entity_id
	c["rg"]["photo_look"] = entity_id
	c["dialogue"] = FolkloreData.entity_line(entity_id, _rng)
	c["clue"] = FolkloreData.entity_clue(entity_id)
	return c

func _make_fraud(kind: String) -> Dictionary:
	for attempt in 6:
		var c := _build_base(kind != "matricula_inativa")
		_apply_fraud(c, kind)
		if not bool(auditor.audit(c)["valid"]):
			c["fraud_kind"] = kind
			c["dialogue"] = FolkloreData.student_line(c["book"]["title"], c["card"]["course"], true, _rng)
			c["clue"] = FolkloreData.human_clue(_rng)
			return c
	var fallback := _build_base(true)
	_apply_fraud(fallback, "livro_danificado")
	fallback["dialogue"] = FolkloreData.student_line(fallback["book"]["title"], fallback["card"]["course"], true, _rng)
	fallback["clue"] = FolkloreData.human_clue(_rng)
	return fallback

func _apply_fraud(c: Dictionary, kind: String) -> void:
	var rg: Dictionary = c["rg"]
	var card: Dictionary = c["card"]
	var book: Dictionary = c["book"]
	match kind:
		"nome_divergente":
			card["name"] = registry.variant_name(rg["name"], _rng)
		"matricula_inexistente":
			card["matricula"] = registry.unused_matricula(_rng)
		"matricula_inativa":
			if _rng.randf() < 0.6:
				card["status"] = "ATIVA"   # cartão adulterado
			else:
				card["status"] = c["student"]["status"]
		"cpf_invalido":
			rg["cpf"] = BrDocuments.make_invalid_cpf(_rng)
		"cpf_outro":
			rg["cpf"] = registry.unused_cpf(_rng)
		"foto":
			var other := _pick_look()
			while other == c["look"]:
				other = _pick_look()
			rg["photo_look"] = other
		"assinatura":
			rg["signature"] = "em branco"
		"barcode_inexistente":
			book["barcode"] = catalog.unused_barcode(_rng)
		"isbn_divergente":
			book["isbn"] = catalog.other_book(_rng, book["barcode"])["isbn"]
		"titulo_divergente":
			book["title"] = catalog.other_book(_rng, book["barcode"])["title"]
		"abnt":
			var entry := catalog.find_by_barcode(book["barcode"])
			book["abnt"] = catalog.abnt_for(entry, _rng.randi_range(1, 3))
		"livro_danificado":
			book["condition"] = ["DANIFICADO", "PÁGINAS SOLTAS", "MOFADO"][_rng.randi_range(0, 2)]
		"outra_obra":
			var other_b := catalog.other_book(_rng, book["barcode"])
			book["title"] = other_b["title"]
			book["author"] = other_b["author"]
			book["isbn"] = other_b["isbn"]
			book["barcode"] = other_b["barcode"]
			book["abnt"] = other_b["abnt"]
		"curso_divergente":
			var course: String = str(StudentRegistry.COURSES[_rng.randi_range(0, StudentRegistry.COURSES.size() - 1)])

			while course == card["course"]:
				course = str(StudentRegistry.COURSES[_rng.randi_range(0, StudentRegistry.COURSES.size() - 1)])

			card["course"] = course
