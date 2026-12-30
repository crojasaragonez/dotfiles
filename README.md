# dotfiles

## Instalación

```bash
git clone git@github.com:crojasaragonez/dotfiles.git
cd dotfiles
./install.sh
```

El script crea enlaces simbólicos desde `$HOME` hacia este repositorio, así que
no hay que mover ni borrar la carpeta después de instalar. Los archivos que ya
existan se mueven a `~/.dotfiles-backup/<fecha>/`. Se puede ejecutar varias veces.

## Dictado por voz

En KDE Plasma 6, el script también instala
[kde-tinyasr](https://github.com/crojasaragonez/kde-tinyasr): `Meta+Z` para
dictar en cualquier aplicación. Lo clona junto a esta carpeta, descarga unos
100 MB y KDE pide permiso para controlar el teclado.

En openSUSE instala con `sudo zypper` las dependencias que falten
(`pipewire-tools`, `curl`, `libnotify-tools` y `python3` si tampoco está
[uv](https://docs.astral.sh/uv/)). En otras distribuciones avisa cuáles faltan.

El idioma es español; para otro, `TINYASR_LANG=en ./install.sh` (`en`, `it` o `pt`).
Si ya está instalado no se toca: para actualizarlo, ejecuta `git pull` y
`./install.sh es` en la carpeta de kde-tinyasr.

## Configuración propia de cada máquina

Estos archivos son opcionales y no se versionan:

- `~/.alias.local`: alias personales.
- `~/.gitconfig.local`: configuración de Git, por ejemplo las credenciales de `gh`.

`git config --global` escribe en el repositorio a través del enlace. Para un
cambio local usa `git config --file ~/.gitconfig.local`.
