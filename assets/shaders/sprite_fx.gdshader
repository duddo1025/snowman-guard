shader_type canvas_item;
// 그림을 한 가지 색으로 번쩍이게(solid) 하거나, 점을 걸러 흐리게(dither) 보여준다.
// 반투명을 쓰지 않아서 팔레트에 없는 색이 생기지 않는다.
uniform vec4 solid_color : source_color = vec4(1.0);
uniform bool solid = false;
uniform int dither = 0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	ivec2 p = ivec2(UV / TEXTURE_PIXEL_SIZE);
	if (dither == 1 && (p.x + p.y) % 2 == 0) { c.a = 0.0; }
	if (dither == 2 && (p.x % 2 + p.y % 2) != 0) { c.a = 0.0; }
	if (solid) { c.rgb = solid_color.rgb; }
	COLOR = c;
}
