#!/usr/bin/env bash
set -e
(cd user && make clean && make)
python3 - <<'PY'
d = open('user/zerovsh_upatcher.prx', 'rb').read()
out = "unsigned int size_zerovsh_user_module = %d;\n" % len(d)
out += "unsigned char zerovsh_user_module[%d] __attribute__((aligned(16))) = {\n" % len(d)
out += ",".join(("\n" if i and i % 16 == 0 else "") + "0x%02X" % b for i, b in enumerate(d))
open('kernel/zerovsh_upatcher.h', 'w').write(out + "\n};\n")
PY
(cd kernel && make clean && make)
mkdir -p bin
cp kernel/zerovsh_patcher.prx bin/zerovsh_patcher.prx
echo "Built: bin/zerovsh_patcher.prx"
