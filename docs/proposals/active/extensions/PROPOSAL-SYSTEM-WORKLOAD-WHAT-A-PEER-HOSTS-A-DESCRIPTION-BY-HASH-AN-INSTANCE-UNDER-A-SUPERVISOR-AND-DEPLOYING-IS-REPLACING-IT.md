# PROPOSAL — `host/workload`: what a peer runs — a description by hash, an instance under a supervisor, a job that hands back its outputs, and deploying is replacing it

**Status:** DRAFT 1 — 2026-12-08. **A prototype specification: build against it; operation names and fields are
settled by the first two builds of it.** What changed from DRAFT 0: §9. **Amendment 2 — 2026-12-10 (§10):** a third lifecycle, `attended`; a grant names the lifecycles it admits; a caller's withdrawal of an attended run ends its request, not the run. PLACEHOLDER (DRAFT 0) 2026-11-20.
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
- **Under a supervisor no person is present** (*replaced by Amendment 2, §10.1: under `job` and `service`*): `files`, `folder_pick` and `opens` are requests it does not provide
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
- **The log** is an append log at `host/workload/{name}/runs/{id}/log` while the run runs, watched as a process's output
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
