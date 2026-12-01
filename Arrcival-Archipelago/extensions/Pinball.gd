extends "res://content/keeper/keeper2/Pinball.gd" 

func _ready():
	super._ready()
	var multipler = GameWorld.archipelago.get_mining_multiplier()
	baseDamage *= multipler