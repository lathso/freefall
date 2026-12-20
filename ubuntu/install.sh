#!/bin/sh
# Freefall on an older Ubuntu/Debian laptop (x86_64), in one command.
#
#   sh ubuntu/install.sh
#
# What it does:
#   1. apt-installs a few small packages (asks for sudo once)
#   2. downloads the official Linux release and checks its SHA-256 (fails closed)
#   3. unpacks it, so no FUSE is needed
#   4. installs freefall-lite and freefall-voice into ~/.local/bin
#   5. creates a private key file at ~/.config/freefall/env (empty, you fill it)
#
# Nothing else is installed system-wide. To remove: rm -rf ~/.local/share/freefall
# ~/.local/bin/freefall-lite ~/.local/bin/freefall-voice
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
RELEASE_URL="https://github.com/walidboulanouar/freefall/releases/latest/download"
APPIMAGE="Freefall-linux-x86_64.AppImage"
PREFIX="${FREEFALL_PREFIX:-$HOME/.local/share/freefall}"
BIN="${FREEFALL_BIN:-$HOME/.local/bin}"
CONF="$HOME/.config/freefall"

step() { printf '\n==> %s\n' "$1"; }
fail() { printf '\nerror: %s\n' "$1" >&2; exit 1; }

[ "$(uname -s)" = Linux ] || fail "this installer is for Linux."
[ "$(uname -m)" = x86_64 ] || fail "the Freefall Linux build is x86_64 only (this machine is $(uname -m))."
[ "$(id -u)" -ne 0 ] || fail "run this as your normal user, not as root (it asks for sudo itself)."
command -v apt-get >/dev/null 2>&1 || fail "apt-get not found: this installer is for Ubuntu or Debian."
command -v sudo >/dev/null 2>&1 || fail "sudo not found."

step "System packages (sudo)"
sudo apt-get update -qq
# espeak-ng: small offline voice for spoken replies.
sudo apt-get install -y curl ca-certificates alsa-utils python3 espeak-ng
# PipeWire's library is needed by the client. Ubuntu 24.04 renamed the package (t64).
sudo apt-get install -y libpipewire-0.3-0t64 2>/dev/null \
  || sudo apt-get install -y libpipewire-0.3-0 \
  || fail "could not install PipeWire's library (libpipewire-0.3)."

step "Downloading Freefall (official release)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fL --progress-bar -o "$TMP/$APPIMAGE" "$RELEASE_URL/$APPIMAGE" \
  || fail "download failed. Check your internet, or the releases page: https://github.com/walidboulanouar/freefall/releases"
curl -fsSL -o "$TMP/SHA256SUMS" "$RELEASE_URL/SHA256SUMS" \
  || fail "could not download SHA256SUMS; refusing to install a binary that cannot be checked."
(cd "$TMP" && grep " \*\?$APPIMAGE\$" SHA256SUMS | sha256sum -c -) \
  || fail "checksum check failed; nothing was installed."

step "Unpacking to $PREFIX/app"
rm -rf "$PREFIX/app"
mkdir -p "$PREFIX/app"
chmod +x "$TMP/$APPIMAGE"
(cd "$PREFIX/app" && "$TMP/$APPIMAGE" --appimage-extract >/dev/null)
[ -x "$PREFIX/app/squashfs-root/AppRun" ] || fail "unpacking failed: AppRun not found."

step "Installing commands into $BIN"
mkdir -p "$BIN" "$CONF"
install -m 755 "$HERE/freefall-lite" "$BIN/freefall-lite"
install -m 755 "$HERE/freefall-voice" "$BIN/freefall-voice"
if [ ! -e "$CONF/env" ]; then
  install -m 600 "$HERE/env.example" "$CONF/env"
  echo "    created $CONF/env (private; add your keys there)"
fi

step "Check"
if "$PREFIX/app/squashfs-root/AppRun" client --help >/dev/null 2>&1; then
  echo "    client starts: ok"
else
  echo "    warning: the client did not start; run '$PREFIX/app/squashfs-root/AppRun client --help' to see why"
fi

step "Done"
echo "    1. nano $CONF/env        add GEMINI_API_KEY (planner) and GROQ_API_KEY or OPENAI_API_KEY (voice)"
echo "    2. freefall-lite --mode guide --text \"hello\"      first run: read where your screen goes, press Enter to accept"
echo "    3. freefall-voice                  push-to-talk: Enter to start, Enter to stop"
echo "    4. freefall-voice --hands-free     always listening: say \"Freefall, how do I open settings?\""
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo "    note: $BIN is not on your PATH yet. Run: export PATH=\"$BIN:\\$PATH\" (or log out and in)" ;;
esac
