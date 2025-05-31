#version 460

layout(location = 0) in vec2 qt_TexCoord0;

layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
	float time;
	float waveAmplitude;
	float waveFreq;
};

layout(binding = 1) uniform sampler2D source;

vec2 wave(vec2 uv) {
    return vec2(
        uv.x + sin(uv.y * waveFreq + time) * waveAmplitude,
        uv.y + sin(uv.x * waveFreq + time) * waveAmplitude
    );
}

void main() {
	vec2 uv = wave(qt_TexCoord0);
	vec4 sourceColor = texture(source, uv);
	fragColor = sourceColor;
}

