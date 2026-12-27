#!/bin/bash

if [ -d /sys/class/power_supply/BAT0 ]; then
    echo "Bateria detectada → modo performance"
    cpupower frequency-set -g performance
else
    echo "Sem bateria → modo economia"
    cpupower frequency-set -g powersave
fi
