# Tutorial: services

A service is a command that runs in a cell all the time, also when nobody is there. In this tutorial the agent makes one
that watches a temperature. Then you make one yourself.

It takes about 10 minutes, and uses the example [`hall`](../examples/hall). Say there where your model is, as its README
says, and start it:

    cd examples/hall
    cellsh up -d

## With the agent

**1. Let it make one.**

    cellsh hall-keeper -a "Make a service called watch that reads the temperature in the hall every 10 seconds, and writes a line to its journal each time that it has changed."

It writes a script and a small file that makes a service of it, starts it and looks whether it runs. Then the agent is
done, but the service goes on. It needs no model.

**2. Give it something to see.**

    cellsh hall-keeper -a "Set the heat pump to 16 degrees, wait a minute, and show me what watch wrote."

    2026-12-27T13:09:08Z watch: hall temperature changed from 18 °C to 17 °C
    2026-12-27T13:09:18Z watch: hall temperature changed from 17 °C to 16 °C

**3. Change it.**

    cellsh hall-keeper -a "Let watch also write a warning when it is colder than 18 degrees."

**4. Ask how it goes.**

    cellsh hall-keeper -a "How is the service watch doing? Show me its last lines."

**5. Take it away.**

    cellsh hall-keeper -a "Stop the service watch and remove it."

More to ask:

- "Which services run here, and what does each of them do?"
- "The service watch has failed. Find out why, and repair it."
- "Let watch start again by itself if it fails."

## By yourself

Go to the cell with `cellsh hall-keeper`. First the script. Type `vim /tick.sh` and write:

    #!/bin/bash
    while true; do
        echo "it is $(date)"
        sleep 10
    done

Then `mkdir -p /etc/systemd/system`, and `vim /etc/systemd/system/tick.service`:

    [Unit]
    Description=Tells the time

    [Service]
    ExecStart=/tick.sh
    Restart=on-failure

    [Install]
    WantedBy=multi-user.target

Start it, and look at it:

    systemctl enable --now tick
    systemctl status tick
    journalctl -u tick -n 5

And end it:

    systemctl disable --now tick

## From outside

You always have the last word, whatever the agent has started:

    cellsh services hall-keeper             # what runs
    cellsh services hall-keeper log watch   # what it wrote
    cellsh services hall-keeper off         # end all, and let none start
    cellsh services hall-keeper on

When you are done with the example: `cellsh down`.

## Good to know

- **A service can do no more than the rules of its cell allow**, as any other program there.
- **5 services** can run in a cell.
- **After a restart of the computer** they start again if you ran `make start` once. See the [README](../README.md#install).

All settings are in [Services](https://github.com/styrops/cellsh/blob/main/docs/SERVICES.md). For something that should
happen at certain times instead, go on with [cron](CRON.md).
