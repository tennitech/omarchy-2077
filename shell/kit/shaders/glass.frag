#version 440

// The glass of NcGlass: a tint that thins across and down, scanlines whose
// rows run in uneven streaks, a brighter line down each side and a little
// light spilled outside. Source for glass.frag.qsb (see shell/kit/README.md
// for the bake command).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 pixelSize;   // item size in device px, spill included
    float spill;      // width of the spill on each side in device px
    float period;     // line pitch in device px
    float darkRows;   // dark rows per period
    float phase;
    vec4 tint;
    float alpha;
    float across;
    float riseFrom;
    float riseTo;
    float fadeFrom;
    float fadeTo;
    float lineAlpha;
    float shade;
    float streak;
    float streakLength;   // device px
    float edge;           // device px
    float edgeAlpha;
    float edgeAcross;
    float spillAlpha;
    float noiseAlpha;
};

float hash(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

void main() {
    vec2 p = floor(qt_TexCoord0 * pixelSize);
    float w = pixelSize.x - 2.0 * spill;
    float x = p.x - spill;
    float v = p.y / pixelSize.y;

    float down = mix(1.0, fadeTo, clamp((v - fadeFrom) / max(1.0 - fadeFrom, 0.001), 0.0, 1.0))
               * mix(riseFrom, 1.0, clamp(v / max(riseTo, 0.001), 0.0, 1.0));

    // Outside the pane: light falling off from each side line.
    float outside = max(-x, x - (w - 1.0));
    if (outside > 0.0) {
        float far = x < 0.0 ? 1.0 : across;
        float a = spillAlpha * far * pow(clamp(1.0 - outside / max(spill, 1.0), 0.0, 1.0), 2.0) * down;
        fragColor = vec4(tint.rgb * a, a) * qt_Opacity;
        return;
    }

    float row = floor((p.y + phase) / period);
    float line = step(period - darkRows, mod(p.y + phase, period));

    // Each scanline is cut into stretches of its own length and brightness.
    float len = streakLength * (0.4 + 1.2 * hash(vec2(row, 7.0)));
    float seg = floor((x + len * hash(vec2(row, 13.0))) / len);
    float lit = 1.0 + streak * (hash(vec2(seg, row)) * 2.0 - 1.0);

    float far = mix(1.0, across, x / max(w - 1.0, 1.0));
    float a = alpha * far * lit * (1.0 - lineAlpha * line);
    a += (hash(p) - 0.5) * 2.0 * noiseAlpha;

    float side = step(min(x, w - 1.0 - x), edge - 1.0);
    a = mix(a, max(a, edgeAlpha * mix(1.0, edgeAcross, x / max(w - 1.0, 1.0))), side) * down;

    a = clamp(a, 0.0, 1.0);
    // Dark rows also block some of the scene behind the pane.
    float cover = clamp(a + shade * line * (1.0 - side), 0.0, 1.0);
    fragColor = vec4(tint.rgb * a, cover) * qt_Opacity;
}
