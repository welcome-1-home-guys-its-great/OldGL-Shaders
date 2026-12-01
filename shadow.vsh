#version 110
//#define SHADOWS
#define SHADOW_DISTORT 0.85 // [0.00 0.50 0.70 0.85 0.90 0.95]
varying vec2 texcoord;
varying vec4 color;
void main(){
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).st;
    color = gl_Color;
    vec4 p = ftransform();
#ifdef SHADOWS
    p.xy /= length(p.xy) * SHADOW_DISTORT + (1.0 - SHADOW_DISTORT);
#else
    p = vec4(2.0, 2.0, 2.0, 1.0);   // shadows off: everything is clipped, pass costs almost nothing
#endif
    gl_Position = p;
}
