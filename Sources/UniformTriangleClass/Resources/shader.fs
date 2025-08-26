#version 410 core
uniform float uRed;
out vec4 FragColor;
in vec3 ourColor;

void main()
{
    FragColor = vec4(uRed * uRed * uRed * ourColor.r, ourColor.g / uRed, ourColor.b / uRed, 1.0);
}
