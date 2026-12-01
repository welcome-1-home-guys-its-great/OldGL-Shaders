#version 110
#define OPAQUE_LEAVES
#define LEAF_HOLE_BRIGHTNESS 0.25 // [0.05 0.10 0.15 0.25 0.35 0.50 0.75 1.00]
//#define MOD_DEBUG
#define AMBIENT_LIGHT 0.00 // [0.00 0.02 0.05 0.10 0.15 0.20 0.30]
#define TORCH_WARMTH 0.00 // [0.00 0.25 0.50 0.75 1.00]
#define FOG_MODE 2 // [0 1 2 3]
#define FOG_START_PCT 0.70 // [0.00 0.10 0.20 0.30 0.40 0.50 0.60 0.70 0.80 0.90]
#define FOG_END_PCT 1.00 // [0.50 0.60 0.70 0.80 0.90 1.00 1.10 1.25 1.50]
#define FOG_FIXED_END 256.0 // [32.0 64.0 96.0 128.0 192.0 256.0 384.0 512.0 1024.0]
#define FOG_CURVE 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0]
//#define SHADOWS
#define SHADOW_STRENGTH 0.45 // [0.10 0.20 0.30 0.45 0.60 0.75 0.90]
#define SHADOW_FILTER 1 // [0 1]
#define SHADOW_SOFTNESS 1.0 // [0.5 1.0 1.5 2.0 3.0]
#define SHADOW_BIAS 0.0006 // [0.0002 0.0004 0.0006 0.0010 0.0020 0.0040]
#define SHADOW_DISTORT 0.85 // [0.00 0.50 0.70 0.85 0.90 0.95]
#define SHADOW_COOL 0.30 // [0.00 0.15 0.30 0.50 0.75 1.00]
const int shadowMapResolution = 1024; // [512 1024 2048 3072 4096]
const float shadowDistance = 96.0; // [32.0 48.0 64.0 96.0 128.0 192.0]

uniform sampler2D texture;
uniform sampler2D lightmap;
varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying float leafFlag;
varying float modFlag;
varying vec3 relPos;
varying vec3 normalW;
varying float fogDist;
varying float fogFar;
vec3 lightColor(vec3 albedo, vec2 lm){
    vec3 l = texture2D(lightmap, lm).rgb;
    l *= mix(vec3(1.0), vec3(1.15, 0.95, 0.75), TORCH_WARMTH * lm.x * (1.0 - 0.7 * lm.y));
    return mix(albedo * l, albedo, AMBIENT_LIGHT);
}
uniform vec3 fogColor;
uniform int isEyeInWater;
vec3 applyFog(vec3 c){
#if FOG_MODE == 0
    return c;
#else
    float f;
    if (isEyeInWater > 0){
        f = gl_Fog.density > 0.0 ? 1.0 - exp(-gl_Fog.density * fogDist)
                                 : clamp((fogDist - gl_Fog.start) * gl_Fog.scale, 0.0, 1.0);
    } else {
#if FOG_MODE == 1
        f = clamp((fogDist - gl_Fog.start) * gl_Fog.scale, 0.0, 1.0);
#else
#if FOG_MODE == 2
        float e = fogFar * 0.70710678 * FOG_END_PCT;   // far plane = renderDistance * sqrt(2)
        float s = e * FOG_START_PCT;
        if (gl_Fog.end > 1.0 && gl_Fog.start < gl_Fog.end){ e = min(e, gl_Fog.end); s = min(s, gl_Fog.start); }
#else
        float e = FOG_FIXED_END;
        float s = e * FOG_START_PCT;
#endif
        f = clamp((fogDist - s) / max(e - s, 0.001), 0.0, 1.0);
#endif
    }
    f = pow(f, FOG_CURVE);
    return mix(c, fogColor, f);
#endif
}
#ifdef SHADOWS
uniform sampler2D shadowtex0;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
vec3 shadowMul(vec3 p, vec3 n, float sky){
    if (dot(n, n) < 0.25) return vec3(1.0);
    n = normalize(n);
    float dist = length(p);
    float fade = 1.0 - smoothstep(shadowDistance * 0.75, shadowDistance, dist);
    vec3 L = normalize(vec3(shadowModelView[0][2], shadowModelView[1][2], shadowModelView[2][2]));
    float up = smoothstep(0.0, 0.12, L.y);
    float k = sky * up * fade;
    if (k <= 0.001) return vec3(1.0);
    float ndl = dot(n, L);
    vec4 sp = shadowProjection * (shadowModelView * vec4(p + n * (0.05 + dist * 0.002), 1.0));
    sp.xy /= length(sp.xy) * SHADOW_DISTORT + (1.0 - SHADOW_DISTORT);
    vec3 uv = sp.xyz * 0.5 + 0.5;
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 || uv.z > 1.0) return vec3(1.0);
    float bias = SHADOW_BIAS * (1.0 + 2.0 * (1.0 - clamp(ndl, 0.0, 1.0)));
    float texel = SHADOW_SOFTNESS / float(shadowMapResolution);
    float lit = 0.0;
#if SHADOW_FILTER == 0
    lit = step(uv.z - bias, texture2D(shadowtex0, uv.xy).x);
#else
    for (int i = -1; i <= 1; i++){
        for (int j = -1; j <= 1; j++){
            lit += step(uv.z - bias, texture2D(shadowtex0, uv.xy + vec2(float(i), float(j)) * texel).x);
        }
    }
    lit /= 9.0;
#endif
    lit = min(lit, smoothstep(-0.02, 0.12, ndl));
    vec3 tint = mix(vec3(1.0), vec3(0.80, 0.90, 1.15), SHADOW_COOL);
    return mix(vec3(1.0), (1.0 - SHADOW_STRENGTH) * tint, (1.0 - lit) * k);
}
#endif

void main(){
    vec4 t = texture2D(texture, texcoord);
#ifdef OPAQUE_LEAVES
    if (leafFlag > 0.5){
        if (t.a < 0.5) t = vec4(vec3(LEAF_HOLE_BRIGHTNESS), 1.0);   // fill see-through holes
        else t.a = 1.0;
    }
#endif
    vec4 c = t * color;
    vec3 sm = vec3(1.0);
#ifdef SHADOWS
    sm = shadowMul(relPos, normalW, smoothstep(0.35, 0.95, lmcoord.y));
#endif
    c.rgb = lightColor(c.rgb, lmcoord) * sm;
#ifdef MOD_DEBUG
    if (modFlag > 0.5) c.rgb = mix(c.rgb, vec3(1.0, 0.0, 1.0), 0.6);
#endif
    c.rgb = applyFog(c.rgb);
    gl_FragData[0] = c;
}
