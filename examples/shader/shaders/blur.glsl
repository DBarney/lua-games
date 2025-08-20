vec2 image_size = vec2(100, 100);
extern vec2 offset = vec2(0.01, 0.01);

vec4 effect(vec4 color, Image tex, vec2 tc, vec2 pc)
{

	vec2 pixel_offset = vec2(1.0)/image_size;
	color = Texel(tex, tc); // maybe add a weight here?

	color += Texel(tex, tc + vec2(-offset.x, offset.y));
	color += Texel(tex, tc + vec2(0, offset.y));
	color += Texel(tex, tc + vec2(offset.x, offset.y));

	color += Texel(tex, tc + vec2(-offset.x, 0));
	color += Texel(tex, tc + vec2(0, 0));
	color += Texel(tex, tc + vec2(offset.x, 0));

	color += Texel(tex, tc + vec2(-offset.x, -offset.y));
	color += Texel(tex, tc + vec2(0, -offset.y));
	color += Texel(tex, tc + vec2(offset.x, -offset.y));

	return color / 9.0; // use 10.0 for regular blurring.
}