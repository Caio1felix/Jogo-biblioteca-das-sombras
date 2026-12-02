class_name BookCatalog
extends RefCounted
## Catálogo do acervo central (obras, ISBN, código de barras e referência ABNT).

var books: Array[Dictionary] = []
var _by_barcode: Dictionary = {}

const RAW := [
	["Iracema", "ALENCAR, José de", "Fortaleza", "Edições UFC", 1865],
	["O Quinze", "QUEIROZ, Rachel de", "Rio de Janeiro", "José Olympio", 1930],
	["Dom Casmurro", "ASSIS, Machado de", "São Paulo", "Ática", 1899],
	["Memórias Póstumas de Brás Cubas", "ASSIS, Machado de", "São Paulo", "Ática", 1881],
	["Vidas Secas", "RAMOS, Graciliano", "Rio de Janeiro", "Record", 1938],
	["Macunaíma", "ANDRADE, Mário de", "São Paulo", "Itatiaia", 1928],
	["Grande Sertão: Veredas", "ROSA, João Guimarães", "Rio de Janeiro", "Nova Fronteira", 1956],
	["Dicionário do Folclore Brasileiro", "CASCUDO, Luís da Câmara", "São Paulo", "Global", 1954],
	["Geografia dos Mitos Brasileiros", "CASCUDO, Luís da Câmara", "São Paulo", "Global", 1947],
	["Contos Tradicionais do Brasil", "CASCUDO, Luís da Câmara", "São Paulo", "Global", 1946],
	["Casa-Grande & Senzala", "FREYRE, Gilberto", "Rio de Janeiro", "Record", 1933],
	["A Hora da Estrela", "LISPECTOR, Clarice", "Rio de Janeiro", "Rocco", 1977],
	["Algoritmos: Teoria e Prática", "CORMEN, Thomas H.", "Rio de Janeiro", "Elsevier", 2012],
	["Estruturas de Dados e Seus Algoritmos", "SZWARCFITER, Jayme Luiz", "Rio de Janeiro", "LTC", 2010],
	["Redes de Computadores", "TANENBAUM, Andrew S.", "São Paulo", "Pearson", 2011],
	["Sistemas Operacionais Modernos", "TANENBAUM, Andrew S.", "São Paulo", "Pearson", 2015],
	["Curso de Direito Constitucional Positivo", "SILVA, José Afonso da", "São Paulo", "Malheiros", 2014],
	["Anatomia Humana", "GRAY, Henry", "Rio de Janeiro", "Guanabara", 2008],
	["Arquitetura: Forma, Espaço e Ordem", "CHING, Francis D. K.", "São Paulo", "Martins Fontes", 2013],
	["Lendas e Mitos do Brasil", "MELO, Ana Beatriz de", "Fortaleza", "Edições UFC", 2019],
]

func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260925
	var used := {}
	for i in RAW.size():
		var r: Array = RAW[i]
		var body := "97865"
		for k in 7:
			body += str(rng.randi_range(0, 9))
		var code := ""
		while true:
			code = "%08d" % rng.randi_range(10000000, 99999999)
			if not used.has(code):
				used[code] = true
				break
		var entry := {
			"title": r[0], "author": r[1], "city": r[2], "publisher": r[3], "year": r[4],
			"isbn": BrDocuments.make_isbn(body), "barcode": code,
		}
		entry["abnt"] = abnt_for(entry, 0)
		books.append(entry)
		_by_barcode[code] = entry

## variant 0 = correta; 1..3 = formas incorretas.
func abnt_for(e: Dictionary, variant: int) -> String:
	match variant:
		1:
			return "%s. %s. %s, %s, %d." % [str(e["author"]).capitalize(), e["title"], e["publisher"], e["city"], e["year"]]
		2:
			return "%s. %s. %s: %s." % [e["author"], e["title"], e["city"], e["publisher"]]
		3:
			return "%s. %s. %s, %d." % [e["author"], e["title"], e["publisher"], e["year"]]
		_:
			return "%s. %s. %s: %s, %d." % [e["author"], e["title"], e["city"], e["publisher"], e["year"]]

func find_by_barcode(code: String) -> Dictionary:
	return _by_barcode.get(code, {})

func has_barcode(code: String) -> bool:
	return _by_barcode.has(code)

func random_book(rng: RandomNumberGenerator) -> Dictionary:
	return books[rng.randi_range(0, books.size() - 1)]

func other_book(rng: RandomNumberGenerator, exclude_barcode: String) -> Dictionary:
	var b := random_book(rng)
	while b["barcode"] == exclude_barcode:
		b = random_book(rng)
	return b

func unused_barcode(rng: RandomNumberGenerator) -> String:
	while true:
		var code := "%08d" % rng.randi_range(10000000, 99999999)
		if not _by_barcode.has(code):
			return code
	return ""

func search(query: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var q := query.strip_edges().to_lower()
	if q.is_empty():
		return out
	var digits := BrDocuments.digits_only(q)
	for b in books:
		if digits.length() >= 8 and (b["barcode"] == digits or BrDocuments.digits_only(b["isbn"]) == digits):
			out.append(b)
		elif q.length() >= 3 and str(b["title"]).to_lower().contains(q):
			out.append(b)
		if out.size() >= 5:
			break
	return out
