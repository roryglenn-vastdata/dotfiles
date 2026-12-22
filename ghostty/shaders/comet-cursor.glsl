// Comet cursor trail for Ghostty: when the cursor jumps a few cells or more, a
// short tapered streak runs from where it was to where it is now, its tail
// burning away in about a quarter of a second. Ordinary typing (one cell at a
// time) draws nothing. Runs after starfield.glsl, so it sees the stars too.
//
// Uses the cursor uniforms added in Ghostty 1.3. iCurrentCursor.xy is the
// cursor's top-left corner in pixels with y pointing up; .zw is its size.

const float DURATION = 0.26;              // seconds the trail lasts
const vec3 TAIL_TINT = vec3(0.73, 0.60, 0.97); // TokyoNight violet (#bb9af7)

// Distance from p to segment a-b, and how far along it (0 at a, 1 at b).
vec2 segment(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 0.0001), 0.0, 1.0);
    return vec2(length(pa - ba * h), h);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec4 term = texture(iChannel0, fragCoord / iResolution.xy);
    fragColor = term;

    // Unfocused panes get rare frames with large time jumps: skip them.
    if (iFocus == 0) return;
    // Programs that hide the cursor while redrawing (TUIs) leave no trail.
    if (iCursorVisible.x < 0.5) return;

    float age = iTime - iTimeCursorChange;
    if (age < 0.0 || age > DURATION) return;

    float cellH = max(iCurrentCursor.w, 1.0);
    vec2 head = iCurrentCursor.xy + vec2(iCurrentCursor.z, -iCurrentCursor.w) * 0.5;
    vec2 from = iPreviousCursor.xy + vec2(iPreviousCursor.z, -iPreviousCursor.w) * 0.5;

    // Only jumps longer than a couple of cells (a cell is about half as wide
    // as it is tall) get a comet.
    float jump = length(head - from);
    float show = smoothstep(1.0 * cellH, 2.5 * cellH, jump);
    if (show <= 0.0) return;

    // The tail chases the head, easing out, so the streak shortens as it fades.
    float life = age / DURATION;
    float chase = 1.0 - (1.0 - life) * (1.0 - life);
    vec2 tail = mix(from, head, chase);

    vec2 s = segment(fragCoord, tail, head);
    float radius = cellH * 0.38 * s.y;        // thin at the tail, full at the head
    float d = s.x - radius;

    float core = smoothstep(1.5, 0.0, d);                  // anti-aliased body
    float glow = exp(-max(d, 0.0) / (cellH * 0.45)) * 0.45; // soft halo
    float fade = (1.0 - life) * smoothstep(0.0, 0.5, s.y) * show;

    vec3 color = mix(TAIL_TINT, iCurrentCursorColor.rgb, s.y);
    fragColor = vec4(term.rgb + color * (core * 0.5 + glow * 0.35) * fade, term.a);
}
