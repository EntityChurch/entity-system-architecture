# PROPOSAL — `EXTENSION-HOST-VIRTUAL-MACHINE`: a VM spec is runner-agnostic, a runner translates it, and a VM stack is a spec plus a command

**Status:** DRAFT 2 — 2026-12-08 (DRAFT 1 was
`PROPOSAL-HOST-MACHINE-A-MACHINE-IS-A-DESCRIPTION-BY-CONTENT-AND-ANY-ENGINE-THAT-RUNS-IT-IS-THE-SAME-RUNNER`,
restructured to its outer shape). **Amendment 1, 2026-12-09** (§11): `boot` may be a kernel, an initial RAM disk and a command line; mounts say where they appear; the input constants are the runner draft's. A host may build against it. Field names are settled by the first two runners that
run one spec; the three nouns and where the line between them falls are not.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Target:** a new extension, `specs/extra-extensions/EXTENSION-HOST-VIRTUAL-MACHINE.md` v0.1.
**Tier:** extra extensions, the host kind (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2). Optional: a peer that offers no
VM runner has no interface here.
**Proposes:** the extension; two types, `host/virtual-machine/spec` and `host/virtual-machine/runner`; one path,
`host/virtual-machine/runner/{runner_hex}`; the payload kind `virtual-machine-stack`, the VM case of the runner draft's
stack (§4); the runner kind `virtual-machine`, with its `offered` entry and three `environment.runner`
keys. No change to any landed specification.
**Configuration space:** adds three choices: the runners a peer offers; any spec or listed ones; the bounds it admits.
**Rests on:** core §5–§6 grants · `EXTENSION-CONTENT` · `EXTENSION-SUBSTITUTE` · `EXTENSION-ATTESTATION` ·
`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1, §4.1a, §4.1b, §4.3.
**Depends on (drafts, each authoritative for its own rules):**
`PROPOSAL-SYSTEM-WORKLOAD-WHAT-A-PEER-HOSTS-A-DESCRIPTION-BY-HASH-AN-INSTANCE-UNDER-A-SUPERVISOR-AND-DEPLOYING-IS-REPLACING-IT`
(*WORKLOAD*) §3, §4 ·
`PROPOSAL-SYSTEM-SCHEDULING-A-JOB-IS-PLACED-BY-COMPOSITION-AND-A-PLAN-RUNS-AS-JOBS` (*SCHEDULING*) §2.2, §3 ·
`PROPOSAL-EXTENSION-PACKAGE` (*PACKAGE*) §2, §2.5, §8, §11, §13-A4 · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2, §3,
§5 · `PROPOSAL-APP-CONVENTION-APPLICATION` §5, §7 · `PROPOSAL-SYSTEM-DEVICE` §7, §7a ·
`PROPOSAL-SYSTEM-RUNNER-ONE-INTERFACE-FOR-EVERY-RUNNER-A-STACK-IS-AN-ENVIRONMENT-PLUS-A-COMMAND-AND-A-RUNNER-MAY-BE-AN-APP`
(*the runner draft*) §2–§4.
**Terms:** VM spec — what guest: the minimum a runner needs to bring up an equivalent guest, by content
**Terms:** VM runner — how: a host's adapter over one engine, translating a spec into a guest and running a command in it
**Terms:** VM stack — what to run: a spec plus a command and its mounts, by content; the runner draft's stack whose environment is a VM spec
**Terms:** guest — the software running inside a VM

---

## 1. Three nouns, and where the line falls

**The spec says what guest, the runner says how, the stack says what to run in it.** A spec names no engine, a stack
names no runner, so one stack runs under a hypervisor, an emulator in a process or an emulator compiled for a web
engine, and each run records which. **The VM is the reference runner for builds**: its isolation is stated by the spec,
and it runs wherever an engine does, a browser included.

**The spec is kept small on purpose.** What it leaves out is a free variable, and whether one reaches an output is
measured, not argued: runs of one stack under two runners naming one output are evidence the output does not depend
on what differed; two outputs are evidence it does (PACKAGE §13-A4). **The spec grows only where a measurement shows a free variable moving an output.**

**Names.** `host/`, because a runner is part of what this peer executes on (`GUIDE-PEER-CONCERNS-AND-NAMESPACES`
§4.1a). **`virtual-machine`, not `vm`**: §4.3 there requires full words, and its one stated exception, `ext/`, rests
on a reason that does not apply. A running guest is a WORKLOAD instance at `host/workload/{name}`. **The spec and the
stack are content**: a type tag names the extension that interprets it (§4.1 there), not a place; neither is under
`app/`, whose set is closed (§4.1b).

## 2. The VM spec — `host/virtual-machine/spec`

```cddl
host-virtual-machine-spec = {         ; content: its hash is its name
  arch:      tstr,                    ; the guest's instruction set: "x86_64", "aarch64", "riscv64"
  boot:      hash,                    ; the root disk, by bundle name; what in it boots is the image's
  ? disks:   { * tstr => hash },      ; further disks, each by bundle name
  ? shares:  { * io-name => tstr },   ; a share's name → the guest path it is mounted at (WORKLOAD §3.1)
  network:   "none" / reach,          ; PROPOSAL-APP-CONVENTION-APPLICATION §7
  resources: { vcpus: uint, memory_bytes: uint },
  ? hints:   { * tstr => any },       ; by runner name; any runner MAY ignore them
}
```

- **[MUST] Runner-agnostic.** A spec names nothing only one engine understands: no device model, processor flag,
  firmware, accelerator, option ROM or disk container format. Those are the runner's translation (§3), or a hint.
  A hint changes the hash, deliberately: honoured, it may change the guest.
- **[MUST] Every byte by content.** `boot` and each disk are bundle names (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2),
  verified on arrival. A block disk is a one-file bundle of the device's raw bytes.
- **[MUST] A disk is never written.** Writes go to a difference the run owns: discarded when a job ends, kept as a
  service instance's state.
- **[MUST]** Network is `none` unless declared, and declared reach is granted in full or the run is refused. The guest
  sees `vcpus` and `memory_bytes` exactly. **[MUST NOT]** A spec carries a secret.

## 3. The VM runner — what a host offers

**A VM runner translates a spec into a running guest, runs an arbitrary command in it, and hands back its exit status,
its log and its output mounts as content.** Each adapts one engine. **Runners nest**: a web engine running a compiled
emulator is one, and a peer inside a guest may offer its own.

```cddl
host-virtual-machine-runner = {       ; at host/virtual-machine/runner/{runner_hex}
  name: tstr, version: tstr,
  digest:        hash,                ; the files it runs from, as one file bundle
  mode:          "emulated" / "virtualized",
  host_platform: tstr,                ; what it runs on: "x86_64-linux", "wasm32-browser"
  arch:          [+ tstr],            ; guest architectures it accepts
}
offered-virtual-machine = { kind: "virtual-machine", runner: hash, arch: [+ tstr], specs: [+ hash] / "any" }
```

- **The translation is the runner's**: device models, firmware, disk formats, how a share is presented, how the command
  enters the guest. **[MUST]** What it owes is observable: the guest sees the spec's architecture, resources, disks and
  shares, the network as declared, **and nothing else**: no other share, outward device, interface or host path.
- **[MUST]** An input mount presents what a file bundle carries and, for everything it does not, one
  constant under every runner (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §5); an output mount is lifted as §3 there says.
- **[MUST] Admission.** A host admits a stack when an offered runner lists its spec's `arch` and the entry's `specs`
  names the spec or is `"any"`; otherwise it refuses, naming what is missing. **[MUST NOT]** A spec runs under another
  architecture. A runner is listed only while it can run now (`PROPOSAL-SYSTEM-DEVICE` §7).

## 4. The VM stack — the VM case of the runner draft's stack, payload kind `virtual-machine-stack`

**A VM stack is the runner draft's `host/workload/stack` (§3 there) whose `environment` is `{ virtual_machine: <the
spec's hash> }`.** One stack shape serves every environment, so the shape lives there; what follows is what the VM case
adds. `command` runs in the guest, `workdir` is a guest path, and each mount is a share of the spec.

**A stack is a payload** (`PROPOSAL-APP-CONVENTION-APPLICATION` §5; this is its kind document), run by WORKLOAD as a
job or a service. Its mounts are the workload's inputs and outputs and are not restated in the description (WORKLOAD
§3.1): each `in` is bound at `apply` to a bundle name, each `out` comes back as one (§3.3 there).

- **[MUST]** Each mount names a share of the spec; a share not mounted is not presented. An unbound `in` refuses the
  run; an `out` starts empty.
- **The command contract.** The runner brings up the guest, runs `command` with `env` in `workdir`, reports its exit
  status as the run's `exit_code` and its output as the run's log (WORKLOAD §3.6), and lifts each `out` when it exits.
  **A job ends** when its command exits (`ended_by: "payload"`) or at the earlier of `timeout_ms` and `apply`'s
  (`"timeout"`); a guest that stops first ends the run with no exit code, a failure. **A service**'s command is its
  main program, and its exit is what the restart policy reads. So a job's default health, `exit-zero`, holds
  unchanged: this is how a guest reports a result.

## 5. Runner identity: what `offered` lists and what a run records

**`offered` lists a runner by its record's hash**, so admission compares content, not a kind word
(`PROPOSAL-SYSTEM-DEVICE` §7a). `apply`'s `runner` (WORKLOAD §3.2) is `{kind: "virtual-machine", id: <runner record
hash>}`, or absent and chosen by the host; chosen per placement, one stack on N runners is one description and N runs.
**A run records three entries** in WORKLOAD's run `runner`, which is PACKAGE §2's `environment.runner` verbatim:

| key | value |
|---|---|
| `virtual_machine` | the spec's hash: which guest |
| `virtual_machine_stack` | the stack's hash: what ran in it, as a job script is recorded (PACKAGE §2) |
| `virtual_machine_runner` | the runner record's hash; the record travels with the run |

**The engine is evidence, never part of the spec.** **[MUST]** `environment.system` is the guest's platform; the
host's is the runner's `host_platform`. That a run used a runner is its signer's claim; agreement across runners
makes it evidence (PACKAGE §13-A4).

## 6. How a build step runs

**A build step is a stack whose command runs the step's recipe, with its request and inputs on `in` mounts and its
outputs on `out` mounts**, requested as SCHEDULING §2.2 requests any step: a job `apply` at the chosen peer, the stack
as payload, inputs bound by bundle name, the runner chosen per placement. The host that ran it mints the
`build-provenance` records (WORKLOAD §4.6). By PACKAGE §2.5's test, where every input arrives on a mount (a Nix request
with its package set handed in) the spec's disks are runner; where the command uses what the guest's disks hold (their
compiler), each such disk is in `build_inputs` by bundle name, or the run is `hermetic: false`.

| the run | PACKAGE |
|---|---|
| spec, stack, runner record | `environment.runner`, §5's three keys |
| each `in`'s bundle name, less the request · each `out`'s | `source_ref`, `build_inputs` (§3) · one record per output, `attested` its bundle name (§2.1) |
| `sandbox` | `true` iff the spec's network is `none` and every mount was bound: **derived, so a reader recomputes it and treats a disagreeing record as false** (§8) |
| `hermetic` | `false` when the spec declares reach, or by the test above |

## 7. Realization — the ladder, and what each rule rests on

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, each rule on its rung:

| rule | rests on | rung |
|---|---|---|
| spec, stack, disks by content; an output held; a run signed | `EXTENSION-CONTENT` `get`, `EXTENSION-SUBSTITUTE` `consult`; `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2, §2.3, §3 with `system/revision` `commit`; `system/attestation` `create` | 1 |
| network `none` or reach | `PROPOSAL-APP-CONVENTION-APPLICATION` §7; core §5–§6 grants | 1 |
| running a stack as a job or service; placing it | WORKLOAD §3.3, §3.6, §4.1 (`apply`), §4.4 · SCHEDULING §3 over `offered` and capacity | 2 |
| the spec, stack, runner record and run keys | records two hosts agree on | 4 |
| the translation; how a command enters a guest | the runner's own surface | 6 |
| **one identity for admission and provenance (§5); what an input mount presents (§3); `sandbox` derived (§6)** | designed here | **7** |

## 8. Conformance — what a check set must discriminate

| # | check |
|---|---|
| V1 | one stack, a deterministic command, two runners over different engines: equal output bundle names; the records differ in `virtual_machine_runner` only |
| V2 | a guest probe under `network: "none"` sees no interface, no unmounted share, no host path; under reach, only what was granted |
| V3 | every run records `virtual_machine_runner` with its record, and the guest's platform as `environment.system` |
| V4 | a stack whose spec's `arch` no offered runner accepts, or whose spec a `specs` list omits: refused, naming what is missing |
| V5 | commands exiting `0` and non-zero: each run's `exit_code` and log come back, and the second job fails |
| V6 | an `out` holding an executable file, a link and an empty directory: one bundle name under every runner, equal to the same files produced on a host directly |

## 9. Open questions

1. **A block image's name** depends on its chunking. Whether the file bundle's dedups two versions of one image as
   well as a guest-block-sized one is unmeasured; chosen once, at the fold, from a measurement.
2. **Who signs a run in a guest with no key** (PACKAGE §11). Lean: the host, whose claim is accurate: it fetched every
   byte by hash, its runner ran the stack, it lifted the outputs. PACKAGE owns the answer.
3. **Time in the guest** differs by runner. Lean: a spec field fixing the start value;
   a dependence on elapsed time shows as disagreement across runners.
4. ~~**Nesting.**~~ **Answered by the runner draft §4:** a runner record names the level outside it in `within`, so the
   innermost runner's hash commits to the chain and §5's keys need no suffix; a runtime inside a guest is a runner
   with `within` naming this one, or it is inside a command (§1 there).
5. **How a command enters a guest** is the runner's. If the first two runners need different things from an image, a
   spec is not runner-agnostic, and the smallest guest-side entry contract is named then.
6. **An input mount's constants.** DRAFT 1's are the lean (every time one second after the epoch, owner and group 0,
   modes `0444`/`0555`, no extended attributes), settled by the first two runners.

## 10. From DRAFT 1

One description became three nouns; engine detail left the spec; the stack is the payload, the runner chosen at
`apply`; an exit status replaced power-off; `host/machine/` became `host/virtual-machine/`.

## 11. Amendment 1 — 2026-12-09: a spec may boot a kernel directly; mounts say where they appear; the input constants are the runner draft's

**Answers** meta MA-08a-6 and entity-apps BH-24 (one ask from two seats), and carries the runner draft's Amendment 1
(§12 there) into this kind. **Why:** the two VMs that exist cannot be described by DRAFT 2. entity-apps' guest boots
a kernel and an initramfs with no disk (`apps/nix/machine.json`: `-kernel`, `-initrd`, `-append`), and Firecracker
boots no other way. A spec that says only *"a root disk; what in it boots is the image's"* leaves V1's two runners out
of reach.

### 11.1 `boot` is a disk, or a kernel with an optional initial RAM disk and command line `[MUST]`

```cddl
  boot: { disk: hash }                                 ; a root disk by bundle name; what in it boots is the image's
      / { kernel: hash, ? initrd: hash, ? cmdline: tstr }   ; each file a one-file bundle (SOFTWARE-TREE §2.2)
```

- **The command line is the guest's**, so it is in the spec and its hash: it decides what the guest runs. A runner
  **[MUST NOT]** add to it anything the guest can observe beyond what its translation needs to attach a declared device
  or share, and records what it added. Engine options stay the runner's translation (§3).
- The kernel's format is the guest architecture's own boot format, as the engine reads it; it is bytes by name like any
  disk. **[MUST]** A runner that cannot boot the form a spec declares refuses it at admission, naming the form.

### 11.2 Where a mount appears is the stack's, not the spec's

§2's `shares` is removed. A mount names its guest path in the stack (`mounts: { io-name => { dir, at, ? is } }`, the
runner draft §12.2), so one spec serves every recipe layout and its hash moves only when the guest does. §4's *"each
mount names a share of the spec"* reads: **each mount is presented at its `at` path, and nothing else is presented.**

### 11.3 The input constants, and `isolation`

- **§9 item 6 is answered** by the runner draft §12.1: every runner presents an `in` mount read-only, `0444`/`0555` from
  the flag, directories `0555`, owner and group `0`, every time one second after the epoch, nothing else. DRAFT 1's lean
  stands unchanged; it now binds every runner kind, not this one.
- **§6's table:** the `sandbox` row becomes **`isolation`** (runner draft §12.3): `network` true iff the spec's network
  is `none`; `files` true iff nothing but the stack's mounts is presented; derived, recomputed by a reader. The build
  tool's own `sandbox` is observed and recorded as PACKAGE A1 says.
- **New check V7:** one spec booted as `{kernel, initrd, cmdline}` under two runners (an emulator and a virtualized
  engine): equal output bundle names for V1's stack, and each runner's record says what it added to `cmdline`.

**Rests on:** §2–§6 · runner draft §12.1–§12.3 · SOFTWARE-TREE §2.2 · PACKAGE A1. **No wire form.**
