#include <flutter/runtime_effect.glsl>

// S102 P2 flagship — cloth-warp: the Apple Sports move. A woven flag
// texture slowly breathing under the match hero, tinted by the two
// clubs' colors. Loop-free, branch-free SkSL — cheap on Impeller/Skia.

uniform vec2 uSize;
uniform float uTime;
uniform vec4 uColorA;
uniform vec4 uColorB;
uniform float uIntensity;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;

  // Traveling warp — two superposed waves make the cloth breathe.
  float warp = sin(uv.x * 6.2831 + uTime) * 0.5
             + sin(uv.x * 12.566 - uTime * 0.7) * 0.25;
  float y = uv.y + warp * 0.035;

  // Fine weave: two perpendicular thread grids.
  float weave = sin(uv.x * uSize.x * 0.35) * sin(y * uSize.y * 0.35);
  float thread = 0.5 + 0.5 * weave;

  // A soft light crest sweeps with the fold.
  float crest = uv.x + warp * 0.08 - uTime * 0.03;
  float sheen = smoothstep(0.30, 0.0, abs(fract(crest) - 0.5));

  // Club A washes the left, club B the right, seam warped by the cloth.
  vec4 tint = mix(uColorA, uColorB, smoothstep(0.15, 0.85, uv.x + warp * 0.06));

  // Premultiplied output; whisper-level so content reads on top.
  float lum = (0.10 + 0.05 * thread + 0.09 * sheen) * uIntensity;
  fragColor = vec4(tint.rgb * lum, lum);
}
