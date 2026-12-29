shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

// A soft key light and a cool lower hemisphere on the parallax layers.
// The foreground models instead use Godot's dynamic directional light.
uniform vec3 haze;
uniform vec3 tint;
uniform float fog_amount;
uniform float time_s;
uniform int effect; // 1 water, 2 magma, 3 wind, 4 emissive
varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	if (effect == 3) {
		VERTEX.x += .048 * sin(time_s * 1.65 + world_pos.x*.024) * (VERTEX.y + 0.5);
	}
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float k = dot(n, vec3(-0.49,0.72,0.49));
	float half_lambert = smoothstep(-0.64, 0.89, k);
	vec3 shade = mix(vec3(0.61,0.62,0.81),vec3(1.055,1.02,0.97),half_lambert);
	float rim = pow(1.0-abs(n.z),2.6);
	vec3 col = COLOR.rgb * shade * tint;
	col += vec3(0.10,0.085,0.068)*smoothstep(0.78,1.,k);
	col += vec3(0.12,0.146,0.18)*rim;
	if (effect == 1 || effect == 2) {
		float streams = sin(world_pos.x*.35+sin(world_pos.x*1.6)+world_pos.y*.008);
		float flow = sin(world_pos.y*.046+time_s*5.+streams*3.5);
		col = mix(col, COLOR.rgb, .68);
		col += (max(0.,streams)*0.12 + smoothstep(.82,1.,flow)*.11) * (effect == 2 ? vec3(1.,.75,.05) : vec3(.87,1.,1.));
	} else if (effect == 4) {
		col = COLOR.rgb;
	}
	ALBEDO = mix(col, haze, fog_amount);
}
