#version 450
/* blit.frag: the frame, bilinear (a pixel to a pixel when it was drawn for this window) */
layout(set = 0, binding = 0) uniform sampler2D frame;
layout(location = 0) in vec2 v_uv;
layout(location = 0) out vec4 o_col;
void main()
{
    o_col = texture(frame, v_uv);
}
