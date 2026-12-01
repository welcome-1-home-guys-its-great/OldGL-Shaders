#version 110
#define WAVING_PLANTS
#define WAVING_LEAVES
#define WAVE_STRENGTH 1.0 // [0.25 0.5 0.75 1.0 1.5 2.0 3.0]
#define WAVE_SPEED 1.0 // [0.25 0.5 1.0 1.5 2.0 3.0]
#define MOD_SUPPORT

attribute vec4 mc_Entity;
attribute vec2 mc_midTexCoord;
uniform float frameTimeCounter;
uniform vec3 cameraPosition;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying float leafFlag;
varying float modFlag;
varying vec3 relPos;
varying vec3 normalW;
varying float fogDist;
varying float fogFar;

bool eq(float a, float b){ return abs(a - b) < 0.5; }

void main(){
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).st;
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).st;
    color = gl_Color;

    vec4 pos = gbufferModelViewInverse * (gl_ModelViewMatrix * gl_Vertex);
    vec3 wp = pos.xyz + cameraPosition;
    float id = mc_Entity.x;
    float t = frameTimeCounter * WAVE_SPEED;

    // vanilla ids (no block.properties) OR ids from block.properties
    bool plant = eq(id,31.0)||eq(id,37.0)||eq(id,38.0)||eq(id,59.0)||eq(id,141.0)||eq(id,142.0)||eq(id,175.0)||eq(id,207.0)||eq(id,10001.0);
    bool leaf  = eq(id,18.0)||eq(id,161.0)||eq(id,10002.0);
    bool top   = gl_MultiTexCoord0.t < mc_midTexCoord.t;
    leafFlag = leaf ? 1.0 : 0.0;

    bool modLeaf  = eq(id,10003.0);
    bool modPlant = eq(id,10004.0);
    modFlag = (modLeaf || modPlant) ? 1.0 : 0.0;
#ifdef MOD_SUPPORT
    leaf  = leaf  || modLeaf;
    plant = plant || modPlant;
#endif

#ifdef WAVING_PLANTS
    if (plant && top){
        pos.x += sin(t*1.6 + wp.x*0.9 + wp.z*0.7) * 0.06 * WAVE_STRENGTH;
        pos.z += cos(t*1.3 + wp.z*0.8 + wp.y*0.6) * 0.06 * WAVE_STRENGTH;
    }
#endif
#ifdef WAVING_LEAVES
    if (leaf){
        pos.x += sin(t*1.6 + wp.x*0.9 + wp.z*0.7) * 0.03 * WAVE_STRENGTH;
        pos.z += cos(t*1.3 + wp.z*0.8 + wp.y*0.6) * 0.03 * WAVE_STRENGTH;
    }
#endif

    relPos = pos.xyz;
    normalW = (gbufferModelViewInverse * vec4(gl_NormalMatrix * gl_Normal, 0.0)).xyz;

    vec4 vp = gbufferModelView * pos;
    fogDist = length(vp.xyz);
    float m22 = gl_ProjectionMatrix[2][2];
    float m22p = m22 + 1.0;
    fogFar = abs(m22p) > 0.000001 ? 0.05 * (m22 - 1.0) / m22p : 100000.0;
    gl_Position = gl_ProjectionMatrix * vp;
}
