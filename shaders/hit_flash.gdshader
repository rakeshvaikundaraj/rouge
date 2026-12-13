shader_type canvas_item;

// Shared hit flash (DESIGN 12b Tier A.2).
// Drives the sprite toward flash_color for a few frames. Works for ColorRect
// placeholders and for real sprites once they exist.
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash_amount);
}
