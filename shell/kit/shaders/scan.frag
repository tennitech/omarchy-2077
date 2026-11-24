#version 440

// Scanlines and noise for NcScan, clipped to a rectangle with 45-degree corner
// cuts. Source for scan.frag.qsb (see shell/kit/README.md for the bake command).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 pixelSize;   // item size in device px
    float period;     // line pitch in device px
    float lineAlpha;
    float noiseAlpha;
    float phase;
    vec4 cuts;        // corner cuts in device px: tl, tr, br, bl
    vec4 lineColor;
    float darkRows;   // dark rows per period
};

float hash(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void main() {
    vec2 p = floor(qt_TexCoord0 * pixelSize);
    vec2 q = pixelSize - 1.0 - p;

    float mask = clamp(p.x + p.y - cuts.x + 1.0, 0.0, 1.0)
               * clamp(q.x + p.y - cuts.y + 1.0, 0.0, 1.0)
               * clamp(q.x + q.y - cuts.z + 1.0, 0.0, 1.0)
               * clamp(p.x + q.y - cuts.w + 1.0, 0.0, 1.0);

    float line = step(period - darkRows, mod(p.y + phase, period));
    float n = hash(p) - 0.5;
    float dark = lineAlpha * line + max(-n, 0.0) * 2.0 * noiseAlpha;
    float light = max(n, 0.0) * 2.0 * noiseAlpha;

    // Premultiplied: white for the light grain, lineColor for lines and dark grain.
    float shade = dark * (1.0 - light);
    fragColor = vec4(vec3(light) + lineColor.rgb * shade, light + shade) * mask * qt_Opacity;
}
