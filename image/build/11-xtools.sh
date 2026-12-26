#!/bin/bash
# Runs in the amd64 toolchain container: pack the cross toolchain relocatably into /xtools so that it
# runs natively (x86) inside the emulated riscv64 container.
set -e
T=riscv64-unknown-linux-gnu; H=x86_64-pc-linux-gnu; X=/xtools
command -v patchelf >/dev/null || emerge -q --oneshot dev-util/patchelf >/dev/null 2>&1
rm -rf ${X:?}/*; mkdir -p $X/{bin,lib}
for d in usr/$H/$T usr/lib/gcc/$T usr/libexec/gcc/$T usr/$T/bin usr/lib64/binutils/$T usr/$T/binutils-bin; do
  [ -e /$d ] && { mkdir -p $X/${d%/*}; cp -a /$d $X/${d%/*}/; }; done
cp -L /lib64/ld-linux-x86-64.so.2 $X/lib/
mapfile -t elfs < <(find $X/usr -type f -exec sh -c 'head -c20 "$1" | od -An -tx1 | tr -d " \n" | grep -q "^7f454c460201.\{20\}\(02\|03\)003e00" && echo "$1"' _ {} \;)
for r in 1 2 3; do for e in "${elfs[@]}" $X/lib/*.so*; do ldd "$e" 2>/dev/null | awk '$3 ~ /^\//{print $3}'; done | sort -u | while read -r l; do [ -e "$X/lib/${l##*/}" ] || cp -L "$l" $X/lib/; done; done
for e in "${elfs[@]}"; do
  readelf -l "$e" | grep -q INTERP && patchelf --set-interpreter $X/lib/ld-linux-x86-64.so.2 "$e"
  patchelf --force-rpath --set-rpath $X/lib "$e"; done
for l in $X/lib/*.so*; do case $l in */ld-linux*|*/libc.so*) ;; *) patchelf --force-rpath --set-rpath $X/lib "$l";; esac; done
GB=$(echo $X/usr/$H/$T/gcc-bin/*); BB=$(echo $X/usr/$H/$T/binutils-bin/[0-9]*)
cat > /tmp/w.c <<C
#include <unistd.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
/* native wrapper: call the cross tool with the container root as sysroot */
int main(int c,char**v){char*b=strrchr(v[0],'/');b=b?b+1:v[0];const char*t="$T-";const char*n=!strncmp(b,t,strlen(t))?b+strlen(t):b;
 int cc=!strcmp(n,"gcc")||!strcmp(n,"g++")||!strcmp(n,"cc")||!strcmp(n,"c++")||!strcmp(n,"cpp")||!strncmp(n,"gcc-16",6)||!strncmp(n,"g++-16",6);
 int gt=cc||!strncmp(n,"gcc-",4)||!strcmp(n,"gcov");
 const char*r=!strcmp(n,"cc")?"gcc":n; char p[512];snprintf(p,512,"%s/%s%s",gt?"$GB":"$BB",gt?t:"",r);
 char**a=calloc(c+3,sizeof*a);int j=0;a[j++]=p;if(cc)a[j++]="--sysroot=/";for(int i=1;i<c;i++)a[j++]=v[i];execv(p,a);perror(p);return 127;}
C
gcc -O2 -static -o $X/bin/.wrap /tmp/w.c
for n in gcc g++ cc c++ cpp gcc-ar gcc-nm gcc-ranlib as ld ld.bfd ar nm ranlib strip objcopy objdump readelf strings size addr2line; do
  ln -s .wrap $X/bin/$T-$n; ln -s .wrap $X/bin/$n; done
ls $GB $BB; du -sh $X
