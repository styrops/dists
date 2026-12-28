#!/bin/sh
# Tries the finished file alone in an empty folder, with cells of its own.
# usage: tests/together.sh CELLSH
set -eu
[ $# -eq 1 ] || { sed -n 's/^# usage/usage/p' "$0" >&2; exit 2; }

# Short, since macOS wants less than 104 characters in the name of a socket.
folder=$(mktemp -d /tmp/cellsh.XXXXXX)
cp "$1" "$folder/cellsh"
cp -r "$(dirname "$0")/../examples" "$folder/examples"
mkdir -m 700 "$folder/run"
export XDG_DATA_HOME="$folder/data" XDG_CONFIG_HOME="$folder/config" XDG_RUNTIME_DIR="$folder/run"
cellsh() { "$folder/cellsh" "$@" < /dev/null; }
end() {
    cellsh stop work > "$folder/log" 2>&1 || true
    cellsh network stop > "$folder/log" 2>&1 || true
    rm -rf "$folder"
}
trap end EXIT

# shows WHAT COMMAND...: the command says that.
shows() {
    what=$1
    shift
    said=$("$@" 2>&1) || true
    case $said in
        *"$what"*) echo "ok  $*" ;;
        *) printf 'failed: %s\nIt should say: %s\nIt said: %s\n' "$*" "$what" "$said"; exit 1 ;;
    esac
}

shows "Made the cell work" cellsh new work
for program in ls cell systemctl $PROGRAMS; do
    shows "/bin/$program" cellsh work -c "ls /bin/$program"
done
for program in $PROGRAMS; do
    case $program in
        agent) shows "usage: agent" cellsh work -c "agent help" ;;
        kubectl)
            shows "Client Version" cellsh work -c "kubectl version --client"
            shows "do not fit here yet" cellsh rules add work kubectl
            printf 'site cluster http://127.0.0.1:1\n  local\n' > "$XDG_DATA_HOME/cellsh/cells/work/rules/common.rules"
            shows "count from now on" cellsh rules apply work
            shows "The rules are in" cellsh rules add work kubectl --yes
            ;;
        python) shows "[2, 4]" cellsh work -c "echo 'print([2, 4])' | python3" ;;
    esac
done
shows "" cellsh work -c "mkdir -p /etc/systemd/system; printf '[Service]\nExecStart=sleep infinity\n' > /etc/systemd/system/a.service"
shows "it runs" cellsh work -c "systemctl start a; systemctl is-active a && echo it runs"
shows "The services are off" cellsh stop work
shows "has the programs of" cellsh upgrade work
case " $PROGRAMS " in
    *" agent "*)
        cd "$folder/examples/hall"
        shows "All cells are up" cellsh up -d --yes
        shows "Everything is as it should be" cellsh up -d
        # The hall becomes warmer, so the three cells reach each other.
        shows "true" cellsh hall-keeper -c 'for i in {1..20}; do
            case $(wget -qO- cell://sensor/temperature) in *18*) echo true; break;; esac; sleep 1; done'
        shows "hall-pump is down" cellsh down
        # Its agents need a model to say anything, but all of them can wait for messages.
        cd "$folder/examples/hall-multiagent"
        shows "All cells are up" cellsh up -d --yes
        shows "agent  active" cellsh ps
        shows "is down" cellsh down
        ;;
esac
case " $PROGRAMS " in
    *" agent "*" python "*)
        cd "$folder/examples/hall-pid"
        shows "All cells are up" cellsh up -d --yes
        # The pump gives what a script asks for, and the hall is measured.
        shows "it works" cellsh pid-regulator -c 'python -c "
import cellsh, time
for _ in range(60):
    try:
        cellsh.put(\"cell://pump/power\", {\"percent\": 30.5})
        if cellsh.get(\"cell://pump/status\")[\"percent\"] == 30.5 and cellsh.get(\"cell://hall/temperature\"):
            print(\"it works\")
            break
    except cellsh.Refused:
        pass
    time.sleep(1)"'
        shows "is down" cellsh down
        ;;
esac
case " $PROGRAMS " in
    *" python "*)
        cd "$folder/examples/hello-python"
        shows "All cells are up" cellsh up -d --yes
        shows "Hello from another cell!" cellsh hello-asker -c 'for i in {1..20}; do /hello.py && break; sleep 1; done'
        shows "PermissionError" cellsh hello-asker -c 'python -c "import cellsh; cellsh.get(\"https://example.com/\")"'
        shows "is down" cellsh down
        ;;
esac
case " $PROGRAMS " in
    *" kubectl "*)
        # Only looks at the files, with a login that is made up. Nothing is asked of any cluster.
        cd "$folder/examples/hello-kubectl"
        mkdir -p "$folder/home/.kube"
        sed 's/^    cluster: main/&\n    user: me/' viewer/config > "$folder/home/.kube/config"
        printf 'users:\n- name: me\n  user:\n    token: made-up\n' >> "$folder/home/.kube/config"
        HOME="$folder/home" shows "https://192.0.2.1:6443" cellsh up --check
        ;;
esac
echo "All programs work together."
