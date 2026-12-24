// The vibe-glass look in the colours of the Omarchy theme. See-through, blurred, bright edges, big round corners.
blur { passes 4; offset 6.0; noise 0.05; saturation 1.35; }
layout {
    gaps 16
    background-color "transparent"
    struts { left 0; right 0; top 0; bottom 0; }
    focus-ring {
        on
        width 2
        @RING@
        urgent-color "{{ red }}"
    }
    border { off; }
    shadow { on; softness 48; spread 4; offset x=0 y=14; color "#00000073"; inactive-color "#00000040"; }
    tab-indicator { width 5; gap 6; corner-radius 3; active-color "{{ accent }}"; inactive-color "{{ muted }}"; }
    insert-hint { color "{{ accent }}66"; }
}
window-rule { geometry-corner-radius 22; clip-to-geometry true; }
window-rule {
    match app-id=r"^(footclient|foot|com\.mitchellh\.ghostty)$"
    opacity 1.0
    draw-border-with-background false
    background-effect { blur true; xray false; }
}
recent-windows { highlight { corner-radius 22; active-color "{{ accent }}66"; urgent-color "{{ red }}"; }; }
overview { zoom 0.5; backdrop-color "{{ darker_background }}"; }
cursor { xcursor-theme "WhiteSur-cursors"; xcursor-size 28; }
animations {
    workspace-switch { spring damping-ratio=0.9 stiffness=420 epsilon=0.0001; }
    horizontal-view-movement { spring damping-ratio=0.88 stiffness=420 epsilon=0.0001; }
    window-movement { spring damping-ratio=0.82 stiffness=420 epsilon=0.0001; }
    window-open {
        spring damping-ratio=0.68 stiffness=420 epsilon=0.001
        custom-shader r"
vec4 open_color(vec3 coords_geo, vec3 size_geo) {
    float s = mix(0.84, 1.0, niri_progress);
    vec3 c = vec3((coords_geo.xy - 0.5) / s + 0.5, 1.0);
    if (c.x < 0.0 || c.x > 1.0 || c.y < 0.0 || c.y > 1.0) return vec4(0.0);
    return texture2D(niri_tex, (niri_geo_to_tex * c).st) * niri_clamped_progress;
}
        "
    }
    window-close {
        duration-ms 170
        curve "ease-out-quad"
        custom-shader r"
vec4 close_color(vec3 coords_geo, vec3 size_geo) {
    float s = mix(1.0, 0.88, niri_clamped_progress);
    vec3 c = vec3((coords_geo.xy - 0.5) / s + 0.5, 1.0);
    if (c.x < 0.0 || c.x > 1.0 || c.y < 0.0 || c.y > 1.0) return vec4(0.0);
    return texture2D(niri_tex, (niri_geo_to_tex * c).st) * (1.0 - niri_clamped_progress);
}
        "
    }
}
