extends Node

var Ending_msec = 0

func hitstop(duration: float = 0.08, timescale: float = 0.0):
	Engine.time_scale = timescale
	Ending_msec = Time.get_ticks_msec() + duration * 1000
	hitstop_timer()
	

func hitstop_timer():
	while Time.get_ticks_msec() <= Ending_msec:
		await get_tree().create_timer(0.005, true, false, true).timeout
	Engine.time_scale = 1
