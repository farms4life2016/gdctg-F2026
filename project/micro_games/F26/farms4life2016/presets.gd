@tool
class_name Presets
extends RefCounted

static var CDOT := GardenPattern.new(
	"cdot",
	[
		#012345
		"      ", #0
		"  ??  ", #1
		"  ??  ", #2
		"      "  #3
	],
	{
		"econeflower":    1,
		"sweed":          1,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       0
	}
)

static var BORDERLESS := GardenPattern.new(
	"borderless",
	[
		#012345
		"      ", #0
		" ???? ", #1
		" ???? ", #2
		"      "  #3
	],
	{
		"econeflower":    1,
		"sweed":          5,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       0
	}
)

static var CSQUARE := GardenPattern.new(
	"csquare",
	[
		#012345
		" ???? ", #0
		" ???? ", #1
		" ???? ", #2
		" ???? "  #3
	],
	{
		"econeflower":    2,
		"sweed":          10,
		"ne_aster":        2,
		"lanceleaf":      2,
		"snowpea":       0
	}
)

static var EVERYTHING := GardenPattern.new(
	"everything",
	[
		#012345
		"??????", #0
		"??????", #1
		"??????", #2
		"??????"  #3
	],
	{
		"econeflower":    4,
		"sweed":          10,
		"ne_aster":        4,
		"lanceleaf":      4,
		"snowpea":       2
	}
)

# special layouts, only available after max-difficulty has been reached (50% chance instead of "everything")
static var BOXED := GardenPattern.new(
	"boxed",
	[
		#012345
		"SSSSSS", #0
		"S1122S", #1
		"S3344S", #2
		"SSSSSS"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       1
	}
)

static var HORIZONTAL := GardenPattern.new(
	"horizontal",
	[
		#012345
		"SSSSSS", #0
		"111222", #1
		"333444", #2
		"SSSSSS"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       1
	}
)

static var SMALL_BALL := GardenPattern.new(
	"small_ball",
	[
		#012345
		"S1122S", #0
		"S1SS2S", #1
		"S3SS4S", #2
		"S3344S"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       1
	}
)

static var BIG_BALL := GardenPattern.new(
	"big_ball",
	[
		#012345
		"11SS22", #0
		"1SSSS2", #1
		"3SSSS4", #2
		"33SS44"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       1
	}
)

static var MATRIX_DIAG := GardenPattern.new(
	"matrix_diag",
	[
		#012345
		"S3S20S", #0
		"1S3S20", #1
		"01S3S2", #2
		"S01S3S"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       1
	}
)

static var OTHER_DIAG := GardenPattern.new(
	"other_diag",
	[
		#012345
		"S01S3S", #0
		"01S3S2", #1
		"1S3S20", #2
		"S3S20S"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       1
	}
)

static var CHESS := GardenPattern.new(
	"chess",
	[
		#012345
		"S?S?S?", #0
		"?S?S?S", #1
		"S?S?S?", #2
		"?S?S?S"  #3
	],
	{
		"econeflower":    4,
		"sweed":          0,
		"ne_aster":        4,
		"lanceleaf":      4,
		"snowpea":       0
	}
)

static var BIPARTITE := GardenPattern.new(
	"bipartite",
	[
		#012345
		"?S?S?S", #0
		"S?S?S?", #1
		"?S?S?S", #2
		"S?S?S?"  #3
	],
	{
		"econeflower":    4,
		"sweed":          0,
		"ne_aster":        4,
		"lanceleaf":      4,
		"snowpea":       0
	}
)

static var PATCHWORK := GardenPattern.new(
	"patchwork",
	[
		#012345
		"SSSS22", #0
		"SS11SS", #1
		"SS11SS", #2
		"33SSSS"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       0
	}
)

static var OVERLAP := GardenPattern.new(
	"overlap",
	[
		#012345
		"33SSSS", #0
		"SS11SS", #1
		"SS11SS", #2
		"SSSS22"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       0
	}
)

static var RING := GardenPattern.new(
	"ring",
	[
		#012345
		"2SSSS0", #0
		"2S11S0", #1
		"2S11S0", #2
		"2SSSS0"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       0
	}
)

static var CROWN := GardenPattern.new(
	"crown",
	[
		#012345
		"00SS00", #0
		"S0SS0S", #1
		"SSSSSS", #2
		"121212"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       0
	}
)

# easter egg layouts (also part of the same special layout pool)

# all E and P should face right!
static var PVZ_LIKE := GardenPattern.new(
	"pvz_like",
	[
		#012345
		"LPP999", #0
		"LPP099", #1
		"LPP999", #2
		"LPP999"  #3
	],
	{
		"econeflower":    0,
		"sweed":          1,
		"ne_aster":        1,
		"lanceleaf":      0,
		"snowpea":       0
	},
	true
)

static var SIXTY_NINE := GardenPattern.new(
	"sixty_nine",
	[
		#012345
		"666999", #0
		"611999", #1
		"666229", #2
		"666999"  #3
	],
	{
		"econeflower":    1,
		"sweed":          1,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       0
	}
)

# :3 layout. im not a furry btw, just thought this layout would be funny.
static var FURRY := GardenPattern.new(
	"furry",
	[
		#012345
		"11SS00", #0
		"11SS00", #1
		"3S33S3", #2
		"S3SS3S"  #3
	],
	{
		"econeflower":    1,
		"sweed":          0,
		"ne_aster":        1,
		"lanceleaf":      1,
		"snowpea":       0
	}
)

# magnet shroom, reference to altverz level design contest lmao
static var METALOVANIA := GardenPattern.new(
	"metalovania",
	[
		#012345
		"SEPPES", #0
		"SEEEES", #1
		"SAAAAS", #2
		"SSLLSS"  #3
	],
	{
		"econeflower":    0,
		"sweed":          0,
		"ne_aster":        0,
		"lanceleaf":      0,
		"snowpea":       0
	}
)

# keep these vars below the GardenPatterns, since static vars initialize in order
static var progressive_difficulty: Array[GardenPattern] = [
	CDOT, BORDERLESS, CSQUARE, EVERYTHING
]

static var special_layouts: Array[GardenPattern] = [
	BOXED, HORIZONTAL, SMALL_BALL, BIG_BALL, MATRIX_DIAG, OTHER_DIAG,
	CHESS, BIPARTITE, PATCHWORK, OVERLAP, RING, CROWN, # 12
	PVZ_LIKE, SIXTY_NINE, FURRY, METALOVANIA # 4
] # total = 16

static func _collect_patterns() -> Array[GardenPattern]:
	var arr: Array[GardenPattern] = []
	arr.append_array(progressive_difficulty)
	arr.append_array(special_layouts)
	return arr

static var all_patterns: Array[GardenPattern] = _collect_patterns()
