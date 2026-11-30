#version 440

// Slice glitch for NcSliceGlitch, in one pass: the source cut into horizontal
// bands pushed sideways, over a red copy parted one way and a cyan copy the
// other. The offsets shrink with `remain` (1 at the start, 0 at rest) and
// change at each step; `seed` picks another fixed pattern. Source for
// glitch.frag.qsb (see shell/kit/README.md for the bake command).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float pixelWidth; // item width in device px
    float bands;
    float at;         // which step it is on, 0 first
    float remain;
    float seed;
    float maxOffset;  // device px
    float split;      // device px
    float splitAlpha;
    vec4 red;
    vec4 cyan;
};

layout(binding = 1) uniform sampler2D source;

// A fixed value in -1..1 for a band at a step (NcSliceGlitch.jitter).
float jitter(float band, float step_) {
    float v = sin((band + 1.0) * 12.9898 + (step_ + 1.0) * 78.233 + seed) * 43758.5453;
    return fract(v) * 2.0 - 1.0;
}

// The source at a point, transparent outside it (no clamped edge smear).
vec4 tap(vec2 uv) {
    float inside = step(0.0, uv.x) * step(uv.x, 1.0);
    return texture(source, uv) * inside;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float band = min(floor(uv.y * bands), bands - 1.0);
    // Whole device pixels, as the kit snaps.
    float dx = floor(maxOffset * remain * jitter(band, at) + 0.5) / max(pixelWidth, 1.0);
    float sx = floor(split * remain + 0.5) / max(pixelWidth, 1.0);

    vec4 top = tap(vec2(uv.x - dx, uv.y));
    // Premultiplied tints of the silhouette, under the bands.
    vec4 under = (red * tap(uv + vec2(sx, 0.0)).a + cyan * tap(uv - vec2(sx, 0.0)).a) * splitAlpha;
    fragColor = (top + under * (1.0 - top.a)) * qt_Opacity;
}
