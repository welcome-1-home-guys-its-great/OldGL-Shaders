#version 110
#define HURT_FLASH 1.0 // [0.0 0.5 1.0]
#define AMBIENT_LIGHT 0.00 // [0.00 0.02 0.05 0.10 0.15 0.20 0.30]
#define TORCH_WARMTH 0.00 // [0.00 0.25 0.50 0.75 1.00]

uniform sampler2D texture;
uniform sampler2D lightmap;
uniform vec4 entityColor;
varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
vec3 lightColor(vec3 albedo, vec2 lm){
    vec3 l = texture2D(lightmap, lm).rgb;
    l *= mix(vec3(1.0), vec3(1.15, 0.95, 0.75), TORCH_WARMTH * lm.x * (1.0 - 0.7 * lm.y));
    return mix(albedo * l, albedo, AMBIENT_LIGHT);
}

void main(){
    vec4 c = texture2D(texture, texcoord) * color;
    c.rgb = mix(c.rgb, entityColor.rgb, clamp(entityColor.a * HURT_FLASH, 0.0, 1.0));
    vec3 sm = vec3(1.0);
    c.rgb = lightColor(c.rgb, lmcoord) * sm;
    gl_FragData[0] = c;
}
