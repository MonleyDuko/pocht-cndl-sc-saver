#!/bin/bash
# Translates shaders/*.glsl to mac/metal/*.metal. Run it after every change of the shaders. Needs glslangValidator and spirv-cross.
set -euo pipefail
cd "$(dirname "$0")"; mkdir -p metal; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
for s in scene cells screen; do
  python3 - ../shaders/common.glsl ../shaders/$s.glsl > "$T/$s.frag" <<'P'
import re, sys
src = "".join(open(f, encoding="utf-8").read() + "\n" for f in sys.argv[1:])
# Vulkan GLSL: numbers live in one block (struct Params in CandelaView.m), pictures have numbered bindings in the order of their declaration
src = re.sub(r"(?m)^uniform\s+(?:float|vec2|int)\s+\w+(?:\[\d+\])?;", "", src)
n = iter(range(16)); src = re.sub(r"(?m)^uniform sampler2D (\w+);", lambda m: f"layout(set=0, binding={next(n)}) uniform sampler2D {m[1]};", src)
src = re.sub(r"(?m)^out vec4 frag;", "layout(location=0) out vec4 frag;", src); assert "\nuniform" not in src
print("#version 450\nlayout(std140, set=0, binding=15) uniform Params { vec2 uGrid, uRes, uCell; float uTime, uBlack; int uRain, uIntro; int uOrder[14]; };\n" + src)
P
  glslangValidator -V "$T/$s.frag" -o "$T/$s.spv"
  { echo "// Made by mac/shaders.sh from shaders/common.glsl and shaders/$s.glsl, do not edit."; spirv-cross "$T/$s.spv" --msl --msl-version 20100 --msl-decoration-binding --rename-entry-point main "${s}Main" frag; } > metal/$s.metal
done
