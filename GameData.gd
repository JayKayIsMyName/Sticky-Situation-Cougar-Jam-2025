extends Node

signal health_updated(new_health)
signal lives_updated(new_lives)
signal score_updated(new_score)

var health = 3
var lives = 3
var score = 0

const STARTING_HEALTH = 3
const STARTING_LIVES = 3

func _ready():
	reset()

func reset():
	health = STARTING_HEALTH
	lives = STARTING_LIVES
	score = 0
	
func take_damage():
	health -= 1
	health_updated.emit(health)
	return health

func gain_life():
	lives += 1
	lives_updated.emit(lives)

func lose_life():
	lives -= 1
	lives_updated.emit(lives)
	
	health = STARTING_HEALTH
	health_updated.emit(health)
	return lives

func add_score(amount):
	score += amount
	score_updated.emit(score)
