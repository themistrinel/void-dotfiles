#!/bin/sh
# ~/.dotfiles/install.sh
# Instala dependências, fontes e cria symlinks.
# Idempotente: pode ser executado múltiplas vezes sem danos.

set -e

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# Rastreamento de status
STATUS_DEPS="pendente"
STATUS_FONTS="pendente"
STATUS_LINKS=0
STATUS_LINKS_FAIL=0

# ── Helpers ──────────────────────────────────────────────────
info()  { printf '\033[0;34m[info]\033[0m  %s\n' "$*"; }
ok()    { printf '\033[0;32m[ ok ]\033[0m  %s\n' "$*"; }
warn()  { printf '\033[0;33m[warn]\033[0m  %s\n' "$*"; }
die()   { printf '\033[0;31m[erro]\033[0m  %s\n' "$*" >&2; exit 1; }

# Cria symlink com backup do alvo se for arquivo real (não link)
link() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"

    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        mkdir -p "$BACKUP_DIR"
        cp -r "$dst" "$BACKUP_DIR/"
        warn "backup: $dst → $BACKUP_DIR/"
    fi

    if ln -sf "$src" "$dst"; then
        ok "link: $dst → $src"
        STATUS_LINKS=$((STATUS_LINKS + 1))
    else
        warn "falha: $dst"
        STATUS_LINKS_FAIL=$((STATUS_LINKS_FAIL + 1))
    fi
}

# ── 1. Dependências via xbps ─────────────────────────────────
install_deps() {
    info "Instalando dependências..."
    # Verifica se está rodando como root ou com sudo disponível
    if [ "$(id -u)" -eq 0 ]; then
        SUDO=""
    elif command -v sudo >/dev/null 2>&1; then
        SUDO="sudo"
    else
        warn "sudo não encontrado — pule a instalação de pacotes ou execute como root."
        return
    fi

    $SUDO xbps-install -Sy \
        i3 \
        i3status-rust \
        dmenu \
        rofi \
        alacritty \
        foot \
        fish-shell \
        git \
        fastfetch \
        neovim \
        xorg-minimal \
        xinit \
        xrandr \
        picom \
        feh \
        pulseaudio \
        curl \
        wget \
        unzip \
        xsetroot \
        scrot \
        xclip \
        xdotool \
        xcursor-vanilla-dmz \
        bibata-cursor-theme \
        && STATUS_DEPS="ok" || { STATUS_DEPS="parcial"; warn "Alguns pacotes podem já estar instalados ou com nomes diferentes."; }

    # autotiling via pipx
    if ! command -v autotiling >/dev/null 2>&1; then
        info "Instalando autotiling via pipx..."
        pipx install autotiling || warn "autotiling: falha ao instalar via pipx."
    else
        ok "autotiling já instalado."
    fi
}

# ── 2. Fonte JetBrains Mono ───────────────────────────────────
install_fonts() {
    if fc-list 2>/dev/null | grep -qi "JetBrains Mono"; then
        ok "JetBrains Mono já instalada."
        STATUS_FONTS="ok"
    else
        info "Instalando JetBrains Mono..."
        if sh "$DOTFILES/scripts/install-fonts.sh"; then
            STATUS_FONTS="ok"
        else
            STATUS_FONTS="falhou"
        fi
    fi
}

# ── 3. Symlinks ───────────────────────────────────────────────
create_links() {
    info "Criando symlinks..."

    # Pastas necessárias
    mkdir -p "$HOME/Pictures/screenshots"

    # i3
    link "$DOTFILES/i3/config"               "$HOME/.config/i3/config"

    # i3status-rust
    link "$DOTFILES/i3status-rust/config.toml" "$HOME/.config/i3status-rust/config.toml"

    # alacritty
    link "$DOTFILES/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"

    # foot
    link "$DOTFILES/foot/foot.ini"           "$HOME/.config/foot/foot.ini"

    # urxvt (mantido como fallback)
    link "$DOTFILES/x11/Xresources"          "$HOME/.Xresources"

    link "$DOTFILES/rofi/config.rasi"        "$HOME/.config/rofi/config.rasi"

    # picom
    link "$DOTFILES/picom/picom.conf"        "$HOME/.config/picom/picom.conf"

    # fish
    link "$DOTFILES/fish/config.fish"        "$HOME/.config/fish/config.fish"
    link "$DOTFILES/fish/secrets.fish"       "$HOME/.config/fish/secrets.fish"
    link "$DOTFILES/fish/fish_variables"     "$HOME/.config/fish/fish_variables"
    for f in "$DOTFILES/fish/conf.d/"*.fish; do
        link "$f" "$HOME/.config/fish/conf.d/$(basename "$f")"
    done

    # git
    link "$DOTFILES/git/gitconfig"           "$HOME/.gitconfig"

    # ssh
    link "$DOTFILES/ssh/config"              "$HOME/.ssh/config"

    # thunar (sidebar bookmarks)
    link "$DOTFILES/thunar/bookmarks"        "$HOME/.config/gtk-3.0/bookmarks"

    # gtk
    link "$DOTFILES/gtk/settings.ini"        "$HOME/.config/gtk-3.0/settings.ini"
    link "$DOTFILES/gtk/gtkrc-2.0"           "$HOME/.gtkrc-2.0"

    # cursor (garante mãozinha clássica no Chrome/Firefox)
    mkdir -p "$HOME/.icons/default"
    if [ ! -f "$HOME/.icons/default/index.theme" ]; then
        printf '[Icon Theme]\nName=Default\nInherits=Bibata-Modern-Classic\n' \
            > "$HOME/.icons/default/index.theme"
        ok "cursor: ~/.icons/default → Bibata-Modern-Classic"
    fi

    # x11
    link "$DOTFILES/x11/xprofile"            "$HOME/.xprofile"
    link "$DOTFILES/x11/xinitrc"             "$HOME/.xinitrc"

    # fastfetch
    mkdir -p "$HOME/.config/fastfetch"
    link "$DOTFILES/fastfetch/config.jsonc"  "$HOME/.config/fastfetch/config.jsonc"

    # nvim
    link "$DOTFILES/nvim"                    "$HOME/.config/nvim"
}

# ── Main ─────────────────────────────────────────────────────
main() {
    info "Iniciando instalação dos dotfiles..."
    info "Dotfiles: $DOTFILES"

    case "${1:-}" in
        --links-only) create_links ;;
        --deps-only)  install_deps ;;
        --fonts-only) install_fonts ;;
        *)
            install_deps
            install_fonts
            create_links
            ;;
    esac

    # ── Sumário ───────────────────────────────────────────────
    echo ""
    printf '\033[0;34m════════════════ SUMÁRIO ════════════════\033[0m\n'

    case "$STATUS_DEPS" in
        ok)      printf ' Pacotes     \033[0;32m✓ instalados\033[0m\n' ;;
        parcial) printf ' Pacotes     \033[0;33m⚠ parcial (verifique manualmente)\033[0m\n' ;;
        pendente)printf ' Pacotes     \033[0;33m- pulado\033[0m\n' ;;
    esac

    case "$STATUS_FONTS" in
        ok)      printf ' Fontes      \033[0;32m✓ JetBrains Mono ok\033[0m\n' ;;
        falhou)  printf ' Fontes      \033[0;31m✗ falhou (instale manualmente)\033[0m\n' ;;
        pendente)printf ' Fontes      \033[0;33m- pulado\033[0m\n' ;;
    esac

    if [ "$STATUS_LINKS_FAIL" -eq 0 ]; then
        printf ' Symlinks    \033[0;32m✓ %d criados\033[0m\n' "$STATUS_LINKS"
    else
        printf ' Symlinks    \033[0;33m⚠ %d criados, %d falharam\033[0m\n' "$STATUS_LINKS" "$STATUS_LINKS_FAIL"
    fi

    [ -d "$BACKUP_DIR" ] && printf ' Backups     \033[0;34m→ %s\033[0m\n' "$BACKUP_DIR"

    printf '\033[0;34m════════════════════════════════════════\033[0m\n'
    info "Reinicie o i3 (Mod+Shift+r) ou execute 'startx' para aplicar."
}

main "$@"
