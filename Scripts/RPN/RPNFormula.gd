class_name RPNFormula
extends Resource

@export var items: Array[RPNTerm] = [RPNTerm.new(RPN.Operation.NUMBER, 1)]

func _init(_items: Array[RPNTerm] = [RPNTerm.new(RPN.Operation.NUMBER, 1)]):
	items = _items

static func _num(val: float) -> String:
	var negative: bool = val < 0
	var v: float = absf(val)
	var i: int = int(v)
	v -= i
	if v < 0.01:
		return str(-i if negative else i)
	if v > 0.99:
		return str(-i - 1 if negative else i + 1)
	var o: String = String.num(val).pad_decimals(2)
	while o.ends_with("0"):
		o = o.left(-1)
	return o

static func from_string(val: String) -> RPNFormula:
	var o: Array[RPNTerm] = []
	var input: PackedStringArray = val.split(" ")
	for s: String in input:
		if s.is_valid_float():
			o.append(RPNTerm.new(RPN.Operation.NUMBER, s.to_float()))
			continue
		match s:
			"+":
				o.append(RPNTerm.new(RPN.Operation.ADD))
			"-":
				o.append(RPNTerm.new(RPN.Operation.SUBTRACT))
			"*":
				o.append(RPNTerm.new(RPN.Operation.MULTIPLY))
			"/":
				o.append(RPNTerm.new(RPN.Operation.DIVIDE))
			"^":
				o.append(RPNTerm.new(RPN.Operation.POWER))
			"sign":
				o.append(RPNTerm.new(RPN.Operation.SIGN))
			"sine":
				o.append(RPNTerm.new(RPN.Operation.SINE))
			"abs":
				o.append(RPNTerm.new(RPN.Operation.ABSOLUTE))
			"v":
				o.append(RPNTerm.new(RPN.Operation.GET_ARG))
			"x":
				o.append(RPNTerm.new(RPN.Operation.GET_X))
			"y":
				o.append(RPNTerm.new(RPN.Operation.GET_Y))
			_:
				push_error("RPN: unknown token \"{0}\"".format([s]))
	return RPNFormula.new(o)

func _to_string() -> String:
	var o: PackedStringArray = []
	for t: RPNTerm in items:
		match t.type:
			RPN.Operation.NUMBER:
				o.append(_num(t.value))
			RPN.Operation.ADD:
				o.append("+")
			RPN.Operation.SUBTRACT:
				o.append("-")
			RPN.Operation.MULTIPLY:
				o.append("*")
			RPN.Operation.DIVIDE:
				o.append("/")
			RPN.Operation.POWER:
				o.append("^")
			RPN.Operation.SIGN:
				o.append("sign")
			RPN.Operation.SINE:
				o.append("sine")
			RPN.Operation.ABSOLUTE:
				o.append("abs")
			RPN.Operation.GET_ARG:
				o.append("v")
			RPN.Operation.GET_X:
				o.append("x")
			RPN.Operation.GET_Y:
				o.append("y")
	return " ".join(o)

func compute(arguments: Array = []) -> float:
	var stack: PackedFloat64Array = []
	for t: RPNTerm in items:
		match t.type:
			RPN.Operation.NUMBER:
				stack.append(t.value)
			RPN.Operation.ADD:
				RPN.binary_function(stack, func(a, b): return a + b)
			RPN.Operation.SUBTRACT:
				RPN.binary_function(stack, func(a, b): return a - b)
			RPN.Operation.MULTIPLY:
				RPN.binary_function(stack, func(a, b): return a * b)
			RPN.Operation.DIVIDE:
				RPN.binary_function(stack, func(a, b): return a / b)
			RPN.Operation.POWER:
				RPN.binary_function(stack, func(a, b): return a ** b)
			RPN.Operation.SIGN:
				RPN.unary_function(stack, func(a): return sign(a))
			RPN.Operation.SINE:
				RPN.unary_function(stack, func(a): return sin(a))
			RPN.Operation.ABSOLUTE:
				RPN.unary_function(stack, func(a): return abs(a))
			RPN.Operation.GET_ARG:
				RPN.unary_function(stack, func(a): return arguments[a])
			RPN.Operation.GET_X:
				stack.append(arguments[0])
			RPN.Operation.GET_Y:
				stack.append(arguments[1])
	var o: float = 1.0
	if stack.is_empty():
		o = 0
	else:
		for v: float in stack:
			o *= v
	return o
