#!/bin/sh
# Builds win/build/CandelaASCII.scr on Linux: apt install gcc-mingw-w64-x86-64
set -e; cd "$(dirname "$0")"; python3 data.py
x86_64-w64-mingw32-windres -c 65001 settings.rc -O coff -o build/res.o
x86_64-w64-mingw32-gcc -O2 -Wall -Wextra -DUNICODE -D_UNICODE -municode -mwindows main.c build/res.o -o build/CandelaASCII.scr -static -lopengl32 -lgdi32 -lshell32 -lcomctl32 -ladvapi32 -lwinmm -luser32
ls -l build/CandelaASCII.scr
