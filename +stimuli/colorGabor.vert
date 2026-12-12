#version 120
attribute vec4 auxParameters0;
attribute vec4 auxParameters1;
varying vec4 wave;
varying vec3 excursion;
varying vec2 offset;
void main() {
    gl_Position = ftransform();
    wave = auxParameters0;
    excursion = auxParameters1.rgb;
    offset = (gl_MultiTexCoord0.xy - vec2(auxParameters1.w)) * vec2(1.0,-1.0) - vec2(0.5);
}
