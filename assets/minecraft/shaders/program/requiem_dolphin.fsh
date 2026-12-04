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
    float left = luma(texture(DiffuseSampler, texCoord - vec2(oneTexel.x, 0.0)).rgb);
    float right = luma(texture(DiffuseSampler, texCoord + vec2(oneTexel.x, 0.0)).rgb);
    float up = luma(texture(DiffuseSampler, texCoord - vec2(0.0, oneTexel.y)).rgb);
    float down = luma(texture(DiffuseSampler, texCoord + vec2(0.0, oneTexel.y)).rgb);
    float edge = clamp((abs(left - right) + abs(up - down)) * 3.0, 0.0, 1.0);
    vec2 p = texCoord - 0.5;
    p.x *= InSize.x / InSize.y;
    float d = length(p);
    float pulse = fract(Time);
    float ring = exp(-pow((d - pulse * 1.1) * 14.0, 2.0)) * (1.0 - pulse);
    vec3 color = mix(base, base * vec3(0.8, 1.0, 1.15), 0.5);
    color += vec3(0.4, 0.9, 1.0) * edge * (0.25 + ring * 1.6);
    fragColor = vec4(color, 1.0);
}
