class_name Constants
extends RefCounted

const IMAGE_PATH := 'res://micro_games/F26/farms4life2016/images'

# Keep in sync with Project Settings > Display > Window.
const SCREEN_SIZE := Vector2(1152, 648)

# controls the total number of slots
const ROWS := 4
const COLS := 6

# Distance from one slot's centre to the next, in pixels.
const SLOT_SPACING := Vector2(100, 110)

# Nudges the whole grid away from the screen centre.
const GRID_OFFSET := Vector2(0, 80)

# max variation for each plant
const MAX_PERTURBATION := Vector2i(5, 3)

# approximate % of plant's base against placeholder size
const BASE_PERCENTAGE := 0.5

# watering can logic
const SPLASH_SIZE := Vector2(90, 42)
const SPLASH_OFFSET := Vector2(-89, 55)  # brush centre relative to the mouse
const MIN_COVERAGE := 0.75

# watering can splashes and visuals
const WCAN_TILT_DEGREES := -25.0  # negative = anticlockwise
const SPLASH_INTERVAL := 0.8   # seconds between swaps
const SPLASH_MIN_BLEND := 0.3  # 0 = only splash1
const SPLASH_MAX_BLEND := 0.7  # 1 = only splash2
const SPLASH_SPRITE_OFFSET := Vector2(-84, 34)  # splash art centre, from the mouse

const WATER_FADE = 0.05
const WATER_DB_MAX = 5.0
