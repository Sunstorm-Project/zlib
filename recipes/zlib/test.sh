#!/bin/sh
# zlib/test.sh — runs on the Solaris 7 VM after pkgadd of SSTzlib.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"

# zlib ships a shared library, not a binary.  Verify the .so is
# installed, is SPARC ELF, and exports the canonical deflate/inflate
# symbols.  Every downstream package that links -lz depends on these.
LIB=${SST_PREFIX}/lib/libz.so.1

[ -f "$LIB" ] || { echo "FAIL: $LIB not found"; exit 1; }
file "$LIB" | grep -qi sparc \
    || { echo "FAIL: $LIB is not SPARC ELF: $(file $LIB)"; exit 1; }

# Check the pkgconfig file too — downstream configure uses it.
PC=${SST_PREFIX}/lib/pkgconfig/zlib.pc
[ -f "$PC" ] || { echo "FAIL: $PC missing (pkgconfig)"; exit 1; }
grep -q "Version:" "$PC" || { echo "FAIL: $PC has no Version: line"; exit 1; }

# Verify exported symbols.  /usr/ccs/bin/nm exists on Solaris 7.
if command -v nm >/dev/null 2>&1; then
    NM=nm
elif [ -x /usr/ccs/bin/nm ]; then
    NM=/usr/ccs/bin/nm
elif [ -x ${SST_PREFIX}/bin/nm ]; then
    NM=${SST_PREFIX}/bin/nm
else
    echo "PASS: zlib library present (no nm to inspect symbols)"
    exit 0
fi

for sym in deflate inflate deflateInit_ inflateInit_ zlibVersion gzopen gzread; do
    if ! $NM -D "$LIB" 2>/dev/null | grep -q " T ${sym}$"; then
        # -D is GNU-nm for dynamic symbols; Solaris nm uses different flags.
        if ! $NM "$LIB" 2>/dev/null | grep -q "${sym}"; then
            echo "FAIL: libz.so.1 missing symbol $sym"
            exit 1
        fi
    fi
done

echo "PASS: zlib library + pkgconfig + symbols smoke test"
