**Superseded 2026-12-08 by** `PROPOSAL-HOST-VM-A-VM-SPEC-IS-RUNNER-AGNOSTIC-A-RUNNER-TRANSLATES-IT-AND-A-VM-STACK-IS-A-SPEC-PLUS-A-COMMAND`: restructured to its outer shape.

# PROPOSAL — `EXTENSION-HOST-MACHINE`: a machine is a description by content, and any engine that runs it is the same runner

**Status:** DRAFT 1 — 2026-12-08. A host may build against it. Field names are settled by the first two engines that
run one description; the rules of §4.2, §5 and §7 are not.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Target:** a new extension, `specs/extra-extensions/EXTENSION-HOST-MACHINE.md` v0.1.
**Tier:** extra extensions, the host kind (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2). An engine is part of what this
peer executes on, so the extension is stood on; unlike the process and filesystem extensions it is **optional**, and a
peer with no engine has no machine interface.
**Proposes:** the extension; two types, `host/machine/description` and `host/machine/engine`; one path,
`host/machine/engine/{engine_hex}`; the `machine` runner kind (its `offered` entry and its run-record entries). No
change to any landed specification.
**Configuration space:** adds four choices a peer makes: which engines it runs; whether it runs any description or only
listed ones (§5.2); the bounds it allows (processors, memory, run time); whether it grants reach to a machine at all.
Entered in the configuration-space register when folded.
**Rests on:** core §5–§6 grants · `EXTENSION-CONTENT` §1.2–§2.1 · `EXTENSION-SUBSTITUTE` §1, §4, §7.1 ·
`EXTENSION-ATTESTATION` §3.1, §5.4 · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.0, §4.1a · `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §3–§6.
**Depends on (drafts, each authoritative for its own rules):** `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2, §2.2, §2.3,
§3, §5 · `PROPOSAL-EXTENSION-PACKAGE` §2, §2.5, §3, §8, §11, §13-A3, §13-A4 ·
`PROPOSAL-SYSTEM-WORKLOAD-WHAT-A-PEER-HOSTS-A-DESCRIPTION-BY-HASH-AN-INSTANCE-UNDER-A-SUPERVISOR-AND-DEPLOYING-IS-REPLACING-IT`
(*the workload draft*) §3.2, §3.3, §3.6, §4.2, §4.6 · `PROPOSAL-SYSTEM-DEVICE` §4, §7, §7a ·
`PROPOSAL-APP-CONVENTION-APPLICATION` §7 (`reach`) · `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` (`app/program/port`) ·
`PROPOSAL-EXTENSION-BRIDGE-PROCESS-A-HOST-S-PROCESSES-AND-TERMINALS-REACHED-BY-GRANT-AND-A-WORKING-DIRECTORY-IS-NEVER-A-BOUNDARY`
§4.3 (containment is a runner's, not a process's).
**Terms:** machine — a guest computer with its own kernel, run by an engine from a description
**Terms:** engine — the host's means of running a machine: an emulator (in a browser or a process) or a hypervisor
**Terms:** guest — the software running inside a machine
**Terms:** share — a software tree presented to the guest as a file system, bound at run time to a job's input or output of the same name

---

## 1. What it is, and what it is not

**A machine is a description, named by its hash.** The description states everything the guest can observe: its
architecture and processor level, what it boots, its disks, the shares through which trees cross, its network, its
devices and its size. It names **no engine**. An emulator compiled to WebAssembly in a browser tab, an emulator in a
process and a hypervisor using hardware virtualization run the same description, and the guest cannot tell which.

**So the description's hash is the runner's identity.** A host lists it in `offered`, a plan names it for a step, a run
records it: admission and provenance read one identity (§5). The engine is the free variable, recorded in every run
and never part of the description. That is what lets runs under different engines be read as runs of one runner.

**It is not a lifecycle**: a running machine is a workload (§6). **It is not placement**, which reads `offered` and
capacity. **It is not a proof of execution**: a peer can show what it holds, never what it ran, so a run's claim to
have used a description under an engine is the signer's claim. What makes it evidence is agreement of outputs across
hosts and engines (`PROPOSAL-EXTENSION-PACKAGE` §13-A4).

## 2. The ladder

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, each step with the operation it rests on:

| # | step | rests on |
|---|---|---|
| 1 | an extension operation | a description, its disks and a share's tree fetched by hash: `EXTENSION-SUBSTITUTE` `consult`, `EXTENSION-CONTENT` `get`, verified on arrival · an output held: `system/revision` `commit` (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3) · a run signed: `system/attestation` `create` |
| 2 | a composition a spec describes | running a description: the workload draft's `apply`, as a job or a service (§6) · choosing a host: placement over `offered` and capacity (`PROPOSAL-SYSTEM-DEVICE` §4, §7) |
| 3 | a missing binding | none |
| 4 | a record two hosts must agree on | **the description** (§4) and **the engine record** (§5.1): two hosts running one description is what makes it a record rather than one host's format |
| 5 | the host↔app contract | a machine a person opens in a browser: an application payload kind, owed there (§12) |
| 6 | a host's own surface | how an engine is driven: its command line, its build, its option ROMs, its saved states (§5.4) |
| 7 | **a hole** | **three rules, designed here:** one runner identity for admission and provenance (§5); what a share presents for what a software tree does not carry (§4.2); `sandbox` derived from the description (§7) |

## 3. Namespace: `host/machine/`

```
host/machine/engine/{engine_hex}    an engine this host runs (§5.1)
```

- **`host/machine/` names the machines this host can run**, which are guests. It does not name the computer the peer
  stands on: those facts are `host/platform/` (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a), where *machine* was
  rejected because it is false in a browser. Here it is true wherever an engine runs, a browser included.
- **A running machine is not stored here.** It is a workload instance at `host/workload/{name}`, its runs and their
  logs beneath it. One lifecycle, one home.
- **A description is content, not a location.** `host/machine/description` is a type tag
  (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1). A description is kept wherever its user keeps it, named by hash in a
  plan, a workload description or a release, and fetched by hash. Only this host's engine records stay on the host.

## 4. The description

### 4.1 The record

```cddl
host-machine-description = {             ; type "host/machine/description"; its hash is its name
  arch:       tstr,                      ; the guest's instruction set: "x86_64", "aarch64", "riscv64"
  cpu:        tstr,                      ; the processor level the guest sees: "x86-64-v3", "armv8.2-a"
  boot:       { ? firmware: hash,        ; each the tree name of a one-file tree (SOFTWARE-TREE §2.2)
                ? kernel:   hash,
                ? initrd:   hash,
                ? cmdline:  tstr },
  ? disks:    [* disk],                  ; fixed content: part of the runner
  ? shares:   [* share],                 ; bound per run: where inputs and outputs cross
  network:    "none" / reach,            ; PROPOSAL-APP-CONVENTION-APPLICATION §7
  devices:    [* device],
  resources:  { vcpus: uint, memory_bytes: uint },
}
disk   = { tag: tstr, content: hash, form: "tree" / "block", device: tstr }
share  = { name: io-name, tag: tstr, mode: "input" / "output", device: tstr }   ; io-name: the workload draft §3.1
device = { role: tstr, device: tstr }    ; role: `app/program/port`'s vocabulary (console, display, …)
```

`device` names a guest-visible device model by its own standard's name (`virtio-9p`, `virtio-fs`, `virtio-blk`,
`virtio-console`, `virtio-rng`, a 16550 serial port). A device model is what the guest's drivers see, so it belongs
to the description; which engine emulates it does not.

### 4.2 The rules

- **[MUST] Engine-free.** A description names nothing only one engine understands: no command-line argument, no
  accelerator, no engine version, no option ROM an engine loads for its own devices. Those are the engine's (§5.1).
- **[MUST] Every byte by content.** Firmware, kernel, initrd and every disk are tree names
  (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2), fetched by hash and verified on arrival. A description naming
  anything by location or by a foreign name is refused.
- **A disk is a software tree, in one of two forms.** `tree` is a directory tree presented as a file system. `block`
  is a tree that is **one file, the raw bytes of the device**, named by that file's entry (§2.2's second case) and
  chunked as every software-tree blob is, so a block image has one name whoever produced it. **[MUST]** A block disk
  is raw: a container format (copy-on-write, compressed, sparse) is an engine's and is never named.
- **[MUST] A disk is never written.** A guest's writes go to a difference the run owns: discarded when a job ends, kept
  as the instance's writable state for a service. The next run sees the disk as named.
- **[MUST] Nothing that varies per run reaches the guest except through a share.** The command line, disks and devices
  are the description's, so a job's request and its sources are handed in as trees. An `input` share is read-only to
  the guest; an `output` share starts empty.
- **[MUST] A share presents what a software tree carries, and constants for everything else.** Bytes, the executable
  flag, links and empty directories as the tree holds them (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §5). For the rest:
  every modification time 1 (one second after the epoch), every owner and group 0, mode `0444` for a file and `0555`
  for an executable file or a directory on an input share, and no extended attributes: a query for one is answered
  *none*. *An engine's own defaults (the time of writing, writable modes) once made a guest's package manager rewrite
  every file it was handed; constants make every engine present one world.*
- **Lifting an output.** An output share's file system becomes a software tree as
  `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §3 produces one from a file system: bytes, flag, links, empty directories;
  owners, times and other bits dropped and reported per item.
- **[MUST] Network is `none` unless the description declares reach**, and declared reach is granted in full or the
  run is refused. The guest reaches exactly what was declared and granted.
- **[MUST] Resources are what the guest sees, exactly.** A build that sizes its parallelism to the processor count
  reads `vcpus`, so an engine presents `vcpus` and `memory_bytes` as named. A placement reads them as the machine's
  requirement, and a workload's `reserve` for a machine is at least them.
- **[MUST] The processor level is a ceiling.** An engine presents the named level and no feature beyond it.
- **[MUST NOT] A description carries a secret.** It is content: cached, fetched and named wherever it travels.

## 5. One description, any engine — the runner identity

### 5.1 The engine record

```cddl
host-machine-engine = {                  ; type "host/machine/engine": this engine as this host runs it
  name:          tstr,
  version:       tstr,
  digest:        hash,                   ; the files it runs from, as one software tree, option ROMs included
  mode:          "emulated" / "virtualized",
  host_platform: tstr,                   ; what it runs on: "x86_64-linux", "aarch64-darwin", "wasm32-browser"
  arch:          [+ tstr],               ; guest architectures it runs
  devices:       [+ tstr],               ; device models it presents
}
```

A host keeps one per engine at `host/machine/engine/{engine_hex}`. **A run carries a copy** (§5.3): the engine's
identity is evidence about the run. What never leaves the host is the engine's own identifiers for a running machine.

### 5.2 Admission

The machine runner kind's identity is `{ kind: "machine", id: <description hash> }` (the workload draft §3.2). Its
entry in `offered` (`PROPOSAL-SYSTEM-DEVICE` §7, the half that says what a host can run):

```cddl
offered-machine = { kind: "machine", engines: [+ hash], descriptions: [+ hash] / "any" }
```

- **[MUST] Admission compares the description.** A host admits a description when it is listed (or the host runs
  `"any"`) **and** one of its engines runs its `arch` and presents every device model it names. Otherwise it refuses,
  naming what is missing. **[MUST NOT]** An engine runs a description it cannot present exactly: no other
  architecture, no substitute device model, no other processor level.
- **This closes the runner-identity hole for machines** (`PROPOSAL-SYSTEM-DEVICE` §7a): `offered` names *which*
  runner by content, and a step naming a description gets those bytes, each disk verified on arrival. The engine is
  not pinned; a placement policy that prefers or excludes engines reads their records.
- **The accuracy rule holds unchanged:** an engine is listed only while it can run now.

### 5.3 Provenance

A build run inside a machine is recorded as `PROPOSAL-EXTENSION-PACKAGE` §2 records any run, with two entries in
`environment.runner`:

| key | value |
|---|---|
| `machine` | the description's hash |
| `machine_engine` | the engine record's hash; the record travels with the run |

**[MUST]** `environment.system` is the platform the build tool ran on, **inside the guest**, never the host's: in Nix
the build platform is part of the request. The host's is the engine record's `host_platform`. **The engine is runner,
and the runner is outside the convergence key** (§2.5 there): two runs of one request under two engines are predicted
to agree, and agreement is evidence the output does not depend on the engine (§13-A4).

**The input/runner test applies to a machine as to any runner** (§2.5 there):

- **Where a step's inputs are named** (a Nix or Guix request with its package set handed in through a share), the
  guest's disks carry only what runs the build, and the machine is the runner.
- **Where the build reads files from the guest's own disks** (a plain shell step using the guest's compiler), those
  disks are inputs. **[MUST]** Each is named in `build_inputs` by its tree name, or the run records `hermetic: false`.
  Two descriptions with different root disks are then two keys, which is correct.
- **[MUST]** A run whose description declares any reach records `hermetic: false` (§3 there).

### 5.4 Saved states are an engine's

A saved machine state resumes only under the engine that took it. **[MUST NOT]** It is part of a description. A run
resumed from one records it as a runner entry, `machine_state`, by hash: one more setting the run happened under.

## 6. Running a machine: a workload

A machine runs under the workload draft's grants and supervisor, in either of its two places (§3.2 there):

- **as a runner**: the `apply` that starts the job names `runner: {kind: "machine", id}` (the workload draft §3.2). **[MUST]** Each name in the job's `inputs` and
  `outputs` binds to the share of the same name and mode; a job input or output with no share, or an input share left
  unbound, refuses the run. The job's `payload` is presented on the input share named `payload`: a tree as itself,
  a blob as one file `payload`.
- **as a payload**: a service whose `payload` is a description, kept running. Its writable difference is the
  instance's state, and its console and display are its ports, of the roles the description's devices name.

**A job ends when the guest powers off**, recorded `exited` with `ended_by: "payload"`, or at its time bound,
`ended_by: "timeout"`. On `exited` the host lifts each output share (§4.2), holds the tree and records its name.
**Whether the step succeeded is the guest's to say**: a machine has no exit status of its own (§12, Q6).

**Authority.** A grant over `host/workload/` names the runner kinds it admits, and `machine` is one; a wildcard admits
none. A machine holds no capability unless one is delegated to it at `apply`, and a description carries no secret.

## 7. Isolation is stated, and `sandbox` is derived from it

**What the guest can reach is exactly what the description names**: its disks, its bound shares, its granted reach,
its devices. **[MUST]** An engine presents no other device, share, network interface or host path. This is the
containment a process cannot have and a runner must provide (`PROPOSAL-EXTENSION-BRIDGE-PROCESS-…` §4.3).

**So `sandbox` stops being a self-report.** **[MUST]** A run inside a machine records `sandbox: true` if and only if
its description declares `network: "none"`, names no device reaching outside the guest, and every share was bound to a
named input or an output. The record names the description, so a reader can recompute `sandbox`; **[MUST]** a reader
that recomputes a different value treats the record as false.

**What remains a claim** is that the engine enforced the description. Nothing at this layer proves it. Conformance
checks an engine's enforcement (§11, M3–M5), and agreement across engines shows its effect on outputs.

## 8. Nesting

A machine nests a container runtime, a build tool's own sandbox, another machine; and its engine may itself run inside
a browser tab.

- **The layer an output is built on is an input; a layer it merely ran inside is runner** (§5.3). A container image
  whose files a build uses is an input, named by a container bridge (unwritten). A build tool's sandbox is the tool's.
- **[MUST]** Each machine layer around the build tool is recorded: `machine` and `machine_engine` the innermost,
  `machine_1` and `machine_engine_1` the one around it, and so on outward.
- What the outermost engine runs inside is its record's `host_platform`. A peer inside a guest has its own `host/`,
  which is the guest (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a: one level, always).

## 9. The seven questions

| question | answer |
|---|---|
| **1. Authority assignment** | a machine runs for the caller whose capability applied it (§6) |
| **2. Capability translation** | protocol → host: a grant naming `machine` among the runner kinds, the trees bound, the reach granted. Host → protocol: **none** |
| **3. Namespace** | `host/machine/engine/{engine_hex}`; instances are the workload's (§3) |
| **4. Sync-state visibility** | the workload's run states, with `ended_by` saying whether the guest powered off or timed out |
| **5. Cache invalidation** | a description is immutable; an engine changes only by a new record and hash |
| **6. Hash-identity translation** | descriptions, disks and outputs by our hashes; an engine's own identifiers for a machine never leave the host |
| **7. Idempotency on egress** | the workload's `request_id`; a run never writes a disk it names |

## 10. Realization — what each rule rests on

| § | rule | rests on |
|---|---|---|
| §4.1 | the description is content | `EXTENSION-CONTENT` `ingest`, `get` |
| §4.2 | every byte by tree name | `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2; `EXTENSION-SUBSTITUTE` `consult`, verified on arrival |
| §4.2 | a block disk is a one-file tree | `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2 (chunking), §2.2 |
| §4.2 | a disk is never written | the workload draft's instance `state`; `system/revision` `commit` for a kept difference |
| §4.2 | what a share presents | `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §5 — **rung 7: the constants are designed here** |
| §4.2 | lifting an output | `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §3, §2.3; `system/revision` `commit` |
| §4.2 | network is `none` or reach | `PROPOSAL-APP-CONVENTION-APPLICATION` §7; core §5–§6 grants |
| §5.1 | the engine record | core `system/tree` `put` at `host/machine/engine/` — **rung 4** |
| §5.2 | admission by description hash | `PROPOSAL-SYSTEM-DEVICE` §7, §7a; the workload draft §3.2 — **rung 7: one identity** |
| §5.3 | runner entries; the input/runner test | `PROPOSAL-EXTENSION-PACKAGE` §2, §2.5, §3, §13-A4; `system/attestation` `create` |
| §6 | running as a workload | the workload draft §3.3, §3.6, §4.1 (`apply`) |
| §7 | `sandbox` derived | `PROPOSAL-EXTENSION-PACKAGE` §8 — **rung 7** |

## 11. Conformance — what a check set must discriminate

| # | check |
|---|---|
| M1 | one description, a deterministic step, two hosts, one engine `emulated` and one `virtualized`: equal `attested`; the records differ in `machine_engine`, never in `machine` |
| M2 | a description whose `arch` no engine on the host runs, or naming a device model none presents: refused, naming what is missing; never run under another architecture or a substitute device |
| M3 | a guest probe under `network: "none"`: no network interface, no share but the bound ones, no host path |
| M4 | a job whose input share is left unbound, or whose output has no share: refused |
| M5 | a guest that writes a disk: afterwards the disk has its named hash, and the next run sees the original bytes |
| M6 | descriptions differing only in a share's mode, the command line, `vcpus` or one disk: different hashes |
| M7 | a probe listing an input share's times, owners, modes and extended attributes under two engines: byte-identical listings, with §4.2's constants |
| M8 | an output holding an executable file, a link and an empty directory: its lifted tree name equals that of the same files produced on a host directly |
| M9 | a record claiming `sandbox: true` whose description declares reach: a reader treats it as false |
| M10 | a run whose description declares reach records `hermetic: false` |
| M11 | two descriptions differing only in the root disk: a plain shell step reading it gives two keys; a Nix step with its package set handed in gives one |
| M12 | a grant over `host/workload/` not naming `machine`, and a wildcard grant: both refused |
| M13 | a host listing descriptions: one not listed is refused |
| M14 | a saved state taken under one engine, offered to another: not resumed |
| M15 | the guest's processor count and memory equal `vcpus` and `memory_bytes` under every engine |
| M16 | a build run in a machine records `environment.system` as the guest's platform, under an engine whose `host_platform` differs |

## 12. Open questions

1. **A block image's chunking.** §4.2 gives a block disk one name by fixing its chunking to the software-tree rule.
   Whether that dedups two versions of one raw image as well as a chunk the size of the guest's block is unmeasured.
   Another chunking is another name for the same bytes, so it is chosen once, at the fold, from a measurement.
2. **Firmware.** With `boot.firmware` absent the engine's own firmware boots the guest, and it varies with the engine.
   Lean: name it wherever an output could depend on it, and measure whether two engines' firmware ever moves one.
3. **Platform and device transport.** The board an engine emulates, and whether devices sit on PCI or MMIO, are
   guest-visible; one hypervisor offers MMIO only and no file-sharing device. Lean: a `platform` field naming both,
   settled by the first two engines that run one description.
4. **Device passthrough** (a GPU, a USB device). It is this host's hardware, so a description naming it runs nowhere
   else and is not sandboxed. Lean: never in a description; a grant on one instance, recorded as a setting.
5. **Who signs a run in a guest that holds no key** (`PROPOSAL-EXTENSION-PACKAGE` §11). Lean: the host. For a
   machine its claim is accurate: it fetched every byte by hash, its engine executed the guest, it lifted the output,
   and the record names the description and the engine. That proposal owns the answer.
6. **How a guest reports a job's result.** A powered-off machine has no exit code, and the workload draft's default
   health for a job is `exit-zero`. Lean: a description that runs jobs reads the payload's exit code from a fixed file
   in an output share, and a missing one is a failure.
7. **Time inside the guest.** The clock at boot and its rate differ by engine, and an emulated guest runs slower than
   real time. Lean: a `clock` field fixing the start value; any dependence on elapsed time shows as disagreement
   across engines.
8. **The processor level** as something every engine can present exactly, for every architecture. Unmeasured.

## 13. The evidence this draft starts from

- **A deployed browser machine already has a single description of itself**: architecture, processor model, memory,
  kernel, initrd, firmware, a file share by mount tag, a serial console, no network. **It is one emulator's command
  line**, with that emulator's accelerator settings and option ROMs in the same list. §4.2's engine-free rule
  separates the guest's world from the engine's.
- **One request, two kinds of machine, one output.** An emulated x86_64 machine in a browser tab and container builds
  on a host kernel ran one Nix request and produced byte-identical outputs; a control with one byte changed produced a
  different request and output. Two engines running **one description** on two hosts (M1) has not yet run.
- **An engine's defaults reach the guest**: a share's default modes and times, and unanswered extended-attribute
  queries, broke a build in that machine until fixed (§4.2).
- **Saved states name the engine that took them** and are re-taken when it changes (§5.4).
- **A file share is not universal**: one hypervisor presents block devices only, which is why the device model is in
  the description and checked at admission.
