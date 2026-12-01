#version 110
#define WATER_OPACITY 1.00 // [0.50 0.75 1.00 1.25 1.50]
#define WATER_TINT 0.00 // [0.00 0.25 0.50 0.75 1.00]
#define AMBIENT_LIGHT 0.00 // [0.00 0.02 0.05 0.10 0.15 0.20 0.30]
#define TORCH_WARMTH 0.00 // [0.00 0.25 0.50 0.75 1.00]
#define FOG_MODE 2 // [0 1 2 3]
#define FOG_START_PCT 0.70 // [0.00 0.10 0.20 0.30 0.40 0.50 0.60 0.70 0.80 0.90]
#define FOG_END_PCT 1.00 // [0.50 0.60 0.70 0.80 0.90 1.00 1.10 1.25 1.50]
#define FOG_FIXED_END 256.0 // [32.0 64.0 96.0 128.0 192.0 256.0 384.0 512.0 1024.0]
#define FOG_CURVE 1.0 // [0.5 0.75 1.0 1.5 2.0 3.0]

uniform sampler2D texture;
uniform sampler2D lightmap;
varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying float waterFlag;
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

void main(){
    vec4 c = texture2D(texture, texcoord) * color;
    if (waterFlag > 0.5){
        c.a = clamp(c.a * WATER_OPACITY, 0.0, 1.0);
        c.rgb = mix(c.rgb, c.rgb * vec3(0.55, 0.85, 1.05), WATER_TINT);
    }
    c.rgb = lightColor(c.rgb, lmcoord);
    c.rgb = applyFog(c.rgb);
    gl_FragData[0] = c;
}
