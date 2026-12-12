extends Node3D

const Shape = preload("res://shapes.gd")
const GOLD := Color("ffc323")
var bell := Node3D.new()
var rung := false
var time := 0.0


func _ready() -> void:
	add_child(bell)
	Shape.oval(bell, Vector3(0, 0.22, 0), Vector3(0.86, 0.82, 0.86), GOLD)
	Shape.drum(bell, Vector3.ZERO, 0.42, 0.55, 0.49, GOLD)
	Shape.drum(bell, Vector3.DOWN * 0.26, 0.58, 0.6, 0.12, Color("ff9718"))
	Shape.oval(bell, Vector3.DOWN * 0.34, Vector3.ONE * 0.32, Color("ab4c25"))
	Shape.oval(bell, Vector3.UP * 0.64, Vector3.ONE * 0.26, GOLD)
	Shape.oval(bell, Vector3(-0.2, 0.33, 0.34), Vector3(0.12, 0.24, 0.1), Color("fffac7"))


func _process(delta: float) -> void:
	time += delta
	bell.position.y = 1.21 + 0.12 * sin(time * 2.8)
	bell.rotation.z = sin(time * 3) * 0.1


func ring() -> void:
	rung = true
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = chime()
	if AudioServer.get_driver_name() != "Dummy":
		player.play()
	var tween := create_tween()
	tween.tween_property(bell, "scale", Vector3.ONE * 1.4, 0.14)
	tween.tween_property(bell, "scale", Vector3.ZERO, 0.24)
	for i in range(24):
		var dot := Shape.oval(self, Vector3.UP, Vector3(0.12, 0.21, 0.12), Color.from_hsv(i / 24.0, 0.71, 1.0))
		var direction := Vector3(1.6, 1.1 + (i % 3) * 0.48, 0).rotated(Vector3.UP, i * TAU / 24)
		var burst := create_tween()
		burst.tween_property(dot, "position", direction + Vector3.UP, 0.43).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		burst.tween_property(dot, "position", direction * Vector3(1.45, 0, 1.45), 0.72).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		burst.tween_callback(dot.queue_free)


# A short three-note chime with no external audio files.
func chime() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var samples := PackedByteArray()
	samples.resize(sound.mix_rate * 3)
	for i in range(samples.size() >> 1):
		var t := float(i) / sound.mix_rate
		var amplitude := 0.0
		for note: float in [659.25, 830.61, 987.77]:
			if t >= 0:
				amplitude += sin(TAU * note * t) * exp(-4.5 * t) * minf(1, 180 * t)
			t -= 0.115
		samples.encode_s16(i * 2, int(7100 * amplitude))
	sound.data = samples
	return sound
