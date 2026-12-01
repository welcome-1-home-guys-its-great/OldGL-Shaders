#version 110
#define CLOUD_OPACITY 1.00 // [0.25 0.50 0.75 1.00]
uniform sampler2D texture;
varying vec4 color;
varying vec2 texcoord;
void main(){
    vec4 c = texture2D(texture, texcoord) * color;
    c.a *= CLOUD_OPACITY;
    gl_FragData[0] = c;
}
