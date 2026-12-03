# EXPLORATION — workloads and their disks: an image is content, an instance owns its state, a volume is a folder, and placement is a composition

**Status:** Exploration (design record). Not a proposal, not normative. **Date:** 2026-11-20.
**Question:** what does it take for a person's peers to run services, containers and virtual machines, and to move them
between machines with their disks, and where does each part sit in `SYSTEM-ARCHITECTURE` §2's stack?
**Reads:** `EXPLORATION-EXECUTION-SUBSTRATE-ORCHESTRATION` (sense → schedule → actuate, the five-layer family) ·
`EXPLORATION-RUN-ENVIRONMENTS-AND-WORKLOAD-ACTUATION` (WASM first, the world as a capability manifest) ·
`ANALYSIS-SUBSTRATE-CONVERGENCE-COMPUTE-DEVICE-SCHEDULER` (`offered` is one hostability contract) ·
`EXPLORATION-SPIKE-REPO-BUILD-ENVIRONMENT-…` §3 (the VM that is already a tree) ·
`EXPLORATION-A-PEERS-BOUNDS-ARE-ITS-RUNTIMES-…` (the peer as the unit of partition) · `PROPOSAL-SYSTEM-DEVICE` §7 ·
`PROPOSAL-APP-CONVENTION-APPLICATION` §5–§6 (requests, slots) · `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §5 (a machine is
an app) · `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` · `EXTENSION-CONTENT` · `EXTENSION-REVISION` · `EXTENSION-SUBSTITUTE`.
**Companion:** `PROPOSAL-EXTENSION-BRIDGE-PROCESS-…` (the lightest driver, drafted as a placeholder beside this).

---

## §0 The short version

1. **Nothing here needs a core change, and most of it is already designed.** Sensing, the driver family, the WASM-first
   path and the hostability contract were settled in the execution-substrate studies. What was never written down is
   **the disk**, **the seam between a workload and the person's files**, and **where scheduling sits**.
2. **A disk is three things with three owners.** The **image** is immutable content, named by hash, shared by every
   instance and every holder. The **instance state** is the writable difference, owned by one instance. A **volume** is
   data that outlives any image, and it is **a folder of the person's files bound into the workload through a slot**.
   Keep the three apart and moving a machine costs its difference, not its disk.
3. **A workload description is one record, read by two kinds of host.** In a browser a machine is an app the person
   opens; on a server it is a service a supervisor keeps running. The description is the same; the owner of the
   lifecycle differs. Whether the description is a convention is decided by whether two independent hosts must run one
   description, and two drivers that could already do so exist: a browser emulator and a host container runtime.
4. **Placement is a composition, not an extension.** A scheduler reads `offered` and capacity on candidate peers,
   chooses, and starts the workload on the chosen peer under a grant held there. Its reservation ledger is its own
   state. **No quorum stands between a person and their own machine.**
5. **The order with the best return:** the process bridge, then the workload contract with two drivers, then the
   scheduler. The bridge is the smallest, its design was built once already, and it forces the security model every
   heavier driver inherits.

---

## §1 Where each part sits

`SYSTEM-ARCHITECTURE` §2 is the stack, and the word *layer* means a position in it. The parts of running things on
machines land in three positions, which is why the family has resisted being placed as one thing:

| part | what it is | position | why there |
|---|---|---|---|
| processes, terminals | the host's own process model and pseudo-terminal | **L5, bridge extension** | it reaches out of the system onto a foreign technology; the bridge guide's *assumed-present* kind |
| container images, registries | a foreign package format and its stores | **L5, bridge extension** | a reached-across bridge: a registry is a third-party store |
| sensing (`system/device`) | what this peer has and can host | **L2.5, system extension** | it owns one `system/` segment and describes the peer itself |
| the workload contract | what this peer runs: description, instance, lifecycle | **L2.5, system extension** | the system's own surface for what a peer hosts, independent of which technology runs it |
| placement, build, deploy, the fleet's records | compositions of the above across peers | **L5, application conventions** | they compose existing operations; a convention pins what two hosts must agree on |
| the fleet view | one person's screen over all of it | **a host's own choice** | nothing about it crosses a peer except what it reads |

**The family is a column through the stack, not a row in it.** A placement that called it *"the administration
layer"* would contradict §2, which reserves the word.

## §2 What a workload is

### 2.1 Description and instance

The spike's hypothesis, which the measured browser machine supports, is the starting point:

```
description   { engine, image, ? mounts: [slot], devices: { ? network: reach, ? console, ? display },
                resources: { requests, ? limits }, settings }
instance      { description: hash, ? state, placement, status }
```

- **The description is content-addressed.** It is a build input, a cache key, and the thing a person or a scheduler
  names. *Resume only if everything matches* becomes *resume only if the description hash matches*.
- **Devices are requests,** under the application convention's rule: declared by the workload, granted by the person,
  enforced by the host. Network is reach. A console is a stream. Files are slots (§3.3).
- **Requests are not limits.** A scheduler places on what a workload needs; a limit is a runtime ceiling a placement
  never sees (execution-substrate §4).

### 2.2 Two hosts, one description

| | a browser host | a server host |
|---|---|---|
| who starts it | the person, by opening it | a supervisor, by policy |
| who keeps it alive | nobody: it ends when the tab does | the supervisor: restart, health |
| the driver | a WASM emulator or a WASM component runtime | the host's container runtime, a microVM, a WASM runtime, a plain process |
| the same | the description, the image, the mounts, the requests | |

**A machine is an app in the first column and a service in the second**, and both readings are already in the corpus
(`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §5 for the first, the execution-substrate family for the second). They do
not conflict. The application envelope carries the description as one payload kind; the workload contract carries the
same description with a supervisor's lifecycle. **One description type, two lifecycle owners.**

### 2.3 Drivers

One contract, a driver per runtime, isolation chosen per workload (execution-substrate §5):

```
process (no isolation) → WASM component → container (shared kernel) → microVM → full VM
```

**A driver is the host's.** What crosses a peer is the description, the instance's status, and `offered`: the set of
driver kinds and host capabilities this peer can supply, which `PROPOSAL-SYSTEM-DEVICE` §7 owns and every admission
reads. A peer advertising a driver it cannot run mis-admits, which is why `offered` carries an accuracy MUST.

## §3 The disk

**The question that makes container and VM hosting hard everywhere else is how disks move.** Here, most of it is the
content model the system already has, once three things are kept apart.

### 3.1 The image: immutable content

An image is never written by an instance. It comes in two forms, and the content model holds both:

| form | example | as content | dedup |
|---|---|---|---|
| **a file tree** | a root filesystem shared into a guest over a file protocol; a container image's layers, each a tree | path → file record → blob: an entity tree | every unchanged file is one blob across versions and across images; **measured** on a deployed browser machine, where a resumed visit fetched about a dozen of 2,800 blobs |
| **a block image** | a raw or copy-on-write virtual disk | one blob, cut into chunks | across versions, by chunk; **unmeasured**. Content-defined chunking finds shifted regions; a block device's writes are aligned, so a fixed chunk size matching the block size may dedup better. The blob declares its chunking, so either is expressible |

**Fetching an image is a substitution by hash** (`EXTENSION-SUBSTITUTE`): any holder may serve it, and a target that
holds an earlier version fetches only what changed. A container registry is then one more source, through a bridge
(§3.5).

### 3.2 The instance's state: the writable difference

| image form | the state | a snapshot | a move |
|---|---|---|---|
| file tree | an overlay prefix the instance owns: paths it wrote, everything else read through to the image | a version of the overlay (`EXTENSION-REVISION`), so **a machine's disk has history** with no new mechanism | the image by hash (usually already held) + the overlay's closure |
| block image | a writable copy of the blob | re-chunk the device: unchanged chunks keep their hashes, so a snapshot's new bytes are the blocks written | the snapshot blob's missing chunks |

**What is not content.** A running block device changes under the reader, so a snapshot needs the device quiet: the
workload stopped, or its filesystem frozen. A snapshot taken otherwise is a crash-consistent copy at best, and the
contract must say which one it took rather than imply the first. **Live migration is out of scope**: it moves memory,
not disks, and nothing here helps with it.

**Secrets.** A disk snapshot carries whatever the guest wrote, keys included. An instance's state is the instance
owner's and is never published as a side effect of a move, the same rule as a file write.

### 3.3 The volume: a folder of the person's files

Data that must outlive an image upgrade — a database's files, a service's configuration, a media library — is **not
part of the disk**. It is a folder:

- **The workload names a slot** (*database, read-write*), never a path, under the application convention's slot rule.
  The person, or the policy that deploys it, binds a folder.
- **Everything the person's files already do applies:** sync across their devices, sharing, history, backup, a mount
  of a disk folder through the filesystem bridge.
- **Upgrading the image never touches the volume**, and moving the workload re-binds the slot on the target to the
  same folder, synced there or followed there.

**This is the seam between the file hub and workloads, and it is why the two families meet without either owning the
other.** A container's data directory is one of the person's folders.

### 3.4 Moving and copying

```
cold move:  stop → snapshot the state → the target fetches the description, the image and the state by hash
            (most already held) → re-bind the slots → start → the source releases
copy:       the same without the release; two instances of one description, each with its own state
```

**The cost of a move is the difference, not the disk.** That is the property container and VM hosting usually buys
with a shared storage system, and here it falls out of content addressing.

### 3.5 Container images are already content-addressed, in someone else's names

An OCI image is a manifest naming a configuration and layers by digest. It is content-addressed already, under a
different hash and a tar framing. **Reaching it is a bridge, the reached-across kind**: pull from a registry into
blobs and a mapping record from the foreign digest to the entity hash (the bridge guide's sixth question), and
optionally serve as a registry from held blobs. The runtime that runs the image is a separate thing — a driver — and
the two should not be one specification.

## §4 Placement

### 4.1 A composition, not an extension

A scheduler does three things, and every one of them is an operation the system already has or a draft names:

1. **read** `offered` and capacity on candidate peers (`system/device`; total, available, reserved);
2. **choose** — the scheduler's own logic: requests against available, constraints, affinity, the person's
   preferences. This is local policy, and two schedulers may choose differently without disagreeing at any seam;
3. **start** the instance on the chosen peer, under a grant the scheduler holds there.

**Its reservation ledger is its state, not the device's.** Sensing is a snapshot; *which workloads hold how much* is
accounting, and folding it into the sensor is the conflation every orchestrator avoids (execution-substrate §3,
convergence §3).

**What becomes a convention** is only what another party reads: the placement record (*this instance runs there*), if
a fleet view or a second scheduler must read it. Until two readers exist, it is the scheduler's own.

### 4.2 What is deliberately absent

- **No consensus control plane.** A person's two machines must be able to run a workload with one of them off. A
  scheduler that needs a quorum to start a container on the machine in front of the person has failed the use case.
- **No overlay network.** A workload's reach is a request, granted and enforced by its host; peers reach each other
  through the network extension's transports, which already traverse NAT.
- **No configuration language as the interface.** The interface is the description, an entity; a text format that
  renders to one is a host's convenience.

### 4.3 Until there is a scheduler

**The person picks the machine.** Every step of §2 and §3 works with placement done by hand, and a scheduler is an
upgrade to a running system rather than a prerequisite for one.

## §5 The peer as a workload

A peer binary is an artifact like any other: built, attested, substituted by hash. **A supervisor that runs workloads
can run a peer**, and upgrading a peer is then a workload replacement: fetch the new artifact, start it beside the old,
check health, switch, release.

- **What two implementations of a peer must agree on is what is observable, not their files on disk.** A peer's data
  directory, configuration file and service unit are each implementation's own. What a fleet reads is the build a peer
  runs (an artifact hash with its provenance), the extensions and versions it speaks, and its status. Pinning the
  observable surface and leaving internals to converge is the corpus's standing discipline.
- **Version tolerance across a fleet** rests on what already holds: the locked wire core, unknowns ignored, extension
  versions declared. **What does not exist is an upgrade order** — which peer moves first when a change is breaking.
  That is open, and a fleet of more than two machines meets it at the first breaking change.

## §6 Build, integration and deployment, as compositions

Each is a composition over the parts above; none is a new primitive:

| flow | composes |
|---|---|
| **build** | a recipe (the missing entity, spike §2), a build workload, a `build-provenance` attestation over the artifact (`PROPOSAL-EXTENSION-PACKAGE`), publication through `EXTENSION-SUBSTITUTE` |
| **integration on change** | a subscription on a branch (`EXTENSION-REVISION`, `EXTENSION-SUBSCRIPTION`) that starts a build workload |
| **deployment** | substitute the artifact by hash, replace the workload, check health, roll back to the previous description hash |
| **distributed build runners** | placement (§4) applied to build workloads |
| **reproducibility** | two builders' attestations over one input triple naming one artifact hash |

**The verb that survives every step is the build interface a project already exposes.** The entity-native form records
its inputs and outputs as entities; it does not replace how a project builds.

## §7 The order, and what each step unblocks

| step | rests on | unblocks |
|---|---|---|
| **1. the process bridge** (placeholder drafted) | a namespace ruling for assumed-present bridges; grants; the stream vocabulary (step 2) for streaming output | a terminal on another machine; running a command; deployment's swap step; the lightest workload driver |
| **2. the stream vocabulary**: a chunk cut at a time or size limit, an order and an end, over the landed growth shape (`SYSTEM-DATA-EXCHANGE` §2.5: a bounded head plus key-addressed pages) — terminal output, a process's log, a conversation's per-participant log, a live stream | `SYSTEM-DATA-EXCHANGE` §2.5, `EXTENSION-CONTENT`, `EXTENSION-SUBSCRIPTION` | streaming output without a new core primitive; chat; build logs |
| **3. the workload contract** (`system/workload`) and the description record, with two drivers | `PROPOSAL-SYSTEM-DEVICE` (`offered`); steps 1–2 | services, containers and machines on a person's peers; the cross-host convention test |
| **4. the disk**: tree images first, block images after one measurement | `EXTENSION-CONTENT`, `EXTENSION-REVISION`, `EXTENSION-SUBSTITUTE`; the file convention for volumes | moving and copying workloads |
| **5. the container image bridge** | step 3; the bridge guide | the existing world of packaged software |
| **6. placement** | steps 3–4 on two or more peers | scheduling; distributed builds |
| **7. build, deploy, the peer as a workload** | steps 3, 6; the package draft's attestation | the system building and upgrading itself |

**Why the process bridge first, though container hosting is the larger prize.** It is the smallest specification; its
design was built and run once; it is the step that deploys every later step; and it is where the security model gets
decided — default-deny, a record of every run, and the rule that **a working directory is where a process starts,
never a boundary it cannot leave** (the companion proposal's §4). Every heavier driver inherits that model, so getting
it wrong in the lightest one would be paid for in all of them.

## §8 What this does not establish

- No type here is specified. The sketches make the questions concrete.
- **Block-image dedup is unmeasured.** The tree-image figure describes one deployment and shows the shape, not a
  benchmark.
- Whether the description is an application convention or a part of the workload extension is the cross-host test of
  §2.2, not settled here.
- Upgrade order across a fleet (§5) and live migration (§3.2) are open.
