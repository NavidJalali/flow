# Creating objects

**Why:** flow can delete anything but create nothing. A quick namespace or
deployment should not need another terminal or any YAML.

**What:** `a` creates something of the type on screen, or offers a menu where that
type has no form.

- Forms: namespace, deployment, service (for a deployment), config map (a name,
  then the editor). `x` on a deployment opens the service form filled in.
- `ctrl-e` in a form opens it as YAML instead. A plain `e` has to type an "e".
- Anything else is YAML from a skeleton of its type, in `$EDITOR`.
- YAML is tried on the cluster and its objects listed before `y` creates them.
- A form makes one object, which the cluster takes or refuses whole, so it is not
  tried first. A refusal shows in the form, which keeps what was typed.
- Always `kubectl create`, never `apply`: nothing that exists is overwritten.
- After a namespace, enter switches to it. After a workload, its rollout shows.

**Approaches:** forms only (covers little), editor only (YAML for a namespace), or
short forms with a way out to YAML. The last was picked.

**Not now:** forms for stateful sets, ingresses, secrets.
