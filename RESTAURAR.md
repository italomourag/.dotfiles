# Restauração

## 1. Preparar `/etc/pacman.conf`

1. Habilitar `[multilib]`.
2. Adicionar o repositório do **XLibre** (referência em `root/etc/pacman.conf`).
3. Sincronizar:

```bash
sudo pacman -Syu
```

---

## 2. Clonar o repositório

```bash
sudo pacman -S --needed git
git clone git@github.com:italomourag/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

---

## 3. Instalar pacotes

Executar o comando único da seção **Instalação** no [`README.md`](README.md) (instala `yay`, 218 pacotes do `pacman` e 35 do AUR).

Depois, reinstalar Oh My Zsh, Powerlevel10k e plugins do Zsh.

---

## 4. Restaurar `home/`

```bash
rsync -av --exclude='.mozilla' ~/.dotfiles/home/ ~/
```

### Firefox (`userChrome.css` e `userContent.css`)

Abrir o Firefox uma vez para criar o perfil e copiar apenas `chrome/`:

```bash
PERFIL_FF=$(find ~/.mozilla/firefox -maxdepth 1 -type d -name '*.default-release*' | head -n 1)
mkdir -p "$PERFIL_FF/chrome"
cp ~/.dotfiles/home/.mozilla/firefox/*/chrome/user*.css "$PERFIL_FF/chrome/"
```

Em `about:config`, definir `toolkit.legacyUserProfileCustomizations.stylesheets = true`.

### Fontes, permissões e shell

```bash
fc-cache -fv

chmod +x ~/.config/openbox/autostart          ~/.config/openbox/scripts/*.sh          ~/.config/openbox/scripts/*.py          ~/.config/conky/*.sh          ~/.config/rofi/drun/*.sh          ~/.config/rofi/powermenu/*.sh          ~/.config/waybar/scripts/*.sh          ~/.config/waybar/scripts/*.py          ~/.config/waybar/scripts/playerctl/*.sh          ~/.config/xfce4/genmon/*.sh          ~/.config/betterlockscreen/*.sh          ~/.local/bin/*

chsh -s /usr/bin/zsh
```

---

## 5. Restaurar `root/`

> [!WARNING]
> Não copiar por cima `fstab`, `default/grub`, `mkinitcpio.conf` nem `mkinitcpio.d/*`.

```bash
sudo rsync -av   --exclude='fstab'   --exclude='default/grub'   --exclude='mkinitcpio.conf'   --exclude='mkinitcpio.d/'   --exclude='*copia*'   ~/.dotfiles/root/etc/ /etc/

sudo rsync -av   --exclude='*copia*'   ~/.dotfiles/root/usr/ /usr/

sudo chmod +x /usr/bin/power-mode.sh               /usr/lib/openbox/openbox-autostart               /usr/share/sddm/scripts/Xsetup               /etc/kscreen-wrapper.sh
```

Comparar os arquivos de referência manualmente:

```bash
diff -u /etc/default/grub ~/.dotfiles/root/etc/default/grub
diff -u /etc/mkinitcpio.conf ~/.dotfiles/root/etc/mkinitcpio.conf
diff -u /etc/fstab ~/.dotfiles/root/etc/fstab
```

Regenerar boot, locale e Plymouth:

```bash
sudo locale-gen
sudo plymouth-set-default-theme -R arch-mac-style
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

---

## 6. Serviços (`systemd`)

```bash
sudo systemctl enable sddm.service
sudo systemctl enable NetworkManager.service
sudo systemctl enable bluetooth.service
sudo systemctl enable tlp.service
sudo systemctl enable libvirtd.service
sudo systemctl enable kbuildsycoca-root.service

systemctl --user daemon-reload
systemctl --user enable --now pipewire-pulse.socket
systemctl --user enable --now powernotify.timer
systemctl --user enable kbuildsycoca.service
systemctl --user enable stremio-server.service
```

---

## 7. Checklist pré-push

1. Excluir o repositório antigo no GitHub (e trocar senhas salvas no Firefox caso já tenha sido público).
2. Revisar `root/etc/environment` e `home/.gitconfig`.
3. Colocar `openbox.png` e `plasma.png` na raiz de `~/.dotfiles`.
4. Criar e enviar para o repositório privado:
   ```bash
   cd ~/.dotfiles
   git init -b main
   git status
   git add .
   git commit -m "Backup inicial dos dotfiles"
   gh repo create italomourag/dotfiles --private --source=. --remote=origin --push
   ```
