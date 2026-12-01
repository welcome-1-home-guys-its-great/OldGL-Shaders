#version 110
varying vec4 color;
void main(){ color = gl_Color; gl_Position = ftransform(); }
