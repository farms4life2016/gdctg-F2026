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

const _EMPTY = ""

const LETTERS := {
	"E": "econeflower",
	"S": "sweed",
	"A": "ne_aster",
	"L": "lanceleaf",
	"P": "snowpea",
}


static func generate_layout(slots: Array[Array], difficulty: int) -> void:
	# for testing, just replace _pick_pattern with a hardcoded preset
	# print("PRNG seed: %d" % StaticVars.rng_seed)
	fill_slots(slots, _pick_pattern(difficulty))
	#fill_slots(slots, Presets.all_patterns[difficulty % Presets.all_patterns.size()])


static func _pick_pattern(difficulty: int) -> GardenPattern:
	# for the first few rounds, go through the 'learning' presets.
	# 2 games on each learning preset
	@warning_ignore("integer_division")
	var learning := difficulty # / 2
	if (learning < Presets.progressive_difficulty.size()):
		return Presets.progressive_difficulty[learning]

	# afterwards: 50% "everything" preset, 50% uniformly choosing one of the special presets
	var coinflip := StaticVars.prng.randi_range(0, 1) # increase range if u want funny presets more often
	if (coinflip == 0):
		return Presets.EVERYTHING
	else:
		var index := StaticVars.prng.randi_range(0, Presets.special_layouts.size() - 1)
		return Presets.special_layouts[index]


static func fill_slots(slots: Array[Array], pattern: GardenPattern) -> void:
	# print("Generating pattern: %s" % pattern.name)

	# find the distinct digits
	var low: Array = []
	var high: Array = []
	for line in pattern.layout:
		for cell in line:
			if not cell.is_valid_int():
				continue
				
			# 0-4 gets placed in "low" digits, 5-9 as "high" digits
			var group: Array = low
			if cell.to_int() >= 5:
				group = high
				
			# this could be slightly more efficient if we used a sorted data structure,
			# but with only 5 elements the overhead is probably not worth it.
			if cell not in group:
				group.append(cell)
	
	var digit_plants := {}  # maps digits to stems. declared here since later code references it
	# even though it might not be always used
	
	# if we have digits...
	var num_digits = low.size() + high.size()
	if (num_digits > 0):
		
		var nonzero_counts := _multiset_to_set(pattern.multiset)
		assert(not nonzero_counts.is_empty(), "layout `%s` has digits but the multiset is empty" % pattern.name)
		_fisher_yates_shuffle(nonzero_counts)  # we only need to shuffle one of the two arrays
		var index := 0                         # for uniformly random behaviour
		
		# assign milkweed to high digit
		if (high.size() > 0):
			index = nonzero_counts.find(LETTERS["S"])
			# if found, assign to random high number
			if (index != -1):
				# shuffle to ensure that no digit is preferred over others due to loop scan order
				_fisher_yates_shuffle(high)
				var last_high = high[high.size() - 1]
				digit_plants[last_high] = LETTERS["S"]
				high.pop_back() # delete the high number so we don't reassign it later
				
				# iterate through the rest of the circular array in later code
				index = (index + 1) % nonzero_counts.size()
			else:
				index = 0
				
		# assign remaining digits. 
		var combined := high + low
		assert(num_digits <= nonzero_counts.size(),
			"layout `%s` has %d distinct digits but the multiset has %d non-zero counts" %
			[pattern.name, num_digits, nonzero_counts.size()])
		# combined might not have the one milkweed entry that might have been added to digit_plants
		for digit in combined:
			digit_plants[digit] = nonzero_counts[index]
			index = (index + 1) % nonzero_counts.size()
		
	# assign the remaining characters and fill out the slots
	var bag := _multiset_to_bag(pattern.multiset)
	_fisher_yates_shuffle(bag)
	var next_flips := {} # maps stems to the direction of its next randomly-facing plant
	var k := 0

	for row in Constants.ROWS:
		for col in Constants.COLS:
			var cell := pattern.layout[row][col]
			var slot: Slot = slots[row][col]

			if cell == " ":   # space is empty
				_place(slot, _EMPTY, false)
			elif cell == "?": # ? is individually random
				assert(not bag.is_empty(), "layout `%s` has ? but the multiset is empty" % pattern.name)
				var stem: String = bag[k] # wraps around if the bag is too small
				_place(slot, stem, _next_flip(next_flips, stem))
				k = (k + 1) % bag.size()
			elif cell.is_valid_int(): # 0-9 is group random
				var stem: String = digit_plants[cell]
				_place(slot, stem, _next_flip(next_flips, stem))
			else:
				var letter := cell.to_upper()
				assert(letter in LETTERS, "unknown layout character in `%s`: %s" % [pattern.name, cell])
				
				var stem: String = LETTERS[letter]
				var flipped := false
				if pattern.case_matters:
					flipped = (cell != letter) # lowercase is flipped (left-facing)
				else:
					flipped = _next_flip(next_flips, stem)
				_place(slot, stem, flipped)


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
	return StaticVars.prng.randf() < 0.5


# the first plant of each species gets a random direction, then they alternate
# like walking on two feet. this ensures that flip direction within a species varies by $\pm 1$
static func _next_flip(next_flips: Dictionary, stem: String) -> bool:
	if stem not in next_flips:
		next_flips[stem] = _coin_flip()
	var flipped: bool = next_flips[stem]
	next_flips[stem] = not flipped
	return flipped

# expands a multiset into an array that you can randomly choose from,
# like marbles a bag
static func _multiset_to_bag(multiset: Dictionary) -> Array:
	var output := []
	
	for key in multiset:
		for i in multiset[key]:
			output.append(key)
	return output

# returns the set of keys with non-zero counts, as an array
# (like a deck of cards that you can randomly choose from)
static func _multiset_to_set(multiset: Dictionary) -> Array:
	var output := []
	
	for key in multiset:
		if multiset[key] > 0:
			output.append(key)
	return output

# apparently this is known as Fisher–Yates shuffle, which gives all permuations equal chance
# https://en.wikipedia.org/wiki/Fisher%E2%80%93Yates_shuffle
static func _fisher_yates_shuffle(array: Array) -> void:
	for i in range(array.size() - 1, 0, -1):
		var j := StaticVars.prng.randi_range(0, i)
		var temp = array[i]
		array[i] = array[j]
		array[j] = temp
