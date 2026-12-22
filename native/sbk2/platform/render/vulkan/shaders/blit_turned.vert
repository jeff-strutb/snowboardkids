#version 450
/* blit_turned.vert: the finished frame over all of the window's image, turned as the phone is held
 * (m: a 2 by 2 matrix, its first column first; k_turns in rdr_vulkan.c) */
layout(push_constant) uniform P { vec4 m; } p;
layout(location = 0) out vec2 v_uv;
void main()
{
    vec2 q = vec2((gl_VertexIndex & 1) != 0 ? 1.0 : 0.0, (gl_VertexIndex & 2) != 0 ? 1.0 : 0.0);
    gl_Position = vec4(mat2(p.m.xy, p.m.zw) * (q * 2.0 - 1.0), 0.0, 1.0);
    v_uv = q;
}
