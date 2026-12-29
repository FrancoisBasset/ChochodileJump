shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 zenith;
uniform vec3 horizon;
uniform vec3 glow;
uniform vec3 sunlight;
uniform vec2 dimensions;
uniform vec2 sun_at;
uniform float time_s;
uniform float space;
uniform float rays;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.103, 0.097, 0.113));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float nebula(vec2 p) {
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec2 i = floor(p);
	return mix(mix(hash(i), hash(i + vec2(1.,0.)), f.x),
		mix(hash(i + vec2(0.,1.)), hash(i + 1.), f.x), f.y);
}

void fragment() {
	vec2 uv = UV;
	vec2 d = (uv - sun_at) * dimensions / 540.0;
	float sun_dist = length(d);
	vec3 sky = mix(zenith, horizon, smoothstep(-0.15, 0.83, uv.y));
	sky = mix(sky, glow, 0.58 * smoothstep(0.35, 0.84, uv.y));
	if (space < 1.) {
		float halo = 0.28 * exp(-sun_dist*2.7) + 0.55 * exp(-sun_dist*9.5);
		float beams = sin(atan(d.y, d.x) * 18.0 + time_s * 0.11) * 0.5 + 0.5;
		halo += beams*beams * rays * exp(-sun_dist*1.9);
		halo += 0.08 * (1.0 - smoothstep(0.098, 0.102, sun_dist));
		halo += 1.0 - smoothstep(0.071, 0.074, sun_dist);
		sky = mix(sky, sunlight, clamp(halo * (1.-space), 0.0, 1.0));
	}
	if (space > 0.) {
		vec2 p = (uv - 0.5) * dimensions / 460.0;
		float n = nebula(p*3.+vec2(time_s*.012,0.)) + 0.45*nebula(p*8.0);
		float gas = 1.0 - smoothstep(0.05, 0.65, abs(p.y + p.x + 0.46 - 0.55*n));
		sky += space * gas * n * n * vec3(0.24,0.08,0.36);
		vec2 cells = uv * dimensions / 24.;
		float star = hash(floor(cells));
		float sparkle = 1.0 - smoothstep(.003,.060,length(fract(cells) - vec2(.15+.7*star,.2+.6*fract(star*31.))));
		sky += space * step(.67, star) * sparkle * (0.66 + 0.31 * sin(time_s*2.+281.*star));
	}
	ALBEDO = sky;
}
