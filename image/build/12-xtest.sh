#!/bin/bash
# Verify the native cross toolchain inside the riscv64 container
export PATH=/xtools/bin:$PATH; cd /tmp
echo '#include <iostream>
#include <vector>
#include <openssl/crypto.h>
int main(){std::vector<int>v{1,2,3};try{throw 5;}catch(int e){std::cout<<"cxx ok "<<v.size()+e<<" "<<OpenSSL_version(0)<<"\n";}}' > a.cc
F="-O2 -pipe -mcpu=sifive-u74 -march=rv64gc_zba_zbb -mabi=lp64d"
g++ $F -flto a.cc -o a -lcrypto && ./a && readelf -d a | grep NEEDED
/usr/bin/readelf -A a | grep arch | cut -c1-120
/usr/bin/g++ $F a.cc -o b -lcrypto && ./b
diff <(gcc -v 2>&1 | grep '^gcc version') <(/usr/bin/gcc -v 2>&1 | grep '^gcc version') >/dev/null && echo same-gcc
diff <(echo | gcc $F -dM -E -x c - | sort) <(echo | /usr/bin/gcc $F -dM -E -x c - | sort) >/dev/null && echo same-macros || echo MACROS-DIFFER
time g++ -O2 -c a.cc; time /usr/bin/g++ -O2 -c a.cc
