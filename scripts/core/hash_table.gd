class_name HashTable
extends RefCounted
## Tabela Hash com encadeamento separado e rehash automático.
## Usada pelo UNIFOR-OS para indexar o cadastro por CPF.

var _buckets: Array = []
var _capacity: int = 64
var _size: int = 0

func _init(initial_capacity: int = 64) -> void:
	_capacity = maxi(8, initial_capacity)
	_allocate(_capacity)

func _allocate(capacity: int) -> void:
	_buckets = []
	for i in capacity:
		_buckets.append([])

func _hash(key: String) -> int:
	var h: int = 5381
	for i in key.length():
		h = ((h * 33) + key.unicode_at(i)) & 0x7fffffff
	return h % _capacity

func put(key: String, value) -> void:
	var bucket: Array = _buckets[_hash(key)]
	for entry in bucket:
		if entry[0] == key:
			entry[1] = value
			return
	bucket.append([key, value])
	_size += 1
	if float(_size) / float(_capacity) > 0.75:
		_rehash(_capacity * 2)

func get_value(key: String, default = null):
	var bucket: Array = _buckets[_hash(key)]
	for entry in bucket:
		if entry[0] == key:
			return entry[1]
	return default

func has_key(key: String) -> bool:
	var bucket: Array = _buckets[_hash(key)]
	for entry in bucket:
		if entry[0] == key:
			return true
	return false

func size() -> int:
	return _size

func capacity() -> int:
	return _capacity

func longest_chain() -> int:
	var longest := 0
	for bucket in _buckets:
		longest = maxi(longest, bucket.size())
	return longest

func _rehash(new_capacity: int) -> void:
	var entries: Array = []
	for bucket in _buckets:
		for entry in bucket:
			entries.append(entry)
	_capacity = new_capacity
	_allocate(_capacity)
	for entry in entries:
		_buckets[_hash(entry[0])].append(entry)
