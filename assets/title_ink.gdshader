shader_type canvas_item;
render_mode unshaded;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float glyph_count = 21.0;
float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453);
}
void fragment() {
	vec4 glyph = texture(TEXTURE, UV) * COLOR;
	// Give each letter its own start time.
	float cell = floor(UV.x * glyph_count);
	float local_x = fract(UV.x * glyph_count);
	float local_y = UV.y;
	float phase = clamp(progress * glyph_count - cell, 0.0, 1.0);
	float stroke_a = 0.0;
	float stroke_b = 0.0;
	float stroke_c = 0.0;
	// Downstroke, diagonal, then finishing stroke.
	float a = clamp(phase * 2.8,0.0,1.0);
	float b = clamp((phase-0.34)*3.1,0.0,1.0);
	float c = clamp((phase-0.67)*3.3,0.0,1.0);
	float direction = mod(cell,2.0);
	float down = mix(local_y,1.0-local_y,direction);
	float grain = (hash21(floor(UV*vec2(880.0,260.0)))-0.5)*0.055;
	stroke_a = 1.0-smoothstep(a-0.10,a+0.07,down*0.72+local_x*0.28+grain);
	stroke_b = 1.0-smoothstep(b-0.10,b+0.08,(1.0-local_x)*0.68+(1.0-down)*0.32+grain);
	stroke_c = 1.0-smoothstep(c-0.12,c+0.06,local_x*0.75+down*0.25+grain);
	float revealed = max(stroke_a,max(stroke_b,stroke_c));
	revealed = max(revealed,step(0.999,phase));
	COLOR = vec4(glyph.rgb,glyph.a*revealed);
}
