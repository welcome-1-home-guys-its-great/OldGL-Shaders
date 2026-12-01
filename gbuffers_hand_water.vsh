#version 110
#define ENTITY_LIGHTING
#define ENTITY_LIGHT_STRENGTH 1.0 // [0.0 0.25 0.5 0.75 1.0]
varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;

float dirLight(vec3 n, vec3 p){
    if (dot(p, p) < 0.0001) return 0.0;
    return max(dot(n, normalize(p)), 0.0);
}

void main(){
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).st;
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).st;

    float shade = 1.0;
    bool hasNormal = dot(gl_Normal, gl_Normal) > 0.0001;   // modded models may have no normals
    vec3 nv = gl_NormalMatrix * gl_Normal;
#ifdef ENTITY_LIGHTING
    if (hasNormal){
        vec3 n = normalize(nv);
        float d = dirLight(n, gl_LightSource[0].position.xyz) + dirLight(n, gl_LightSource[1].position.xyz);
        shade = mix(1.0, min(1.0, 0.4 + 0.6 * d), ENTITY_LIGHT_STRENGTH);
    }
#endif
    color = vec4(gl_Color.rgb * shade, gl_Color.a);

    vec4 vp = gl_ModelViewMatrix * gl_Vertex;
    gl_Position = gl_ProjectionMatrix * vp;
}
