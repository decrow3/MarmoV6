#version 120
#extension GL_ARB_texture_rectangle : enable
uniform sampler2DRect image;
uniform vec3 background;
uniform vec3 thresholds[255];
void main() {
    vec3 v = texture2DRect(image,gl_TexCoord[0].st).rgb;
    // Preserve the direction of the summed excursion at the gamut edge.
    vec3 ratio = max(v/(1.0-background),-v/background);
    vec3 rgb = background + v/max(1.0,max(ratio.x,max(ratio.y,ratio.z)));
    // Binary search the linear intensities at half-code boundaries.
    ivec3 code = ivec3(0);
    for (int stride=128;stride>0;stride/=2) {
        ivec3 k = code + ivec3(stride-1);
        vec3 t = vec3(thresholds[k.x].r,thresholds[k.y].g,thresholds[k.z].b);
        code += ivec3(step(t,rgb))*stride;
    }
    gl_FragColor = vec4(vec3(code)/255.0,1.0);
}
