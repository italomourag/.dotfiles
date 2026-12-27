# Estrutura

```text
~/.dotfiles/
├── .gitignore
├── README.md
├── RESTAURAR.md
├── ESTRUTURA.md
├── openbox.png
├── plasma.png
├── home/
└── root/
```

---

## `home/`

### Raiz

| Caminho | Conteúdo |
| :--- | :--- |
| `.zshrc`, `.p10k.zsh`, `.oh-my-zsh/custom/` | Zsh e Powerlevel10k |
| `.bashrc`, `.bash_profile`, `.profile` | Bash e variáveis de sessão |
| `.vimrc`, `.gitconfig` | Vim e Git |
| `.xinitrc`, `.xprofile`, `.Xresources`, `.Xmodmap`, `.dmrc`, `.fehbg` | Sessão X11, teclado e wallpaper |
| `.gtkrc-2.0`, `.gtkrc-2.0.mine`, `.icons/default/index.theme` | GTK 2 e cursor |
| `.themes/` | Temas Openbox (`Materia Dark`, `Materia Light`, `Numix-Clone`, `Vermello`, `White`) |
| `.fonts/` | `MaterialIcons.ttf`, `ConkySymbols.ttf` e `MesloLGS NF` |
| `.startpage/` | Página inicial do navegador |
| `Imagens/.wallpaper_*.jpg` | Wallpapers claro/escuro |
| `.mozilla/firefox/*/chrome/` | `userChrome.css` e `userContent.css` |

### `.config/`

| Caminho | Conteúdo |
| :--- | :--- |
| `openbox/` | `rc.xml`, `menu.xml`, `autostart`, `environment` e `scripts/` (`toggle_theme.sh`, `connectivity.sh`, `set_bright.sh`, `set_volume.sh`, `music_notify.sh`, `power_notify.sh`, `splash_*.sh`, `wallpaper_transition.py`) |
| `jgmenu/`, `obmenu-generator/` | Menu do botão direito (claro/escuro) e gerador |
| `rofi/` | `drun`, `powermenu` e `connectivity` (claro/escuro) |
| `picom/`, `dunst/`, `conky/` | Compositor, notificações e Conky (scripts de bateria e Bluetooth) |
| `xfce4/`, `tint2/`, `volumeicon/` | XFCE Panel (`docklike`, `genmon/playerctl.sh`), Xfconf e tint2 |
| `kdeglobals`, `kwin*`, `kglobalshortcutsrc`, `plasma*`, `dolphinrc`, `katerc`, `konsolerc` | KDE Plasma e apps Qt/KDE |
| `Kvantum/`, `qt6ct/`, `gtk-2.0/`, `gtk-3.0/`, `gtk-4.0/`, `gtkrc*`, `xsettingsd/`, `nwg-look/`, `fontconfig/`, `Trolltech.conf` | Temas GTK/Qt e fontes |
| `kitty/`, `terminator/`, `fastfetch/`, `mpv/`, `nitrogen/`, `betterlockscreen/` | Terminais, fastfetch, mpv, nitrogen e bloqueio de tela |
| `systemd/user/` | `powernotify.timer`, `pipewire-pulse`, `kbuildsycoca`, `stremio-server` |
| `xdg-desktop-portal/`, `autostart/`, `mimeapps.list`, `chrome-flags.conf`, `uad/`, `winegui/`, `whoozle.github.io/` | Portais, autostart, associações MIME e utilitários |

### `.local/`

| Caminho | Conteúdo |
| :--- | :--- |
| `.local/bin/` | `ffmpeg-stremio`, `restore-ob-theme.sh`, `spectacle`, `webi` |
| `.local/share/applications/` | Atalhos `.desktop` e wrappers (`firefoxnobar.sh`, `inkscape.sh`, `koreader.sh`, `qbittorrent.sh`, `telegram.sh`) |
| `.local/share/nwg-look/gsettings` | Configuração do `nwg-look` |
| `.local/share/vlc/skins2/Materia.vlt` | Skin Materia do VLC |

---

## `root/`

### `root/etc/`

| Caminho | Conteúdo |
| :--- | :--- |
| `sddm.conf`, `plymouth/plymouthd.conf` | SDDM e Plymouth |
| `X11/xorg.conf.d/` | `00-keyboard.conf`, `20-modesetting.conf`, `30-touchpad.conf` |
| `modprobe.d/psmouse.conf`, `modules-load.d/kvm.conf` | TrackPoint/touchpad e KVM |
| `sysctl.d/` | `20-quiet-printk.conf`, `99-swappiness.conf`, `disable_watchdog.conf` |
| `tlp.conf`, `UPower/UPower.conf`, `systemd/sleep.conf` | TLP, UPower e suspensão |
| `systemd/system/kbuildsycoca-root.service` | Cache de menus KDE |
| `pacman.conf`, `pacman.d/hooks/kscreen-wrapper.hook`, `kscreen-wrapper.sh` | Repositórios e hook do KScreen |
| `polkit-1/rules.d/50-nmcli.rules`, `bluetooth/main.conf` | Polkit (`nmcli`) e Bluetooth |
| `environment`, `locale.conf`, `locale.gen`, `vconsole.conf` | Ambiente, locale e teclado do console |
| `fstab`, `default/grub`, `mkinitcpio.conf`, `mkinitcpio.d/*` | Apenas referência |

### `root/usr/`

| Caminho | Conteúdo |
| :--- | :--- |
| `bin/power-mode.sh` | Perfis de energia |
| `lib/openbox/openbox-autostart` | Autostart do Openbox |
| `share/sddm/themes/` e `share/sddm/scripts/Xsetup` | Temas do SDDM e `Xsetup` |
| `share/plymouth/themes/arch-mac-style/` | Tema Plymouth |
| `share/themes/Materia-compact/` | Tema Materia-compact |
| `share/icons/Numix/` e `Numix-Light/` | Ícones customizados |
| `share/X11/xkb/symbols/br`, `share/X11/xorg.conf.d/40-libinput.conf` | Layout `br` e libinput |
