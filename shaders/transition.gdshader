shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform float amount;
uniform vec3 mist;

void fragment() {
	// Cloud bank between two landscapes, always behind the playable plane.
	float shelf = abs(UV.y-0.5)*.8 + .05*sin(11.*UV.x + 4.*UV.y) + .025*cos(UV.x*27.);
	ALBEDO = mist + vec3(0.045,0.04,0.02)*cos(shelf*13.);
	ALPHA = smoothstep(0.,.48,amount - shelf + .075);
}
