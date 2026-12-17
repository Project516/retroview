#version 330 compatibility

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 normal;
out vec3 feetPlayerPos;

uniform mat4 gbufferModelViewInverse;

void main() {
    // Multiplying the matrices by hand loses banner dye colors on Iris for Vulkan.
    gl_Position = ftransform();
    vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
    feetPlayerPos = (gbufferModelViewInverse * viewPos).xyz;
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    normal = mat3(gbufferModelViewInverse) * (gl_NormalMatrix * gl_Normal);
}
