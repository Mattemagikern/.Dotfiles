#!/bin/sh
bat=/sys/class/power_supply/BAT0
level=none

while true; do
    capacity=$(cat "$bat/capacity" 2>/dev/null)
    status=$(cat "$bat/status" 2>/dev/null)

    if [ -n "$capacity" ]; then
        if [ "$status" = "Discharging" ]; then
            if [ "$capacity" -le 15 ] && [ "$level" != critical ]; then
                notify-send -u critical -i battery-caution "Battery critical" "${capacity}% remaining, plug in now"
                level=critical
            elif [ "$capacity" -le 30 ] && [ "$level" = none ]; then
                notify-send -u normal -i battery-low "Battery low" "${capacity}% remaining"
                level=low
            fi
        else
            level=none
        fi
    fi

    sleep 60
done
