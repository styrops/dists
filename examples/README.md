# Examples

Each folder is a network of cells that `cellsh up` makes. Install cellsh first, as in the [README](../README.md#install).

| Example                                | What it shows                                                | It needs      |
|----------------------------------------|--------------------------------------------------------------|---------------|
| [`hello-python`](hello-python)         | two cells and two small scripts. Begin here                  | nothing. A model for the agent |
| [`hello-kubectl`](hello-kubectl)       | a cell that looks at a Kubernetes cluster and changes nothing | a cluster. A model for the agent |
| [`hall`](hall)                         | an agent that looks after a heat pump                        | a model       |
| [`hall-multiagent`](hall-multiagent)   | three agents that share the work, each with its own rights   | a model       |
| [`hall-pid`](hall-pid)                 | an agent that develops a regulator and leaves it running     | a model       |

The machines are simulated by small scripts, so nothing real is set.

In each folder, `cells.yaml` says which cells there are, and there is a folder for each cell with its files and rules.

    cellsh up             # make the cells, and show what they do until Ctrl-C
    cellsh up -d          # the same in the background
    cellsh up --check     # only say what it would do
    cellsh ps             # what runs
    cellsh down           # stop. The cells and their files stay

## The agent

`-a` takes you to the agent of a cell. With a task it does that and ends:

    cellsh hall-keeper -a "Is it warm enough in the hall?"
    cellsh hall-keeper -a

It can also leave something running that needs no model. See the tutorials for [services](../tutorials/SERVICES.md) and
[jobs at certain times](../tutorials/CRON.md).

## The model

An agent needs a model with an OpenAI-compatible address, such as one from vLLM. Write the address in two files, which the
README of the example names:

- `agent.toml` tells the agent where the model is and what it is called
- `common.rules` lets the cell reach that address

If they are not the same, the agent says that this is not allowed. See
[agent](https://github.com/styrops/agent#start) for other kinds of models, and for those that need a key.
