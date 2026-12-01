#version 110
uniform sampler2D texture;
varying vec4 color;
varying vec2 texcoord;
void main(){ gl_FragData[0] = texture2D(texture, texcoord) * color; }
