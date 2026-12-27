# Hello world with kubectl

One cell, `viewer`, that can look at a Kubernetes cluster. It can change nothing there, and it never sees your login.

You need a cluster, and a kubeconfig for it in `~/.kube/config`. For a first try, take one that is only for tests,
such as one made with [kind](https://kind.sigs.k8s.io).

## Say which cluster

1. Look up the address. This only reads your file, and asks the cluster nothing:

       kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}'

2. Write it in place of `https://192.0.2.1:6443`, in `viewer/common.rules` and in `viewer/config`.
3. If your kubeconfig has several clusters, add `context: NAME` below `kubeconfig` in `cells.yaml`. Otherwise it is
   the current one.

## Start

    cd examples/hello-kubectl
    cellsh up -d

Before you say yes, it shows which file the login comes from and which address it is sent to. Look at both. Then:

    cellsh k8s-viewer -c 'kubectl get nodes'
    cellsh k8s-viewer -c 'kubectl get pods -A'

Stop it with `cellsh down`.

## Ask the agent

Write the address of your model in `viewer/agent.toml` and in `viewer/common.rules`, and its name in `viewer/agent.toml`.
**What the agent reads in the cluster is sent to that model**, so take one whose owner you trust. Then run
`cellsh up -d` again, and:

    cellsh k8s-viewer -a "Check the status of the cluster. Is anything wrong?"
    cellsh k8s-viewer -a "Which pods have restarted, and why?"
    cellsh k8s-viewer -a "What happened in the cluster in the last hour?"
    cellsh k8s-viewer -a "Every hour, write to /status.md which pods do not run. Plan it with cron."

`cellsh k8s-viewer -a` without a task lets you talk with it.

## Try something that is not allowed

    $ cellsh k8s-viewer -c 'kubectl delete pod web-1'
    error: `kubectl delete` can change the cluster, and kubectl is read-only here. Nothing was sent

The program says no first. If another program in the cell tried, the rules would stop it: `never POST or PUT or PATCH
or DELETE` in `viewer/common.rules` holds for all of them.

## What to look at

| File                  | What it is                                                                       |
|-----------------------|----------------------------------------------------------------------------------|
| `cells.yaml`          | the cell, and the path to your login. The login itself is not in this folder      |
| `viewer/common.rules` | the address, which login belongs to it, and the promise that nothing is changed   |
| `viewer/config`       | tells kubectl the address. It has no login                                       |
| `viewer/agent.toml`   | which model the agent uses                                                       |

`kubectl` in the list of rules means the ones that come with the program. They leave out secrets. Config maps and
logs can be read, and can have passwords in them. If yours do, do not let the agent see them. The README of
[kubectl](https://github.com/styrops/kubectl#what-it-can-do) says how to leave them out.

If the kubeconfig starts another program to log in, as those of some clouds do, use the token of a service account
instead. See [Secrets](https://github.com/styrops/cellsh/blob/main/docs/UP.md#secrets).
