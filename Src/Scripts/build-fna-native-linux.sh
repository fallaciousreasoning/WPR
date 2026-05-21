#!/usr/bin/env bash
# Build FNA3D + FAudio for Linux and optionally copy into a .NET output directory.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FNA3D_DIR="$ROOT/ThirdParty/fna/lib/FNA3D"
FAUDIO_DIR="$ROOT/ThirdParty/fna/lib/FAudio"
CMAKE_FLAGS=(-DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5)

build_native_lib() {
    local src_dir=$1
    local build_dir="$src_dir/build"
    if [[ ! -d "$build_dir" ]] || [[ -z "$(find "$build_dir" -maxdepth 1 -name 'lib*.so.*' -type f 2>/dev/null | head -1)" ]]; then
        echo "==> Building $(basename "$src_dir")..."
        cmake -B "$build_dir" "${CMAKE_FLAGS[@]}" -S "$src_dir"
        cmake --build "$build_dir" -j"$(nproc)"
    else
        echo "==> $(basename "$src_dir") already built, skipping."
    fi
}

copy_to_output() {
    local out_dir=$1
    mkdir -p "$out_dir"

    for pair in \
        "FNA3D:$FNA3D_DIR/build" \
        "FAudio:$FAUDIO_DIR/build"; do
        local name="${pair%%:*}"
        local build="${pair##*:}"
        local so_file
        so_file="$(find "$build" -maxdepth 1 -name "lib${name}.so.*" -type f | sort -V | tail -1)"
        if [[ -z "$so_file" ]]; then
            echo "error: lib${name} not found under $build" >&2
            exit 1
        fi
        local base
        base="$(basename "$so_file")"
        local major="${base%.so.*}.so.0"
        cp -f "$so_file" "$out_dir/$base"
        ln -sfn "$base" "$out_dir/$major"
        ln -sfn "$major" "$out_dir/lib${name}.so"
        echo "==> Installed $out_dir/$major -> $base"
    done
}

build_native_lib "$FNA3D_DIR"
build_native_lib "$FAUDIO_DIR"

if [[ $# -ge 1 ]]; then
    copy_to_output "$1"
else
    echo "Native libraries built. Pass an output directory to copy them, e.g.:"
    echo "  $0 $ROOT/UI/WPR.UI.Desktop/bin/Debug/net8.0"
fi
