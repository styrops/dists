# Tutorial: cron

With cron, a cell runs a command at certain times, such as every half hour or each morning. In this tutorial the agent
plans two jobs. One of them starts an agent by itself. Then you plan one from outside.

It takes about 10 minutes, and uses the example [`hall`](../examples/hall). Say there where your model is, as its README
says, and start it:

    cd examples/hall
    cellsh up -d

## With the agent

**1. Let it plan something.**

    cellsh hall-keeper -a "Write the time and the temperature of the hall to /temperature.log every 30 minutes. Plan it with cron."

It writes a script, tries it and plans it. The job goes on without the agent, and needs no model.

**2. Do not wait for half an hour.** You can run a job at once from outside:

    cellsh cron list hall-keeper
    cellsh cron now hall-keeper 1
    cellsh hall-keeper -c 'cat /temperature.log'

    2026-12-27 13:08:50 UTC 18 °C
    2026-12-27 13:08:58 UTC 18 °C

**3. Let a job start an agent.** A script is enough to write down a number. To judge something, a job can ask the model:

    cellsh hall-keeper -a "Every morning at 6, start an agent that reads /temperature.log and adds one sentence about the last day to /report.md. Plan it with cron."
    cellsh cron now hall-keeper 2
    cellsh hall-keeper -c 'cat /report.md'

The last line shows something after some seconds. Each time, this job uses the model, and that can cost money.

**4. Ask what is planned.**

    cellsh hall-keeper -a "What have you planned, and when does it run?"

**5. Take it away.**

    cellsh hall-keeper -a "Drop all jobs that you planned."

More to ask, in a cell that can look at a cluster such as [`hello-kubectl`](../examples/hello-kubectl):

- "Every hour, write to /status.md which pods do not run."
- "Every morning at 7, start an agent that checks the status of the cluster and writes to /report.md what has changed since yesterday."

## By yourself, in the cell

    cellsh hall-keeper

    cron add '*/30 * * * *' '/check.sh >> /check.log'
    cron list
    cron drop 1

The five parts are minute, hour, day of the month, month and day of the week:

| Written          | When                          |
|------------------|-------------------------------|
| `*/30 * * * *`   | every half hour               |
| `0 6 * * *`      | each day at 6                 |
| `0 6 * * mon`    | each Monday at 6              |
| `0 8-17 * * 1-5` | each hour from 8 to 17, Monday to Friday |

A program in a cell can plan 5 jobs, at least 10 minutes apart.

## From outside

What must not depend on the agent, you plan yourself. It cannot see or change these jobs. Write the file `schedule` in the
folder of the cell, which `cellsh list` shows:

    # Look at the hall each hour.
    0 * * * *   agent "Is the hall as warm as it should be? Add one line to /checks.md."
      at most 5 minutes

Then look at it, and let it count:

    cellsh cron check hall-keeper
    cellsh cron apply hall-keeper

You can also end all jobs, those of the agent too:

    cellsh cron off hall-keeper

When you are done with the example: `cellsh down`.

## Good to know

- **The times are those of your computer**, but the clock in a cell shows UTC. So a job for 6 o'clock runs at 6 where you are,
  and what it writes with `date` can be some hours off.
- **What was missed is not done later**, such as when the computer was off.
- **The same job never runs twice at once.** If it still runs, the next one is skipped.
- **After a restart of the computer** the jobs go on if you ran `make start` once. See the [README](../README.md#install).

All of it is in [Schedules](https://github.com/styrops/cellsh/blob/main/docs/SCHEDULES.md). For something that should run
all the time, see [services](SERVICES.md).
