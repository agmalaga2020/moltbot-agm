#!/bin/sh
#
# setup-readonly.sh — Configures this repository clone as read-only.
#
# Protections applied:
#   1. Disables the push URL for "origin" (git push will fail immediately)
#   2. Installs a pre-push hook as a safety net (blocks pushes with a message)
#
# You can still:
#   - git fetch / git pull (to receive upstream updates)
#   - git log, git diff, git status (to inspect changes)
#
# Usage:
#   chmod +x scripts/setup-readonly.sh
#   ./scripts/setup-readonly.sh
#
# To undo:
#   ./scripts/setup-readonly.sh --undo

set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

# ─── Undo mode ──────────────────────────────────────────────────────────────

if [ "$1" = "--undo" ]; then
    echo ""
    echo "🔓 Deshaciendo protecciones de solo lectura..."
    echo ""

    # Restore the push URL
    FETCH_URL=$(git remote get-url origin)
    git remote set-url --push origin "$FETCH_URL"
    echo "   ✅ Push URL restaurada: $FETCH_URL"

    # Remove the pre-push hook if it's ours
    if [ -f .git/hooks/pre-push ] && grep -q "PUSH BLOQUEADO" .git/hooks/pre-push 2>/dev/null; then
        rm .git/hooks/pre-push
        echo "   ✅ Hook pre-push eliminado"
    fi

    echo ""
    echo "   El repositorio ya permite push de nuevo."
    echo ""
    exit 0
fi

# ─── Setup mode ─────────────────────────────────────────────────────────────

echo ""
echo "🔒 Configurando repositorio como solo lectura (read-only)..."
echo ""

# 1. Disable push URL for origin
git remote set-url --push origin PUSH_DISABLED
echo "   ✅ Push URL deshabilitada para 'origin'"
echo "      (git push origin fallará inmediatamente)"

# 2. Install pre-push hook
cp git-hooks/pre-push .git/hooks/pre-push
chmod +x .git/hooks/pre-push
echo "   ✅ Hook pre-push instalado como protección extra"

echo ""
echo "   El repositorio está ahora en modo solo lectura."
echo "   Puedes seguir usando: git fetch, git pull, git log, git diff"
echo ""
echo "   Para deshacer: ./scripts/setup-readonly.sh --undo"
echo ""
