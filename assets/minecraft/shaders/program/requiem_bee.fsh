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
    float aspect = InSize.x / InSize.y;
    vec2 s = vec2(1.0, 1.7320508);
    vec2 coord = vec2(texCoord.x * aspect, texCoord.y) * 56.0;
    vec4 hc = floor(vec4(coord, coord - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
    vec4 h = vec4(coord - hc.xy * s, coord - (hc.zw + 0.5) * s);
    vec4 cell = dot(h.xy, h.xy) < dot(h.zw, h.zw) ? vec4(h.xy, hc.xy) : vec4(h.zw, hc.zw + 0.5);
    vec2 middle = cell.zw * s / 56.0;
    vec3 color = texture(DiffuseSampler, clamp(vec2(middle.x / aspect, middle.y), 0.0, 1.0)).rgb;
    color *= 1.0 - smoothstep(0.36, 0.5, length(cell.xy)) * 0.55;
    color = mix(color, color * vec3(1.1, 1.0, 0.6) + vec3(0.06, 0.03, 0.12), 0.5);
    fragColor = vec4(color, 1.0);
}
