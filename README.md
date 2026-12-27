<a id="topo"></a>

<div align="center">

<p>
  <img src="assets/dotfiles-logo.png" alt="dotfiles" width="160">
</p>

<p>
  <img src="https://img.shields.io/badge/Arch_Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white" alt="Arch Linux">
  <img src="https://img.shields.io/badge/ThinkPad_T450s-E2231A?style=flat-square&logo=lenovo&logoColor=white" alt="ThinkPad T450s">
  <img src="https://img.shields.io/badge/XLibre-6E40C9?style=flat-square" alt="XLibre">
  <img src="https://img.shields.io/badge/Wayland-D97706?style=flat-square&logo=wayland&logoColor=white" alt="Wayland">
  <img src="https://img.shields.io/badge/Openbox-24292F?style=flat-square" alt="Openbox">
  <img src="https://img.shields.io/badge/KDE_Plasma-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma">
</p>

<p>
  <a href="#ambiente">Ambiente</a> &middot;
  <a href="#capturas">Capturas</a> &middot;
  <a href="#estrutura">Estrutura</a> &middot;
  <a href="#programas">Programas</a> &middot;
  <a href="#instalação">Instalação</a> &middot;
  <a href="#cuidados">Cuidados</a>
</p>

</div>

---

## Ambiente

| Componente | Configuração |
| :--- | :--- |
| **Hardware** | Lenovo ThinkPad T450s |
| **Kernels** | `linux-zen` e `linux-lts` |
| **Servidores gráficos** | XLibre (X11) e Wayland |
| **Ambientes** | Openbox com `picom` e KDE Plasma |
| **Painel e notificações** | `XFCE Panel`, `dunst` e `Conky` |
| **Menus e lançadores** | `jgmenu` + `obmenu-generator` e `Rofi` (apps, energia e conectividade) |
| **Login e boot** | `SDDM` e `Plymouth` (`arch-mac-style`) |
| **Aparência** | Materia + Kvantum, ícones Numix/Papirus e fontes MesloLGS, MaterialIcons e ConkySymbols |
| **Terminal e shell** | `kitty` e `zsh` com Powerlevel10k |

### Scripts do Openbox

Em `~/.config/openbox/scripts/`:

- `toggle_theme.sh` — alternância entre tema claro e escuro (GTK, Qt/Kvantum, Openbox, `jgmenu`, `dunst`, `Conky`, `Rofi` e wallpaper)
- `connectivity.sh` — menu de Wi-Fi e Bluetooth no Rofi (temas em `~/.config/rofi/connectivity/`)
- `set_bright.sh` e `set_volume.sh` — controle de brilho e volume com notificação
- `music_notify.sh` e `power_notify.sh` — notificações de mídia e bateria/energia
- `splash_dark.sh`, `splash_light.sh` e `wallpaper_transition.py` — splash inicial e transição de papel de parede

---

## Capturas

<table>
  <thead>
    <tr>
      <th align="center" width="50%">Openbox</th>
      <th align="center" width="50%">KDE Plasma</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center"><img src="openbox.png" alt="Openbox" width="420"></td>
      <td align="center"><img src="plasma.png" alt="KDE Plasma" width="420"></td>
    </tr>
  </tbody>
</table>

---

## Estrutura

| Caminho | Conteúdo |
| :--- | :--- |
| `home/` | Configurações de usuário (`.zshrc`, `.config/`, `.themes/`, `.fonts/`, `.local/`, `.startpage/`, `userChrome.css`) |
| `root/` | Configurações de sistema em `/etc/` e `/usr/` |
| [`ESTRUTURA.md`](ESTRUTURA.md) | Árvore de arquivos |
| [`RESTAURAR.md`](RESTAURAR.md) | Passos de reinstalação |

---

## Programas

<div align="center">

<img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"> **pacman:** 218 pacotes &nbsp;&nbsp;&middot;&nbsp;&nbsp; <img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"> **AUR / externos:** 36 pacotes &nbsp;&nbsp;&middot;&nbsp;&nbsp; **Total:** 254 pacotes

</div>

<br>

[Base, kernel e boot](#base-kernel-e-boot) `(18)` &middot; [Vídeo e hardware](#vídeo-e-hardware) `(11)` &middot; [Energia e diagnóstico](#energia-e-diagnóstico) `(12)` &middot; [Pacotes e manutenção](#pacotes-e-manutenção) `(9)` &middot; [Rede e Bluetooth](#rede-e-bluetooth) `(11)` &middot; [Áudio](#áudio) `(12)` &middot; [X11, XLibre e login](#x11-xlibre-e-login) `(16)` &middot; [Openbox](#openbox) `(25)` &middot; [XFCE e KDE Plasma](#xfce-e-kde-plasma) `(14)` &middot; [Wayland](#wayland) `(3)` &middot; [Aparência](#aparência) `(11)` &middot; [Fontes](#fontes) `(19)` &middot; [Arquivos e compactação](#arquivos-e-compactação) `(15)` &middot; [Internet e comunicação](#internet-e-comunicação) `(10)` &middot; [Escritório e leitura](#escritório-e-leitura) `(13)` &middot; [Multimídia e imagem](#multimídia-e-imagem) `(21)` &middot; [Desenvolvimento e terminal](#desenvolvimento-e-terminal) `(16)` &middot; [Jogos, Windows e Android](#jogos-windows-e-android) `(8)` &middot; [Virtualização](#virtualização) `(10)`

---

### Base, kernel e boot

<sub>18 pacotes (14 pacman &middot; 4 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>aic94xx-firmware</code></td><td>Firmware de controladoras Adaptec SAS</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>base</code></td><td>Conjunto mínimo do Arch Linux</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>base-devel</code></td><td>Ferramentas para compilar pacotes</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>grub</code></td><td>Gerenciador de boot</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>intel-ucode</code></td><td>Microcódigo para processadores Intel</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>linux-firmware-intel</code></td><td>Firmware de dispositivos Intel</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>linux-firmware-other</code></td><td>Firmware de dispositivos diversos</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>linux-firmware-qlogic</code></td><td>Firmware de dispositivos QLogic</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>linux-lts</code></td><td>Kernel de suporte prolongado</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>linux-lts-headers</code></td><td>Cabeçalhos do kernel LTS</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>linux-zen</code></td><td>Kernel Zen, voltado ao desktop</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>linux-zen-headers</code></td><td>Cabeçalhos do kernel Zen</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>plymouth</code></td><td>Tela gráfica de inicialização</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>sddm</code></td><td>Tela de login</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>sddm-conf-git</code></td><td>Configurador do SDDM</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>upd72020x-fw</code></td><td>Firmware de chips USB 3.0 Renesas</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>wd719x-firmware</code></td><td>Firmware de placas SCSI Western Digital</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>wireless-regdb</code></td><td>Regras regionais do Wi-Fi</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Vídeo e hardware

<sub>11 pacotes (11 pacman)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>beep</code></td><td>Bipe no alto-falante do PC</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>brightnessctl</code></td><td>Controle de brilho</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>intel-compute-runtime</code></td><td>OpenCL para GPUs Intel</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>intel-media-driver</code></td><td>Aceleração de vídeo Intel (Broadwell em diante)</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>lib32-mesa</code></td><td>OpenGL de 32 bits</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>lib32-vulkan-intel</code></td><td>Vulkan Intel de 32 bits</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>libva-intel-driver</code></td><td>Aceleração de vídeo para Intel antigas</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>libva-utils</code></td><td>Testes da aceleração de vídeo (vainfo)</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>mesa-utils</code></td><td>Diagnóstico de OpenGL</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>vulkan-intel</code></td><td>Vulkan para Intel</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>vulkan-radeon</code></td><td>Vulkan para AMD</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Energia e diagnóstico

<sub>12 pacotes (12 pacman)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>acpi</code></td><td>Leitura de bateria e temperatura</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>cpu-x</code></td><td>Informações de CPU e placa-mãe</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>cpupower</code></td><td>Ajuste de frequência do processador</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dmidecode</code></td><td>Dados de hardware pela BIOS</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>fastfetch</code></td><td>Informações do sistema com estilo</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>htop</code></td><td>Monitor de processos no terminal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>inxi</code></td><td>Resumo do sistema no terminal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>lxtask</code></td><td>Gerenciador de tarefas gráfico</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>smartmontools</code></td><td>Saúde de HDs e SSDs</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>tlp</code></td><td>Economia de energia no notebook</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>tlp-rdw</code></td><td>Controle de rádios pelo TLP</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>usbutils</code></td><td>Lista dispositivos USB</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Pacotes e manutenção

<sub>9 pacotes (5 pacman &middot; 4 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>bleachbit</code></td><td>Limpeza de arquivos desnecessários</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dosfstools</code></td><td>Ferramentas para sistemas FAT</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>flatpak</code></td><td>Aplicativos isolados</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>geteltorito</code></td><td>Extrai imagens de boot de ISOs</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>octopi</code></td><td>Interface gráfica para o pacman</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>partitionmanager</code></td><td>Gerenciador de partições</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>reflector</code></td><td>Atualiza a lista de espelhos</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>ventoy-bin</code></td><td>Pendrive com várias ISOs</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>yay</code></td><td>Auxiliar para instalar pacotes do AUR</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Rede e Bluetooth

<sub>11 pacotes (11 pacman)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>blueman</code></td><td>Gerenciador gráfico de Bluetooth</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>bluez</code></td><td>Serviço de Bluetooth</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>bluez-utils</code></td><td>Utilitários como o bluetoothctl</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dnsmasq</code></td><td>Servidor DNS e DHCP leve</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>iptables</code></td><td>Regras de firewall</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>network-manager-applet</code></td><td>Ícone de rede na bandeja</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>networkmanager</code></td><td>Gerenciamento de conexões</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>openbsd-netcat</code></td><td>Conexões TCP e UDP</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>socat</code></td><td>Redirecionamento de dados</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>sshfs</code></td><td>Monta pastas remotas via SSH</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>tcpdump</code></td><td>Análise de pacotes de rede</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Áudio

<sub>12 pacotes (12 pacman)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>easyeffects</code></td><td>Efeitos e equalizador</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>gst-plugin-pipewire</code></td><td>PipeWire para o GStreamer</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>helvum</code></td><td>Conexões de áudio visuais</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>libpulse</code></td><td>Biblioteca cliente de áudio</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>pamixer</code></td><td>Volume pela linha de comando</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>pavucontrol</code></td><td>Controle de volume</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>pipewire</code></td><td>Servidor de áudio e vídeo</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>pipewire-alsa</code></td><td>Compatibilidade com ALSA</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>pipewire-jack</code></td><td>Compatibilidade com JACK</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>pipewire-pulse</code></td><td>Compatibilidade com PulseAudio</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>volumeicon</code></td><td>Ícone de volume na bandeja</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>wireplumber</code></td><td>Gerenciador de sessão do PipeWire</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### X11, XLibre e login

<sub>16 pacotes (15 pacman &middot; 1 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>arandr</code></td><td>Interface gráfica para monitores</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>wmctrl</code></td><td>Controle de janelas pelo terminal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xclip</code></td><td>Área de transferência no terminal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xdotool</code></td><td>Automação de teclado e janelas</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xlibre-input-libinput</code></td><td>Teclado, mouse e touchpad no XLibre</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xlibre-meta</code></td><td>Instalação do XLibre, derivado do Xorg</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xlibre-xserver</code></td><td>Servidor gráfico XLibre</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xlibre-xserver-common</code></td><td>Arquivos comuns do XLibre</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xorg-xev</code></td><td>Mostra eventos do teclado e mouse</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xorg-xinit</code></td><td>Inicia o X manualmente</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xorg-xinput</code></td><td>Configura dispositivos de entrada</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xorg-xkill</code></td><td>Encerra janelas travadas</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xorg-xrandr</code></td><td>Configura monitores</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>xseticon</code></td><td>Define o ícone de uma janela</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xsettingsd</code></td><td>Aplica temas a programas X11</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xterm</code></td><td>Terminal básico do X</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Openbox

<sub>25 pacotes (18 pacman &middot; 7 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>archlinux-xdg-menu</code></td><td>Gera menus a partir dos aplicativos</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>betterlockscreen</code></td><td>Tela de bloqueio</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>conky</code></td><td>Monitor na área de trabalho</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dex</code></td><td>Executa arquivos .desktop e autostart</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dunst</code></td><td>Notificações</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>gnome-keyring</code></td><td>Cofre de senhas</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>i3lock-color</code></td><td>Base do bloqueio, com cores</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>jgmenu</code></td><td>Menu moderno do botão direito</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>nitrogen</code></td><td>Define o wallpaper (X11)</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>obconf-qt-git</code></td><td>Configurador do Openbox</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>obmenu-generator</code></td><td>Gera o menu do Openbox</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>openbox</code></td><td>Gerenciador de janelas</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>perl-file-desktopentry</code></td><td>Nomes traduzidos no menu</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>picom</code></td><td>Sombras, blur e transparência</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>polkit-gnome</code></td><td>Janela de autenticação</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>rofi</code></td><td>Lançador e menus</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>snixembed</code></td><td>Ícones modernos em bandejas antigas</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>tint2</code></td><td>Painel leve</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>touche</code></td><td>Configurador do Touchégg</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>touchegg</code></td><td>Gestos no touchpad</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xdg-desktop-portal-gtk</code></td><td>Diálogos de arquivo e integração GTK</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xdg-desktop-portal-kde</code></td><td>Integração com o KDE</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xdg-desktop-portal-wlr</code></td><td>Captura de tela no Wayland</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xwallpaper</code></td><td>Define o wallpaper pela linha de comando</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>xwinwrap-git</code></td><td>Vídeo como wallpaper</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### XFCE e KDE Plasma

<sub>14 pacotes (14 pacman)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>baloo</code></td><td>Indexação e busca de arquivos</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>bluedevil</code></td><td>Bluetooth no Plasma</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kinfocenter</code></td><td>Informações do sistema</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kscreen</code></td><td>Monitores no KDE</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kwalletmanager</code></td><td>Carteira de senhas</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>plasma-desktop</code></td><td>Ambiente KDE Plasma</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>plasma-nm</code></td><td>Rede no Plasma</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>plasma-pa</code></td><td>Volume no Plasma</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xfce4-docklike-plugin</code></td><td>Barra de tarefas estilo dock</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xfce4-genmon-plugin</code></td><td>Mostra saída de scripts no painel</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xfce4-panel</code></td><td>Painel do XFCE</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xfce4-power-manager</code></td><td>Gerenciamento de energia</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xfce4-pulseaudio-plugin</code></td><td>Volume no painel</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>xfce4-settings</code></td><td>Configurações do XFCE</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Wayland

<sub>3 pacotes (3 pacman)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>awww</code></td><td>Wallpaper animado</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>waybar</code></td><td>Barra superior</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>wev</code></td><td>Diagnóstico de eventos</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Aparência

<sub>11 pacotes (9 pacman &middot; 2 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>breeze</code></td><td>Estilo padrão do KDE</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>breeze-gtk</code></td><td>Breeze para GTK</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kvantum</code></td><td>Motor de temas Qt</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kvantum-theme-materia</code></td><td>Tema Materia para o Kvantum</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>materia-gtk-theme</code></td><td>Tema Materia para GTK</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>materia-kde</code></td><td>Tema Materia para o Plasma</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>numix-icon-theme-git</code></td><td>Ícones Numix</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>nwg-look</code></td><td>Configuração de aparência GTK</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>orchis-theme</code></td><td>Tema GTK em estilo Material</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>papirus-icon-theme</code></td><td>Ícones Papirus</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>qt6ct-kde</code></td><td>Configuração de aparência Qt6</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Fontes

<sub>19 pacotes (16 pacman &middot; 3 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>apple-fonts</code></td><td>Fontes da Apple</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>noto-fonts-extra</code></td><td>Variantes da Noto</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-dejavu</code></td><td>DejaVu</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-hack</code></td><td>Hack</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-hack-nerd</code></td><td>Hack com ícones</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>ttf-iosevka</code></td><td>Iosevka</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-jetbrains-mono</code></td><td>JetBrains Mono</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-jetbrains-mono-nerd</code></td><td>JetBrains Mono com ícones</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-lato</code></td><td>Lato</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-meslo-nerd</code></td><td>Meslo com ícones</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>ttf-mulish</code></td><td>Mulish</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-nerd-fonts-symbols</code></td><td>Símbolos Nerd Fonts</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-nerd-fonts-symbols-mono</code></td><td>Símbolos monoespaçados</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-noto-nerd</code></td><td>Noto com ícones</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-opensans</code></td><td>Open Sans</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-roboto</code></td><td>Roboto</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-roboto-mono-nerd</code></td><td>Roboto Mono com ícones</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-ubuntu-font-family</code></td><td>Família Ubuntu</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ttf-ubuntu-nerd</code></td><td>Ubuntu com ícones</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Arquivos e compactação

<sub>15 pacotes (15 pacman)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>7zip</code></td><td>Compactação em 7z</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>android-file-transfer</code></td><td>Transferência de arquivos do Android</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ark</code></td><td>Compactador gráfico</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dolphin</code></td><td>Gerenciador de arquivos</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ffmpegthumbs</code></td><td>Miniaturas de vídeo</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>gvfs</code></td><td>Sistemas de arquivos virtuais</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>gvfs-mtp</code></td><td>Acesso a celulares Android</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kdegraphics-thumbnailers</code></td><td>Miniaturas de imagens e documentos</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kio-admin</code></td><td>Arquivos como administrador no Dolphin</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kio-gdrive</code></td><td>Google Drive no Dolphin</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>tumbler</code></td><td>Serviço de miniaturas</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>ueberzugpp</code></td><td>Imagens no terminal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>unrar</code></td><td>Extrai arquivos rar</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>yazi</code></td><td>Arquivos no terminal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>zip</code></td><td>Cria arquivos zip</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Internet e comunicação

<sub>10 pacotes (8 pacman &middot; 2 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>discord</code></td><td>Voz e texto</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>firefox</code></td><td>Navegador</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>google-chrome</code></td><td>Navegador do Google</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>nicotine+</code></td><td>Compartilhamento de músicas (Soulseek)</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>qbittorrent</code></td><td>Cliente de torrent</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>telegram-desktop</code></td><td>Telegram</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>torbrowser-launcher</code></td><td>Instala e abre o Tor Browser</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>wayback_machine_downloader</code></td><td>Baixa sites do Internet Archive</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>webapp-manager</code></td><td>Transforma sites em aplicativos</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>yt-dlp</code></td><td>Baixa vídeos</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Escritório e leitura

<sub>13 pacotes (10 pacman &middot; 3 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>calibre</code></td><td>Biblioteca de e-books</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>crow-translate</code></td><td>Tradutor</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kcalc</code></td><td>Calculadora</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>koreader-bin</code></td><td>Leitor de e-books</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>libreoffice-still</code></td><td>Suíte de escritório estável</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>libreoffice-still-pt-br</code></td><td>Tradução do LibreOffice</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>ocrmypdf</code></td><td>Torna PDFs escaneados pesquisáveis</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>okular</code></td><td>Leitor de documentos</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>onlyoffice-bin</code></td><td>Suíte compatível com Office</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>pdfarranger</code></td><td>Junta e reorganiza PDFs</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>system-config-printer</code></td><td>Configuração de impressoras</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>tesseract-data-eng</code></td><td>OCR em inglês</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>tesseract-data-spa</code></td><td>OCR em espanhol</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Multimídia e imagem

<sub>21 pacotes (16 pacman &middot; 5 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>audacity</code></td><td>Edição de áudio</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>droidcam-obs-plugin</code></td><td>Celular como câmera no OBS</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>gimp</code></td><td>Edição de imagens</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>guvcview</code></td><td>Captura de webcam</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>gwenview</code></td><td>Visualizador de imagens</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>inkscape</code></td><td>Desenho vetorial</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kdenlive</code></td><td>Edição de vídeo</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>libcaca</code></td><td>Imagens em caracteres coloridos</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>mixxx</code></td><td>Mixagem para DJ</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>mpv</code></td><td>Player de vídeo</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>obs-studio</code></td><td>Gravação e transmissão</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>python-playsound</code></td><td>Toca sons em Python</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>python-pyaudio</code></td><td>Áudio em Python</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>scrot</code></td><td>Captura de tela pelo terminal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>sdl3_mixer</code></td><td>Biblioteca de mixagem de áudio</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>simplescreenrecorder</code></td><td>Gravação de tela</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>spectacle</code></td><td>Captura de tela</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>spotify</code></td><td>Música por streaming</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>tauon-music-box-git</code></td><td>Player de música local</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>timidity++</code></td><td>Reprodução de MIDI</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>v4l2loopback-dkms</code></td><td>Câmera virtual</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Desenvolvimento e terminal

<sub>16 pacotes (14 pacman &middot; 2 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dotnet-sdk</code></td><td>Kit .NET atual</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dotnet-sdk-8.0</code></td><td>Kit .NET 8</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>fd</code></td><td>Busca rápida de arquivos</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>git</code></td><td>Controle de versão</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>github-desktop-bin</code></td><td>Interface para Git e GitHub</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>go</code></td><td>Linguagem Go</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>jq</code></td><td>Manipula JSON</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>jre8-openjdk</code></td><td>Java 8</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kate</code></td><td>Editor de texto avançado</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>kitty</code></td><td>Terminal principal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>konsole</code></td><td>Terminal do KDE</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>nano</code></td><td>Editor simples</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>neovim</code></td><td>Editor de texto no terminal</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>python-pyxdg</code></td><td>Padrões XDG em Python</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>visual-studio-code-bin</code></td><td>Editor de código</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>zsh</code></td><td>Shell</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Jogos, Windows e Android

<sub>8 pacotes (7 pacman &middot; 1 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>dosbox</code></td><td>Jogos de DOS</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>retroarch</code></td><td>Emulador multiplataforma</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>retroarch-assets-ozone</code></td><td>Interface Ozone</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>retroarch-assets-xmb</code></td><td>Interface XMB</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>scrcpy</code></td><td>Espelha e controla o Android</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>wine</code></td><td>Programas do Windows</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>winegui</code></td><td>Interface para o Wine</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>winetricks</code></td><td>Componentes extras do Wine</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

### Virtualização

<sub>10 pacotes (8 pacman &middot; 2 AUR)</sub>

<table>
  <thead>
    <tr>
      <th align="center" width="70">Origem</th>
      <th align="left" width="270">Pacote</th>
      <th align="left">Descrição</th>
    </tr>
  </thead>
  <tbody>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>bridge-utils</code></td><td>Pontes de rede</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>libguestfs</code></td><td>Acesso a discos virtuais</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>qemu-base</code></td><td>QEMU básico</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>qemu-full</code></td><td>QEMU completo</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>spice</code></td><td>Protocolo de tela para VMs</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>swtpm</code></td><td>TPM emulado</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>vde2</code></td><td>Rede virtual</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>virt-manager</code></td><td>Gerenciador de máquinas virtuais</td></tr>
    <tr><td align="center"><img src="assets/pacman-only-20px.svg" alt="pacman" title="pacman" width="20" height="20"></td><td><code>virt-viewer</code></td><td>Tela das máquinas virtuais</td></tr>
    <tr><td align="center"><img src="assets/arch-aur-20px.svg" alt="AUR" title="AUR" width="20" height="20"></td><td><code>virtio-win</code></td><td>Drivers para Windows em VM</td></tr>
  </tbody>
</table>

<div align="right"><sub><a href="#programas">voltar ao índice</a></sub></div>

---

## Instalação

> [!IMPORTANT]
> Habilitar `[multilib]` e o repositório do **XLibre** em `/etc/pacman.conf` antes de executar (`sudo pacman -Syu`).

<details>
<summary><strong>Comando único de instalação (yay + pacman + AUR)</strong></summary>

<br>

```bash
(command -v yay >/dev/null 2>&1 || (sudo pacman -S --needed git base-devel && git clone https://aur.archlinux.org/yay.git /tmp/yay && (cd /tmp/yay && makepkg -si) && rm -rf /tmp/yay)) && sudo pacman -S --needed   7zip acpi android-file-transfer arandr archlinux-xdg-menu ark audacity \
  awww baloo base base-devel beep bleachbit bluedevil blueman bluez \
  bluez-utils breeze breeze-gtk brightnessctl calibre conky cpu-x cpupower \
  crow-translate dex discord dmidecode dnsmasq dolphin dosbox dosfstools \
  dotnet-sdk dotnet-sdk-8.0 dunst easyeffects fastfetch fd ffmpegthumbs \
  firefox flatpak gimp git gnome-keyring go grub gst-plugin-pipewire \
  guvcview gvfs gvfs-mtp gwenview helvum htop inkscape \
  intel-compute-runtime intel-media-driver intel-ucode inxi iptables jgmenu \
  jq jre8-openjdk kate kcalc kdegraphics-thumbnailers kdenlive kinfocenter \
  kio-admin kio-gdrive kitty konsole kscreen kvantum kvantum-theme-materia \
  kwalletmanager lib32-mesa lib32-vulkan-intel libcaca libguestfs libpulse \
  libreoffice-still libreoffice-still-pt-br libva-intel-driver libva-utils \
  linux-firmware-intel linux-firmware-other linux-firmware-qlogic linux-lts \
  linux-lts-headers linux-zen linux-zen-headers lxtask materia-gtk-theme \
  materia-kde mesa-utils mixxx mpv nano neovim network-manager-applet \
  networkmanager nicotine+ noto-fonts-extra nwg-look obs-studio okular \
  openbox openbsd-netcat orchis-theme pamixer papirus-icon-theme \
  partitionmanager pavucontrol pdfarranger perl-file-desktopentry picom \
  pipewire pipewire-alsa pipewire-jack pipewire-pulse plasma-desktop \
  plasma-nm plasma-pa plymouth polkit-gnome python-pyaudio python-pyxdg \
  qbittorrent qemu-base qemu-full reflector retroarch \
  retroarch-assets-ozone retroarch-assets-xmb rofi scrcpy scrot sddm \
  sdl3_mixer smartmontools snixembed socat spectacle spice sshfs swtpm \
  system-config-printer tcpdump telegram-desktop tesseract-data-eng \
  tesseract-data-spa timidity++ tint2 tlp tlp-rdw torbrowser-launcher \
  touchegg ttf-dejavu ttf-hack ttf-hack-nerd ttf-jetbrains-mono \
  ttf-jetbrains-mono-nerd ttf-lato ttf-meslo-nerd ttf-nerd-fonts-symbols \
  ttf-nerd-fonts-symbols-mono ttf-noto-nerd ttf-opensans ttf-roboto \
  ttf-roboto-mono-nerd ttf-ubuntu-font-family ttf-ubuntu-nerd tumbler \
  ueberzugpp unrar usbutils v4l2loopback-dkms vde2 virt-manager virt-viewer \
  volumeicon vulkan-intel vulkan-radeon waybar webapp-manager wev wine \
  winetricks wireless-regdb wireplumber wmctrl xclip xdg-desktop-portal-gtk \
  xdg-desktop-portal-kde xdg-desktop-portal-wlr xdotool \
  xfce4-docklike-plugin xfce4-genmon-plugin xfce4-panel xfce4-power-manager \
  xfce4-pulseaudio-plugin xfce4-settings xlibre-input-libinput xlibre-meta \
  xlibre-xserver xlibre-xserver-common xorg-xev xorg-xinit xorg-xinput \
  xorg-xkill xorg-xrandr xsettingsd xterm xwallpaper yazi yt-dlp zip zsh && yay -S --needed   aic94xx-firmware apple-fonts betterlockscreen bridge-utils \
  droidcam-obs-plugin geteltorito github-desktop-bin google-chrome \
  i3lock-color koreader-bin nitrogen numix-icon-theme-git obconf-qt-git \
  obmenu-generator ocrmypdf octopi onlyoffice-bin python-playsound \
  qt6ct-kde sddm-conf-git simplescreenrecorder spotify tauon-music-box-git \
  touche ttf-iosevka ttf-mulish upd72020x-fw ventoy-bin virtio-win \
  visual-studio-code-bin wayback_machine_downloader wd719x-firmware winegui \
  xseticon xwinwrap-git
```

</details>

Passos pós-instalação e restauração dos arquivos: [`RESTAURAR.md`](RESTAURAR.md).

---

## Cuidados

> [!WARNING]
> `root/etc/fstab`, `root/etc/default/grub`, `root/etc/mkinitcpio.conf` e `root/etc/mkinitcpio.d/*` são apenas referência — não copiar por cima.

---

<div align="center">
  <sub><a href="https://github.com/italomourag">italomourag</a> &middot; ThinkPad T450s &middot; <a href="#topo">Voltar ao topo</a></sub>
</div>
