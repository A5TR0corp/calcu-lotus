class_name RPN

enum Operation {
	NUMBER,
	ADD,
	SUBTRACT,
	MULTIPLY,
	DIVIDE,
	POWER,
	SIGN,
	SINE,
	ABSOLUTE,
	GET_ARG,
	GET_X,
	GET_Y
}

static func unary_function(stack: PackedFloat64Array, method: Callable) -> void:
	var l: float = stack.get(stack.size() - 1)
	stack.set(stack.size() - 2, method.call(l))

static func binary_function(stack: PackedFloat64Array, method: Callable) -> void:
	var l: float = stack.get(stack.size() - 2)
	var r: float = stack.get(stack.size() - 1)
	stack.set(stack.size() - 2, method.call(l, r))
	stack.remove_at(stack.size() - 1)

static func nth_function(n: int, stack: PackedFloat64Array, method: Callable) -> void:
	for i: int in range(n):
		method.bind(stack.get(stack.size() - 1 - i))
	stack.resize(stack.size() - n)
	stack.set(stack.size() - 1, method.call())
