#!/usr/bin/env sh
# Blood.ide Linux/macOS Installer
# Builds blood-ide and installs a smart `blood` launcher into ~/.local/bin/blood:
#   - `blood` (no args) or `blood --cli` / `blood ide` -> launches Blood.ide
#   - `blood <subcommand>` (test, build, check, etc.)  -> forwards to the Blood compiler
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
INSTALL_BIN="${HOME}/.local/bin"
IDE_BIN="${INSTALL_BIN}/blood-ide"

REAL_BLOOD=""
if [ -x "${HOME}/.blood/bin/blood" ]; then
    REAL_BLOOD="${HOME}/.blood/bin/blood"
elif command -v blood >/dev/null 2>&1; then
    CANDIDATE=$(command -v blood)
    if [ "$CANDIDATE" != "${INSTALL_BIN}/blood" ]; then
        REAL_BLOOD="$CANDIDATE"
    fi
fi

if [ -z "$REAL_BLOOD" ]; then
    echo "Error: Blood compiler not found. Install Blood first from https://blood-lang.org" >&2
    exit 1
fi

mkdir -p "$INSTALL_BIN"
echo "Building Blood.ide with $REAL_BLOOD ..."
(
    cd "$REPO_DIR"
    "$REAL_BLOOD" build -o "$IDE_BIN"
)

WRAPPER="${INSTALL_BIN}/blood"
cat > "$WRAPPER" <<EOF
#!/usr/bin/env sh
if [ "\$#" -eq 0 ]; then
    exec "$IDE_BIN"
fi
case "\$1" in
    --cli|-c)
        exec "$IDE_BIN" "\$@"
        ;;
    ide)
        shift
        exec "$IDE_BIN" "\$@"
        ;;
    *)
        exec "$REAL_BLOOD" "\$@"
        ;;
esac
EOF
chmod +x "$WRAPPER"

echo ""
echo "Blood.ide installed to $IDE_BIN"
echo "Smart launcher installed to $WRAPPER"
echo "  - blood             -> launches Blood.ide (TUI)"
echo "  - blood --cli       -> launches Blood.ide (CLI)"
echo "  - blood test/build  -> forwards to $REAL_BLOOD"
echo ""
echo "Make sure ~/.local/bin comes BEFORE ~/.blood/bin in your PATH:"
echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
