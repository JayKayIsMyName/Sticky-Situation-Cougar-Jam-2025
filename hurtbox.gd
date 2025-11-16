extends Area2D
# This function will be called by Rick's StickyHand
func take_damage():
	get_parent().take_damage()
