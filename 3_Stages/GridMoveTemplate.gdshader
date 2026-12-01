shader_type spatial;

render_mode unshaded;

uniform sampler2D GridTexture : repeat_enable;
uniform float ScrollSpeed = 0.4;
uniform vec2 UVScale = vec2(80, 80);

void fragment() {
    vec2 MovingUV = UV * UVScale;

    MovingUV.y += TIME * ScrollSpeed;

    vec4 Pixel = texture(GridTexture, MovingUV);

    // Discard pixels that are transparent.
    if (Pixel.a < 0.5) {
        discard;
    }

    ALBEDO = Pixel.rgb;
}