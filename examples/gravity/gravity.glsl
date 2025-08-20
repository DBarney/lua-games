// color is the color being used to draw
// Image is the image the effect will be applied to
// texture_coords in the pixel that is being drawn
// screen_coords is the x/y position in the screen
vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords)
{
	return color * Texel(texture, texture_coords);
}