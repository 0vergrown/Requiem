#version 150

uniform sampler2D DiffuseSampler;
uniform vec2 InSize;
uniform vec2 OutSize;
uniform float Time;
uniform float Stage;
uniform float Intensity;
uniform vec3 Tint;

in vec2 texCoord;
in vec2 oneTexel;

out vec4 fragColor;

float luma(vec3 color) {
    return dot(color, vec3(0.299, 0.587, 0.114));
}

vec3 ghostly(vec3 color, float amount) {
    float l = luma(color);
    vec3 ghost = mix(vec3(l), l * Tint * 1.25 + Tint * 0.06, 0.85);
    return mix(color, ghost, amount);
}

vec3 vagrant(vec2 uv, float amount) {
    vec3 base = texture(DiffuseSampler, uv).rgb;
    vec3 color = ghostly(base, amount);
    vec2 source = texCoord - vec2(0.5, 1.15);
    float angle = atan(source.x, -source.y);
    float phase = Time * 6.2831853;
    float rays = 0.5 + 0.5 * sin(angle * 23.0 + phase) * sin(angle * 11.0 - phase * 2.0);
    rays *= 1.0 - smoothstep(0.2, 1.4, length(source));
    color += Tint * rays * 0.08 * amount;
    float vignette = smoothstep(0.55, 1.35, length((texCoord - 0.5) * 2.0));
    return mix(color, Tint * 0.12, vignette * 0.55 * amount);
}

void main() {
    vec3 base = texture(DiffuseSampler, texCoord).rgb;
    vec2 p = texCoord - 0.5;
    p.x *= InSize.x / InSize.y;
    float dist = length(p);
    float t = clamp(Time / 0.85, 0.0, 1.0);
    float radius = 0.0;
    float saturation = 0.3;
    if (Stage < 0.5) {
        radius = (1.0 - pow(1.0 - t, 2.0)) * 1.25;
        saturation = 1.0;
    } else if (Stage < 1.5) {
        radius = (1.0 - t * t) * 1.25;
    }
    float l = luma(base);
    vec3 outer = mix(vec3(l), base, saturation);
    vec3 inner = mix(vec3(1.0) - base, vec3(1.0 - l) * vec3(0.85, 0.72, 1.0), 0.35);
    float inside = 1.0 - smoothstep(radius - 0.02, radius, dist);
    float ring = smoothstep(radius - 0.07, radius, dist) * (1.0 - smoothstep(radius, radius + 0.015, dist));
    vec3 color = mix(outer, inner, inside);
    color += vec3(0.9, 0.82, 1.0) * ring * step(0.001, radius) * 0.8;
    float vignette = smoothstep(0.6, 1.3, length((texCoord - 0.5) * 2.0));
    color *= 1.0 - vignette * 0.35 * step(1.5, Stage);
    fragColor = vec4(color, 1.0);
}
