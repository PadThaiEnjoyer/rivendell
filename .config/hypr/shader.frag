precision mediump float;

varying vec2 v_texcoord;
uniform sampler2D tex;

const vec2 res = vec2(1920.0, 1080.0);

void main() {
  vec4 c = texture2D(tex, v_texcoord);

  vec2 uv = v_texcoord.xy;
    

  // bloom
  // ------------
    
  //const float blur_directions = 12.0; // default is 12.0 but 24.0+ will look bestest
  //const float blur_quality = 4.0; // default is 3.0  but 4.0+  will look bestest
  //const float blur_size = 0.8; // radius in pixels
  //const float blur_brightness = 0.2; // radius in pixels

  //const vec2 blur_radius = blur_size / (res.xy * 0.5);

  //// Blur calculations may be expensive: blur_directions * blur_quality amount
  //// of iterations 12 * 3 = 36 iterations per pixel by default
  //vec3 bloomColor = vec3(0.0);
  //for (float d = 0.0; d < 6.283185307180; d += 6.283185307180 / blur_directions) {
  //  for (float i = 1.0 / blur_quality; i <= 1.0; i += 1.0 / blur_quality) {
  //    vec3 toAdd = texture2D(tex, uv + vec2(cos(d), sin(d)) * blur_radius * i).rgb;
  //    toAdd *= blur_brightness * vec3(1.0, 0.9, 0.9);
  //    bloomColor += toAdd;
  //  }
  //}

  //bloomColor /= blur_quality * blur_directions;

  //c.rgb += bloomColor;


  // vignette
  // ------------

  const float vignette_outer_r = 1.0;
  const float vignette_inner_r = 0.3;
  const float vignette_strength = 0.8;

  float dist = distance(uv, vec2(0.5));
  float vignette = 1.0 - smoothstep(vignette_inner_r, vignette_outer_r, dist) * vignette_strength;
  c.rgb *= vignette;




  gl_FragColor = c;
}
