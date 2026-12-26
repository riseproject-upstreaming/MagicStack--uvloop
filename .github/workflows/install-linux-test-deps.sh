#!/usr/bin/env bash
set -euo pipefail

# cryptography has no CPython 3.15t wheels yet. These dependencies are only
# needed to build test dependencies inside the cibuildwheel container.
if command -v apk >/dev/null 2>&1; then
    if [ "$(uname -m)" = "riscv64" ]; then
        apk add --no-cache cargo openssl-dev libffi-dev pkgconf
    else
        apk add --no-cache openssl-dev libffi-dev pkgconf
    fi
elif [ "$(uname -m)" = "riscv64" ]; then
    # manylinux_2_39_riscv64 ships OpenSSL 3 as openssl-devel.
    dnf install -y cargo openssl-devel libffi-devel pkgconf-pkg-config
else
    # manylinux_2_28 ships OpenSSL 1.1.1; cryptography needs OpenSSL 3.
    yum install -y openssl3-devel libffi-devel pkgconfig
    # EPEL names its pkg-config file openssl3.pc; the build looks for openssl.
    mkdir -p /usr/local/lib/pkgconfig
    ln -s /usr/lib64/pkgconfig/openssl3.pc /usr/local/lib/pkgconfig/openssl.pc
fi
