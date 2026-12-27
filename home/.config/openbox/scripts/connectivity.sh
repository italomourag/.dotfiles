#!/usr/bin/env bash
# uso: connectivity.sh wifi|bt  (lista no Rofi, carregada na hora)
MODE=$(cat ~/.config/openbox/scripts/theme-mode 2>/dev/null)
[[ "$MODE" == "light" ]] && THEME=Papirus-Light || THEME=Papirus-Dark

labels=() icons=() cmds=()
add() { labels+=("$1"); icons+=("$2"); cmds+=("$3"); }

wifi() {
    if [[ "$(LC_ALL=C nmcli radio wifi)" != "enabled" ]]; then
        add "Ligar Wi-Fi" network-wireless "nmcli radio wifi on"; return
    fi
    local line use rest signal bssid ssid mark level
    declare -A seen
    while IFS= read -r line; do
        use=${line%%:*}; rest=${line#*:}
        signal=${rest%%:*}; rest=${rest#*:}
        bssid=${rest:0:17}; ssid=${rest:18}
        [[ -z "$ssid" || -n "${seen[$ssid]}" ]] && continue
        seen[$ssid]=1
        mark=""; [[ "$use" == "*" ]] && mark="✓ "
        if   (( signal >= 75 )); then level=excellent
        elif (( signal >= 50 )); then level=good
        elif (( signal >= 25 )); then level=ok
        else level=weak; fi
        add "$mark$ssid  ($signal%)" "network-wireless-signal-$level" "connect_wifi $bssid"
    done < <(nmcli -t -e no -f IN-USE,SIGNAL,BSSID,SSID device wifi list | LC_ALL=C sort -t: -k1,1r -k2,2nr)
    add "Desligar Wi-Fi" network-wireless-offline "nmcli radio wifi off"
}

connect_wifi() {
    if nmcli device wifi connect "$1"; then
        notify-send "Wi-Fi" "Conectado"
    else
        kitty -e nmcli --ask device wifi connect "$1"
    fi
}

bt_powered() { bluetoothctl show | grep -q "Powered: yes"; }

bt_on() {
    bt_powered && return
    rfkill unblock bluetooth
    sleep 1
    bluetoothctl power on || { notify-send "Bluetooth" "Não foi possível ligar"; exit 1; }
    sleep 2
}

# lista os aparelhos pareados; $1 = conectar | esquecer
bt_devices() {
    local mac name icon connected
    connected="$(bluetoothctl devices Connected)"
    while read -r _ mac name; do
        [[ -z "$mac" ]] && continue
        icon=$(bluetoothctl info "$mac" </dev/null | awk '/Icon:/ {print $2}')
        case "${name,,}" in
            *tv*|*bravia*) icon=video-television ;;
            *controller*|*dualsense*|*xbox*|*gamepad*) icon=input-gaming ;;
            *buds*|*headset*|*headphone*|*fone*) icon=audio-headphones ;;
        esac
        if [[ "$1" == "esquecer" ]]; then
            add "$name" "${icon:-bluetooth}" "bt_remove $mac"
        elif grep -q "$mac" <<<"$connected"; then
            add "✓ $name" "${icon:-bluetooth}" "bluetoothctl disconnect $mac"
        else
            add "$name" "${icon:-bluetooth}" "bluetoothctl connect $mac"
        fi
    done < <(bluetoothctl devices Paired)
    if (( ${#labels[@]} == 0 )); then
        notify-send "Bluetooth" "Nenhum aparelho pareado"
        exit
    fi
}

# pede confirmação antes de esquecer ("Não" vem selecionado)
bt_remove() {
    local name=${labels[choice]} answer
    name=${name//&/\&amp;}; name=${name//</\&lt;}
    answer=$(printf 'Não\nSim\n' | rofi -theme "$HOME/.config/rofi/connectivity/connectivity_${MODE:-dark}.rasi" \
        -dmenu -i -no-custom -monitor -3 -mesg "Esquecer $name?" \
        -theme-str 'mainbox { children: [ message, listview ]; } listview { lines: 2; }')
    [[ "$answer" == "Sim" ]] && bluetoothctl remove "$1"
}

case "$1" in
    wifi)      wifi; title="Wi-Fi" ;;
    bt-on)     bt_on; bt_devices conectar; title="Bluetooth" ;;
    bt-forget) bt_on; bt_devices esquecer; title="Esquecer" ;;
    bt-off)    bluetoothctl power off && notify-send "Bluetooth" "Desligado"; exit ;;
    bt-pair)   bt_on; exec blueman-manager ;;
    *)         echo "uso: $0 wifi|bt-on|bt-off|bt-pair|bt-forget"; exit 1 ;;
esac

choice=$(for i in "${!labels[@]}"; do
    printf '%s\0icon\x1f%s\n' "${labels[i]}" "${icons[i]}"
done | rofi -theme "$HOME/.config/rofi/connectivity/connectivity_${MODE:-dark}.rasi" \
           -dmenu -i -p "$title" -show-icons -icon-theme "$THEME" \
           -format i -no-custom -monitor -3)

[[ -z "$choice" ]] && exit
${cmds[choice]}

# reabre a lista depois de ligar o Wi-Fi
if [[ "${cmds[choice]}" == "nmcli radio wifi on" ]]; then
    sleep 2
    exec bash "$0" wifi
fi
