# PROPOSAL — `host/workload`: what a peer runs — a description by hash, an instance under a supervisor, a job that hands back its outputs, and deploying is replacing it

**Status:** DRAFT 1 — 2026-12-08. **A prototype specification: build against it; operation names and fields are
settled by the first two builds of it.** What changed from DRAFT 0: §9. **Amendment 17 — 2026-12-20 (§25), B-575:** what a peer may collect (`GUIDE-GC` §9): an instance is never collected; an ended run is removed whole, its record last; removing a run removes none of PACKAGE's bindings; 19.3's declaration is written. **Amendment 16 — 2026-12-19 (§24):** a group is never a name `app/builds/` binds beside its groups (`provenance`), because a grant over that name would read the group; `WL-41`. **Amendment 15 — 2026-12-18 (§23), B-578:** an input is admitted at a path the apply names (a tree path, or a versioned prefix and a version), never by its name alone; an output is bound under its run; an instance may be grouped, and a run's records go to its group, so a grant writer scopes several principals apart; `WL-37`–`WL-40`. **Amendment 14 — 2026-12-17 (§22):** a run whose payload has exited while its supervisor keeps the outputs is `ending`, never `running`; `starting` already covers laying out inputs; nothing the supervisor does is written into the payload's log; `WL-36`. **Amendment 13 — 2026-12-16 (§21):** a run's live log moves to `host/workload-log/{name}/{id}/log`, so listing runs reads no log; its tags and end record are recorded as the first build chose them; `WL-34`, `WL-35`. **Amendment 12 — 2026-12-16 (§20):** reach is an allowance, `allowances.reach`, absent admits none; `WL-33`. **Amendment 11 — 2026-12-16 (§19):** the live checks (28), the target `EXTENSION-HOST-WORKLOAD` v0.1, and the fold condition. **Amendment 10 — 2026-12-16 (§18):** `apply` admits by *supplied* alone until a member names a path (the readable road is B-578's); a stack names no environment entity. **Amendment 9 — 2026-12-15 (§17):** a caller supplies the description and its stack in `apply`; nothing of the caller's is written to the runner's tree first. **Amendment 8 — 2026-12-15 (§16):** a build step under the stack's own format names no request input; a run carries `isolation` and `instance` into its records and is bound under each input. **Amendment 7 — 2026-12-14 (§15):** what `apply` asks of a grant entry under core `-P` DRAFT 2: the description's payload kind and devices; an entry that admits neither never hides one that does. **Amendment 6 — 2026-12-13 (§14):** an allowance is the grant writer's to fill (`"*"` admits every kind and device; the consent reason is withdrawn); a run's outputs are read under the grants over their paths; `owner` is `author`. **Amendment 2 — 2026-12-10 (§10):** a third lifecycle, `attended`; a grant names the lifecycles it admits; a caller's withdrawal of an attended run ends its request, not the run. **Amendment 3 — 2026-12-11 (§11):** an attended run is seen and heard through the runner that attaches the person, so no port; a port is a binding through the tree; the run record's limit, `given` and `ended_by: "limit"`; Q8's units. **Amendment 4 — 2026-12-11 (§12):** `attended` is retired; two lifecycles; a person reaches a run through a device bound at `apply` (`terminal`, `display`, `input`, `audio`, `picker`); a grant names the devices; detaching is not ending; a native terminal is a spawned process. **Amendment 5 — 2026-12-13 (§13), from the first build (the `job` lifecycle on rootless podman):** payload kinds and devices are `allowances`; the runner half of `offered` lives at `host/workload/offered/{kind}`; a build step names its request and source at `apply`; two refusals get their own code; a terminal on any runner is a process record. PLACEHOLDER (DRAFT 0) 2026-11-20.
**Amendment 1 — 2026-12-05 — placement:** the namespace is **`host/workload/`**, not `system/workload/`
(`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a; register `NS-8`). A workload is a foreign program that acts with the host
account's authority; it fails every one of the guide's §4.0 questions for `system/`, and placing it there would hide
host authority from a reviewer reading a grant. *The file's stem keeps the old name because citers name it.*
**Target:** an extension outside the entity system's own set, owning `host/workload/`, beside the host's platform facts
(`host/platform/`, `PROPOSAL-SYSTEM-DEVICE` Amendment 2).
**Proposes:** the extension; no change to any landed specification.
**Rests on:** core §5–§6 grants · core §3.2 `deliver_to` and `EXTENSION-INBOX` §2.3, §3.3, §4.5 · `EXTENSION-CONTENT` ·
`EXTENSION-SUBSTITUTE` · `EXTENSION-ATTESTATION` · `EXTENSION-REVISION` · `EXTENSION-COMPUTE` §11.1 ·
`EXTENSION-CONTINUATION` · `EXTENSION-ONCE` · `PROPOSAL-SYSTEM-DEVICE` §4, §7, §7a ·
`PROPOSAL-APP-CONVENTION-APPLICATION` (*APPLICATION* below) §5, §5.1, §6, §6.2, §7 · `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM`
(`app/program/port`) · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2, §2.3, §3, §5 · `PROPOSAL-EXTENSION-PACKAGE` (*PACKAGE*) §2,
§2.5, §13-A3, §13-A4 · `PROPOSAL-EXTENSION-BRIDGE-PROCESS-A-HOST-S-PROCESSES-AND-TERMINALS-REACHED-BY-GRANT-AND-A-WORKING-DIRECTORY-IS-NEVER-A-BOUNDARY`
(*the process proposal*) §4.4, §4.5, §5.1 · `PROPOSAL-AN-APPEND-LOG-IS-THE-FEED-INDEX-WRITTEN-ONCE-WITH-A-CUT-AND-AN-END`.
**Drafted beside:** `PROPOSAL-HOST-VM-A-VM-SPEC-IS-RUNNER-AGNOSTIC-A-RUNNER-TRANSLATES-IT-AND-A-VM-STACK-IS-A-SPEC-PLUS-A-COMMAND`
(*the VM draft*: a VM spec by content, a runner that translates it, and a stack that is a spec plus a command) ·
`PROPOSAL-SYSTEM-SCHEDULING-A-JOB-IS-PLACED-BY-COMPOSITION-AND-A-PLAN-RUNS-AS-JOBS` (*the scheduling draft*: placement
and the plan executor, which call `apply`).
**Term:** workload — a payload run by a peer under a supervisor, from a description, as a job or a service
**Term:** job — a workload that runs to completion and hands back its outputs as content
**Term:** service — a workload the supervisor keeps running
**Term:** run — one attempt to run a workload, and the record of it
**Term:** supervisor — the part of a peer that starts a workload's runs, restarts by policy, checks health and stops it
**Term:** driver — the host's means of running a runner (a container runtime, a hypervisor, a WASM runtime); never leaves the host
**Companion:** `EXPLORATION-WORKLOADS-AND-THEIR-DISKS-AN-IMAGE-IS-CONTENT-AN-INSTANCE-OWNS-ITS-STATE-A-VOLUME-IS-A-FOLDER-AND-PLACEMENT-IS-A-COMPOSITION`
§2, §3, §5, §6, which this draft implements.

---

## 1. What it is, and what it is not

**A workload is what a peer runs on someone's behalf**: a **description**, immutable and named by hash, becomes an
**instance** with its status, writable state and runs, which a **supervisor** keeps in the state asked for.

**One description, two lifecycles.** The lifecycle is chosen when the description is applied, never written into it:

- a **job** runs to completion and hands back its outputs as content (§4.4). A build step is a job;
- a **service** is kept running, restarted by policy and replaced by a deployment (§4.3).

One description can be a job on one host and a service on another, and a browser host may run it while a tab is open.

**It is not a process**: nobody restarts a process, and it hands back bytes rather than trees; a native job is started
*as* one (§4.4). **It is not placement**, which is the scheduling draft's; until it exists the person picks the machine.

## 2. The ladder

| step | what it rests on |
|---|---|
| an extension operation | none runs a payload under a lifecycle and hands back trees: **the hole**, filled by §4 |
| a composition a spec describes | deployment: `EXTENSION-SUBSTITUTE` fetch, `apply`, health, rollback (§4.3) · a job's result: `deliver_to`, `EXTENSION-INBOX` §4.5, resuming a waiting chain by §3.3 on `EXTENSION-CONTINUATION` · at-most-once: `system/once:execute` around `apply` · placement, a plan's barrier: the scheduling draft |
| a missing binding | none |
| a record two hosts agree on | the description, the instance and the run (§3); a run mapped onto a build record without a new field (§4.6) |
| the host↔app contract | the ports (§3.4), which a browser host binds as it binds a compute program's |
| the host's choice | the driver; the fleet view |
| a hole | the extension; **how a secret reaches a run** (§6, Q1) |

## 3. The records

### 3.0 One vocabulary with the application convention (register `RT-22`)

| DRAFT 0 | DRAFT 1 | why |
|---|---|---|
| `image` | **`payload`** | one concept, two names (APPLICATION §2.1); *image* implies a block device |
| `engine` | **`payload_kind`**, and a **runner identity** chosen at `apply` (§3.2) | APPLICATION §5's `payload_kind` is the axis `engine` duplicated: *what runs the payload*. A kind names a class; admission needs the particular runner, which for a VM is the runner's record (§3.2). The engine a host uses is its driver and never travels |
| `mounts: [slot]` | **`requests.slots`** | APPLICATION Amendment 5: a slot is an authorization, a mount an attachment; a workload's folder is the former |
| `devices.network` | **`requests.reach`** | APPLICATION §7's reach, reused whole |
| `resources.requests` | **`resources.reserve`** | `requests` is what the person grants (APPLICATION §6). A placement adds this to the host's `reserved` (`PROPOSAL-SYSTEM-DEVICE` §4), and it is named for that sum |
| `devices.console`, `devices.display` (bool) | **`ports`**, with `role` and `shape` | a bool says a display exists; `app/program/port`'s `role` and `shape` say which and how, which selects a driver |

The fifth gap the register names, *no scheduler*, is the scheduling draft's.

### 3.1 The description

```cddl
workload-description = {             ; content-addressed: its hash is its name
  payload_kind: payload-kind,        ; APPLICATION §5: what runs the payload
  payload:      content-hash,        ; what the driver starts, by content: a bundle name where it is files
  ? requires:   [* requirement],     ; APPLICATION §5.1: capabilities of the runner, never the person's
  ? requests:   requests,            ; APPLICATION §6: the supervisor provides `slots` and `reach`
  ? inputs:     [+ io-name],         ; a job's inputs, each bound to a bundle name at apply (§3.3)
  ? outputs:    [+ io-name],         ; a job's outputs, each handed back as a bundle name (§3.3)
  ? ports:      [+ port],            ; §3.4
  ? resources:  { ? reserve: any, ? limit: any },
  ? settings:   any,                 ; never a secret (§6)
  ? health:     { kind: "running" / "exit-zero" / "probe", ? probe: any,
                  ? interval_ms: uint, ? timeout_ms: uint, ? failures: uint },
}
io-name = tstr .regexp "[a-z0-9]+(-[a-z0-9]+)*"
```

- **The description is a build input, a cache key and the thing a person names.**
- **Health is the program's fact; restarting is the supervisor's policy.** `health` says what healthy means and
  stays in the description; `restart` is an `apply` parameter (§4.1). A job's default health is `exit-zero`.
- **Reserve is not a limit.** A placement reads what a workload needs; a limit is a ceiling the workload never sees.
- **[MUST] What the payload states, the description does not restate.** Where a payload kind's document gives the
  payload its own inputs, outputs, reach, ports or resources (a VM stack's mounts, its spec's network and resources; a compute
  program's ports), those fields are absent here and the supervisor reads the payload's. Two homes for one fact disagree.
- **Under a supervisor no person is present** (*replaced by Amendment 2, §10.1: under `job` and `service`; and by Amendment 4, 12.6: only where `picker` is bound*): `files`, `folder_pick` and `opens` are requests it does not provide
  (APPLICATION §6).

### 3.2 The runner

**A runner is what runs a payload, named by content so that admission and provenance read one identity.** **It is
chosen at `apply`, never fixed by the description**, as the lifecycle is: one description runs on any number of runners,
and each run records which. Placing one job on several runners is how evidence that its output does not depend on the
runner is gathered (`PROPOSAL-EXTENSION-PACKAGE` §13-A4); a runner fixed in the description would make each placement a
different description.

- **A VM** is a runner: `apply` names `runner: {kind: "virtual-machine", id: <runner record hash>}` (the VM draft §5).
  The payload is a VM stack, a spec plus a command (the VM draft §4): the guest is the payload's, and the engine that
  brings it up is the runner's, so one stack on N runners is one description and N runs. Each input crosses on the
  stack's mount of its name. The same stack runs as a job or, its command a main program, as a service.
- **A compute program** needs no identity: its work is recomputable by anyone (`EXTENSION-COMPUTE` §11.1).
- **A native payload**'s runner is the host, matched by its `target`.
- **A container image or a WASM module** has none until its document defines one (Q7).
- **`runner` absent:** the host runs the payload on a runner it offers for the payload's kind, and the run records which.

**[MUST]** `apply` is refused unless the host's `offered` (`PROPOSAL-SYSTEM-DEVICE` §7) admits that identity, as the
runner kind's document says; for a VM, by the runner record and the spec's architecture (the VM draft §3, §5). A matching kind word with a
different identity is a refusal: that is the identity §7a says `offered` lacks.

### 3.3 A job's inputs and outputs are content

- **[MUST]** Each name in `inputs` is bound at `apply` to a **bundle name** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`
  §2.2), and a run reads exactly that tree (§5 there). **A job takes no slot**: a folder changes under a run, so the
  run could not say what it read. A requester wanting a folder's contents binds its bundle name.
- **[MUST]** Each name in `outputs` comes back as a bundle name, produced from the file system the run wrote, flags and
  links as written (§3 there), and **held** by the supervisor's peer while a run record names it (§2.3 there). A
  declared output the run did not produce is absent from the run record, and the job fails.
- **How an input reaches the payload and where an output is collected from** is the runner kind's: a VM stack's
  mount (the VM draft §4), a materialized directory for a native process. An unbound input refuses the run.

### 3.4 Ports

```cddl
port = { name: io-name, role: tstr, ? shape: tstr }   ; role and shape: `app/program/port`'s vocabulary
```

A port is bound under `host/workload/{name}/ports/{port}`, as a compute program's is. The console is the run's log
(§3.6), not a port.

### 3.5 The instance

```cddl
workload-instance = {                ; at host/workload/{name}
  description: hash,                 ; what it runs now
  lifecycle:   "job" / "service",
  owner:       peer-id,              ; whose capability applied it
  capability:  hash,                 ; the capability it presented
  ? previous:  [* hash],             ; a service's earlier descriptions, newest first: the rollback path
  ? state:     tstr,                 ; the prefix holding a service's writable difference
  status:      "pending" / "starting" / "running" / "degraded" / "stopped" / "succeeded" / "failed",
  ? reason:    tstr,
  updated_at:  uint
}
```

The folders bound to `requests.slots` are the supervisor's private state, as APPLICATION §6.2 keeps an app's.

### 3.6 The run — one record per attempt, for jobs and services alike

```cddl
workload-run = {                     ; at host/workload/{name}/runs/{id}
  id:          tstr,                 ; at least 128 random bits
  description: hash,
  idempotency_key: tstr,             ; the apply that caused it
  attempt:     uint,                 ; 1 for that apply's first run
  runner:      { * tstr => hash },   ; what it ran inside, in PACKAGE §2's `environment.runner` keys
  system:      tstr,                 ; PACKAGE §2's `environment.system`: the platform the payload ran on
  sandbox:     bool,                 ; PACKAGE §2's: the run was isolated
  hermetic:    bool,                 ; PACKAGE §2's: every input the run used is named
  ? inputs:    { * io-name => hash },  ; input → the bundle name read
  ? secrets:   [* tstr],             ; names of secrets bound, never values (§6)
  started_at:  uint,
  state:       "starting" / "running" / "ended" / "failed-to-start" / "lost",
  ? ended_at:  uint,
  ? exit_code: int,                  ; where the runner reports one
  ? ended_by:  "payload" / "timeout" / "caller" / "supervisor",
  ? outputs:   { * io-name => hash },  ; output → its bundle name (§3.3)
  ? log:       hash,                 ; the retained console and driver output, one blob, at the end
  ? reason:    tstr,
}
```

- **`system`** is the host's platform (`host/platform/`) for a native payload, and the guest's for a VM (the VM
  draft §5).
- **[MUST]** A run record is written **before** the attempt starts and is never removed by its ending, as a process
  record is (process proposal §4.5). **A supervisor that cannot write it does not start the attempt.**
- **Every attempt is a run.** A restart, a retry and a second placement are more runs, and every run is evidence
  (`PROPOSAL-EXTENSION-PACKAGE` §13-A4): **[MUST NOT]** a reader drops or hides a run because it failed or because of
  its settings.
- **[MUST]** `hermetic` is `false` when the run had reach, a slot or a secret: each is something it read that no name
  covers. Where a runner reads its own content (a VM's disks), its document says when that is an input (the
  VM draft §6). `sandbox` is the runner's isolation, derived for a VM (§6 there) and `false` under the
  native runner, where a working directory is never a boundary.
- **The log** *(moved by Amendment 13, §21.1, to `host/workload-log/{name}/{id}/log`)* is an append log at `host/workload/{name}/runs/{id}/log` while the run runs, watched as a process's output
  is; at the end its retained bytes are named once as `log`.

## 4. Operations

### 4.1 The surface

| operation | params | does |
|---|---|---|
| `apply` | `name`, `description`, `lifecycle`, `bind` (`slots`: slot → folder · `inputs`: input → bundle name · `secrets`: §6), `restart`? (`never` · `on-failure` · `always`; `max_attempts`?), `update`? (`beside` · `replace`), `timeout_ms` (a job's), `runner`? (§3.2), `idempotency_key` | create or replace an instance, and start its first run |
| `start` / `stop` | — | move an instance to running or stopped; `stop` ends the current run with `ended_by: "caller"` |
| `get` / `list` | — | instance and run records under `host/workload/` the caller may read |
| `rollback` | `idempotency_key` | apply the newest hash in a service's `previous` |

- **`idempotency_key` is the caller's intent, never the envelope's `request_id`**, which every resend renews (core
  §4.2a); one name for both would make each resend a second run. **[MUST]** A repeated key starts nothing and answers
  what it caused; a repeat with different parameters is refused.
- **[MUST]** Admission reserves `resources.reserve`, counts it in `reserved` (`PROPOSAL-SYSTEM-DEVICE` §4) until the run
  ends, and refuses `insufficient_capacity` before writing a run record when it does not fit.
- **[MUST]** Applying, as a service, the description an instance already runs starts nothing.
- **[MUST NOT]** A job under a **new** `idempotency_key` is answered from an earlier run's outputs, whatever matches: that
  is a cache hit presented as a run (PACKAGE §2.3). A requester that wants a cached output reads the earlier run.

### 4.2 Authority

- **Applying a workload is the authority of what it runs**: the host account's under the native runner, what the
  isolation leaves reachable under another. **A grant over `host/workload/` names the payload kinds it admits**
  (`native`, `virtual-machine-stack`, …), and a wildcard admits none: a grant issued before a kind existed did not consent to it.
- **[MUST]** A workload holds no capability unless one is delegated to it at apply time, and its OS permissions never
  become a grant.
- **[MUST]** A slot binds only a folder the applying caller can already read or write, with no more than that access.
- **[MUST]** An input binds only a tree the applying caller can read, fetched under the caller's authority. **Knowing a
  name authorizes nothing** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3): a tree the supervisor's peer holds for
  someone else is not an input for this caller, or a job's output would hand it over.
- **[MUST]** The outputs and log of a run are readable by the instance's owner; the run grants nobody else anything.
- **A job's result reaches its requester by `deliver_to`** (core §3.2): `apply` answers `202`, and when the job ends
  the supervisor delivers the result, naming **every run of that apply** in order (`EXTENSION-INBOX` §2.3, §4.5).
  Without `deliver_to`, the requester reads the instance.
- **The host can read what it runs**: its state, inputs and secrets are exposed to whoever runs the peer, the trust a
  group extends to a member hosting its infrastructure (`EXTENSION-GROUP` §7.5). Placement inherits it.

### 4.3 Deploying is replacing an instance

**A deployment is `apply` with a new description hash under the service lifecycle**, and nothing else is a deployment
mechanism:

1. fetch the payload by hash (`EXTENSION-SUBSTITUTE`); verify its provenance (`EXTENSION-ATTESTATION`) where policy asks;
2. start the new beside the old (`update: beside`) or after stopping it (`update: replace`), and check `health`;
3. on success, release the old and push its hash onto `previous`; on failure, stop the new, keep or restart the old,
   and record `failed` with the reason. Each start is a run.

**This is why deploying is not a process.** The earlier design ran a shell command on each target: the host account's
whole authority everywhere, and no record of what was deployed. As an `apply`, the deployer's authority is *replace this
instance's description*, and the instance says what runs and what ran. What carries from that design: one target at a
time, stop at the first failure, health after every switch, the artifact verified by hash.

**A rolling deployment** is this, one peer at a time by whoever holds the grants: a composition. Its order at a
breaking change is open (§7, Q2).

### 4.4 A job

1. `apply` with `lifecycle: "job"`, the input bindings and an `idempotency_key`. The supervisor admits the runner (§3.2),
   fetches each input under the caller's authority (§4.2) and writes the run record (§3.6).
2. It starts the payload. Under the native runner the attempt is started as `host/process` starts a
   process, with its declared environment (process proposal §4.4).
3. When the payload ends (a process exits, a VM stack's command exits) or `timeout_ms` passes, the supervisor produces and
   holds each declared output (§3.3), names the log, and writes the run's end fields from what the runner reports.
4. A run **succeeds** when it ended by the payload, produced every declared output and meets `health` (`exit-zero`
   where the runner reports an exit code). Whether the work itself succeeded is the payload's to say, in an output. On
   failure under `restart: on-failure`, a new run starts, up to `max_attempts`. The instance ends `succeeded` or `failed`.
5. The result is delivered (§4.2) or read.

**A plan's step is a job**; placing it, retrying it elsewhere, and joining several are the scheduling draft's. A retry
on another peer is a new `apply` there with its own `idempotency_key`.

### 4.5 The peer as a workload

A peer binary is a payload, so a supervisor can run a peer as a service and upgrading it is an `apply`. **Two
implementations must agree only on what is observable**: the payload hash with its provenance, the extensions and
versions it speaks, its status. Its data directory, configuration and service unit are its own.

### 4.6 A job that is a build step, read as PACKAGE's records

Nothing here defines a build record; a run carries every value PACKAGE's are made from (section numbers are PACKAGE's):

| the run | PACKAGE |
|---|---|
| the ended run record, with its log | the plan run's step result and log (§13-A3, A3-3), at `app/builds/runs/` |
| each `outputs` entry | one `build-provenance` record per output (§2.1): `attested` is the bundle name, `output` the output's name |
| `inputs`, less the request | `source_ref` and `build_inputs` (§3); the convergence key compares them as one set (§2.5) |
| `runner` | `environment.runner`, verbatim (for a VM, `virtual_machine`, `virtual_machine_stack` and `virtual_machine_runner`: the VM draft §5) |
| `system`, `sandbox`, `hermetic` | `environment.system`, `.sandbox`, `.hermetic`, verbatim |
| a run with no outputs | a plan run that failed; no `build-provenance` record (§13-A4) |

- **`request` and `target` are not the run's.** The step's request reaches the payload as an input, and the plan says
  which (A3-3); `request.hash` is over its bytes (§2.2) and `target` is taken from it (§2.5).
- **[MUST NOT]** A requester mints `build-provenance` for a run another peer performed: that attests a fetched output
  (§2.3). The peer that ran the job mints them, and they are found from the outputs (§2).

## 5. The seven questions

| question | answer |
|---|---|
| **1. Authority** | the caller whose capability applied it; the instance names it (§3.5) |
| **2. Capability translation** | protocol → host: a grant naming payload kinds, slots, inputs, reach, resource bounds. Host → protocol: **none** |
| **3. Namespace** | `host/workload/{name}`; `…/runs/{id}` with its log; `…/ports/{port}` |
| **4. Sync-state visibility** | the instance's and the run's `status`/`state`, with a reason |
| **5. Cache invalidation** | records are the supervisor's statements while it holds the instance; outputs are content |
| **6. Hash-identity translation** | all by hash; a driver's own identifiers never leave the host |
| **7. Idempotency on egress** | `idempotency_key` (§4.1); `system/once:execute` around `apply` for at-most-once |

## 6. Secrets — the requirement, and the hole

**[MUST]** No secret is carried by the description, its `settings`, its payload or an input: each is content, named
by hash wherever it travels. **[MUST]** A secret is bound at `apply`, by name, from a source the applying caller's
grant reaches, and reaches the payload only through its runner. **[MUST]** The supervisor writes its **name** to the run
record and its value to no record, log or output. A run with a secret is `hermetic: false`: nobody else can name it.

**The source, and how a runner hands a secret to a payload, are specified nowhere in the corpus** (Q1).

## 7. Open questions

1. **Secrets** — the grant-gated source, and the hand-over per runner kind (§6).
2. **The upgrade order across a fleet** at a breaking change.
3. **The block-image disk**, until two versions of one raw image are measured under both chunkings.
4. **Reading a held output.** §4.2 makes outputs readable by the owner; the held prefix (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`
   §2.3) is the holder's. Lean: the owner's grant over `host/workload/{name}/` covers the trees its runs name.
5. **`shape`**, owed by `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM`.
6. **Applying a release directly**: a release's shared fields read as a description; the release↔build seam says.
7. **The runner identity of a container and a WASM module**, which their documents owe.
8. **Units for `reserve` and `limit`**, against `PROPOSAL-SYSTEM-DEVICE` §4.

## 8. Conformance — what a check must discriminate

`WL-1` an `apply` under a grant that does not name the payload kind is refused, and a wildcard grant does not admit it
· `WL-2` an `apply` whose runner identity `offered` does not admit is refused even when the kind word matches · `WL-3` a
repeated `idempotency_key` starts one run; applying the running description as a service starts none; an `apply` that
does not fit is refused `insufficient_capacity` and writes no run · `WL-4` a job applied
twice under two `idempotency_key`s with one description and one input set yields **two** runs · `WL-5` a failed health check
leaves the previous description running and records `failed` · `WL-6` `rollback` applies the newest hash in `previous`
· `WL-7` a slot beyond the caller's access, and an input tree the caller cannot read but the host holds, are refused ·
`WL-8` a run record exists before the attempt starts; a retry is a second record; a supervisor that cannot write one
starts nothing · `WL-9` an output is its bundle name: two runs writing identical bytes name one hash, and a one-file
output differing only in its executable flag names another · `WL-10` a job applied with `deliver_to` answers `202` and
delivers once, naming every run · `WL-11` a run with `reach`, a slot or a secret records `hermetic: false` · `WL-12` a
bound secret's value appears in no record and no log the supervisor writes.

## 9. What DRAFT 1 changed

| change | why |
|---|---|
| **The job** beside the service, the lifecycle chosen at `apply` (§1, §4.4); **a run record per attempt** (§3.6) | a build step runs to completion and hands back trees; every attempt is evidence |
| **The renames** (§3.0); **admission by runner identity** (§3.2); **the payload's own interface not restated** (§3.1) | one concept had two names in six places; admission compared names where the chain verifies bytes; one fact, one home |
| **Inputs by tree name, no slot for a job; knowing a name authorizes nothing** (§3.3, §4.2) | a run must say what it read, and a held tree must not leak through a job |
| **`request_id` → `idempotency_key`; a new key is a new run; capacity reserved at admission** (§4.1) | the envelope's `request_id` is renewed on every resend; an earlier run's answer is a cache hit |
| **The mapping onto PACKAGE** (§4.6); **`hermetic` from the bindings; secrets' requirement** (§3.6, §6) | a build step needs no second record; a secret is an unnamed input |
| **`health` stays, `restart` moves to `apply`**; DRAFT 0's §7 folded into §4.3 | DRAFT 0's question 4; what carries is one paragraph |

## 10. Amendment 2 — 2026-12-10: a third lifecycle, `attended`, under the same contract

> **Replaced in part by Amendment 4 (§12):** `attended` is retired. 10.1's table and first two bullets, 10.2's first
> bullet and 10.3 are replaced by 12.1–12.4; 10.4 and 10.5 stand.

**From a builder's measurement, ruled from §1's own rule.** entity-apps ran one recipe two ways in one host (its
`docs/plans/builds/RUNS.md` §7b–§7d, BH-21): applied as a job, and opened by a person who drove it and left with `exit`. The
two runs had one action key and one output, and their records differed only in fields that name the difference
(lifecycle, instance, runner, streams, times). §1 already says the lifecycle is chosen at `apply` and never written into
the description. A person-driven run is a third answer to §1's question, *who ends the run*, and not a second contract.
*The measurement shows the rule can be built. It does not prove the rule: it is one host, and the rule rests on §1.*

### 10.1 Three lifecycles `[MUST]`

| lifecycle | who ends the run | who is attached |
|---|---|---|
| `job` | the payload's exit, or `timeout_ms` | nothing |
| `service` | the supervisor's policy (§4.3) | a network party, on a port |
| **`attended`** | **the person attached to it, or the payload** | **a person, through the payload's ports and the person-only requests** |

- §3.5's `lifecycle` becomes `"job" / "service" / "attended"`. §3.6's `ended_by` gains **`"person"`**.
- **An `attended` run has no timeout unless `apply` sets one**, and a run ended by the payload records its `exit_code`
  where the runner reports one, as a job does.
- **[MUST]** An `attended` run records `hermetic: false`. A person is an input that no record names (§3.6's rule, applied).
- **The person-only requests** (`files`, `folder_pick`, `opens`; APPLICATION §6) are provided **only** under `attended`,
  as APPLICATION §6 says, by the person. Under `job` and `service` no person is present, and the supervisor does not
  provide them. This replaces §3.1's last bullet.
- **What an `attended` run hands back** is the outputs its `apply` bound, as a job's (§3.3), and nothing else. An app's
  saves and the person's files stay where APPLICATION puts them (R12, §6): they are not run outputs, so they have one home.
- *The word.* `session` is the core's word for the authenticated exchange between two peers (core §4.1) and
  `EXTENSION-NETWORK` §6.1's for the relationship with a remote peer, and run records sit in the same tree. `interactive`
  is reserved as an embed output kind. `attended` is unused, and it names the axis.

### 10.2 A grant names the lifecycles it admits `[MUST]`

An `attended` run binds a person's display and input to a payload. If a remote caller can apply one, it can put an app
in front of a person, and it receives what the person types into the outputs it bound. That is a different authority
from running a build, and §4.2's rule for payload kinds already says why one grant must not reach both: *a grant
issued before a kind existed did not consent to it.*

- **[MUST]** A grant over `host/workload/` names the lifecycles it admits, as it names payload kinds, and a wildcard
  admits none. An `apply` whose lifecycle the grant does not name is refused.
- **[MUST]** An `attended` apply is admitted only where the host can attach a person to the run now. Where it cannot, it
  is refused and no run record is written.
- A host that opens an app because the person pressed something applies under its own authority, for that person.
  This rule is about every other caller.

### 10.3 A caller's withdrawal of an `attended` run ends the caller's request, not the run `[MUST]`

A person attached to a run may have unsaved work in it. When the caller that applied an `attended` run withdraws (`stop`,
or the runner interface's `cancel`), the caller's request ends: it is answered `ended_by: "caller"`, and nothing more of
the run is delivered to it. **The run goes on while the person is attached**, and it ends by the person, the payload or
the supervisor. The run record keeps when the withdrawal was asked. *This is what the shipped hand does (entity-apps
`docs/EMBEDDING.md` §8, *Withdrawing*).*

### 10.4 The run record names its lifecycle

§3.6's `workload-run` gains `lifecycle`, copied from the `apply` that caused it, as `description` already is. A run
record travels with provenance without its instance (`PROPOSAL-EXTENSION-PACKAGE` §13-A4), and a reader of the record alone must
see which lifecycle it was.

### 10.5 The runner of a `web-document`

§3.2 gains a row: **a `web-document` payload's runner is the web engine**, which is a runner like any other
(`PROPOSAL-SYSTEM-RUNNER-ONE-INTERFACE-FOR-EVERY-RUNNER-A-STACK-IS-AN-ENVIRONMENT-PLUS-A-COMMAND-AND-A-RUNNER-MAY-BE-AN-APP`
Amendment 2).

### 10.6 New checks

`WL-13` one description applied as a `job` and as `attended`, with the same inputs: one record shape, each naming its
`lifecycle`; the `attended` record is `hermetic: false` and may end `ended_by: "person"` · `WL-14` an `apply` with
lifecycle `attended` under a grant that names only `job`, and under a wildcard: both refused, no run written · `WL-15` an
`attended` apply where no person can be attached: refused, no run written · `WL-16` the caller withdraws an `attended`
run: its request ends `caller`, the run's state stays `running`, and a person's later end records `person` · `WL-17` a
`job` whose payload asks for `folder_pick`: not provided, and the run is not refused for it.

**Rests on:** §1, §3.1, §3.5, §3.6, §4.2 · APPLICATION §6, R12 · core §4.1, `EXTENSION-NETWORK` §6.1 (the word) ·
`PROPOSAL-EXTENSION-PACKAGE` §13-A4. **No wire form; no landed change.**

## 11. Amendment 3 — 2026-12-11: a person attached to a run sees and hears it through the runner that attaches them; a port is a binding into the tree

**From entity-apps' BH-37** (`ROUTING-2026-12-10-c-entity-system-architecture-SEVEN-GAPS-WHERE-YOUR-DRAFTS-MEET-OUR-NUMBERS-A-TIME-LIMIT-IN-CONTENT-NO-CAPACITY-FIELD-AND-YOUR-SECOND-WALL-TRIGGER-HAS-FIRED`
§2; their audit G5) and the runner draft's Amendment 4 (BH-33…35, BH-39). In a tab they run Audacious with sound,
LÖVE drawing through guest GL, and Qt programs in windows, over Wayland, X11 through a bridge, virgl to WebGL2 and
PipeWire. §3.4's port vocabulary is COMPUTE-PROGRAM §7's console tier: `display` is a frame snapshot entity, and `audio`
is deferred. Neither can carry a desktop program's display protocol or a real-time stream.

### 11.1 An `attended` run's display, sound and input are the attaching runner's to present, and need no port `[MUST]`

> **Amendment 4 (§12.2):** read *a run with a device bound* for *an `attended` run*, and `devices` for `attends`.

§10.1 says a person is attached *"through the payload's ports and the person-only requests"*. Read against the runner
draft's §1, that is wrong for every runner that has a surface of its own:

- **Inside an app-provided runner** the program runs inside a command, which is opaque (runner draft §1). The app is a
  level of its own, nested in the web engine (runner draft 13.3), and the host already attaches the person to the
  app's frame. The program draws, plays and takes input inside that frame, and nothing of it crosses the host's
  boundary. *This is what entity-apps' runner does today.*
- **On a native host** the runner that attaches the person (a VMM presenting its guest's display and sound devices in a
  window the host shows) does so as its own translation, as it presents mounts (runner draft 12.1).
- **[MUST]** An `attended` apply is admitted only on a runner whose `offered` entry says `attends` (runner draft 15.2),
  which is how §10.2's *"where the host can attach a person to the run now"* is read. A headless runner refuses it.
- §10.1's *"through the payload's ports"* reads **through the runner that attaches them, and through the payload's
  ports where a binding crosses the tree (11.2)**.

### 11.2 A port is a binding another party makes through the tree; its `shape` may name a foreign protocol

A port is bound at `host/workload/{name}/ports/{port}` (§3.4), so it exists for **a party other than the attached person**
to bind: another app, a remote viewer, a compute program reading frames. None of the measured programs needs one.

- **When a consumer appears, `shape` may name a foreign protocol** (a display protocol, a PCM stream), and the binding is
  the runner's translation. The entity system names the protocol and does not define it, as for any converged domain
  (`MAP-BUILDING-THE-SYSTEM-WITH-THE-SYSTEM`, *Where each thing sits*).
- **COMPUTE-PROGRAM §7's `audio` stays deferred**: it is a console port through the tree, and a program playing sound
  in a runner's own surface is not a consumer of it.
- *Named, not designed:* a native host showing an `attended` VM stack in its own window. The native host runner work
  planned so far covers running a stack, not presenting one. This amendment says whose presentation is (the runner's),
  not who builds it.

### 11.3 The run record and the units, from the runner draft's Amendment 4

- §3.6's `workload-run` gains `? limit_ms: uint` (the limit the run ran under, runner draft 15.1), `? given` (15.3), and
  `ended_by: "limit"` with `? limit: tstr` (15.4).
- **§7 Q8 is answered:** `resources.reserve` and `limit` use the runner draft 15.2's units, `{ ? memory_bytes,
  ? scratch_bytes, ? cpus }`, which are DEVICE §4's. A payload kind whose document states its own resources (a VM
  spec's) keeps them there (§3.1's rule).

### 11.4 New checks

`WL-18` an `attended` apply on a runner whose `offered` entry lacks `attends`: refused, no run written · `WL-19` a stack
run `attended` inside an app-provided runner that draws and plays sound: no port is bound under the instance, and the run
records `lifecycle: "attended"` · `WL-20` a payload whose reserve exceeds a stated ceiling: refused
`insufficient_capacity`, naming the ceiling, before any run record is written.

**Realization.** 11.1 rests on the runner draft §1, 13.3 and 15.2, and on §10.2 (rung 4) · 11.2 on §3.4 and
COMPUTE-PROGRAM §7 · 11.3 on DEVICE §4. **No wire form; no landed change.**

---

## 12. Amendment 4 — 2026-12-11: `attended` is retired; a person reaches a run through a device the run binds, as any party does

**The question that found it:** *is a person anything more than another input and output device attached to a run?*
The builder's own reading said so before §10 was written: *"a profile over one shape"*, with who is attached recorded
as ports and requests (entity-apps `docs/plans/builds/RUNS.md` §3). §10 then put one source of input, a person, on the
lifecycle axis, while every other source (a network party, a folder, a secret) is on the binding axis. Each rule §10
attached to `attended` already has a general home:

| what §10 and §11 attached to `attended` | the general rule that carries it |
|---|---|
| the person ends the run (`ended_by: "person"`) | the payload exits (the person typed `exit`), or the device is released and nothing else is attached: `host/process` already ends a spawned process with no input and no watcher as a `hangup` (process proposal §5.4) |
| no timeout unless `apply` sets one | the time limit is a setting of the run (runner draft 15.1), for every run |
| `hermetic: false` | §3.6: an input no name covers makes a run non-hermetic, and a bound device is one |
| the person-only requests (`files`, `folder_pick`, `opens`) | requests answered through a device a person uses: provided where that device is bound |
| a grant names the lifecycles it admits | the consent argument (§10.2) is about binding devices that face a person, so the grant names the devices |
| a caller's withdrawal ends its request, not the run | detaching is not ending, for any run another party is still attached to |
| `attends` in a runner's `offered` entry | the runner lists the device kinds it can present |

### 12.1 Two lifecycles `[MUST]`

§1 stands: **`job` and `service`**, chosen at `apply`. This replaces §10.1's table and its first two bullets.
`ended_by` drops `"person"` and gains **`"hangup"`**: every bound device was released and nothing else was attached.
A program a person opens is a `job`: it ends when it exits, and hands back the outputs `apply` bound, if any.
**`timeout_ms` is optional for every job**; a run with none is bounded by the host's ceiling (runner draft 15.4).

### 12.2 Devices are bound at `apply` `[MUST]`

`apply`'s `bind` gains **`devices`**: device kind → the party attached to it. The kinds are **`terminal`** (a
pseudo-terminal: bytes both ways and a size), **`display`**, **`input`**, **`audio`** (COMPUTE-PROGRAM §7's console
roles, reused) and **`picker`** (the person-only requests of APPLICATION §6). Devices are bound at `apply` and never
written into the description: one description runs with a person attached and without one, which is the measurement
§10 came from (one recipe run and opened, one key, one output).

- A device is **presented by the runner that attaches it** (11.1, unchanged). A port stays what 11.2 says: a binding
  another party makes through the tree.
- **[MUST]** A device the runner cannot present is refused before any run record is written. The runner draft 15.2's
  `? attends: true` becomes **`? devices: [* device-kind]`**, an `offered` entry claiming only what a run on it has
  shown.
- **[MUST]** A run with any device bound records `hermetic: false` (§3.6).

### 12.3 A grant names the devices it admits `[MUST]`

Replaces 10.2's first bullet. A grant over `host/workload/` names the device kinds it may bind, as it names payload
kinds, and **a wildcard binds none**. 10.2's reason stands unchanged: a caller who can put a program in front of a
person receives what the person types into the outputs it bound. A host that opens a program because its own person
pressed something applies under its own authority, for that person (10.2's last bullet, unchanged).

### 12.4 Detaching is not ending `[MUST]`

Replaces 10.3. A caller's withdrawal ends **that caller's** request. It ends the run only when no other party is still
attached through a bound device; otherwise the run goes on, and it ends by its exit, a `hangup`, its limit, the
supervisor, or `stop` on the instance. The run record keeps when each withdrawal was asked.

### 12.5 A terminal on a native host is a spawned process (answers runner draft §11 Q6)

A native run with `terminal` bound starts as `host/process` `spawn` with `terminal`, its process record beside the run
record; a run with no terminal starts as `run`, as runner draft §5 says. A person leaving a terminal is that process's
`hangup` (process proposal §5.4). **So a remote shell and a recorded session are one process at two layers**: a bare
`spawn` writes a process record, and the same process under `apply` also writes the run record a provenance chain reads.

### 12.6 What changes in the body, and new checks

- §3.1's last bullet (*"Under a supervisor no person is present"*) reads: the person-only requests are provided only
  where `picker` is bound. §3.5's `lifecycle` stays `"job" / "service"`. §10.4 stands: the run record copies `lifecycle`,
  and now also the device kinds bound.
- §10.1, §10.2's first bullet, §10.3 and 11.1's `attends` bullet are replaced as above. Checks `WL-18` and `WL-19` read
  `devices` for `attends` and `attended`.
- `WL-21` a run with `terminal` bound, its only attached party leaves and no other watcher remains: the process gets
  `hangup`, the run records `ended_by: "hangup"` · `WL-22` an `apply` binding `display` under a grant naming no device
  kinds: refused, no run written · `WL-23` one description applied with and without `terminal` bound: one action key,
  and the run records differ only in `devices`, `hermetic` and times.

**Remove-one.** Without a third lifecycle nothing is lost: every rule above has a general home. Keeping it gives a
person's input a home on the lifecycle axis and every other input a home on the binding axis, two homes for one fact.

**Realization.** 12.1 rests on §1 and runner draft 15.1, 15.4 · 12.2 on 11.1, §3.6, COMPUTE-PROGRAM §7 and APPLICATION §6
· 12.3 on §4.2's consent rule · 12.4 on runner draft 13.5 · 12.5 on runner draft §5 and process proposal §5.1, §5.4.
**No wire form; no landed change.**

## 13. Amendment 5 — 2026-12-13: what the first build decided, ruled

**Source:** the first build of the `job` lifecycle, on rootless podman with signed run and build-provenance records,
reported six silences it had to decide in order to build. Each is ruled below. The decision it built is taken wherever
it holds.

### 13.1 Payload kinds and devices are `allowances` `[MUST]`

§4.2's *a grant names the payload kinds it admits* and 12.3's *names the devices* are both fields of the grant's
**`allowances`**:
- **`allowances.payload_kinds: [+ tstr]`**;
- **`allowances.devices: [+ device-kind]`**.

Core defines `allowances` as expanding: absent is the handler's most restricted mode, and delegation never adds a key.
That is §4.2's consent rule exactly. `constraints` has the opposite default (it narrows, and absent is unconstrained),
so it cannot carry the rule.
- **`*` is not a kind word.** A list holding it admits none.
- **A peer applying under its own authority** (12.3's last bullet) needs no grant entry.

### 13.2 The runner half of `offered` lives at `host/workload/offered/{kind}` `[MUST]`

DEVICE §1 owes a split of `system/device/host/offered`. Its runner half is the workload's (Amendment 1), and it lives at
**`host/workload/offered/{kind}`**, holding RUNNER §4's `offered-runner` and 15.2's ceilings.
- An entry is written only after a run on that runner has shown it (15.2), and it MAY name that run as `shown_by`.
- A later failed probe removes it.
- DEVICE's next draft points to this path and keeps only the handler half.

### 13.3 A build step names its request and its source at `apply` `[MUST]`

§4.6 left *which input is the request* to a plan. **`apply` gains `? build: { request: tstr, source: tstr, format:
tstr, ? target: tstr }`**:
- `request` and `source` name two of the bound inputs;
- `format` is the request's format string;
- `target` is optional.

**This is not an interim.** The scheduling draft's plan executor calls `apply` too, and it fills `build` from the plan.
One field serves both roads.

- **The request is a one-file bundle.** `request.hash` is the content of its one file entry: the canonical blob of its
  bytes (PACKAGE §2.2).
- **`source_ref` is the `source` input**, and `build_inputs` is every input except the request.
- **Without `build`,** the run is kept and no `build-provenance` is minted.
- ⛔ **`target` is the request's, never the caller's** (PACKAGE §2.5). Where the request's format document states how
  `target` is spelled, the supervisor reads it from the request and refuses a `build.target` that differs, with
  `invalid_params`. Where no document states it yet, the supervisor records the caller's `target`, and the record falls
  outside the convergence key (PACKAGE §2.2). That is how such a record stands today, so it is not refused.
- **One builder, one witness.** Two runs of one step with identical inputs, on one builder, bind the **same**
  attestation entity, which carries no run id. Each run keeps its own run record. A builder re-running its own step is
  still one witness (PACKAGE §2.4). Independence comes from a second builder, never from a second run.

### 13.4 Two refusals get their own code `[MUST]`

| refusal | status · code |
|---|---|
| no runner offered for the payload kind (no probe has passed) | `503` · **`no_runner_offered`** (new) |
| a limit above a ceiling (15.1), or a reserve above one (15.2) | `503` · **`insufficient_capacity`** (§4.1's word; the status is new) |
| a runner identity asked for that is not the one offered (WL-2); a repeated key with different parameters; a stack no offered runner admits | `400` · `invalid_params` |
| a kind or device the grant does not name (WL-1, 13.1); an input the caller cannot read (WL-7) | `403` · `capability_denied` |
| a lifecycle, payload kind or `requests` this supervisor does not provide | `400` · `unsupported_mode` |
| an input not held here | `404` · `content_not_found` |

**Why two codes and not `service_unavailable`.** The sender's remedy differs. Faced with *no runner*, it applies
elsewhere. Faced with *no capacity*, it waits or applies elsewhere. Faced with *unavailable*, it retries here. One code
for all three hides that.

### 13.5 A terminal on any runner is a process record (generalizes 12.5)

12.5 covered a native run. On any runner, a bound `terminal` is presented as a process record with `within`, under this
extension's grant (process proposal Amendment 2, §13.2). A host builds one terminal pane.

### 13.6 New checks

- **`WL-24`** a grant whose `allowances.payload_kinds` is absent, holds `*`, or names another kind: `403`, no run written.
- **`WL-25`** `apply` with `build` mints one `build-provenance` per output, its `source_ref` the `source` input. Without
  `build`, none is minted.
- **`WL-26`** two runs of one step under two keys, on one builder, bind one attestation entity and keep two run records.
- **`WL-27`** with no probe passed, `503 no_runner_offered`. A limit over the ceiling, `503 insufficient_capacity`.
  Neither writes a run.

**Realization.**
- 13.1 rests on core §5 (`allowances`).
- 13.2 rests on DEVICE §1 and RUNNER §4, 15.2.
- 13.3 rests on PACKAGE §2.2, §2.4, §2.5 and §4.6 here.
- 13.4 rests on §4.1.
- 13.5 rests on the process proposal §13.2.

**No wire form beyond the fields named. No landed change.**

## 14. Amendment 6 — 2026-12-13: an allowance is the grant writer's to fill, and a run's outputs are read by the grants over their paths

*An audit of the host extensions' authorization rules against the core. The mechanism here is right (13.1: payload kinds
and devices are `allowances`); its reason and two of its rules decided what the grant writer had already decided.
`PROPOSAL-A-GRANT-IS-READ-ONE-WAY-AND-NO-PATH-FAMILY-IS-REFUSED-REGARDLESS-OF-ITS-GRANT` rules the line.*

### 14.1 What `allowances` carry, read as the core reads them `[MUST]`

- **The reason is the core's definition, nothing more.** `allowances` are expanding and handler-interpreted, and absent
  is the handler's most restricted mode (core §3.6). So an entry with no `allowances.payload_kinds` applies no payload,
  and one with no `allowances.devices` binds no device. **§4.2's, 10.2's and 12.3's *"a grant issued before a kind
  existed did not consent to it"*, and 13.1's *"That is §4.2's consent rule exactly"*, are withdrawn as reasons.** A
  grant means what it says.
- **`"*"` in `allowances.payload_kinds` admits every kind, and in `allowances.devices` every device kind.** 13.1's
  *"`*` is not a kind word. A list holding it admits none"* is withdrawn: what an allowance admits is the grant
  writer's to say.
- **Lifecycles are not an allowance.** 10.2's first bullet was replaced by 12.3, and `attended` is retired (12.1).

### 14.2 A run's outputs and log are read under the grants over their paths `[MUST]`

§4.2's *"readable by the instance's owner; the run grants nobody else anything"* becomes: **a run's outputs and log are
entities, read under ordinary read grants over their paths, and the run grants nothing.** Having applied a run is not
authority over it (`GUIDE-EXTENSION-DEVELOPMENT` §6.3). The record's `owner` field is renamed **`author`**: the
request's author (core §4.2a). It records who applied, and authorizes nothing. §7 question 4 is answered the same way:
a held output is read by whoever's grant covers its path.

### 14.3 Checks

- **`WL-1`:** its wildcard arm reads: a grant `{*, /*/*, *}` with no `allowances` is refused `apply`.
- **`WL-14`:** withdrawn with `attended` (12.1).
- **`WL-24`, replaced:** a grant whose `allowances.payload_kinds` is absent, or names another kind: `403`, no run
  written. A grant whose `allowances.payload_kinds` holds `"*"` admits the kind.

**Realization.** 14.1 rests on core §3.6 and §5.6 `allowances`. 14.2 rests on core §4.2a and §5.2. No core change.

## 15. Amendment 7 — 2026-12-14: what `apply` asks of a grant entry

Core `PROPOSAL-POST-0.8.4-P-AN-ENTRY-THAT-GRANTS-NOTHING-FOR-AN-ACCESS-NEVER-HIDES-ONE-THAT-DOES` DRAFT 2 makes the
authorizing entry the first that admits everything the request asks for, and has each handler say what that is.
For `apply` `[MUST]`:

| term | `apply` asks for | the entry admits it when | kind |
|---|---|---|---|
| `allowances.payload_kinds` | the payload kind the applied description names | the list holds that kind, or `"*"` | refuses |
| `allowances.devices` | each device kind the description binds | the list holds every one, or `"*"` | refuses |

No term narrows. When no passing entry admits an `apply`, the answer is the first passing entry's (`403`, no run
written). So `[{*, /*/*, *}` with no `allowances`, `{host/workload, …, apply, payload_kinds: ["entity-peer"]}]` applies an `entity-peer`
description in either order.

- **`WL-1`:** its wildcard arm gains a control: the same grant followed by an entry naming the kind admits `apply`.

**Realization.** Rests on core §5.2 as `-P` DRAFT 2 amends it, core §3.6, and 14.1 here. No other change.

## 16. Amendment 8 — 2026-12-15: a build step whose request is its stack, and what a run hands its records

**From reading the first supervisor's records against PACKAGE** (PACKAGE A6, the runner draft §22).

### 16.1 `build.request` is absent when the format is the stack's `[MUST]` (amends 13.3)

13.3's `build` becomes `{ ? request: tstr, source: tstr, format: tstr, ? target: tstr }`.
- **`format` is the payload kind of the stack run** (`container-stack`, …; the runner draft 22.1): **`request` is
  absent**, and `request.hash` is the run's `{kind}_stack`. `target` is absent or `""`.
- **Any other format:** `request` names a bound input, as 13.3 says, and the format's statement fixes what of the stack
  is the runner (PACKAGE A6-1).
- **[MUST]** Refused `invalid_params` before a run record: a `{kind}-stack` format with a `request`, or naming a kind
  other than the payload's; another format with no `request`; a `target` other than `""` under a `{kind}-stack`
  format.

### 16.2 The records a run hands on `[MUST]` (amends §4.6)

§4.6's table gains two rows:

| the run | PACKAGE |
|---|---|
| `isolation`, `instance` (the runner draft 12.3, 12.5) | `environment.isolation`, `.instance`, verbatim (PACKAGE A6-3) |
| the ended run, kept at `app/builds/runs/{run_hex}` | also bound at `app/builds/inputs/{input_hex}/{run_hex}` for each value of `inputs` (PACKAGE A6-2) |

The row *`request` and `target` are not the run's* reads: under a `{kind}-stack` format the request is the run's
payload (16.1).

### 16.3 New checks

- **`WL-28`** `apply` with `build: {source: "src", format: "container-stack"}`: each record's `request` is
  `{format: "container-stack", hash: <the run's container_stack>}`, `target` `""`.
- **`WL-29`** each refusal of 16.1, each before a run record.
- **`WL-30`** a run handed `src` = `T`: the ended run is at `app/builds/inputs/{T}/{run_hex}`, a failed run too.

**Realization.** 16.1 rests on 13.3 and the runner draft 22.1 · 16.2 on §3.6, §4.6 and PACKAGE A6-2, A6-3. No field is
added to the run; one becomes optional in `apply`. **No landed change.**

## 17. Amendment 9 — 2026-12-15: a caller supplies what it applies

**From the first host to offer builds to a window** (its manager holds no tree write on the host, by its own rule). An
`apply` names a description, whose payload names a stack, and every rule so far has the supervisor read them from its
own store. **On a host where the caller writes nothing, a caller could apply only what the host already held.**

### 17.1 The description and its stack are supplied in `apply` `[MUST]`

`ENTITY-CORE-PROTOCOL` §6.8 already has the road: an entity is admitted when **its bytes arrived in this operation,
from the principal**, and the peer computed its hash.

- **[MUST]** `apply` admits the description, the stack its payload names (a stack set and each entry, §19 of the runner
  draft), and the environment entity the stack names (`host/workload/oci-image`, the runner draft 20.1) when each is
  **supplied** in the request or **readable** by the caller at a path the request names. *(Amendment 10, §18: the
  readable road has no member yet, so `apply` admits by supplied alone; a stack names no environment entity.)* The supervisor computes each
  hash and stores what it admitted. **That the store already holds one admits it for no one**: a description the host
  holds for another caller is not this caller's to apply by naming its hash.
- **The request input** of a non-stack format (16.1) is a one-file bundle, small, and is supplied the same way.
- **Inputs stay as they are** (§4.2): a tree the caller can read, at the held prefix. A repository's versions reach it
  by REPOS 13g.3.
- **Not taken:** the host reading a recipe file from a repository version and minting the description itself. The
  host would run, as its own act, what any collaborator committed: the confused deputy REPOS 13f.4 refuses. **A file
  in the repository may still hold the stack**: the caller reads it through `app/repos` and supplies it. Where it
  lives is the caller's choice until two hosts must agree on it.
- **Refusals** are §4.1's, at the same step: a hash neither supplied nor readable is answered as not held (`404
  entity_not_found`, before a run record), never as refused, so the answer says nothing about what the host holds.

### 17.2 New checks

- **`WL-31`** a caller with no write on the host applies a `container-stack` it supplies with its description: one
  run, its record's `container_stack` the supplied stack's hash.
- **`WL-32`** a caller names, without supplying it, a description the host holds for another caller: `404
  entity_not_found`, no run record (red when the store's holding admits it).

**Realization.** Rests on `ENTITY-CORE-PROTOCOL` §6.8 (*Supplied*, *Readable*, and *that the content store holds it
admits it for no one*), §4.1 and §4.2 here, and the runner draft §3, 19.1, 20.1. No field, operation or code.
**No landed change.**

## 18. Amendment 10 — 2026-12-16: `apply` admits by *supplied* until a member names a path, and a stack names no environment entity

**From the second build of 17.1** (rust `-16-d`, R-16d-1 and R-16d-2). Two sentences in 17.1 named things nothing on
the wire can reach.

### 18.1 `apply` admits by *supplied* alone `[MUST]` (R-16d-1)

17.1 admits the description and its stack *"when each is **supplied** in the request or **readable** by the caller at a
path the request names"*. §4.1's `apply` names `description` by hash and no path, and the core forbids the peer to
search for one (`ENTITY-CORE-PROTOCOL` §6.8). **So the second road has no member, and today `apply` admits by
*supplied* alone.** A build defined in a repository is still reachable: the caller reads the file (through
`app/repos`, REPOS 13f) and supplies it.

- **The readable road is wanted**: applying *"the build at this path in this
  version"* without fetching and resending it. It needs a member naming a path, and for a repository the version,
  whose read is judged in the caller's frame (`check_caller_path` under the handler owning the read). That read is the
  caller's, so it is not the confused deputy 17.1's *Not taken* refuses: there the host read a file **as its own act**.
- **It is the same road B-578 needs for inputs** on a host that builds for several principals, so it is designed once,
  in the next WORKLOAD amendment that takes B-578. **Where in a repository the build file lives** is a convention two
  hosts must agree on, and is filed separately (B-579).
- **Until then the text says what is true.** 17.1's *"or readable … at a path the request names"* is struck for the
  description and the stack. A kernel that built *supplied* alone has built 17.1.

### 18.2 A stack names no environment entity (R-16d-2)

17.1 listed *"the environment entity the stack names (`host/workload/oci-image`, the runner draft 20.1)"* among what
`apply` admits. **That was an error.** 20.1 types the **run record's** `runner.container` value: the host mints
`{oci}` from the digest when it runs. A stack carries `environment.container.oci`, a digest string, and names no
entity by hash, so there is nothing to admit. **Rust's reading is the rule.** If a later stack names an environment
by entity hash (12.6's file bundle), its admission is the stack's: supplied.

**Realization.** Rests on `ENTITY-CORE-PROTOCOL` §6.8, §4.1 here, the runner draft 20.1. No field, operation or code.
**No landed change.** WL-31 and WL-32 stand; no row is added.

## 19. Amendment 11 — 2026-12-16: the live checks, the target, and the fold condition

The status line has said *"operation names and fields are settled by the first two builds"* since DRAFT 1. No check
reads that, so it is stated here as rows.

### 19.1 The live checks

Every `WL-` row from `WL-1` to `WL-32`, as last amended, **except:**
- **`WL-13`**, superseded by `WL-23` (one description with and without a device bound, in place of `job` against
  `attended`);
- **`WL-14`**, withdrawn with `attended` (14.3);
- **`WL-15`** and **`WL-16`**, withdrawn with `attended`. §12.1 refuses no run for having nobody attached, and `WL-21`
  states how such a run ends.

**`WL-17` stays.** `picker` is a device (12.2), so a payload asking for one that `apply` did not bind is not provided,
and the run is not refused for it. `WL-18` and `WL-19` are read as 12.6 restates them. **28 live rows.**

### 19.2 The target

**`specs/extra-extensions/EXTENSION-HOST-WORKLOAD.md`, v0.1**, beside `EXTENSION-HOST-FILESYSTEM`. The runner draft
folds into it as its runner section, replacing §3.2, as that draft's *Target* says. The two fold as one.

### 19.3 The fold condition

**Two kernels run every live row of 19.1 and every live row of the runner draft (its Amendment 12), each red under the
mutation the row discriminates,** and each kernel publishes its row-to-test table. Measured 2026-12-16, by the row ids
cited in each kernel's source (a lower bound: a test that names no id is not counted): one kernel cites 17 of the 28;
the other has not built the extension. **And §9's GC declaration (`GUIDE-GC` §9) is written** (backlog B-575), since
every extension owes one.

**Realization.** Rests on §8 and every amendment's checks. No field, operation or code.

## 20. Amendment 12 — 2026-12-16: reach is an allowance

**Source:** the second builder served `requests.reach` for a peer's own `apply` and found no grant key for a caller's.
§3's table puts reach in the description (`requests.reach`, APPLICATION §7's reach, reused whole), and §5's second
question names it among what a grant carries (*"a grant naming payload kinds, slots, inputs, reach"*). 13.1 and 15
defined only two allowances, so a grant writer had no way to name it, and a caller's apply asking for reach was refused
for a key nobody could write.

### 20.1 `allowances.reach` `[MUST]`

**`allowances.reach: reach`**, APPLICATION §7's map, read as 14.1 reads every allowance: expanding, and absent is the
most restricted mode, so an entry with no `allowances.reach` admits no reach. 15's table gains a row:

| term | `apply` asks for | the entry admits it when | kind |
|---|---|---|---|
| `allowances.reach` | each reach kind the description's `requests.reach` names, at the origins it names | for each such kind, the entry's value is `"any"`, or holds every origin requested (after §7's normalization); `links` when the entry's `links` is `true` | refuses |

- **A request for `"any"` is admitted only by `"any"`.** An origin list admits only the origins it holds.
- **Refuses, never narrows**, as 15 says of every `apply` term. APPLICATION §7's *granted in part, kind by kind* is a
  person's grant to an app they install. An entry either admits the request or the next entry is read.
- **A peer applying under its own authority** needs no entry (13.1), and is provided what its description declares.
- **What a runner cannot enforce it refuses by name** (`unsupported_mode`), as APPLICATION §7 forbids presenting reach
  as enforced when it is not. A runner that passes the network or none serves `connect: "any"` and refuses a list.

### 20.2 Check

- **`WL-33`:** a grant entry with no `allowances.reach` refuses an `apply` whose description requests reach: `403`, no
  run written. The same entry with `allowances.reach: {connect: "any"}` admits it. An entry naming one origin refuses a
  request for `"any"`. **29 live rows** (19.1).

**Realization.** Rests on core §3.6 and §5.6 `allowances`, 14.1, 15, and APPLICATION §7's `reach`. No core change, no
new operation. **Configuration space:** adds the grant writer's choice of reach per entry.

## 21. Amendment 13 — 2026-12-16: a run's live log is its own subtree, and its vocabulary is recorded

**Source:** the first build of §3.6's live half. The reader landed in the SDK, and the supervisor's writer was built
as a patch against the first kernel. A 462-second build had shown nothing for 462 seconds, because only the end half
of §3.6 was built. The build chose the log's vocabulary. Its builder asked whether the log should move out from under
the run, as the process bridge's output did (that proposal's Amendment 8, §19.1).

### 21.1 The log moves out from under the run `[MUST]` (replaces §3.6's last bullet)

**The reason is a grant's reach, not consistency with the process bridge.** A subtree grant covers every path below
its prefix (core §5.4), and nothing in a grant subtracts a child. While the log sits at
`host/workload/{name}/runs/{id}/log`, a grant that lists an instance's runs also reads what every run printed. A build
prints what it was handed: a token in an environment variable, a URL with credentials, a private path. A list of runs
(which step ran, whether it ended, what it produced) is a different thing to grant than their consoles.

| path | holds | reached by |
|---|---|---|
| `host/workload/{name}/runs/{id}` | the run record (§3.6) | `system/tree` `get`: listing and inspecting |
| `host/workload-log/{name}/{id}/log` | the live log's head (the append log's §2) | `system/tree` `get`, `system/subscription` `subscribe`: reading and watching |
| `host/workload-log/{name}/{id}/log/N` | page N | the same |

- **A reader handed a run finds its log by this rule**, from the instance's name and the run's `id`, with no field.
  The writer binds the head **before** the inputs are laid out, so a reader handed a starting run finds one.
- **At the end, the record's `log` names the retained bytes**, as §3.6 says. The end is written after the record and
  its kept copy, so a reader told *ended* finds the run ended and the bytes served.
- **The grants this makes expressible.** A grant over `host/workload/{name}/runs/*` lists runs and reads no log. A grant
  over `host/workload-log/{name}/*` reads and watches every run of one instance. A grant over
  `host/workload-log/{name}/{id}/*` reaches one run's log. Each read is two entries, one for `system/tree` with `get` and
  one for `system/subscription` with `subscribe` (the process proposal's 19.4).
- **Collection:** an ended run is removed whole, its log's head first, then its record, as the process proposal's 17.3
  removes a process.

### 21.2 The vocabulary, recorded as the first build chose it

The append log's §2 leaves tags to the instance, and its §6 names this instance's end record as *the instance's final
status*.

| | |
|---|---|
| head and page tags | `host/workload/log-head`, `host/workload/log-page` |
| a page item | `{bytes}`: what the run printed, in order |
| the end record | `{state, ? exit_code, ? ended_by, ? log}`: §3.6's fields of the same names, copied from the ended record, with `log` naming the retained blob |
| cut, retain | the writer's (§7); the first build cuts at 32 KiB or 500 ms and retains 2 MiB, dropping the oldest. Nothing is held only in the live log: the whole of it is `log` at the end |

- **[MUST NOT]** A failed write to the live log ends the run. It ends the live log, and the end record is written
  when the run ends.
- **A host that writes no live log** serves the record and, at the end, `log`. A reader says the log can be read once
  the run ends.

### 21.3 Checks

- **`WL-34`:** a run that prints, sleeps, and prints again: a reader holding a grant over
  `host/workload-log/{name}/{id}/*` reads the first line during the sleep, and the ended log holds both lines.
  **Mutation:** the log written only at the end (nothing read during the sleep).
- **`WL-35`:** a grant of `get` over `host/workload/{name}/runs/*` lists the run and reads its record; a `get` of any
  path under `host/workload-log/{name}/` is refused `403 capability_denied`. **31 live rows** (19.1).

**Realization.** Rests on §3.6, the append log's §2 and §6, core §5.4 (a subtree pattern), the process proposal's 17.3,
19.1 and 19.4, and `system/tree` `get` and `system/subscription` `subscribe`. No operation, field or code. **One path
moves.**

---

## 22. Amendment 14 — 2026-12-17: a run whose payload has exited is `ending` while its outputs are kept

**Source:** the first host's press, through a real desktop. A run said `starting`, with no log, for about 50 seconds
while its supervisor laid out the inputs. After the payload exited it said `running`, with an idle log, for about two
minutes while the supervisor kept the outputs. The builder asked for one of two things: new §3.6 states, or supervisor
lines in the live log that a reader can tell apart.

### 22.1 Which half is a gap

- **The first is not.** `starting` *is* the supervisor's work before the payload starts. §21.1 binds the log's head
  before the inputs are laid out precisely so that a reader handed a starting run finds one. A reader may say
  *preparing inputs* for `starting`, and that is the whole of what the state means.
- **The second is.** After the payload exits, `running` is false: nothing is running but the supervisor. And `ended`
  cannot be written yet, because §21.1 promises that a reader told *ended* finds the bytes served. No word in §3.6
  says *the payload is done and the run is not*.

### 22.2 `ending` `[MUST]` (amends §3.6's `state`)

```cddl
  state:       "starting" / "running" / "ending" / "ended" / "failed-to-start" / "lost",
```

- **[MUST]** When the payload exits, the supervisor writes `state: "ending"` with `exit_code` (where the runner
  reports one) and `ended_by`, **before** it keeps any output. `ended_at`, `outputs` and `log` are written with
  `ended`, as before.
- `starting` and `ending` are the supervisor's two phases on either side of the payload, and they are named alike for
  that reason. A run that fails while ending is `ended` with `reason`, as any end that kept less than it should.
- **What `ending` is not**: a success. `exit_code` says how the payload ended, and the run is not over until `ended`.

### 22.3 The live log stays the payload's `[MUST NOT]`

**[MUST NOT]** The supervisor writes its own lines into the live log as page items. §21.2 defines a page item as
*what the run printed*, and a run's log is evidence: two runs of one step are compared by what they printed, and a
supervisor's line would make two identical runs differ. **What the supervisor is doing is the record's `state`**,
which a reader already watches beside the log.

### 22.4 Check

- **`WL-36`:** a job that prints, exits 0, and whose output is large enough that keeping it takes measurable time: a
  reader watching the run record sees `running`, then `ending` with `exit_code: 0`, then `ended` with `outputs`. The
  live log holds only what the payload printed. **Mutations:** `running` held until `ended` (no `ending` observed),
  or a supervisor line in the log.

**Realization.** Rests on §3.6, §21.1 and §21.2, and `system/tree` `get` and `system/subscription` `subscribe` to
watch a record. **One state value; no operation, field or code.**


## 23. Amendment 15 — 2026-12-18: an input is admitted at a path the apply names; an output is bound under its run; an instance may be grouped, and a group is what a grant scopes `[MUST]` (B-578; §3.3, §4.1, §4.2, §16.2, §17.1, §18.1)

**From the first host to run a build's steps on the caller's own capability** (`PROPOSAL-APP-CONVENTION-BUILD-FILE`
§11, §12). Armed, each step's `apply` is the caller's, so the caller must read every input. Every input was at the
held prefix (§17.1, *"inputs stay as they are"*). That prefix is one namespace for every bundle the host holds, so a
grant that admits one caller's inputs reads every caller's. The same holds for `app/builds/runs/` and
`app/builds/inputs/` (§16.2): **a namespace keyed by content is one namespace for every principal**, because the
content store dedups across them. `PROPOSAL-APP-CONVENTION-REPOS` 13g.1 met this for files and keyed the proof by the
repository. This amendment does the same for a workload: **authority lives on paths a grant writer can scope, and
every content-keyed index lives inside one.**

### 23.1 An instance may be grouped `[MUST]` (amends §3.5's `name`)

- **`name` is one segment, or `{group}/{name}`.** The instance is at `host/workload/{group}/{name}`, its runs at
  `…/runs/{id}`, its live log at `host/workload-log/{group}/{name}/{id}/log` (§21.1).
- **[MUST]** An instance's own segment is never `runs`, `ports` or `offered`. A group is never also an ungrouped
  instance's name, and never `offered` (§13: `host/workload/offered/{kind}`). Either is `400 invalid_params`.
- **A grant over `host/workload/{group}/*` covers every instance in the group and their runs**, and one over
  `host/workload-log/{group}/*` their logs. Path patterns match by whole segments (core §5.4: a trailing `/*`), so a
  group is the only way to scope a grant to several instances that is not a grant over all of them.
- One level only. Every road named so far, a repository's steps, needs one. A deeper one waits for a caller who
  needs it.

### 23.2 An input is admitted at a path the apply names `[MUST]` (replaces §4.1's `inputs: input → bundle name`; B-578's member, 18.1's readable road)

```cddl
input-binding = { bundle: hash, from: input-source }   ; bind.inputs: { * io-name => input-binding }
input-source  = { path: tstr }                         ; a tree path the bundle is bound at
              / { prefix: tstr, version: hash }        ; a versioned prefix, and a version of its history
```

- **`{path}`** admits the input when a `get` of `path` by the caller passes `check_caller_path` in `system/tree`'s
  frame (core §6.3), and the tree bound there is `bundle`, as `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3 binds a
  held bundle (a directory root as its tree under `path`, a file root as the entry at `path`). A held bundle's prefix
  is one such path, and an earlier run's output is another (23.3). **The held prefix is not special.** A host whose
  grant writer gives its callers `get` over it admits through it as before.
- **`{prefix, version}`** admits it when a `get` of `prefix` by the caller passes `check_caller_path` in the frame of
  the handler that serves the prefix's history, `version` is a version of that history (`EXTENSION-REVISION` §3.1),
  and `bundle` is that version's bundle, **derived by the supervisor** as `PROPOSAL-APP-CONVENTION-REPOS` 13g.3 derives
  it (the version's trie, deletion markers removed). The supervisor never takes the bundle from the request alone.
- This is core §6.8 *Readable*, with nothing added: the entity is bound at a path the operation names, or reachable
  from a versioned prefix through the references its history keeps. **The supervisor never searches for a path**
  (§6.8), and a name alone admits nothing, which §4.2 already said.
- **Refusals**, before a run record: a source the caller cannot read is `403 capability_denied` (WL-7, unchanged). A
  readable source that does not bind `bundle` is `400 invalid_params`, naming the input. The caller can already read
  the source, so this answer tells it nothing it could not read.
- **`bundle` is stated although a version derives it:** it is what the run record's `inputs` and PACKAGE's key name,
  and a stated name lets the supervisor refuse a mismatch before anything runs.
- **The description and its stack** stay *supplied* (§18.1). The same `input-source` serves them when a caller needs
  the readable road. It is not taken now.

### 23.3 An output is bound under its run `[MUST]` (amends §3.3's *held*; answers §7 question 4)

- **[MUST]** Each output is bound, with `ended`, under **`host/workload/{name}/runs/{id}/outputs/{io-name}`**, laid
  out as `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3 lays out a held bundle. **That binding is what holds it.** Content is
  held while it is bound at a path in the peer's tree (core §6.2), and unbound content may be collected (§6.3), so the
  output is kept while the run record is.
- **[MUST NOT]** The supervisor binds an output at the held prefix. That would make it readable to every reader of
  the prefix. A host that publishes an output as a held bundle does so as its own act, under its own grant.
- So an output is read **under the grants over its run's path**. That is §14.2 made concrete, and §7 question 4's lean
  is realized without a hash admitting anything. A later `apply` names the output as `{path}` (23.2).

### 23.4 The records a run hands on are bound in its group `[MUST]` (amends 16.2)

- **[MUST]** An `apply` with `build` names a grouped instance. An ungrouped one is `400 invalid_params`.
- The ended run is bound at **`app/builds/{group}/runs/{run_hex}`** and at
  **`app/builds/{group}/inputs/{input_hex}/{run_hex}`** for each value of `inputs`. So runs are found by input only
  in a group the reader may read, and one group's runs are never in another's index.
- **A group's writers are trusted by its readers.** A holder of `apply` in a group places runs that the group's
  readers find by input and may reuse (§4.1: *a requester that wants a cached output reads the earlier run*). A
  grant writer who would not trust a principal's runs gives it a group of its own. Across groups, nothing is
  reused. The content store still holds one copy of identical bytes, and sharing between groups goes through
  statements and substitutes, which verify by content (`PROPOSAL-APP-CONVENTION-BUILD-FILE` §4).

### 23.5 Checks

- **`WL-37`** two callers, each granted `apply` and `get` in its own group, apply one description over the same inputs:
  each lists only its own group's runs by input, and a `get` of the other's output path is refused.
  **Mutation:** records bound at an ungrouped `app/builds/runs/` (each lists both).
- **`WL-38`** an input named `{prefix, version}` by a caller who reads the repository and holds no read of the held
  prefix: the run starts, and its record's `inputs` names the derived bundle. A caller who reads neither: `403`.
  **Mutation:** a held bundle name admitted alone (the second caller's run starts).
- **`WL-39`** a run's output named as `{path}` by a second `apply` in the same group: admitted. The same `apply` by
  a caller with no `get` over the group: `403`, no run record.
- **`WL-40`** a `{path}` input whose binding is another tree than `bundle`: `400 invalid_params` before a run
  record. **Mutation:** the bound tree run under the stated name.

### 23.6 Corrections to the body

| where | before | now |
|---|---|---|
| §4.1 `apply`'s `bind` | `inputs`: input → bundle name | `inputs`: input → `input-binding` (23.2) |
| §3.3 second bullet | *held* by the supervisor's peer (§2.3 there) | bound under its run (23.3) |
| §4.2 row 4 | inputs fetched under the caller's authority | admitted at the source the binding names (23.2) |
| 16.2's row | `app/builds/runs/{run_hex}`, `app/builds/inputs/{input_hex}/{run_hex}` | under `app/builds/{group}/` (23.4) |
| 17.1 *"Inputs stay as they are … at the held prefix"* | the held prefix | 23.2 |
| 18.1 *"the same road B-578 needs for inputs"* | owed | built for inputs (23.2) |
| §7 question 4 | open, with a lean | answered (23.3) |

**Realization.** Rests on core §5.4 (whole-segment patterns), §6.2 (bound is held), §6.3 `check_caller_path`, §6.8 *Readable* ·
`EXTENSION-REVISION` §3.1 (a version of a prefix's history) · `PROPOSAL-APP-CONVENTION-REPOS` 13g.1 (keyed by what a
grant scopes) and 13g.3 (a version's bundle) · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3 (the layout) · PACKAGE
A6-2. **Adds one binding shape and one optional path segment. No operation, record or code.**

## 24. Amendment 16 — 2026-12-19: a group is never a name `app/builds/` binds beside its groups `[MUST]` (amends 23.1; reads 23.4)

**From the second build of §23** (R-19c-2). 23.1 reserves names so that `host/workload/` stays unambiguous. 23.4 then
makes the group a segment of **`app/builds/`** as well, and `app/builds/` has a member beside its groups that is not a
group: PACKAGE §2's **`provenance/`**, where a builder's records about an output are found from the output's name alone
(PACKAGE P10). A group named `provenance` would file its runs at `app/builds/provenance/runs/…`. A grant over
`app/builds/provenance/*`, which a grant writer gives to anyone who should read provenance, would then read that
group's runs and index. That is the cross-group read 23.4 exists to prevent. Path patterns match by whole segments
(core §5.4), so **a caller-chosen segment that equals a fixed sibling merges their authority.** No binding collides:
this is about authority, not storage.

- **[MUST]** 23.1's second bullet gains: **a group is never a name that `app/builds/` binds beside its groups:
  `provenance`.** `400 invalid_params`, as 23.1's other names.
- **A convention that binds another fixed member directly under `app/builds/` adds its name to this list in the same
  amendment.** The list is the set of such members, and each one is reserved for the same reason.
- **`runs` and `inputs` are not on the list.** 23.4 refuses an ungrouped build, so nothing in this design binds
  `app/builds/runs/` or `app/builds/inputs/`. A host that still writes a flat index refuses those names itself while it
  does.
- **`provenance` stays flat.** Moving it under the group would also close this, but provenance is keyed by the output's
  content, and a reader holding only an output's name would then need to know the group first.

| row | requirement |
|---|---|
| `WL-41` | `apply` naming the group `provenance`: `400 invalid_params`, nothing written. A grant over `app/builds/provenance/*` reads no run. **Mutation:** `provenance` admitted as a group |

**Realization.** Rests on core §5.4 (whole-segment patterns) · 23.1, 23.4 · PACKAGE §2, P10. **Reserves one name. No
operation, record or field.**

## 25. Amendment 17 — 2026-12-20: what a peer may collect (`GUIDE-GC` §9)

**From** the GC sweep (backlog B-575, and B-560's A-13m-3): every run is kept, with its log and outputs, and nothing
said what a peer may reclaim. 19.3 makes this declaration part of the fold condition. At the fold it becomes the
extension's *Lifecycle and retention* section. **Read with PACKAGE §13-A7**, which declares the records a run hands
on, so that the two say one thing.

### 25.1 The declaration

- **Entities.** The instance at `host/workload/{name}` (23.1: or `{group}/{name}`), its ports (§3.4) and a service's
  `state` prefix (§3.5). The run record at `…/runs/{id}` (§3.6), its live log at `host/workload-log/{name}/{id}/log`
  (21.1), the `log` blob it names at the end, and its outputs bound at `…/runs/{id}/outputs/{io-name}` (23.3). The
  description, the stack and the environment entity `apply` admitted (17.1). The terminals a run binds, which are
  process records at `host/process/workload/{name}/{id}` (the process proposal 13.2, 19.3).
- **Retained as declared effects** (core §6.2): the description an instance names in `description` or `previous`, with
  the stack and environment entity it was admitted with, is held while the instance is bound. `rollback` reads
  `previous`.
- **Functional state.** An instance, whatever its `status`, with its `state` prefix, its ports and its slots' folders:
  a stopped service starts again from them (§4.1 `start`), and `state` is the service's own data. **A peer does not
  collect them.** Nothing in this extension removes an instance; removing one is its owner's tree removal. A run that
  is `starting`, `running` or `ending`, with its log, its terminals and the reservation it counts (§4.1).
- **Historical.** A run that is `ended`, `failed-to-start` or `lost`. A peer may remove one **whole: each terminal as
  the process proposal removes a process (22.8), then the log's head, then the log's pages, then the outputs, then the
  record.** The record goes last because it says how the run ended, so a reader who finds it knows that what is
  missing was removed rather than lost. 21.1's collection bullet reads this way.
- **The two couplings.**
  - **Idempotency.** A run record carries the `idempotency_key` of the apply that caused it, and is what answers a
    repeat (§4.1). Once a peer removes an apply's runs, a repeat of that key starts a new run. How long a peer keeps
    ended runs is how long a repeat is recognized, and the choice is the peer's (the process proposal's 17.3, the same
    coupling).
  - **Outputs by path.** An output is held by its binding under its run (23.3), and a later `apply` names it by that
    path (23.2). Removing the run unbinds the output, and an `apply` naming it there is then refused as 23.2 refuses a source that does not bind its `bundle`.
- **What removing a run does not remove.** The same run entity bound under `app/builds/{group}/` (23.4), and the
  `build-provenance` records about its outputs (PACKAGE §2), are PACKAGE's bindings and follow PACKAGE §13-A7. A peer
  removing a run here removes neither. **The evidence that a run happened may outlive the bytes it produced.**
- **Retention knobs.** None in this extension. Retention of ended runs is the peer's policy, as the process proposal's
  §4.5 leaves a process's.
- **Cross-peer.** A requester that read an output or received a result by `deliver_to` (§4.2) holds what it fetched.
  Removing a run here does not reach it, and nothing here requires that it should.
- **Cross-extension.** The append log's 10.2 (the live log), the process proposal's 17.3 and 22.8 (terminals), PACKAGE
  §13-A7 (the records a run hands on), `EXTENSION-INBOX` (a delivered result is the inbox's), and
  `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3 (an output a host publishes as a held bundle is held by that act, not by
  the run).
- **Conformance impact.** None. When a peer collects is local; what a repeat does after a run is removed follows from
  §4.1 and is not a separate check.
- **Signatures kept after the request.** The capability chain the instance names in `capability`, and any capability
  delegated to the workload at `apply` (§4.2), are stored authority, kept by the supervisor's peer while the instance
  is bound and released when it is not (core §6.2). No reader other than the supervisor relies on them.

**Realization.** Rests on core §6.2 (bound is held; a retention ends when its authority is no longer bound) · §3.5,
§3.6, §4.1, §4.2, 17.1, 21.1, 23.2–23.4 · the process proposal 13.2, 17.3, 19.3, 22.8 · the append log's 10.2 · PACKAGE
§13-A7 · `GUIDE-GC` §2, §3.6, §9. **A declaration; no operation, field or code.**
