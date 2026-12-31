@tool
class_name LayoutGenerator
extends RefCounted

# static class to generate layouts for our game?

# a Monarch Waystation requires 10 milkweed plants minimum,
# so our layouts should aim to have 10 swamp milkweeds, but not a strict necessity

### PARSER RULES
# E/e - eastern purple coneflower (econeflower)
# S/s - swamp milkweed (sweed)
# A/a - New England aster (neaster)
# L/l - lanceleaf tickseed (lanceleaf)
# P/p - snowpea (snowpea2)
# ? - fill in with a random plant according to some "shuffled multiset"
# SPACE - left empty
# 0-4 - each digit will be assigned a random plant.
#       positions with the same digit will be assigned the same plant.
# 5-9 - same as 0-4, but swamp milkweed will be prioritized into these digits.
#       useful for enforcing the "10 milkweed requirement"
#       (NOTE: we should only be using 5 distinct digits in total because we don't have enough plants!)

# if direction-randomization is turned off, then uppercase faces right and lowercase faces left
# for the fixed location plants. 0-9 and ? will still have randomized directions.
# ALL PRESETS MUST CONTAIN AT LEAST 2 PLANTS!

# normal layouts to train the player. as difficulty increases (more games won),
# move onto the next layout

const LETTERS := {
	"E": "econeflower",
	"S": "sweed",
	"A": "neaster",
	"L": "lanceleaf",
	"P": "snowpea2",
}

const _EMPTY = ""


static func generate_layout(slots: Array[Array], difficulty: int) -> void:
	# for testing, just replace _pick_pattern with a hardcoded preset
	# fill_slots(slots, _pick_pattern(difficulty))
	fill_slots(slots, Presets.PVZ_LIKE)


static func _pick_pattern(difficulty: int) -> GardenPattern:
	# for the first few rounds, go through the 'learning' presets.
	# 2 games on each learning preset
	@warning_ignore("integer_division")
	var learning := difficulty / 2
	if (learning < Presets.progressive_difficulty.size()):
		return Presets.progressive_difficulty[learning]

	# afterwards: 50% "everything" preset, 50% uniformly choosing one of the 16 presets
	var coinflip := StaticVars.prng.randi_range(0, 1) # increase 1 if u want funny presets more often
	if (coinflip == 0):
		return Presets.EVERYTHING
	else:
		var index := StaticVars.prng.randi_range(0, Presets.special_layouts.size() - 1)
		return Presets.special_layouts[index]


static func fill_slots(slots: Array[Array], pattern: GardenPattern) -> void:
	var bag := _multiset_to_bag(pattern.multiset)
	_fisher_yates_shuffle(bag)

	# find the distinct digits
	var low: Array = []
	var high: Array = []
	for line in pattern.layout:
		for cell in line:
			if not cell.is_valid_int():
				continue
			var group := high if cell.to_int() >= 5 else low
			if cell not in group:
				group.append(cell)
	# shuffle to ensure that no digit is preferred over others due to loop scan order
	_fisher_yates_shuffle(high)
	_fisher_yates_shuffle(low)

	# assign a plant to each digit, high digits first
	var combined := high + low
	var digit_plants := {}
	var k := 0
	if (combined.size() > 0):
		for digit in high + low:
			assert(not bag.is_empty(), "layout `%s` has digits but the multiset is empty" % pattern.name)
			if digit in high:
				# milkweed gets priority assignment to 'high' digits
				_bring_milkweed_to(bag, k % bag.size())
			digit_plants[digit] = bag[k % bag.size()]["key"]
			k += 1
			# i don't think % bag size is necessary here? (at least in my presets).
			# idk what claude is writing

		# i think _bring_milkweed_to screws up the shuffled order,
		# so now it's not completely uniformly random anymore...
		# also we should reset k...?
		_fisher_yates_shuffle(bag)
		k = 0

	for row in Constants.ROWS:
		for col in Constants.COLS:
			var cell := pattern.layout[row][col]
			var slot: Slot = slots[row][col]

			if cell == " ":   # space is empty
				_place(slot, _EMPTY, false)
			elif cell == "?": # ? is individually random
				assert(not bag.is_empty(), "layout `%s` has ? but the multiset is empty" % pattern.name)
				var plant: Dictionary = bag[k % bag.size()]
				_place(slot, plant["key"], plant["flipped"])
				k += 1
			elif cell.is_valid_int(): # 0-9 is group random
				# BUG: this is flipping coin every time and not choosing a starting foot.
				# so flips can diverge by more than \pm 1 !!
				_place(slot, digit_plants[cell], _coin_flip())
			else:
				var letter := cell.to_upper()
				assert(letter in LETTERS, "unknown layout character in `%s`: %s" % [pattern.name, cell])
				
				# letter is uppercase. so cell == uppercase is true (left-facing snowpea) iff cell is also uppercase
				# default val for flipped is false (right-facing snowpea)
				var flipped := (cell != letter)
				if not pattern.case_matters:
					flipped = _coin_flip() # same coin-flip bug
				_place(slot, LETTERS[letter], flipped)


static func _place(slot: Slot, stem: String, flipped: bool) -> void:
	if stem == _EMPTY:
		slot.type = Slot.Type.EMPTY
	else:
		slot.type = Slot.Type.WATERPHILIC
	slot.stem = stem
	slot.is_watered = false
	slot.flipped = flipped
	# small perturbation for variety
	slot.x_offset = StaticVars.prng.randi_range(-Constants.MAX_PERTURBATION.x, Constants.MAX_PERTURBATION.x)
	slot.y_offset = StaticVars.prng.randi_range(-Constants.MAX_PERTURBATION.y, Constants.MAX_PERTURBATION.y)
	slot.queue_redraw()


static func _coin_flip() -> bool:
	var coinflip = StaticVars.prng.randf()
	return coinflip < 0.5


# swaps the first unused milkweed (if any) into position i
static func _bring_milkweed_to(bag: Array, i: int) -> void:
	for j in range(i, bag.size()):
		if bag[j]["key"] == "sweed":
			var temp = bag[i]
			bag[i] = bag[j]
			bag[j] = temp
			return

# expands a multiset into an array that you can randomly choose from,
# like marbles a bag
static func _multiset_to_bag(multiset: Dictionary) -> Array:
	var output := []
	var foot := 0
	
	for key in multiset:
		if (multiset[key] > 0):
			# randomly choose what foot to start with
			foot = StaticVars.prng.randi_range(0, 1)
			for i in multiset[key]:
				output.append({"key": key, "flipped": (i % 2 == foot)})
	return output

# apparently this is known as Fisher–Yates shuffle, which gives all permuations equal chance
# https://en.wikipedia.org/wiki/Fisher%E2%80%93Yates_shuffle
static func _fisher_yates_shuffle(array: Array) -> void:
	for i in range(array.size() - 1, 0, -1):
		var j := StaticVars.prng.randi_range(0, i)
		var temp = array[i]
		array[i] = array[j]
		array[j] = temp
