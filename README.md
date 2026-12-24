# flow

A small terminal Kubernetes manager. It drives your own `kubectl`, so your
kubeconfig and login helpers work unchanged and flow never handles credentials.

![Pods grouped by app, with their health, CPU, memory and restarts](docs/pods.png)

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/NavidJalali/flow/main/install.sh | sh
```

It goes in `~/.local/bin`, or in `$FLOW_INSTALL_DIR`. It needs `kubectl`, and
runs on macOS 15+ (Apple silicon) and Linux (x86-64 or arm64, glibc 2.34+).

`flow update` installs the latest version over the one you have.

## Build

```sh
blood build flow.main -o ./flow && ./flow
```

To try it without a cluster, from this folder:

```sh
FLOW_KUBECTL=testdata/fake-kubectl ./flow
```

## Finding things

Every list starts with everything shown. You narrow it from there, in any
combination, and a line above the list always says how.

| Key | Does |
|---|---|
| `/` | fuzzy search over every column; all the words must match |
| `f` | filter by health, app, restarts or memory limit; tick as many as you like |
| `o` | sort by a column; choose the same one again to reverse |
| `b` | group pods by app; `enter` on a heading folds it |
| `esc` | take away the newest of these, then go back |

Each list keeps its search, filters, order and grouping until flow exits.

Health is flow's reading of the status: `✖` failing, `▲` starting, `●` healthy,
`○` finished, `?` unknown. A running pod that is not fully ready counts as
starting.

## Keys

Contexts, namespaces and pods are all lists that work the same way.

| Key | Does |
|---|---|
| `:` | go to any resource type the cluster has, custom ones too: search by name, short name or API group |
| `:ns <name>` | switch namespace by name, if you may not list them |
| `space` | what can be done with the selected item |
| `enter` | use a context or namespace; open a workload's pods; follow a pod's logs |
| `s` | open a shell in a pod |
| `p` | forward a port of a pod, deployment, stateful set or service |
| `P` | the forwards: see how they are, stop them |
| `v` | a pod's vitals |
| `y` | view YAML |
| `D` | describe anything but a context: what `kubectl describe` says, with its events |
| `d` | delete a pod |
| `r` / `s` | restart / scale a deployment or stateful set |
| `t` | themes |
| `i` | show or hide details, on terminals at least 140 columns wide |
| `c` `n` `1` `2` `3`, `tab` | contexts, namespaces, pods, deployments, stateful sets |
| `j` `k` `g` `G` | move |
| `?` | help |
| `q`, `ctrl-c` | quit |

`:` finds any type by name, short name or API group:

![Searching the resource types for cert](docs/goto.png)

Delete, restart and scale always ask first. The list follows the
cluster as it changes, through `kubectl get --watch`. Where watching is not allowed, or
the list has no names to tell its rows apart, it is read again every two seconds.

The namespace you pick is remembered for each context, in
`~/.local/state/flow/namespaces` (or under `$XDG_STATE_HOME`). flow starts on
`kubectl`'s current context.

## Vitals

![The vitals of a crash looping pod: use against limits, graphs and containers](docs/vitals.png)

Pods show the CPU and memory they use against their limits. `v` opens one pod:
requests, limits, graphs, each container with its restarts and last exit, and
its storage limits and volume claims.

- Colours go by the container closest to its own limit, since that is the one
  Kubernetes kills. Memory warns at 75% and alarms at 90%.
- `–` means not known or not set; it is never a zero.
- `o` sorts by CPU or memory, the largest first. `f` finds pods near their memory
  limit, or without one.
- flow measures every 15 seconds, on its own thread, while pods are on screen.
  This needs a metrics server in the cluster. Graphs cover the last half hour at
  most, from when flow first saw the pod.
- Live disk and network use are not shown: they need access to node statistics.

## Shell

`s` on a pod gives your terminal to `kubectl exec` until you leave the shell, then
flow is back where it was. It opens bash if the container has it, and sh if not.
With several containers, you choose one first. ctrl-c gives up
while kubectl is looking for the pod; after that kubectl takes every key for the
shell, so a node that does not answer has to time out. If the shell does not open, kubectl's reason stays on screen until you
press enter; an image without sh has no shell to open.

## Port forwarding

`p` asks for two ports: the one on this computer and the one to reach. They are
filled in from the ports the object declares; `↑` `↓` go through those, `tab`
changes field, and typing replaces what is there. Ports below 1024 get a local one
8000 higher, such as 8080 for 80.

- Forwards run in the background, whatever list, namespace or context you go to.
  The header counts them, as in `⇄ 2`.
- Only this computer can connect to them, at `127.0.0.1`.
- kubectl forwards to one pod, also for a workload or service. When that pod goes
  away the forward fails, and is not started again. `P` tells why; `d` there
  stops a forward, or removes a failed one.
- They all stop when flow does, however it ends.

## Describe

`D` shows what `kubectl describe` says about the selected item. Its events come
last; `e` jumps to them, and warnings stand out. Long lines are wrapped, so an
event's message is never cut. It is read once: leave and press `D` again for a
newer one.

## Themes

![The theme menu, in Tokyo Night Storm](docs/themes.png)

`t` opens the themes and shows each one as you move to it; `enter` keeps it and
`esc` goes back. The choice is remembered in `~/.local/state/flow/theme`.

Blood is flow's own, and the default. The others are Tokyo Night and its Storm, Gruvbox, Cobalt2,
Palenight, Dracula, Catppuccin, Nord, One Dark, Monokai, Rosé Pine, Kanagawa,
Everforest and Solarized, with light versions of Gruvbox, Solarized and
Catppuccin. They need a terminal with at least 256 colours.

## Logs

![A pod's log, with levels, fields and a folded stack trace](docs/logs.png)

`enter` on a pod follows the log of its default container. `c` picks another one,
also init, sidecar and debug containers, and `p` shows how the container's
previous run ended. In a pod with several containers, the one on screen is always
named above the log. Each entry is one
row: its time, level and message, then its other fields. JSON, `key=value`,
Kubernetes and plain text logs are understood; other lines are shown as they
came. Stack traces fold into their entry, marked `+3 lines`.

| Key | Does |
|---|---|
| `enter` | open an entry: every field, nested JSON laid out, the whole trace |
| `/` | search the full text, including folded lines; all the words must match |
| `f` | show only some levels |
| `p` | the container's previous run, and back; it is over, so it does not follow |
| `c` | choose a container, if the pod has several; starts with its current run |
| `w` | wrap long entries, or cut them |
| `r` | the original text, for copying |
| `j` `k` `space` `g` | move, which pauses |
| `G` | follow again; so does moving past the end |
| `esc` | take away the newest filter, then go back |

Searches and levels stay when changing run or container. The newest 5000 lines are kept, or 32 MB if they are very long. Colour codes are
removed, and a progress bar shows only its last step. kubectl does not say which
lines belong together, so folding goes by how stack traces look.

## Layout

Everything is in the `flow` namespace, apart from `flow.id`; the folders are only for finding things.
Tests sit beside what they test.

| File | Holds |
|---|---|
| `main.blood` | wiring |
| **`app/`** | **state and keys, no I/O** |
| `app/app.blood` | the state, messages, and which screen a key goes to |
| `app/list.blood` | being in a list: selection, moving, pages, actions on a row |
| `app/logs.blood` | being in a log: opening it, its container and run |
| `app/menus.blood` | being in a menu, and carrying out the choice |
| `app/shell.blood` | choosing the container a shell opens in |
| `app/forwards.blood` | the forward dialog and the list of forwards |
| `app/dialogs.blood` | YAML, descriptions, vitals, scaling and confirming |
| `app/menu.blood` | the palette, filter, sort and action menus themselves |
| `app/describe.blood` | what kubectl says about one object: wrapping, events, position |
| `app/memory.blood` | remembers namespaces and the theme between runs |
| **`kube/`** | **kubectl and what it says** |
| `kube/id.blood` | checked types: context, namespace, object, resource, port |
| `kube/kube.blood` | kubectl command lines and output parsing |
| `kube/types.blood` | which resource types a cluster has |
| `kube/worker.blood` | runs kubectl on its own thread |
| `kube/collector.blood` | measures pods on another thread |
| `kube/shell.blood` | gives the terminal to a shell |
| `kube/forward.blood` | keeps the port forwards on another thread |
| `kube/guard.blood` | ends watches, logs and forwards with flow, however it ends |
| `kube/ports.blood` | what can be forwarded to, and its ports |
| `kube/metrics.blood` | what pods use and asked for |
| `kube/containers.blood` | which containers a pod has |
| **`list/`** | **what a list shows** |
| `list/rows.blood` | reads rows into health, ages, counts and apps |
| `list/narrow.blood` | search, filters, order and grouping |
| `list/columns.blood` | which columns a list has and how they fit |
| **`log/`** | **reading logs** |
| `log/stream.blood` | streams a pod's log on another thread |
| `log/line.blood` | reads a log line, whatever its format |
| `log/view.blood` | the log on screen: folding, search, levels, position |
| **`view/`** | **drawing** |
| `view/view.blood` | the frame, YAML and dialogs |
| `view/list.blood` | the list and its details |
| `view/menu.blood` | menus |
| `view/log.blood` | logs |
| `view/forwards.blood` | the forward dialog and list |
| `view/vitals.blood` | a pod's vitals |
| `view/describe.blood` | a description |
| `view/theme.blood` | the themes |

## Develop

```sh
blood test
blood check && blood lint
```
