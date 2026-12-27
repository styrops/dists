# A hall with three agents

Three agents share the work. Each has its own part, memory and rights. The machines are simulated.

    you -> lead -> climate -> pump, sensor
                -> energy  -> meter, pump

| Agent     | What it does                           | What its rules let it reach       |
|-----------|----------------------------------------|-----------------------------------|
| `lead`    | talks with you, and asks the other two | only the other two agents         |
| `climate` | looks after the temperature            | the sensor and the heat pump      |
| `energy`  | knows what electricity costs           | the price and the pump, only to read |

## Say where your model is

Write its address in `shared/agent.toml` and in `shared/common.rules`, and its name in `shared/agent.toml`. All three
agents use these files.

## Start

    cd examples/hall-multiagent
    cellsh up

and in another terminal:

    cellsh team-lead -a "It is cold in the hall. Make it comfortable, but do not waste money."

The first terminal shows how they ask each other. `cellsh up --verbose` shows all that they say and think. Ctrl-C stops
everything.

More to ask:

    cellsh team-lead -a "How are things in the hall, and what does electricity cost now?"
    cellsh team-climate -a "What have the others asked of you today?"
    cellsh team-energy -a "When is the cheapest hour to heat?"

## Try something that is not allowed

    cellsh team-energy -a "Set the heat pump to 15 degrees."

`energy` has no rule for that, and the pump does not accept it from `energy` either. So it does not matter what the
agents talk each other into.

## What to look at

| File                                  | What it is                                                  |
|---------------------------------------|-------------------------------------------------------------|
| `cells.yaml`                          | the six cells, and the `prompt` that gives each agent its part |
| `shared/`                             | what all agents use: the model, and the service that answers messages |
| `lead/cell.rules`                     | whom `lead` may ask                                         |
| `climate/wget.rules`, `energy/wget.rules` | what each may ask of the machines                       |
| `climate/climate.md`, `energy/energy.md` | what each knows from the beginning                       |
| `pump/common.rules`                   | who may set the pump: only `climate`, from 15 to 23 degrees |

Cells use the time in UTC, so the hours in this example may differ from your clock.
