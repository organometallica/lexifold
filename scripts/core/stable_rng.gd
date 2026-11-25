class_name LexifoldStableRng
extends RefCounted

# Park–Miller MINSTD (48271), with rejection sampling for bounded values.
const MODULUS := 2147483647
const RANGE := MODULUS - 1
var state: int


func _init(seed_value: int = 0, stream: int = 0) -> void:
	state = posmod(posmod(seed_value, RANGE) + stream * 104729, RANGE) + 1


func below(bound: int) -> int:
	var cutoff := RANGE - RANGE % bound
	while true:
		state = (state * 48271) % MODULUS
		var sample := state - 1
		if sample < cutoff:
			return sample % bound
	return 0


func shuffle(recipes: Array[String]) -> void:
	for index in range(recipes.size() - 1, 0, -1):
		var other := below(index + 1)
		var saved := recipes[index]
		recipes[index] = recipes[other]
		recipes[other] = saved
