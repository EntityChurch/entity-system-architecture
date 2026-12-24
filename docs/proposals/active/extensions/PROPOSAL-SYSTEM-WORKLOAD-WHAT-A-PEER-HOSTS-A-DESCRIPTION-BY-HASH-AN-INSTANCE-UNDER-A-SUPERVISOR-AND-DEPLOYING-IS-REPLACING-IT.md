# PROPOSAL — `host/workload`: what a peer hosts — a description by hash, an instance under a supervisor, and deploying is replacing it

**Status:** PLACEHOLDER (DRAFT 0) — 2026-11-20. **A sketch, written so the shape stops being re-derived.** It is not
a numbered draft; the records and operations below are working names. Its trigger is a host that wants to keep a
service or a container running (`EXPLORATION-WORKLOADS-AND-THEIR-DISKS-…` §7, step 3).
**Amendment 1 — 2026-12-05 — placement:** the namespace is **`host/workload/`**, not `system/workload/`
(`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a; register `NS-8`). A workload is a foreign program that acts with the host
account's authority; it fails every one of the guide's §4.0 questions for `system/`, and placing it there would hide
host authority from a reviewer reading a grant. Paths below are re-spelled; nothing else changes. The file's stem keeps
the old name until the next numbered draft, because citers name it.
**Target:** an extension outside the entity system's own set, owning `host/workload/`, beside the host's platform facts
(`host/platform/`, `PROPOSAL-SYSTEM-DEVICE` Amendment 2).
**Proposes:** the extension; no change to any landed specification.
**Rests on:** core §5–§6 grants · `EXTENSION-CONTENT` (an image is content by hash) · `EXTENSION-REVISION` (an
instance's writable state as a history) · `PROPOSAL-SYSTEM-DEVICE` §7 (`offered`: the drivers this peer can run) ·
`PROPOSAL-APP-CONVENTION-APPLICATION` §5–§6 (requests and slots) · `PROPOSAL-AN-APPEND-LOG-…` (a workload's log) ·
`PROPOSAL-EXTENSION-BRIDGE-PROCESS-…` (the authority of a plain process) · `EXTENSION-ATTESTATION` and
`EXTENSION-SUBSTITUTE` (an artifact's provenance and its fetch by hash).
**Term:** workload — a program a peer keeps running on someone's behalf under a supervisor, from a description
**Term:** supervisor — the part of a peer that keeps a workload's instance in the state it was asked for: starts it,
restarts it by policy, checks its health, stops it
**Term:** driver — the host's means of running a description: a plain process, a WASM runtime, a container, a microVM
**Companion:** `EXPLORATION-WORKLOADS-AND-THEIR-DISKS-…` §2, §5, §6, which this sketch implements.

---

## 1. What it is, and what it is not

**A workload is what a peer hosts.** It is started from a **description** — immutable, named by hash — and becomes an
**instance** — this peer's running copy of it, with its own writable state and status. A **supervisor** on the peer
keeps the instance in the state it was asked for: starts it, restarts it by policy, checks its health, stops it.

**It is not a process record.** `EXTENSION-BRIDGE-PROCESS` starts a program for a caller and reports how it ended;
nobody restarts it. A workload is kept alive by the peer. **It is not placement**: which peer runs a workload is a
composition over this extension and the host's platform facts (`EXPLORATION-WORKLOADS-AND-THEIR-DISKS-…` §4), and until a
scheduler exists the person picks the machine. **It is not a driver**: how a container or a VM is actually run is the
host's, and only what a driver can run crosses a peer, through `offered`.

**One description, two lifecycle owners.** A browser host runs the same description when a person opens it and ends
it when the tab closes; a server host runs it under this extension's supervisor. The description type is shared; the
lifecycle is this extension's (`EXPLORATION-…` §2.2).

## 2. The ladder

| step | what it rests on |
|---|---|
| an extension operation | none exists to keep something running. This is the hole |
| a composition a spec describes | deployment: substitute the artifact by hash, replace the instance, check health, roll back (§4.3) |
| a missing binding | the description and instance records (§3) |
| a convention's record | the description is shared with the application convention's `native` payload kind |
| the host↔app contract | the fleet view; a host's |

## 3. The records

```cddl
workload-description = {             ; content-addressed: its hash is its name
  engine:      tstr,                 ; the driver kind it needs, matched against `offered`
  image:       hash,                 ; immutable content: a file tree, or a chunked block image
  ? mounts:    [* slot],             ; folders of the person's files, bound at apply time
  ? devices:   { ? network: reach, ? console: bool, ? display: bool },
  resources:   { requests: any, ? limits: any },
  ? settings:  any,
  ? health:    { kind: "running" / "exit-zero" / "probe", ? probe: any,
                 interval_ms: uint, timeout_ms: uint, failures: uint },
  ? restart:   "never" / "on-failure" / "always"
}

workload-instance = {                ; at host/workload/{name}
  description: hash,                 ; what it runs now
  previous:    [* hash],             ; what it ran before, newest first — the rollback path
  ? state:     tstr,                 ; the prefix holding its writable difference
  status:      "pending" / "starting" / "running" / "degraded" / "stopped" / "failed",
  ? reason:    tstr,
  updated_at:  uint
}
```

- **The description is a build input, a cache key and the thing a person names.** *Resume only if everything
  matches* is *resume only if the description hash matches.*
- **Requests are not limits.** A placement reads what a workload needs; a limit is a runtime ceiling it never sees.
- **The log** is an append log at `host/workload/{name}/log`: the instance's console and its driver's output, with
  `retain` declared, so a service's log is watched exactly as a terminal's output is.

## 4. Operations

### 4.1 The surface — working names

| operation | does |
|---|---|
| `apply` | create or replace an instance from a description hash, with its slot bindings and a `request_id` |
| `start` / `stop` | move an instance to running or stopped |
| `get` / `list` | instance records under `host/workload/` the caller may read |
| `rollback` | apply the newest hash in `previous` |

### 4.2 Authority

- **Applying a workload is the authority of what it runs.** Under a `process` driver that is the process bridge's
  authority — the host account's (`EXTENSION-BRIDGE-PROCESS` §4.3). Under an isolating driver it is what the
  isolation leaves reachable. **A grant over `host/workload/` names the driver kinds it admits**, and a wildcard
  admits none of them, for the process bridge's reason: a broad grant issued before a driver existed did not consent to
  it.
- **[MUST]** A workload holds no capability unless one is delegated to it at apply time, and its OS permissions never
  become a grant.
- **[MUST]** A slot binds only a folder the applying caller can already read or write, with no more than that access.
- **The host can read what it runs.** A workload applied to a peer run by someone other than the caller that applied it exposes its
  writable state, and any key it holds, to whoever runs that peer. That is the same trust a group extends to a member
  who hosts its infrastructure (`EXTENSION-GROUP` §7.5), and placement inherits it.

### 4.3 Deploying is replacing an instance

**A deployment is `apply` with a new description hash**, and nothing else is a deployment mechanism:

1. fetch the artifact by hash (`EXTENSION-SUBSTITUTE`), and verify its provenance (`EXTENSION-ATTESTATION`) where
   the instance's policy asks;
2. start the new description beside the old (`update: beside`) or after stopping it (`update: replace`), as the
   description and the driver allow;
3. check health by the description's `health`;
4. on success, release the old and push its hash onto `previous`; on failure, stop the new, keep the old running or
   restart it, and record `failed` with the reason.

**This is why deploying is not a process.** A deployment by running a shell command on the target gives the deployer
the host account's whole authority on every machine it deploys to, and nothing records what was deployed. As an
`apply`, the deployer's authority is *replace this instance's description*, and the instance record says what runs and
what ran before.

**A rolling deployment across peers** is this, applied one peer at a time by whoever holds the grants, stopping at
the first failure. It is a composition. **The order in which peers move at a breaking change is open** (§6).

### 4.4 The peer as a workload

A peer binary is an artifact like any other, so a supervisor that runs workloads can run a peer, and upgrading a peer
is an `apply` on its instance. **What two implementations of a peer must agree on is what is observable**: the
artifact hash it runs with its provenance, the extensions and versions it speaks, and its status. Its data directory,
configuration file and service unit are each implementation's own.

## 5. The seven questions

| question | answer (lean) |
|---|---|
| **1. Authority assignment** | an instance runs for the caller whose capability applied it; the record names it |
| **2. Capability translation** | protocol → host: a grant naming driver kinds, slots, devices and resource bounds. Host → protocol: **none** |
| **3. Namespace** | `host/workload/{name}` — the instance; its log beneath it |
| **4. Sync-state visibility** | `pending · starting · running · degraded · stopped · failed`, with a reason |
| **5. Cache invalidation** | the instance record is the supervisor's statement while it holds the instance |
| **6. Hash-identity translation** | the description is named by its hash; a driver's own container or VM identifier never leaves the host |
| **7. Idempotency on egress** | `apply` takes a `request_id`; applying the hash an instance already runs is a no-op |

## 6. Open

1. **Secrets.** A workload needs credentials, and **neither the description nor its settings may carry one**: a
   description is content-addressed, so it is cached, substituted and named by hash wherever it travels. A secret
   must be bound at apply time from a grant-gated source and never become content. The mechanism is not specified
   anywhere in the corpus.
2. **The upgrade order across a fleet** at a breaking change.
3. **The block-image disk**, until two versions of one raw image are measured under both chunkings
   (`EXPLORATION-…` §3).
4. **Whether `health` probes belong in the description** or in the instance's policy.

## 7. The prior design, and what carries forward

The pre-split design proposed peers on every machine and deployment by scripts: copy the artifact to the target, run a
shell command there to swap the binary and restart a service, check the peer's status, and stop a rollout at the first
target that does not come back. A supervisor variant ran on the build machine, polled for source changes, built,
tested and swapped a service peer.

| carries | does not |
|---|---|
| deploy one target at a time, stop at the first failure | deployment by a shell command on the target: it is the host account's authority (§4.3) |
| health checked after every switch | health as "the peer answered": the description says what healthy is |
| the same artifact verified by hash on two builders | an artifact identified by path; it is identified by hash |
| a supervisor that swaps a peer | a polling loop: integration on change is a subscription on a branch |

## 8. Conformance — checks to come

`WL-1` an `apply` without a grant naming the driver kind is refused, and a wildcard grant does not admit it · `WL-2`
applying the running hash starts nothing · `WL-3` a failed health check leaves the previous description running and
records `failed` · `WL-4` `rollback` applies the newest hash in `previous` · `WL-5` a slot binding beyond the
applying caller's own access is refused.
