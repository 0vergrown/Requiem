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
    vec2 center = vec2(0.5);
    vec2 p = texCoord - center;
    float aspect = InSize.x / InSize.y;
    vec2 q = vec2(p.x * aspect, p.y);
    float dist = length(q);
    vec3 color;
    if (Stage < 0.5) {
        float t = clamp(Time / 0.8, 0.0, 1.0);
        float swirl = t * t * 2.6 * (1.0 - smoothstep(0.0, 0.9, dist));
        float s = sin(swirl);
        float c = cos(swirl);
        vec2 r = vec2(c * q.x - s * q.y, s * q.x + c * q.y) * (1.0 - 0.25 * t);
        color = texture(DiffuseSampler, vec2(r.x / aspect, r.y) + center).rgb;
        color = ghostly(color, 0.5 * t);
        color *= 1.0 - smoothstep(0.75 - 0.35 * t, 1.05, dist) * 0.85;
    } else if (Stage < 1.5) {
        float t = clamp(Time / 0.7, 0.0, 1.0);
        float strength = 0.12 + 0.5 * t;
        vec3 sum = vec3(0.0);
        for (int i = 0; i < 12; i++) {
            float k = float(i) / 11.0;
            sum += texture(DiffuseSampler, center + p * (1.0 - strength * k)).rgb;
        }
        color = ghostly(sum / 12.0, 0.65);
        color *= 1.0 - smoothstep(0.4 - 0.3 * t, 0.9, dist) * 0.9;
        color = mix(color, vec3(0.75, 0.95, 1.0), smoothstep(0.7, 1.0, t));
    } else {
        float t = clamp(Time / 0.8, 0.0, 1.0);
        float ripple = sin(dist * 40.0 - t * 18.0) * 0.012 * (1.0 - t);
        vec2 uv = texCoord + normalize(p + vec2(0.00001)) * ripple;
        color = texture(DiffuseSampler, uv).rgb;
        color = mix(vec3(0.75, 0.95, 1.0), color, smoothstep(0.0, 0.6, t));
    }
    fragColor = vec4(color, 1.0);
}
