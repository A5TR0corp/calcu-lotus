class_name RPNFormula
extends Resource

@export var items: Array[RPNTerm] = [RPNTerm.new(RPN.Operation.NUMBER, 1)]

func _init(_items: Array[RPNTerm] = [RPNTerm.new(RPN.Operation.NUMBER, 1)]):
	items = _items

static func num(val: float) -> String:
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

static func fraction(r: float, force: bool = false) -> String:
	assert(0 <= r and r <= 1)
	if r == 0 or r == 1:
		return ""
	if absf(r - 1.0/4.0) < 0.01:
		return "¼"
	if absf(r - 1.0/2.0) < 0.01:
		return "½"
	if absf(r - 3.0/4.0) < 0.01:
		return "¾"
	if absf(r - 1.0/7.0) < 0.01:
		return "⅐"
	if absf(r - 1.0/9.0) < 0.01:
		return "⅑"
	if absf(r - 1.0/10.0) < 0.01:
		return "⅒"
	if absf(r - 1.0/3.0) < 0.01:
		return "⅓"
	if absf(r - 2.0/3.0) < 0.01:
		return "⅔"
	if absf(r - 1.0/5.0) < 0.01:
		return "⅕"
	if absf(r - 2.0/5.0) < 0.01:
		return "⅖"
	if absf(r - 3.0/5.0) < 0.01:
		return "⅗"
	if absf(r - 4.0/5.0) < 0.01:
		return "⅘"
	if absf(r - 1.0/6.0) < 0.01:
		return "⅙"
	if absf(r - 5.0/6.0) < 0.01:
		return "⅚"
	if absf(r - 1.0/8.0) < 0.01:
		return "⅛"
	if absf(r - 3.0/8.0) < 0.01:
		return "⅜"
	if absf(r - 5.0/8.0) < 0.01:
		return "⅝"
	if absf(r - 7.0/8.0) < 0.01:
		return "⅞"
	if not force: return ""
	var numerator: int = roundi(100 * r)
	var denominator: int = 100
	var g: int = gcf(numerator, denominator)
	numerator /= g
	denominator /= g
	
	return str(superscript(numerator), "⁄", subscript(denominator))
#¼ ½ ¾ ⅐ ⅑ ⅒ ⅓ ⅔ ⅕ ⅖ ⅗ ⅘ ⅙ ⅚ ⅛ ⅜ ⅝ ⅞ ⁄
#⅟ ¼ ⅓ ⅖ ⅙ ⅛ ⅞ ½ ⅔ ⅗ ⅚ ⅜ ⅑ ¾ ⅕ ⅘ ⅐ ⅝
static func pretty_num(a: float) -> String:
	#print("in ", a)
	var negative: bool = a < 0
	var v: float = absf(a)
	var i: int = int(v)
	var r: float = v - i
	if r > 0.99:
		r = 0
		i += 1
	elif r < 0.01:
		r = 0
	#print("i: ", i, " r: ", r)
	var f: String = fraction(r, true)
	if not f.is_empty() and r >= 0.01:
		var z: String = String.num_int64(i)
		var o: String = ""
		if i > 0:
			o += z
		o += f
		if negative:
			o = "-" + o
		#print(f)
		#print(o)
		return o
	return num(a)

## Greatest common factor
static func gcf(a: int, b: int) -> int:
	a = absi(a)
	b = absi(b)
	var lo: int = mini(a, b)
	var hi: int = maxi(a, b)
	if lo == 0:
		return hi
	var k: int = 0
	while ((lo | hi) & 1) == 0:
		lo >>= 1
		hi >>= 1
		k += 1
	while (lo & 1) == 0:
		lo >>= 1
	var first: bool = true
	while first or (hi != 0):
		while (hi & 1) == 0:
			hi >>= 1
		if (lo > hi):
			var tmp: int = hi
			hi = lo
			lo = tmp
		hi -= lo
		first = false
	return lo << k

func to_pretty_string(bake_arguments: Array = [], simplify_constants: bool = true) -> String:
	var stack: PackedStringArray = []
	var order: PackedByteArray = []
	var grouped: PackedByteArray = []
	var constant: Array = []
	#print("bargs ", bake_arguments)
	for t: RPNTerm in items:
		match t.type:
			RPN.Operation.NUMBER:
				#print("append ", t.value)
				stack.append(pretty_num(t.value))
				order.append(255)
				grouped.append(false)
				constant.append(t.value)
			RPN.Operation.ADD:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var a: String = stack[ai]
				var b: String = stack[bi]
				var ac = constant[ai]
				var bc = constant[bi]
				#print("add ", a, " ", b)
				if a == "0":
					stack.remove_at(ai)
					order.remove_at(ai)
					grouped.remove_at(ai)
					constant.remove_at(ai)
					break
				if b == "0":
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if ac != null and bc != null and simplify_constants:
					#print("ac ", ac)
					#print("bc ", bc)
					stack.set(ai, pretty_num(ac + bc))
					constant.set(ai, ac + bc)
					#print("add to ", ac + bc)
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				var o := str(a, "+", b)
				o.replace("+-", "-")
				stack.set(ai, o)
				order.set(ai, 0)
				grouped.set(ai, false)
				stack.remove_at(bi)
				order.remove_at(bi)
				grouped.remove_at(bi)
				constant.remove_at(bi)
			RPN.Operation.SUBTRACT:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var a: String = stack[ai]
				var b: String = stack[bi]
				var ac = constant[ai]
				var bc = constant[bi]
				if a == "0":
					b = "-" + b
					if b.begins_with("--"):
						b = b.right(-2)
					stack.set(bi, b)
					stack.remove_at(ai)
					order.remove_at(ai)
					grouped.remove_at(ai)
					constant.remove_at(ai)
					break
				if b == "0":
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if ac != null and bc != null and simplify_constants:
					stack.set(ai, pretty_num(ac - bc))
					constant.set(ai, ac - bc)
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				var o := str(a, "-", b)
				o.replace("--", "+")
				stack.set(ai, o)
				order.set(ai, 0)
				grouped.set(ai, false)
				stack.remove_at(bi)
				order.remove_at(bi)
				grouped.remove_at(bi)
				constant.remove_at(ai)
			RPN.Operation.MULTIPLY:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var aord: int = order[ai]
				var bord: int = order[bi]
				var agroup: bool = grouped[ai]
				var bgroup: bool = grouped[bi]
				var a: String = stack[ai]
				var b: String = stack[bi]
				var ac = constant[ai]
				var bc = constant[bi]
				
				var o: String
				var g: bool = false
				if not agroup and aord < 1:
					a = str("(", a, ")")
					agroup = true
				if not bgroup and bord < 1:
					b = str("(", b, ")")
					bgroup = true
				if a == "0":
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if b == "0":
					stack.remove_at(ai)
					order.remove_at(ai)
					grouped.remove_at(ai)
					constant.remove_at(ai)
					break
				if ac != null and bc != null and simplify_constants:
					stack.set(ai, pretty_num(ac * bc))
					constant.set(ai, ac * bc)
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if agroup and bgroup:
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
				constant.remove_at(bi)
			RPN.Operation.DIVIDE:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var aord: int = order[ai]
				var bord: int = order[bi]
				var agroup: bool = grouped[ai]
				var bgroup: bool = grouped[bi]
				var a: String = stack[ai]
				var b: String = stack[bi]
				var ac = constant[ai]
				var bc = constant[bi]
				
				var o: String
				var g: bool = false
				if not agroup and aord < 1:
					a = str("(", a, ")")
					agroup = true
				if not bgroup and bord < 1:
					b = str("(", b, ")")
					bgroup = true
				if a == "0":
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if ac != null and bc != null and simplify_constants and bc != 0:
					stack.set(ai, pretty_num(ac / bc))
					constant.set(ai, ac / bc)
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if b == "0":
					o = "inf"
				else:
					o = str(a, "÷", b)
				stack.set(ai, o)
				order.set(ai, 1)
				grouped.set(ai, g)
				stack.remove_at(bi)
				order.remove_at(bi)
				grouped.remove_at(bi)
				constant.remove_at(bi)
			RPN.Operation.POWER:
				var ai: int = stack.size() - 2
				var bi: int = stack.size() - 1
				var aord: int = order[ai]
				var bord: int = order[bi]
				var agroup: bool = grouped[ai]
				var bgroup: bool = grouped[bi]
				var a: String = stack[ai]
				var b: String = stack[bi]
				var ac = constant[ai]
				var bc = constant[bi]
				
				var o: String
				
				if b == "0":
					stack.set(ai, "1")
					order.set(ai, 255)
					grouped.set(ai, false)
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if a == "0":
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if b == "1":
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if ac != null and bc != null and simplify_constants:
					stack.set(ai, pretty_num(ac ** bc))
					constant.set(ai, ac ** bc)
					stack.remove_at(bi)
					order.remove_at(bi)
					grouped.remove_at(bi)
					constant.remove_at(bi)
					break
				if not agroup and aord < 2:
					a = str("(", a, ")")
					agroup = true
				if not bgroup and bord < 2:
					b = str("(", b, ")")
					bgroup = true
				if (agroup or aord > 2) and absf(bc - int(bc)) < 0.01:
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
				constant.remove_at(bi)
			RPN.Operation.SIGN:
				var ai: int = stack.size() - 1
				var a: String = stack[ai]
				var ac = constant[ai]
				if ac != null and simplify_constants:
					stack.set(ai, pretty_num(sign(ac)))
					constant.set(ai, sign(ac))
					order.set(ai, 255)
					grouped.set(ai, false)
					break
				stack.set(ai, str("◨(", a, ")"))
				grouped.set(ai, true)
				order.set(ai, 254)
				constant.set(ai, false)
			RPN.Operation.SINE:
				var ai: int = stack.size() - 1
				var a: String = stack[ai]
				var ac = constant[ai]
				if ac != null and simplify_constants:
					stack.set(ai, pretty_num(sin(ac)))
					constant.set(ai, sin(ac))
					order.set(ai, 255)
					grouped.set(ai, false)
					break
				stack.set(ai, str("↝(", a, ")"))
				grouped.set(ai, true)
				order.set(ai, 254)
				constant.set(ai, false)
			RPN.Operation.ABSOLUTE:
				var ai: int = stack.size() - 1
				var a: String = stack[ai]
				var ac = constant[ai]
				if ac != null and simplify_constants:
					stack.set(ai, pretty_num(abs(ac)))
					constant.set(ai, abs(ac))
					order.set(ai, 255)
					grouped.set(ai, false)
					break
				stack.set(ai, str("|", a, "|"))
				grouped.set(ai, true)
				order.set(ai, 254)
				constant.set(ai, false)
			RPN.Operation.GET_ARG:
				var i: int = stack.size() - 1
				var j: int = constant.get(i)
				var v = bake_arguments.get(j) if bake_arguments.size() > j else null
				#print("arg ", j, " : ", v)
				var o: String
				if v != null:
					o = pretty_num(v)
					constant.set(i, v)
				else:
					o = str("v", subscript(j - 2))
					constant.set(i, null)
				stack.set(i, o)
				order.set(i, 255)
				grouped.set(i, true)
			RPN.Operation.GET_X:
				stack.append("x")
				order.append(255)
				grouped.append(true)
				constant.append(null)
			RPN.Operation.GET_Y:
				stack.append("y")
				order.append(255)
				grouped.append(true)
				constant.append(null)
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
				o.append(num(t.value))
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
