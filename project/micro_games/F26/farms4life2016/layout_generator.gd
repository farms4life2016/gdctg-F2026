class_name LayoutGenerator
extends RefCounted

# static class to generate layouts for our game?

# a Monarch Waystation requires 10 milkweed plants minimum.

static func multiset_to_array(multiset: Dictionary) -> Array:
	var output = []
	
	for key in multiset:
		for i in range(multiset[key]):
			output.append({"key": key, "flipped": (i % 2 == 0)})
	return output

# apparently this is known as Fisher–Yates shuffle, which gives all permuations equal chance
# https://en.wikipedia.org/wiki/Fisher%E2%80%93Yates_shuffle
func shuffle_array(array: Array, prng: RandomNumberGenerator) -> void:
	for i in range(array.size() - 1, 0, -1):
		var j := prng.randi_range(0, i)
		var temp = array[i]
		array[i] = array[j]
		array[j] = temp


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
# for the fixed location plants. 0-9 and ? will still have randomized directions
# ALL LAYOUTS MUST CONTAIN AT LEAST 2 PLANTS!

# normal layouts to train the player. as difficulty increases (more games won),
# move onto the next layout

const cdot := {
	layout = [
		#012345
		"      ", #0
		"  ??  ", #1
		"  ??  ", #2
		"      "  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          1,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       0
	},
	case_matters = false
}

const borderless := [
	#012345
	"      ", #0
	" ???? ", #1
	" ???? ", #2
	"      "  #3
]
const borderless_multiset := {
	"econeflower":    1,
	"sweed":          5,
	"neaster":        1,
	"lanceleaf":      1,
	"snowpea2":       0
}

const csquare := [
	#012345
	" ???? ", #0
	" ???? ", #1
	" ???? ", #2
	" ???? "  #3
]
const cm := {
	"econeflower":    2,
	"sweed":          10,
	"neaster":        2,
	"lanceleaf":      2,
	"snowpea2":       0
}

const everything := [
	#012345
	"??????", #0
	"??????", #1
	"??????", #2
	"??????"  #3
]
const everything_multiset := {
	"econeflower":    4,
	"sweed":          10,
	"neaster":        4,
	"lanceleaf":      4,
	"snowpea2":       2
}

# special layouts, only available after max-difficulty has been reached (50% chance instead of "everything")
const boxed := {
	layout = [
		#012345
		"SSSSSS", #0
		"S1122S", #1
		"S3344S", #2
		"SSSSSS"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       1
	},
	case_matters = false
}

const horizontal := {
	layout = [
		#012345
		"SSSSSS", #0
		"111222", #1
		"333444", #2
		"SSSSSS"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       1
	},
	case_matters = false
}

const small_ball := {
	layout = [
		#012345
		"S1122S", #0
		"S1SS2S", #1
		"S3SS4S", #2
		"S3344S"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       1
	},
	case_matters = false
}

const big_ball := {
	layout = [
		#012345
		"11SS22", #0
		"1SSSS2", #1
		"3SSSS4", #2
		"33SS44"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       1
	},
	case_matters = false
}

const matrix_diag := {
	layout = [
		#012345
		"S3S20S", #0
		"1S3S20", #1
		"01S3S2", #2
		"S01S3S"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       1
	},
	case_matters = false
}

const other_diag := {
	layout = [
		#012345
		"S01S3S", #0
		"01S3S2", #1
		"1S3S20", #2
		"S3S20S"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       1
	},
	case_matters = false
}

const chess := {
	layout = [
		#012345
		"S?S?S?", #0
		"?S?S?S", #1
		"S?S?S?", #2
		"?S?S?S"  #3
	],
	multiset = {
		"econeflower":    3,
		"sweed":          0,
		"neaster":        3,
		"lanceleaf":      3,
		"snowpea2":       0
	},
	case_matters = false
}

const bipartite := {
	layout = [
		#012345
		"?S?S?S", #0
		"S?S?S?", #1
		"?S?S?S", #2
		"S?S?S?"  #3
	],
	multiset = {
		"econeflower":    3,
		"sweed":          0,
		"neaster":        3,
		"lanceleaf":      3,
		"snowpea2":       0
	},
	case_matters = false
}

const patchwork := {
	layout = [
		#012345
		"SSSS22", #0
		"SS11SS", #1
		"SS11SS", #2
		"33SSSS"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       0
	},
	case_matters = false
}

const overlap := {
	layout = [
		#012345
		"33SSSS", #0
		"SS11SS", #1
		"SS11SS", #2
		"SSSS22"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       0
	},
	case_matters = false
}

# easter egg layouts (also part of the same special layout pool)

const pvz_like := [
	#012345
	"EPP???", #0
	"EPP???", #1
	"EPP???", #2
	"EPP???"  #3
]
const pvzm := {
	"econeflower":    0,
	"sweed":          10,
	"neaster":        1,
	"lanceleaf":      1,
	"snowpea2":       0
}
const pvzbool := true
# all E and P should face right!

const sixty_nine := {
	layout = [
		#012345
		"666999", #0
		"611999", #1
		"666229", #2
		"666999"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          1,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       0
	},
	case_matters = false
}

# :3 layout. im not a furry btw, just thought this layout would be funny.
const furry := {
	layout = [
		#012345
		"11SS00", #0
		"11SS00", #1
		"3S33S3", #2
		"S3SS3S"  #3
	],
	multiset = {
		"econeflower":    1,
		"sweed":          0,
		"neaster":        1,
		"lanceleaf":      1,
		"snowpea2":       0
	},
	case_matters = false
}
