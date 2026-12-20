class_name RPNTerm
extends Resource

@export var type: RPN.Operation = RPN.Operation.NUMBER
## Only does anything when type is set to number or get_arg
@export var value: float = 1
func _init(_type: RPN.Operation = RPN.Operation.NUMBER, _value: float = 1):
	type = _type
	value = _value

static func from_string(s: String) -> RPNTerm:
	if s.is_valid_float():
		return RPNTerm.new(RPN.Operation.NUMBER, s.to_float())
	if s and s[0] == "v":
		var idx: int = s.right(-1).to_int()
		return RPNTerm.new(RPN.Operation.GET_ARG, idx)
	match s:
		"+":
			return RPNTerm.new(RPN.Operation.ADD)
		"-":
			return RPNTerm.new(RPN.Operation.SUBTRACT)
		"*":
			return RPNTerm.new(RPN.Operation.MULTIPLY)
		"/":
			return RPNTerm.new(RPN.Operation.DIVIDE)
		"^":
			return RPNTerm.new(RPN.Operation.POWER)
		"sign":
			return RPNTerm.new(RPN.Operation.SIGN)
		"sine":
			return RPNTerm.new(RPN.Operation.SINE)
		"abs":
			return RPNTerm.new(RPN.Operation.ABSOLUTE)
		"x":
			return RPNTerm.new(RPN.Operation.GET_X)
		"y":
			return RPNTerm.new(RPN.Operation.GET_Y)
	push_error("RPN: unknown token \"{0}\"".format([s]))
	return null

func _to_string() -> String:
	match type:
		RPN.Operation.NUMBER:
			return RPNFormula.num(value)
		RPN.Operation.ADD:
			return "+"
		RPN.Operation.SUBTRACT:
			return "-"
		RPN.Operation.MULTIPLY:
			return "*"
		RPN.Operation.DIVIDE:
			return "/"
		RPN.Operation.POWER:
			return "^"
		RPN.Operation.SIGN:
			return "sign"
		RPN.Operation.SINE:
			return "sine"
		RPN.Operation.ABSOLUTE:
			return "abs"
		RPN.Operation.GET_ARG:
			return "v" + RPNFormula.num(value)
		RPN.Operation.GET_X:
			return "x"
		RPN.Operation.GET_Y:
			return "y"
	return str(type)
