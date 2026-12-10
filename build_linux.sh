#!/usr/bin/env bash
# Builds ZeroVSH Patcher with a current pspdev toolchain. Run it in the repository root.
# Output: bin/zerovsh_patcher.prx (plus the unstripped .elf for crash analysis).
# DEBUG=1 ./build_linux.sh builds with the debug output enabled (off by default).
set -e

# 1. the user-mode clock module
(cd user && make clean && make)

# 2. embed it in the kernel module. The buffer must start on a 64-byte boundary
#    (sceKernelLoadModuleBuffer refuses it otherwise), hence aligned(64).
python3 - <<'PY'
d = open('user/zerovsh_upatcher.prx', 'rb').read()
out = "unsigned int size_zerovsh_user_module = %d;\n" % len(d)
out += "unsigned char zerovsh_user_module[%d] __attribute__((aligned(64))) = {\n" % len(d)
out += ",".join(("\n" if i and i % 16 == 0 else "") + "0x%02X" % b for i, b in enumerate(d))
open('kernel/zerovsh_upatcher.h', 'w').write(out + "\n};\n")
PY

# 3. the kernel module
(cd kernel && make clean && make DEBUG="${DEBUG:-0}")
mkdir -p bin
cp kernel/zerovsh_patcher.prx bin/zerovsh_patcher.prx
cp kernel/zerovsh_patcher.elf bin/zerovsh_patcher.elf
echo "Built: bin/zerovsh_patcher.prx"
