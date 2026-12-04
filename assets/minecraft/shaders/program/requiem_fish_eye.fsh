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
    vec2 p = texCoord * 2.0 - 1.0;
    float r2 = dot(p, p);
    vec2 uv = p * (0.72 + 0.28 * r2) * 0.5 + 0.5;
    vec3 color = texture(DiffuseSampler, clamp(uv, 0.0, 1.0)).rgb;
    float outside = step(1.0, max(abs(uv.x * 2.0 - 1.0), abs(uv.y * 2.0 - 1.0)));
    float rim = smoothstep(0.85, 1.35, sqrt(r2));
    color = mix(color, color * vec3(0.85, 0.98, 1.08), 0.5);
    color *= (1.0 - rim * 0.8) * (1.0 - outside);
    fragColor = vec4(color, 1.0);
}
