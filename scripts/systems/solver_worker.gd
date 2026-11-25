class_name LexifoldSolverWorker
extends RefCounted

var _thread: Thread
var _mutex := Mutex.new()
var _cancelled := false


func busy() -> bool:
	return _thread != null


func start(state: LexifoldRunState, rules: LexifoldRulesContent, lexicon: LexifoldLexicon,
		mode: LexifoldPlacementSolver.Mode, budget: int, limit: int) -> bool:
	if busy():
		return false
	_cancelled = false
	var thread := Thread.new()
	var task := LexifoldPlacementSolver.search.bind(state, rules, lexicon, mode, budget, limit, _is_cancelled)
	if thread.start(task) != OK:
		return false
	_thread = thread
	return true


func cancel() -> void:
	_mutex.lock()
	_cancelled = true
	_mutex.unlock()


func _is_cancelled() -> bool:
	_mutex.lock()
	var result := _cancelled
	_mutex.unlock()
	return result


func take(revision: int) -> Dictionary:
	if _thread == null or _thread.is_alive():
		return {}
	var result: Dictionary = _thread.wait_to_finish()
	_thread = null
	if result.revision != revision:
		result.status = LexifoldPlacementSolver.Status.INVALIDATED
		result.moves.clear()
	return result


func close() -> void:
	cancel()
	if _thread != null:
		_thread.wait_to_finish()
		_thread = null
