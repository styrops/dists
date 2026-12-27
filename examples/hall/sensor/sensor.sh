#!/bin/bash
# Stands for a real sensor. The hall slowly becomes as warm as the pump makes it.
celsius=16
while true; do
    status=$(wget -qO- cell://pump/status)
    setpoint=${status//[!0-9]/}
    if [ -n "$setpoint" ]; then
        ((celsius < setpoint)) && ((celsius++))
        ((celsius > setpoint)) && ((celsius--))
    fi
    mailbox set temperature "{\"celsius\":$celsius}"
    sleep 3
done
