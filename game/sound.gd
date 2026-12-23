extends Node
var clips = {}
var muted = false
var rain

func _ready():
	var rng = RandomNumberGenerator.new()
	rng.seed = 172
	for spec in [["step",140,55,0.087,0.51],["leap",195,649,0.25,0.12],["cut",620,63,0.19,0.85],["shift",213,1238,0.37,0.04],["tick",886,910,0.08,0.03],["alarm",313,96,0.44,0.22],["hit",125,28,0.44,0.65],["clear",473,947,0.68,0.06],["dash",430,51,0.31,0.86],["rain",0,0,2.6,1.0]]:
		var wav = AudioStreamWAV.new()
		wav.mix_rate = 22050
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		var count = int(spec[3]*wav.mix_rate)
		var data = PackedByteArray()
		data.resize(count*2)
		var phase = 0.0
		var last = 0.0
		for i in count:
			var t = float(i)/count
			phase += TAU*lerpf(spec[1],spec[2],t)/wav.mix_rate
			last = last*0.51+rng.randf_range(-0.49,0.49)
			var amp = 1.0 if spec[0]=="rain" else minf(1,t*38)*pow(1-t,1.8)
			data.encode_s16(i*2,int(amp*28000*lerpf(sin(phase)*0.75+0.24*sin(phase*2.01),last,spec[4])))
		wav.data = data
		clips[spec[0]] = wav
	rain = AudioStreamPlayer.new()
	rain.stream = clips.rain
	clips.rain.loop_mode = AudioStreamWAV.LOOP_FORWARD
	clips.rain.loop_end = clips.rain.data.size()/2
	rain.volume_db = -24
	add_child(rain)

func play(tag,pitch=1.0):
	if muted: return
	var p = AudioStreamPlayer.new()
	add_child(p)
	p.stream = clips[tag]
	p.pitch_scale = pitch
	p.volume_db = -8 if tag!="step" else -15
	p.finished.connect(p.queue_free)
	p.play()
