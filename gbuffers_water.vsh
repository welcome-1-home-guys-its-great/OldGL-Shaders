#version 110
attribute vec4 mc_Entity;
varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying float waterFlag;
varying float fogDist;
varying float fogFar;

void main(){
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).st;
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).st;
    color = gl_Color;
    float id = mc_Entity.x;
    waterFlag = (abs(id - 8.0) < 0.5 || abs(id - 9.0) < 0.5 || abs(id - 10005.0) < 0.5) ? 1.0 : 0.0;
    vec4 vp = gl_ModelViewMatrix * gl_Vertex;
    fogDist = length(vp.xyz);
    float m22 = gl_ProjectionMatrix[2][2];
    float m22p = m22 + 1.0;
    fogFar = abs(m22p) > 0.000001 ? 0.05 * (m22 - 1.0) / m22p : 100000.0;
    gl_Position = gl_ProjectionMatrix * vp;
}
