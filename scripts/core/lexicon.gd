class_name LexifoldLexicon
extends RefCounted

const WORD_PATH := "res://data/lexicon.txt"
const MANIFEST_PATH := "res://data/lexicon_manifest.json"

var _words: Dictionary[String, bool] = {}
var hash: String
var search_index: PackedStringArray
var search_max_length := 0


static func from_words(words: PackedStringArray) -> LexifoldLexicon:
	var lexicon := LexifoldLexicon.new()
	for word in words:
		if word.length() >= 2 and ascii_letters(word):
			lexicon._words[word.to_upper()] = true
	var sorted: Array[String] = lexicon._words.keys()
	sorted.sort()
	var oriented := lexicon._words.duplicate()
	for word in sorted:
		oriented[word.reverse()] = true
		lexicon.search_max_length = maxi(lexicon.search_max_length, word.length())
	lexicon.search_index = PackedStringArray(oriented.keys())
	lexicon.search_index.sort()
	lexicon.hash = ("\n".join(sorted) + "\n").sha256_text()
	return lexicon


static func load_bundled() -> LexifoldLexicon:
	var raw := FileAccess.get_file_as_string(WORD_PATH)
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	var lexicon := from_words(raw.split("\n", false))
	if not manifest is Dictionary or raw.sha256_text() != manifest.get("sha256") or \
			lexicon.hash != manifest.get("sha256") or lexicon.size() != manifest.get("word_count"):
		push_error("Bundled lexicon does not match its manifest")
		return null
	return lexicon


static func ascii_letters(value: String) -> bool:
	for index in value.length():
		var code := value.unicode_at(index)
		if not ((code >= 65 and code <= 90) or (code >= 97 and code <= 122)):
			return false
	return not value.is_empty()


func contains(word: String, minimum: int = 2) -> bool:
	return word.length() >= minimum and ascii_letters(word) and _words.has(word.to_upper())


func size() -> int:
	return _words.size()
