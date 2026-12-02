class_name DependencyGraph
extends RefCounted
## Grafo dirigido de dependências entre etapas de verificação (ordenação topológica de Kahn).

var _edges: Dictionary = {}   # nó -> Array de sucessores
var _preds: Dictionary = {}   # nó -> Array de predecessores

func add_node(node: String) -> void:
	if not _edges.has(node):
		_edges[node] = []
		_preds[node] = []

func add_edge(from_node: String, to_node: String) -> void:
	add_node(from_node)
	add_node(to_node)
	_edges[from_node].append(to_node)
	_preds[to_node].append(from_node)

func predecessors(node: String) -> Array:
	return _preds.get(node, [])

func node_count() -> int:
	return _edges.size()

## Retorna a ordem topológica; se houver ciclo, o resultado terá menos nós que o grafo.
func topological_order() -> Array:
	var indegree := {}
	for n in _edges.keys():
		indegree[n] = _preds[n].size()
	var queue: Array = []
	for n in _edges.keys():
		if indegree[n] == 0:
			queue.append(n)
	var order: Array = []
	while not queue.is_empty():
		var n: String = queue.pop_front()
		order.append(n)
		for m in _edges[n]:
			indegree[m] -= 1
			if indegree[m] == 0:
				queue.append(m)
	return order

func has_cycle() -> bool:
	return topological_order().size() != _edges.size()
