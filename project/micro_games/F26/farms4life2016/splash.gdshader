shader_type canvas_item;

uniform sampler2D other_texture;
uniform float blend : hint_range(0.0, 1.0);

void fragment() {
	vec4 a = texture(TEXTURE, UV);
	vec4 b = texture(other_texture, UV);
	float alpha = mix(a.a, b.a, blend);
	// Weight colours by alpha so transparent pixels don't tint the result.
	vec3 rgb = mix(a.rgb * a.a, b.rgb * b.a, blend);
	COLOR = vec4(rgb / max(alpha, 0.001), alpha);
}
