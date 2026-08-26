extends Node
## M1 昼夜循环 + 简单天气（晴/雨）：
## 控制太阳旋转/光照能量、环境光、天空色、雨天雾效。

@export var minutes_per_day := 12.0
@export var start_hour := 8.0
@export var sun_path: NodePath
@export var environment_path: NodePath

var time_of_day := 8.0
var day_count := 1
var weather := "clear"
var weather_smooth := 0.0

var _sun: DirectionalLight3D
var _env: WorldEnvironment
var _weather_noise: FastNoiseLite
var _weather_timer := 0.0


func _ready() -> void:
	_sun = get_node(sun_path)
	_env = get_node(environment_path)
	_weather_noise = FastNoiseLite.new()
	_weather_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	_weather_noise.frequency = 0.02
	_weather_noise.seed = 7788
	time_of_day = start_hour


func _process(delta: float) -> void:
	time_of_day = fmod(time_of_day + delta * 24.0 / (minutes_per_day * 60.0), 24.0)
	if time_of_day < 0.01 and time_of_day + delta * 24.0 / (minutes_per_day * 60.0) >= 24.0:
		day_count += 1

	# 天气：约每 90 秒按噪声决定一次目标状态，然后平滑过渡
	_weather_timer += delta
	if _weather_timer >= 90.0:
		_weather_timer = 0.0
		var v := _weather_noise.get_noise_1d(Time.get_ticks_msec() * 0.00001)
		weather = "rain" if v > 0.3 else "clear"
	var target := 1.0 if weather == "rain" else 0.0
	weather_smooth = move_toward(weather_smooth, target, delta * 0.15)

	_apply_lighting()


func _apply_lighting() -> void:
	var ang := (time_of_day - 6.0) / 24.0 * TAU
	var elevation_deg := rad_to_deg(asin(clampf(sin(ang), -1.0, 1.0)))
	_sun.rotation_degrees.x = -elevation_deg

	var day_factor := clampf(sin(ang), 0.0, 1.0)
	var rain_factor := weather_smooth

	_sun.light_energy = 1.2 * day_factor * (1.0 - rain_factor * 0.5)
	if _sun.light_energy < 0.05:
		_sun.light_energy = 0.05

	var env: Environment = _env.environment
	env.ambient_light_energy = lerpf(0.12, 1.0, day_factor) * (1.0 - rain_factor * 0.3)
	env.ambient_light_color = Color(0.25, 0.3, 0.5).lerp(Color(0.75, 0.8, 0.9), day_factor)

	var sky_mat := env.sky.sky_material as ProceduralSkyMaterial
	if sky_mat != null:
		var day_sky := Color(0.25, 0.5, 0.9).lerp(Color(0.62, 0.66, 0.72), rain_factor)
		var night_sky := Color(0.03, 0.05, 0.12)
		sky_mat.sky_top_color = night_sky.lerp(day_sky, day_factor)
		sky_mat.sky_horizon_color = Color(0.1, 0.12, 0.18).lerp(
			Color(0.72, 0.84, 0.95).lerp(Color(0.6, 0.62, 0.66), rain_factor), day_factor)

	env.fog_enabled = rain_factor > 0.05
	env.fog_density = lerpf(0.0005, 0.012, rain_factor)
	env.fog_light_color = Color(0.7, 0.72, 0.75)


func get_info() -> Dictionary:
	var hour := floori(time_of_day)
	var minute := floori((time_of_day - hour) * 60.0)
	return {
		"day": day_count,
		"hour": hour,
		"minute": minute,
		"weather_text": "雨" if weather == "rain" else "晴",
	}
