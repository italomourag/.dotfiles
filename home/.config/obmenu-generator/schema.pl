#!/usr/bin/perl

# obmenu-generator - arquivo de esquema (schema)

=for comment

    item:      add an item inside the menu               {item => ["command", "label", "icon"]},
    cat:       add a category inside the menu             {cat => ["name", "label", "icon"]},
    sep:       horizontal line separator                  {sep => undef}, {sep => "label"},
    pipe:      a pipe menu entry                         {pipe => ["command", "label", "icon"]},
    file:      include the content of an XML file        {file => "/path/to/file.xml"},
    raw:       any XML data supported by Openbox          {raw => q(...)},
    beg:       begin of a category                        {beg => ["name", "icon"]},
    end:       end of a category                          {end => undef},
    obgenmenu: generic menu settings                {obgenmenu => ["label", "icon"]},
    exit:      default "Exit" action                     {exit => ["label", "icon"]},

=cut

# NOTA:
#    * Chaves e valores diferenciam maiúsculas de minúsculas. Mantenha todas as chaves em minúsculas.
#    * ICON (ícone) pode ser um caminho direto para um ícone ou um nome de ícone válido.
#    * Nomes de categorias não diferenciam maiúsculas de minúsculas (X-XFCE e x_xfce são equivalentes).

require "$ENV{HOME}/.config/obmenu-generator/config.pl";

## Editor de texto
my $editor = $CONFIG->{editor};

our $SCHEMA = [

    #        COMANDO               RÓTULO                ÍCONE
    #{item => ['gmrun',            'Executar comando',   'system-run']},
    #{sep  => undef},

    # Menu principal de aplicativos
    {beg => ['Arch Linux', 'start-here-archlinux']},
        #        NOME           RÓTULO             ÍCONE
        {cat => ['utility',     'Acessórios',      'applications-utilities']},
        {cat => ['development', 'Desenvolvimento', 'applications-development']},
        #{cat => ['education',  'Educação',        'applications-science']},
        {cat => ['game',        'Jogos',           'applications-games']},
        {cat => ['graphics',    'Gráficos',        'applications-graphics']},
        {cat => ['audiovideo',  'Multimídia',      'applications-multimedia']},
        {cat => ['network',     'Internet',        'applications-internet']},
        {cat => ['office',      'Escritório',      'applications-office']},
        {cat => ['other',       'Outros',          'applications-other']},
        {cat => ['settings',    'Configurações',   'package_settings']},
        {cat => ['system',      'Sistema',         'applications-system']},
    {end => undef},

    #        RÓTULO             ÍCONE
    #{beg => ['Minha categoria', 'cat-icon']},
    #    ... alguns itens ...
    #{end => undef},

    # Conectividade
    {beg => ['Conectividade', 'network-workgroup']},
        {item => ['bash /home/ito/.config/openbox/scripts/connectivity.sh wifi', 'Wi-Fi', 'network-wireless']},
        {beg => ['Bluetooth', 'bluetooth']},
            {item => ['bash /home/ito/.config/openbox/scripts/connectivity.sh bt-on',     'Ligar Bluetooth',      'bluetooth-active']},
            {item => ['bash /home/ito/.config/openbox/scripts/connectivity.sh bt-off',    'Desligar Bluetooth',   'bluetooth-disabled']},
            {item => ['bash /home/ito/.config/openbox/scripts/connectivity.sh bt-pair',   'Parear dispositivo',   'list-add']},
            {item => ['bash /home/ito/.config/openbox/scripts/connectivity.sh bt-forget', 'Esquecer dispositivo', 'edit-delete']},
        {end => undef},
    {end => undef},

    #        COMANDO       RÓTULO   ÍCONE
    #{pipe => ['obbrowser', 'Disco', 'drive-harddisk']},

    ## Configurações avançadas genéricas
    #{sep       => undef},
    #{obgenmenu => ['Configurações do Openbox', 'applications-engineering']},
    #{sep       => undef},

    ## Configurações avançadas personalizadas
    #{sep => undef},
    {beg => ['Openbox', 'openbox']},

        # obmenu-generator
        {beg => ['Obmenu Generator', 'accessories-text-editor']},
            {item => ['obmenu-generator -s -c',    'Gerar static menu',            'accessories-text-editor']},
            {item => ['obmenu-generator -s -i -c', 'Gerar static menu com ícones', 'accessories-text-editor']},
            {sep  => undef},
            {item => ['obmenu-generator -d',       'Atualizar cache',              'view-refresh']},
        {end => undef},

        # Openbox
        {beg => ['Configurações do Openbox', 'openbox']},
            {item => ["$editor ~/.config/openbox/autostart",       'Openbox Autostart',    'text-x-generic']},
            {item => ["$editor ~/.config/openbox/rc.xml",          'Openbox RC',           'text-x-generic']},
            {item => ["$editor ~/.config/openbox/menu.xml",        'Openbox Menu',         'text-x-generic']},
            {item => ['openbox --reconfigure',                     'Reconfigurar Openbox', 'openbox']},
            {item => ['~/.config/openbox/scripts/toggle_theme.sh', 'Claro/Escuro',         'preferences-desktop-theme']},
        {end => undef},

    {end => undef},

    {sep => undef},

    ## Xscreensaver
    #{item => ['xscreensaver-command -lock', 'Bloquear', 'system-lock-screen']},

    # Energia e Sessão
    {item => ['openbox --exit',     'Encerrar Sessão', 'system-log-out']},
    {item => ['systemctl reboot',   'Reiniciar',       'system-reboot']},
    {item => ['systemctl poweroff', 'Desligar',        'system-shut-down']},
]
