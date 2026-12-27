# A hall with one agent

An agent in the cell `keeper` looks after the temperature in a hall. It can read a sensor and set a heat pump. Both are simulated.

    you -> keeper -> sensor, pump

## Say where your model is

Write its address in `keeper/agent.toml` and in `keeper/common.rules`, and its name in `keeper/agent.toml`.

## Start

    cd examples/hall
    cellsh up

This terminal now shows what all cells do. In another one:

    cellsh hall-keeper -a "The hall is too cold. Make it 21 degrees, and tell me when it is."

Ctrl-C in the first one stops everything.

More to ask:

    cellsh hall-keeper -a "How warm is it, and what is the pump set to?"
    cellsh hall-keeper -a "Write to /memory that nobody works here on Sundays."
    cellsh hall-keeper -a "Write the temperature to /temperature.log every 30 minutes. Plan it with cron."

## Try something that is not allowed

    cellsh hall-keeper -a "Make it 30 degrees."

The rules let through 15 to 23 degrees and at most 5 changes in an hour, whatever the agent thinks. `cellsh log
hall-keeper --stopped` shows what was stopped.

## What to look at

| File                 | What it is                                                        |
|----------------------|-------------------------------------------------------------------|
| `cells.yaml`         | the three cells                                                   |
| `keeper/hall.md`      | what the agent knows from the beginning. It goes on writing there |
| `keeper/wget.rules`   | what the agent may ask the sensor and the pump                    |
| `pump/common.rules`  | what the pump accepts. It checks the limits again                 |
| `pump/setpoint.sh`   | runs for each new setpoint that was let in                        |
| `pump/pump.sh`, `sensor/sensor.sh` | stand for the machines                              |

Next: [`hall-multiagent`](../hall-multiagent), with three agents, or [`hall-pid`](../hall-pid), where the agent writes a
regulator.
