class_name BrDocuments
extends RefCounted
## Utilitários de documentos brasileiros fictícios (CPF e ISBN-13 com dígitos verificadores reais).

static func digits_only(text: String) -> String:
	var out := ""
	for i in text.length():
		var ch := text[i]
		if ch >= "0" and ch <= "9":
			out += ch
	return out

static func format_cpf(digits: String) -> String:
	if digits.length() != 11:
		return digits
	return "%s.%s.%s-%s" % [digits.substr(0, 3), digits.substr(3, 3), digits.substr(6, 3), digits.substr(9, 2)]

static func _cpf_digit(d: Array) -> int:
	var weight: int = d.size() + 1
	var total := 0
	for v in d:
		total += int(v) * weight
		weight -= 1
	var r := (total * 10) % 11
	return 0 if r == 10 else r

static func make_cpf(rng: RandomNumberGenerator) -> String:
	while true:
		var d: Array = []
		for i in 9:
			d.append(rng.randi_range(0, 9))
		d.append(_cpf_digit(d))
		d.append(_cpf_digit(d))
		var s := ""
		for v in d:
			s += str(v)
		if is_valid_cpf(s):
			return format_cpf(s)
	return ""

static func make_invalid_cpf(rng: RandomNumberGenerator) -> String:
	var valid := digits_only(make_cpf(rng))
	var last := int(valid[10])
	var wrong := (last + rng.randi_range(1, 8)) % 10
	return format_cpf(valid.substr(0, 10) + str(wrong))

static func is_valid_cpf(text: String) -> bool:
	var s := digits_only(text)
	if s.length() != 11:
		return false
	var all_same := true
	for i in range(1, 11):
		if s[i] != s[0]:
			all_same = false
	if all_same:
		return false
	var d: Array = []
	for i in 9:
		d.append(int(s[i]))
	if _cpf_digit(d) != int(s[9]):
		return false
	d.append(int(s[9]))
	return _cpf_digit(d) == int(s[10])

static func make_isbn(body12: String) -> String:
	var total := 0
	for i in 12:
		total += int(body12[i]) * (1 if i % 2 == 0 else 3)
	var check := (10 - (total % 10)) % 10
	return "%s-%s-%s-%s-%s" % [body12.substr(0, 3), body12.substr(3, 2), body12.substr(5, 5), body12.substr(10, 2), str(check)]
