#!/bin/bash
# cellsh starts this for a new setpoint that the rules let in, with the name
# of the cell that asked. What came, such as {"celsius":21}, is the input.
read -r wanted
celsius=${wanted//[!0-9]/}
echo "$celsius" > /setpoint
echo "$1 wants $celsius degrees" >> /changes
echo '{"ok":true}'
