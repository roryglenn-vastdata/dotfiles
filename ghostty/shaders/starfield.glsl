// Cosmic starfield for Ghostty: slow drifting, twinkling stars and a faint nebula
// glow, drawn only where the terminal shows its dark background, never over text.

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// One layer of stars on a grid; each cell holds at most one star.
vec3 stars(vec2 uv, float scale, float speed, float t) {
    vec2 p = uv * scale + vec2(t * speed, t * speed * 0.35);
    vec2 cell = floor(p);
    vec2 local = fract(p) - 0.5;
    float h = hash(cell);
    if (h > 0.08) return vec3(0.0); // about 8% of cells hold a star

    vec2 offset = vec2(hash(cell + 1.7), hash(cell + 3.1)) - 0.5;
    float d = length(local - offset * 0.7);
    float twinkle = 0.55 + 0.45 * sin(t * (0.6 + h * 9.0) + h * 40.0);
    float core = smoothstep(0.06, 0.0, d) * twinkle;

    // Star colors: stellar gold, pulsar blue, nebula violet, plain white.
    float pick = hash(cell + 9.4);
    vec3 tint = pick < 0.25 ? vec3(1.0, 0.82, 0.4)
              : pick < 0.5  ? vec3(0.37, 0.7, 1.0)
              : pick < 0.65 ? vec3(0.75, 0.55, 1.0)
              : vec3(0.95, 0.95, 1.0);
    return tint * core;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 term = texture(iChannel0, uv);

    // How much this pixel is bare background: dark pixels only.
    float lum = dot(term.rgb, vec3(0.299, 0.587, 0.114));
    float bare = 1.0 - smoothstep(0.09, 0.16, lum);

    vec2 aspect = vec2(iResolution.x / iResolution.y, 1.0);
    vec2 suv = uv * aspect;
    float t = iTime;

    vec3 sky = stars(suv, 18.0, 0.004, t) * 0.55   // far, slow
             + stars(suv, 9.0, 0.009, t) * 0.75    // middle
             + stars(suv, 4.5, 0.016, t) * 0.9;    // near

    // A faint magenta-to-teal nebula wash in the corners.
    float neb = smoothstep(0.9, 0.2, length(uv - vec2(0.85, 0.15)))
              + smoothstep(0.9, 0.3, length(uv - vec2(0.1, 0.9)));
    vec3 nebula = mix(vec3(0.5, 0.1, 0.45), vec3(0.05, 0.4, 0.4), uv.y) * neb * 0.05;

    fragColor = vec4(term.rgb + (sky + nebula) * bare, term.a);
}
