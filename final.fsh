#version 110
#define EXPOSURE 1.00 // [0.60 0.80 0.90 1.00 1.10 1.25 1.50 2.00]
#define GAMMA 1.00 // [0.70 0.80 0.90 1.00 1.10 1.20 1.40]
#define WARMTH 0.0 // [-1.0 -0.5 0.0 0.5 1.0]
//#define SATURATION_BOOST
#define SATURATION_AMOUNT 1.12 // [0.00 0.50 0.80 1.00 1.12 1.25 1.50 2.00]
//#define CONTRAST_BOOST
#define CONTRAST_AMOUNT 1.05 // [0.90 1.00 1.05 1.10 1.20 1.30]
//#define VIGNETTE
#define VIGNETTE_STRENGTH 0.45 // [0.15 0.30 0.45 0.60 0.80 1.00]

uniform sampler2D gcolor;
varying vec2 texcoord;
void main(){
    vec3 c = texture2D(gcolor, texcoord).rgb;
    c *= EXPOSURE;
    c *= vec3(1.0 + 0.10 * WARMTH, 1.0, 1.0 - 0.10 * WARMTH);
    c = pow(max(c, vec3(0.0)), vec3(1.0 / GAMMA));
#ifdef SATURATION_BOOST
    c = mix(vec3(dot(c, vec3(0.299, 0.587, 0.114))), c, SATURATION_AMOUNT);
#endif
#ifdef CONTRAST_BOOST
    c = (c - 0.5) * CONTRAST_AMOUNT + 0.5;
#endif
#ifdef VIGNETTE
    vec2 d = texcoord - 0.5;
    c *= 1.0 - dot(d, d) * VIGNETTE_STRENGTH;
#endif
    gl_FragColor = vec4(c, 1.0);
}
