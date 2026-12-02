class_name GameSession
extends RefCounted
## Estado da partida: dia, cota, integridade, relógio do turno e paciência do visitante.

signal shift_expired
signal patience_expired

const DAY_TARGETS := [4, 5, 6, 7, 8]
const SHIFT_LENGTH: float = 300.0
const MAX_INTEGRITY := 3

var current_day: int = 1
var served: int = 0
var target: int = 4
var integrity: int = MAX_INTEGRITY
var total_mistakes: int = 0
var day_mistakes: int = 0
var horror_level: int = 0
var shift_remaining: float = SHIFT_LENGTH
var patience_total: float = 60.0
var patience_remaining: float = 60.0
var customer: Dictionary = {}

func reset() -> void:
	current_day = 1
	integrity = MAX_INTEGRITY
	total_mistakes = 0
	day_mistakes = 0
	horror_level = 0

func start_day() -> void:
	served = 0
	target = DAY_TARGETS[current_day - 1]
	shift_remaining = SHIFT_LENGTH
	day_mistakes = 0

func begin_customer(new_customer: Dictionary) -> void:
	customer = new_customer
	patience_total = maxf(38.0, 66.0 - float(current_day - 1) * 5.0)
	patience_remaining = patience_total

func tick(delta: float, serving: bool) -> void:
	shift_remaining = maxf(0.0, shift_remaining - delta)
	if serving:
		patience_remaining = maxf(0.0, patience_remaining - delta)
		if patience_remaining <= 0.0:
			patience_expired.emit()
	if shift_remaining <= 0.0:
		shift_expired.emit()

func register_decision(correct: bool, released_entity: bool) -> void:
	if correct:
		return
	integrity = maxi(0, integrity - 1)
	total_mistakes += 1
	day_mistakes += 1
	if released_entity:
		horror_level += 2

func clock_text() -> String:
	var elapsed := SHIFT_LENGTH - shift_remaining
	var minutes := clampi(int(floor((elapsed / SHIFT_LENGTH) * 55.0)), 0, 55)
	return "21:%02d" % minutes

func patience_ratio() -> float:
	return patience_remaining / maxf(patience_total, 1.0)

func is_last_day() -> bool:
	return current_day >= 5
