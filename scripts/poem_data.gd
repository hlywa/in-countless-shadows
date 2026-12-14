extends RefCounted
class_name PoemData

## Hand-authored formal data. Indices are zero-based.
## Meter and rhyme use the working editorial readings.

const SONNET_LINES := [
	"Who will believe my verse in time to come,",
	"If it were fill'd with your most high deserts?",
	"Though yet heaven knows it is but as a tomb",
	"Which hides your life, and shows not half your parts.",
	"If I could write the beauty of your eyes",
	"And in fresh numbers number all your graces,",
	"The age to come would say 'This poet lies;",
	"Such heavenly touches ne'er touch'd earthly faces.'",
	"So should my papers, yellow'd with their age,",
	"Be scorn'd, like old men of less truth than tongue,",
	"And your true rights be term'd a poet's rage",
	"And stretchèd meter of an antique song:",
	"But were some child of yours alive that time,",
	"You should live twice; in it, and in my rhyme."
]

const METER_EXPECTATION := [0, 1, 0, 1, 0, 1, 0, 1, 0, 1]
const FEATURED_WORD := {
	"text": "stretchèd",
	"line_index": 11,
	"syllables": ["stretch", "èd"],
	"syllable_count": 2
}
const RHYME_PAIRS := [
	{"a": 0, "b": 2, "words": ["come", "tomb"], "class": "A"},
	{"a": 1, "b": 3, "words": ["deserts", "parts"], "class": "B"},
	{"a": 4, "b": 6, "words": ["eyes", "lies"], "class": "C"},
	{"a": 5, "b": 7, "words": ["graces", "faces"], "class": "D"},
	{"a": 8, "b": 10, "words": ["age", "rage"], "class": "E"},
	{"a": 9, "b": 11, "words": ["tongue", "song"], "class": "F"},
	{"a": 12, "b": 13, "words": ["time", "rhyme"], "class": "G"}
]

static func rhyme_partner(line_index: int) -> int:
	for pair in RHYME_PAIRS:
		if pair.a == line_index:
			return pair.b
		if pair.b == line_index:
			return pair.a
	return -1

# These sound families apply wherever a word is placed.
const SOUND_FAMILIES := {
	"come":"COME", "tomb":"TOMB", "some":"COME",
	"deserts":"DESERTS", "parts":"PARTS",
	"eyes":"EYE", "lies":"EYE",
	"graces":"ACES", "faces":"ACES",
	"age":"AGE", "rage":"AGE",
	"tongue":"TONGUE", "song":"SONG",
	"time":"IME", "rhyme":"IME",
	"life":"IFE", "wife":"IFE",
	"will":"ILL", "fill'd":"ILL",
	"high":"EYE", "my":"EYE",
	"true":"OO", "you":"OO",
	"knows":"OZE", "shows":"OZE",
	"write":"ITE", "right":"ITE",
	"verse":"ERSE", "worse":"ERSE",
	"men":"EN", "then":"EN"
}
const HISTORICAL_OR_SLANT := []
const EDITORIAL_RHYME_PAIRS := [["come","tomb"],["deserts","parts"],["tongue","song"]]
const SYLLABLE_OVERRIDES := {
	"believe":2, "deserts":2, "heaven":2, "poet's":2, "beauty":2, "numbers":2,
	"number":2, "graces":2, "poet":2, "heavenly":3, "earthly":2,
	"faces":2, "papers":2, "yellow'd":2, "scorn'd":1, "stretchèd":2,
	"meter":2, "antique":2, "alive":2, "twice":1, "would":1,
	"touches":2, "less":1, "term'd":1, "rage":1, "should":1
}
const ECHO_GROUPS := [["number","numbers"],["poet","poet's"],["touches","touch'd"],["age"],["time"]]
const TENSIONS := [
	["truth","lies"],["beauty","eyes"],["child","rhyme"],
	["verse","truth"],["poet","lies"],["life","tomb"]
]

static func normalize_word(word: String) -> String:
	var result := word.to_lower().strip_edges()
	while not result.is_empty() and not _is_letter(result.unicode_at(0)):
		result = result.substr(1)
	while not result.is_empty() and not _is_letter(result.unicode_at(result.length()-1)):
		result = result.substr(0,result.length()-1)
	return result

static func _is_letter(code: int) -> bool:
	return (code >= 97 and code <= 122) or code == 232

static func syllable_count(word: String) -> int:
	var key := normalize_word(word)
	if SYLLABLE_OVERRIDES.has(key):
		return int(SYLLABLE_OVERRIDES[key])
	var stress := str(STRESS_PATTERNS.get(key,"?"))
	if stress != "?":
		return stress.length()
	return 1

static func sound_family(word: String) -> String:
	return str(SOUND_FAMILIES.get(normalize_word(word),""))

static func rhyme_evidence(a: String,b: String) -> String:
	var family_a := sound_family(a)
	var family_b := sound_family(b)
	if not family_a.is_empty() and family_a == family_b:
		return "supported"
	var aa := normalize_word(a)
	var bb := normalize_word(b)
	for pair in EDITORIAL_RHYME_PAIRS:
		if (aa == pair[0] and bb == pair[1]) or (aa == pair[1] and bb == pair[0]):
			return "possible"
	return "unknown"

static func echo_key(word: String) -> String:
	var normalized := normalize_word(word)
	for group in ECHO_GROUPS:
		if normalized in group:
			return str(group[0])
	return normalized

# A question mark marks an unknown stress.
const STRESS_PATTERNS := {
	"who":"?","will":"?","believe":"01","my":"?","verse":"1","in":"?",
	"time":"1","to":"?","come":"1","if":"?","it":"?","were":"?",
	"with":"?","your":"?","most":"1","high":"1","deserts":"01",
	"though":"?","yet":"?","heaven":"10","knows":"1","is":"?",
	"but":"?","as":"?","a":"?","tomb":"1","which":"0","hides":"1",
	"life":"1","and":"?","shows":"1","not":"1","half":"1",
	"parts":"1","i":"?","could":"1","write":"1","the":"?",
	"beauty":"10","of":"?","eyes":"1","fresh":"1","numbers":"10",
	"number":"10","all":"1","graces":"10","age":"1","would":"?",
	"say":"1","this":"?","poet":"10","poet's":"10","lies":"1","such":"1",
	"heavenly":"100","touches":"10","earthly":"10","faces":"10",
	"so":"?","should":"?","papers":"10","yellow'd":"10",
	"be":"?","scorn'd":"1","like":"1","old":"1","men":"1",
	"less":"1","truth":"1","than":"?","tongue":"1","true":"1",
	"rights":"1","term'd":"1","rage":"1","stretchèd":"10",
	"meter":"10","an":"?","antique":"01","song":"1","some":"1",
	"child":"1","yours":"1","alive":"01","that":"?","you":"?",
	"live":"1","twice":"1","rhyme":"1","ne'er":"1","touch'd":"1",
	"fill'd":"1"
}
const RHETORICAL_MARKERS := ["but","yet","though","so","then","if"]
static func stress_pattern(word: String) -> String:
	var key := normalize_word(word)
	return str(STRESS_PATTERNS.get(key,"?"))

static func metrical_evidence(words: Array[String]) -> Dictionary:
	var pattern := ""
	var uncertain := 0
	for word in words:
		var stress := stress_pattern(word)
		if stress == "?" or stress.find("?") >= 0:
			uncertain += 1
			for i in range(syllable_count(word)):
				pattern += "?"
		else:
			pattern += stress
	var deviations := 0
	for i in range(mini(pattern.length(),METER_EXPECTATION.size())):
		var symbol := pattern.substr(i,1)
		if symbol != "?" and int(symbol) != int(METER_EXPECTATION[i]):
			deviations += 1
	return {"pattern":pattern,"unknown_words":uncertain,"deviations":deviations,
		"syllables":pattern.length(),"candidate":pattern.length() == 10,
		"stress_verified":false, "template_fit":uncertain == 0 and deviations == 0 and pattern.length() == 10}

# Reading hypotheses depend on words and their line positions.
static func reading_hypotheses(lines: Array) -> Array[String]:
	var normalized_lines: Array = []
	for line in lines:
		var words: Array[String] = []
		for word in line:
			words.append(normalize_word(str(word)))
		normalized_lines.append(words)
	var readings: Array[String] = []
	for n in range(normalized_lines.size()):
		var words: Array = normalized_lines[n]
		if "life" in words and "tomb" in words:
			readings.append("Line %d: life shares a line with the tomb — shelter or confinement?" % (n+1))
		if "truth" in words and "lies" in words:
			readings.append("Line %d: truth and lies confront one another." % (n+1))
		if "child" in words and "rhyme" in words:
			readings.append("Line %d: inheritance and poetry occupy the same breath." % (n+1))
	if normalized_lines.size() == 14:
		var opening: Array = []
		for n in range(4):
			opening.append_array(normalized_lines[n])
		var closing: Array = []
		for n in range(12,14):
			closing.append_array(normalized_lines[n])
		if "tomb" in opening and "life" in closing:
			readings.append("The couplet answers the opening tomb with life — does it resolve the loss?")
		if "lies" in opening and "truth" in closing:
			readings.append("Truth arrives after the accusation of lies — who has authority?")
		if "child" in closing and "rhyme" in closing:
			readings.append("The couplet holds child and rhyme together as rival forms of survival.")
		var earlier: Array = []
		for n in range(12):
			earlier.append_array(normalized_lines[n])
		if "time" in earlier and "time" in closing:
			readings.append("Time returns in the couplet, altered by its position.")
	return readings

static func turn_evidence(previous_words: Array[String], current_words: Array[String], line_index: int) -> Dictionary:
	if current_words.is_empty():
		return {"possible":false,"reason":""}
	var first := normalize_word(current_words[0])
	if first in RHETORICAL_MARKERS and line_index > 0:
		return {"possible":true,"reason":"discourse marker, interpretation required"}
	return {"possible":false,"reason":""}

static func line_report(ids: Array, pieces: Array[Dictionary]) -> Dictionary:
	var words: Array[String] = []
	var syllables := 0
	var internal_pauses: Array[int] = []
	for index in range(ids.size()):
		var piece: Dictionary = pieces[ids[index]]
		var word: String = piece["word"]
		words.append(word)
		syllables += int(piece["syllables"])
		if index < ids.size() - 1 and word.right(1) in [",", ";", ":", "?", "!"]:
			internal_pauses.append(index)
	var ending := "" if words.is_empty() else words[-1]
	return {
		"ids": ids, "words": words, "syllables": syllables, "has_words": not ids.is_empty(),
		"ending": ending, "end_stopped": ending.right(1) in [".", "?", "!", ";", ":"],
		"internal_pauses": internal_pauses
	}

static func composition_report(line_ids: Array, pieces: Array[Dictionary]) -> Dictionary:
	var lines: Array[Dictionary] = []
	var used := 0
	var ten := 0
	var filled := 0
	var turns: Array[int] = []
	var echoes: Dictionary = {}
	var arranged_words: Array = []
	for n in range(line_ids.size()):
		var ids: Array = line_ids[n]
		var line := line_report(ids, pieces)
		var words: Array[String] = line["words"]
		lines.append(line)
		arranged_words.append(words)
		for i in range(ids.size()):
			var key := echo_key(words[i])
			if not echoes.has(key):
				echoes[key] = []
			echoes[key].append(ids[i])
		used += ids.size()
		if not ids.is_empty():
			filled += 1
			var turn: Dictionary = turn_evidence([],words,n)
			if bool(turn["possible"]):
				turns.append(n)
		if line["syllables"] == 10:
			ten += 1
	var pairs: Array[Dictionary] = []
	var matched := 0
	var tentative_rhymes := 0
	var rhyme_obligations: Array[Dictionary] = []
	for pair in RHYME_PAIRS:
		var a: int = pair["a"]
		var b: int = pair["b"]
		var evidence: String = rhyme_evidence(str(lines[a]["ending"]), str(lines[b]["ending"]))
		var is_match := evidence == "supported" or evidence == "possible"
		if is_match:
			matched += 1
		if evidence == "possible":
			tentative_rhymes += 1
		pairs.append({"a":a,"b":b,"match":is_match,"evidence":evidence})
		if evidence == "unknown" and (not str(lines[a]["ending"]).is_empty() or not str(lines[b]["ending"]).is_empty()):
			rhyme_obligations.append({"a":a,"b":b,"left":str(lines[a]["ending"]),"right":str(lines[b]["ending"])})
	var complete := used == pieces.size() and filled == CompositionState.LINE_COUNT
	return {"lines":lines,"filled":filled,"ten":ten,"rhymes":matched,
		"turns":turns,"pairs":pairs,"echoes":echoes,"rhyme_obligations":rhyme_obligations,
		"hypotheses":reading_hypotheses(arranged_words),"complete":complete,
		"tentative_rhymes":tentative_rhymes}
