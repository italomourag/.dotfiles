#!/usr/bin/env bash
# uso: connectivity.sh [menu|wifi|bt|bt-on|bt-off|bt-pair|bt-forget|celular|cancel]

# ==============================================================================
# CONFIGURAÇÃO & TEMA
# ==============================================================================

MODE=""
[[ -r "$HOME/.config/openbox/scripts/theme-mode" ]] && read -r MODE < "$HOME/.config/openbox/scripts/theme-mode"

if [[ "$MODE" == "light" ]]; then
    INPUT_FG="#1e1e1e"
    HEADER_FG="#666666"
    COL_OK="#2e7d32"
    COL_WARN="#b7791f"
    COL_ERR="#c62828"
    COL_ACCENT="#1793d1"
else
    MODE="dark"
    INPUT_FG="#f8f8f2"
    HEADER_FG="#888888"
    COL_OK="#98c379"
    COL_WARN="#e5c07b"
    COL_ERR="#e06c75"
    COL_ACCENT="#61afef"
fi

HEADER_FONT="Roboto Nerd Font 11"
ICON_FONT="Roboto Nerd Font 13"
ROFI_THEME="$HOME/.config/rofi/connectivity/connectivity_${MODE}.rasi"
XFER_DIR="/tmp/adb_xfer"
CACHE_DIR="${XDG_RUNTIME_DIR:-/tmp}/connectivity_cache_${UID}"
SCRIPT_NAME="${0##*/}"

mkdir -p "$CACHE_DIR" && chmod 700 "$CACHE_DIR" 2>/dev/null || true

# ==============================================================================
# UTILITÁRIOS
# ==============================================================================

esc_markup_into() {
    local -n _dst="$1"
    local s="$2"
    s=${s//&/&amp;}; s=${s//</&lt;}; s=${s//>/&gt;}
    _dst="$s"
}

esc_markup() {
    local out
    esc_markup_into out "$1"
    printf '%s' "$out"
}

esc_wifi_qr() {
    local s="$1"
    s=${s//\\/\\\\}
    s=${s//;/\\;}
    s=${s//,/\\,}
    s=${s//:/\\:}
    s=${s//\"/\\\"}
    printf '%s' "$s"
}

calc_width() {
    local max=0 arg line plain len w
    for arg in "$@"; do
        while IFS= read -r line || [[ -n "$line" ]]; do
            plain="$line"
            while [[ "$plain" =~ (<[^>]*>) ]]; do
                plain="${plain//"${BASH_REMATCH[1]}"/}"
            done
            plain=${plain//&amp;/&}
            plain=${plain//&lt;/<}
            plain=${plain//&gt;/>}
            len=${#plain}
            (( len > max )) && max=$len
        done <<<"$arg"
    done
    w=$(( max * 7 + 84 ))
    (( w < 340 )) && w=340
    (( w > 820 )) && w=820
    printf '%spx' "$w"
}

fmt_bytes() {
    local b="${1:-0}"
    if (( b < 1024 )); then
        printf '%d B' "$b"
    elif (( b < 1048576 )); then
        printf '%d.%d KB' "$(( b / 1024 ))" "$(( (b % 1024) * 10 / 1024 ))"
    elif (( b < 1073741824 )); then
        printf '%d.%d MB' "$(( b / 1048576 ))" "$(( (b % 1048576) * 10 / 1048576 ))"
    else
        printf '%d.%02d GB' "$(( b / 1073741824 ))" "$(( (b % 1073741824) * 100 / 1073741824 ))"
    fi
}

fmt_eta() {
    local s="${1:-0}"
    (( s < 0 )) && s=0
    if (( s < 60 )); then
        printf '%ds' "$s"
    elif (( s < 3600 )); then
        printf '%dm %02ds' "$(( s / 60 ))" "$(( s % 60 ))"
    else
        printf '%dh %02dm' "$(( s / 3600 ))" "$(( (s % 3600) / 60 ))"
    fi
}

now_ms_into() {
    local -n _ms="$1"
    if [[ -n "${EPOCHREALTIME:-}" ]]; then
        local t="${EPOCHREALTIME/,/.}"
        local s="${t%.*}" us="${t#*.}"
        _ms="${s}${us:0:3}"
    else
        _ms=$(date +%s%3N)
    fi
}

copy_clipboard() {
    local text="$1" label="${2:-Valor}"
    if command -v xclip &>/dev/null; then
        printf '%s' "$text" | xclip -selection clipboard
        notify-send "Conectividade" "$label copiado para a área de transferência."
    elif command -v xsel &>/dev/null; then
        printf '%s' "$text" | xsel --clipboard --input
        notify-send "Conectividade" "$label copiado para a área de transferência."
    elif command -v wl-copy &>/dev/null; then
        printf '%s' "$text" | wl-copy
        notify-send "Conectividade" "$label copiado para a área de transferência."
    else
        notify-send "Conectividade" "$label: $text"
    fi
}

wifi_enabled() {
    [[ "$(LC_ALL=C nmcli radio wifi 2>/dev/null)" == "enabled" ]]
}

is_wifi_device() {
    [[ "$1" == *:* || "$1" == *._adb-tls-connect._tcp* ]]
}

# ==============================================================================
# PILHA DE NAVEGAÇÃO
# ==============================================================================

NAV_SCREEN=() NAV_CTX1=() NAV_CTX2=() NAV_CTX3=()

nav_push() {
    NAV_SCREEN+=("$1")
    NAV_CTX1+=("${2:-}")
    NAV_CTX2+=("${3:-}")
    NAV_CTX3+=("${4:-}")
}

nav_pop() {
    local n=${#NAV_SCREEN[@]}
    (( n > 0 )) || return 1
    unset 'NAV_SCREEN[n-1]' 'NAV_CTX1[n-1]' 'NAV_CTX2[n-1]' 'NAV_CTX3[n-1]'
}

nav_clear() {
    NAV_SCREEN=() NAV_CTX1=() NAV_CTX2=() NAV_CTX3=()
}

nav_has_parent() {
    (( ${#NAV_SCREEN[@]} > 1 ))
}

nav_pop_to() {
    local target="$1" n
    while (( ${#NAV_SCREEN[@]} > 1 )); do
        n=$(( ${#NAV_SCREEN[@]} - 1 ))
        [[ "${NAV_SCREEN[$n]}" == "$target" ]] && return 0
        nav_pop
    done
}

# ==============================================================================
# MOTOR DE MENUS ROFI (DESPACHO SEGURO POR ARRAYS)
# ==============================================================================

MENU_LABELS=() MENU_ACT=() MENU_ARG1=() MENU_ARG2=() MENU_ARG3=() MENU_NONSELECT=()
MENU_MESG="" MENU_IDX="" MENU_SEL_ACT="" MENU_SEL_ARG1="" MENU_SEL_ARG2="" MENU_SEL_ARG3=""

menu_reset() {
    MENU_LABELS=() MENU_ACT=() MENU_ARG1=() MENU_ARG2=() MENU_ARG3=() MENU_NONSELECT=()
    MENU_MESG="" MENU_IDX=""
    MENU_SEL_ACT="" MENU_SEL_ARG1="" MENU_SEL_ARG2="" MENU_SEL_ARG3=""
}

mesg_title() {
    local icon="$1" color="$2" title="$3" sub="${4:-}"
    if [[ -n "$sub" ]]; then
        printf -v MENU_MESG "<span font='%s' foreground='%s'>%s</span>   %s\n<span size='small' foreground='%s'>%s</span>" \
            "$ICON_FONT" "$color" "$icon" "$title" "$HEADER_FG" "$sub"
    else
        printf -v MENU_MESG "<span font='%s' foreground='%s'>%s</span>   %s" \
            "$ICON_FONT" "$color" "$icon" "$title"
    fi
}

menu_add_raw() {
    MENU_LABELS+=("$1")
    MENU_ACT+=("${2:-}")
    MENU_ARG1+=("${3:-}")
    MENU_ARG2+=("${4:-}")
    MENU_ARG3+=("${5:-}")
    MENU_NONSELECT+=("${6:-0}")
}

menu_add_glyph() {
    local icon="$1" text="$2" act="$3" a1="${4:-}" a2="${5:-}" a3="${6:-}" color="${7:-}"
    if [[ -n "$color" ]]; then
        menu_add_raw "<span font='$ICON_FONT' foreground='$color'>$icon</span>   $text" "$act" "$a1" "$a2" "$a3" 0
    else
        menu_add_raw "<span font='$ICON_FONT'>$icon</span>   $text" "$act" "$a1" "$a2" "$a3" 0
    fi
}

menu_add_header() {
    menu_add_raw "<span font='$HEADER_FONT' weight='bold' foreground='$HEADER_FG'>$1</span>" "" "" "" "" 1
}

menu_add_back() {
    local label="${1:-Voltar}"
    menu_add_glyph "󰁍" "$label" "__BACK__" "" "" "" "$HEADER_FG"
}

# menu_run <prompt> [selected_row] [searchable:0|1]
menu_run() {
    local prompt="$1" default_row="${2:-}" searchable="${3:-0}"
    local win_w urgent_rows="" first_sel="" i rc lines scroll="false" children
    local opts=(-theme "$ROFI_THEME" -dmenu -i -p "$prompt" -format i -no-custom -no-show-icons -markup-rows -monitor -3 -kb-custom-1 "Alt+Left")

    lines=${#MENU_LABELS[@]}
    if (( lines > 14 )); then
        lines=14
        scroll="true"
    fi

    if (( searchable )); then
        if [[ -n "$MENU_MESG" ]]; then
            children="[ inputbar, message, listview ]"
            opts+=(-mesg "$MENU_MESG")
        else
            children="[ inputbar, listview ]"
        fi
        opts+=(-theme-str "mainbox { children: $children; } message { padding: 2px 4px; } listview { lines: $lines; scrollbar: $scroll; } prompt { text-color: $INPUT_FG; } entry { text-color: $INPUT_FG; placeholder-color: #888888; placeholder: \"Filtrar...\"; }")
    else
        if [[ -n "$MENU_MESG" ]]; then
            children="[ message, listview ]"
            opts+=(-mesg "$MENU_MESG")
        else
            children="[ listview ]"
        fi
        opts+=(-theme-str "mainbox { children: $children; } message { padding: 2px 4px; } listview { lines: $lines; scrollbar: $scroll; }")
    fi

    for i in "${!MENU_LABELS[@]}"; do
        if (( MENU_NONSELECT[i] )); then
            urgent_rows+="${urgent_rows:+,}$i"
        elif [[ -z "$first_sel" ]]; then
            first_sel="$i"
        fi
    done

    if [[ -n "$urgent_rows" ]]; then
        opts+=(
            -u "$urgent_rows"
            -theme-str "element normal.urgent, element alternate.urgent, element selected.urgent { background-color: transparent; text-color: $HEADER_FG; border: 0px; } element-text normal.urgent, element-text alternate.urgent, element-text selected.urgent { horizontal-align: 0.5; expand: true; background-color: transparent; }"
        )
    fi

    if [[ -n "$default_row" ]]; then
        opts+=(-selected-row "$default_row")
    elif [[ -n "$first_sel" && "$first_sel" != "0" ]]; then
        opts+=(-selected-row "$first_sel")
    fi

    win_w=$(calc_width "$MENU_MESG" "${MENU_LABELS[@]}")
    opts+=(-theme-str "window { width: $win_w; }")

    MENU_IDX=$(
        for i in "${!MENU_LABELS[@]}"; do
            if (( MENU_NONSELECT[i] )); then
                printf '%s\0nonselectable\x1ftrue\n' "${MENU_LABELS[$i]}"
            else
                printf '%s\n' "${MENU_LABELS[$i]}"
            fi
        done | rofi "${opts[@]}"
    )
    rc=$?

    if (( rc == 10 )); then
        if nav_has_parent; then
            MENU_SEL_ACT="__BACK__"
            return 0
        fi
        return 1
    fi

    if (( rc != 0 )) || [[ -z "${MENU_IDX:-}" || -z "${MENU_ACT[$MENU_IDX]:-}" ]]; then
        return 1
    fi

    MENU_SEL_ACT="${MENU_ACT[$MENU_IDX]}"
    MENU_SEL_ARG1="${MENU_ARG1[$MENU_IDX]}"
    MENU_SEL_ARG2="${MENU_ARG2[$MENU_IDX]}"
    MENU_SEL_ARG3="${MENU_ARG3[$MENU_IDX]}"
    return 0
}

rofi_err() {
    rofi -theme "$ROFI_THEME" -monitor -3 -markup \
        -e "<span font='Roboto Nerd Font 14' foreground='$COL_ERR'>󰀨</span>   $1" || true
}

rofi_confirm() {
    local mesg="$1" ok_label="${2:-Confirmar}" ok_col="${3:-$COL_ERR}"
    local w idx rc
    local labels=(
        "<span font='$ICON_FONT' foreground='$ok_col'>󰄬</span>   $ok_label"
        "<span font='$ICON_FONT' foreground='$HEADER_FG'>󰁍</span>   Voltar"
    )
    w=$(calc_width "$mesg" "${labels[@]}")
    idx=$(printf '%s\n' "${labels[@]}" | rofi -theme "$ROFI_THEME" \
        -dmenu -i -no-custom -no-show-icons -markup-rows -format i -monitor -3 \
        -selected-row 1 -mesg "$mesg" -kb-custom-1 "Alt+Left" \
        -theme-str "window { width: $w; } mainbox { children: [ message, listview ]; } message { padding: 4px 6px; } listview { lines: 2; }")
    rc=$?
    (( rc == 0 && idx == 0 ))
}

rofi_input() {
    local prompt="$1" placeholder="$2" secret="${3:-0}" w
    local opts=(-theme "$ROFI_THEME" -dmenu -p "$prompt" -no-show-icons -monitor -3)
    (( secret )) && opts+=(-password)
    w=$(calc_width "$prompt: $placeholder" "Enter para confirmar · Esc para voltar")
    rofi "${opts[@]}" \
        -mesg "<span size='small' foreground='$HEADER_FG'>Enter para confirmar · Esc para voltar</span>" \
        -theme-str "window { width: $w; } mainbox { children: [ inputbar, message ]; } inputbar { children: [ prompt, entry ]; } prompt { text-color: $COL_ACCENT; } entry { text-color: $INPUT_FG; placeholder-color: #888888; placeholder: \"$placeholder\"; }"
}

rofi_browse() {
    local mesg="$1" w="$2"
    rofi -theme "$ROFI_THEME" \
        -dmenu -i -p "Buscar" -no-show-icons -markup-rows -format i -no-custom -monitor -3 \
        -kb-custom-1 "Alt+Left" -mesg "$mesg" \
        -theme-str "window { width: $w; } mainbox { children: [ inputbar, message, listview ]; } listview { lines: 12; scrollbar: true; } prompt { text-color: $INPUT_FG; } entry { text-color: $INPUT_FG; placeholder-color: #888888; placeholder: \"Digite para filtrar...\"; }"
}

rofi_show_qr() {
    local qr_img="$1" mesg="$2"
    printf ' \0icon\x1f%s\n' "$qr_img" | rofi -theme "$ROFI_THEME" -dmenu -show-icons -no-custom -monitor -3 \
        -mesg "$mesg" \
        -theme-str 'window { width: 340px; } mainbox { children: [ message, listview ]; spacing: 8px; } textbox { horizontal-align: 0.5; } listview { lines: 1; columns: 1; scrollbar: false; fixed-height: false; } element { orientation: vertical; padding: 0px; } element selected { background-color: transparent; } element-icon { size: 280px; horizontal-align: 0.5; } element-text { enabled: false; }' \
        >/dev/null 2>&1 || true
}

# ==============================================================================
# WI-FI (3 NÍVEIS: HUB → DISPONÍVEIS / SALVAS → AÇÕES DA REDE)
# ==============================================================================

wifi_signal_glyph() {
    local s="${1:-0}"
    if   (( s >= 75 )); then printf '󰤨'
    elif (( s >= 50 )); then printf '󰤥'
    elif (( s >= 25 )); then printf '󰤢'
    else printf '󰤟'; fi
}

wifi_active_info() {
    WIFI_DEV="" WIFI_STATE="" WIFI_CONN=""
    local dev type state conn
    while IFS=: read -r dev type state conn; do
        [[ "$type" == "wifi" ]] || continue
        WIFI_DEV="$dev"
        WIFI_STATE="$state"
        WIFI_CONN="$conn"
        break
    done < <(LC_ALL=C nmcli -t -e no -f DEVICE,TYPE,STATE,CONNECTION device status 2>/dev/null)
}

wifi_find_saved_uuid() {
    local target="$1" uuid type name
    while IFS=: read -r uuid type name; do
        if [[ "$type" == "802-11-wireless" && "$name" == "$target" ]]; then
            printf '%s' "$uuid"
            return 0
        fi
    done < <(LC_ALL=C nmcli -t -e no -f UUID,TYPE,NAME connection show 2>/dev/null)
    return 1
}

wifi_power_on() {
    nmcli radio wifi on >/dev/null 2>&1 || { rofi_err "Não foi possível ligar o Wi-Fi."; return 1; }
    local i
    for i in {1..15}; do
        wifi_enabled && break
        sleep 0.2
    done
    notify-send "Wi-Fi" "Wi-Fi ligado."
}

wifi_power_off() {
    nmcli radio wifi off >/dev/null 2>&1
    adb disconnect >/dev/null 2>&1 || true
    notify-send "Wi-Fi" "Wi-Fi desligado."
}

wifi_connect_bssid() {
    local bssid="$1" ssid="$2" sec="$3" ask_pass="${4:-0}"
    local saved_uuid="" pass="" err=""

    if (( ! ask_pass )); then
        saved_uuid=$(wifi_find_saved_uuid "$ssid" || true)
        if [[ -n "$saved_uuid" ]]; then
            notify-send -t 3000 "Wi-Fi" "Conectando em $ssid..."
            if err=$(nmcli connection up uuid "$saved_uuid" 2>&1); then
                notify-send "Wi-Fi" "Conectado em $ssid."
                return 0
            fi
            [[ -z "$sec" || "$sec" == "--" ]] && { rofi_err "Falha ao conectar: $(esc_markup "$err")"; return 1; }
        elif [[ -z "$sec" || "$sec" == "--" ]]; then
            notify-send -t 3000 "Wi-Fi" "Conectando em $ssid..."
            if err=$(nmcli device wifi connect "$bssid" 2>&1); then
                notify-send "Wi-Fi" "Conectado em $ssid."
                return 0
            fi
            rofi_err "Falha ao conectar: $(esc_markup "$err")"
            return 1
        fi
    fi

    pass=$(rofi_input "Senha · $ssid" "Digite a senha do Wi-Fi" 1) || return 1
    [[ -z "$pass" ]] && return 1

    notify-send -t 3000 "Wi-Fi" "Conectando em $ssid..."
    if err=$(nmcli device wifi connect "$bssid" password "$pass" 2>&1); then
        notify-send "Wi-Fi" "Conectado em $ssid."
        return 0
    fi
    rofi_err "Falha ao conectar em $(esc_markup "$ssid"): $(esc_markup "$err")"
    return 1
}

wifi_show_password_qr() {
    local uuid="$1" name="$2"
    local psk ssid esc_s esc_p qr_img="" qr_mesg="" err_mesg=""

    ssid=$(nmcli -g 802-11-wireless.ssid connection show uuid "$uuid" 2>/dev/null)
    [[ -z "$ssid" ]] && ssid="$name"
    psk=$(nmcli -s -g 802-11-wireless-security.psk connection show uuid "$uuid" 2>/dev/null)

    if [[ -z "$psk" ]]; then
        rofi_err "Rede aberta ou sem senha PSK salva (pode exigir permissão)."
        return 0
    fi

    esc_markup_into esc_s "$ssid"
    esc_markup_into esc_p "$psk"

    if command -v qrencode &>/dev/null; then
        qr_img="/tmp/wifi_qr_$$.png"
        rm -f "$qr_img"
        if qrencode -s 10 -m 2 -o "$qr_img" "WIFI:T:WPA;S:$(esc_wifi_qr "$ssid");P:$(esc_wifi_qr "$psk");;"; then
            printf -v qr_mesg "<b>%s</b>\nSenha: <b>%s</b>\n<span size='small' foreground='%s'>Esc ou Enter para voltar</span>" \
                "$esc_s" "$esc_p" "$HEADER_FG"
            rofi_show_qr "$qr_img" "$qr_mesg"
            rm -f "$qr_img"
            return 0
        fi
        rm -f "$qr_img"
    fi

    printf -v err_mesg "<b>%s</b>\nSenha: <b>%s</b>" "$esc_s" "$esc_p"
    rofi_err "$err_mesg"
}

screen_wifi() {
    menu_reset

    if ! wifi_enabled; then
        mesg_title "󰖪" "$COL_WARN" "Wi-Fi desligado"
        menu_add_glyph "󰖩" "Ligar Wi-Fi" "wifi_on" "" "" "" "$COL_OK"
        nav_has_parent && menu_add_back
        menu_run "Wi-Fi" || { nav_clear; return; }
        case "$MENU_SEL_ACT" in
            wifi_on)  wifi_power_on ;;
            __BACK__) nav_pop ;;
        esac
        return
    fi

    wifi_active_info
    local esc_conn=""
    if [[ "$WIFI_STATE" == "connected" && -n "$WIFI_CONN" ]]; then
        esc_markup_into esc_conn "$WIFI_CONN"
        mesg_title "󰖩" "$COL_OK" "Conectado: <b>$esc_conn</b>"
    else
        mesg_title "󰤭" "$HEADER_FG" "Desconectado"
    fi

    menu_add_header "WI-FI"
    menu_add_glyph "󰤨" "Redes disponíveis" "scan" "" "" "" "$COL_ACCENT"
    menu_add_glyph "󰆓" "Gerenciar redes salvas" "saved"
    if [[ "$WIFI_STATE" == "connected" && -n "$WIFI_CONN" ]]; then
        menu_add_glyph "󰋼" "Detalhes da conexão (IP / QR)" "info"
        menu_add_glyph "󰤭" "Desconectar de $esc_conn" "disc" "$WIFI_DEV" "" "" "$COL_WARN"
    fi
    menu_add_glyph "󰖪" "Desligar Wi-Fi" "wifi_off" "" "" "" "$COL_ERR"
    nav_has_parent && menu_add_back

    menu_run "Wi-Fi" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        scan)     nav_push wifi_scan cached ;;
        saved)    nav_push wifi_saved ;;
        info)     nav_push wifi_info ;;
        disc)     nmcli device disconnect "$MENU_SEL_ARG1" >/dev/null 2>&1 && notify-send "Wi-Fi" "Desconectado." ;;
        wifi_off) wifi_power_off ;;
        __BACK__) nav_pop ;;
    esac
}

screen_wifi_scan() {
    local mode="${1:-cached}"
    local rescan_arg="no"
    if [[ "$mode" == "rescan" ]]; then
        rescan_arg="yes"
        NAV_CTX1[$(( ${#NAV_CTX1[@]} - 1 ))]="cached"
    fi

    local raw_list
    raw_list=$(LC_ALL=C nmcli -t -e no -f IN-USE,SIGNAL,SECURITY,FREQ,BSSID,SSID device wifi list --rescan "$rescan_arg" 2>/dev/null)
    if [[ -z "$raw_list" && "$rescan_arg" == "no" ]]; then
        raw_list=$(LC_ALL=C nmcli -t -e no -f IN-USE,SIGNAL,SECURITY,FREQ,BSSID,SSID device wifi list --rescan yes 2>/dev/null)
    fi

    menu_reset
    mesg_title "󰤨" "$COL_ACCENT" "Redes disponíveis"
    menu_add_back
    menu_add_glyph "󰑐" "Atualizar redes (Reescanear)" "rescan" "" "" "" "$COL_ACCENT"
    menu_add_header "REDES PRÓXIMAS"

    local line use rest signal sec freq bssid ssid freq_num band glyph lock mark col esc_ssid count=0
    declare -A seen
    while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        use=${line%%:*}; rest=${line#*:}
        signal=${rest%%:*}; rest=${rest#*:}
        sec=${rest%%:*}; rest=${rest#*:}
        freq=${rest%%:*}; rest=${rest#*:}
        bssid=${rest:0:17}; ssid=${rest:18}

        [[ -z "$ssid" || -n "${seen[$ssid]:-}" ]] && continue
        [[ "$bssid" =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]] || continue
        seen[$ssid]=1
        (( count++ ))

        freq_num=${freq%% *}
        band=""
        if [[ "$freq_num" =~ ^[0-9]+$ ]]; then
            if   (( freq_num >= 5900 )); then band="6G"
            elif (( freq_num >= 4900 )); then band="5G"
            elif (( freq_num > 0 ));     then band="2.4G"
            fi
        fi

        glyph=$(wifi_signal_glyph "$signal")
        lock=""
        [[ -n "$sec" && "$sec" != "--" ]] && lock=" · <span font='$ICON_FONT'>󰌾</span> "
        esc_markup_into esc_ssid "$ssid"

        if [[ "$use" == "*" ]]; then
            mark="  <span foreground='$COL_OK'>✓</span>"
            col="$COL_OK"
        else
            mark=""
            col=""
        fi

        menu_add_glyph "$glyph" "${esc_ssid}${mark}  <span foreground='$HEADER_FG'>(${signal}%${band:+ · $band}${lock})</span>" \
            "open_net" "$bssid" "$ssid" "${use}|${signal}|${sec}|${band}" "$col"
    done < <(LC_ALL=C sort -t: -k1,1r -k2,2nr <<<"$raw_list")

    local default_row=3
    if (( count == 0 )); then
        menu_add_header "Nenhuma rede encontrada"
        default_row=1
    fi

    menu_run "Redes Wi-Fi" "$default_row" 1 || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        rescan)
            notify-send -t 2500 "Wi-Fi" "Escaneando redes próximas..."
            NAV_CTX1[$(( ${#NAV_CTX1[@]} - 1 ))]="rescan"
            ;;
        open_net) nav_push wifi_net "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" "$MENU_SEL_ARG3" ;;
        __BACK__) nav_pop ;;
    esac
}

screen_wifi_net() {
    local bssid="$1" ssid="$2" meta="$3"
    local use signal sec band saved_uuid esc_ssid sec_label
    IFS='|' read -r use signal sec band <<<"$meta"
    saved_uuid=$(wifi_find_saved_uuid "$ssid" || true)
    esc_markup_into esc_ssid "$ssid"
    sec_label="${sec:---}"
    [[ "$sec_label" == "--" ]] && sec_label="Aberta"

    menu_reset
    mesg_title "$(wifi_signal_glyph "$signal")" "$COL_ACCENT" "<b>$esc_ssid</b>" \
        "Sinal: ${signal}%${band:+ · $band} · Segurança: $sec_label · $bssid"

    menu_add_header "AÇÕES DA REDE"
    if [[ "$use" == "*" ]]; then
        menu_add_glyph "󰤭" "Desconectar" "disc" "" "" "" "$COL_WARN"
    else
        menu_add_glyph "󰖩" "Conectar" "conn" "" "" "" "$COL_OK"
    fi
    if [[ "$sec_label" != "Aberta" ]]; then
        menu_add_glyph "󰌋" "Conectar com nova senha" "conn_pass"
    fi
    if [[ -n "$saved_uuid" ]]; then
        menu_add_glyph "󰒓" "Gerenciar perfil salvo" "manage" "$saved_uuid"
    fi
    menu_add_glyph "󰆏" "Copiar nome (SSID)" "copy"
    menu_add_back

    menu_run "$ssid" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        conn)
            if wifi_connect_bssid "$bssid" "$ssid" "$sec" 0; then
                nav_pop_to wifi
            fi
            ;;
        conn_pass)
            if wifi_connect_bssid "$bssid" "$ssid" "$sec" 1; then
                nav_pop_to wifi
            fi
            ;;
        disc)
            wifi_active_info
            [[ -n "$WIFI_DEV" ]] && nmcli device disconnect "$WIFI_DEV" >/dev/null 2>&1
            notify-send "Wi-Fi" "Desconectado de $ssid."
            nav_pop
            ;;
        manage)   nav_push wifi_saved_dev "$MENU_SEL_ARG1" "$ssid" ;;
        copy)     copy_clipboard "$ssid" "SSID" ;;
        __BACK__) nav_pop ;;
    esac
}

screen_wifi_saved() {
    local uuid type autoconn active name esc_name mark tag col count=0
    menu_reset
    mesg_title "󰆓" "$COL_ACCENT" "Redes Wi-Fi salvas"
    menu_add_back
    menu_add_header "PERFIS SALVOS"

    while IFS=: read -r uuid type autoconn active name; do
        [[ "$type" == "802-11-wireless" && -n "$uuid" ]] || continue
        (( count++ ))
        esc_markup_into esc_name "$name"
        if [[ "$active" == "yes" ]]; then
            mark="  <span foreground='$COL_OK'>✓</span>"; col="$COL_OK"
        else
            mark=""; col=""
        fi
        tag="auto"
        [[ "$autoconn" != "yes" ]] && tag="manual"
        menu_add_glyph "󰖩" "${esc_name}${mark}  <span foreground='$HEADER_FG'>($tag)</span>" "open" "$uuid" "$name" "" "$col"
    done < <(LC_ALL=C nmcli -t -e no -f UUID,TYPE,AUTOCONNECT,ACTIVE,NAME connection show 2>/dev/null)

    local default_row=2
    if (( count == 0 )); then
        menu_add_header "Nenhuma rede salva"
        default_row=0
    fi

    menu_run "Redes salvas" "$default_row" 1 || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        open)     nav_push wifi_saved_dev "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" ;;
        __BACK__) nav_pop ;;
    esac
}

screen_wifi_saved_dev() {
    local uuid="$1" name="$2"
    local autoconn active esc_name status_txt auto_txt
    esc_markup_into esc_name "$name"

    autoconn=$(LC_ALL=C nmcli -g connection.autoconnect connection show uuid "$uuid" 2>/dev/null)
    active=$(LC_ALL=C nmcli -t -f UUID,ACTIVE connection show --active 2>/dev/null | grep -Fq "${uuid}:yes" && echo "yes" || echo "no")

    status_txt="Inativa"
    [[ "$active" == "yes" ]] && status_txt="Conectada"
    auto_txt="Ligado"
    [[ "$autoconn" != "yes" ]] && auto_txt="Desligado"

    menu_reset
    mesg_title "󰆓" "$COL_ACCENT" "<b>$esc_name</b>" "Status: $status_txt · Auto-conectar: $auto_txt"

    menu_add_header "GERENCIAR REDE"
    if [[ "$active" == "yes" ]]; then
        menu_add_glyph "󰤭" "Desconectar" "down" "" "" "" "$COL_WARN"
    else
        menu_add_glyph "󰖩" "Conectar" "up" "" "" "" "$COL_OK"
    fi
    menu_add_glyph "󰑓" "Auto-conectar: <b>$auto_txt</b>" "toggle_auto" "$autoconn"
    menu_add_glyph "󰐲" "Mostrar senha / QR Code" "qr"
    menu_add_glyph "󰆴" "Esquecer rede" "forget" "" "" "" "$COL_ERR"
    menu_add_back

    menu_run "$name" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        up)
            notify-send -t 3000 "Wi-Fi" "Conectando em $name..."
            if nmcli connection up uuid "$uuid" >/dev/null 2>&1; then
                notify-send "Wi-Fi" "Conectado em $name."
            else
                rofi_err "Não foi possível conectar em $esc_name (rede fora de alcance?)."
            fi
            ;;
        down)
            nmcli connection down uuid "$uuid" >/dev/null 2>&1
            notify-send "Wi-Fi" "Desconectado de $name."
            ;;
        toggle_auto)
            if [[ "$MENU_SEL_ARG1" == "yes" ]]; then
                nmcli connection modify uuid "$uuid" connection.autoconnect no >/dev/null 2>&1
            else
                nmcli connection modify uuid "$uuid" connection.autoconnect yes >/dev/null 2>&1
            fi
            ;;
        qr) wifi_show_password_qr "$uuid" "$name" ;;
        forget)
            if rofi_confirm "Esquecer a rede <b>$esc_name</b>?" "Esquecer rede" "$COL_ERR"; then
                nmcli connection delete uuid "$uuid" >/dev/null 2>&1
                notify-send "Wi-Fi" "Rede $name removida."
                nav_pop
            fi
            ;;
        __BACK__) nav_pop ;;
    esac
}

screen_wifi_info() {
    wifi_active_info
    if [[ -z "$WIFI_DEV" || "$WIFI_STATE" != "connected" ]]; then
        rofi_err "Nenhuma conexão Wi-Fi ativa."
        nav_pop
        return
    fi

    local key val ip4="" gw="" dns="" mac="" uuid="" esc_conn
    while IFS=: read -r key val; do
        case "$key" in
            IP4.ADDRESS*) [[ -z "$ip4" ]] && ip4="$val" ;;
            IP4.GATEWAY)  gw="$val" ;;
            IP4.DNS*)     dns+="${dns:+, }$val" ;;
            GENERAL.HWADDR) mac="$val" ;;
            GENERAL.CON-UUID) uuid="$val" ;;
        esac
    done < <(LC_ALL=C nmcli -t -e no -f GENERAL.HWADDR,GENERAL.CON-UUID,IP4.ADDRESS,IP4.GATEWAY,IP4.DNS device show "$WIFI_DEV" 2>/dev/null)

    esc_markup_into esc_conn "$WIFI_CONN"
    menu_reset
    mesg_title "󰖩" "$COL_OK" "<b>$esc_conn</b>   <span foreground='$HEADER_FG'>($WIFI_DEV)</span>"

    menu_add_header "CLIQUE PARA COPIAR"
    [[ -n "$ip4" ]] && menu_add_glyph "󰩟" "IPv4: <b>$(esc_markup "$ip4")</b>" "copy" "${ip4%%/*}" "IPv4"
    [[ -n "$gw" ]]  && menu_add_glyph "󰛳" "Gateway: <b>$(esc_markup "$gw")</b>" "copy" "$gw" "Gateway"
    [[ -n "$dns" ]] && menu_add_glyph "󰇖" "DNS: <b>$(esc_markup "$dns")</b>" "copy" "$dns" "DNS"
    [[ -n "$mac" ]] && menu_add_glyph "󰈀" "MAC: <b>$(esc_markup "$mac")</b>" "copy" "$mac" "MAC"
    [[ -n "$uuid" ]] && menu_add_glyph "󰐲" "Mostrar senha / QR Code" "qr" "$uuid" "$WIFI_CONN" "" "$COL_ACCENT"
    menu_add_back

    menu_run "Detalhes Wi-Fi" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        copy)     copy_clipboard "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" ;;
        qr)       wifi_show_password_qr "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" ;;
        __BACK__) nav_pop ;;
    esac
}

# ==============================================================================
# BLUETOOTH (3 NÍVEIS: HUB → PAREADOS / PAREAR / ESQUECER → AÇÕES DO APARELHO)
# ==============================================================================

bt_adapter_state() {
    BT_POWERED=0 BT_DISCOVERABLE=0
    local line
    while IFS= read -r line; do
        case "$line" in
            *"Powered: yes"*)      BT_POWERED=1 ;;
            *"Discoverable: yes"*) BT_DISCOVERABLE=1 ;;
        esac
    done < <(bluetoothctl show 2>/dev/null)
}

bt_powered() {
    bt_adapter_state
    (( BT_POWERED == 1 ))
}

bt_power_on() {
    bt_powered && return 0
    rfkill unblock bluetooth 2>/dev/null || true
    bluetoothctl power on >/dev/null 2>&1 || true
    local i
    for i in {1..15}; do
        bt_powered && { notify-send "Bluetooth" "Bluetooth ligado."; return 0; }
        sleep 0.2
    done
    notify-send "Bluetooth" "Não foi possível ligar o Bluetooth."
    return 1
}

bt_power_off() {
    bluetoothctl power off >/dev/null 2>&1 && notify-send "Bluetooth" "Bluetooth desligado."
}

bt_glyph_for_name() {
    case "${1,,}" in
        *buds*|*headset*|*headphone*|*fone*|*airpods*|*freebuds*|*wh-*|*wf-*|*ear*|*edifier*|*qcy*|*haylou*|*soundcore*|*anker*|*jabra*|*bose*|*beats*|*sennheiser*|*tws*) printf '󰋋' ;;
        *speaker*|*jbl*|*soundbar*|*boombox*|*caixa*|*flip*|*charge*)                                                                                                       printf '󰓃' ;;
        *tv*|*bravia*|*webos*)                                                                                                                                              printf '󰟴' ;;
        *controller*|*dualsense*|*dualshock*|*xbox*|*gamepad*|*8bitdo*)                                                                                                     printf '󰊴' ;;
        *mouse*|*mx\ master*|*mx\ anywhere*)                                                                                                                                printf '󰍽' ;;
        *keyboard*|*keychron*|*teclado*)                                                                                                                                    printf '󰌌' ;;
        *phone*|*galaxy*|*pixel*|*iphone*|*redmi*|*poco*|*moto*|*xiaomi*)                                                                                                   printf '󰄜' ;;
        *) printf '󰂯' ;;
    esac
}

bt_load_lists() {
    BT_PAIRED_MACS=() BT_PAIRED_NAMES=()
    unset BT_CONN_MAP; declare -gA BT_CONN_MAP=()
    local line rest mac name

    while IFS= read -r line; do
        [[ "$line" == Device\ * ]] || continue
        rest="${line#Device }"
        mac="${rest%% *}"
        [[ -n "$mac" ]] && BT_CONN_MAP["$mac"]=1
    done < <(bluetoothctl devices Connected 2>/dev/null)

    while IFS= read -r line; do
        [[ "$line" == Device\ * ]] || continue
        rest="${line#Device }"
        mac="${rest%% *}"
        name="${rest#* }"
        [[ -z "$mac" ]] && continue
        BT_PAIRED_MACS+=("$mac")
        BT_PAIRED_NAMES+=("$name")
    done < <(bluetoothctl devices Paired 2>/dev/null)
}

screen_bt() {
    bt_adapter_state
    menu_reset

    if (( ! BT_POWERED )); then
        mesg_title "󰂲" "$COL_WARN" "Bluetooth desligado"
        menu_add_glyph "󰂯" "Ligar Bluetooth" "bt_on" "" "" "" "$COL_OK"
        nav_has_parent && menu_add_back
        menu_run "Bluetooth" || { nav_clear; return; }
        case "$MENU_SEL_ACT" in
            bt_on)    bt_power_on ;;
            __BACK__) nav_pop ;;
        esac
        return
    fi

    bt_load_lists
    local i mac name glyph esc_name conn_count=${#BT_CONN_MAP[@]} disc_txt="Desligado"
    (( BT_DISCOVERABLE )) && disc_txt="Ligado"

    if (( conn_count > 0 )); then
        mesg_title "󰂱" "$COL_OK" "Bluetooth ligado · <b>${conn_count} conectado(s)</b>"
        menu_add_header "CONECTADOS"
        for i in "${!BT_PAIRED_MACS[@]}"; do
            mac="${BT_PAIRED_MACS[$i]}"
            [[ -n "${BT_CONN_MAP[$mac]:-}" ]] || continue
            name="${BT_PAIRED_NAMES[$i]}"
            glyph=$(bt_glyph_for_name "$name")
            esc_markup_into esc_name "$name"
            menu_add_glyph "$glyph" "${esc_name}  <span foreground='$COL_OK'>✓</span>" "open_dev" "$mac" "$name" "" "$COL_OK"
        done
    else
        mesg_title "󰂯" "$COL_ACCENT" "Bluetooth ligado · Nenhum conectado"
    fi

    menu_add_header "BLUETOOTH"
    menu_add_glyph "󰂯" "Dispositivos pareados (${#BT_PAIRED_MACS[@]})" "paired" "" "" "" "$COL_ACCENT"
    menu_add_glyph "󰂰" "Parear novo dispositivo" "pair"
    menu_add_glyph "󰆴" "Gerenciar / Esquecer" "forget"
    menu_add_glyph "󰈈" "Visível para outros: <b>$disc_txt</b>" "toggle_disc" "$BT_DISCOVERABLE"
    menu_add_glyph "󰂲" "Desligar Bluetooth" "bt_off" "" "" "" "$COL_ERR"
    nav_has_parent && menu_add_back

    menu_run "Bluetooth" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        open_dev)    nav_push bt_dev "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" ;;
        paired)      nav_push bt_paired ;;
        pair)        nav_push bt_pair scan ;;
        forget)      nav_push bt_forget ;;
        toggle_disc)
            if (( MENU_SEL_ARG1 )); then
                bluetoothctl discoverable off >/dev/null 2>&1
            else
                bluetoothctl discoverable on >/dev/null 2>&1
            fi
            ;;
        bt_off)      bt_power_off ;;
        __BACK__)    nav_pop ;;
    esac
}

screen_bt_paired() {
    bt_load_lists
    local i mac name glyph esc_name default_row=2
    menu_reset
    mesg_title "󰂯" "$COL_ACCENT" "Dispositivos pareados"
    menu_add_back

    if (( ${#BT_PAIRED_MACS[@]} == 0 )); then
        menu_add_header "Nenhum aparelho pareado"
        default_row=0
    else
        menu_add_header "APARELHOS"
        for i in "${!BT_PAIRED_MACS[@]}"; do
            mac="${BT_PAIRED_MACS[$i]}"
            [[ -n "${BT_CONN_MAP[$mac]:-}" ]] || continue
            name="${BT_PAIRED_NAMES[$i]}"
            glyph=$(bt_glyph_for_name "$name")
            esc_markup_into esc_name "$name"
            menu_add_glyph "$glyph" "${esc_name}  <span foreground='$COL_OK'>✓</span>" "open" "$mac" "$name" "" "$COL_OK"
        done
        for i in "${!BT_PAIRED_MACS[@]}"; do
            mac="${BT_PAIRED_MACS[$i]}"
            [[ -n "${BT_CONN_MAP[$mac]:-}" ]] && continue
            name="${BT_PAIRED_NAMES[$i]}"
            glyph=$(bt_glyph_for_name "$name")
            esc_markup_into esc_name "$name"
            menu_add_glyph "$glyph" "$esc_name" "open" "$mac" "$name"
        done
    fi

    menu_run "Pareados" "$default_row" 1 || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        open)     nav_push bt_dev "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" ;;
        __BACK__) nav_pop ;;
    esac
}

screen_bt_dev() {
    local mac="$1" name="$2"
    local line connected=0 trusted=0 battery="" esc_name status_txt trust_txt batt_txt="" glyph

    while IFS= read -r line; do
        case "$line" in
            *"Connected: yes"*) connected=1 ;;
            *"Trusted: yes"*)   trusted=1 ;;
            *"Battery Percentage:"*)
                if [[ "$line" =~ \(([0-9]+)\) ]]; then
                    battery="${BASH_REMATCH[1]}%"
                fi
                ;;
        esac
    done < <(bluetoothctl info "$mac" 2>/dev/null)

    esc_markup_into esc_name "$name"
    glyph=$(bt_glyph_for_name "$name")
    status_txt="Desconectado"; (( connected )) && status_txt="Conectado"
    trust_txt="Não"; (( trusted )) && trust_txt="Sim"
    [[ -n "$battery" ]] && batt_txt=" · Bateria: $battery"

    menu_reset
    mesg_title "$glyph" "$COL_ACCENT" "<b>$esc_name</b>" "${status_txt}${batt_txt} · Confiável: ${trust_txt} · $mac"

    menu_add_header "DISPOSITIVO"
    if (( connected )); then
        menu_add_glyph "󰂲" "Desconectar" "disc" "" "" "" "$COL_WARN"
    else
        menu_add_glyph "󰂱" "Conectar" "conn" "" "" "" "$COL_OK"
    fi
    menu_add_glyph "󰒃" "Confiável (Auto-reconectar): <b>$trust_txt</b>" "trust" "$trusted"
    menu_add_glyph "󰆏" "Copiar endereço MAC" "copy"
    menu_add_glyph "󰆴" "Esquecer dispositivo" "remove" "" "" "" "$COL_ERR"
    menu_add_back

    menu_run "$name" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        conn)
            notify-send -t 3000 "Bluetooth" "Conectando em $name..."
            if bluetoothctl connect "$mac" >/dev/null 2>&1; then
                notify-send "Bluetooth" "Conectado em $name."
            else
                rofi_err "Não foi possível conectar em $esc_name."
            fi
            ;;
        disc)
            bluetoothctl disconnect "$mac" >/dev/null 2>&1
            notify-send "Bluetooth" "$name desconectado."
            ;;
        trust)
            if (( MENU_SEL_ARG1 )); then
                bluetoothctl untrust "$mac" >/dev/null 2>&1
            else
                bluetoothctl trust "$mac" >/dev/null 2>&1
            fi
            ;;
        copy) copy_clipboard "$mac" "MAC" ;;
        remove)
            if rofi_confirm "Esquecer <b>$esc_name</b>?" "Esquecer dispositivo" "$COL_ERR"; then
                bluetoothctl remove "$mac" >/dev/null 2>&1
                notify-send "Bluetooth" "$name removido."
                nav_pop
            fi
            ;;
        __BACK__) nav_pop ;;
    esac
}

screen_bt_pair() {
    local mode="${1:-}"
    if [[ "$mode" == "scan" ]]; then
        NAV_CTX1[$(( ${#NAV_CTX1[@]} - 1 ))]=""
        notify-send -t 5000 "Bluetooth" "Procurando dispositivos próximos (5s)..."
        bluetoothctl --timeout 5 scan on >/dev/null 2>&1 || true
    fi

    declare -A paired_set=()
    local line rest mac name esc_name glyph count=0
    local named_macs=() named_names=() raw_macs=() raw_names=()

    while IFS= read -r line; do
        [[ "$line" == Device\ * ]] || continue
        rest="${line#Device }"
        mac="${rest%% *}"
        [[ -n "$mac" ]] && paired_set["$mac"]=1
    done < <(bluetoothctl devices Paired 2>/dev/null)

    while IFS= read -r line; do
        [[ "$line" == Device\ * ]] || continue
        rest="${line#Device }"
        mac="${rest%% *}"
        name="${rest#* }"
        [[ -z "$mac" || -n "${paired_set[$mac]:-}" ]] && continue
        if [[ "$name" == "${mac//:/-}" || "$name" == "$mac" ]]; then
            raw_macs+=("$mac"); raw_names+=("$name")
        else
            named_macs+=("$mac"); named_names+=("$name")
        fi
    done < <(bluetoothctl devices 2>/dev/null)

    menu_reset
    mesg_title "󰂰" "$COL_ACCENT" "Parear novo dispositivo"
    menu_add_back
    menu_add_glyph "󰑐" "Buscar novamente (5s)" "rescan" "" "" "" "$COL_ACCENT"
    command -v blueman-manager &>/dev/null && menu_add_glyph "󰒓" "Abrir Blueman (avançado)" "blueman"
    menu_add_header "DISPOSITIVOS ENCONTRADOS"

    local first_dev_row=${#MENU_LABELS[@]}
    local i
    for i in "${!named_macs[@]}"; do
        (( count++ ))
        mac="${named_macs[$i]}"; name="${named_names[$i]}"
        glyph=$(bt_glyph_for_name "$name")
        esc_markup_into esc_name "$name"
        menu_add_glyph "$glyph" "$esc_name  <span foreground='$HEADER_FG'>($mac)</span>" "pick" "$mac" "$name"
    done
    for i in "${!raw_macs[@]}"; do
        (( count++ ))
        mac="${raw_macs[$i]}"; name="${raw_names[$i]}"
        menu_add_glyph "󰂯" "<span foreground='$HEADER_FG'>$name</span>" "pick" "$mac" "$name"
    done

    local default_row=$first_dev_row
    if (( count == 0 )); then
        menu_add_header "Nenhum novo aparelho encontrado"
        default_row=1
    fi

    menu_run "Parear Bluetooth" "$default_row" 1 || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        rescan)   NAV_CTX1[$(( ${#NAV_CTX1[@]} - 1 ))]="scan" ;;
        pick)     nav_push bt_pair_dev "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" ;;
        blueman)  blueman-manager >/dev/null 2>&1 & nav_clear ;;
        __BACK__) nav_pop ;;
    esac
}

screen_bt_pair_dev() {
    local mac="$1" name="$2" esc_name
    esc_markup_into esc_name "$name"

    menu_reset
    mesg_title "󰂰" "$COL_ACCENT" "<b>$esc_name</b>" "$mac"

    menu_add_header "PAREAMENTO"
    menu_add_glyph "󰂱" "Parear e Conectar" "pair_conn" "" "" "" "$COL_OK"
    menu_add_glyph "󰌋" "Apenas parear" "pair_only"
    menu_add_back

    menu_run "Parear" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        pair_conn)
            notify-send -t 4000 "Bluetooth" "Pareando e conectando em $name..."
            if bluetoothctl pair "$mac" >/dev/null 2>&1; then
                bluetoothctl trust "$mac" >/dev/null 2>&1 || true
                if bluetoothctl connect "$mac" >/dev/null 2>&1; then
                    notify-send "Bluetooth" "$name pareado e conectado."
                else
                    notify-send "Bluetooth" "$name pareado (conecte pelo menu)."
                fi
                nav_pop_to bt
            else
                rofi_err "Falha ao parear com $esc_name. Verifique se o aparelho está em modo de pareamento."
            fi
            ;;
        pair_only)
            notify-send -t 4000 "Bluetooth" "Pareando com $name..."
            if bluetoothctl pair "$mac" >/dev/null 2>&1; then
                bluetoothctl trust "$mac" >/dev/null 2>&1 || true
                notify-send "Bluetooth" "$name pareado."
                nav_pop_to bt
            else
                rofi_err "Falha ao parear com $esc_name."
            fi
            ;;
        __BACK__) nav_pop ;;
    esac
}

screen_bt_forget() {
    bt_load_lists
    local i mac name glyph esc_name default_row=2
    menu_reset
    mesg_title "󰆴" "$COL_ERR" "Esquecer dispositivo Bluetooth"
    menu_add_back

    if (( ${#BT_PAIRED_MACS[@]} == 0 )); then
        menu_add_header "Nenhum aparelho pareado"
        default_row=0
    else
        menu_add_header "SELECIONE PARA ESQUECER"
        for i in "${!BT_PAIRED_MACS[@]}"; do
            mac="${BT_PAIRED_MACS[$i]}"
            name="${BT_PAIRED_NAMES[$i]}"
            glyph=$(bt_glyph_for_name "$name")
            esc_markup_into esc_name "$name"
            menu_add_glyph "$glyph" "$esc_name" "forget" "$mac" "$name"
        done
    fi

    menu_run "Esquecer Bluetooth" "$default_row" 1 || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        forget)
            esc_markup_into esc_name "$MENU_SEL_ARG2"
            if rofi_confirm "Esquecer <b>$esc_name</b>?" "Esquecer" "$COL_ERR"; then
                bluetoothctl remove "$MENU_SEL_ARG1" >/dev/null 2>&1
                notify-send "Bluetooth" "$MENU_SEL_ARG2 removido."
            fi
            ;;
        __BACK__) nav_pop ;;
    esac
}

# ==============================================================================
# CELULAR — DESCOBERTA RÁPIDA, CACHE DE NOME & CONEXÃO
# ==============================================================================

declare -A DEV_NAME_CACHE=()
ADB_DEVS=() ADB_MODELS=() ADB_HAS_UNAUTH=0

adb_scan_devices() {
    ADB_DEVS=() ADB_MODELS=() ADB_HAS_UNAUTH=0
    command -v adb &>/dev/null || return 1

    local line serial state model
    while IFS= read -r line; do
        [[ -z "$line" || "$line" == "List of devices"* ]] && continue
        read -r serial state _ <<<"$line"
        case "$state" in
            device)
                model=""
                if [[ "$line" =~ model:([^[:space:]]+) ]]; then
                    model="${BASH_REMATCH[1]//_/ }"
                fi
                ADB_DEVS+=("$serial")
                ADB_MODELS+=("$model")
                ;;
            unauthorized)
                ADB_HAS_UNAUTH=1
                ;;
        esac
    done < <(adb devices -l 2>/dev/null)
    return 0
}

adb_cache_key() {
    printf '%s' "${1//[^A-Za-z0-9._-]/_}"
}

celular_refresh_name_bg() {
    local s="$1" cfile="$2"
    (
        local n
        n=$(timeout 2 adb -s "$s" shell '
            n=$(getprop ro.product.marketname)
            [ -z "$n" ] && n=$(settings get global device_name 2>/dev/null)
            [ "$n" = "null" ] && n=""
            [ -z "$n" ] && n=$(getprop ro.product.model)
            printf "%s" "$n"
        ' 2>/dev/null | tr -d '\r')
        if [[ -n "$n" ]]; then
            printf '%s\n' "$n" > "${cfile}.tmp" && mv -f "${cfile}.tmp" "$cfile"
        fi
    ) >/dev/null 2>&1 &
}

celular_name_fast() {
    local s="$1" fallback="${2:-}" key cfile cached=""
    if [[ -n "${DEV_NAME_CACHE[$s]:-}" ]]; then
        printf '%s' "${DEV_NAME_CACHE[$s]}"
        return 0
    fi

    key=$(adb_cache_key "$s")
    cfile="$CACHE_DIR/adb_name_${key}"
    if [[ -r "$cfile" ]]; then
        read -r cached < "$cfile" || cached=""
        if [[ -n "$cached" ]]; then
            DEV_NAME_CACHE["$s"]="$cached"
            printf '%s' "$cached"
            return 0
        fi
    fi

    celular_refresh_name_bg "$s" "$cfile"
    DEV_NAME_CACHE["$s"]="${fallback:-$s}"
    printf '%s' "${DEV_NAME_CACHE[$s]}"
}

celular_serial_is_connected() {
    local target="$1" d
    for d in "${ADB_DEVS[@]}"; do
        [[ "$d" == "$target" ]] && return 0
    done
    return 1
}

celular_disconnect_serial() {
    local target="$1" dev="" hw_serial="" dev_serial="" mdns_svc="" mdns_ip="" still_up=0
    local wifi_devs=() targets=("$target")

    while IFS= read -r dev; do
        [[ -z "$dev" ]] && continue
        is_wifi_device "$dev" && wifi_devs+=("$dev")
    done < <(adb devices 2>/dev/null | awk 'NR>1 && $2=="device" {print $1}')

    if (( ${#wifi_devs[@]} <= 1 )); then
        adb disconnect >/dev/null 2>&1
    else
        hw_serial=$(timeout 1 adb -s "$target" shell getprop ro.serialno 2>/dev/null | tr -d '\r')

        if [[ "$target" == *._adb-tls-connect._tcp* ]]; then
            mdns_svc="${target%%._adb-tls-connect._tcp*}"
            mdns_ip=$(adb mdns services 2>/dev/null | awk -v s="$mdns_svc" '$1==s && $2=="_adb-tls-connect._tcp" {print $3; exit}')
            [[ -n "$mdns_ip" ]] && targets+=("$mdns_ip")
        else
            mdns_svc=$(adb mdns services 2>/dev/null | awk -v ip="$target" '$3==ip && $2=="_adb-tls-connect._tcp" {print $1; exit}')
            [[ -n "$mdns_svc" ]] && targets+=("${mdns_svc}._adb-tls-connect._tcp")
        fi

        if [[ -n "$hw_serial" ]]; then
            for dev in "${wifi_devs[@]}"; do
                [[ "$dev" == "$target" ]] && continue
                dev_serial=$(timeout 1 adb -s "$dev" shell getprop ro.serialno 2>/dev/null | tr -d '\r')
                [[ "$dev_serial" == "$hw_serial" ]] && targets+=("$dev")
            done
        fi

        for dev in "${targets[@]}"; do
            adb disconnect "$dev" >/dev/null 2>&1
        done
    fi

    for _ in 1 2 3 4 5 6; do
        still_up=0
        while IFS= read -r dev; do
            [[ -z "$dev" ]] && continue
            if (( ${#wifi_devs[@]} <= 1 )); then
                if is_wifi_device "$dev"; then
                    still_up=1
                    adb disconnect >/dev/null 2>&1
                fi
            else
                for dev_serial in "${targets[@]}"; do
                    if [[ "$dev" == "$dev_serial" ]]; then
                        still_up=1
                        adb disconnect "$dev" >/dev/null 2>&1
                    fi
                done
            fi
        done < <(adb devices 2>/dev/null | awk 'NR>1 && $2=="device" {print $1}')
        (( still_up == 0 )) && return 0
        sleep 0.25
    done
    return 1
}

celular_connect_after_pair() {
    local pair_ip="${1%:*}" svc="" conn_addr="" current_devs=""
    notify-send "Celular" "Pareado! Conectando..."
    sleep 1.5

    if [[ -n "$pair_ip" ]]; then
        read -r svc conn_addr < <(adb mdns services 2>/dev/null | awk -v ip="$pair_ip" '$2=="_adb-tls-connect._tcp" && index($3, ip":")==1 {print $1, $3; exit}')
    fi
    if [[ -z "$conn_addr" ]]; then
        read -r svc conn_addr < <(adb mdns services 2>/dev/null | awk '/_adb-tls-connect._tcp/ {print $1, $3; exit}')
    fi

    current_devs=$(adb devices 2>/dev/null | awk 'NR>1 && $2=="device" {print $1}')
    if [[ -n "$svc" ]] && grep -Fxq "${svc}._adb-tls-connect._tcp" <<<"$current_devs"; then
        return 0
    fi
    if [[ -n "$conn_addr" ]] && grep -Fxq "$conn_addr" <<<"$current_devs"; then
        return 0
    fi

    if [[ -z "$conn_addr" ]]; then
        conn_addr=$(rofi_input "IP:Porta (Conexão)" "Tela principal da Depuração por Wi-Fi") || return 1
        [[ -z "$conn_addr" ]] && return 1
    fi

    if adb connect "$conn_addr" 2>&1 | grep -qi "connected"; then
        notify-send "Celular" "Conectado em $conn_addr."
        return 0
    fi
    rofi_err "Pareado, mas não conectou em $(esc_markup "$conn_addr")."
    return 1
}

celular_qr_pair() {
    if ! command -v qrencode &>/dev/null; then
        rofi_err "Instale o pacote <b>qrencode</b> (sudo pacman -S qrencode)."
        return 1
    fi

    local name pass qr_img qr_mesg rofi_pid pair_addr pair_out
    name="ADB_WIFI_$(shuf -i 1000-9999 -n 1)"
    pass="$(tr -dc A-Za-z0-9 </dev/urandom | head -c 8)"
    qr_img="/tmp/adb_qr_$$.png"
    rm -f "$qr_img"

    if ! qrencode -s 10 -m 2 -o "$qr_img" "WIFI:T:ADB;S:${name};P:${pass};;"; then
        rofi_err "Falha ao gerar QR Code."
        return 1
    fi

    printf -v qr_mesg "Depuração por Wi-Fi → Parear com QR Code\n<span size='small' foreground='%s'>Esc para voltar</span>" "$HEADER_FG"

    printf ' \0icon\x1f%s\n' "$qr_img" | rofi -theme "$ROFI_THEME" -dmenu -show-icons -no-custom -monitor -3 \
        -mesg "$qr_mesg" \
        -theme-str 'window { width: 340px; } mainbox { children: [ message, listview ]; spacing: 8px; } textbox { horizontal-align: 0.5; } listview { lines: 1; columns: 1; scrollbar: false; fixed-height: false; } element { orientation: vertical; padding: 0px; } element selected { background-color: transparent; } element-icon { size: 280px; horizontal-align: 0.5; } element-text { enabled: false; }' \
        >/dev/null 2>&1 &
    rofi_pid=$!

    pair_addr=""
    for _ in {1..60}; do
        if ! kill -0 "$rofi_pid" 2>/dev/null; then
            rm -f "$qr_img"
            return 1
        fi
        pair_addr=$(adb mdns services 2>/dev/null | awk '/_adb-tls-pairing._tcp/ {print $3; exit}')
        [[ -n "$pair_addr" ]] && break
        sleep 1
    done

    kill "$rofi_pid" 2>/dev/null || true
    wait "$rofi_pid" 2>/dev/null || true
    rm -f "$qr_img"

    if [[ -z "$pair_addr" ]]; then
        rofi_err "Tempo esgotado aguardando leitura do QR Code."
        return 1
    fi

    pair_out=$(adb pair "$pair_addr" "$pass" 2>&1)
    if ! grep -qi "Successfully paired" <<<"$pair_out"; then
        rofi_err "Falha ao parear: $(esc_markup "$pair_out")"
        return 1
    fi

    celular_connect_after_pair "$pair_addr"
}

celular_ip_connect() {
    local addr
    addr=$(rofi_input "IP:Porta" "192.168.1.50 ou IP:Porta") || return 1
    [[ -z "$addr" ]] && return 1
    [[ "$addr" != *:* ]] && addr="${addr}:5555"

    if adb connect "$addr" 2>&1 | grep -qi "connected"; then
        notify-send "Celular" "Conectado em $addr."
        return 0
    fi
    rofi_err "Não foi possível conectar em $(esc_markup "$addr")."
    return 1
}

celular_code_pair() {
    local pair_addr pair_code pair_out
    pair_addr=$(rofi_input "IP:Porta (Parear)" "Ex: 192.168.1.50:41234") || return 1
    [[ -z "$pair_addr" ]] && return 1

    pair_code=$(rofi_input "Código (6 dígitos)" "Ex: 839201") || return 1
    [[ -z "$pair_code" ]] && return 1

    pair_out=$(adb pair "$pair_addr" "$pair_code" 2>&1)
    if ! grep -qi "Successfully paired" <<<"$pair_out"; then
        rofi_err "Falha ao parear: $(esc_markup "$pair_out")"
        return 1
    fi

    celular_connect_after_pair "$pair_addr"
}

celular_usb_to_wifi() {
    local serial="$1" ip
    ip=$(timeout 3 adb -s "$serial" shell ip route 2>/dev/null | awk '/wlan0/ {print $9; exit}')
    if [[ -z "$ip" ]]; then
        rofi_err "Não foi possível detectar o IP Wi-Fi do celular."
        return 1
    fi
    adb -s "$serial" tcpip 5555 >/dev/null 2>&1
    sleep 1.5
    if adb connect "${ip}:5555" 2>&1 | grep -qi "connected"; then
        notify-send "Celular" "Conectado via Wi-Fi (${ip}:5555). Já pode desconectar o cabo."
        return 0
    fi
    rofi_err "Falha ao conectar em ${ip}:5555."
    return 1
}

# ==============================================================================
# CONTROLE DE TRANSFERÊNCIAS ATIVAS (/tmp/adb_xfer)
# ==============================================================================

ACTIVE_XFER_IDS=() ACTIVE_XFER_OPS=() ACTIVE_XFER_NAMES=() ACTIVE_XFER_CNAMES=()

xfer_is_alive() {
    local pid="$1"
    [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null && \
        tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | grep -qF "$SCRIPT_NAME"
}

xfer_cleanup_files() {
    local jid="$1"
    rm -f "$XFER_DIR/.${jid}.tmp" "$XFER_DIR/${jid}.job" "$XFER_DIR/${jid}.adbpid" \
          "$XFER_DIR/${jid}.cancel" "$XFER_DIR/${jid}.err"
}

list_active_xfers() {
    ACTIVE_XFER_IDS=() ACTIVE_XFER_OPS=() ACTIVE_XFER_NAMES=() ACTIVE_XFER_CNAMES=()
    [[ -d "$XFER_DIR" ]] || return 0

    local had_nullglob=0 meta_file job_id fields=()
    shopt -q nullglob && had_nullglob=1
    shopt -s nullglob

    for meta_file in "$XFER_DIR"/*.job; do
        job_id="${meta_file##*/}"
        job_id="${job_id%.job}"
        fields=()
        mapfile -d '' -t fields < "$meta_file"

        if ! xfer_is_alive "${fields[0]:-}"; then
            xfer_cleanup_files "$job_id"
            continue
        fi

        ACTIVE_XFER_IDS+=("$job_id")
        ACTIVE_XFER_OPS+=("${fields[1]:-push}")
        ACTIVE_XFER_NAMES+=("${fields[2]:-arquivo}")
        ACTIVE_XFER_CNAMES+=("${fields[3]:-Celular}")
    done

    (( had_nullglob )) || shopt -u nullglob
}

kill_adb_pid() {
    local pidfile="$1" apid=""
    [[ -f "$pidfile" ]] || return 0
    read -r apid < "$pidfile" 2>/dev/null || apid=""
    if [[ "$apid" =~ ^[0-9]+$ ]] && kill -0 "$apid" 2>/dev/null && \
       [[ "$(<"/proc/$apid/comm" 2>/dev/null)" == "adb" ]]; then
        kill -TERM "$apid" 2>/dev/null || true
        for _ in 1 2 3 4 5; do
            kill -0 "$apid" 2>/dev/null || break
            sleep 0.15
        done
        kill -0 "$apid" 2>/dev/null && kill -KILL "$apid" 2>/dev/null || true
    fi
}

celular_cancel_job() {
    local job_id="$1"
    local meta_file="$XFER_DIR/${job_id}.job"
    local adbpid_file="$XFER_DIR/${job_id}.adbpid"
    local cancel_file="$XFER_DIR/${job_id}.cancel"
    local fields=() apid=""

    [[ -f "$meta_file" ]] || return 1
    mapfile -d '' -t fields < "$meta_file"

    if ! xfer_is_alive "${fields[0]:-}"; then
        xfer_cleanup_files "$job_id"
        return 1
    fi

    : > "$cancel_file"
    if [[ -f "$adbpid_file" ]]; then
        read -r apid < "$adbpid_file" 2>/dev/null || apid=""
        if [[ "$apid" =~ ^[0-9]+$ ]] && kill -0 "$apid" 2>/dev/null && \
           [[ "$(<"/proc/$apid/comm" 2>/dev/null)" == "adb" ]]; then
            kill -TERM "$apid" 2>/dev/null || true
        fi
    fi
    return 0
}

menu_add_active_xfers() {
    local current_dev="${1:-}"
    local i jid op bname xcname suffix label

    list_active_xfers
    (( ${#ACTIVE_XFER_IDS[@]} == 0 )) && return 1

    menu_add_header "EM ANDAMENTO"
    for i in "${!ACTIVE_XFER_IDS[@]}"; do
        jid="${ACTIVE_XFER_IDS[$i]}"
        op="${ACTIVE_XFER_OPS[$i]}"
        esc_markup_into bname "${ACTIVE_XFER_NAMES[$i]}"
        xcname="${ACTIVE_XFER_CNAMES[$i]}"

        if [[ -n "$current_dev" && "$xcname" == "$current_dev" ]]; then
            suffix=""
        else
            esc_markup_into xcname "$xcname"
            suffix=" ($xcname)"
        fi

        if [[ "$op" == "push" ]]; then
            label="Cancelar envio: ${bname}${suffix}"
        else
            label="Cancelar download: ${bname}${suffix}"
        fi
        menu_add_glyph "󰅖" "$label" "cancel_xfer" "$jid" "" "" "$COL_ERR"
    done
    return 0
}

screen_celular_cancel() {
    list_active_xfers

    if (( ${#ACTIVE_XFER_IDS[@]} == 0 )); then
        notify-send "Celular" "Nenhuma transferência em andamento."
        nav_pop
        return
    fi

    if (( ${#ACTIVE_XFER_IDS[@]} == 1 )) && ! nav_has_parent; then
        celular_cancel_job "${ACTIVE_XFER_IDS[0]}" || \
            notify-send "Celular" "A transferência já foi finalizada."
        nav_pop
        return
    fi

    menu_reset
    menu_add_active_xfers "" || true
    menu_add_glyph "󰅖" "<b>Cancelar todas (${#ACTIVE_XFER_IDS[@]})</b>" "cancel_all" "" "" "" "$COL_ERR"
    nav_has_parent && menu_add_back

    menu_run "Transferências" || { nav_clear; return; }
    local jid
    case "$MENU_SEL_ACT" in
        cancel_xfer)
            celular_cancel_job "$MENU_SEL_ARG1" || notify-send "Celular" "A transferência já foi finalizada."
            ;;
        cancel_all)
            for jid in "${ACTIVE_XFER_IDS[@]}"; do
                celular_cancel_job "$jid" || true
            done
            ;;
        __BACK__) nav_pop ;;
    esac
}

# ==============================================================================
# TRANSFERÊNCIA DE ARQUIVOS E PASTAS COM PROGRESSO
# ==============================================================================

celular_transfer() (
    local serial="$1" cname="$2" op="$3" src="$4" dst="$5" is_dir="${6:-0}"
    local base_name job_id="${BASHPID}_${RANDOM}" tag="" notif_id=""
    local tmp_meta meta_file adbpid_file cancel_file err_file
    local verb done_verb dst_label
    local total_bytes=0 total_fmt="" qsrc=""
    local frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏) frame_idx=0
    local start_ms now_ms last_draw=0 elapsed_ms=0
    local pct=0 last_pct=-1 rc=1 read_rc=0 cancelled=0 apid=""
    local line="" buf="" last_err=""
    local done_bytes=0 speed_bps=0 rem_bytes=0 eta_s=0 info="" body="" dur_txt="" avg_txt="" nl=$'\n'

    tag="adb_xfer_${job_id}"
    tmp_meta="$XFER_DIR/.${job_id}.tmp"
    meta_file="$XFER_DIR/${job_id}.job"
    adbpid_file="$XFER_DIR/${job_id}.adbpid"
    cancel_file="$XFER_DIR/${job_id}.cancel"
    err_file="$XFER_DIR/${job_id}.err"

    mkdir -p "$XFER_DIR"
    trap 'xfer_cleanup_files "$job_id"' EXIT

    base_name="${src%/}"
    base_name="${base_name##*/}"
    if [[ "$op" == "push" ]]; then
        verb="Enviando"; done_verb="Enviado"; dst_label="$dst"
    else
        verb="Baixando"; done_verb="Baixado"; dst_label="~/Downloads/$base_name"
    fi

    printf '%s\0' "$BASHPID" "$op" "$base_name" "$cname" "$serial" "$dst" > "$tmp_meta"
    mv -f "$tmp_meta" "$meta_file"

    notify_xfer() {
        local title="$1" nbody="$2" npct="$3" ntime="${4:-15000}" nurg="${5:-normal}"
        local args=(-a "Celular" -u "$nurg" -t "$ntime" -h "string:x-dunst-stack-tag:$tag")
        [[ -n "$npct" ]] && args+=(-h "int:value:$npct")
        if [[ -n "$notif_id" ]]; then
            notify-send "${args[@]}" -r "$notif_id" "$title" "$nbody" 2>/dev/null || \
                notify-send "${args[@]}" "$title" "$nbody" 2>/dev/null
        else
            local out
            out=$(notify-send -p "${args[@]}" "$title" "$nbody" 2>/dev/null)
            if [[ "$out" =~ ^[0-9]+$ ]]; then
                notif_id="$out"
            else
                notify-send "${args[@]}" "$title" "$nbody" 2>/dev/null
            fi
        fi
    }

    notify_xfer "${frames[0]} $verb · $cname" "${base_name}${nl}Calculando tamanho..." 0 15000
    [[ -f "$cancel_file" ]] && cancelled=1

    if (( ! cancelled )); then
        if [[ "$op" == "push" ]]; then
            total_bytes=$(du -sb "$src" 2>/dev/null | awk '{print $1; exit}')
        else
            qsrc=${src//\'/\'\\\'\'}
            if (( is_dir )); then
                total_bytes=$(timeout 10 adb -s "$serial" shell "du -sb '$qsrc' 2>/dev/null || (echo __KB__; du -sk '$qsrc' 2>/dev/null)" | tr -d '\r' | awk '
                    $1 == "__KB__" { kb = 1; next }
                    $1 ~ /^[0-9]+$/ { print (kb ? $1 * 1024 : $1); exit }
                ')
            else
                total_bytes=$(timeout 10 adb -s "$serial" shell "stat -c %s '$qsrc' 2>/dev/null" | tr -d '\r' | awk '{print $1; exit}')
            fi
        fi
        [[ "$total_bytes" =~ ^[0-9]+$ ]] || total_bytes=0
        (( total_bytes > 0 )) && total_fmt=$(fmt_bytes "$total_bytes")
    fi

    [[ -f "$cancel_file" ]] && cancelled=1
    now_ms_into start_ms

    if (( ! cancelled )); then
        if command -v script &>/dev/null; then
            while true; do
                if [[ -f "$cancel_file" ]]; then
                    kill_adb_pid "$adbpid_file"; cancelled=1; break
                fi

                line=""; read_rc=0
                if IFS= read -t 0.35 -r line; then
                    buf+="$line"; line="$buf"; buf=""
                else
                    read_rc=$?
                    [[ -n "$line" ]] && buf+="$line"
                    line="$buf"
                    (( read_rc <= 128 )) && buf=""
                fi

                if [[ "$line" == *__ADB_RC__:* ]]; then
                    rc="${line##*__ADB_RC__:}"
                    rc="${rc%%[^0-9]*}"
                elif [[ "$line" =~ ^[[:space:]]*\[[[:space:]]*([0-9]+)%\] ]]; then
                    pct=$(( 10#${BASH_REMATCH[1]} ))
                elif (( read_rc == 0 )) && [[ -n "${line// /}" && "$line" != *"pushed"* && "$line" != *"pulled"* ]]; then
                    last_err="$line"
                fi

                if [[ -f "$cancel_file" ]]; then
                    kill_adb_pid "$adbpid_file"; cancelled=1; break
                fi
                (( read_rc > 0 && read_rc <= 128 )) && break

                now_ms_into now_ms
                if (( now_ms - last_draw >= 300 || (pct != last_pct && now_ms - last_draw >= 150) )); then
                    elapsed_ms=$(( now_ms - start_ms ))
                    frame_idx=$(( (frame_idx + 1) % ${#frames[@]} ))

                    if (( total_bytes > 0 && pct > 0 && elapsed_ms >= 300 )); then
                        done_bytes=$(( total_bytes * pct / 100 ))
                        speed_bps=$(( done_bytes * 1000 / elapsed_ms ))
                        if (( speed_bps > 0 )); then
                            rem_bytes=$(( total_bytes - done_bytes ))
                            eta_s=$(( rem_bytes / speed_bps ))
                            info="$(fmt_bytes "$done_bytes") / $total_fmt · $(fmt_bytes "$speed_bps")/s · ~$(fmt_eta "$eta_s")"
                        else
                            info="$(fmt_bytes "$done_bytes") / $total_fmt"
                        fi
                    elif (( total_bytes > 0 )); then
                        info="0 B / $total_fmt · iniciando..."
                    else
                        info="Transferindo..."
                    fi

                    body="$base_name (${pct}%)${nl}$info"
                    notify_xfer "${frames[$frame_idx]} $verb · $cname" "$body" "$pct" 15000
                    last_draw=$now_ms; last_pct=$pct
                fi
            done < <(
                {
                    ADB_SERIAL="$serial" ADB_OP="$op" ADB_SRC="$src" ADB_DST="$dst" \
                        XFER_ADBPID="$adbpid_file" TERM="xterm-256color" \
                        script -q -f -e -c 'stty cols 120 2>/dev/null; printf "%s\n" "$$" > "$XFER_ADBPID"; exec adb -s "$ADB_SERIAL" "$ADB_OP" "$ADB_SRC" "$ADB_DST"' /dev/null </dev/null 2>&1
                    printf '\n__ADB_RC__:%d\n' "$?"
                } | stdbuf -i0 -o0 tr '\r' '\n'
            )
        else
            adb -s "$serial" "$op" "$src" "$dst" >"$err_file" 2>&1 &
            apid=$!
            printf '%s\n' "$apid" > "$adbpid_file"
            while kill -0 "$apid" 2>/dev/null; do
                if [[ -f "$cancel_file" ]]; then
                    kill_adb_pid "$adbpid_file"; cancelled=1; break
                fi
                sleep 0.35
            done
            wait "$apid" 2>/dev/null; rc=$?
            last_err=$(tail -n 1 "$err_file" 2>/dev/null)
        fi
    fi

    [[ -f "$cancel_file" ]] && cancelled=1
    xfer_cleanup_files "$job_id"

    [[ "$rc" =~ ^[0-9]+$ ]] || rc=1
    now_ms_into now_ms
    elapsed_ms=$(( now_ms - start_ms ))
    (( elapsed_ms < 1 )) && elapsed_ms=1

    if (( cancelled )); then
        notify_xfer "⊘ Cancelado · $cname" "${base_name}${nl}Transferência interrompida" "" 5000
    elif (( rc == 0 )); then
        if (( elapsed_ms < 1000 )); then
            dur_txt="menos de 1s"
        else
            dur_txt="$(fmt_eta $(( elapsed_ms / 1000 )))"
        fi
        if (( total_bytes > 0 )); then
            speed_bps=$(( total_bytes * 1000 / elapsed_ms ))
            avg_txt="$total_fmt · $(fmt_bytes "$speed_bps")/s · $dur_txt"
        else
            avg_txt="Concluído em $dur_txt"
        fi
        notify_xfer "✓ $done_verb · $cname" "${base_name}${nl}${dst_label}${nl}${avg_txt}" "" 5000
    else
        body="$base_name"
        [[ -n "$last_err" ]] && body="${base_name}${nl}${last_err:0:120}"
        notify_xfer "✕ Falha ao ${verb,,} · $cname" "$body" "" 8000 critical
    fi
)

# ==============================================================================
# NAVEGAÇÃO DE ARQUIVOS (PC & CELULAR) COM VOLTAR EM TODAS AS ETAPAS
# ==============================================================================

PICKED_PATH=""
PICKED_DIR=""

celular_pick_local() {
    local mode="${1:-file}" dir="${2:-$HOME}" idx rc entry name esc_name esc_dir chosen mesg_txt w
    local display=() items=() dirs=() files=() had_nullglob=0
    PICKED_PATH=""; PICKED_DIR="$dir"

    shopt -q nullglob && had_nullglob=1
    shopt -s nullglob

    while true; do
        display=() items=() dirs=() files=()

        if [[ "$mode" == "dir" ]]; then
            name="${dir##*/}"; [[ -z "$name" ]] && name="/"
            esc_markup_into esc_name "$name"
            display+=("<span font='$ICON_FONT' foreground='$COL_OK'>󰄬</span>   <b>Enviar esta pasta</b> ($esc_name)")
            items+=("__SEND_DIR__")
        fi
        if [[ "$dir" != "/" ]]; then
            display+=("<span font='$ICON_FONT'>󰁝</span>   .. (Pasta acima)")
            items+=("__UP__")
        fi
        display+=("<span font='$ICON_FONT' foreground='$HEADER_FG'>󰁍</span>   Voltar ao menu")
        items+=("__BACK__")

        for entry in "${dir%/}"/*; do
            [[ -e "$entry" ]] || continue
            if [[ -d "$entry" ]]; then
                dirs+=("$entry")
            elif [[ "$mode" == "file" ]]; then
                files+=("$entry")
            fi
        done

        for entry in "${dirs[@]}"; do
            esc_markup_into esc_name "${entry##*/}"
            display+=("<span font='$ICON_FONT'>󰉋</span>   ${esc_name}/")
            items+=("D:$entry")
        done
        for entry in "${files[@]}"; do
            esc_markup_into esc_name "${entry##*/}"
            display+=("<span font='$ICON_FONT'>󰈔</span>   ${esc_name}")
            items+=("F:$entry")
        done

        esc_markup_into esc_dir "$dir"
        mesg_txt="Escolher arquivo no PC: $esc_dir"
        [[ "$mode" == "dir" ]] && mesg_txt="Escolher pasta no PC: $esc_dir"
        w=$(calc_width "$mesg_txt" "${display[@]}")

        idx=$(printf '%s\n' "${display[@]}" | rofi_browse "$mesg_txt" "$w")
        rc=$?
        if (( rc != 0 )) || [[ -z "$idx" || "${items[$idx]:-}" == "__BACK__" ]]; then
            (( had_nullglob )) || shopt -u nullglob
            return 1
        fi

        chosen="${items[$idx]}"
        if [[ "$chosen" == "__SEND_DIR__" ]]; then
            PICKED_PATH="$dir"
            PICKED_DIR="$dir"
            (( had_nullglob )) || shopt -u nullglob
            return 0
        elif [[ "$chosen" == "__UP__" ]]; then
            dir="${dir%/*}"
            [[ -z "$dir" ]] && dir="/"
        elif [[ "$chosen" == D:* ]]; then
            dir="${chosen#D:}"
        elif [[ "$chosen" == F:* ]]; then
            PICKED_PATH="${chosen#F:}"
            PICKED_DIR="$dir"
            (( had_nullglob )) || shopt -u nullglob
            return 0
        fi
    done
}

celular_send_flow() {
    local serial="$1" cname="$2" mode="${3:-file}"
    local start_dir="$HOME" local_path dir idx rc entry qdir esc_name esc_dir esc_cname mesg_txt w is_dir=0
    local display=() items=()
    esc_markup_into esc_cname "$cname"

    while true; do
        celular_pick_local "$mode" "$start_dir" || return 1
        local_path="$PICKED_PATH"
        start_dir="$PICKED_DIR"
        [[ -z "$local_path" ]] && return 1
        is_dir=0; [[ -d "$local_path" ]] && is_dir=1

        dir="/sdcard"
        while true; do
            display=() items=()
            esc_markup_into esc_dir "$dir"
            display+=("<span font='$ICON_FONT' foreground='$COL_OK'>󰄬</span>   <b>Enviar aqui</b> ($esc_dir)")
            items+=("__HERE__")
            if [[ "$dir" != "/sdcard" ]]; then
                display+=("<span font='$ICON_FONT'>󰁝</span>   .. (Pasta acima)")
                items+=("__UP__")
            fi
            display+=("<span font='$ICON_FONT' foreground='$HEADER_FG'>󰁍</span>   Voltar (trocar origem)")
            items+=("__BACK_LOCAL__")

            qdir=${dir//\'/\'\\\'\'}
            while IFS= read -r entry; do
                [[ -z "$entry" ]] && continue
                if [[ "$entry" == */ ]]; then
                    entry="${entry%/}"
                    esc_markup_into esc_name "$entry"
                    display+=("<span font='$ICON_FONT'>󰉋</span>   ${esc_name}/")
                    items+=("$dir/$entry")
                fi
            done < <(timeout 4 adb -s "$serial" shell "ls -1p '$qdir' 2>/dev/null" | tr -d '\r')

            mesg_txt="Destino em ${esc_cname}: ${esc_dir}"
            w=$(calc_width "$mesg_txt" "${display[@]}")

            idx=$(printf '%s\n' "${display[@]}" | rofi_browse "$mesg_txt" "$w")
            rc=$?
            if (( rc != 0 )) || [[ -z "$idx" || "${items[$idx]:-}" == "__BACK_LOCAL__" ]]; then
                break
            elif [[ "${items[$idx]}" == "__HERE__" ]]; then
                celular_transfer "$serial" "$cname" push "$local_path" "$dir/" "$is_dir" &
                return 0
            elif [[ "${items[$idx]}" == "__UP__" ]]; then
                dir="${dir%/*}"
                [[ -z "$dir" ]] && dir="/sdcard"
            else
                dir="${items[$idx]}"
            fi
        done
    done
}

celular_pull_flow() {
    local serial="$1" cname="$2" mode="${3:-file}"
    local dir="/sdcard" idx rc entry qdir target esc_name esc_dir esc_cname mesg_txt w
    local display=() items=() dirs=() files=()

    mkdir -p "$HOME/Downloads"
    esc_markup_into esc_cname "$cname"

    while true; do
        display=() items=() dirs=() files=()

        if [[ "$mode" == "dir" ]]; then
            esc_markup_into esc_name "${dir##*/}"
            display+=("<span font='$ICON_FONT' foreground='$COL_OK'>󰄬</span>   <b>Baixar esta pasta</b> ($esc_name)")
            items+=("__PULL_DIR__")
        fi
        if [[ "$dir" != "/sdcard" ]]; then
            display+=("<span font='$ICON_FONT'>󰁝</span>   .. (Pasta acima)")
            items+=("__UP__")
        fi
        display+=("<span font='$ICON_FONT' foreground='$HEADER_FG'>󰁍</span>   Voltar ao menu")
        items+=("__BACK__")

        qdir=${dir//\'/\'\\\'\'}
        while IFS= read -r entry; do
            [[ -z "$entry" ]] && continue
            if [[ "$entry" == */ ]]; then
                dirs+=("${entry%/}")
            else
                files+=("$entry")
            fi
        done < <(timeout 4 adb -s "$serial" shell "ls -1p '$qdir' 2>/dev/null" | tr -d '\r')

        for entry in "${dirs[@]}"; do
            esc_markup_into esc_name "$entry"
            display+=("<span font='$ICON_FONT'>󰉋</span>   ${esc_name}/")
            items+=("D:$dir/$entry")
        done
        if [[ "$mode" == "file" ]]; then
            for entry in "${files[@]}"; do
                esc_markup_into esc_name "$entry"
                display+=("<span font='$ICON_FONT'>󰈔</span>   ${esc_name}")
                items+=("F:$dir/$entry")
            done
        fi

        esc_markup_into esc_dir "$dir"
        mesg_txt="Puxar arquivo de ${esc_cname} → ~/Downloads: ${esc_dir}"
        [[ "$mode" == "dir" ]] && mesg_txt="Puxar pasta de ${esc_cname} → ~/Downloads: ${esc_dir}"
        w=$(calc_width "$mesg_txt" "${display[@]}")

        idx=$(printf '%s\n' "${display[@]}" | rofi_browse "$mesg_txt" "$w")
        rc=$?
        if (( rc != 0 )) || [[ -z "$idx" || "${items[$idx]:-}" == "__BACK__" ]]; then
            return 1
        elif [[ "${items[$idx]}" == "__PULL_DIR__" ]]; then
            celular_transfer "$serial" "$cname" pull "$dir" "$HOME/Downloads/" 1 &
            return 0
        elif [[ "${items[$idx]}" == "__UP__" ]]; then
            dir="${dir%/*}"
            [[ -z "$dir" ]] && dir="/sdcard"
        elif [[ "${items[$idx]}" == D:* ]]; then
            dir="${items[$idx]#D:}"
        else
            target="${items[$idx]#F:}"
            celular_transfer "$serial" "$cname" pull "$target" "$HOME/Downloads/" 0 &
            return 0
        fi
    done
}

celular_screenshot() {
    local serial="$1" cname="$2" out
    mkdir -p "$HOME/Downloads"
    out="$HOME/Downloads/screenshot_$(date +%Y%m%d_%H%M%S).png"
    notify-send -t 2500 "Celular" "Capturando tela de $cname..."
    if timeout 6 adb -s "$serial" exec-out screencap -p > "$out" 2>/dev/null && [[ -s "$out" ]]; then
        notify-send "Celular" "Captura salva em ~/Downloads/${out##*/}"
    else
        rm -f "$out"
        rofi_err "Não foi possível capturar a tela de $(esc_markup "$cname")."
    fi
}

run_scrcpy() {
    local serial="$1" cname="$2" preset="$3"
    if ! command -v scrcpy &>/dev/null; then
        rofi_err "O pacote <b>scrcpy</b> não está instalado."
        return 1
    fi
    case "$preset" in
        default)    scrcpy -s "$serial" --window-title="$cname" >/dev/null 2>&1 & ;;
        stay_awake) scrcpy -s "$serial" --window-title="$cname" --stay-awake >/dev/null 2>&1 & ;;
        screen_off) scrcpy -s "$serial" --window-title="$cname" --turn-screen-off --stay-awake >/dev/null 2>&1 & ;;
        perf)       scrcpy -s "$serial" --window-title="$cname" --max-size=1920 --max-fps=60 --video-codec=h265 >/dev/null 2>&1 & ;;
        on_top)     scrcpy -s "$serial" --window-title="$cname" --always-on-top >/dev/null 2>&1 & ;;
        no_audio)   scrcpy -s "$serial" --window-title="$cname" --no-audio >/dev/null 2>&1 & ;;
        audio_only) scrcpy -s "$serial" --window-title="$cname" --no-video >/dev/null 2>&1 & ;;
        record)     scrcpy -s "$serial" --window-title="$cname" --record="$HOME/scrcpy_$(date +%Y%m%d_%H%M%S).mp4" >/dev/null 2>&1 & ;;
    esac
    return 0
}

# ==============================================================================
# CELULAR — TELAS (1º, 2º E 3º NÍVEL)
# ==============================================================================

render_celular_device() {
    local serial="$1" fallback_model="${2:-}"
    local cname esc_cname badge="USB" badge_icon="󰕓"
    cname=$(celular_name_fast "$serial" "$fallback_model")
    esc_markup_into esc_cname "$cname"
    if is_wifi_device "$serial"; then
        badge="Wi-Fi"; badge_icon="󰖩"
    fi

    menu_reset
    mesg_title "󰄜" "$COL_OK" "<b>$esc_cname</b>   <span foreground='$HEADER_FG'>(<span font='$ICON_FONT'>$badge_icon</span>   $badge)</span>"
    menu_add_active_xfers "$cname" || true

    menu_add_header "CELULAR"
    menu_add_glyph "󰄜" "Espelhar agora (Padrão)" "quick_mirror" "" "" "" "$COL_OK"
    menu_add_glyph "󰹑" "Espelhar tela (Modos)..." "scrcpy" "" "" "" "$COL_ACCENT"
    menu_add_glyph "󰉋" "Arquivos" "files"
    menu_add_glyph "󰖩" "Conexão / Gerenciar..." "conn"
    nav_has_parent && menu_add_back

    menu_run "$cname" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        cancel_xfer)
            celular_cancel_job "$MENU_SEL_ARG1" || notify-send "Celular" "Transferência já finalizada."
            ;;
        quick_mirror) run_scrcpy "$serial" "$cname" default && nav_clear ;;
        scrcpy)       nav_push celular_scrcpy "$serial" "$cname" ;;
        files)        nav_push celular_files "$serial" "$cname" ;;
        conn)         nav_push celular_conn "$serial" "$cname" ;;
        __BACK__)     nav_pop ;;
    esac
}

screen_celular() {
    if ! adb_scan_devices; then
        rofi_err "O comando <b>adb</b> não está instalado."
        nav_clear
        return
    fi

    if (( ${#ADB_DEVS[@]} == 1 )); then
        render_celular_device "${ADB_DEVS[0]}" "${ADB_MODELS[0]}"
        return
    fi

    menu_reset

    if (( ${#ADB_DEVS[@]} == 0 )); then
        if (( ADB_HAS_UNAUTH )); then
            mesg_title "󰀨" "$COL_WARN" "Celular não autorizado (aceite na tela)"
        elif ! wifi_enabled; then
            mesg_title "󰖪" "$COL_WARN" "Nenhum celular conectado (Wi-Fi do PC desligado)"
        else
            mesg_title "󰀨" "$COL_ERR" "Nenhum celular conectado"
        fi

        menu_add_active_xfers "" || true
        menu_add_header "CONEXÃO"
        if wifi_enabled; then
            menu_add_glyph "󰐲" "Parear por Wi-Fi (QR Code)" "qr" "" "" "" "$COL_ACCENT"
            menu_add_glyph "󰖩" "Conectar por Wi-Fi (IP:Porta)" "ip"
            menu_add_glyph "󰌋" "Parear por Wi-Fi (Código)" "code"
        else
            menu_add_glyph "󰖩" "Ligar Wi-Fi do PC" "wifi_on" "" "" "" "$COL_OK"
        fi
        menu_add_glyph "󰑐" "Atualizar lista" "refresh"
        menu_add_glyph "󰜉" "Reiniciar servidor ADB" "restart_adb" "" "" "" "$COL_WARN"
        nav_has_parent && menu_add_back

        menu_run "Celular" || { nav_clear; return; }
        case "$MENU_SEL_ACT" in
            cancel_xfer) celular_cancel_job "$MENU_SEL_ARG1" || true ;;
            qr)          celular_qr_pair || true ;;
            ip)          celular_ip_connect || true ;;
            code)        celular_code_pair || true ;;
            wifi_on)     wifi_power_on || true ;;
            refresh)     : ;;
            restart_adb)
                if rofi_confirm "Reiniciar o servidor ADB?" "Reiniciar ADB" "$COL_WARN"; then
                    adb kill-server >/dev/null 2>&1; adb start-server >/dev/null 2>&1
                    notify-send "Celular" "Servidor ADB reiniciado."
                fi
                ;;
            __BACK__)    nav_pop ;;
        esac
        return
    fi

    local i dev dname esc_dname esc_dev badge
    mesg_title "󰄜" "$COL_OK" "${#ADB_DEVS[@]} celulares conectados"
    menu_add_active_xfers "" || true

    menu_add_header "DISPOSITIVOS"
    for i in "${!ADB_DEVS[@]}"; do
        dev="${ADB_DEVS[$i]}"
        dname=$(celular_name_fast "$dev" "${ADB_MODELS[$i]}")
        esc_markup_into esc_dname "$dname"
        esc_markup_into esc_dev "$dev"
        badge="USB"; is_wifi_device "$dev" && badge="Wi-Fi"
        menu_add_glyph "󰄜" "$esc_dname  <span foreground='$HEADER_FG'>($badge · $esc_dev)</span>" "open_dev" "$dev" "${ADB_MODELS[$i]}" "" "$COL_ACCENT"
    done

    menu_add_header "OPÇÕES"
    menu_add_glyph "󰖩" "Conectar / Parear outro celular..." "conn_new"
    menu_add_glyph "󰑐" "Atualizar lista" "refresh"
    nav_has_parent && menu_add_back

    menu_run "Celulares" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        cancel_xfer) celular_cancel_job "$MENU_SEL_ARG1" || true ;;
        open_dev)    nav_push celular_dev "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" ;;
        conn_new)    nav_push celular_conn "" "" ;;
        refresh)     : ;;
        __BACK__)    nav_pop ;;
    esac
}

screen_celular_dev() {
    local serial="$1" model="$2"
    adb_scan_devices || true
    if ! celular_serial_is_connected "$serial"; then
        notify-send "Celular" "Dispositivo desconectado."
        nav_pop
        return
    fi
    render_celular_device "$serial" "$model"
}

screen_celular_scrcpy() {
    local serial="$1" cname="$2" esc_cname
    esc_markup_into esc_cname "$cname"

    menu_reset
    mesg_title "󰹑" "$COL_ACCENT" "Espelhar · <b>$esc_cname</b>"
    menu_add_header "MODOS SCRCPY"
    menu_add_glyph "󰄜" "Padrão"                           "run" "default"    "" "" "$COL_OK"
    menu_add_glyph "󰛨" "Tela sempre ligada"               "run" "stay_awake"
    menu_add_glyph "󰹐" "Tela desligada (Economia)"        "run" "screen_off"
    menu_add_glyph "󰓅" "Alta performance (60fps / 1080p)" "run" "perf"
    menu_add_glyph "󰐃" "Janela sempre no topo"            "run" "on_top"
    menu_add_glyph "󰖁" "Sem áudio"                        "run" "no_audio"
    menu_add_glyph "󰋋" "Somente áudio"                    "run" "audio_only"
    menu_add_glyph "󰑊" "Gravar tela (MP4)"                "run" "record"     "" "" "$COL_ERR"
    menu_add_back

    menu_run "Espelhar" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        run)      run_scrcpy "$serial" "$cname" "$MENU_SEL_ARG1" && nav_clear ;;
        __BACK__) nav_pop ;;
    esac
}

screen_celular_files() {
    local serial="$1" cname="$2" esc_cname
    esc_markup_into esc_cname "$cname"

    menu_reset
    mesg_title "󰉋" "$COL_ACCENT" "Arquivos · <b>$esc_cname</b>"
    menu_add_active_xfers "$cname" || true

    menu_add_header "TRANSFERÊNCIAS"
    menu_add_glyph "󰕒" "Enviar arquivo (PC → Celular)"             "send" "file"
    menu_add_glyph "󰉍" "Enviar pasta inteira (PC → Celular)"       "send" "dir"
    menu_add_glyph "󰇚" "Puxar arquivo (Celular → Downloads)"       "pull" "file"
    menu_add_glyph "󰉍" "Puxar pasta inteira (Celular → Downloads)" "pull" "dir"

    menu_add_header "EXTRAS"
    menu_add_glyph "󰄀" "Capturar tela (Screenshot → Downloads)"    "shot"
    menu_add_back

    menu_run "Arquivos" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        cancel_xfer) celular_cancel_job "$MENU_SEL_ARG1" || true ;;
        send)        celular_send_flow "$serial" "$cname" "$MENU_SEL_ARG1" && nav_clear ;;
        pull)        celular_pull_flow "$serial" "$cname" "$MENU_SEL_ARG1" && nav_clear ;;
        shot)        celular_screenshot "$serial" "$cname" ;;
        __BACK__)    nav_pop ;;
    esac
}

screen_celular_conn() {
    local serial="$1" cname="$2" esc_cname=""
    [[ -n "$cname" ]] && esc_markup_into esc_cname "$cname"

    menu_reset
    if [[ -n "$serial" ]]; then
        mesg_title "󰖩" "$COL_ACCENT" "Conexão · <b>$esc_cname</b>"
        menu_add_header "ESTE APARELHO"
        if is_wifi_device "$serial"; then
            menu_add_glyph "󰖪" "Desconectar Wi-Fi ($esc_cname)" "disc" "" "" "" "$COL_ERR"
        elif wifi_enabled; then
            menu_add_glyph "󰖩" "Mudar para Wi-Fi (USB → TCP/IP)" "usb2wifi" "" "" "" "$COL_OK"
        fi
        menu_add_glyph "󰋼" "Detalhes do aparelho (Bateria / IP)" "info"
    else
        mesg_title "󰖩" "$COL_ACCENT" "Conectar / Parear celular"
    fi

    menu_add_header "CONEXÃO WI-FI ADB"
    if wifi_enabled; then
        menu_add_glyph "󰐲" "Parear por Wi-Fi (QR Code)" "qr"
        menu_add_glyph "󰖩" "Conectar por Wi-Fi (IP:Porta)" "ip"
        menu_add_glyph "󰌋" "Parear por Wi-Fi (Código)" "code"
    else
        menu_add_glyph "󰖩" "Ligar Wi-Fi do PC" "wifi_on" "" "" "" "$COL_OK"
    fi

    menu_add_header "MANUTENÇÃO"
    menu_add_glyph "󰜉" "Reiniciar servidor ADB" "restart_adb" "" "" "" "$COL_WARN"
    menu_add_back

    menu_run "Conexão ADB" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        disc)
            if rofi_confirm "Desconectar <b>$esc_cname</b> via Wi-Fi?" "Desconectar" "$COL_ERR"; then
                if celular_disconnect_serial "$serial"; then
                    notify-send "Celular" "$cname desconectado."
                else
                    notify-send "Celular" "Não foi possível desconectar $cname."
                fi
                nav_pop_to celular
            fi
            ;;
        usb2wifi)    celular_usb_to_wifi "$serial" && nav_pop_to celular ;;
        info)        nav_push celular_info "$serial" "$cname" ;;
        qr)          celular_qr_pair && nav_pop_to celular ;;
        ip)          celular_ip_connect && nav_pop_to celular ;;
        code)        celular_code_pair && nav_pop_to celular ;;
        wifi_on)     wifi_power_on || true ;;
        restart_adb)
            if rofi_confirm "Reiniciar o servidor ADB?" "Reiniciar ADB" "$COL_WARN"; then
                adb kill-server >/dev/null 2>&1; adb start-server >/dev/null 2>&1
                notify-send "Celular" "Servidor ADB reiniciado."
                nav_pop_to celular
            fi
            ;;
        __BACK__)    nav_pop ;;
    esac
}

screen_celular_info() {
    local serial="$1" cname="$2" esc_cname
    local raw model="" android="" batt="" ip=""
    esc_markup_into esc_cname "$cname"

    raw=$(timeout 2 adb -s "$serial" shell '
        printf "MODEL=%s\n" "$(getprop ro.product.model)"
        printf "ANDROID=%s\n" "$(getprop ro.build.version.release)"
        printf "BATT=%s\n" "$(dumpsys battery 2>/dev/null | awk "/level:/ {print \$2; exit}")"
        printf "IP=%s\n" "$(ip route 2>/dev/null | awk "/wlan0/ {print \$9; exit}")"
    ' 2>/dev/null | tr -d '\r')

    local line
    while IFS= read -r line; do
        case "$line" in
            MODEL=*)   model="${line#MODEL=}" ;;
            ANDROID=*) android="${line#ANDROID=}" ;;
            BATT=*)    batt="${line#BATT=}" ;;
            IP=*)      ip="${line#IP=}" ;;
        esac
    done <<<"$raw"

    menu_reset
    mesg_title "󰋼" "$COL_ACCENT" "<b>$esc_cname</b>"
    menu_add_header "CLIQUE PARA COPIAR"
    [[ -n "$model" ]]   && menu_add_glyph "󰄜" "Modelo: <b>$(esc_markup "$model")</b>" "copy" "$model" "Modelo"
    [[ -n "$android" ]] && menu_add_glyph "󰀲" "Android: <b>$(esc_markup "$android")</b>" "copy" "$android" "Versão Android"
    [[ -n "$batt" ]]    && menu_add_glyph "󰁹" "Bateria: <b>${batt}%</b>" "copy" "${batt}%" "Bateria"
    [[ -n "$ip" ]]      && menu_add_glyph "󰩟" "IP Wi-Fi: <b>$(esc_markup "$ip")</b>" "copy" "$ip" "IP do celular"
    menu_add_glyph "󰕓" "Serial/ADB: <b>$(esc_markup "$serial")</b>" "copy" "$serial" "Serial ADB"
    menu_add_back

    menu_run "Detalhes" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        copy)     copy_clipboard "$MENU_SEL_ARG1" "$MENU_SEL_ARG2" ;;
        __BACK__) nav_pop ;;
    esac
}

# ==============================================================================
# MENU PRINCIPAL (HUB UNIFICADO)
# ==============================================================================

screen_main() {
    local wifi_txt="Desligado" wifi_col="$HEADER_FG"
    local bt_txt="Desligado" bt_col="$HEADER_FG"
    local cel_txt="Desconectado" cel_col="$HEADER_FG"

    if wifi_enabled; then
        wifi_active_info
        if [[ "$WIFI_STATE" == "connected" && -n "$WIFI_CONN" ]]; then
            wifi_txt=$(esc_markup "$WIFI_CONN")
            wifi_col="$COL_OK"
        else
            wifi_txt="Desconectado"
            wifi_col="$COL_WARN"
        fi
    fi

    if bt_powered; then
        bt_load_lists
        if (( ${#BT_CONN_MAP[@]} > 0 )); then
            bt_txt="${#BT_CONN_MAP[@]} conectado(s)"
            bt_col="$COL_OK"
        else
            bt_txt="Ligado"
            bt_col="$COL_ACCENT"
        fi
    fi

    if adb_scan_devices && (( ${#ADB_DEVS[@]} > 0 )); then
        if (( ${#ADB_DEVS[@]} == 1 )); then
            cel_txt=$(esc_markup "$(celular_name_fast "${ADB_DEVS[0]}" "${ADB_MODELS[0]}")")
        else
            cel_txt="${#ADB_DEVS[@]} conectados"
        fi
        cel_col="$COL_OK"
    fi

    menu_reset
    menu_add_header "CONECTIVIDADE"
    menu_add_glyph "󰖩" "Wi-Fi  <span foreground='$wifi_col'>($wifi_txt)</span>" "wifi" "" "" "" "$wifi_col"
    menu_add_glyph "󰂯" "Bluetooth  <span foreground='$bt_col'>($bt_txt)</span>" "bt" "" "" "" "$bt_col"
    menu_add_glyph "󰄜" "Celular  <span foreground='$cel_col'>($cel_txt)</span>" "celular" "" "" "" "$cel_col"

    list_active_xfers
    if (( ${#ACTIVE_XFER_IDS[@]} > 0 )); then
        menu_add_glyph "󰅖" "Transferências ativas (${#ACTIVE_XFER_IDS[@]})" "cancel" "" "" "" "$COL_ERR"
    fi

    menu_run "Conectividade" || { nav_clear; return; }
    case "$MENU_SEL_ACT" in
        wifi)    nav_push wifi ;;
        bt)      nav_push bt ;;
        celular) nav_push celular ;;
        cancel)  nav_push celular_cancel ;;
    esac
}

# ==============================================================================
# LOOP PRINCIPAL & ENTRADA CLI
# ==============================================================================

nav_run() {
    local top scr c1 c2 c3
    while (( ${#NAV_SCREEN[@]} > 0 )); do
        top=$(( ${#NAV_SCREEN[@]} - 1 ))
        scr="${NAV_SCREEN[$top]}"
        c1="${NAV_CTX1[$top]}"
        c2="${NAV_CTX2[$top]}"
        c3="${NAV_CTX3[$top]}"

        case "$scr" in
            main)           screen_main ;;
            wifi)           screen_wifi ;;
            wifi_scan)      screen_wifi_scan "$c1" ;;
            wifi_net)       screen_wifi_net "$c1" "$c2" "$c3" ;;
            wifi_saved)     screen_wifi_saved ;;
            wifi_saved_dev) screen_wifi_saved_dev "$c1" "$c2" ;;
            wifi_info)      screen_wifi_info ;;
            bt)             screen_bt ;;
            bt_paired)      screen_bt_paired ;;
            bt_dev)         screen_bt_dev "$c1" "$c2" ;;
            bt_pair)        screen_bt_pair "$c1" ;;
            bt_pair_dev)    screen_bt_pair_dev "$c1" "$c2" ;;
            bt_forget)      screen_bt_forget ;;
            celular)        screen_celular ;;
            celular_dev)    screen_celular_dev "$c1" "$c2" ;;
            celular_scrcpy) screen_celular_scrcpy "$c1" "$c2" ;;
            celular_files)  screen_celular_files "$c1" "$c2" ;;
            celular_conn)   screen_celular_conn "$c1" "$c2" ;;
            celular_info)   screen_celular_info "$c1" "$c2" ;;
            celular_cancel) screen_celular_cancel ;;
            *)              nav_pop ;;
        esac
    done
}

case "${1:-menu}" in
    menu|"")   nav_push main ;;
    wifi)      nav_push wifi ;;
    bt)        nav_push bt ;;
    bt-on)     bt_power_on || exit 1; nav_push bt; nav_push bt_paired ;;
    bt-forget) bt_power_on || exit 1; nav_push bt; nav_push bt_forget ;;
    bt-pair)   bt_power_on || exit 1; nav_push bt; nav_push bt_pair scan ;;
    bt-off)    bt_power_off; exit 0 ;;
    celular)   nav_push celular ;;
    cancel)    nav_push celular_cancel ;;
    *)
        echo "uso: $0 [menu|wifi|bt|bt-on|bt-off|bt-pair|bt-forget|celular|cancel]" >&2
        exit 1
        ;;
esac

nav_run