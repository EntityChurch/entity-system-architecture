# PROPOSAL — runners: one interface for every runner, a stack is an environment plus a command, and a runner may be an app

**Status:** DRAFT 1 — 2026-12-08, **Amendment 1 2026-12-09** (§12: inputs presented one way by every runner, a mount says where it appears, `isolation` derived per property beside an observed `sandbox`, `instance` on every run, an interim OCI environment). **Amendment 2 2026-12-10** (§13: the web engine is a runner; the two contracts are two seams; §6's web binding is the shipped hand, provisionally; a withdrawal is bounded). **Amendment 3 2026-12-10** (§14: a property is isolated where a level that holds bounds it; a mount may be presented under a directory its environment fills, by declaration, never by its contents). A host may build against it; field and message names are settled by the first two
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
by name. A run that fetched (a *prepare* step with reach) records `hermetic: false` and what it reached; a later run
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
  step, PACKAGE §2.5) is unaffected.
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
Amendment 2: a third lifecycle, `attended`). This section rules the runner half.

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
  §10.3).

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
