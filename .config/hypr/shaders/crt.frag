#version 300 es
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
layout(location = 0) out vec4 fragColor;

const vec2 display_resolution = vec2(1920.0, 1080.0);
const float strength = 0.6;

vec2 curve(vec2 uv) {
  uv = (uv - 0.5) * 2.0;
  uv *= 1.1;
  uv.x *= 1.0 + pow((abs(uv.y) / 8.0), 2.0);
  uv.y *= 1.0 + pow((abs(uv.x) / 8.0), 2.0);
  uv = (uv / 2.0) + 0.5;
  uv = uv * 0.92 + 0.04;
  return uv;
}

float col_mask(vec2 uv) {
  return (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) ? 0.0 : 1.0;
}

float rand(vec2 uv) {
  return fract(sin(dot(uv, vec2(1225.6548, 321.8942))) * 4251.4865);
}

void main() {
  vec2 uv = curve(v_texcoord);
  vec4 pixColor = texture(tex, uv);

  vec3 col;
  col.r = texture(tex, vec2(uv.x + 0.0002, uv.y)).x + 0.05;
  col.g = texture(tex, vec2(uv.x + 0.0002, uv.y + 0.0001)).y + 0.05;
  col.b = texture(tex, vec2(uv.x - 0.0002, uv.y)).z + 0.05;

  col = col * smoothstep(0.0, 1.0, col);
  col = mix(col, col * smoothstep(0.0, 1.0, col), 0.5);

  vec2 offset = (rand(uv) - 0.9) * 1.8 * uv * 2.8;
  col = mix(col, texture(tex, uv + offset).rgb, 0.06);
  col *= 12.8;

  const float blur_directions = 12.0;
  const float blur_quality = 2.0;
  const float blur_size = 12.0;
  const float blur_brightness = 3.6;
  const vec2 blur_radius = blur_size / (display_resolution * 0.5);
  const vec3 bloom_tint = blur_brightness * vec3(1.5, 0.85, 0.40);

  vec3 bloom = vec3(0.0);
  for (float d = 0.0; d < 6.283185307180; d += 6.283185307180 / blur_directions) {
    vec2 dir = vec2(cos(d), sin(d)) * blur_radius;
    for (float i = 1.0 / blur_quality; i <= 1.0; i += 1.0 / blur_quality) {
      bloom += texture(tex, uv + dir * i).rgb;
    }
  }
  col += bloom * bloom_tint / (blur_quality * blur_directions);

  float scanlines = clamp(0.1 + 0.1 * sin(uv.y * display_resolution.y), 0.0, 1.0);
  col *= vec3(0.42 + 0.15 * pow(scanlines, 1.7));

  if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0)
    col = vec3(0.0);

  float phosphor = 0.015;
  float px = uv.x * display_resolution.x * 1.333333333;
  col.r -= clamp(phosphor + phosphor * sin(px), 0.0, 1.0);
  col.g -= clamp(phosphor + phosphor * sin(px + 0.333333333 * display_resolution.x * 1.333333333), 0.0, 1.0);
  col.b -= clamp(phosphor + phosphor * sin(px + 0.666666666 * display_resolution.x * 1.333333333), 0.0, 1.0);

  col *= 0.5;

  vec2 uv_ = uv * (1.0 - uv.yx);
  col *= clamp(pow(uv_.x * uv_.y * 200.0, 0.5), 0.0, 1.0);

  pixColor.r = mix(col.r, mix(col.g, col.b, 0.9), 0.05);
  pixColor.g = mix(col.g, mix(col.r, col.b, 0.3), 0.05);
  pixColor.b = mix(col.b, mix(col.g, col.r, 0.8), 0.05);
  pixColor.rb *= vec2(1.04, 0.8);

  vec3 clean = texture(tex, uv).rgb * col_mask(uv);
  pixColor.rgb = mix(clean, pixColor.rgb, strength);

  fragColor = pixColor;
}
