class_name RPNTerm
extends Resource

@export var type: RPN.Operation = RPN.Operation.NUMBER
## Only does anything when type is set to number
@export var value: float = 1
func _init(_type: RPN.Operation = RPN.Operation.NUMBER, _value: float = 1):
	type = _type
	value = _value
