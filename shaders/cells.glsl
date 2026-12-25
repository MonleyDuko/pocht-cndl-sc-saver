// Pass 2: for every cell picks the character whose shape is closest to the picture.
uniform sampler2D uScene;
uniform sampler2D uShape;    // 95 x 2: coverage of the 8 zones of every character
const int RAMP[14] = int[14](14, 26, 12, 27, 29, 11, 73, 79, 65, 88, 5, 16, 24, 32);   // . : , ; = + i o a x % 0 8 @
out vec4 frag;               // rgb colour, a = character index
void main(){
  ivec2 c = ivec2(gl_FragCoord.xy);
  float v[8]; vec3 sum = vec3(0.0); float rn = 0.0; float top = 0.0, low = 1.0;
  for (int y = 0; y < 4; y++) for (int x = 0; x < 2; x++){
    vec4 q = texelFetch(uScene, ivec2(c.x * 2 + x, c.y * 4 + 3 - y), 0); vec3 s = q.rgb; rn = max(rn, q.a);
    float l = max(max(s.r, s.g), max(s.b, dot(s, vec3(0.4, 0.7, 0.2))));
    v[y * 2 + x] = l; sum += s; top = max(top, l); low = min(low, l);
  }
  setup(); float t = cycleT();
  float best = 1e9, id = 0.0;
  if (top > 0.030){
    // stretch the contrast inside the cell so that edges give / \ | _ and similar
    float want = pow(top, 0.62);
    vec4 a = vec4(v[0], v[1], v[2], v[3]) / top, b = vec4(v[4], v[5], v[6], v[7]) / top;
    a = a * a * want; b = b * b * want;
    for (int i = 1; i < 95; i++){
      vec4 da = a - texelFetch(uShape, ivec2(i, 0), 0), db = b - texelFetch(uShape, ivec2(i, 1), 0);
      float e = dot(da, da) + dot(db, db);
      if (e < best) { best = e; id = float(i); }
    }
    // even areas: characters from light to dense
    if (low > top * 0.66) id = float(RAMP[int(clamp(want * 14.0 - 1.6 + (hash(vec2(c) + 5.0) - 0.5) * 0.9, 0.0, 13.0))]);
    // rain: random characters that keep changing
    if (rn > 0.10) id = 1.0 + floor(hash(vec2(c) + floor(t * 5.0 + hash(vec2(c)) * 9.0) * 1.7) * 93.0);
  }
  vec3 col = sum / 8.0; float l = max(col.r, max(col.g, col.b));
  col = l > 0.0 ? col / l * pow(min(l * 1.25, 1.0), 0.66) : col;
  frag = vec4(col, id / 255.0);
}
