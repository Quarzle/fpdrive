extends Control

@export var energy_display: Node

var energy = 0

func gain_energy(amount):
	energy += amount
	energy_display.set_energy(energy)


func reset():
	energy = 0
	energy_display.set_energy(energy)