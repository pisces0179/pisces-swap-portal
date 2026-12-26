#!/usr/bin/env bash
set -euo pipefail
# Build signer WASM with the same pinned toolchain as the Dockerfile.
if ! command -v rustup >/dev/null 2>&1; then
  curl -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain 1.98.0
fi
export PATH="$HOME/.cargo/bin:$PATH"
rustup toolchain install 1.98.0 --profile minimal
rustup target add wasm32-unknown-unknown --toolchain 1.98.0
rustup default 1.98.0
curl -fsSL -o /tmp/wasm-bindgen.tar.gz https://github.com/wasm-bindgen/wasm-bindgen/releases/download/0.2.129/wasm-bindgen-0.2.129-x86_64-unknown-linux-musl.tar.gz
echo "82d12bb940e2d4e72e0d5605387fc1b8ca179044e012b620f0ce4e7440e8320e  /tmp/wasm-bindgen.tar.gz" | sha256sum -c -
tar -xzf /tmp/wasm-bindgen.tar.gz -C /tmp
export PATH="/tmp/wasm-bindgen-0.2.129-x86_64-unknown-linux-musl:$PATH"
bash scripts/build-signer.sh
ls -la web/signer
# Rebrand as Pisces Swap with attribution; remove IceRoot brand assets.
rm -rf web/brand web/brand-fonts.css
sed -i \
  -e '/brand-fonts.css/d' \
  -e '/brand\/iceroot-symbol/d' \
  -e 's#<img[^>]*brand/[^>]*>##g' \
  -e 's#<span class="brand-name">[^<]*</span>#<span class="brand-name">Pisces Swap</span>#' \
  -e 's/IceRoot Swap/Pisces Swap/g' \
  -e 's#https://swap.iceroot.com/#https://pisces-swap-portal.vercel.app/#g' \
  -e 's#</body>#<footer style="padding:16px;text-align:center;font-size:13px;opacity:.75">Pisces Swap is an unofficial community deployment for the IceRoot testnet, not affiliated with or endorsed by IceRoot. Built from <a href="https://github.com/iceroot-network/iceroot-swap">iceroot-network/iceroot-swap</a> (MIT License).</footer></body>#' \
  web/index.html
sed -i 's/IceRoot Swap/Pisces Swap/g' web/app.mjs web/styles.css || true
grep -n "Pisces Swap" web/index.html | head
