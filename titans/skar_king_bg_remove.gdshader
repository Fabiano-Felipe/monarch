shader_type canvas_item;

// Removes the dark-gray background (#2d2d2d) from scar-king.png at runtime.
// Applied by SkarKing.gd._apply_skar_king_shader() — do not preprocess the PNG.
uniform vec4 key_color = vec4(0.17647, 0.17647, 0.17647, 1.0);
uniform float threshold : hint_range(0.0, 1.0, 0.01) = 0.15;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	float dist = length(col.rgb - key_color.rgb);
	COLOR = col;
	if (col.a > 0.0 && dist < threshold) {
		COLOR.a = 0.0;
	}
}
