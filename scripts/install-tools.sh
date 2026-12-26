#!/usr/bin/env bash
set -euo pipefail

config_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tools_dir="$config_dir/tools"
version=v0.3.1

# Archive digests from the GitHub release. Binary digests from those verified archives.
case "$(uname -s):$(uname -m)" in
    Linux:x86_64)
        target=x86_64-unknown-linux-gnu
        archive_sha=e1da47b758769bff21b82a480fad640a3b893a90fc0dc321551486f8b50c7200
        binary_sha=d8824194cb660ada8edf596a6785278fe7c40aab61a43e8a2be9a19cc16f4923
        ;;
    Linux:aarch64|Linux:arm64)
        target=aarch64-unknown-linux-gnu
        archive_sha=a74a121a2dd3bc8d30c17c954b3a036e7467a53b21532e889601a26cc6dc39d9
        binary_sha=db89ac008aee6ec47f07395e47088f72d34bac20c86c1741781e2e7ce434f8ff
        ;;
    *)
        echo 'mmdr: supported platforms are Linux x86_64 and ARM64 (glibc).' >&2
        exit 1
        ;;
esac

verify_sha256() {
    local actual
    actual=$(sha256sum < "$1") || return 1
    [[ ${actual%% *} == "$2" ]]
}

command -v sha256sum >/dev/null || { echo 'mmdr: sha256sum is required.' >&2; exit 1; }
installed="$tools_dir/mmdr"
if [[ -f $installed && ! -L $installed ]] && verify_sha256 "$installed" "$binary_sha"; then
    chmod u+x -- "$installed"
    printf 'mmdr %s: already verified (%s)\n' "$version" "$installed"
    exit 0
fi

mkdir -p -- "$tools_dir"
tmp=$(mktemp -d -- "$tools_dir/.mmdr.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
asset="mmdr-$target.tar.gz"
url="https://github.com/1jehuang/mermaid-rs-renderer/releases/download/$version/$asset"

curl -q --fail --location --silent --show-error --proto '=https' --proto-redir '=https' \
    --max-time 60 --output "$tmp/$asset" "$url"
verify_sha256 "$tmp/$asset" "$archive_sha" || { echo 'mmdr: archive checksum mismatch.' >&2; exit 1; }
# Extract only the expected member, without trusting archive paths or modes.
tar -xOzf "$tmp/$asset" ./mmdr > "$tmp/mmdr"
verify_sha256 "$tmp/mmdr" "$binary_sha" || { echo 'mmdr: binary checksum mismatch.' >&2; exit 1; }
chmod 0755 -- "$tmp/mmdr"
mv -fT -- "$tmp/mmdr" "$installed"
printf 'mmdr %s: installed and verified (%s)\n' "$version" "$installed"
