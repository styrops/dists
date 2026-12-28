# dists

Everything of [cellsh](https://github.com/styrops/cellsh) in one file: the shell and its cells, with these programs
in each cell from the beginning.

| Program | What it is |
|---|---|
| the [programs of cellsh](https://github.com/styrops/cellsh/blob/main/docs/REFERENCE.md#what-works) | `ls`, `grep`, `rg`, `vim`, `wget`, `systemctl`, `cell` and others |
| [`agent`](https://github.com/styrops/agent) | an agent that works in the cell |
| [`kubectl`](https://github.com/styrops/kubectl) | looks at a Kubernetes cluster, and changes nothing |
| [`python`](https://github.com/styrops/python) | Python with its standard library, and a module for requests to other cells |

Being there gives a program no rights. The agent reaches no model, kubectl no cluster and Python nothing outside of
its cell until you write a rule for it.

## Install

You need Linux or macOS, Rust 1.98 or later from [rustup.rs](https://rustup.rs), `git`, `curl`, `make`, `patch` and a C
compiler. The first build takes some minutes, and 2.5 GB of disk.

    rustup target add wasm32-wasip1
    git clone --recurse-submodules https://github.com/styrops/dists
    cd dists
    make install

This puts one file in `~/.local/bin`, which has to be on your path. `make install PREFIX=/usr/local` takes another
place. The folder is not needed afterwards. On a Mac, see [below](#on-a-mac) first.

    cellsh new work
    cellsh work

To let [services](https://github.com/styrops/cellsh/blob/main/docs/SERVICES.md),
[schedules](https://github.com/styrops/cellsh/blob/main/docs/SCHEDULES.md) and
[networks](https://github.com/styrops/cellsh/blob/main/docs/NETWORKS.md) start with the computer, run this once:

    make start
    loginctl enable-linger      # only on Linux

### On a Mac

It was tried on macOS 27 with Apple silicon.

1. Get the compiler, `git`, `make` and the rest from Apple:

       xcode-select --install

2. Install Rust from [rustup.rs](https://rustup.rs). The one of Homebrew cannot build WebAssembly programs. If you have
   both, `which cargo` should show the one in `~/.cargo/bin`.
3. Install as above, and put `~/.local/bin` on your path. In zsh, which is the usual shell of a Mac:

       echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc

   and open a new terminal.
4. **If your model or machine is on another computer in your network**, macOS has to allow it. It may ask the first time.
   Otherwise, turn on your terminal in System Settings > Privacy & Security > Local Network, and open it again. Without
   it, the agent says `no answer from the engine`, and `cellsh log work` says `No route to host`, although `curl`
   reaches it.

   **In tmux** macOS may refuse this without asking, and show nothing to turn on. Then use a window without tmux. Cells
   that were started in tmux stay blocked, so end them with `cellsh down` and start them again there.

`make start` writes two files for launchd in `~/Library/LaunchAgents`, which count from your next login on.

## An agent

    cellsh work -a

The first time it writes an example of its settings and says what to do. `agent rules` in the cell prints the
rules that let it reach the model. See [agent](https://github.com/styrops/agent#start).

Then you can also give it one task from outside:

    cellsh work -a "Which programs are here, and what can you do with them?"

## Another cell like it

    cellsh new pump --like work

The new cell has the settings of `work`, such as `/etc/agent.toml`, and its rules when you say yes to them. It
has a memory of its own.

## Examples

The folder [`examples`](examples) has a README for each. Begin with `hello-python`, which needs no model:

    cd examples/hello-python
    cellsh up -d
    cellsh hello-asker -c /hello.py
    cellsh down

And two short tutorials, with what to ask the agent:

- [Services](tutorials/SERVICES.md): something that runs all the time
- [Cron](tutorials/CRON.md): something that runs at certain times

## A whole network at once

One file can describe several cells, and one command brings them up. There is an example with an agent, a heat pump
and a sensor, where scripts stand for the machines. Write in `keeper/agent.toml` and `keeper/common.rules` where your
model is, and then:

    cd examples/hall
    cellsh up -d
    cellsh ps
    cellsh hall-keeper -a "The hall is too cold. Make it 21 degrees, and tell me when it is."
    cellsh down

Without `-d`, `cellsh up` stays and shows what all of them do, until you press Ctrl-C.

The file can also say where your kubeconfig is, so a cell can look at a cluster without seeing the login. See
[Many cells from one file](https://github.com/styrops/cellsh/blob/main/docs/UP.md).

## Several agents

In `examples/hall-multiagent`, three agents share the work, each with its own rights and memory:

| Agent     | What it does                             | What its rules let it reach          |
|-----------|------------------------------------------|--------------------------------------|
| `lead`    | talks with you, and asks the other two   | only the other two agents            |
| `climate` | looks after the temperature              | the sensor and the heat pump         |
| `energy`  | knows what electricity costs             | the price and the pump, only to read |

So whatever the agents say to each other, only `climate` can set the heat pump, and only from 15 to 23 degrees. Write
in `shared/agent.toml` and `shared/common.rules` where your model is. All three use those files. Then:

    cd examples/hall-multiagent
    cellsh up

and in another terminal:

    cellsh team-lead -a "It is cold in the hall. Make it comfortable, but do not waste money."

The first terminal shows how they ask each other, and what each of them does. `cellsh up --verbose` shows all that they
say and think. What the part of each agent is, you write as its `prompt` in `cells.yaml`.

## An agent that writes a regulator

In `examples/hall-pid`, an agent develops a PID regulator in Python for a heat pump, tests it against a simulation, and
leaves it running as a service. From then on the script works alone, without the agent and without a model. Write in
`regulator/agent.toml` and `regulator/common.rules` where your model is. Then:

    cd examples/hall-pid
    cellsh up

and in another terminal:

    cellsh pid-regulator -a "Develop a PID regulator that keeps the hall at 21 degrees. Test and tune it, and then let it run as a service."

We tried it twice with a local model. It took 7 minutes, and the second time more than 9, since its first regulator made
the temperature swing and it had to tune again. Look at what it made, and stop it:

    cellsh pid-regulator -c 'systemctl list-units; ls /'
    cellsh down

**Do not trust the regulator, trust the limits.** An agent can write a bad one, so these are outside of its reach:

- The rules of both cells let through a power from 0 to 60 percent, and nothing else.
- The pump changes by at most 5 percent in a second.
- If the pump hears nothing for 30 seconds, it goes to a safe power by itself.

Hall and pump are simulated here. A real machine also needs its own safety functions, which work without cellsh.

## A cluster

`examples/hello-kubectl` does this with one file. For a cell that you have already:

1. Give your login to cellsh. It never comes into a cell. See [kubectl](https://github.com/styrops/kubectl#start).
2. Say in `common.rules` of the cell which cluster it is, with `site cluster` and `login cluster`, and run
   `cellsh rules apply work`.
3. Look at the rules that come with kubectl, and accept them:

       cellsh rules add work kubectl

4. Write the address of the cluster in `/.kube/config` in the cell.

## Update

    git pull
    git submodule update
    make install
    cellsh upgrade work

The last line gives a cell the new programs. Do it for each. Sessions and services that run go on with the old
ones until they end.

A cell where the agent or kubectl was installed as a package has to lose that first. cellsh says so, and which
commands to use. Your files, rules and the memory of the agent stay.

## Smaller ones

    make install PROGRAMS=              # only cellsh
    make install PROGRAMS=agent         # without kubectl and python

## For those who work on it

The folders `cellsh`, `agent`, `kubectl` and `python` are git submodules, so each version of this repository means exact
versions of those. `VERSION` is the version of all together.

    make versions     # which ones they are
    make update       # take the newest of each
    make test         # try each by itself, and then all together

If `make test` went well, commit the new versions here. The programs are in a signed bank inside of the file. The
build signs it with your key in `~/.config/cellsh/key`, and makes one if there is none. `KEY=FILE` takes another.

To add a program, make its repository a submodule. It needs `make build`, which makes
`target/wasm32-wasip1/release/NAME.wasm`, and can have `package/NAME.rules`. Then add its name to `PROGRAMS` in the
`Makefile`.

## Not built yet

- files to download, so that nobody has to build it
- a build for a Raspberry Pi that was tried on one

MIT license.
