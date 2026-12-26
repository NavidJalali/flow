# flow

A terminal UI for Kubernetes. It runs your own `kubectl`, so your kubeconfig and
logins work as they are.

![Pods grouped by app, with their health, CPU, memory and restarts](docs/pods.png)

- Browse, search and filter any resource type, live
- See one namespace, or press `0` for all of them at once
- Follow logs, with JSON and stack traces made readable
- See a pod's CPU and memory against its limits (needs a metrics server)
- Open a shell, forward ports, view YAML, describe
- See what each version of a workload changed, roll back to one, and undo that
- Edit anything in your `$EDITOR`, and see what it would change before it is saved
- Change an image, restart and scale, and watch a rollout until it is done
- Create a namespace, deployment, service or config map from a short form, and
  anything else from YAML
- Delete anything, and see first what goes with it and what may bring it back

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/NavidJalali/flow/main/install.sh | sh
```

This installs to `~/.local/bin`; set `$FLOW_INSTALL_DIR` to change that. You need
`kubectl`, and macOS 15+ (Apple silicon) or Linux (x86-64 or arm64, glibc 2.34+).

Run `flow` to start and `flow update` to upgrade. Press `space` for what you can
do with the selected item, and `?` for the keys.

## Develop

flow is written in [Blood](https://github.com/anomalyco/blood) 🩸.

```sh
blood build flow.main -o ./flow
blood check && blood test
FLOW_KUBECTL=testdata/fake-kubectl ./flow   # try it without a cluster
```
