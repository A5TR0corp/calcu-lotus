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

#⅟ ¼ ⅓ ⅖ ⅙ ⅛ ⅞ ½ ⅔ ⅗ ⅚ ⅜ ⅑ ¾ ⅕ ⅘ ⅐ ⅝
#∙⨉πτ÷
#⁺ ⁻ ⁰ ¹ ² ³ ⁴ ⁵ ⁶ ⁷ ⁸ ⁹ ∕ ₊ ₋ ₀ ₁ ₂ ₃ ₄ ₅ ₆ ₇ ₈ ₉

const _script: String = "+-0123456789"
const _superscript: String = "⁺⁻⁰¹²³⁴⁵⁶⁷⁸⁹"
const _subscript: String = "₊₋₀₁₂₃₄₅₆₇₈₉"

static func superscript(val: int) -> String:
	var o: String = str(val)
	for i: int in _script.length():
		o = o.replace_char(_script.unicode_at(i), _superscript.unicode_at(i))
	return o

static func subscript(val: int) -> String:
	var o: String = str(val)
	for i: int in _script.length():
		o = o.replace_char(_script.unicode_at(i), _subscript.unicode_at(i))
	return o

# grouping
# powers
# scaling
# offset

#⅟ ¼ ⅓ ⅖ ⅙ ⅛ ⅞ ½ ⅔ ⅗ ⅚ ⅜ ⅑ ¾ ⅕ ⅘ ⅐ ⅝
static func pretty_num(v: float) -> String:
	var o: String
	if absf(v - 0.5) < 0.01:
		o = "½"
	else:
		o = _num(v)
	return o

func to_pretty_string(bake_arguments: Array = []) -> String:
	var stack: PackedStringArray = []
	var order: PackedByteArray = []
	var grouped: PackedByteArray = []
	var integer: PackedByteArray = []
	for t: RPNTerm in items:
		match t.type:
			RPN.Operation.NUMBER:
				stack.append(pretty_num(t.value))
				order.append(255)
				grouped.append(false)
				integer.append(absf(int(t.value) - t.value) < 0.01)
			RPN.Operation.ADD:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var a: String = stack[ai]
				var b: String = stack[bi]
				var o: String
				if a == "0":
					o = b
				elif b == "0":
					o = a
				else:
					o = str(a, "+", b)
					o.replace("+-", "-")
				stack.set(ai, o)
				order.set(ai, 0)
				grouped.set(ai, false)
				stack.remove_at(bi)
				order.remove_at(bi)
				grouped.remove_at(bi)
				integer.remove_at(bi)
			RPN.Operation.SUBTRACT:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var a: String = stack[ai]
				var b: String = stack[bi]
				var o: String
				if a == "0":
					o = str("-", b)
					o.replace("--", "+")
				elif b == "0":
					o = a
				else:
					o = str(a, "-", b)
					o.replace("--", "+")
				stack.set(ai, o)
				order.set(ai, 0)
				grouped.set(ai, false)
				stack.remove_at(bi)
				order.remove_at(bi)
				grouped.remove_at(bi)
				integer.remove_at(bi)
			RPN.Operation.MULTIPLY:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var aord: int = order[ai]
				var bord: int = order[bi]
				var agroup: bool = grouped[ai]
				var bgroup: bool = grouped[bi]
				var a: String = stack[ai]
				var b: String = stack[bi]
				
				var o: String
				var g: bool = false
				if not agroup and aord < 1:
					a = str("(", a, ")")
					agroup = true
				if not bgroup and bord < 1:
					b = str("(", b, ")")
					bgroup = true
				if a == "0" or b == "0":
					o = "0"
					g = false
				elif agroup and bgroup:
					g = true
					o = str(a, b)
				elif aord == 255 and bgroup:
					o = str(a, b)
					g = false
				elif bord == 255 and agroup:
					o = str(b, a)
					g = false
				elif aord >= 1 and bord >= 1:
					o = str(a, "∙", b)
					g = false
				else:
					o = str(a, "∙", b)
				stack.set(ai, o)
				order.set(ai, 1)
				grouped.set(ai, g)
				stack.remove_at(bi)
				order.remove_at(bi)
				grouped.remove_at(bi)
				integer.remove_at(bi)
			RPN.Operation.DIVIDE:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var aord: int = order[ai]
				var bord: int = order[bi]
				var agroup: bool = grouped[ai]
				var bgroup: bool = grouped[bi]
				var a: String = stack[ai]
				var b: String = stack[bi]
				
				var o: String
				var g: bool = false
				if not agroup and aord < 1:
					a = str("(", a, ")")
					agroup = true
				if not bgroup and bord < 1:
					b = str("(", b, ")")
					bgroup = true
				if a == "0":
					o = "0"
				elif b == "0":
					o = "inf"
				else:
					o = str(a, "÷", b)
				stack.set(ai, o)
				order.set(ai, 1)
				grouped.set(ai, g)
				stack.remove_at(bi)
				order.remove_at(bi)
				grouped.remove_at(bi)
				integer.remove_at(bi)
			RPN.Operation.POWER:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var aord: int = order[ai]
				var bord: int = order[bi]
				var agroup: bool = grouped[ai]
				var bgroup: bool = grouped[bi]
				var a: String = stack[ai]
				var b: String = stack[bi]
				var bint: bool = integer[bi]
				
				var o: String
				if not agroup and aord < 2:
					a = str("(", a, ")")
					agroup = true
				if not bgroup and bord < 2:
					b = str("(", b, ")")
					bgroup = true
				if (agroup or aord > 2) and bint:
					o = str(a, superscript(b.to_int()))
				elif (agroup or aord == 255) and (bgroup or bord == 255):
					o = str(a, "^", b)
				elif aord >= 2 and bord >= 2:
					o = str(a, "^", b)
				else:
					o = str(a, "^", b)
				stack.set(ai, o)
				order.set(ai, 2)
				grouped.set(ai, false)
				stack.remove_at(bi)
				order.remove_at(bi)
				grouped.remove_at(bi)
				integer.remove_at(bi)
			RPN.Operation.SIGN:
				var ai: int = stack.size() - 1
				var a: String = stack[ai]
				stack.set(ai, str("◨(", a, ")"))
				grouped.set(ai, true)
				order.set(ai, 254)
				integer.set(ai, false)
			RPN.Operation.SINE:
				var ai: int = stack.size() - 1
				var a: String = stack[ai]
				stack.set(ai, str("↝(", a, ")"))
				grouped.set(ai, true)
				order.set(ai, 254)
				integer.set(ai, false)
			RPN.Operation.ABSOLUTE:
				var ai: int = stack.size() - 1
				var a: String = stack[ai]
				stack.set(ai, str("|", a, "|"))
				grouped.set(ai, true)
				order.set(ai, 254)
				integer.set(ai, false)
			RPN.Operation.GET_ARG:
				var i: int = stack.size() - 1
				var j: int = stack.get(i).to_int()
				var v = bake_arguments.get(j) if bake_arguments.size() > j else null
				var o: String
				if v is int:
					o = pretty_num(v)
				else:
					o = str("v", subscript(j - 2))
				stack.set(i, o)
				order.set(i, 255)
				grouped.set(i, true)
				integer.append(false)
			RPN.Operation.GET_X:
				stack.append("x")
				order.append(255)
				grouped.append(true)
				integer.append(false)
			RPN.Operation.GET_Y:
				stack.append("y")
				order.append(255)
				grouped.append(true)
				integer.append(false)
	return " ".join(stack)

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
