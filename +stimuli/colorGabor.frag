#version 120
varying vec4 wave;
varying vec3 excursion;
varying vec2 offset;
void main() {
    float v = exp(wave.w*dot(offset,offset))*cos(dot(wave.xy,offset)+wave.z);
    gl_FragColor = vec4(v*excursion,0.0);
}
