#!/bin/bash
# Stands for a real heat pump, which would be asked over its own interface.
[ -e /setpoint ] || echo 18 > /setpoint
while true; do
    mailbox set status "{\"setpoint\":$(cat /setpoint)}"
    sleep 2
done
