class_name RedBlackTree
extends RefCounted
## Árvore Rubro-Negra (inserção balanceada + busca).
## Usada pelo UNIFOR-OS para indexar o cadastro por matrícula.

const RED: bool = true
const BLACK: bool = false

class RBNode:
	var key: String
	var value
	var color: bool = true
	var left = null
	var right = null
	var parent = null
	func _init(k: String, v) -> void:
		key = k
		value = v

var root = null
var _size: int = 0

func size() -> int:
	return _size

func insert(key: String, value) -> void:
	var parent = null
	var cur = root
	while cur != null:
		parent = cur
		if key == cur.key:
			cur.value = value
			return
		cur = cur.left if key < cur.key else cur.right
	var node := RBNode.new(key, value)
	node.parent = parent
	if parent == null:
		root = node
	elif key < parent.key:
		parent.left = node
	else:
		parent.right = node
	_size += 1
	_fix_insert(node)

func find(key: String):
	var cur = root
	while cur != null:
		if key == cur.key:
			return cur.value
		cur = cur.left if key < cur.key else cur.right
	return null

func height() -> int:
	return _height(root)

func _height(node) -> int:
	if node == null:
		return 0
	return 1 + maxi(_height(node.left), _height(node.right))

## Verifica as propriedades rubro-negras (raiz preta, sem dois vermelhos seguidos, mesma altura negra).
func is_valid() -> bool:
	if root == null:
		return true
	if root.color != BLACK:
		return false
	return _black_height(root) >= 0

func _black_height(node) -> int:
	if node == null:
		return 1
	if node.color == RED:
		if (node.left != null and node.left.color == RED) or (node.right != null and node.right.color == RED):
			return -1
	var lh := _black_height(node.left)
	var rh := _black_height(node.right)
	if lh < 0 or rh < 0 or lh != rh:
		return -1
	return lh + (1 if node.color == BLACK else 0)

func _fix_insert(node) -> void:
	var z = node
	while z.parent != null and z.parent.color == RED:
		var gp = z.parent.parent
		if gp == null:
			break
		if z.parent == gp.left:
			var uncle = gp.right
			if uncle != null and uncle.color == RED:
				z.parent.color = BLACK
				uncle.color = BLACK
				gp.color = RED
				z = gp
			else:
				if z == z.parent.right:
					z = z.parent
					_rotate_left(z)
				z.parent.color = BLACK
				z.parent.parent.color = RED
				_rotate_right(z.parent.parent)
		else:
			var uncle2 = gp.left
			if uncle2 != null and uncle2.color == RED:
				z.parent.color = BLACK
				uncle2.color = BLACK
				gp.color = RED
				z = gp
			else:
				if z == z.parent.left:
					z = z.parent
					_rotate_right(z)
				z.parent.color = BLACK
				z.parent.parent.color = RED
				_rotate_left(z.parent.parent)
	root.color = BLACK

func _rotate_left(x) -> void:
	var y = x.right
	x.right = y.left
	if y.left != null:
		y.left.parent = x
	y.parent = x.parent
	if x.parent == null:
		root = y
	elif x == x.parent.left:
		x.parent.left = y
	else:
		x.parent.right = y
	y.left = x
	x.parent = y

func _rotate_right(x) -> void:
	var y = x.left
	x.left = y.right
	if y.right != null:
		y.right.parent = x
	y.parent = x.parent
	if x.parent == null:
		root = y
	elif x == x.parent.right:
		x.parent.right = y
	else:
		x.parent.left = y
	y.right = x
	x.parent = y
