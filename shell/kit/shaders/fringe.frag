#version 440

// Colour fringe for NcTilt: red is read a little further from the screen
// centre and blue a little nearer, so bright edges part as on the curved
// screen. Source for fringe.frag.qsb (see shell/kit/README.md for the bake
// command).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 shift;   // in texture coordinates
};

layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 r = texture(source, qt_TexCoord0 + shift);
    vec4 g = texture(source, qt_TexCoord0);
    vec4 b = texture(source, qt_TexCoord0 - shift);
    // Premultiplied: each channel carries its own coverage.
    fragColor = vec4(r.r, g.g, b.b, (r.a + g.a + b.a) / 3.0) * qt_Opacity;
}
