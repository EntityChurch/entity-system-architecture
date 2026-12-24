# PROPOSAL — runners: one interface for every runner, a stack is an environment plus a command, and a runner may be an app

**Status:** **Amendment 13 — 2026-12-23 (§24): the stack, whole, in one place: one CDDL block, one byte form, and what is never in it.** **Amendment 12 — 2026-12-16 (§23): the live checks (37) and the fold condition: with `host/workload`.** DRAFT 1 — 2026-12-08, **Amendment 1 2026-12-09** (§12: inputs presented one way by every runner, a mount says where it appears, `isolation` derived per property beside an observed `sandbox`, `instance` on every run, an interim OCI environment). **Amendment 2 2026-12-10** (§13: the web engine is a runner; the two contracts are two seams; §6's web binding is the shipped hand, provisionally; a withdrawal is bounded). **Amendment 3 2026-12-10** (§14: a property is isolated where a level that holds bounds it; a mount may be presented under a directory its environment fills, by declaration, never by its contents). **Amendment 4 2026-12-11** (§15: the time limit and the resources a run is given are settings of the run, never the stack's; a runner states its ceilings in `offered`; a run that ends on a wall names it; each level of the chain states its own facts). **Amendment 5 2026-12-11, first pass** (§16: a mount may be bound in the stack, so a release carries its runtime inputs; a native environment may give a private view, so a mount appears at an absolute path; a rebind is a new stack, shown by running). **Amendment 6 2026-12-11, the audit of Amendment 5** (§17: `view` removed, since a native mount's absolute `at` says it; a bound hash is a caller's input, admitted only as supplied or readable, and a release's only through its closure; two mounts in one place are ruled; a stack's closure is stated; who can rebind, by platform). **Amendment 7 2026-12-11** (§18: a run is hermetic when every input is in its input set by bundle name; an image the output is built on is an input, and its OCI digest names its layers, not the files the command reads, so 12.6 stands and 12.4 is reworded). **Amendment 11 2026-12-15** (§22: the stack is a request format, `{kind}-stack`, whose request is the stack and whose runner is the runner chain; 15.5's key sentence read). **Amendment 10 2026-12-13** (§21: a ceiling that refuses, `processes`, does not end a run; a failure after it was observed reached ends `limit`, a success ends as the payload ended). **Amendment 9 2026-12-13** (§20, from the first build: an OCI image under the `container` key is the hash of a small entity naming its digest; a container step's `engine`; a stack is closed, so a runner refuses a member it does not implement; `processes` is a ceiling; two notes on 12.1). **Amendment 8 2026-12-11** (§19: a stack set, one payload for every platform; a device runs the first entry a runner it offers admits; the closure to run is the selected entry's). A host may build against it; field and message names are settled by the first two
runners of each kind. **2026-12-08:** §6's person's-files seam re-read: a person's file is a file-bundle entry and
carries the flag (`PROPOSAL-APP-CONVENTION-FILES` Amendment 14); what remains is the contract's requests (SOFTWARE-TREE O8).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Target:** a section of the `host/workload` specification, replacing WORKLOAD §3.2. Runner and payload are WORKLOAD's
nouns already, and a document of its own would be a second home for the runner. Two deltas land elsewhere (§6).
**Tier:** extra extensions, the host kind (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2).
**Proposes:** the runner interface (§2); one type, `host/workload/stack`, with the payload kinds `container-stack` and
`native-stack` beside `virtual-machine-stack`, which becomes its VM case (§3); the fields every runner record carries,
with `within` and `provided_by` (§4); a release's `provides` and five host↔app messages (§6). No landed change.
**Configuration space:** adds two choices: which runner kinds a peer offers; which installed apps' runners its owner
enables.
**Rests on:** core §5–§6 grants · `EXTENSION-CONTENT` · `EXTENSION-ATTESTATION` · `PROPOSAL-SYSTEM-DEVICE` §7, §7a,
Amendment 2 · `PROPOSAL-SUB-PEER-ISOLATION-MODEL` §2, §4 · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1, §2.2, §3, §5,
for the **file bundle**: a named file tree whose entries carry an executable flag and links.
**Depends on (drafts, each authoritative for its own rules):** *WORKLOAD*
`PROPOSAL-SYSTEM-WORKLOAD-WHAT-A-PEER-HOSTS-A-DESCRIPTION-BY-HASH-AN-INSTANCE-UNDER-A-SUPERVISOR-AND-DEPLOYING-IS-REPLACING-IT`
§3, §4 · *VM* `PROPOSAL-HOST-VM-A-VM-SPEC-IS-RUNNER-AGNOSTIC-A-RUNNER-TRANSLATES-IT-AND-A-VM-STACK-IS-A-SPEC-PLUS-A-COMMAND`
§2–§5 · `PROPOSAL-SYSTEM-SCHEDULING-A-JOB-IS-PLACED-BY-COMPOSITION-AND-A-PLAN-RUNS-AS-JOBS` §3 · *APPLICATION*
`PROPOSAL-APP-CONVENTION-APPLICATION` §5, §6, Q5, Q6 · *PACKAGE* `PROPOSAL-EXTENSION-PACKAGE` §2, §2.5, §11, §13-A4 ·
*the process proposal*
`PROPOSAL-EXTENSION-BRIDGE-PROCESS-A-HOST-S-PROCESSES-AND-TERMINALS-REACHED-BY-GRANT-AND-A-WORKING-DIRECTORY-IS-NEVER-A-BOUNDARY`
§4.3–§4.5, §5.1.
**Terms:** runner — what runs a stack: it describes itself, admits or refuses a stack, runs it, and hands back an exit status, a log and its outputs as content
**Terms:** stack — an environment, a command and its mounts, by content: the one payload shape every runner runs
**Terms:** environment — what a command runs inside: a VM spec, a container image, or the host itself
**Terms:** runner chain — the runners a run passed through, outermost first, read from the innermost runner's record

---

## 1. Does the nesting work? One rule

A browser host runs an app; the app is an emulator; the emulator boots a VM stack; its command runs a container. **It
works under one rule: every level is a runner, or it is inside a command.**

- **A runner** implements §2, is listed in `offered`, and appears in the run record (§4).
- **Inside a command** is opaque. **[MUST]** Everything it reads crosses the stack's mounts by name; a run whose command
  reads anything else (an image pulled from a registry, a tool on a disk no record names) is `hermetic: false`
  (PACKAGE §2.5).

There is no third case: a level that is neither is a variable no record names, and agreement across runs
(PACKAGE §13-A4) is read across it unseen.

## 2. The runner interface

One interface, whoever implements it. The supervisor (WORKLOAD §3.6) is its only caller.

| act | in | out |
|---|---|---|
| **describe** | — | its runner record (§4) and its `offered` entry |
| **admit** | a stack | accept, or refuse naming what is missing |
| **run** | an admitted stack; each `in` as a read handle to a file bundle the host holds; each `out` as an empty write handle | log bytes while it runs; at the end an `exit_code` or none, and each `out` written |
| **cancel** | a run | the run ends; `ended_by` is the supervisor's (`caller`, `timeout`) |

- **[MUST] The host names everything.** It fetches every byte by name, lifts each `out` into a bundle name
  (SOFTWARE-TREE §3), names the log as one blob, writes the run record and signs what it attests. A runner hands back
  content, never a name the host repeats.
- **[MUST]** A runner reads nothing the run does not hand it: the stack, its environment's content, the `in` handles.
- **Three bindings, one meaning:**

| implementer | binding | rung |
|---|---|---|
| the host: QEMU/KVM, Firecracker, a container runtime, `host/process` | its driver | 6 |
| an app: an emulator in a web engine | the host↔app contract (§6) | 5 |
| an agent in a guest: a container runtime in a VM | the outer runner's mounts: the inner stack on an `in`, the agent's report on an `out` | Q2 |

## 3. The stack: one shape for every environment

```cddl
workload-stack = {                          ; host/workload/stack: content, its hash is its name
  environment:  { virtual_machine: hash }   ; a VM spec, its own kernel (VM §2)
              / { container: hash }         ; a container image, a shared kernel (§5)
              / { native: tstr },           ; the host itself: an OS×arch target, spelled as PACKAGE §2's `target`
  command:      [+ tstr],                   ; argv, executed directly; never through a shell it does not name
  ? env:        { * tstr => tstr },         ; never a secret (WORKLOAD §6)
  ? workdir:    tstr,
  mounts:       { * io-name => "in" / "out" },
  ? timeout_ms: uint,
}
```

- **The payload kind is `{environment kind}-stack`**: `virtual-machine-stack`, `container-stack`, `native-stack`.
  **[MUST]** A description whose `payload_kind` disagrees with its stack's environment is refused. A grant reads the
  kind word (WORKLOAD §4.2), and the three carry different authority: a native stack acts as the host account.
- **Where a mount appears is the environment's**: a share of the VM spec (VM §4), a share the image declares (§5), or,
  for `native`, a directory named for the mount under a fresh working directory, which is `workdir`'s default.
- **The VM stack is the VM case**: `environment.virtual_machine` stands where its `vm` stood. Its command contract
  (VM §4) is every kind's: `exit_code` from the command; a job ends at its exit or its timeout; a service's command is
  its main program.

## 4. The runner record, the chain, and what a run records

Every runner record carries these, whichever kind document defines its type:

```cddl
runner-common = (
  name: tstr, version: tstr,
  ? digest:      hash,         ; the files it runs from, as one file bundle; ABSENT for the host itself (DEVICE §7a)
  host_platform: tstr,         ; what it runs on: "x86_64-linux", "wasm32-browser"
  ? within:      { runner: hash, ? environment: hash },   ; the level outside it, and what it runs inside there
  ? provided_by: hash,         ; the release that provides it (§6)
)
offered-runner = { kind: tstr, runner: hash, ? arch: [+ tstr], ? target: tstr, * tstr => any }
```

- **The chain is content.** The innermost record names the one outside it by hash, so its hash commits to every level
  above it: two runs with one innermost hash passed through the same levels. This answers VM §9 item 4.
- **A run records three keys** in WORKLOAD's `runner` (PACKAGE §2's `environment.runner`), the kind in snake case:
  `{kind}`, the environment's hash (absent for `native`); `{kind}_stack`, the stack's; `{kind}_runner`, the innermost
  record's. Each record of the chain travels with the run. VM §5's three keys are this rule for `virtual-machine`.
- `environment.system` is the innermost environment's platform. **`sandbox`** is true only where every level isolates:
  derived, so a reader recomputes it. **[MUST]** A `native` run records `sandbox: false` and `hermetic: false`: a
  working directory is never a boundary (process proposal §4.3).
- **Admission** generalizes VM §3: **[MUST]** a stack is admitted only by a runner `offered` lists for its environment
  kind and accepting its `arch` or `target`; otherwise refused, naming what is missing.

## 5. The two environments VM does not define

**A container image** (lean, its document owed): content, `{ arch, root: hash, ? shares: {* io-name => tstr},
network: "none" / reach, ? config: { ? env, ? workdir } }`, `root` a bundle name. **The text shows a limit:** a
file bundle carries no owner, group, setuid bit or extended attribute (SOFTWARE-TREE §1), and a runner presents one
constant for each (VM §3). **[MUST NOT]** An image whose root needs them, such as a base system with setuid tools, is
named as a file bundle. Such an image reaches a run only through an OCI bridge, which is unwritten, or opaquely, as a
VM disk or an `in` mount its command loads (§1).

**Native**: admitted when the host's platform equals `target`, the owner has installed `host/process`, and the grant
names `native-stack`. **[MUST]** It runs as `host/process` `run`: `command[0]` the program, the rest its arguments,
`workdir` as `cwd`, `env` declared, `timeout_ms`; the process record is written beside the run record.

## 6. A runner provided by an app

**An app a person opens is not, today, something a job can be placed on.** The minimum:

1. **APPLICATION delta.** The release gains `? provides: [+ { kind: tstr, * tstr => any }]`: the runner kinds it
   provides, with each kind's acceptance fields (for `virtual-machine`, `arch` and `specs`). It is a declaration and
   asks the person for nothing.
2. **[MUST]** A host lists it only once its owner enables it, never by adoption alone. The host mints the record:
   `digest` the release's payload name, `provided_by` the release hash, `host_platform` its app runtime. It is listed
   only while the host can start the app now (DEVICE §7).
3. **[MUST]** Each run gets a fresh isolation unit (isolation model §2), apart from any instance the person opened, with
   no slot, pick, save or reach: its only inputs are the run's handles. Otherwise the run is `sandbox: false`,
   `hermetic: false`.
4. **Host↔app contract delta**, in the transport-neutral half (APPLICATION Q6):

| message | from | carries |
|---|---|---|
| `run` | host | run id; the stack and its environment's content as read handles; each `in` as a read handle, each `out` as a write handle; `timeout_ms` |
| `run-refused` | app | run id; what is missing |
| `run-log` | app | run id; bytes, appended to the run's log |
| `run-ended` | app | run id; `exit_code`, or none |
| `run-cancel` | host | run id. The run ends whether or not the app answers |

- The handles use the contract's own verbs: read, list and stat on `in`; write and make a folder on `out`. **[MUST]**
  On a run's handles, stat and write carry a file bundle's entries, the executable flag and links. A person's file is
  such an entry and carries the flag, its declarations beside it (`PROPOSAL-APP-CONVENTION-FILES` Amendment 14), so an
  output written through the person's-files verbs names the same bytes as the same files from a host runner (VM V6)
  wherever those verbs carry the flag and links; the requests that carry them are the app↔host contract's
  (SOFTWARE-TREE O8).
- ~~**The web engine is not a runner**: it runs apps under the contract, not stacks. It is the app runner's
  `host_platform`.~~ *Reversed by Amendment 2, §13.1.*

## 7. A native host is the same seam

**The same apps, stacks, records and contract; only `offered` differs.** The app model does not change.

| kind | browser host | native host |
|---|---|---|
| `web-document` (opened by a person) | its web engine | an embedded web engine |
| `virtual-machine` | an emulator app (§6) | QEMU/KVM, Firecracker |
| `container` | an agent in a guest, within the emulator | a container runtime |
| `native` | none | `host/process` |

## 8. Worked example

One build: container image `I`, container stack `K` (`src` in, `out` out). The opaque form is VM stack `V`: spec
`S`, whose command loads `I` from an `img` mount and runs `K`'s command in it. The browser host offers `E`, an emulator
app's runner (`provided_by` its release, `wasm32-browser`), and `A`, an in-guest agent (`within: {runner: E,
environment: S_a}`). The native host offers `Q` (QEMU/KVM), `P` (a container runtime), `H` (the host, no `digest`).

| run | `runner` keys | chain | `sandbox` · `hermetic` |
|---|---|---|---|
| B1 `V` on `E`, opaque | `virtual_machine: S`, `virtual_machine_stack: V`, `virtual_machine_runner: E` | `E` | true when `S` has no network and every mount is bound · true only if `S`'s disks are in `build_inputs`; `I` is an input |
| B2 `K` on `A`, visible | `container: I`, `container_stack: K`, `container_runner: A` | `E` → `A` | true when `S_a` and `I` have no network and every mount is bound · by PACKAGE §2.5 |
| N1 `V` on `Q` | as B1, `virtual_machine_runner: Q` | `Q` | as B1 |
| N2 `K` on `P` | as B2, `container_runner: P` | `P` | as B2 |
| N3 `K`'s command as a `native-stack` `X` | `native_stack: X`, `native_runner: H` | `H` | false · false |

`system` is `x86_64-linux` in every row. B1 and N1 differ only in `virtual_machine_runner`, B2 and N2 only in
`container_runner`: one output across each pair is evidence it does not depend on the chain (PACKAGE §13-A4). B1's
record never names the container; B2's does.

## 9. Realization: each rule and what it rests on

| rule | rests on | rung |
|---|---|---|
| stack, image, records and outputs by content; a run signed | `EXTENSION-CONTENT`, SOFTWARE-TREE §2.2, §3, `EXTENSION-ATTESTATION` | 1 |
| running a stack as a job or service; native as a process | WORKLOAD §3.3, §3.6, §4.1, §4.4; process proposal §4.4, §4.5, §5.1 | 2 |
| the stack, runner record, `within`, run keys, `provides` | records two hosts agree on | 4 |
| `run`, `run-refused`, `run-log`, `run-ended`, `run-cancel`; flag and links on a run's handles | the host↔app contract | 5 |
| a host's drivers; an agent's translation | the host's own | 6 |
| **one interface, three bindings; a level is a runner or inside a command; an app as a runner** | designed here | **7** |

**When this folds:** WORKLOAD §3.2 becomes §2–§5 here, its §3.6 run keys become §4's, its Q7 closes for containers, and
`host/workload/stack` joins its types. APPLICATION gains `provides`, §5 lists the stack kinds as workload payloads, Q5
reads §4's `offered-runner`, and Q6's neutral half gains §6's messages. VM's stack is already its VM case. DEVICE's
Amendment 2 split puts runners in the workload half of `offered`.

## 10. Conformance: what a check set must discriminate

| # | check |
|---|---|
| RN-1 | one container stack under a host container runtime and under an in-guest agent: equal outputs; the records differ only in `container_runner`, and the agent's record names its VM runner in `within` |
| RN-2 | a description whose `payload_kind` disagrees with its stack, and a `native-stack` under a grant naming only `virtual-machine-stack`: both refused |
| RN-3 | a command that pulls what no mount carries: it fails under `network: "none"`, and under reach the run records `hermetic: false` |
| RN-4 | an app runner is absent from `offered` until enabled; a probe in its run instance finds no slot, save or reach; `run-cancel` ends a run whose app never answers |
| RN-5 | an `out` holding an executable file and a link, written by an app runner and by a host runner: one bundle name |
| RN-6 | a `native-stack` records `sandbox: false`, `hermetic: false`, a process record beside it and a runner with no `digest`; it is refused where the platform differs from `target` |

## 11. Open questions

1. **Who signs a run whose runner holds no key**, an app or a guest. Lean: the host, for what it did (fetched, handed,
   lifted) with the runner named; agreement across runners makes it evidence. PACKAGE §11 owns the answer.
2. **How a command enters a guest, and an agent's report.** Lean: the inner stack on a reserved `in`, the report on a
   reserved `out`; a record two hosts agree on (rung 4) once two agents exist (VM §9 item 5).
3. **The container image**: §5's shape, whether `config` needs a user, and the OCI bridge's correspondence.
4. **Time.** Lean: one environment field fixing the start clock for every kind (VM §9 item 3). A native run cannot honour
   it, one more reason it is never sandboxed.
5. **The web engine under an app runner**: is `host_platform` enough to read a disagreement?
6. *(added 2026-12-11)* **An `attended` native run has no terminal.** §5 starts a native run only as `host/process`
   `run` (pipes, wait for exit). WORKLOAD §10 admits `attended` and 11.1 leaves presentation to the attaching runner,
   but the native runner has no way to attach a person. Lean: under `attended`, a native run starts as `host/process`
   `spawn` with `terminal`, and the process record sits beside the run record, as it does under `run`. Then a remote
   shell (a bare `spawn`) and an agent session that must leave a run record are one process at two layers.
   **Answered by the workload draft 12.5:** a native run with `terminal` bound starts as `spawn`.

## 12. Amendment 1 — 2026-12-09: the runner presents inputs one way, a mount says where it appears, isolation is derived per property, and an instance is a setting of every run

**From two builders' measurements.** entity-apps built the payload model against DRAFT 1 (`stack.py`, `vmspec.py`,
its `RUNS.md` §5–§7b) and meta reviewed the chain (`ROUTING-2026-12-08-a-entity-system-architecture-THE-BUILD-CHAIN-HOLDS-FOUR-NAMING-FIXES-ONE-RUNNER-RULE-A-KERNEL-BOOT-AND-TRUST-STAYS-A-TOOL`,
MA-08a-5). Each item below makes a fact checkable or lets two runners compute the same output. Answers entity-apps
BH-22, BH-23, BH-25, BH-26, BH-30 (N1–N6) and BH-31, and meta MA-08a-5. **BH-21 and BH-27 are not answered here** (§12.8).

### 12.1 Every runner presents an `in` mount the same way `[MUST]` (MA-08a-5, N1)

A file bundle carries bytes, the executable flag, links and empty directories, and nothing else (SOFTWARE-TREE §1). A
command that packs its own inputs (a squashfs, a tar, an archive with modes) reads everything else too. So two runners
that each present "the same" bundle differently produce two outputs that no name explains: measured, a squashfs that
differed in mode bits only. **[MUST]** Every runner presents each `in` mount **read-only**, with:

| attribute | presented as |
|---|---|
| a `file` without the flag | mode `0444` |
| a `file` with the flag | mode `0555` |
| a `directory` | mode `0555` |
| a `link` | a link, its target the entry's bytes |
| owner and group | `0` and `0`, as the command sees them |
| every time stamp | `1` second after the Unix epoch |
| anything else (extended attributes, ACLs, setuid) | absent |

**[MUST]** A run record states that its runner presented its inputs this way, as `presented: 1`. A runner that cannot
(a host whose file system loses a mode) records what it could not, and the run is `hermetic: false`. **This replaces
DRAFT 1 §5's and VM §3's *"one constant under every runner"***, which pointed at a table that did not exist.

*Why the runner and not the bundle:* a store that keeps modes and times is exactly what the bundle refuses to be, so
two equal bundles stay one name. The presentation is the runner's, as a package store's is.

### 12.2 A mount says where it appears; the environment says what is there `[MUST]` (BH-23)

DRAFT 1 put a mount's guest path in the environment (VM §2 `shares`, §5's image `shares`). A path is the command's
convention, so a new recipe layout minted a new environment, and the environment's hash moved when nothing in it had.
**§3's `mounts` becomes:**

```cddl
mounts: { * io-name => { dir: "in" / "out", at: tstr, ? is: "file" } }
```

- `at` is an absolute path in the environment; for `native`, a path under the working directory.
- `is: "file"` marks an `out` that is one file. The host lifts it to that file's entry and names it by the entry's hash
  (SOFTWARE-TREE §2.2, a one-file bundle; PACKAGE A3-2). Without it an `out` is a directory (N2).
- VM §2's `shares` and §5's image `shares` are removed. How a runner attaches a mount (a 9p tag, virtiofs, a bind
  mount) is its translation, unchanged.

### 12.3 Two facts, two words: `sandbox` is observed, `isolation` is derived `[MUST]` (BH-25, N5)

DRAFT 1 §4 derived `sandbox` from the chain, and PACKAGE A1 records `sandbox` as the build tool's own sandbox,
observed. One run had both: a build tool's sandbox on inside a privileged container with network. **They are two
facts.**

- **`sandbox`** keeps PACKAGE A1's meaning: what the build tool itself enforced, observed.
- **`isolation`** replaces §4's derived `sandbox`. It is a record per property, each true only where **every** level of
  the chain isolates it: `network` (no reach beyond what the stack declares), `files` (no host path beyond the mounts),
  `privilege` (no level ran with more privilege than its own environment grants). A reader recomputes it from the chain.
  Field names settle with the first two runners of each kind, as DRAFT 1's status says.
- §4's *"A `native` run records `sandbox: false`"* reads: a `native` run records every `isolation` property `false`
  and `hermetic: false`.

### 12.4 A run that reads only named mounts is hermetic, whatever produced them `[MUST]` (N6)

`hermetic` is a property of **one** run: true when the run read nothing but its environment and its `in` mounts, each
by name. *Reworded by Amendment 7 (18.4): everything the run read is named in its input set, apart from an environment the output is claimed not to depend on.* A run that fetched (a *prepare* step with reach) records `hermetic: false` and what it reached; a later run
whose `in` mounts are that run's outputs, by name, is hermetic. **Splitting a step at its fetch is how a builder gets a
key computable before the run** (SC-10; entity-apps F2): the second run's inputs are its whole closure.

### 12.5 An instance is a setting of every run `[MUST]` (BH-31)

DRAFT 1 §6 item 3 required a fresh isolation unit only for an app runner. Every runner can run in an instance that
already holds state (a resumed guest, a person's open tab, a container reused across steps). **[MUST]** Every run
record carries `instance: "fresh"` or `"shared"`, and a `shared` run is `hermetic: false`. §6 item 3 becomes the app
runner's case of this rule. *A snapshot resumed for every run is `fresh` when the snapshot is named by content and every
run resumes it; the snapshot is then part of the environment.*

### 12.6 An interim container environment by OCI manifest digest (BH-26)

An OCI manifest digest names an image by content: the runtime checks it on pull. It is a **foreign** name (BRIDGE-PAIR
§1.2), not a file bundle, and nothing in the entity system can fetch or check its layers until `EXTENSION-BRIDGE-OCI`
exists (B-395). Until then, §3's `environment` admits:

```cddl
  / { container: { oci: tstr } }          ; "sha256:<hex>", an OCI image manifest digest
```

- It is an environment, never an input: a run whose output is built **on** the image's files (a plain step) records
  `hermetic: false`, because the image's contents are unnamed here; a run whose image is only its runner (a Nix or Guix
  step, PACKAGE §2.5) is unaffected. *The reason, sharpened by Amendment 7 (18.3–18.4): the digest names the image's layers, not the files the command reads, and the image is not in the input set.*
- When the bridge lands, an image it can name as a file bundle (§5's limit still applies) moves to `{ container: hash }`.

### 12.7 The base names no term only one operating system has (BH-22)

**[MUST]** The base of this family (the file bundle, the stack, the runner interface, the run record, the plan) carries
no term only one operating system has. An operating system's terms live in an environment kind's document or a runner's
translation, and enter the base only when a measurement shows one moving an output (12.1 is that case, and it is stated
as a presentation, not as a field of the bundle). *This is `SYSTEM-ARCHITECTURE` §13.5a applied to this family.* The
check is a word list grepped over the base drafts (`uid`, `setuid`, `chmod`, `/proc`, `9p`, `cgroup`, …), red when
one appears outside a kind document or a translation; it is owed to `entity-system-arch-tools` (`B-486`).

### 12.8 Not answered here

**BH-21** (apps, jobs and services as one payload with a `session` lifecycle; the web engine as a runner of an
environment kind `web`) and **BH-27** (the hand's `run`, `x-hand-update` and `x-hand-cancel` as §6's web binding) are
one question: whether §6's *"the web engine is not a runner"* and the map's *keep two contracts, bridged* survive the
spike entity-apps has now run (`RUNS.md` §7b–§7d). They need their own reading and are ruled by **2026-12-16** (`B-487`).
Until then §6 stands and entity-apps builds against its lean, as it says it will. **Ruled 2026-12-10: §13, with the workload draft's Amendment 2.**

### 12.9 What changes in the body, and new checks

- §2 gains 12.1; §3's `mounts` is 12.2's; §4's `sandbox` is 12.3's `isolation`; §5's image loses `shares`; §6 item 3
  cites 12.5.
- **RN-7** two runners present one bundle holding a `0444` file, an executable and a link; a probe command lists modes,
  owners and times: identical output, matching 12.1's table. **RN-8** one stack run `fresh` and in a `shared` instance
  holding a planted file the command could read: the records say which, and the shared run is `hermetic: false`.
  **RN-9** an `out` marked `is: "file"` is named by the file entry's hash, and the same file in a directory `out` by the
  directory's name: two names, each as stated.

**Rests on:** §2–§6 · SOFTWARE-TREE §1, §2.2, §5 · PACKAGE A1, A3-2, §2.5 · `SYSTEM-ARCHITECTURE` §13.5a ·
`PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES`
§1.2. **No wire form.**

## 13. Amendment 2 — 2026-12-10: the web engine is a runner, the two contracts are two seams, and a withdrawal is bounded

**Rules §12.8's open question** (entity-apps BH-21 and BH-27, `B-487`), from §1's rule and the spike entity-apps ran
against DRAFT 1 (`docs/plans/builds/RUNS.md` §3–§4, §7b–§7d). The lifecycle half is the workload draft's own
(`PROPOSAL-SYSTEM-WORKLOAD-WHAT-A-PEER-HOSTS-A-DESCRIPTION-BY-HASH-AN-INSTANCE-UNDER-A-SUPERVISOR-AND-DEPLOYING-IS-REPLACING-IT`
Amendment 2: a third lifecycle, `attended`). This section rules the runner half. *(`attended` retired by the workload draft's Amendment 4, §12: two lifecycles, and a person attached through a device bound at `apply`.)*

### 13.1 The web engine is a runner `[MUST]`

§1 says every level is a runner or inside a command, and *"there is no third case: a level that is neither is a
variable no record names."* DRAFT 1 §6 then made the web engine exactly that third case: it runs apps, it is not inside
any command, and it was not a runner. **§6's last bullet is reversed.** The web engine is a runner whose payload kind is
`web-document`. APPLICATION §5.1 already calls what `requires` is matched against *"the runner"*.

- **Its record** carries `runner-common` (§4): the engine's `name` and `version` as the host observes them, its
  `host_platform`, and no `digest`, as for the host itself. A host that cannot identify its engine says so in the
  record rather than guessing.
- **It admits** a `web-document` release by APPLICATION §5.1: every `requires` entry provided, none provided that was
  not listed (R4, R5).
- **This answers §11 Q5: `host_platform` is not enough.** Two engines on one platform differ in what they can run.
  Measured: a desktop engine lacked a WebAssembly feature an emulator app needs, and refused to run it, where another
  engine ran it (entity-apps `RUNS.md` §7e V5). Under DRAFT 1 both runs would have named one chain.
- Listing it in `offered` is weighed against fingerprinting, as APPLICATION Q5 already says. A run record is readable
  only by its owner (the workload draft §4.2).

### 13.2 What is one and what stays two

The building map's lean was *apps and stacks are two contracts, bridged*, at the cost the map named: unifying them
would force the interactive contract into a command's shape. **The spike shows the two contracts are real, but they
are two seams, not two parallel stacks:**

| seam | between | how many |
|---|---|---|
| **the runner interface** (§2): describe, admit, run, cancel, and the run record | the supervisor and a runner | **one**, for every runner and every lifecycle |
| **what the payload sees** | a payload and the environment it runs in | **one per environment kind**: argv, env and mounts for a stack (§3); the host↔app contract for a `web-document` (APPLICATION Q6) |

So nothing is forced into a command's shape. **A `web-document` is not a stack**: it has no argv, env or workdir, and its
payload is a file bundle with an entry document (APPLICATION §5.2). §2's *admit: a stack* reads *admit: a payload of a
kind the runner offers*. *Not taken:* entity-apps' single `payload` noun merging the stack and the workload
description (`RUNS.md` §4). The workload draft's §3.1 rule (*what the payload states, the description does not
restate*) already keeps them to one home per fact, and the merge is not needed to answer either question.

### 13.3 An app that provides a runner is nesting

With the web engine a runner, an app that provides a runner (§6) is one level inside it. Its record says
`within: { runner: <the web engine's record>, environment: <the release's payload name> }`, the shape of §2's third row
(an agent in a guest), with a web engine where the guest was. `provides` and the owner's enable (§6 items 1–2) stay:
they are about consent, not shape. §6's five messages are **the web binding of §2's interface** for that level.

### 13.4 §6's web binding is the shipped hand, provisionally

The deployed host↔app contract already carries §6 (entity-apps `docs/EMBEDDING.md` §8):

| §6 (transport-neutral, APPLICATION Q6's neutral half) | web binding as shipped |
|---|---|
| `run` | `x-hand-request { verb: "run", … }` |
| `run-refused` | `x-hand-done { ok: false, reason }` |
| `run-log` | `x-hand-update { log: { stream, text } }`, only to a sender that asked |
| `run-ended` | `x-hand-done { ok: true, result }` |
| `run-cancel` | `x-hand-cancel` |

- **The neutral names stay here; the spelling is the web binding's.** A native binding spells them its own way.
- **[MUST]** A host states which optional messages it carries, and **absent means none** (the shipped `carries`). An app
  offers a withdrawal only where the host carries it, so a press is never silently dropped.
- **Provisional:** one host ships the binding and the second has not built it. The spelling settles when it does, as
  DRAFT 1's status says for every name here. The shipped `x-hand-update { phase }` is not taken into the neutral half
  until a second host needs it.

### 13.5 A withdrawal is bounded `[MUST]`

§6 says `run-cancel` ends the run whether or not the app answers, and RN-4 checks it. The shipped hand lets a receiver
declare `cancel: true`, after which the host waits for its answer **with no bound**. A payload that decides when it
ends holds the supervisor's reservation (the workload draft §4.1) and the caller's answer for as long as it chooses.
That inverts supervision.

- **[MUST]** After `run-cancel` the run ends within a bound the host sets. An answer inside the bound says how the work
  ended (`ended_by: "caller"`, or `"payload"` with its `exit_code` if it exited first). Past the bound the host ends the
  run itself and the record says the app's answer did not arrive.
- `cancel: true` is that answer window, not a licence to wait.
- *Precedent:* the process proposal ends a timed-out process the same way: it signals, waits a bounded grace period,
  and kills what remains (its §5.4).
- For an `attended` run, a caller's withdrawal ends the caller's request and not the person's run (the workload draft
  §10.3). *(Replaced by the workload draft 12.4: a withdrawal ends the run only when no other party is still attached
  through a bound device.)*

### 13.6 What changes in the body, and new checks

- §6's last bullet is removed; §2's binding table's app row reads 13.3; §2's *admit* reads 13.2; §6's `run-cancel` row
  cites 13.5; §11 Q5 is closed by 13.1; §7's `web-document` row names the web engine as that host kind's runner.
- **RN-10** one `web-document` release run on two engines: two run records that differ in the web runner's record, and
  each runner record names its engine. **RN-11** a receiver declaring `cancel: true` that never answers: the run ends
  within the host's bound, `ended_by: "caller"`, and the record says no answer came. **RN-12** a host that does not carry
  `run-cancel` lists no withdrawal in what it carries, and an app offers none there.

**Realization.** 13.1 and 13.3 rest on §1, §4 and APPLICATION §5.1 (rung 4: records two hosts agree on) · 13.4 and 13.5
on the host↔app contract, APPLICATION Q6 (rung 5) and the workload draft §4.1 · 13.2 designs nothing: it places §2 and
APPLICATION Q6 side by side. **No wire form; no landed change.**

## 14. Amendment 3 — 2026-12-10: isolation is what the payload can reach, and a mount is placed by its declaration, never by its contents

**From two of entity-apps' reports.** One asks what 12.3's *"every level isolates it"* means (N8). The other is a
build: their tab runner now places a Nix store request's paths into the image's `/nix/store` before the run
(`RUNS.md` §7k): the hand-off fell from 746 s to 11 s and the step record equals the container run's. The placement
picks a mount by what it holds (`paths.txt` and `store/`), not by anything the stack declares.

### 14.1 A property is isolated where a level that holds bounds it `[MUST]` (N8; replaces 12.3's *"every level"*)

Read literally, 12.3 marks a chroot inside a guest with no network card as not isolating `network`, so the VM, which
reaches nothing, records less isolation than a container. What a reader needs is what the payload can reach, and a
level inside a bound cannot widen it. **[MUST]** Per property:

- a level **bounds** `network` when it passes inward no reach beyond what the stack declares, and `files` when it passes
  inward no host path beyond the mounts;
- a level **holds** when nothing running inside it acts with more privilege than its own environment grants: a guest's
  root holds against the host, and a privileged container does not hold against its kernel;
- `isolation.network` and `isolation.files` are true when **some level both bounds the property and holds**. Levels
  inside that one change nothing;
- `isolation.privilege` is true when **every** level holds, as 12.3 says.

So a chroot running as root in a guest with no network card records `network: true` and `privilege: false`, which is
what each property is. A reader still recomputes all three from the chain's records (§4), which say per level what it
bounds and whether it holds. Field names settle with the first two runners of each kind.

### 14.2 A mount may be presented under a directory its environment fills, and only by declaration `[MUST]` (the copy-in)

12.2 says where a mount appears is the stack's (`at`). The placement makes a mount's entries appear somewhere no `at`
names, chosen by reading the mount. That is a runner deciding what the environment holds from the bytes of an input: two
runners given one stack disagree about what is in `/nix/store`, and a payload whose `in` mount happens to hold a
`store/` directory gets its environment changed without asking. **The need is real and the measurement shows it**, so
it gets a declaration. **§12.2's mount gains one field:**

```cddl
mounts: { * io-name => { dir: "in" / "out", at: tstr, ? is: "file", ? under: true } }
```

- **`under: true`** (an `in` mount only) presents the mount's top-level entries as entries of the environment's
  directory at `at`, **beneath** the environment's own: a name the environment already holds there stays the
  environment's, and the run record lists the mount's names it did not present. Both sides are named by content, so
  the result is a function of named inputs and the run stays hermetic (12.4).
- **[MUST]** Presented entries follow 12.1's table. How a runner presents them (an overlay, links into a 9p share,
  aliases in a store) is its translation, and is recorded as one.
- **[MUST NOT]** A runner presents a mount anywhere but its `at`, or changes what its environment holds, because of
  what a mount contains.

⇒ For entity-apps' tab: the request's store becomes an `in` mount with `at: "/nix/store"`, `under: true`, whose top
level is the store paths (its `paths.txt` stays where the payload reads it, in a mount of its own or the same one at a
second `at`, which is the payload's choice). Their payload's skip of a path already present is then redundant, and
harmless.

### 14.3 One more reason for 12.1's owner and group

entity-apps measured a second reason for presenting owner and group as `0`: over 9p, changing a file's owner in the
guest copies the file into guest memory.
12.1's rule is unchanged. The same report's engine finding is already 13.1's.

### 14.4 What changes in the body, and new checks

12.3's third bullet reads 14.1; 12.2's `mounts` reads 14.2's. **RN-13** a chroot, as root, in a VM with no network
card: `isolation` records `network: true`, `files` as the VM's shares make it, `privilege: false`. **RN-14** one stack
with an `under: true` mount at a directory the environment fills, one name in both, run on two runners: the command
lists the directory identically at both, the shared name is the environment's, and each record lists it as not
presented. **RN-15** the same mount without `under`, holding a `store/` directory: the environment's directory is
unchanged at both runners.

**Realization.** 14.1 rests on §1 and §4 (each level is a runner with a record) and 12.3's per-property record · 14.2 on
12.1, 12.2, 12.4 and SOFTWARE-TREE §1 (a bundle's entries) · 14.3 on 12.1. **No wire form; no landed change.**

## 15. Amendment 4 — 2026-12-11: what two runs must agree on is content, and what may differ between them is a setting of the run

**From entity-apps' measurements against DRAFT 1 + Am. 1–3** (`ROUTING-2026-12-10-c-entity-system-architecture-SEVEN-GAPS-WHERE-YOUR-DRAFTS-MEET-OUR-NUMBERS-A-TIME-LIMIT-IN-CONTENT-NO-CAPACITY-FIELD-AND-YOUR-SECOND-WALL-TRIGGER-HAS-FIRED`,
BH-33, BH-34, BH-35, BH-39; their audit `docs/plans/interop/AUDIT-2026-12-10-the-stack-read-against-what-we-measured.md`
§2 G1–G3, G7). **One test decides all four**, and it is PACKAGE §2.5's, read for the stack rather than the build:
*the runner is everything the output is claimed not to depend on; moving the runner must not move the output.* A field
two runs must agree on for their outputs to be compared is content and belongs in the stack. A field that may differ
between two runs of one stack is a setting of the run: it is chosen at `apply` or by the runner, and the run record
carries it. A setting placed in content renames the stack when it changes, so one output sits under two requests. An
agreement left as a setting lets two runs that should agree diverge, and nothing reports it.

### 15.1 The time limit is a setting of the run, never part of the stack `[MUST]` (BH-33)

One stack, ripgrep 15.2.0, ran in 77 s on podman, 1188 s on native aarch64 under qemu-user, 3429 s in the tab with one
job and 958 s with its CPUs (their `RUNS.md` §7g, §7n). A limit written into the stack either refuses the slow runner or
means nothing on the fast one, and raising it renames the stack and every `{kind}_stack` key that records it.

- **§3's `? timeout_ms` is removed from the stack.** The limit is `apply`'s (WORKLOAD §4.1), as `instance` is (§12.5).
- **[MUST]** A runner states its own ceiling in its `offered` entry (15.2), set by its owner. `admit` refuses an `apply`
  whose limit is above the ceiling, naming the ceiling. An `apply` that sets no limit runs under the ceiling.
- **[MUST]** The run record carries the limit the run ran under. `ended_by: "timeout"` reads against it.
- VM §4's *"the earlier of `timeout_ms` and `apply`'s"* reads *apply's, within the runner's ceiling*. §5's native
  `timeout_ms` and §6's `run` message carry the run's limit, not the stack's.
- *Why this also bounds a caller.* A limit only `apply` sets would let a caller hold a reservation for as long as it
  names. The owner's ceiling is what stops that, the way §13.5's bound stops a payload that will not end.

### 15.2 A runner states what it can hold, and admission compares against it `[MUST]` (BH-34)

`offered-runner` (§4) is `{kind, runner, arch, target}`. WORKLOAD §4.1 refuses `insufficient_capacity`, but no runner
states a capacity to compare against. Two runners hit two walls an hour in: QEMU-wasm's function table after 6256 s,
and unkernel's `No space left on device`, because in a tab the guest's disk is its memory (their `RUNS.md` §7l, §7n).
*This is the second runner at a different wall, the trigger `-12-10-i` named when it declined to write the rule on one.*

```cddl
offered-runner = { kind: tstr, runner: hash, ? arch: [+ tstr], ? target: tstr,
                   ? capacity: runner-capacity, ? attends: true, * tstr => any }
; Amendment 4 of the workload draft (12.2): `? attends: true` reads `? devices: [* device-kind]`
runner-capacity = {
  ? memory_bytes:  uint,                    ; what one run may hold
  ? scratch_bytes: uint / "memory",         ; "memory": scratch is drawn from memory_bytes, one pool
  ? cpus:          uint,
  ? time_ms:       uint,                    ; 15.1's ceiling
}
```

- **The ceilings are in the `offered` entry, never in the runner record.** The runner record is content: its hash is a
  run key, and the chain (§4) commits to it. An owner raising a ceiling must not make two runs through one runner look
  as if they passed through two. Capacity is a fact about the host now, which is what `offered` holds (DEVICE §7).
- **[MUST]** `admit` refuses a payload whose reserve (WORKLOAD §4.1) is above a stated ceiling, naming the ceiling. Where
  `scratch_bytes` is `"memory"`, it compares memory and scratch reserved together against `memory_bytes`.
- **The units are DEVICE §4's** (`_bytes`, a count), and a ceiling is a capacity field under DEVICE §5's fidelity rule:
  the supervisor reads it at exact fidelity, and any other reader gets DEVICE's coarse value or nothing.
- **An absent ceiling admits.** It is the honest state of a runner that has not measured itself. 15.4 makes the cost
  of that visible.
- `attends` says the runner can attach a person to a run (WORKLOAD §10.2's admission reads it). A headless runner
  leaves it absent. *(Replaced by WORKLOAD 12.2: `devices` lists the device kinds the runner can present.)*
- **[MUST] An `offered` entry claims only what a run on it has shown**: the runner itself, each ability it lists
  (APPLICATION Amendment 7, A7-1) and `attends`. A host finds this out by running a payload that needs it, and keeps that
  run's record like any other. The entry **[MAY]** name that run (meta `MA-09b-3`). *Presence is not validity:* a
  container runtime on `PATH` with no subordinate id range, a `/dev/kvm` the person cannot open, and a web engine
  without an ability an emulator needs each look present and fail at start (meta `DESIGN-THE-ENTITY-BUILD-PIPELINE`
  §12.1). DEVICE §7's accuracy rule is this, read for runners.
- **A native host with an embedded web engine lists the app-provided runners nested in that engine** (13.3), each
  only once its own run has passed (meta `MA-09b-1`). §7's table is the kinds a host can offer, not a list each host has.

### 15.3 The resources a run is given are settings the run record carries, never part of the request `[MUST]` (BH-35)

Their §7n run 4: moving a recipe from `-j 1` to `-j $(nproc)` produced a second request (`.drv`) with the same output.
One output now sits under two requests, and the difference is a setting of the run. The guest's CPU count was inferred,
not recorded.

- **[MUST]** The run record carries what it was given: `given: { ? memory_bytes, ? scratch_bytes, ? cpus }`.
- **[MUST]** A runner presents what it gives to the command through its environment kind's own means. The base names no
  operating system's spelling for it (§12.7), so the means is the kind document's or the translation's.
- **[MUST NOT]** A request (PACKAGE §2.2) or a stack is computed from what a run is given. A request that reads it is a
  request format's defect, reported by the check below, and the fix is the recipe's. *Theirs, owed: recipes take
  parallelism from the runner.*

### 15.4 A run that ends on a wall says which wall `[MUST]` (BH-34 item 3)

The log was the only record that either run above died of a resource. Neither record said so.

- WORKLOAD §3.6's `ended_by` gains **`"limit"`**, with `limit: tstr` naming which: one of 15.2's ceiling names when the
  run reached a ceiling its runner stated.
- **[MUST]** A run that ended on a wall its runner did not state records `limit: "undeclared"` and the runner's reason.
  It never records `ended_by: "payload"`. *An undeclared wall is a gap in the runner's `offered` entry, and this is how
  it becomes attributable to the runner instead of looking like the payload's failure.*

### 15.5 Each level of the chain states its own facts, and the host attests what crossed its own boundary `[MUST]` (BH-39; answers §11 Q1)

In entity-apps' tab, the host sees the inputs it handed, the outputs it lifted, the log and the release it started. The
build tool's `sandbox`, the inner `isolation`, the CPU count and the guest kernel are what the app tells it. A record
that signs both kinds alike reads as though the host observed all of them. *A peer can prove what it has, never what it
is running* (`MAP-BUILDING-THE-SYSTEM-WITH-THE-SYSTEM` SC-46).

**Their ask was a host-observed or runner-reported mark on each field. The line already exists as a level boundary,
not a field property:** §1 makes every level a runner with a record, and what one level can observe is exactly what
crosses the boundary it implements.

- **[MUST]** The host's signature over a run record attests the host's own level: the payload and `in` mounts it handed
  (by name), the `out` mounts it lifted (by name), the log bytes it received, the limit and `given` it set, and the
  runner it started. **These are the only fields in the convergence key** (PACKAGE §2.5), so nothing in the key moves. *Read by Amendment 11 (22.3): every field of the key is among these. The payload is the request under a `{kind}-stack` format and the runner under a format whose statement says so (PACKAGE A6-1).*
- **[MUST]** Every fact below that level (an inner level's `isolation` and `sandbox`, a `given` the inner level chose, a
  guest kernel) travels as **that level's record or report**, named by hash in the chain (§4), and is read as that
  level's statement. A host that relays a report signs that it received it, never what it says.
- **[MUST]** A value derived from the chain (14.1's `isolation`) names the levels it rests on. A reader can then see that
  `isolation` inside an app-provided runner rests on the app's report.
- *Not taken:* a mark on each field. The same field (a CPU count, `isolation`) is host-observed at one level and
  reported at the next, so a per-field mark would be per-field per-level, and that is the chain.

### 15.6 What changes in the body, and new checks

- §3 loses `timeout_ms`. §4's `offered-runner` reads 15.2's. §5's native run and §6's `run` message carry the run's
  limit. §11 Q1 is answered by 15.5. VM §4's job-end sentence reads 15.1's. WORKLOAD §3.6 gains `limit`, `given` and
  `ended_by: "limit"`. §9's *"§5 lists the stack kinds as workload payloads"* reads *"§5 lists the stack kinds"*:
  they are release payload kinds too (APPLICATION Amendment 7, A7-2).
- **RN-16** one stack applied with two limits on one runner: one `{kind}_stack` key; an `apply` above the runner's
  ceiling is refused, naming it. **RN-17** a runner whose `scratch_bytes` is `"memory"` is given a payload whose memory
  and scratch reserves each fit but whose sum does not: refused at `admit`, no run record. **RN-18** one recipe run at
  one CPU and at four: one request name, one output, and records that differ in `given`. **RN-19** a run that exceeds a
  stated ceiling records `ended_by: "limit"` with that ceiling's name; a run killed by an engine fault the runner did not
  state records `limit: "undeclared"`, never `"payload"`. **RN-20** an app-provided runner's run: the host's record names
  the app level's report by hash, and the derived `isolation` names the app level among the levels it rests on.

**Realization.** 15.1 and 15.3 rest on PACKAGE §2.5's input/runner test and WORKLOAD §4.1 (rung 4) · 15.2 on DEVICE §4,
§5, §7 (rung 4: records two hosts agree on) · 15.4 on WORKLOAD §3.6 · 15.5 on §1, §4 and `EXTENSION-ATTESTATION` (what a
signature binds). **No wire form; no landed change.** Field names settle with the first two runners of each kind, as
for every name here.

## 16. Amendment 5 — 2026-12-11, first pass: a stack may carry its inputs, and a native run may see its mounts where the program expects them

**From the runtime-binding study** (`EXPLORATION-NIX-FUSES-FOUR-THINGS-INTO-ONE-PATH-PULLED-APART-RUNTIME-BINDING-IS-A-STACK-WITH-ITS-INPUTS-BOUND-BY-CONTENT-AND-A-BUILDER-OF-OUR-OWN-CAN-START-FROM-THE-SAME-SEED`,
register SC-57). **A first pass, to be audited before anyone
builds on it.** A program runs against exactly what it was built with when each path its bytes name holds those
bytes. A stack already says where each mount appears (12.2) and presents a store beneath a directory by declaration
(14.2). Two things stop it carrying a program's runtime binding, and this amendment adds them and nothing else.

### 16.1 A mount may be bound in the stack `[MUST]` (the study's piece 1)

Today every `in` mount is bound to a bundle name at `apply` (WORKLOAD §3.3). That is right for a build step, whose
inputs are the requester's. For a program, the libraries it runs against are part of what it is: the same program with
other libraries is a different thing to run, and 15's test says so. *A field two runs must agree on is content and
belongs in the stack.* **§12.2's mount gains one field:**

```cddl
mounts: { * io-name => { dir: "in" / "out", at: tstr, ? is: "file", ? under: true, ? bound: hash } }
```

- **`bound`** (an `in` mount only) names the bundle the mount holds, by its bundle name (SOFTWARE-TREE §2.2). The
  stack's own name then commits to it.
- **[MUST]** A mount the stack binds is not bound at `apply`. An `apply` that names it is refused, naming the mount. A
  mount the stack does not bind is bound at `apply` as WORKLOAD §3.3 says, and an unbound one still refuses the run.
- **[MUST]** A runner fetches a bound mount's bundle like any input, by content from any holder, and a run whose bound
  bundle it cannot obtain fails before the command starts, naming the mount. *Corrected by Amendment 6 (17.3): a bound hash is admitted only as the caller supplied or can read it, and a release's only through its closure.*
- **A release whose payload is a stack** (APPLICATION Amendment 7, A7-2) **therefore carries its runtime inputs.** Its
  closure (APPLICATION Amendment 4) includes every bound mount's bundle, and holding or offering the release holds or
  offers them.
- *A Nix-built program is one bound mount, its closure, `at: "/nix/store"`, `under: true`. A program built with
  `--prefix=/opt/app` is a bound mount at `/opt/app` and one at each library path its bytes name. A program that finds its
  libraries relative to itself needs only its own mount.*

### 16.2 A native environment may give a private view `[MUST]` (the study's piece 2)

*The field below is removed by Amendment 6 (17.1): an absolute `at` on a native mount says it. Its rules stand, read for an absolute mount.*

On the host, a mount appears under the run's working directory (12.2), so a program whose bytes name `/nix/store` or
`/opt/app` cannot run natively against a mount. **§3's environment gains one option:**

```cddl
  / { native: tstr, ? view: "private" }
```

- **`view: "private"`** runs the command in a private view of the host's file system: the host's root as it is, with
  each mount presented at its `at`, an absolute path, over it. Nothing outside the run changes, and the view ends with
  the run.
- **[MUST]** A runner offers `view` only where a run with it has passed (15.2), and states it in `offered`. A stack
  asking for it on a runner that does not offer it is refused at `admit`, naming `view`.
- **[MUST]** The run records the view it was given, and every mount presented. Its `isolation` is derived as 14.1 says:
  the host stays readable, so `files` is not isolated, and the run is `hermetic: false` when the program can read a host
  file no mount names. *A program that reads only its bound mounts gives the same output whatever the host holds; one
  that falls back to a host library does not, and the run records which happened only if the runner observes it (open,
  Q-16b).*
- How the view is made (a mount namespace, bubblewrap, a ptrace or interception engine, a guest) is the runner's
  translation, recorded as one.

### 16.3 A rebind is a new stack, and its evidence is a run

Running a program with a bundle other than the one it was built against (a patched library in a library's place) is a
claim that the two are compatible. A backport, a runtime update or a graft makes that claim without a record. **Here it
is a new stack**, differing from the old in one `bound`, and a run of it is the evidence, read as PACKAGE A4 reads a
build: a run that passes shows the program works with that bundle as far as the run exercised it, and a run that fails
is kept. **No field marks a stack a rebind.** That it binds something other than what the program was built against is
visible by comparing it with the build record's inputs, and a reader shows that difference.

### 16.4 What changes in the body, and new checks

- §3's environment and 12.2's mount read as above. WORKLOAD §3.3's *"an unbound input refuses the run"* reads *"an input
  neither the stack nor the `apply` binds refuses the run; an `apply` binding a mount the stack binds is refused"*.
  APPLICATION Amendment 4's closure of a release whose payload is a stack includes its bound mounts.
- **RN-21** a stack binding `lib` and an `apply` naming `lib`: refused, naming `lib`. **RN-22** two stacks differing only
  in one `bound`: two stack names; the program's bundle held once. **RN-23** a stack with `view: "private"` on a runner
  that does not offer it: refused at `admit`, naming `view`, no run record. **RN-24** a program whose bytes name
  `/opt/app/lib`, run natively with a private view and its library bound at `/opt/app/lib`: it runs, and the host has no
  `/opt/app` after the run. **RN-25** the same stack with its library's bundle withheld: fails before the command starts,
  naming the mount.

### 16.5 Open, for the audit

| # | question |
|---|---|
| Q-16a | **Another platform.** A per-process view needs a facility the host provides. macOS and Windows have none without an administrator (the study's §6): no runner there offers `view` except through a guest. A native stack's mounts under the working directory are then the binding, for a program built to find its libraries relative to itself, which is both platforms' norm. Should 12.2 name that as the portable binding? |
| Q-16b | **A sealed view**: only the bound mounts and the device nodes a program needs, the host's own files hidden, so the run is hermetic. Is that a second `view` value, or a container environment with an empty image? A desktop program needs the host's graphics driver, which no bound mount supplies |
| Q-16c | **A mount's place in `env`.** Without a view a mount appears under the working directory. A program that reads its dependencies' locations from variables needs the stack to say *the path where mount `lib` was placed*. A substitution in `env`, or a fixed rule (the working directory is the command's cwd)? |
| Q-16d | **Where a release names its stack for each platform.** One release, a stack per `target`? APPLICATION's payload is one hash |

**Realization.** 16.1 rests on 12.2, 14.2, WORKLOAD §3.3 and APPLICATION Amendments 4 and 7 (rung 2: a field on a
content-named object; the fetch is `EXTENSION-CONTENT` by name) · 16.2 on §3, 14.1, 15.2 and the process proposal's
`run` (rung 4: what a runner offers, read from its record) · 16.3 on PACKAGE A4 (rung 1: no new mechanism). **No wire
form; no landed change.** Field names settle with the first two runners that build them.

## 17. Amendment 6 — 2026-12-11: the audit of Amendment 5. `view` goes, `bound` stays and is a caller's input, two mounts in one place are ruled, and a stack's closure is stated here

**Amendment 5 was a first pass, written to be audited before anyone built on it. This is that audit.** It walked §16
against the composition ladder, the glossary, the drafts it touches, the platforms' own documentation and the study's
six cases. **One field is removed, one rule is corrected for security, three rules are added, and one open question is
answered.** Nothing in §16's model changes: a program's runtime binding is a stack whose input mounts are bound by
content.

### 17.1 `view` is removed: the form of `at` already says it `[MUST]` (replaces 16.2's field; answers Q-16a)

**Remove-one.** Delete `view: "private"` and nothing is lost: a native stack whose mount names an absolute `at` needs
exactly what the field asked for, and one whose mounts are all relative never needs it. The field restated what the
mounts say, so two homes could disagree (a `view` with no absolute mount, an absolute mount with no `view`). **And the
word collides**: the core's *view* is the request's view (core §6.5), a resolution scope in which a miss is a refusal,
never a fallback, and the run 16.2 describes falls through to the host's own files. **§3's environment returns to
`{ native: tstr }`, and 12.2's native `at` reads:**

- **A relative `at`** places the mount at that path under the run's working directory. **This is the portable binding**:
  every platform runs it, and it is what a program that finds its libraries relative to itself needs (`$ORIGIN` on
  Linux, `@rpath` and `@loader_path` on macOS, the application's folder on Windows).
- **An absolute `at`** places the mount at that path over the host's own file system, for this run only: the host's
  root stays as it is, the mount covers that path, nothing outside the run changes, and the placement ends with the run.
- **[MUST]** A runner admits a native stack with an absolute `at` only if its `offered` entry states that it places
  absolute mounts, which it states only after a run with one passed (15.2). Otherwise `admit` refuses, naming the mount.
  **No `requires` word**: the stack already says it, and what the payload states is not restated (WORKLOAD §3.1).
- 16.2's other rules stand, read for an absolute mount: the run records every mount placed; `isolation.files` is false;
  the run is `hermetic: false` when the program can read a host file no mount names; how the placement is made is the
  runner's translation, recorded.
- **Where a runner can offer it.** On Linux, with user namespaces (or a ptrace or interception engine where they are
  refused). **Not on macOS or Windows without an administrator**, which have no unprivileged per-process file system
  view; there a stack with an absolute `at` runs only through a guest.

### 17.2 `bound` stays: what it adds, and the defect it closes

**Remove-one names the loss.** Without `bound`, a release whose payload is a stack carries none of its program's bytes:
every `in` mount is bound at `apply` (WORKLOAD §3.3), a native stack's environment is no content, and its command is
strings. APPLICATION Amendment 7 says such a release carries *"through its stack, its mounts"*. **Until 16.1 that was
false**, because a mount named only a place. `bound` is what makes a stack release carry its program and its runtime
inputs, and what makes the stack's name commit to them.

**It is not a second home for WORKLOAD §3.3's binding.** Each mount is bound in exactly one place, the stack or the
`apply`, and RN-21 refuses both. This is WORKLOAD §3.1's rule (*what the payload states, the description does not
restate*) read for `apply`.

**The word is the core's.** A binding is a path's association with a content hash (core §1.7, `EXTENSION-TREE` §2.1),
and a bound mount is that: `at` → bundle name. Changing what a path is bound to is a rebind in the landed sense too
(`SYSTEM-COMPOSITION` §1.1). The collision is in this document: 14.1 uses *bounds* for a limit. At the fold, 14.1's verb
reads *confines*.

### 17.3 ⛔ A bound hash is a caller's input, and a host's holding admits nothing `[MUST]` (corrects 16.1's third bullet)

16.1 says a runner fetches a bound bundle *"like any input, by content from any holder"*. **Read with the host's own
store, that is a confused deputy.** A caller who knows the hash of a bundle the host holds for someone else writes a
stack that binds it, applies it, and reads it back from the run's outputs. The caller never had to read it, only to
name it. **A bound hash is a hash the request names, inside an entity the request named** (core §6.8, *A hash the
request names is authority to nothing*). 16.1's third bullet reads:

- **[MUST]** A bound mount is an input, and WORKLOAD §4.2's input rule applies unchanged. It binds only a bundle the
  applying caller supplied or can already read, fetched under the caller's authority. **That the host holds it admits
  it for no one.** An inadmissible bound hash is answered as a bundle that cannot be obtained (16.1's second rule): the
  same refusal, naming the mount, at the same step.
- **A release's bound bundles are admitted through the release.** A person who presses a release is its run's
  principal, and the person can read their own files. But the hashes were written by the publisher, and a hash an
  entity carries is its author's claim, not an admission (core §6.8, *Readable*: structure admits only hops whose
  admission was guaranteed when written). **[MUST]** A bound bundle of a release's stack is admitted only as a member of
  that release's closure, obtained by the release's road (APPLICATION §3, Amendment 4). A publisher that binds the
  hash of a file the person holds privately, and does not serve it, gets a run that cannot obtain the mount, never a
  run that reads the person's file. *Otherwise a stack reads, as its app, a file the person never granted it
  (APPLICATION §6), and a success or failure tells the publisher whether the person holds the file.*
- **The same oracle sits in a closure fetch that skips what the store holds**, and it is not this document's. It is
  ruled in the download draft (`PROPOSAL-A-DOWNLOAD-IS-THE-RELEASE-…` Amendment 1).

### 17.4 Two mounts in one place `[MUST]` (new)

12.2 and 14.2 say where one mount appears, and nothing says what happens when two meet. `mounts` is a map, so a runner
that resolves an overlap by order resolves it by key, and two runners disagree about which bytes a path holds. Overlaps
are not exotic. A program built with a stable path per library puts a mount at `/opt/app` and others beneath it. On
Windows a library's own imports are searched as bare module names from the application's folder, never from the
importing library's folder, so a program's libraries meet in one directory, merged by `under: true`. **Each case gets
one answer, decided from the stack alone:**

| two mounts | answer |
|---|---|
| one `at`, neither `under` | **refused** at `admit`, naming both |
| one `at`, both `under` | their top-level entries are presented together. A name both hold **with the same content is presented once**. A name they hold with **different** content is **refused** at `admit`, naming both mounts and the name. *Nothing picks a winner* |
| one `in` whose `at` lies inside another `in` | the deeper is presented over the shallower, at its path. The order is the paths', never the keys' |
| any mount whose `at` lies inside an `out`, or an `out` inside another mount | **refused** at `admit`: the `out`'s bundle would depend on what was placed in it |

*Why refused and not resolved.* A merge that silently picks one of two libraries is the failure the binding exists to
remove, and in a refused stack the clash is visible. The check needs only the bundle names, which `admit` already has
for bound mounts. For mounts bound at `apply`, the check runs at `apply`. 14.2's rule is unchanged: a name the
environment already holds stays the environment's.

### 17.5 A stack's closure is stated here `[MUST]` (new; answers 16.4's APPLICATION sentence)

APPLICATION Amendment 4 names a release's closure as *"the payload and, for a file set, every file of it"*. For a stack
payload that is the stack alone: not its environment and not its bound bundles. A host could then say *installed* while
holding none of the program. **The closure of a payload is its kind document's to state, and for a stack it is:**

- the stack;
- its environment's content: a VM spec and every disk it names (VM §2); a container image and its `root` bundle (§5);
  nothing for `native`;
- every bound mount's bundle (16.1).

**[MUST]** An environment named by a foreign name (12.6's `{ container: { oci } }`) cannot be held here, so a release
on one never has a complete closure and is never *installed* (APPLICATION Amendment 4). **[MUST]** A release's stack
binds every `in` mount. A host shows one with an unbound `in` as not runnable and does not start it, because no `apply`
supplies a person's binding yet (APPLICATION A7-2 names that road and leaves it undesigned). APPLICATION carries the
pointer (its Amendment 8).

### 17.6 Who can rebind, by platform

16.3 makes a rebind a new stack, and **its reach differs by platform**. A mechanism assigned to someone must be
reachable by them, so the table says who can make one:

| platform | a rebind of one library is made by |
|---|---|
| Linux | anyone who writes the stack: a publisher, a distributor publishing its own release, a person for their own runs |
| Windows | the same. Authenticode signs each file, so a library signed by another party still loads, unless the host's application-control policy says otherwise |
| macOS, Hardened Runtime | **only the program's signer**, or a program built with library validation disabled. Library validation *"prevents a program from loading frameworks, plug-ins, or libraries unless they're either signed by Apple or signed with the same Team ID as the main executable"* (Apple, *Disable Library Validation Entitlement*). A library inside a signed app bundle is also under the bundle's seal |

**So on macOS the signature is a pin inside the bytes.** A patched library costs a re-signing by the publisher, which is
Nix's cascade at one level. The model is unchanged: the rebind is still a new stack, and its run is still the evidence.
Only the actor who can make the claim changes.

### 17.7 The study's stable-path lean, attacked: a builder's convention, not the stack's

The study's §6 option 3 (*a stable path per package name, filled by the stack*) was attacked on the four points the
audit set:

- **Two packages want one name.** Across processes, nothing collides: each stack binds its own, so the names mean
  something only inside one stack and no registry of names is needed. Inside one process, two contents at one path is
  17.4's refusal. Windows' one-module-per-name rule is the same limit, stated by the platform.
- **A program naming `/nix/store` paths and a stable path.** Two mounts, one `under` at `/nix/store`. Each library still
  finds its own dependencies by its own baked paths, so the stack binds the transitive set, declared and shown by a
  run, never scanned (§16.1, the study's §4).
- **Is it something a stack must express?** **No.** The stack expresses `at` and `bound`, and nothing else is needed.
  The layout of names under a root is a **choice a builder makes** (`SYSTEM-ARCHITECTURE` §13.5b: a choice recorded as
  a choice, not a necessity). Two builders with two layouts produce bundles that do not mix in one stack, as Nix's and
  Guix's do not. **The spec carries no stable-path convention.** A builder of our own may adopt one and say so in its
  own document.
- **Per platform, the convention's form.** Linux: per-name directories, found by `$ORIGIN`, or by absolute paths under
  a runner that places them (17.1). macOS: per-name directories found by `@rpath`, under 17.6's signing limit. Windows: a
  per-name subdirectory works only as a private side-by-side assembly. Otherwise the libraries meet in the program's
  folder, merged by `under`, and 17.4 rules the clashes.

### 17.8 The six cases, walked as stacks

Each is a concrete change to the stack `S = { native: "x86_64-linux", command: ["app/bin/prog"], mounts: { app:
{in, at: "app", bound: P}, lib: {in, at: "lib", bound: L} } }`, released as `R`.

| case | the stack | holds? |
|---|---|---|
| C1 a patched library `L'` | rebuild: `P'` and `L'`, a new `S'`; or rebind: `S'` = `S` with `lib.bound: L'`, released as `R'` replacing `R`. Only `L'` is fetched; a run of `S'` is the evidence | **yes**; on macOS, 17.6 |
| C2 the compiler changes | a rebuild: `P'`, `S'`, `R'` | yes |
| C3 two programs, two versions of one library | two stacks, `lib.bound` differing; each run places its own | yes. Inside one process: 17.4 |
| C4 one application updates | `R'` with `S'`; the closure difference is fetched (17.5), subject to the download draft's Amendment 1 | yes |
| C5 the whole system updates and rolls back | unchanged by this amendment: a release pointer and its predecessor. State is not versioned with code, here or anywhere studied | outside |
| C6 Nix goes away | a Nix-built `S` is `{ nix: { in, at: "/nix/store", under: true, bound: C } }`: it runs wherever a runner places absolute mounts (17.1), with no Nix installed. On macOS it needs `/nix` set up once by an administrator, or a self-relative rebuild; presenting into a host's shared `/nix/store` is the Nix bridge's work, not a runner's placement | yes on Linux; macOS and Windows by guest or rebuild |

### 17.9 The open questions, after the audit

- **Q-16a** is answered by 17.1: the portable binding is a relative `at`, and it is named by the path's form.
- **Q-16b** (a sealed run). **Lean: no new value.** A run that sees only its mounts is a `container` environment with
  a minimal image (§5), which already exists. The host's graphics driver is a device the attaching runner presents,
  as display and sound are (WORKLOAD 11.1). Which devices a desktop program needs is what the closure-bundle experiment
  measures.
- **Q-16c** (a mount's place in `env`). **Lean: no substitution.** The working directory is the command's `cwd`, so a
  relative `at` is a relative path the program can use as it stands. A substitution syntax in `env` would be a small
  language. A program that needs an absolute path is started by a wrapper in its own mount. Held until a builder's
  program needs more.
- **Q-16d** (a stack per platform) is APPLICATION's, and moves to its open questions with the download review.

### 17.10 What changes in the body, and new checks

- §3's environment loses 16.2's `view`. 12.2's native `at` reads 17.1's. 16.1's third bullet reads 17.3's. 14.1's verb
  reads *confines* at the fold. RN-22, RN-23 and RN-24 are replaced. APPLICATION Amendment 4's closure reads 17.5's.
- **RN-22** a release whose stack binds `lib`: the host says *installed* only once it holds `lib`'s bundle, and a
  release whose stack leaves an `in` unbound is shown as not runnable and never started. **RN-23** a native stack with an
  absolute `at` on a runner whose `offered` does not state absolute placement: refused at `admit`, naming the mount, no
  run record. **RN-24** a program reading `/opt/app/lib/x`, run with that path bound, on a host that holds a different
  `/opt/app/lib/x`: the program reads the bound bytes, and after the run the host's file is unchanged and no other
  process saw the mount. **RN-26** a caller applies a stack binding the hash of a bundle the host holds for another
  principal: refused exactly as a bundle nobody holds. **RN-27** a release binding the hash of a file the person holds
  privately and the publisher does not serve: the mount cannot be obtained, and the run never starts. **RN-28** two
  `under` mounts at one `at` sharing a name: same content, presented once; different content, refused naming both and
  the name. Nested `in` mounts present the deeper over the shallower, identically on two runners. A mount inside an
  `out`: refused.

**Realization.** 17.1 rests on 12.2 and 15.2 (rung 4) · 17.3 on core §6.8 and WORKLOAD §4.2 (rung 1: the landed rule,
applied) · 17.4 on 12.2, 14.2 and bundle names (rung 2) · 17.5 on APPLICATION Amendment 4 and §3, §5 here (rung 2) ·
17.6 and 17.7 add no rule. **The ledger:** one field removed (`view`), one MUST corrected (17.3), three added (17.1's
admission, 17.4, 17.5). **No wire form; no landed change.**

## 18. Amendment 7 — 2026-12-11: a run is hermetic when every input is in its input set, and an image's digest names its layers, not the files a command reads

**12.4 and 12.6 disagreed.** 12.4 says a run is hermetic when it read nothing but *"its environment and its `in` mounts,
each by name"*. 12.6 says a plain step built on an image named by OCI manifest digest is `hermetic: false`. A manifest
digest is a name, so read together they contradict each other. Two answers were weighed, and **neither is taken. 12.6
stands, and 12.4 is reworded to say what PACKAGE, VM and WORKLOAD already say.**

### 18.1 The two answers not taken

- **(a)** A manifest digest stands as an input name in PACKAGE §2.5's convergence key, before the OCI bridge exists.
- **(b)** `hermetic` asks only whether the run read something no name covers. An image named by digest in the
  environment then leaves a plain step hermetic, and whether the image is an input or the runner is the builder's
  prediction for the key (PACKAGE A4-2), with a wrong one showing up as two outputs under one key.

### 18.2 Not (b): an image the output is built on is an input, by definition

PACKAGE §2.5 defines an input as *"anything the output may depend on"*, naming *"a base image whose files the output
is built on"*, and the runner as *"everything the output is claimed not to depend on"*. **Where the line falls is a fact
about where the step's tools come from, not a choice.** A builder may claim that an image is only the runner, because
the step's toolchain arrives on `in` mounts and the image supplies only a shell. Moving the runner tests that claim. A step
whose compiler is the image's has no such claim to make.

Under (b), two builders who compile one source on two images, each pinned, record **one key** and `hermetic: true`.
Their two outputs then read as a build that is not deterministic (A4-2's second row), when the cause is an input the key
never held. `hermetic: false` is what tells a reader the other reading is open. **The collapse appears only between two
parties**: each party's own records are consistent, and no test one party runs on its own fails.

### 18.3 Not (a): a manifest digest names the layers, not the files the command reads

PACKAGE §3 names an input *"as it was laid out for the runner"*. A manifest digest commits to the image's configuration
and its compressed layer blobs. **The tree the command reads is the runtime's unpacking of those layers, and the
runtime's settings change it**: containers-storage's `ignore_chown_errors` squashes an image's *"multiple UIDs … down to
the default uid"*, and its `force_mask` rewrites the permission bits of unpacked files (`containers-storage.conf(5)`).
One digest on two hosts can present two trees, so a key holding the digest predicts one output where two are possible.
12.1 closes that gap for an `in` mount with one presentation table. Nothing closes it for an image. In the other
direction, the same files recompressed get another digest, so a digest also misses agreements that a bundle name would
find.

*The comparison that motivated (a), with a Nix store path, does not hold either.* PACKAGE §3 lists a store path among the
foreign identifiers that are **not** input names: a store path is computed from a build's inputs, not from the bytes
at it.

### 18.4 What 12.4 reads, and 12.6 stands `[MUST]`

**12.4's first sentence reads:** `hermetic` is a property of **one** run. It is true when everything the run read is named
in its input set by bundle name (PACKAGE §3), apart from an environment the output is claimed not to depend on
(PACKAGE §2.5's runner). **An environment whose files the output is built on is an input.** It is named in the input
set by bundle name, or the run is `hermetic: false`. This is VM §6's rule for a disk, and the rule WORKLOAD §3.6 leaves
to the runner's document, stated once for every environment kind.

**12.6 stands.** Its first bullet's reason reads: the digest names the image's layers and not the files the command
reads (18.3), and the image is not in the input set. A step whose image is only its runner is unaffected, as 12.6 says.

### 18.5 What a build on an OCI image witnesses

**Every run is a witness** (PACKAGE A4-1). A plain step on an image named by digest is a witness under `hermetic:
false`. Its image is recorded by digest under the `container` key (§4), so a reader comparing two records sees whether
their images differed. Pinning every image by digest, pinning packages to a snapshot and splitting each fetch into its
own step (12.4) make such a step **repeatable**. They do not make it hermetic. There are two roads to that:

1. **The image only as the runner.** A Nix or Guix step, or any step whose toolchain arrives on `in` mounts as bundles,
   prepared by an earlier step, with the image supplying only what the output is claimed not to depend on. Moving the
   runner tests that claim.
2. **The image as a bundle.** When the OCI bridge names an image's unpacked files as a file bundle, presented by 12.1's
   table (§5's limit stands: an image needing setuid tools is not a file bundle), 12.6's last bullet moves it to
   `{ container: hash }`, and it can be named as an input (B-395).

### 18.6 What changes in the body, and a new check

- 12.4's first sentence reads 18.4's. 12.6's first bullet gives 18.4's reason. PACKAGE §2.5 and §3, VM §6 and
  WORKLOAD §3.6 are unchanged: they already say this.
- **RN-29** one source compiled by a plain step on two images with different toolchains, each pinned by manifest
  digest: both records are `hermetic: false`, and their `container` keys differ. The same step with its toolchain on an
  `in` mount, run on the same two images as its runner: both records are `hermetic: true` under one key.

**Realization.** 18.4 rests on PACKAGE §2.5 and §3, VM §6 and WORKLOAD §3.6 (rung 1: no new mechanism; the drafts'
rule, stated once) · 18.5 on PACKAGE A4-1 and §4 here. **The ledger:** no field added or removed; one MUST reworded (12.4);
one reason sharpened (12.6). **No wire form; no landed change.**

## 19. Amendment 8 — 2026-12-11: a stack set, one payload for every platform, and a device runs the first entry it can

**From the download review** (APPLICATION Amendment 9, Q21; the download draft's Amendment 2). A release ships one
version of one program to every platform its publisher builds for, and §3's stack names one environment. The publisher's
build is already shaped this way: one tag, one checksum file and one update manifest mapping each `{os}_{arch}` to a
file. *PACKAGE §11 deferred a bundling object "à la the OCI image index" until something multi-arch demanded it. A
program shipped to five platforms is that demand.*

### 19.1 The record `[MUST]`

```cddl
stack-set = {                     ; host/workload/stack-set: content, its hash is its name
  stacks: [+ hash],               ; each a host/workload/stack, in the publisher's order of preference
}
```

- **No platform key.** Each stack's environment already says what it runs on: `native`'s `target`, a container image's
  `arch` (§5), a VM spec's `arch` (VM §2). A key beside each entry would be a second home for that, and two homes can
  disagree (WORKLOAD §3.1). *The OCI index carries a platform beside each manifest because a manifest's platform sits
  in a blob behind it. Here the environment is one small record away, and selection reads it (19.4).*
- **Two entries may serve one platform.** For example, a `container-stack` and a `native-stack` for `x86_64-linux`. The
  order says which the publisher prefers.
- Its payload kind is `stack-set`. **The kind of what runs is the selected entry's** (§3), and every rule that reads a
  payload kind for a run reads that one.

### 19.2 Selection `[MUST]`

- **A host runs the first entry, in order, that a runner its `offered` lists admits** (§4's admission). A person may
  choose another admissible entry. Selection is the host's local act, and it reads nothing but the set, the entries and
  `offered`.
- A set no runner admits is refused at `admit`, naming the platforms its entries offer.
- **The run record names the entry run**, by the `{kind}_stack` key (§4). Which entry ran is a fact of the run and is
  never inferred from the device.

### 19.3 Closure `[MUST]` (extends 17.5)

- **To run it** a host needs the set and the **selected entry's** closure (17.5). Nothing from another entry is fetched.
- **To hold or offer it** a peer holds the set and the closures of the entries it offers, and says which entries those
  are. A peer that holds only the Linux entry offers the release for Linux only.

### 19.4 Efficiency

Selection fetches the set, each entry's stack and, for a container or VM entry, its environment's record. Each of these
is a few hundred bytes. **No bound bundle is fetched before an entry is selected.** Fetching only the selected entry
tells the source the device's platform. Any per-platform download tells it the same, and a host that prefers not to may
fetch every entry.

### 19.5 One program, three platforms, walked

The release `R` has payload `T = { stacks: [L, M, W] }`:

| entry | the stack | how the program finds its libraries |
|---|---|---|
| `L` | `{ native: "x86_64-linux", command: ["app/bin/prog"], mounts: { app: {in, at: "app", bound: P_l}, lib: {in, at: "lib", bound: Q_l} } }` | relative to itself (`$ORIGIN/../../lib`): a relative `at`, the portable road (17.1) |
| `M` | `{ native: "aarch64-darwin", … app: {at: "Prog.app", bound: P_m} }` | `@rpath` inside the app bundle, which the publisher signed; a rebind is the signer's (17.6) |
| `W` | `{ native: "x86_64-windows", command: ["app/prog.exe"], mounts: { app: {in, at: "app", under: true, bound: P_w}, dll: {in, at: "app", under: true, bound: Q_w} } }` | the application's folder: the program's DLLs merged beside it, clashes refused (17.4) |

A Linux device runs `L` and fetches `P_l` and `Q_l`. A Windows device runs `W`. Both adopt `R`, so they agree on what is
installed. A publisher that adds `L2 = { container: I, … }` ahead of `L` gets the container entry on a Linux device
offering a container runtime, and `L` on one that does not.

### 19.6 What changes in the body, and new checks

- §3 gains `host/workload/stack-set` and the payload kind `stack-set`. 17.5's closure reads 19.3's for a set.
- **A gap in 17.4, closed `[MUST]`:** its table rules one `at` with neither mount `under` and with both, not with one of
  each. **One `at`, one mount `under` and one not: refused** at `admit`, naming both. The mount that is not `under`
  replaces the directory the other would merge into, and nothing picks a winner (17.4's reason).
- **RN-30** one set `[L, W]` run on a Linux and a Windows host: each record names its own entry, and neither host
  fetched the other's bound bundles. **RN-31** a set `[C, N]` (a container entry, then a native one, for one platform)
  on a host offering both: `C` runs; on a host offering only `host/process`: `N` runs. **RN-32** a set whose entries no
  runner admits: refused at `admit`, naming the entries' platforms, no run record. **RN-33** one `at` with one `under`
  mount and one not: refused at `admit`, naming both.

**Realization.** 19.1 rests on §3, §5 and VM §2 (rung 2: hash references in content) · 19.2 on §4's admission and 15.2
(rung 4: what a runner offers, read from its entry) · 19.3 on 17.5. **One new type; one admission rule added to 17.4;
no operation; no wire form.**

## 20. Amendment 9 — 2026-12-13: what the first container build decided, ruled

**Source:** the first build of a runner, a rootless podman driver.

### 20.1 An OCI image under the `container` key is the hash of an entity naming its digest `[MUST]`

§4 types the run record's `runner` map `{ * tstr => hash }`, and 18.5 records the image *"by digest under the
`container` key"*. A manifest digest is not a hash of an entity, so the two sentences could not both be met.
- **The value is the hash of an entity of type `host/workload/oci-image`, with one member, `oci: "sha256:<hex>"`**,
  encoded canonically.
- Any peer computes the same hash from the same digest, so two records can be compared without fetching anything.
- The running peer holds the entity, so a reader is one fetch from the digest.
- **The type name is pinned here** because the hash is compared across peers. When the OCI bridge names an image as a
  file bundle, 12.6's last bullet moves it to `{ container: hash }` of that bundle.

### 20.2 A container step's `engine` `[MUST]`

PACKAGE §2 requires `environment.engine`, *the build tool and the digest of the files it ran from*. For a plain step in
a container:
- **`name`** is the program the step runs (its argv's first element);
- **`digest`** is 20.1's hash.

Its weakness is 18.3's, and it is the same weakness: a digest names layers, not the files read. A step whose toolchain
arrives on `in` mounts names that toolchain's bundle instead.

### 20.3 ⛔ A stack is closed: a runner refuses a member it does not implement `[MUST]`

**The defect, found by building.** A decoder that ignores unknown members dropped 14.2's `under`. The mount would then
have landed over the environment's directory, which 14.2 forbids. MUST-ignore suits a record that is *read*. It is wrong
for a description that is *executed*: ignoring part of what to run silently runs something else.

**The rule.** A runner that receives a stack carrying a member it does not implement **refuses the stack before
writing a run record**, `400 unsupported_mode`, naming the member. That covers this draft's own optional members (14.2
`under`, 16.1 `bound`) and any member a later draft adds. A record a runner *writes* (a run record, an `offered` entry)
is still read under MUST-ignore.

### 20.4 `processes` is a ceiling `[MUST]`

15.2's ceiling names gain **`processes`**, the most processes a run may hold. A run that reaches it ends with
`ended_by: "limit", limit: "processes"`, never `"undeclared"`. A runner that bounds it states it, and one that cannot
does not.

### 20.5 Two notes on 12.1, for builders (not normative)

- **Sealed directories.** 12.1 presents every directory `0555`. A host removing a run's scratch must unseal each
  directory first. Otherwise removal stops at the first sealed directory and leaks the rest.
- **A link's time.** Setting a link's own time needs the no-follow form of the time call (`utimensat` with
  `AT_SYMLINK_NOFOLLOW` on POSIX). A runner that does not set it records `presented: 0` with the reason. That is
  honest, and it is what 12.1 asks.

**And one fact taken as it stands:** rootless podman cannot bound a container's writable layer, so this runner states no
`scratch_bytes` ceiling. 15.2 and 15.3 already make that the right answer: a runner states only what it holds.

**Realization.**
- 20.1 rests on §4 and 12.6.
- 20.2 rests on PACKAGE §2 and 18.3.
- 20.3 rests on §3, 14.2, 16.1 and the core's MUST-ignore, which it scopes.
- 20.4 rests on 15.2 and 15.4.

**No landed change.**

## 21. Amendment 10 — 2026-12-13: a ceiling that refuses does not end a run

**From the first container build, measured on rootless podman with cgroups v2.** A container held to five processes
whose shell starts ten background jobs has five forks refused. It carries on and exits `0`. A shell whose foreground
fork is refused exits `2` at once. **In neither case did the ceiling end the run.** The kernel refused an acquisition,
and the payload decided what to do about it. 20.4's *"a run that reaches it ends with `limit: "processes"`"* described
an event that does not happen.

### 21.1 Two kinds of ceiling `[MUST]` (replaces 20.4's second sentence)

- **A ceiling that ends a run** stops the payload when it is reached: wall time, and memory where the runner kills on
  it. 15.4 applies as written.
- **A ceiling that refuses** denies one acquisition (a process, today) and leaves the run going. **Reaching it does not
  by itself end the run.**

For a ceiling that refuses:
- **A run that ends in failure after the runner observed the ceiling reached** ends `ended_by: "limit"` with that
  ceiling's name (`limit: "processes"`), keeps the payload's exit status, and gives a reason naming the ceiling and the
  count reached. This is the runner's best attribution, not a proof: the payload may have failed for another reason.
  It is the attribution a sender can act on, by asking for more.
- **A run that ends in success after reaching it** ends as the payload ended. Its log says what it reached. *Marking it
  limit-ended would refuse to mint for a build that succeeded.*
- **A runner that states the ceiling but cannot observe it being reached** records the end as the payload's. A runner
  that bounds it still states it (20.4's first and third sentences stand).

**Measured detail, for builders (not normative).** On cgroups v2 the refusal count (`pids.events`) can be read only
while the container lives, because its scope is removed at exit. A runner samples it during the run, and a refusal in
the last interval before exit can go unseen. That falls under *cannot observe*, for that interval.

**Realization.** Rests on 15.2, 15.4 and 20.4. No field is added: `limit`, `ended_by` and the reason exist (15.4).
**A check set drives `RUN-CEILING-REFUSES`** at a runner that bounds `processes`: a payload that exceeds the ceiling and
exits `0` ends `payload`, and one that exceeds it and exits non-zero ends `limit: "processes"`. *A real runner, because
the event is the operating system's.*

**No landed change.**

## 22. Amendment 11 — 2026-12-15: the stack is a request format

**From reading the first runner's build records against PACKAGE.** In its end-to-end check the request is one line of
prose, and the build is the stack's command, which the record carries under `container_stack`, outside the convergence
key. PACKAGE A6-1 makes a request format's statement say which parts of the stack are the runner. A plain step has no
request apart from its stack: **the command is its recipe.** This document introduces the stack, so it states the format
(PACKAGE §2.2: *"stated by the document that introduces it"*).

### 22.1 The `{kind}-stack` request format `[MUST]`

- **`format`** is the payload kind of the stack that ran (§3): `container-stack`, `virtual-machine-stack`,
  `native-stack`. For a stack set (§19) it is the selected entry's kind.
- **The request is the stack**, and **`request.hash` is the stack's hash**, the value of the run's `{kind}_stack` key
  (§4). The stack is an entity, as PACKAGE A5-2 requires of a format introduced here, so it has one byte form.
- **`target` is `""`.** The stack's environment says what it runs on (19.1), inside the request, so a second spelling
  of the platform would be a second home. **[MUST]** A `build.target` other than `""` under this format is refused
  (WORKLOAD 13.3).
- **The runner is the runner chain**, `{kind}_runner` (§4), and nothing else. The environment, the command, `env`,
  `workdir` and the mounts are the request. Two runs of one stack on two runners of one kind, on one input set, are
  predicted to name one output. That is §8's B2 and N2.
- **The image is in the request, by whatever name the environment uses.** Under 12.6's interim form that is the OCI
  digest, so two runs on one digest share a key, and `hermetic` stays `false` (18.4): one digest can present two trees
  (18.3), and a reader seeing two outputs under the key is told that an unnamed input may explain them. *Road 1 of 18.5
  (the image only as the runner) is a format whose statement says so. It is not this one.*
- **A bound mount's bundle** (16.1) is in the request, because the stack names it, and is also an input (17.3), listed
  in `build_inputs` (PACKAGE §3).

### 22.2 What it does not change

PACKAGE §2.5's key, §2.2 for foreign formats, and the download draft's A2-1 (a Nix request's run is keyed by the
derivation, not the stack). **One request, two formats:** the same command recorded once as a `container-stack` and once
inside a Nix derivation is two requests, and agreement between them is reported across keys (PACKAGE §2.4).

### 22.3 15.5's key sentence, read

15.5 lists what a host attests and says *"these are the only fields in the convergence key"*. The list includes the
limit and `given`, which 15.1 and 15.3 keep out of the key. **It reads: every field of the key is among these.** The
payload is in the key under this format and is the runner under a format whose statement says so.

### 22.4 New checks

- **RN-34** one `container-stack` with one input set on two container runners: two records under one key, the same
  `request.hash`, equal to each run's `container_stack`; `target` `""`.
- **RN-35** two stacks differing only in `command`, one input set: two `request.hash` values, two keys.
- **RN-36** `build.target: "x86_64-linux"` under `container-stack`: refused `invalid_params` before a run record.

**Realization.** 22.1 rests on §3, §4, 19.1, 18.4 and PACKAGE §2.2, A5-2, A6-1 (rung 4: a format's statement, no new
field) · 22.3 on 15.1, 15.3 and 15.5. **No wire form; no landed change.**

## 23. Amendment 12 — 2026-12-16: the live checks and the fold condition

**The live checks:** `RN-1` to `RN-36`, with `RN-22`, `RN-23` and `RN-24` as 17.10 restates them, and
`RUN-CEILING-REFUSES` (§21). **37 rows.** None has been withdrawn.

**The fold condition:** the runner draft folds **with** `host/workload`, as the runner section of
`specs/extra-extensions/EXTENSION-HOST-WORKLOAD.md` (WORKLOAD Amendment 11, 19.2–19.3): two kernels run every row
above, each red under its mutation, and publish their row-to-test tables. Measured 2026-12-16, by the row ids cited in
source (a lower bound): one kernel cites four (`RN-34`, `RN-35`, `RN-36`, `RUN-CEILING-REFUSES`), the other none.
**The tables come first,** since a kernel's runner tests that name no row id are invisible to that measurement.

**Realization.** Rests on §10 and every amendment's checks. No field, operation or code.

## 24. Amendment 13 — 2026-12-23: the stack, whole, in one place `[MUST]` (reads §3, 12.2, 12.6, 14.2, 15.1, 15.3, 16.1, 17.1, 20.1, 20.3)

**Why.** A stack's hash is a `plain` build step's request (22.1) and the name two hosts' records meet under. Its shape
was §3 as amended by eight later sections, and a second reader assembling it from them put 20.1's
`host/workload/oci-image` hash, which is the **run record's** `runner.container`, in the stack's environment. Both
hosts then hashed one stack two ways and nothing in either failed. **This section is the stack's one definition.**
§3's block and the amendments it lists are read through it, and none of them changes.

```cddl
workload-stack = {                            ; type host/workload/stack: content, its hash is its name
  environment: { virtual_machine: hash }      ; a VM spec, its own kernel (VM §2)
             / { container: hash }            ; an image held as a bundle (§5), once the OCI bridge names one
             / { container: { oci: tstr } }   ; "sha256:" and 64 lowercase hex, an OCI manifest digest (12.6)
             / { native: tstr },              ; an OS×arch target, PACKAGE §2's spelling (§3, 17.1)
  command:     [+ tstr],                      ; argv, executed directly (§3)
  ? env:       { + tstr => tstr },            ; never a secret (WORKLOAD §6)
  ? workdir:   tstr,
  mounts:      { * io-name => mount },
}

mount = {
  dir:      "in" / "out",
  at:       tstr,                             ; absolute in the environment; for native, relative or absolute (17.1)
  ? is:     "file",                           ; an out that is one file (12.2)
  ? under:  true,                             ; an in mount only (14.2)
  ? bound:  hash,                             ; an in mount only: its bundle, in the stack (16.1, 17.3)
}
```

- **[MUST]** **One byte form.** The stack is an entity in the floor format (`SPECIFICATION-FORMAT` §8.4.6), so two
  hosts holding entities in two formats name one stack one way. **An optional member that carries nothing is absent**:
  no empty `env`, no `is` other than `"file"`, no `under: false`. A `hash` is the core's hash value, never hex text.
- **Not in it, and never:** a time limit (15.1), the resources a run is given (15.3), a runner, an instance (12.5),
  20.1's `host/workload/oci-image` hash (the run record's `runner.container`, not the environment), or anything that
  says where to obtain the image. **Where a host obtains an environment it does not hold is a road**, never part of the
  name. A build file says it beside the stack (`APP-CONVENTION-BUILD-FILE` D3e).
- **Closed** (20.3): a runner refuses a member it does not implement, naming it, before a run record.
- **A later amendment changes this block**, and says so here, rather than adding a section that this one must be read
  through.

**Check.** **RN-37**: one stack written by two hosts from one description (container by digest, an `env`, four mounts,
one `is: "file"`) hashes to one value at both; the same description with no `env` is written with the member absent.
**Mutations:** 20.1's image hash in `environment.container` (the reading this section fixes); an empty `env` written.

**Realization.** Rests on §3 and the amendments named, and on the floor format. No new field or operation.
