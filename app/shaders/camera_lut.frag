#version 460 core
// Efek kamera berbodi (K-044): LUT 3D 64^3 dalam 512x512 (8x8 petak 64x64;
// petak ke-b = biru b, di dalam petak x = merah, y = hijau) ditambah butir.
//
// Dipakai lewat ImageFilter.shader (Impeller): uniform vec2 pertama diisi
// mesin dengan ukuran tekstur masukan, sampler pertama berisi masukan.

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uGrain;  // 0..1, dari layout.json effect.grain
uniform float uSeed;   // berganti tiap bingkai supaya butir bergerak
uniform sampler2D uInput;
uniform sampler2D uLut;

out vec4 fragColor;

vec3 lookup(vec3 c) {
  c = clamp(c, 0.0, 1.0);
  float b = c.b * 63.0;
  float b0 = floor(b);
  float b1 = min(b0 + 1.0, 63.0);
  // Pusat texel di dalam petak, supaya bilinear tidak bocor ke petak tetangga.
  vec2 rg = c.rg * 63.0 + 0.5;
  vec2 t0 = (vec2(mod(b0, 8.0), floor(b0 / 8.0)) * 64.0 + rg) / 512.0;
  vec2 t1 = (vec2(mod(b1, 8.0), floor(b1 / 8.0)) * 64.0 + rg) / 512.0;
  return mix(texture(uLut, t0).rgb, texture(uLut, t1).rgb, b - b0);
}

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(12.9898, 78.233)) + uSeed) * 43758.5453);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / uSize;
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  vec4 src = texture(uInput, uv);
  vec3 rgb = src.a > 0.0 ? src.rgb / src.a : src.rgb;
  rgb = lookup(rgb);
  // Butir monokrom, sedikit lebih kasar dari 1 px.
  float n = hash(floor(frag / 1.5)) - 0.5;
  rgb = clamp(rgb + n * uGrain * 0.32, 0.0, 1.0);
  fragColor = vec4(rgb * src.a, src.a);
}
