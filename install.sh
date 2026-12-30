#!/bin/sh
# Enlaza los archivos de este repositorio en $HOME.
# Se puede ejecutar varias veces: lo que ya está enlazado no se toca, y todo
# archivo existente se mueve a ~/.dotfiles-backup/ antes de reemplazarlo.
set -eu

DOTFILES=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)-$$"

# link <ruta en el repo> <ruta relativa a $HOME>
link() {
  src="$DOTFILES/$1"
  dest="$HOME/$2"

  if [ ! -f "$src" ]; then
    echo "error: no existe $src" >&2
    exit 1
  fi

  # ssh rechaza archivos de configuración que otros puedan modificar
  chmod go-w "$src"

  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok        ~/$2"
    return
  fi

  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mkdir -p "$(dirname "$BACKUP_DIR/$2")"
    chmod 700 "$HOME/.dotfiles-backup"
    mv "$dest" "$BACKUP_DIR/$2"
    echo "respaldo  ~/$2 -> $BACKUP_DIR/$2"
  fi

  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "enlazado  ~/$2"
}

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

link .alias .alias
link git/.gitconfig .gitconfig
link tmux/.tmux.conf .tmux.conf
link vim/.vimrc .vimrc
link vim/colors/monokai.vim .vim/colors/monokai.vim
link moc/config .moc/config
link ssh/config .ssh/config
link ssh/aws-ssm-ec2-proxy-command.sh .ssh/aws-ssm-ec2-proxy-command.sh
link sublime_text_3/Packages/User/Preferences.sublime-settings \
  .config/sublime-text-3/Packages/User/Preferences.sublime-settings

# Dictado por voz con Meta+Z: https://github.com/crojasaragonez/kde-tinyasr
# Va de último porque descarga unos 100 MB y KDE pide un permiso.
# Se clona junto a este repositorio, solo si todavía no está instalado.
TINYASR_REPO=https://github.com/crojasaragonez/kde-tinyasr.git
TINYASR_DIR="$(dirname "$DOTFILES")/kde-tinyasr"
TINYASR_DATA="${XDG_DATA_HOME:-$HOME/.local/share}"

if [ -f "$TINYASR_DATA/kde-tinyasr/.ready" ] &&
  [ -f "$TINYASR_DATA/applications/io.github.crojasaragonez.tinyasr.desktop" ]; then
  echo "ok        kde-tinyasr"
elif ! command -v kbuildsycoca6 >/dev/null; then
  echo "omitido   kde-tinyasr (requiere KDE Plasma 6)"
else
  # Solo los paquetes que falten, para no pedir sudo sin necesidad
  packages=
  command -v pw-record >/dev/null || packages="$packages pipewire-tools"
  command -v curl >/dev/null || packages="$packages curl"
  command -v notify-send >/dev/null || packages="$packages libnotify-tools"
  command -v uv >/dev/null || command -v python3 >/dev/null || packages="$packages python3"

  if [ -n "$packages" ]; then
    if ! command -v zypper >/dev/null; then
      echo "error: instala con el gestor de tu distribución (nombres de openSUSE):$packages" >&2
      exit 1
    fi
    echo "paquetes $packages"
    # shellcheck disable=SC2086 # cada palabra es un paquete
    sudo zypper --non-interactive install $packages
  fi

  [ -d "$TINYASR_DIR" ] || git clone "$TINYASR_REPO" "$TINYASR_DIR"
  if ! "$TINYASR_DIR/install.sh" "${TINYASR_LANG:-es}"; then
    echo "error: los enlaces quedaron listos, pero falló kde-tinyasr (ver arriba)" >&2
    exit 1
  fi
fi
