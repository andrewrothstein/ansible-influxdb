#!/usr/bin/env sh
set -e
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
APP=influxdb
MIRROR=https://dl.influxdata.com/${APP}/releases

# this script covers the 1.8.x archive naming and layout
# (influxdb-<ver>_<os>_<arch>.<ext> unpacking to influxdb-<ver>-1/)
dl() {
    ver=$1
    os=$2
    arch=$3
    archive_type=${4:-tar.gz}
    platform="${os}_${arch}"
    file="${APP}-${ver}_${platform}.${archive_type}"
    url="${MIRROR}/${file}"
    lfile="${DIR}/${file}"

    curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    rm -f "$lfile"
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "bad or missing checksum for ${url}: '${sum}'" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1
    printf "  '%s':\n" "$ver"
    dl "$ver" linux amd64
    dl "$ver" linux arm64
    dl "$ver" linux i386
    dl "$ver" linux armhf
    dl "$ver" windows amd64 zip
}

for v in "${@:-1.8.10}"; do
    dl_ver "$v"
done
