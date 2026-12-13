#version 330 compatibility

#include "/lib/terrainLmcoord.glsl"

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;

void main() {
    gl_Position = ftransform();
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = terrainLmcoord();
    glcolor = gl_Color;
}