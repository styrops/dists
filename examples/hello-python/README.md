# Hello world in Python

Two cells. `world` runs a small script that says hello, and `asker` has a script that asks for it.

    asker  ->  world

The scripts need no model and no other settings. There is an agent in `asker` too, and only that needs a model.

## Start

    cd examples/hello-python
    cellsh up -d

It shows what each cell may do and asks if that is right. Then ask:

    $ cellsh hello-asker -c /hello.py
    Hello from another cell! I have said this 7 times.

Stop it with `cellsh down`.

## Ask the agent

Write the address of your model in `asker/agent.toml` and in `asker/common.rules`, and its name in `asker/agent.toml`. Then
run `cellsh up -d` again, and:

    cellsh hello-asker -a "What does the world say?"
    cellsh hello-asker -a "Write a Python script /shout.py that prints the greeting in capital letters. Run it and show me what it says."
    cellsh hello-asker -a "Make a service that writes the greeting to its journal every 10 seconds."
    cellsh hello-asker -a "Stop that service and remove it."

`cellsh hello-asker -a` without a task lets you talk with it.

## What to look at

| File                 | What it is                                                     |
|----------------------|----------------------------------------------------------------|
| `cells.yaml`         | the two cells, and which files go where                        |
| `world/world.py`     | says the greeting each second with `cellsh.set`                |
| `world/world.service` | lets that script run all the time                             |
| `world/python.rules` | who may ask for the greeting: only `asker`                     |
| `asker/hello.py`     | asks with `cellsh.get`                                         |
| `asker/python.rules` | what Python in this cell may ask for: only the greeting        |
| `asker/agent.toml`   | which model the agent uses                                     |

## Try something that is not allowed

    $ cellsh hello-asker -c 'python -c "import cellsh; cellsh.get(\"https://example.com/\")"'
    …
    PermissionError: this is not allowed from here

No rule mentions that address, so nothing was sent. `cellsh log hello-asker --stopped` says why.

## Change it

1. Write another text in `world/world.py` here, and run `cellsh up -d` again.
2. Ask again.

If you change the script inside of the cell instead, `cellsh up` leaves it as it is.

Next: [`hall-pid`](../hall-pid), where an agent writes the Python.
