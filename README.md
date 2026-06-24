# dotfiles

Ambiente de desenvolvimento minimalista para Void Linux com i3wm.

**Foco:** produtividade, baixo consumo de recursos, sem distrações.

---

## Stack

| Componente | Pacote |
|---|---|
| Window Manager | i3 |
| Terminal | alacritty |
| Shell | fish-shell |
| Launcher | rofi |
| Status bar | i3status-rust |
| Compositor | picom (vsync, sem efeitos) |
| Fonte | JetBrains Mono |

---

## Pré-requisitos

- Void Linux (x86_64 ou musl)
- Acesso ao `xbps-install` (sudo ou root)
- Conexão com internet (para fonte JetBrains Mono, se necessário)

---

## Instalação

```sh
git clone https://github.com/SEU_USUARIO/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
chmod +x install.sh scripts/install-fonts.sh
./install.sh
```

O script:
1. Instala dependências via `xbps-install`
2. Instala JetBrains Mono (`~/.local/share/fonts/`) se ausente
3. Cria backup de arquivos existentes em `~/.dotfiles-backup/`
4. Cria todos os symlinks

### Opções

```sh
./install.sh --links-only   # só symlinks (sem instalar pacotes)
./install.sh --deps-only    # só pacotes
./install.sh --fonts-only   # só fonte
```

---

## Estrutura

```
~/.dotfiles/
├── install.sh              # script de instalação idempotente
├── README.md
├── i3/
│   └── config              # → ~/.config/i3/config
├── i3status-rust/
│   └── config.toml         # → ~/.config/i3status-rust/config.toml
├── alacritty/
│   └── alacritty.toml      # → ~/.config/alacritty/alacritty.toml
├── rofi/
│   └── config.rasi         # → ~/.config/rofi/config.rasi
├── picom/
│   └── picom.conf          # → ~/.config/picom/picom.conf
├── fish/
│   └── config.fish         # → ~/.config/fish/config.fish
├── git/
│   └── gitconfig           # → ~/.gitconfig
├── x11/
│   ├── Xresources          # → ~/.Xresources  (fallback urxvt)
│   ├── xprofile            # → ~/.xprofile
│   └── xinitrc             # → ~/.xinitrc
└── scripts/
    └── install-fonts.sh    # instalador da JetBrains Mono
```

---

## Symlinks

Cada arquivo em `~/.dotfiles` é vinculado via `ln -sf`. Qualquer edição dentro de `~/.dotfiles` reflete imediatamente no ambiente.

Exemplo:
```sh
~/.config/i3/config              → ~/.dotfiles/i3/config
~/.config/i3status-rust/config.toml → ~/.dotfiles/i3status-rust/config.toml
~/.Xresources                    → ~/.dotfiles/x11/Xresources
```

---

## Atalhos i3

| Atalho | Ação |
|---|---|
| `Mod+Return` | Abrir terminal (foot) |
| `Mod+d` | Launcher (Rofi) |
| `Mod+q` | Fechar janela |
| `Mod+Shift+c` | Recarregar config |
| `Mod+Shift+r` | Reiniciar i3 |
| `Mod+Shift+e` | Sair do i3 |
| `Mod+1..4` | Workspaces nomeados |
| `Mod+f` | Fullscreen |
| `Mod+r` | Modo resize |
| `Mod+h/j/k/l` | Navegar janelas |

---

## Personalização

### Identidade Git

```sh
git config --global user.name "Seu Nome"
git config --global user.email "seu@email.com"
```

### Monitor

Configurado para `HDMI-A-0` em `1920x1080@100Hz`.
Para mudar, edite `i3/config` e `x11/xprofile`:

```sh
xrandr --output SEU_OUTPUT --mode RESOLUÇÃO --rate TAXA
```

Liste outputs com `xrandr --query`.

---

## Wallpaper

As imagens ficam em `~/.dotfiles/wallpaper/`.

```sh
# Aleatório (sorteia da pasta)
~/.dotfiles/scripts/wallpaper.sh --random

# Fixo (passa o caminho)
~/.dotfiles/scripts/wallpaper.sh /caminho/para/imagem.jpg

# Fixo via default (sem argumento usa ~/.dotfiles/wallpaper/default)
ln -sf /caminho/para/imagem.jpg ~/.dotfiles/wallpaper/default
~/.dotfiles/scripts/wallpaper.sh
```

Sem argumento: usa `default` se existir, senão sorteia aleatório.

---

## Manutenção

Adicionar novo dotfile:
```sh
# 1. Mover para ~/.dotfiles
mv ~/.config/PROG/config ~/.dotfiles/PROG/config

# 2. Adicionar em install.sh → create_links()
link "$DOTFILES/PROG/config" "$HOME/.config/PROG/config"

# 3. Reaplicar
./install.sh --links-only
```
