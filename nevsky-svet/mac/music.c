// The synthesizer as its own unit: its short names must not meet the names of the system headers.
#define EARLY 1.1f
#define SOON 2.7f
#include "../sound/synth.c"
void musicInit(float hz, int mode) { sy_init(hz); sy_mode(mode); }
void musicPlace(int i, int place, float mid) { sy_place(i, place, mid); }
void musicRender(double t, float *l, float *r, int n) { sy_render(t, l, r, n); }
