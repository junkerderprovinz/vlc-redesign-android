#!/usr/bin/env python3
"""Fails when an APK's signing block carries data F-Droid's scanner refuses.

Usage: check-signing-blocks.py APK
"""

import struct
import sys

# The blocks fdroidserver's scanner rejects (APK_SIGNING_BLOCK_IDS in scanner.py).
REFUSED = {
    0x2146444E: "Google Play Signature",
    0x71777777: "Meituan payload",
    0x504B4453: "Dependency metadata",
}


def block_ids(apk):
    with open(apk, "rb") as f:
        data = f.read()
    eocd = data.rfind(b"PK\x05\x06")
    central_dir = struct.unpack_from("<I", data, eocd + 16)[0]
    if data[central_dir - 16:central_dir] != b"APK Sig Block 42":
        return []
    size = struct.unpack_from("<Q", data, central_dir - 24)[0]
    # The size counts everything after its first copy, so the pairs start here.
    pos = central_dir - size
    end = central_dir - 24
    ids = []
    while pos < end:
        length = struct.unpack_from("<Q", data, pos)[0]
        ids.append(struct.unpack_from("<I", data, pos + 8)[0])
        pos += 8 + length
    return ids


def main():
    found = [REFUSED[i] for i in block_ids(sys.argv[1]) if i in REFUSED]
    for name in found:
        print(f"{sys.argv[1]}: the signing block carries {name}", file=sys.stderr)
    sys.exit(1 if found else 0)


if __name__ == "__main__":
    main()
