# An agent that writes a regulator

An agent develops a PID regulator in Python for a heat pump, tests it against a simulation, and leaves it running as
a service. From then on the script works alone, without the agent and without a model.

    you -> regulator -> hall (the temperature), pump (the power)

Hall and pump are simulated here, and the hall is about 100 times faster than a real one.

## Say where your model is

Write its address in `regulator/agent.toml` and in `regulator/common.rules`, and its name in `regulator/agent.toml`.

## Start

    cd examples/hall-pid
    cellsh up

and in another terminal:

    cellsh pid-regulator -a "Develop a PID regulator that keeps the hall at 21 degrees. Test and tune it, and then let it run as a service."

It takes about 10 minutes, depending on the model. The first regulator may make the temperature swing, and then the agent
tunes it again.

## Look at what it made

    cellsh pid-regulator -c 'systemctl list-units; ls /'

The names of its files are up to the agent. Read them before you would use such a script for something real.

You can also ask about it, or let the agent change it:

    cellsh pid-regulator -a "How well does the regulator work? Look at the last minutes, and answer with numbers."
    cellsh pid-regulator -a "Make it calmer, so that the power changes less."
    cellsh pid-regulator -a "Stop the regulator."

## Do not trust the regulator, trust the limits

These are outside of what the agent can reach:

- The rules of both cells let through a power from 0 to 60 percent, and nothing else.
- The pump changes by at most 5 percent in a second.
- If the pump hears nothing for 30 seconds, it goes to 25 percent by itself.

You can see the last one. Stop the service of the agent, and look at the pump half a minute later:

    cellsh pid-regulator -c 'systemctl stop NAME'
    cellsh pid-regulator -c 'python -c "import cellsh; print(cellsh.get(\"cell://pump/status\"))"'

A real machine also needs its own safety functions, which work without cellsh.

## What to look at

| File                     | What it is                                                   |
|--------------------------|--------------------------------------------------------------|
| `cells.yaml`             | the three cells, and the `prompt` of the agent               |
| `regulator/hall.md`      | what the agent knows about the hall from the beginning       |
| `regulator/python.rules` | what all Python scripts in the cell may do                   |
| `pump/pump.py`           | the pump with its limits                                     |
| `pump/common.rules`      | what the pump accepts                                        |
| `hall/hall.py`           | the hall, with a door that opens now and then                |
