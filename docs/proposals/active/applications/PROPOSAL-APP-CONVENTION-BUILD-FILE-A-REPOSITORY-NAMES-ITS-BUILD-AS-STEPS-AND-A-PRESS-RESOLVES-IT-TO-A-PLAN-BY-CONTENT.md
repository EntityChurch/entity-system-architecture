# PROPOSAL — `APP-CONVENTION-BUILD-FILE`: a repository names its build as steps, a press resolves it to a plan by content, and a pin names what it was made from

**Status:** **DRAFT 3, D3e and D4c the same day (from the second host's reading): the plan's bytes are stated (the stack inline, the source an input, `deliver` the target alone, one home for the epoch); an image the build makes is a step's output, never a digest the file writes, and one it does not make is pinned and pulled; the epoch's default is 1980-01-02, not `0`, which no ZIP can hold.** **DRAFT 3, corrected the same day (D3c, D3d, D5a, from the first host's review): a pin is a `version` and a `tree`, never a git commit, which is a road to the files at most (the system has its own repositories); a `plain` step takes no `target`; a `plain` step is in the plan as its lowered stack, so its hash is the request; `source_date_epoch` is what the file writes, else `0`, never a history's time.** **DRAFT 3 — 2026-12-23, the same day (the part headed DRAFT 3, D0–D14): DRAFT 2 consolidated after a question-by-question review against the field (`REVIEW-2026-12-23-THE-BUILD-LAYER-READ-AGAINST-THE-FIELD-QUESTION-BY-QUESTION-AND-WHAT-THE-BUILD-FILE-GETS-RIGHT-WRONG-AND-OMITS`): a build is one target; a step may declare a matrix; signing is a step of its own over an unsigned output; the plan's hash and the reuse key are stated; steps are coarse. Section numbers kept from DRAFT 2.** **DRAFT 2 — 2026-12-23 (D0–D12): one plan over substrates. A step names its build system (`plain` · `nix` · `guix` · any later, joined by a statement), lowers to a fetching job and a sealed building job, and is recorded under its own request format, so builders who were handed one request can be counted when they agree; the author declares deliverables; reproducibility is four layers, measured by a second party. DRAFT 1's §0–§8 and Am. 8 are read through it; Am. 1–7 stand.** DRAFT 1 — 2026-12-16. **Amendment 8 — 2026-12-23 (§17): beside `paths`, every pin names the tree of those paths; the plan holds what the file pins and names what a step makes by that step, so it is computed with no step run, and which version each host resolved is the plan run's; a failure stops only the steps that depend on it; `build` may name the steps it builds, and the plan is of those steps and what they read; which outputs are a release's downloads is not the build file's, and no reader infers it from the steps.** **Amendment 7 — 2026-12-19 (§16): `build`'s resource is its record's own path, so a grant over one `{H}` admits only that repository's builds; the record carries no field naming its `{H}`.** **Amendment 6 — 2026-12-18 (§15): a build is keyed by `{H}`, the hash of the versioned prefix it builds (EXTENSION-REVISION §3.1), never by `repo_id`, which is unique only within its publisher; `build` names its repository by absolute path, so a host builds any repository it holds by one operation; no `publisher` field.** **Correction — 2026-12-18 (§14): keeping a caller's capability is no core question (B-593 withdrawn); the permission system is the peer's and time is the token's; a build on every new head composes subscription, continuation and inbox, and is a guide's to show.** **Amendment 5 — 2026-12-18 (§13): a build lives under its repository: every record, step instance, log, output and the reuse index is keyed by `repo_id`, inputs are admitted at the repository version or the earlier run's output (WORKLOAD 23), and *read R* / *build R* are two bundles of grants over R's paths, which `EXTENSION-ROLE` issues per repository; a standing build trigger is the one hole (B-593).** **Amendment 4 — 2026-12-18 (§12): the door reads the held bundle the supervisor binds, not only the version; the held-prefix read is the build caller's, and what it hands over is B-578's; a step's output is never readable through the record naming its run; a restart adds no authority question.** **Amendment 3 — 2026-12-17 (§11): the operation is `build`; each step is dispatched armed with the caller's kept capability, so `apply` reads the caller's own entries; what presenting a capability to `build` hands over, and what it never does.** **Amendment 2 — 2026-12-17 (§10): every step runs on the caller's own capability, kept by the host and re-checked at each step; no token is delegated.** **Amendment 1 — 2026-12-17 (§9): the host walks a press, `press` is the one operation that asks it to, and each step is applied under a capability the caller delegates.** **A prototype specification: build against it.** It records the format the first
host built, and rules the five gaps that host found building its own release through it. Backlog B-579.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever writes a repository's build file; whoever presses one (reads it, runs its steps, records what it
used); whoever reads the records a press leaves.
**Tier:** applications, an L5 convention. **One file in a repository, the records a press writes (§6, §9.3), and one operation, `press` (§9.2,
Amendment 1: DRAFT 1 said none).**

**Proposes:** a new `specs/applications/APP-CONVENTION-BUILD-FILE.md`.

**Rests on:** `PROPOSAL-SYSTEM-WORKLOAD-WHAT-A-PEER-HOSTS-A-DESCRIPTION-BY-HASH-AN-INSTANCE-UNDER-A-SUPERVISOR-AND-DEPLOYING-IS-REPLACING-IT`
(*WORKLOAD*) §3.3, §3.6, §4.6, §16.2, §17.1, §18.1, §20, §21 ·
`PROPOSAL-SYSTEM-RUNNER-ONE-INTERFACE-FOR-EVERY-RUNNER-A-STACK-IS-AN-ENVIRONMENT-PLUS-A-COMMAND-AND-A-RUNNER-MAY-BE-AN-APP`
(*RUNNER*) §12, 12.4, 12.6, 20.3 · `PROPOSAL-EXTENSION-PACKAGE` (*PACKAGE*) §2.2, §2.3, §2.5, §3, §3.2, §11, A3-3, A5-2,
A6 · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` (*FILE-BUNDLE*) §2.2, §2.3 · `PROPOSAL-APP-CONVENTION-REPOS` (*REPOS*) §2,
§13b · `EXTENSION-SUBSTITUTE` §1, §4.
**Terms:** build file — the file in a repository that names its build as steps (§1)
**Terms:** step — one stack, run as one WORKLOAD job, with its inputs and whether it is given the network (§2)
**Terms:** press — one run of a build file: read it, resolve every name to content, run or reuse each step in order (§2, §6)
**Terms:** pin — what names an input's content in a build file: a bundle name, a version, or a label resolved to one (§3)
**Terms:** substrate — a build system a step runs on, joined by a statement of its request format and how a step lowers to jobs (D5)
**Terms:** deliverable — an output the build file's author names as what the build makes for people (D9)
**Terms:** statement — a step's record, in the build file, of the content its outputs were made from and the content they are (§4)
**Configuration space:**
- **Added (DRAFT 2):** the author chooses each step's substrate and its deliverables. A host chooses which substrates it
  implements, and refuses a file naming another (D3, D5).
- **Added:** the build file's author chooses the steps, which are given the network, each input's pin, and each
  statement. A host that presses chooses whether to obtain a stated output from its holders before running the step (§4).
- **Unchanged:** reach is admitted by the grant writer's `allowances.reach` (WORKLOAD §20).

**Intake:** the first host's build of its own release through a two-step build file, and the five gaps it met doing
that; and an existing builder's model of a *spec*, a *pin* and a *plan* (`build-plan/3`, and its statement of
`entity-build-plan` under PACKAGE A3-3), which this draft is read against.

---

## DRAFT 3 — 2026-12-23: one build per target, over substrates

**This part is the design.** DRAFT 3 is DRAFT 2 read against the field question by question (`REVIEW-2026-12-23-THE-BUILD-LAYER-READ-AGAINST-THE-FIELD-QUESTION-BY-QUESTION-AND-WHAT-THE-BUILD-FILE-GETS-RIGHT-WRONG-AND-OMITS`), with its
section numbers kept. **DRAFT 1's §0–§8 and Am. 8 (§17) are read through it**, and every rule of theirs it does not
replace stands (D10 lists each). **Am. 1–7 (§9–§16) stand as written**: the `build` operation, the authority it runs
under, and where its records live are unchanged.

**Why DRAFT 2.** DRAFT 1 wrote down one host's two-step container build and was amended eight times in a week as each
gap was met: pins, statements, images, the plan, the plan's path, several builds in one repository. It had one kind of
step, a container job, so a Nix or Guix build could enter only as a command inside a container, recorded under the
container's request and never under its own. It named no request format, so no agreement between two builders could
be counted for its builds. Every part it lacked was already in the corpus, in five drafts that were never joined, and
in a measured prototype of the layer above several build systems. DRAFT 2 joins them.

### D0 The design, read against the field

**A person writes a build file. A press resolves it to one plan. Each step of the plan names a substrate (a build
system), which turns the step into a request in its own format and into jobs a runner runs. Every run is recorded, one
record per output, keyed by the request, so builders who were handed one request can be counted when they agree.**

| this design | the field |
|---|---|
| several front ends resolve to one plan, and the plan is what runs (D1, D3, D4) | BuildKit: *"LLB is to Dockerfile what LLVM IR is to C"*; the Dockerfile, Earthly, Nix and custom `#syntax` front ends compile to LLB |
| a step names a substrate with a request format of its own (D5) | a Nix or Guix derivation; a Bazel remote-execution action, cached by the digest of the encoded `Action` (its `command_digest`, `input_root_digest` and `platform` among its fields) |
| fetching and building are two jobs, the build job with no network and every input named (D5, D7) | Nix's fixed-output derivations before a sandboxed build; Bazel's repository rules before actions |
| each step's run records its inputs, outputs, command and environment by content (D4) | an in-toto link: `materials`, `products`, `command`, `environment` |
| a pin is a version and the files' hash, checked together; a foreign commit is a road, never a pin (D3c) | a Nix `flake.lock` entry: `rev`, `narHash`; SLSA `resolvedDependencies` |
| the build environment carries a fixed time and path (D7) | reproducible-builds.org's `SOURCE_DATE_EPOCH`; BuildKit's `rewrite-timestamp` |
| a second party's run under one request is counted as a witness (D7) | in-toto's per-step `threshold`; `guix challenge` comparing several servers' outputs for one item; Debian's rebuilders |
| **a build is one target, with one plan per output** (D4a) | a Nix derivation per output; a Bazel target; a CI job per platform; SLSA provenance per subject |
| a build of one target builds it and what it needs; a failure stops only its dependents (17.3, 17.4) | Bazel targets and `--keep_going`; make `-k`; `nix build .#name` |
| a step may declare a matrix, expanded before the plan (D3b) | Bazel platforms; Nix per `system`; BuildKit `--platform` with `TARGETPLATFORM`; a CI matrix |
| reuse is keyed by the request and the inputs' content, so identical upstream bytes rebuild nothing below (D4b) | Bazel's action cache; Nix's content-addressed derivations (*"prevent rebuilds when changes to the derivation do not result in changes to the derivation's output"*) |
| an output is built unsigned, and signing is a step of its own with a secret (D7a) | build secrets that persist in no image (BuildKit); signed packages checked by applying the signature to a rebuild (F-Droid, Debian) |
| the author names the deliverables; a signed index says what a release ships (D9) | a release's assets uploaded by name; a Debian `.changes` file |

**And from a prototype of this layer built earlier in this project**, measured from 12-05 to 12-09: a plan whose steps each name a substrate (`nix`, `guix`, `plain`); a Nix step
run as a fetching *prepare* job and a sealed *realize* job; outputs crossing between stores by content; a step's
closure as another step's input; a load check; a delivery file; every run recorded with its regime, failed ones too.
It reports one request giving the same bytes in a container, a browser tab and a QEMU guest, and a plain → Guix → Nix
chain giving one closure from two runs. **Its plan format, `build-plan/3`, and its run record, revised through
`build-plan-run/8`, are the field set this draft's plan starts from (D4).** What it left to the system, naming, signing, storing and authority, is this
convention's Am. 1–7 and PACKAGE.

### D1 The layers, and the home of each `[MUST]`

| layer | what it is | home |
|---|---|---|
| **front end** | what a person writes and commits: `.entity/build.toml` first | D3 |
| **plan** | the build resolved: every step, its substrate, every input by content; one entity, computed with no step run | D4 (PACKAGE A3-3; register `SC-10`) |
| **substrate** | how a step becomes a request and jobs: `plain`, `nix`, `guix`, and any later | D5 states the contract. Each substrate's statement lives in its own document: `plain` is the runner draft §22 (`container-stack`); `nix` is `EXTENSION-BRIDGE-NIX` A3-2 (`nix-derivation`); `guix` is owed (`guix-derivation`) |
| **runner** | where a job runs: a container, a VM, a browser tab, the host | the runner draft (`PROPOSAL-SYSTEM-RUNNER-…`) |
| **job** | one execution and its run record | WORKLOAD |
| **record** | one per output, the key, the witnesses, every run kept, runs found by input | PACKAGE §2, §2.4, §2.5, A4, A6 |
| **release** | which outputs a publisher ships, signed | PACKAGE §5, A8 |

**A step is coarse**: the size of a CI job or a Dockerfile stage. Finer caching inside it (a compiler's incremental
cache, a Bazel or Nix action graph) is its substrate's, and a substrate that is fine-grained brings its own graph.

**[MUST]** No layer restates another's fact. A step's request is the substrate's; where it ran is the runner's; whether
two outputs agree is PACKAGE's, read from records.

### D2 What it promises, and what it requires

- **Every build is recorded by content, always**: this source, these inputs, this request, on this runner, gave this
  output, whether or not a second build would give the same bytes. That is provenance, and it requires naming by
  content and an honest record. **It requires no particular build system, and no deterministic output.**
- **Reproducibility is pursued per step and measured, never asserted.** Where a step gives the same bytes from the same
  request, anyone can re-run it and become a witness, and trust stops resting on one builder (D7). Where it does not,
  the output has one witness, and the record says so (PACKAGE A4).
- **Any build system may be a substrate**, and a build may mix them, each step on its own, joined by content (D6).
- **The build layer never chooses versions.** Which version of each dependency a build uses, and that two of them do
  not conflict, is decided by a substrate's package set or a lockfile (nixpkgs, a Guix channel, `Cargo.lock`), and
  that is an input, pinned like any other (§3). What the layer adds is content: every version is held once by its
  name, so two versions sit side by side without conflict, identical bytes are stored once, and whether a product
  loads in its closure across stores is a check (D6).

### D3 The build file `[MUST]` (replaces §1–§2's grammar; §2's rules on names, cycles, order and reuse stand)

`.entity/build.toml`, at the repository's root. A step names its substrate; **`plain` is the default**, and a `plain`
step is written exactly as DRAFT 1 wrote every step, so a file written to DRAFT 1 reads unchanged. **A `plain` step is
a command in an environment**: a container, a virtual machine or the host itself, whichever environment kind its stack
names (the runner draft §3). The container is the first one built, not the definition.

```toml
[steps.toolchain]                     # a Nix step
substrate = "nix"
recipe    = { path = "nix/toolchain.nix", attr = "rustWindows" }   # in the version being built
[steps.toolchain.inputs.pkgs]                                       # the package set: from outside, by tree (D3c)
tree       = "00…"
from       = ["https://…/nixpkgs-<rev>.tar.gz"]                   # a road, checked against the tree

[steps.windows]                       # a plain step: a container job, DRAFT 1's form
command = ["sh", "/in/src/build-windows.sh"]
[steps.windows.environment.container]
oci = "sha256:…"
[steps.windows.inputs.tool]
step = "toolchain"                    # another step's output, whatever its substrate (D6)
[steps.windows.mounts.src]
dir = "in"
at  = "/in/src"
[steps.windows.mounts.tool]
dir = "in"
at  = "/opt/tool"
[steps.windows.mounts.out]
dir = "out"
at  = "/out"

[deliver.windows-setup]               # what the author says this build makes for people (D9)
step = "windows"
file = "entity-browser_0.12.0_windows_x64_setup.exe"
```

- **`substrate`** names one whose statement the host implements (D5). One the host does not implement is refused when
  the file is read, naming it, never run as `plain` (RUNNER 20.3's closed set, one level up).
- **A substrate's own members** are its statement's: for `nix` and `guix`, `recipe` (a path in the version, and the
  attribute or package it builds) and a package-set input (`pkgs` for `nix`, `channels` for `guix`), pinned as §3 pins
  any input. For `plain`, the stack members DRAFT 1 named.
- **An input** is `repository` with its pins (§3, 17.1), `step` with an optional `output`, or **`closure`**: another
  step's output with everything it references, cut at the names in `without` (D6).
- **An input pinned by `tree` may carry `from`**: locations the press may fetch it from when no holder serves it (a
  package set's published archive), each fetch checked against the tree on arrival and refused when it differs
  (`EXTENSION-BRIDGE-NIX` §3.1a's verify-on-arrival). `from` is a road, never a name: it is not in the plan.
- **`target`** is a member only of a substrate whose statement spells it, never of a `plain` step (D3d). A substrate
  whose request already names its platform (a Nix derivation's `system`) takes it from there, and a `target` that
  disagrees is refused naming both.
- **`[deliver.<name>]`** names an output the author offers people: a step, and a file in its output when the output is
  a directory. Names are `[a-z0-9]+(-[a-z0-9]+)*`. **Nothing reads a deliverable from the shape of the steps** (D9).
- §4's statements, §5's image from a step, 17.3's failure rule and 17.4's named steps apply to every substrate.

### D3a The build may be written in several files `[MUST]` (replaces 17.4's *one file, not one file per target*)

**A repository's steps are read from `.entity/build.toml` and every file it includes**, so each product, platform or
team keeps its steps beside its own code. Which files a step is written in and which build it belongs to are separate:
a build is a target (D4a).

```toml
# .entity/build.toml
include = ["apps/desktop/build.toml", "apps/windows/build.toml", "tools/toolchain.build.toml"]
```

- **`include`** lists paths in the version being built, at the repository's root or anywhere below it. An included
  file may include others. A path that is absent, outside the version, or included twice, or a cycle, is refused when
  the build is read, naming the path.
- **A step is addressed by a label**, `<file>:<name>`, where `<file>` is the including path with its `.toml` removed
  (`apps/desktop/build:app`), and the root file's steps by their bare name. A `step` input, `steps` on `build` (17.4) and
  `[deliver]` take a bare name for a step of the same file and a label for any other. A deliverable's name is unique
  across the build.
- **Every path inside a file is from the repository's root**, never from the file's own directory: one meaning for a
  mount, a `paths` entry or a `recipe`, whichever file it is written in.
- **Each target is its own plan** (D4a), whichever files its steps are written in, each step under its label. The
  files are the plans' source; nothing in a plan says which file a step came from beyond its label. Pins are per input,
  so two files may pin one repository at two versions for two steps.
- **A repository with no `.entity/build.toml` has no build** under this convention (§1); the root file is the one
  entry, and may hold nothing but `include`.

### D3b A step may declare a matrix `[MUST]` (review Q10)

**One recipe built for several platforms or variants is one step with a matrix**, not copied chains.

```toml
[steps.app]
matrix  = { platform = ["linux", "windows"] }
command = ["sh", "/in/src/tools/build.sh"]       # reads MATRIX_PLATFORM
# environment, mounts and inputs as any plain step

[deliver.desktop-linux]
step = "app.linux"
file = "entity-browser.AppImage"
[deliver.desktop-windows]
step = "app.windows"
file = "entity-browser-setup.exe"
```

- **`matrix`** maps each axis name (`[a-z0-9]+(-[a-z0-9]+)*`) to a list of values. **The front end expands the step
  into one step per combination before the plan is computed**, labelled `<name>.<value>`, the values in axis-name
  order (`app.windows`, `app.windows.release`). **The plan holds only expanded steps**, so the plan's schema does not
  change (D13).
- **Each expansion carries its combination in its stack's environment**, `MATRIX_<AXIS>` with the axis name
  upper-cased and `-` as `_`. It is part of the request, so each expansion is its own request, its own records and its
  own key.
- **An expansion may be refined** by a table under its label (`[steps."app.windows"]`) whose members replace the
  step's own for that expansion only: another environment, another command, more inputs (`target` only where D3d allows it). A refinement of a label the matrix
  does not produce is refused naming it.
- **A `step` input naming a matrix step** binds the expansion with the same values on the axes both steps declare. A
  step without those axes names an expansion by its label. Any other reference to a matrix step is refused when read.
- **A deliverable or a `steps` ask names an expansion by its label**, never the unexpanded step.

### D3c A pin is a version and a tree; a foreign history's name is a road, never a pin `[MUST]` (replaces §3's `commit` and 17.1's second bullet; BA-23m-1)

**The system's repositories already name every version by content**: a version is a revision entry, named by its hash
(REPOS §2.2), and its files are a tree, named by its bundle name. A build inside the system needs no other history's
name to say what it was made from. §3 and 17.1 borrowed `commit` from Nix's `rev` and SLSA's `gitCommit`, which name
the files by git's history because those systems have no history of their own. Here a git commit names nothing a peer
holds: REPOS §3.3 writes no record for an imported commit, and resolving one is `EXTENSION-BRIDGE-GIT`'s work, a
bridge reached across, never stood on.

- **A pin's members are `tree` and `version`**, with `paths` (17.1). **`tree` says what the files are**, and any holder
  serves it. **`version` says which of a repository's versions they came from**, and only a holder of that history
  resolves it. Given both, the press resolves the version to the tree (of `paths` when given) and refuses a
  disagreement naming both. A pin normally carries both: a dev build and a release build pin two versions, of two
  histories, and one `tree`, so their steps' records meet under one key (PACKAGE §2.5 ignores `version`; D4b).
- **[MUST]** **`commit` is not a member.** A file that writes one is refused when read, naming it, as any unknown
  member is. *REPOS' `app/repos/commit` is a record about a version (its author and message), never a name for one.*
- **An input from outside the system is pinned by `tree` alone**, and how a press reaches it is a road: `from` (D3),
  checked against the tree on arrival. **A foreign history's name, a git commit or a Mercurial changeset, may be a
  road**: an archive URL that names it, or a fetch through a bridge that implements it (`EXTENSION-BRIDGE-GIT`). It is
  never in the plan, and it never decides what the step is handed; the tree does. *This is how the layer stays
  extensible to any outside source, as a substrate is to any build system (D5): a road is added by what can fetch it,
  and the pin does not change.*
- **What a version was made from outside the system** (the git commit an import came from) is that bridge's statement
  about the version, read beside the plan run, and SLSA's `gitCommit` is filled from it when it exists (D14).

### D3d `target` is not a `plain` step's member `[MUST]` (corrects D3's `target` bullet; BA-23l-2)

**Under `{kind}-stack` the request is the stack, and the stack's environment and command already say what is built**
(RUNNER 22.1: *"`target` is `""`"*, any other refused). A Windows build cross-compiled in a Linux container is a
Linux stack whose command makes a Windows file; a `target` beside it would be a second spelling of what the command
decides.

- **[MUST]** A `plain` step, or a refinement of one (D3b), that writes `target` is refused when read, naming it. Its
  records carry `target = ""`.
- **`target` is a member only of a substrate whose statement spells it** (D5 item 1). For `nix` it is the
  derivation's `system`, taken from the request, so the build file does not write it there either.
- **What a deliverable is for, for a person, is its name** (`desktop-windows`, D9). A machine-readable platform for a
  download is a release index's field when a reader of the index asks for one (PACKAGE A8), never the build file's.

### D3e An image the build makes is a step; an image it does not make is pinned by digest and pulled `[MUST]` (corrected the same day; replaces D3e's first form)

**D3e's first form was wrong.** It kept `containerfile` as a road outside the build and refused any host whose rebuild
gave another digest. For an image someone else built, a digest is the right name. **For an image built from a recipe
the build reads, the digest is a fact of one run**: nothing recorded how the image was made, so the record of a
download stopped at its toolchain, and because a recipe rarely rebuilds to one digest, every host but the first was
refused. That turned non-reproducibility into a blocker, which D2 says it never is.

- **[MUST]** **An environment built from a recipe in a repository the build reads is a step's output** (§5), and the
  steps that run on it name it `{ container: { step, output } }`. The file never writes its digest. **A file that gives
  an `[image]` a `containerfile` is refused when read, naming §5.**
- **The image step** is a `plain` step like any other. Its inputs are the recipe and its context, by tree (`paths`). A
  base image the recipe starts from is foreign, so the recipe names it by digest. The step has reach when the recipe
  fetches, and then it is a fetch and records `hermetic: false` (D5). Its output is an OCI image layout (§5 item 1).
  It is reused while its inputs and stack are unchanged, so the image is rebuilt only when the recipe or its context
  moves. A second host that rebuilds it to another digest has **a second record, never a refusal**, and the steps above
  it run on the image that host built, under that request (17.2).
- **What the image step runs in** is a foreign builder, by digest: an image holding the builder (`buildah`, rootless),
  pulled as any foreign image is. The builder is the one tool the build did not make, so it is named by content.
  A `native` environment (RUNNER §3) may run it too. Its builder is then the host's own and unnamed, and the record says
  so (`hermetic: false`).
- **Loading the layout** (§5 items 2–3): the consumer checks every blob against its digest and loads the layout without
  recompressing a layer, so it runs exactly the manifest the layout names. A runner that cannot load it without the
  digest moving refuses the step, naming both. *Measured: an uncompressed layout keeps its manifest digest through a
  load into a fresh store; a plain `save` recompresses and moves it.*
- **Between peers the layout travels by its bundle name**, as every output does (FILE-BUNDLE §2.3). No host path is a
  road in a file every host reads.
- **[MUST]** **The reference names no digest**: `{ step, output }` only. §5's `oci` member beside `step` is removed. The
  image step's layout holds **one manifest**, and §5 item 2's no-`oci` path is the only one.
- **[MUST]** **An image is identified by its manifest digest, never by its layout's bundle name.** A layout's name covers
  `index.json` whole (a tool's JSON, its annotations, its key order) and every file under `blobs/`, so two hosts that
  build one manifest can hold two layouts. Where an image is compared (D7b) or stated (§4), it is named by the hash of
  its `host/workload/oci-image` entity (RUNNER 20.1), which any peer computes from the digest. The layout's bundle name
  stays its name in transit. An image step **SHOULD** write `index.json` with one manifest and no annotations, and
  under `blobs/` only what that manifest reaches, so that the two names move together.
- **[MUST]** **An image the build does not make** (a registry's, a vendor's) is named by digest in the stack (RUNNER
  12.6), and its one road is `[image] pull`, pulled as `<pull>@<digest>` and checked by the runtime. A pulled image
  whose digest differs refuses the step, naming both.

```toml
[steps.image]                                         # the build environment, built
command = ["sh", "/in/ctx/tools/build-image.sh"]       # builds Dockerfile into an uncompressed OCI layout at /out
network = true                                        # the recipe fetches
[steps.image.environment.container]
oci = "sha256:…"                                      # the builder: foreign, by digest
[steps.image.image]
pull = "quay.io/buildah/stable"
[steps.image.inputs.ctx]
paths = ["Dockerfile", "rust-toolchain.toml", "tools/build-image.sh"]
[steps.image.mounts.ctx]
dir = "in"
at  = "/in/ctx"
[steps.image.mounts.out]
dir = "out"
at  = "/out"

[steps.app.environment.container]                     # every step that runs on it
step   = "image"
output = "out"
```

### D4 The plan, and the plan run `[MUST]` (replaces §6; 17.2 and 17.4 stand)

**The plan is the one record of what a build is**, an entity of `format: entity-build-plan` (PACKAGE A3-3), bound at
`app/builds/{H}/plans/{plan_hex}` (15.1). A press computes it from the file and the pinned inputs, with no step run
(17.2). A person never writes one. Pressing a plan builds exactly what it names, on any host that implements its
substrates.

- **Per step, by name** (the bytes are D4c's, which replaces this list): its substrate; the substrate's entry, every member by content (for `plain`, the lowered stack by hash
  (D5a) with a step-built environment as `{step, output}`; for `nix` and `guix`, the recipe's tree and path, the package set's
  tree, the source's tree, the runner environment by digest); each input as `{tree}` with the labels the file wrote,
  `{step, output}`, or `{closure: step, without}`; reach; the statement, when there is one; `target`, when its substrate has one (D3d);
  `source_date_epoch` (D5a).
- **The deliverables**, by name: `{step, file?}`.
- **No run settings** (A3-3): not the runner chain, the regime, the build directory, the time, or which host.
- **Field spellings start from `build-plan/3`**, the prototype's measured plan, renamed only where the corpus already
  has a name (`substrate`, `request`, `bundle`).

**The plan run** is the record of one press, at `app/builds/{H}/plan-runs/{run_hex}` (*`runs/` is WORKLOAD 23.4's, where each job's run is kept; corrected the same day*), written for every press that starts,
failed or not (PACKAGE A4-1): the plan · the steps asked (17.4) · the settings (the regime, the build directory, each
job's runner chain, RUNNER §4) · per step its state (`ran` · `reused` · `obtained` · `failed` · `not-run`, 17.3), and for a stated step that ran, `matches` or `differs` with both names (D7b; `reproduce` is among the settings), **its
request as `{format, hash}`**, known once the substrate has lowered it (D5), the WORKLOAD run of each of its jobs, and
each output by bundle name · the version each pin resolved from (17.2) · each deliverable by bundle name, sha256 and
size · where a failed press stopped. Field spellings start from `build-plan-run/8`.

- **[MUST]** Each output of each step that ran yields a `build-provenance` record (PACKAGE §2), with `request` the
  step's request, `source_ref` and `build_inputs` its inputs by bundle name, and the runner's facts in `environment`.
  **This is what lets an agreement be counted** (D7): a record keyed by the substrate's request meets every other
  builder's record of that request, including a builder that never read a build file.

### D4a A build is one target: one plan per output `[MUST]` (replaces 17.4's *the plan of what is built* for several steps, D3a's *one plan*, and D8's *a repository's build*)

**The unit of a build is a target**: a deliverable, or a step asked by name. **Each target is its own build, with its
own plan (the target's step and every step it reads) and its own plan run.** This is how the field does it: a Nix
derivation per output, a Bazel target, a CI job per platform, SLSA provenance per artifact.

- **One `build` call may ask for several targets** (17.4's `steps`, or every deliverable). It yields one plan and one
  plan run per target. A step two targets read is run once and stands for both (§2's reuse); a failed one fails the
  targets that read it and no other (17.3 falls out of this).
- **A target's plan hash moves only when something it reads moves.** A change to the Windows chain leaves the Linux
  target's plan, its hash and its records untouched. Two hosts agree target by target (`BF-10`).
- **Asked for no steps, `build` builds every deliverable.** A build that declares no deliverable must be asked for its
  steps by name: the targets are never inferred from the shape of the steps (D9's rule, for building as for releasing).
- **The build record** (9.3, 11.1) of one call names each target and its plan run. Nothing else in Am. 1–7 changes.

### D4b The plan's hash, and the reuse key `[MUST]` (review Q4, Q5; register `SC-9`, `SC-36`)

- **The plan's hash is derive-to-meet** (`SPECIFICATION-FORMAT` §8.4.6): the floor-format hash of the plan entity's
  canonical bytes, whatever format a host holds its own entities in. Two hosts that read one file at one set of pins
  compute one hash, or they never meet and nothing fails loudly (register `SC-36`).
- **A step is reused when its request and its inputs' bundle names equal a run's that succeeded** (§2; PACKAGE A6-2).
  Its inputs are named by content, so **downstream steps are keyed on upstream outputs' bytes**: an upstream change
  that produces identical bytes rebuilds nothing below it (early cutoff), and one that produces new bytes rebuilds
  exactly what reads them (register `SC-9`). This key covers the full declared closure, as PACKAGE §8 requires,
  because every input of the closure is in it by content.

### D4c The plan's bytes `[MUST]` (replaces D4's per-step list; answers the second host's readings)

**Two hosts that read one file at one set of pins compute one plan hash only if they write one set of bytes** (D4b).
D4 listed what a plan holds in prose, so a host's hash was its own reading. This is the plan, whole.

```cddl
build-plan = {                                    ; type app/builds/plan; request format entity-build-plan (PACKAGE A3-3)
  format_version: 1,                              ; D13: the version is in the bytes
  steps:          { + label => plan-step },       ; the target's step and every step it reads, matrices expanded (D3b)
  ? deliver:      { name => deliverable },        ; exactly one entry, when the target is a deliverable (D4a)
}
label       = tstr                                ; D3a's label: bare for a root-file step, <file>:<name> otherwise
name        = tstr                                ; [a-z0-9]+(-[a-z0-9]+)*
deliverable = { step: label, ? file: tstr }

plan-step = {
  substrate: tstr,                                ; "plain", or another a statement names (D5)
  ? plain:   { stack: plan-stack },               ; exactly when substrate is "plain"; another substrate's entry is under its own name
  inputs:    { * io-name => plan-input },         ; each in mount the stack does not bind, by mount name
  ? reach:   { connect: "any" },                  ; WORKLOAD allowances.reach's form; absent: none
  ? stated:  { stack: hash, inputs: { * io-name => hash }, outputs: { * io-name => hash } },   ; §4
}

plan-input = { tree: hash, ? repository: tstr, ? version: hash, ? paths: [+ tstr] }   ; a pin, the labels as written
           / { step: label, output: io-name }                                          ; another step's output
           / { closure: label, ? without: [+ tstr] }                                   ; D6
```

**`plan-stack` is RUNNER §24's `workload-stack`, lowered (D5a), with one more environment choice**,
`{ container: { step: label, output: io-name } }`: a step-built image (§5, 17.2). *No `oci` beside it (D3e): a digest
there would select by a fact of one run and refuse a host whose image step rebuilt differently.*

- **The stack is inline, not by hash.** A plan is what a host presses with nothing else (D4), so it carries its steps'
  stacks. Where every environment is named by digest, **the hash of the plan's stack as a `host/workload/stack` entity
  is the step's `request.hash`** (D5a), and a reader computes it from the plan alone. A step-built environment makes the
  request known only once that step has run, and the plan run records it (17.2).
- **The version being built is an input**, `{ tree }` with no labels, on the stack's one `in` mount that no input names.
  A stack has at most one such mount. A plan that left the source out would name one plan for every version of the
  repository, and pressing it elsewhere would build whatever source that host held.
- **`deliver` names the target and nothing else.** Another deliverable whose step happens to be in the plan is not in
  it, so declaring a deliverable never moves another target's hash (D4a). Asked for a step by name, the plan has no
  `deliver`, and its target is the one step in it that no other step reads.
- **One home for the epoch**: the lowered stack's `env` (D5a). The plan step carries no `source_date_epoch` member
  beside it, because two homes in one record can disagree. *D4's list named one; this replaces it.*
- **Not in the plan:** `from`, `[image]`, the version or revision a pin was reached through (17.2), any run setting
  (A3-3).
- **Encoding**: the floor format (D4b). `paths` and every list in the order the file wrote it. A `hash` is the core's
  hash value, never hex text. An optional member that carries nothing is absent.

**Three readings the draft left open, ruled.**

- **An included file names a root-file step** by its label, `.entity/build:<name>`. In the plan, a root-file step is
  under its bare name, whichever file named it.
- **A matrix refinement** (D3b) replaces each member it writes. Within `inputs`, `mounts` and `env`, it replaces each
  entry of the same name and adds the rest. It cannot remove an entry. A variant that needs fewer is a step of its own.
- **`env` written by the file may not name `SOURCE_DATE_EPOCH` or a `MATRIX_<AXIS>`**: refused when read, naming it. The
  lowering writes each, as a decimal string.

### D5 A substrate, stated `[MUST]` — the extension point

**A build system joins by a statement, and adds nothing to the build file's grammar or the plan's schema.** A
substrate's statement, in the document that introduces it, says:

1. **Its request format** (PACKAGE §2.2): the `format` string, the bytes `request.hash` is taken over, how `target` is
   spelled, and **which parts of what runs are the runner** (PACKAGE A6-1).
2. **How a plan step lowers to jobs**: the stacks it runs, in order. **[MUST]** A job that reaches the network is a
   *fetch*, records `hermetic: false`, and its outputs are named by content before any later job reads them. **The job
   that builds has no reach and reads only named mounts**, so it is hermetic by the runner draft 12.4.
3. **How the request is derived** from the step's plan entry, and by which job.
4. **How another step's output enters it** (D6).
5. **Its members** in the build file (D3).

| substrate | request format | jobs | the request is |
|---|---|---|---|
| **`plain`** | `{kind}-stack` (RUNNER §22): `container-stack`, `virtual-machine-stack` or `native-stack`, by the environment the step names | one, the stack itself, on whichever runner implements its kind; a fetch is its own `plain` step with reach and a statement (§4) | the stack, by hash |
| **`nix`** | `nix-derivation` (`EXTENSION-BRIDGE-NIX` A3-2) | *prepare*: handed the recipe, the source and the package set by their names, evaluates the recipe and fetches what the derivation's inputs need, and writes the derivation and every store path the build is handed; reach `any` · *realize*: builds that derivation from prepare's output alone, no reach, no substitution | the `.drv` prepare wrote |
| **`guix`** | `guix-derivation`: **its statement is owed**, in `EXTENSION-BRIDGE-NIX` as the sibling-store descriptor its §7 provides for. Until it exists, a `guix` step's records are under an unstated format and count nothing (PACKAGE §2.2) | as `nix`, in Guix's store | the `.drv` |

- **The test of this contract is the next substrate** (`EXTENSION-BRIDGE-NIX` §7's test, one layer up): adding Guix
  after Nix, or Bazel, or a distribution's package builder, is a statement and a lowering. **[MUST NOT]** A substrate
  add a member to the plan's per-step entry outside its own substrate entry, or a state to the plan run.
- **A step is never re-keyed by the layer it ran under.** A `nix` step's record carries the derivation's hash, so it
  agrees with a Nix-native build of that derivation. Run as a `plain` step that invokes `nix build`, the same build is
  under `container-stack`, and the two never meet: the reason a substrate is declared, not inferred.

### D5a A `plain` step is in the plan as its lowered stack, and the epoch is content `[MUST]` (corrects 17.2's *as the file writes it*; D7 layer 3; BA-23l-3, -23-l §1)

- **`plain`'s lowering is a function of the plan entry alone**: it adds `SOURCE_DATE_EPOCH` and each `MATRIX_<AXIS>` to
  the stack's `env`, and the build directory is the stack's own `workdir` and mounts. **So the plan holds the stack as
  lowered, and its hash is the step's `request.hash`** (RUNNER 22.1). Two hosts never compute a plan over one stack and
  a record over another.
- **A step-built environment stays a reference** (17.2): the plan holds the lowered stack with that environment as
  `{step, output}`, and the request's hash, over the stack with the image's digest, is the plan run's. Where the file
  names every environment by digest, the plan's stack hash and the request hash are one value.
- **`source_date_epoch` is what the file writes, else `315619200`** (1980-01-02T00:00:00Z): an unsigned integer of
  seconds, at the root file (`source_date_epoch = 1734912000`) and optionally on a step, the step's winning. *Not `0`*:
  a ZIP entry's date cannot be earlier than 1980-01-01 in local time, and tools that honour the epoch refuse or clamp
  below it (Python's `zipfile` refuses). A default must be a time every common archive format can hold, in every time
  zone, so it is the day after that floor. *Corrected the same day from `0`, on the second host's reading.* **[MUST NOT]** A press derive it from
  a version's time, a commit record's `authored_at` (REPOS 3.3.2: it orders nothing) or the wall clock. A time read
  from a history would give two presses of one tree two outputs: a dev and a release build, pinning two versions of
  one tree (D3c), could never witness each other.
- **A build directory that does not vary** (D7 layer 3) is, for `plain`, the stack's `workdir` and mount points, which
  are in the request. The lowering adds nothing for it.

### D6 Mixing substrates `[MUST]`

- **What crosses between steps is a tree named by content.** A `plain` step mounts another step's output; a `nix` or
  `guix` step takes it into its store by its tree name, and the crossing is refused when the bytes differ
  (`EXTENSION-BRIDGE-NIX` A3-3: a crossing is a store operation before the run, so it costs no hermeticity).
- **A `closure` input** hands a step another step's output with everything it references across every store, cut
  where `without` says. The closure is the run's fact, recorded in the plan run (PACKAGE A3-4).
- **Whether a product loads in its closure is a check, run as a step**, with a result (PACKAGE A3-4).

### D7 Reproducibility: what makes it real `[MUST]`

Four layers. **The first is necessary and is never enough.**

1. **Every input is named by content**: pins (§3), package sets by tree, images by digest, and what a fetch fetched,
   stated (§4). A fetch script that checks its downloads against stored sums is this layer, and only this layer.
2. **The build job is sealed**: no reach, and nothing read but named mounts (D5 item 2). A substrate separates fetching
   from building so that this holds.
3. **The build job's environment fixes what is known to leak into outputs**, set by the lowering and not left to a
   recipe: **`SOURCE_DATE_EPOCH`**, from what the file writes, else 1980-01-02 (never a history's time; in the lowered
   stack's `env`, so content of the plan, because it changes the output: D5a, D4c), and **a build directory path that does not
   vary between runs** (PACKAGE §8). A recipe may still be non-deterministic; then layer 4 shows it.
4. **Agreement is measured by a second run**: another party, runner, build directory or time, under one key (PACKAGE
   §2.5). Records naming one output are witnesses, counted by party (§2.4); two outputs are evidence the build is not
   deterministic under that key, and both are shown (A4-2). **`verify` is a press of the same plan by someone else.**

- **A step that does not reproduce is still a build**: recorded, usable, one witness (A4). A container that runs a
  script and produces a file is a first-class build here. What it cannot have is a second witness, and the record
  says so.

### D7b Two kinds of expected hash: an input's always refuses, an output's is flagged unless the press asks to reproduce `[MUST]` (corrects §4's *an output that differs from the statement fails the step*)

**A hash written beside a recipe says one of two things, and they fail differently.**

- **What a step is handed** (a pin, a `from` road, a pulled image's digest, a lockfile's checksums inside a fetch):
  **integrity**. Bytes that differ are not the input the file names, and the step **always refuses**, naming both. This
  is D7's layer 1, and no setting relaxes it.
- **What a step made** (§4's stated `outputs`): **a reproducibility claim**, *last time this recipe gave these bytes*.
  Bytes that differ are a build that did not reproduce, which D2 says is still a build. **By default the step
  succeeds, and the plan run marks it `differs`, with the stated and the made bundle names.** The made bytes are the
  output, and the steps above it run on them. Nothing is reused or obtained under the stated name for this press.
- **[MUST]** **A press asked to reproduce** (`reproduce: true`, a setting of the plan run, never of the plan) **fails a
  step whose output differs from its statement, at that step**, before any step that reads it runs. That is the press a
  verifier runs (D7 layer 4).
- **A reproducing press runs every step it checks**: it never satisfies a stated step by obtaining its outputs or
  reusing a run (§4, §2), because bytes fetched by the name they were stated under prove nothing about the recipe. An
  ordinary press may obtain them, and that is the statement's other use: a host that can fetch the stated image by its
  name skips building it, and one that cannot builds it.
- **An output that is an environment** (§5) is compared by its image's name (D3e: the `host/workload/oci-image`
  entity's hash), never by its layout's bundle name.
- **Unstated outputs** are compared with nothing in an ordinary press. In a reproducing press, a step with no statement
  is reported `unstated`, never as reproduced.

*Why the default is to flag.* A recipe that fetches (an image, a vendor directory) rarely gives one set of bytes twice,
and refusing it on every machine but the first is the error D3e's first form made. The check is still kept: the record
says the build differed, and a party that wants determinism asks for it.

### D7a Signing is a step of its own, over an unsigned output `[MUST]` (review Q11)

- **An output is built unsigned, and the unsigned output is what witnesses agree on** (D7). **Signing is a later
  step** whose input is the unsigned output and which binds a secret by name: `secrets = ["<name>"]` on the step.
- **The secret follows WORKLOAD §6**: bound at `apply` by name, from a source the caller's grant reaches; its name in
  the run record and its value in no record, log or output; the run `hermetic: false`.
- **A signing step SHOULD produce its signature separably** (a detached signature, or one a tool can extract and
  re-apply), so that **a verifier rebuilds the unsigned output, applies the published signature, and compares bytes**.
  A deliverable may be the signed output; its record names the unsigned output as its input, so the chain reaches
  the witnessed bytes.
- ⛔ **Blocked where WORKLOAD §6 is:** where a secret comes from and how each runner hands it to a payload are
  specified nowhere. Until they are, a signed deliverable cannot be built in the system; the unsigned build, its
  witnesses and its records need nothing more.

### D8 Several builds in one repository (read with D3a, D3b, D4a)

**A repository holds every build it has: one per target (D4a), its steps in one file or several (D3a).** Platforms,
products and variants are deliverables, each its own build: a Linux chain and a Windows chain side by side, sharing the steps they share (the
source, a toolchain), each reused on its own terms. **A press may be asked for named steps** (17.4), and **a failure
stops only its dependents** (17.3). A cross build is a stack whose command makes another platform's file (D3d).

### D9 Deliverables and releases (replaces 17.5's first bullet)

- **The author declares what the build makes for people** (`[deliver.<name>]`, D3). That is content, in the plan, and
  the plan run names each deliverable by bundle name, sha256 and size.
- **[MUST]** **A deliverable that is a file in a directory output has a record of its own.** The step's
  `build-provenance` record attests the directory, so a release index naming the file's bundle name (PACKAGE A8-1)
  would reach no record. Each such deliverable yields a further `build-provenance` record under the step's request and
  inputs, its `output` the deliverable's name and its `attested` the file's bundle name.
- **Which deliverables a peer ships as a release is that peer's act** (PACKAGE A4-4), signed in a release index naming
  each by bundle name (PACKAGE A8). A publisher may ship a declared deliverable, or another output.
- **[MUST NOT]** A reader infer a deliverable or a release from the steps: not from the step nothing consumes, nor from
  any other shape of the graph. *17.5 said the build file never names its outputs for people. That was wrong: the
  author's declaration is what a publisher reads in place of a guess.*

### D10 What stands, and what is replaced

| | |
|---|---|
| **stands** | §1's path and *a surface over entities* · §2's step names, inputs, no cycles, dependency order, reuse, reach · §3's pins with 17.1 · §4's statements, as a fetch step's record of what it fetched · §5's image from a step · 17.2 the plan computed with no step run · 17.3 · 17.4 · §7 · Am. 1–7 entire · rows `BF-1`…`BF-26` |
| **replaced** | §5's `oci` beside `step`, and its *several manifests* case: by D3e (one manifest, no digest) · every plan-run path in §6, 9.3, 13.2 and 15.1 (`…/runs/{run_hex}`): `app/builds/{H}/plan-runs/{run_hex}` (D4; `runs/` is WORKLOAD 23.4's) · D3e's first form (`containerfile` a road): by D3e · §3's `commit`, 17.1's *a pin normally carries `commit` and `tree`*, and every *commit* a pin names: by D3c (version and tree; a foreign commit is a road) · D3's `target` on a `plain` step: by D3d · 17.2's *stack hash over the stack as the file writes it*: by D5a (as lowered) · D7's *the source's commit time*: by D5a · §1's *each step reads into RUNNER §12's stack*: a `plain` step does (D3, D5) · §6: by D4 · 17.5's first bullet: by D9 · *Intake*'s *read against `build-plan/3`*: its field set is the start (D4) |
| **added** | two kinds of expected hash, `reproduce` (D7b) · the plan's bytes (D4c) · an image the build makes is a step, and one it does not make is pinned and pulled (D3e) · `version` + `tree` pins, `commit` refused (D3c) · `source_date_epoch` written by the file (D5a) · a matrix (D3b) · the plan's hash and the reuse key (D4b) · signing as a step (D7a) · coarse steps (D1) · the SLSA mapping (D14) · a build per target, one plan per output (D4a) · several files by `include`, steps by label (D3a) · the substrate (D5) · `closure` inputs (D6) · `[deliver]` (D9) · `target` · `source_date_epoch` · a `build-provenance` record per output (D4) |

### D13 What a build built today keeps meaning `[MUST]`

**A host that implements `plain` alone writes plans, plan runs and records that a later host implementing more
substrates reads unchanged.** Nothing built against this draft is to be discarded when the layer grows.

- **A substrate adds only its own entry** to a plan step (D5). A plan of `plain` steps is a plan of the full format.
- **The plan's and the plan run's format version is in their bytes** (PACKAGE A3-3), and a reader reads every earlier
  version. A later revision is a new version, never a re-reading of the old one.
- **A record is never rewritten** (PACKAGE A4-1). A run made under an earlier version stays as it ran, and a reader
  shows it with the version it was made under.
- **What a record is keyed by is fixed by its request format** (PACKAGE §2.2), which does not change when a substrate
  is added. A `plain` step's records today and tomorrow are under one key, so tomorrow's runs witness today's.

### D14 Reading a build as SLSA provenance (informative)

So that tools outside this system can read a build, a plan run maps onto SLSA provenance v1 without loss of what SLSA
asks for:

| SLSA v1 | from |
|---|---|
| `subject` | each deliverable: its name, and its sha256 (with its bundle name under a key of its own) |
| `buildDefinition.buildType` | this convention, with the target's substrate |
| `buildDefinition.externalParameters` | the repository, the version, and the targets asked (17.4) |
| `buildDefinition.resolvedDependencies` | each pinned input: its repository and version by hash, its tree's bundle name, and `gitCommit` only where a bridge states one for the version (D3c); each step's environment by digest |
| `runDetails.builder.id` | the peer that ran the build |
| `runDetails.metadata` | the plan run's hash as `invocationId`; its start and end |
| `runDetails.byproducts` | the logs, by hash |

This convention's own records stay the authority. The mapping is for export, and adds nothing a record must carry.

### D11 Rows

| row | requirement |
|---|---|
| `BF-27` | a file with a `nix` step and a `plain` step reading its output: the plan is computed with no step run; the `nix` step's records are under `nix-derivation` and the `plain` step's under `container-stack`; the `plain` step's input is the `nix` output's bundle name. **Mutation:** the `nix` step recorded under `container-stack` |
| `BF-28` | a `nix` step's record's `request.hash` equals the hash of the `.drv` a Nix-native evaluation of the same recipe over the same package set writes. **Mutation:** the request taken as the prepare job's stack |
| `BF-29` | a `nix` step's realize job runs with no reach and records `hermetic: true`; its prepare job records `hermetic: false`. **Mutation:** one job with reach doing both, recorded hermetic |
| `BF-30` | a `plain` step pressed twice at two build directories and two wall-clock times, by a recipe that honours `SOURCE_DATE_EPOCH`: one output, and the plan holds the epoch. **Mutation:** the epoch from the wall clock (two outputs) |
| `BF-31` | two parties press one plan: each step's records under one key, and a step whose outputs agree is shown with two witnesses; one whose outputs differ is shown with both. **Mutation:** runs counted in place of parties |
| `BF-32` | a file with `substrate = "bazel"` on a host that implements no such statement: refused when read, naming it. **Mutation:** run as `plain` |
| `BF-33` | a file of two chains, each ending in a step a `[deliver]` entry names: the plan run names both deliverables by bundle name, sha256 and size. **Mutation:** a deliverable taken from the step graph (one refused, or the wrong output named) |
| `BF-37` | a step with `matrix = { platform = ["linux", "windows"] }`: two expanded steps `app.linux` and `app.windows` in the plan, each with `MATRIX_PLATFORM` in its stack and its own request; a refinement `[steps."app.windows"]` changes only that expansion; a deliverable naming `app` unexpanded is refused. **Mutation:** the matrix kept in the plan unexpanded (the plan's schema changes) |
| `BF-38` | an upstream step changed so that it produces byte-identical output: every downstream step is `reused`. **Mutation:** reuse keyed on the upstream request (everything below rebuilds) |
| `BF-39` | two hosts holding their own entities in two different hash formats compute one plan hash for one file. **Mutation:** the plan hashed in the host's own format |
| `BF-40` | a signing step binding a secret: its run record names the secret and holds no value; it records `hermetic: false`; its output's record names the unsigned output as an input. **Mutation:** the secret's value in a log or record |
| `BF-36` | one call asking for the Linux and the Windows deliverables: two plans, two plan runs, the shared source step run once; then a change to a Windows-only step: the Linux plan hash is unchanged and its target is `reused`. A file with no deliverable, asked for no steps: refused, naming what to ask for. **Mutation:** one plan over both (the Linux hash moves with the Windows step) |
| `BF-35` | a root file including two files, each with a step named `app`, and a third step reading `apps/desktop/build:app`: the plan holds both under their labels and the third reads the right one; a file included twice, or a cycle of includes, is refused naming the path. **Mutation:** a bare name resolved across files (the two `app` steps collide) |
| `BF-41` | a pin with `commit = …`: refused when read, naming the member. **Mutation:** `commit` accepted as a label, or ignored |
| `BF-42` | two files pinning one repository at two versions whose files under `paths` are one tree: one request and one set of input names per step, so the two presses' records are under one key and count as two witnesses where they agree. **Mutation:** the version in the key (two keys, no witness) |
| `BF-43` | a `plain` step whose environments are all named by digest: its plan entry's stack hash equals its records' `request.hash`, and the stack's `env` holds `SOURCE_DATE_EPOCH` (the file's value, else `"315619200"`) and each `MATRIX_<AXIS>`. **Mutation:** the plan hashed over the stack as written (two hashes for one step), or the epoch from the version's time |
| `BF-44` | a `plain` step, or a refinement of one, writing `target`: refused when read, naming it. **Mutation:** the target carried into the record (a key RUNNER 22.1 refuses) |
| `BF-45` | an image step built from a recipe in the version, and two steps on it: the plan names their environment `{step, output}`; pressed on two hosts that rebuild the image to two digests, each host's steps run on its own image under its own request, with two image records and no refusal; a file whose `[image]` gives a `containerfile` is refused when read, naming §5. **Mutations:** the built image's digest written in the file (the second host refused); the image loaded with its layers recompressed (the digest moves) |
| `BF-46` | a file with deliverables on two chains sharing a step, then a third deliverable declared on the shared step: the first two targets' plan hashes are unchanged, and each plan's `deliver` holds its one target. **Mutation:** every deliverable whose step is in the plan |
| `BF-47` | a plan's `plain` step is its lowered stack inline; the hash of that stack as a `host/workload/stack` entity equals the step's records' `request.hash`; the version being built is a `{ tree }` input; no step carries `source_date_epoch` outside its stack. **Mutations:** the stack by hash only; the source left out (two versions, one plan) |
| `BF-48` | a stated step whose stated output a holder serves: an ordinary press obtains it and records `obtained`; a press with `reproduce: true` runs the step instead. **Mutation:** a reproducing press satisfied by obtaining |
| `BF-48a` | a stated step whose output comes out different: an ordinary press succeeds, the plan run marks it `differs` naming both bundle names, and the steps above it run on the made bytes; the same press with `reproduce: true` fails at that step and runs nothing above it; a pinned input that differs refuses in both. **Mutations:** an ordinary press failed on the output (non-reproducibility as a blocker); a reproducing press passed; an input mismatch flagged instead of refused |
| `BF-49` | two hosts build one image manifest into layouts whose `index.json` differ (an annotation): under a statement naming the image's `host/workload/oci-image` hash, both are `matches`; a step-built environment written with `oci` beside `step` is refused when read. **Mutations:** the image compared by layout bundle name (a reproduced build reported `differs`); `oci` accepted as a selector |
| `BF-50` | a deliverable naming a file in a directory output: the plan run names it, and a `build-provenance` record attests that file's bundle name, so `find_attestations_targeting` on the release index's entry finds it. **Mutation:** only the directory attested (the index's entry reaches nothing) |
| `BF-34` | a package-set input pinned by `tree` with `from`, on a host holding no copy: fetched, checked, and the press proceeds; served bytes that differ are refused naming the location. **Mutation:** the fetched bytes used unchecked |

### D12 Realization and fold

**Rests on:** the runner draft §3, §4, 12.4, §22 (the stack and `container-stack`) · WORKLOAD §16.2, §17.1, §18.1, §20,
§23 · PACKAGE §2, §2.2, §2.4, §2.5, §3, §5, §8, A3-3, A3-4, A4, A6, A8 · `EXTENSION-BRIDGE-NIX` §4.2, §7, A3-2, A3-3 ·
FILE-BUNDLE §2.2, §2.3 · `EXTENSION-SUBSTITUTE` §1, §4 · Am. 1–7 here. **No new operation or wire form.** New: the
plan's fields (rung 4, a record two hosts agree on), and the substrate statement (a contract each substrate's document
meets).

**Folds when:** two hosts press one file to one plan hash (`BF-10`), each runs the rows red under their mutations, and
**at least one step's output is witnessed by two parties under one key** (`BF-31`), so the reproducibility this
convention claims has been exercised, not asserted. A host may implement `plain` alone; the fold needs `plain` and
`nix` each implemented by someone.

---

## §0 The ladder

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, walked for each thing a press does:

| a press… | rests on | rung |
|---|---|---|
| reads the build file at a version | the version's tree, read at a path (`system/tree` `get`) | 2, a composition |
| runs a step | WORKLOAD's `apply` of a job, its description and stack supplied (§17.1, §18.1); the stack is RUNNER §12's | 1 |
| gives a step the network | the description's `requests.reach`, admitted by `allowances.reach` (WORKLOAD §20) | 1 |
| reuses a step that already ran | a run is found from its inputs (PACKAGE A6; WORKLOAD §16.2) | 2 |
| obtains a tree by its name | FILE-BUNDLE §2.3, through a holder or its substitute sources (`EXTENSION-SUBSTITUTE` §1, §4) | 2 |
| shows a run while it runs | WORKLOAD §21's live log, watched (`system/subscription` `subscribe`) | 2 |
| records what it resolved and ran | PACKAGE A3-3's plan and plan run, as entities (A5-2) | 4, a record two hosts agree on |
| **reads the build file at all, and agrees with another host on what it says** | **nothing yet: this draft** | **4** |
| runs a step inside an image another step built | **a hole named twice already** (RUNNER 12.6, PACKAGE §11: the OCI bridge). §5 fills the one rule a press needs and no more | 7 |

Everything a press does at rungs 1 and 2 is already specified. This draft adds the file, the pins and statements in it,
and the plan's fields.

## §1 Where the build file lives, and what it is `[MUST]`

- **`.entity/build.toml`**, at the repository's root, in the version being built. A repository with no such file has no
  build under this convention.
- **The file is a surface over stack entities.** Each step reads into RUNNER §12's stack, checked as that entity is, so
  a member a runner does not implement is refused by name, never dropped (RUNNER 20.3). Two files that say one stack
  name one hash. TOML is the first surface; another is another reader into the same entities.
- **A file with no `[steps]` table is one step**, named `build`.

## §2 Steps `[MUST]` — as built

```toml
[steps.deps]
command = ["sh", "/in/src/fetch.sh"]
network = true                                  # requests.reach = {connect: "any"} (WORKLOAD §20)
[steps.deps.environment.container]
oci = "sha256:…"                                # the image, by OCI manifest digest
[steps.deps.mounts.src]
dir = "in"
at  = "/in/src"
[steps.deps.mounts.out]
dir = "out"
at  = "/out"

[steps.app]
command = ["sh", "/in/src/build.sh"]
# environment and mounts as above, and:
[steps.app.mounts.deps]
dir = "in"
at  = "/in/deps"
[steps.app.inputs.deps]
step = "deps"                                   # another step's output; `output = "<out mount>"` when it has several
```

- **A step name** is `[a-z0-9]+(-[a-z0-9]+)*`. Each `[steps.<s>.inputs.<m>]` names an `in` mount of that step's stack.
  A `step` input names another step and one of its `out` mounts. **The steps form no cycle.** A file that breaks one
  of these is refused when read, naming the step and the member.
- **The version being built** is handed at the one `in` mount that no `[inputs]` entry binds.
- **A press runs the steps in dependency order.** A step whose stack and inputs equal those of a run that succeeded is
  not run again: that run stands for it (PACKAGE A6). **A failure stops the press**, naming the step and its run, so a
  missing input fails the step that needs it.
- **`network = true`** is the description's `requests.reach` as `{connect: "any"}`. A runner that cannot enforce reach
  refuses by name (WORKLOAD §20.1). A step with reach records `hermetic: false` (WORKLOAD §3.6).

## §3 An input is pinned by its contents `[MUST]` (gap 5)

`repository = "a-library"` with nothing else takes whatever version the pressing host holds. That is not a
build two hosts can agree on. An input names its content in one of three ways:

```toml
[steps.app.inputs.core]
repository = "a-library"
tree    = "00ab…"        # the files' bundle name (FILE-BUNDLE §2.2): the portable pin
version = "c3f1…"        # a version of that repository: exact, resolved at the press to its bundle name
commit  = "1a2b3c4d"     # a git commit: a label, resolved through the repository's import record; never a pin alone
paths   = ["Cargo.lock"] # optional: only these paths, a tree of its own
```

- **`tree` is the pin.** It names exactly the files the step is handed, any holder can serve it (FILE-BUNDLE §2.3), and
  it is the name a build record keys on (PACKAGE §3). Two versions that hold the same files satisfy one `tree`.
- **`version` is exact but not portable.** A version names the same files every time, but only a holder of that
  repository's history can serve it, and two versions of the same files have different hashes (FILE-BUNDLE §2.2: a
  version's root depends on deletion history). The press resolves it to the tree's bundle name, and the plan records
  both (§6).
- **`commit` is a label.** The press resolves it to a version through the repository's git import record
  (REPOS), then as `version`. A commit it cannot resolve refuses the press, naming the commit.
- **Given more than one, they must agree.** The press resolves each, and a disagreement refuses the press, naming both
  names.
- **Given none,** the press takes the repository's default branch head, as built, and the plan records what it took.
  The plan is then the pin (§6).
- **`paths`** hands the step only those paths of the version, as a tree of its own: those files at their paths,
  laid out at the mount and named as laid out (PACKAGE §3). An entry with `paths` and no `repository` takes them from
  the version being built.
- **A host that does not hold a pinned input refuses the press, naming what it lacks.** Fetching it from a holder by
  the same name is FILE-BUNDLE §2.3's road, and a press may take it.

## §4 A step with reach may state what it makes, and the statement names what it was made from `[MUST]` (gaps 2 and 4)

**Gap 2:** a fetch step's input is the whole version, so every commit is a new input and the fetch runs again. **Gap
4:** a step that fetches from a URL that moves cannot be re-run on a fresh host once upstream has moved, and no peer
holds the bytes by name. This is PACKAGE §3.2's rule (fetch before the build, and name what was fetched), and it
is an existing builder's prepare step with its `pkgs = {tree, from}`.

```toml
[steps.deps.inputs.locks]
paths = ["Cargo.lock", "ui/package-lock.json", "fetch.sh"]   # gap 2: only what the step reads

[steps.deps.stated]                    # written by the person, copied from what a press prints
stack          = "00c4…"               # the step's stack, by hash
inputs.locks   = "00d9…"               # each input's bundle name
outputs.vendor = "00ab…"               # each output's bundle name
```

- **Gap 2 is closed by `paths`, not by the statement.** With the step handed only what it reads, a commit that touches
  nothing there leaves its input unchanged, and §2's reuse applies.
- **A statement is current when the step's stack and resolved inputs equal what it names.** Then a press may satisfy
  the step without running it: from a run of that stack and those inputs that succeeded (§2); or **from the stated
  outputs, held or obtained by name from any holder** (FILE-BUNDLE §2.3), each verified by recomputing its bundle name.
  That is the road to gap 4: the bytes a statement names are served wherever someone built them. **A step satisfied
  this way is recorded in the plan run as obtained, never as a run** (PACKAGE §2.3: a cache hit is not a build). Where
  neither is available, the step runs. **An output that differs from the statement fails the step**, naming both names. *Corrected by D7b: it fails only in a press asked to reproduce; otherwise the step succeeds and the plan run marks it `differs`.*
  The run is kept, because every run is evidence (PACKAGE A4).
- **A statement that is not current is stale, and a stale statement is never used to skip a step.** The step runs as an
  unstated one. If it succeeds, **the press stops after it, naming the statement it would now carry**, and the run
  stands, so the next press reuses it once the file is updated. *Why the statement names its inputs:* a statement that
  named only its outputs would let a host that already holds the old outputs keep using them after the lockfile
  changed, and nothing would report it. Nix's fixed-output derivations behave this way, and stale hashes are a
  well-known trap there.
- **A step with no statement** runs as §2 says, and the press prints the statement it would carry. The author's
  workflow is: press, copy the statement in, commit.
- **A stated step stays `hermetic: false`** (it had reach). Its outputs are named, so a step that reads only named inputs
  in a named environment is hermetic (RUNNER 12.4, PACKAGE §3.2).

## §5 A step's environment may be an image another step built `[MUST]` (gap 3)

Today `environment.container.oci` must already be on the host, and the image is built outside the build.

```toml
[steps.app.environment.container]
step   = "image"           # an earlier step
output = "out"             # its out mount, holding an OCI image layout
oci    = "sha256:…"        # which manifest; required when the layout's index lists more than one
```

1. **The output is an OCI image layout**: `oci-layout`, `index.json`, and `blobs/<alg>/<hex>`. A step whose environment
   names anything else fails, naming the step and output.
2. **The image is the manifest `oci` names**, which `index.json` must list. With no `oci` it is the index's one
   manifest. An index listing several, with no `oci`, fails the step.
3. **Before the run, the runner checks the image's blobs.** The manifest's blob is present and hashes to its digest,
   and every blob the manifest names (its config and its layers) is present and hashes to its descriptor's digest. A
   failure refuses the run, naming the blob. The runner then loads the layout and runs that digest.
4. **The run names both.** `runner.container` names the manifest digest, and the run's `inputs` name the layout's bundle
   name as the environment.

**This also answers PACKAGE §11's *how a base image is named as an input*, for an image held as a layout.** That
question stayed open because a container image's root filesystem carries owners and modes that a file bundle does not.
A layout does not have that problem: its layers are tar archives, and the owners, modes and links are inside their
bytes. The layout itself is plain files, so it has a bundle name like any tree. The manifest digest already commits to
every layer by its digest, and the bundle name is how the layout is held and served. Anything past this one rule (a
registry, an image index across platforms, signing) is the OCI bridge RUNNER 12.6 names, and is not proposed here.

## §6 A press resolves the file to a plan, and nobody writes the plan `[MUST]` (gap 6)

A press turns every name into content: each step's stack, each input's tree, each image's digest. Today those are
scattered across the runs, and nothing names a press as a whole, so *build exactly this again on another host* has
nothing to point at.

- **The resolved file is PACKAGE A3-3's plan**: the request one level above every step, `format: entity-build-plan`,
  as stated under A3-3. It is an entity (A5-2), and `request.hash` is its hash in the floor format. A
  press binds it at `app/builds/plans/{plan_hex}`.
- **A person never writes a plan.** They write the build file, and the press computes the plan from it. So there is
  one manifest, written once, and no second format beside it. Pressing a plan, rather than a
  file, builds exactly what it names on any host.
- **What a plan holds**, per step by name: the stack's hash · each input mount as `{tree}`, with `repository`,
  `version` and `commit` beside it as provenance, or as `{step, output}` · the environment as a digest, or as
  `{step, output, digest}` · whether the step has reach · the statement, when there is one. **No run settings**
  (A3-3). Field spellings are settled by the first two writers, this convention's first host and an existing
  builder's `pin`. That builder's `build-plan/3` is the field set to start from.
- **The press's record of itself is A3-3's plan run**, at `app/builds/runs/{run_hex}`: the plan, then each step as
  `ran` (naming its WORKLOAD run), `reused` (naming the run that stood for it), or `obtained` (naming the trees), and
  where a failed press stopped.
- **A plan has no key of its own** (A3-3's lean, and the existing builder's): it names its runners by digest, and a key over
  them would split runs that PACKAGE §2.5 says agree. Each step carries its own key.

## §7 Open

1. **`.entity/` as a reserved directory** in a repository, beside REPOS §13b's reserved names. For REPOS.
2. **Input admission by a readable version** (backlog B-578). *Corrected 2026-12-17: this item said it was "not needed
   for a host that presses for its owner". There is no owner. A caller is admitted by the grant it presents, and
   any caller holding the same grant may press. So the check that the caller can read the repository version and
   every input a step binds applies to every press, and it is not a several-principals case.*
3. **Who signs a run** whose runner holds no key (PACKAGE §11).
4. **Build files for the rest of the ecosystem's repositories.** That is work, and none of it waits on this draft.

## §8 Rows

| row | requirement |
|---|---|
| `BF-1` | a file of two steps, `app` reading `deps`'s output: one press runs both in order; a second press with nothing changed runs neither, and its plan run names both as `reused` |
| `BF-2` | a `step` input naming no step, a cycle, a bad step name, or an unknown member: refused when read, naming it |
| `BF-3` | an input pinned by `tree`: a host holding another version with the same files presses; a host holding neither refuses, naming the tree. **Mutation:** the version as the pin (the first host refuses) |
| `BF-4` | `version` and `tree` given and disagreeing: the press refuses, naming both |
| `BF-5` | a fetch step handed `paths`: a commit changing a path outside them reuses the step. **Mutation:** the whole version handed (the step runs) |
| `BF-6` | a current statement, the stated outputs held by a peer: the step is not run, its outputs are obtained and verified, and the plan run says `obtained`. **Mutation:** the step run anyway, or an obtained output recorded as a run |
| `BF-7` | the lockfile changes and the statement does not, on a host that holds the old outputs: the step runs, and the press stops after it, naming the new statement. **Mutation:** a statement matched by its outputs alone (the old outputs used, the press green) |
| `BF-8` | a current statement whose fresh run produces other bytes: the step fails naming both names, and the run is kept |
| `BF-9` | `app` runs in an image that `image` built as a layout: the run names the manifest digest and the layout's bundle name. A layout whose layer does not hash to its descriptor: refused, naming the blob. **Mutation:** the layout loaded unchecked |
| `BF-10` | one build file at one set of pins, pressed on two hosts: one plan hash. **Mutation:** a run setting in the plan (two hashes) |

**Realization.** Rests on: the version's tree read at `.entity/build.toml` (`system/tree` `get`) · each step applied
as a WORKLOAD job with its description and stack supplied (WORKLOAD §17.1, §18.1), reach by `allowances.reach` (§20) ·
reuse by a run found from its inputs (PACKAGE A6, WORKLOAD §16.2) · a tree obtained by its name from a holder or its
substitute sources (FILE-BUNDLE §2.3; `EXTENSION-CONTENT` `get`; `EXTENSION-SUBSTITUTE` `consult`), its bundle name
recomputed · a run watched through its live log (WORKLOAD §21; `system/subscription` `subscribe`) · the plan and plan
run bound at `app/builds/plans/` and `app/builds/runs/` (`system/tree` `put`). **No operation, type outside
PACKAGE's `app/builds/`, or wire form.**
**Folds as** `specs/applications/APP-CONVENTION-BUILD-FILE.md` when two hosts press one build file to one plan hash,
and each runs §8's rows red under their mutations.

---

## §9 Amendment 1 — 2026-12-17: the host walks a press, and `press` is the one operation that asks it to

**Source:** the first host's press of a two-step build, walked in the caller (`entity_sdk_repos::build::start`, called by
a window). Closing the window during the first step meant the second never started, and nothing durable may depend on
a window. So **the host runs the build graph: one request starts it, and a handler on the host encapsulates the
run**, which §6's *"No operation"* did not allow. This amendment walks the ladder again for that ruling and fills the one hole.

### 9.1 The ladder, walked again

| a press… | rests on | rung |
|---|---|---|
| is walked | the plan executor of `PROPOSAL-SYSTEM-SCHEDULING-A-JOB-IS-PLACED-BY-COMPOSITION-AND-A-PLAN-RUNS-AS-JOBS` (*SCHEDULING*) §4.1, in its **host-managed** model (`PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` §4a): the walk is host code | 2 |
| applies each step on the caller's behalf | a capability the caller delegates to the host from its own authority, persisted by the host and presented later. This is what `EXTENSION-CONTINUATION`'s `dispatch_capability` is (§1.1, §3.1a, §3.1b), checked at every link (core §5.1) | 1 |
| outlives the caller | SCHEDULING §4.1 step 1, a durable declaration; §4.5's reconciliation pass resumes it | 2 |
| **is asked for by a caller that is not the host** | **nothing: the hole (9.2)** | 4 |

A host-managed walk is host code, and the only road from a caller into host code is an operation. **§6's *"No
operation"* is withdrawn.** Every other part of a press already rested on something, and still does.

### 9.2 `press` `[MUST]`

An operation of the host's `app/builds` handler, the handler that serves this namespace's records.

| param | |
|---|---|
| `repository`, `version` | the build file is read at `.entity/build.toml` in that version (§1) |
| `key` | the caller's intent, as WORKLOAD's `idempotency_key` (WORKLOAD §4.1): a repeat starts nothing and answers the press it caused; a repeat with other parameters is refused |
| `dispatch_capability` | a token the caller delegates **to this host** from its own authority on it, covering `host/workload` `apply`. The host keeps it with every link of its chain and each link's signature, as a stored `dispatch_capability` is kept (`EXTENSION-CONTINUATION` §3.2) |

- **It answers `202` with `{plan, press}`**: the plan's hash, already bound at `app/builds/plans/{plan_hex}` (§6), and
  the path of the press record (9.3). Before answering, the host reads the file, checks it (§2, `BF-2`) and resolves
  every pin (§3, `BF-3`, `BF-4`). A failure there is refused at the call, naming what failed, and nothing is written.
- **[MUST] Every step's `apply` is presented under `dispatch_capability`, never under the handler's own grant.** So a
  step's payload kind, devices and reach are admitted by the caller's own allowances (WORKLOAD §13.1, §20), an input
  binds only a tree the caller can read (WORKLOAD §4.2), and revoking any link of the caller's chain refuses the next
  step (core §5.1). **The grant that admits `press` carries no allowances.** It admits *asking for a press*; the
  delegated token admits *what runs*. Each act has one authority, so no two grants must be kept saying the same thing.
- **[MUST]** `press` is refused `403 capability_denied` when `dispatch_capability`'s chain does not root at authority
  this host conferred, or does not hold the caller in it: `EXTENSION-CONTINUATION` §3.1a's cross-peer case, with the
  host as the peer that will wield it.
- A step that is `reused` or `obtained` (§4, §6) applies nothing, and so presents nothing.

### 9.3 The press record: where a press in progress lives

SCHEDULING §9 O5 leaned: *an in-progress run is the executor's own state until it ends*. A press a person watches from
another peer needs that state readable, so for a host-managed press it is a record.

- **At `app/builds/presses/{press_id}`**, `press_id` at least 128 random bits chosen at the first acceptance of a
  `key`. It holds the `plan` · the `key` · `started_at` · per step by name, `pending`, `running` (naming its WORKLOAD
  run's path), `ran`, `reused`, `obtained` or `failed` (with the code) · `state`, one of `walking`, `ended`, `failed` ·
  and at the end, `run`: the hash of §6's plan run, bound at `app/builds/runs/{run_hex}`. **The plan run is the record
  of the press. The press record is its live view, and names it once it exists.**
- **[MUST]** It is written before the first step's `apply`, and an ending never removes it (as WORKLOAD §3.6 writes a
  run record).
- It is read and watched through the tree (`system/tree` `get`, `system/subscription` `subscribe`) under the grants
  over its path. There is no `get` operation.
- **On a restart**, the reconciliation pass (SCHEDULING §4.5) resumes each press whose `state` is `walking`. A step
  recorded `running` is read at its host (WORKLOAD `get`) and never applied a second time.
- **Stopping a press** is SCHEDULING §4.1's withdrawal act, and it is not designed here: §7 item 5.

### 9.4 Home

**This convention.** *Press* and *plan* are its terms (§2, §6). REPOS is the store a press reads from, and WORKLOAD
runs one job; neither walks a plan.

### 9.5 §7, item added

5. **Stopping a press, and what a stopped step records.** SCHEDULING §4.1 names the withdrawal act. The first host
   reports what it needs before it is designed.

### 9.6 Rows

| row | requirement |
|---|---|
| `BF-11` | a two-step press whose caller disconnects during the first step: the second step runs, and the press record ends `ended`, naming both runs. **Mutation:** the walk in the caller (the second step never runs) |
| `BF-12` | the caller's grant on the host revoked between the steps: the second `apply` is refused `403 capability_revoked`, and the press record ends `failed` at that step, naming the code. **Mutation:** steps applied under the handler's own grant (the second step runs) |
| `BF-13` | a caller whose grant does not admit a step's payload kind, holding a grant that admits `press`: the press is accepted and that step is refused at its `apply`, naming the kind. **Mutation:** a step admitted by the press grant |
| `BF-14` | one `key` pressed twice: one press record, one plan run. The same `key` with another `version`: refused |
| `BF-15` | the host restarted while a step runs: the press resumes, and no step that has a run is applied again |

**Realization (Amendment 1).** Rests on: SCHEDULING §4.1, §4.5 (the walk, the declaration, the reconciliation pass) ·
`PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` §4a (host-managed) · `EXTENSION-CONTINUATION` §1.1, §3.1a, §3.2 (a capability
delegated to the peer that wields it later, kept with its chain) · core §5.1 (revocation at every link) · WORKLOAD
§4.1, §4.2, §13.1, §20 (`apply`, its admission and allowances) · `system/tree` `put`, `get` and
`system/subscription` `subscribe`. **Adds one operation (`press`) and one record (`app/builds/presses/`).**

## §10 Amendment 2 — 2026-12-17: every step runs on the caller's own capability, re-checked at each step; no token is delegated `[MUST]` (§9.1, §9.2, §9.6)

**From the first host's audit of §9.2 before building it, and the owner's review of it.** §9.2 had the caller delegate a
token to the host. The host does not need one, and the core already says how a handler acts for a caller later.

### 10.1 Why §9.2's token was wrong

- **The caller's capability already roots at the host.** The host issued the grant the caller presents, and the host
  is the peer that verifies it. A token the caller delegates back to the host is an attenuation of what the host
  already issued. It adds nothing the host cannot read off the caller's own chain.
- **The core already covers a handler acting for a caller.** The authority of an access a handler makes for a principal
  is that principal's capability narrowed by the handler's serve bound, and it is never widened by the handler's grant
  (core §6.8, *Authority only narrows*). A handler that keeps a capability for later keeps its whole chain (core §6.5).
  Revocation is checked at every reader of a stored capability (core §5.1, *Conformance*).
- **§9.1's second row matched on words.** `EXTENSION-CONTINUATION`'s `dispatch_capability` is for a peer acting in a
  place it does not control. A token from the caller belongs where the host acts in the **caller's** tree, as
  `EXTENSION-INBOX`'s `deliver_token` does for delivering a result to the caller's inbox.
- **There is no owner.** A caller is admitted by the grant it presents. Any caller holding the same grant may press, and
  is checked the same way.

### 10.2 The rule `[MUST]` (replaces §9.2's `dispatch_capability` row and its two bullets)

- **`press` takes no capability parameter.** The capability that admitted the `press` request is the authority every
  step runs on. The host keeps it with every link of its chain and each link's signature (core §6.5).
- **At the call, before `202`:** the host checks that the caller's capability admits `host/workload` `apply` for every
  step's payload kind, devices and reach (WORKLOAD §13.1, §20), and that the caller can read the repository version and
  every input a step binds (WORKLOAD §4.2). A refusal names the step, and nothing is written.
- **At every step:** the step is one `host/workload` `apply`, an ordinary operation call. It is made for the caller, so
  it is admitted on the kept capability narrowed by the handler's serve bound (core §6.8), with the kept chain's
  signatures, expiry and revocation checked again at that step (core §5.1). **A grant revoked or narrowed during a press
  refuses the next step**, and the press record ends `failed` at that step, naming the code.
- **The handler's own grant** must also admit the `apply` sub-request (core §6.8: a sub-request is dispatched on the
  handler's grant). It never widens what the caller can make a step do.
- **Delivery to an inbox** is the kernel's `deliver_to` for a caller that sends one, with that caller's `deliver_token`
  (`EXTENSION-INBOX` §1.1, §4.1). It is the one place a press needs a token from the caller.

### 10.3 Rows

`BF-12` stands as written: a revocation between steps refuses the second `apply`. Its mutation (steps applied under the
handler's own grant) is now joined by a second: **the caller's capability checked only at the call** (the second step
runs). `BF-13` reads: *a caller whose grant does not admit a step's payload kind is refused at `press`, naming the step;
a grant narrowed after the `202` refuses that step at its `apply`.* **Mutation:** a step admitted by the handler's grant.

| row | requirement |
|---|---|
| `BF-16` | a caller that can `apply` every step's kind but cannot read one input the file names: `press` is refused, naming the step and the input, and nothing is written. **Mutation:** inputs read under the handler's grant (the press is accepted) |

**Realization (Amendment 2).** Rests on core §5.1 (revocation at every reader of a stored capability), §6.5 (a handler
keeps a capability with its chain), §6.8 (an access for a principal is that principal's capability, narrowed), and
WORKLOAD §4.2, §13.1, §20. **Removes** §9.2's `dispatch_capability` parameter and §9.1's second row's reliance on
`EXTENSION-CONTINUATION`. Adds nothing.

## §11 Amendment 3 — 2026-12-17: the operation is `build`; a step is dispatched armed with the caller's kept capability; what presenting a capability to `build` hands over `[MUST]` (§9.2, §9.3, §10.2)

**From the first host's build of Amendment 2, the second host's fix to its local dispatch that the build exposed, and the
owner's review.** §10 left one question to the first host: how its handler makes each step's call on the caller's
capability. **The core already answers it, and this amendment states the answer.**

### 11.1 The operation is `build`

`press` is renamed **`build`**, an operation of the host's `app/builds` handler, with §9.2's params less
`dispatch_capability` (§10.2). A caller asks a host to build: a person at a window, a CLI's `repo build`, a schedule.
A shell verb takes its operation's name, so the name is what every caller types.

- **The record of a build in progress** (§9.3) is at **`app/builds/started/{id}`**. `id` is 128 bits of SHA-256 over
  the caller's identity and its `key`, so a repeat of one caller's key finds its build without an index, and two
  callers' keys never meet. Everything else in §9.3 stands.
- *Press* in §1–§10 reads *build* where it names the operation or its record. *The plan* and *the plan run* (§6) keep
  their names. Rows `BF-11`–`BF-16` read *`build`*.

### 11.2 Each step is dispatched armed with the kept capability `[MUST]` (answers §10's open question)

The handler dispatches each step's `apply` **under the caller's kept capability as a presented capability**. The core
judges such a dispatch at two levels, and this convention adds neither:

- **Level 1, the gate: the handler's own grant.** It declares that the handler may dispatch `host/workload` `apply`,
  and it authorizes nothing by itself, because every such dispatch also presents a capability (core §6.2, *a handler
  that dispatches under a presented capability*; §6.8).
- **Level 2: the kept capability, judged as a caller's would be.** It must admit the step's `apply`, and **the entries
  that pass are the step's entries.** The authorizing entry is always an entry of the presented capability (core §5.2),
  so `apply`'s `allowances` (payload kinds, devices, reach: WORKLOAD §15, §20) are read from **the caller's** entries,
  at the supervisor, by the supervisor's own rule. The handler keeps no copy of that rule.
- **Revocation and expiry are read on every armed dispatch** (core §5.1, at every reader of a stored capability). So a
  revocation between two steps refuses the next one, `403 capability_revoked`, with nothing added here (`BF-12`).

§10.2's check *at the call, before `202`* stands. It is the same rule read early, so that a build that cannot run is
refused before anything is written (`BF-13`, `BF-16`). **A host whose local dispatch hands a child no passing entries
fails `BF-13`'s second clause**: its supervisor reads the handler's grant, and the step runs or is refused on the wrong
grant. The second host's local road had that defect, and it is fixed.

### 11.3 What presenting a capability to `build` hands over, and what it never does `[MUST]`

Presenting a capability to `build` **arms it for that build's steps.** That is what `build` is specified to do, so the
caller who presents it consents to it. Its reach is bounded on every side:

- **This host only.** The capability's chain roots at this host, which issued it, and its leaf names the caller as
  grantee. No other peer honors it, and this host cannot present it to one: an outbound credential must root at the
  target and name the dispatching peer as grantee (core §1.4). No core value is a bearer secret (core §4.0), so a copy
  of the capability is not the authority.
- **Never wider than the handler's declared dispatch.** Level 1 bounds every step to what the handler's own grant
  declares it may dispatch.
- **No longer than the build.** The handler keeps the capability, with its chain, until the build's record ends, and
  then keeps it no longer. A revocation or an expiry ends it sooner, at the next step.
- **No more than the caller chose.** A caller that wants a build to hold less presents a narrower capability. A host
  never asks for a wider one.

**What this rests on, and what it does not settle.** Every bound above is the core's. A handler that keeps a
capability it was presented, outside an operation whose specification says that it keeps one, is not limited by
anything in this convention. Whether the core says so for every handler is a question for the core, recorded with
the owner (B-593).

### 11.4 Rows

`BF-12`'s mutations gain a third: **the step dispatched with no passing entries** (the supervisor reads the handler's
grant). With the handler's grant carrying no `allowances`, the step is refused, and the row's control is red.

**Realization (Amendment 3).** Rests on core §1.4 (an outbound credential), §5.1 (revocation at every reader), §5.2
(the authorizing entry is the presented capability's), §6.2 and §6.8 (an armed dispatch's two levels), and WORKLOAD §15,
§20. **Renames one operation and one record path. Adds nothing.**


## §12 Amendment 4 — 2026-12-18: the door reads what the supervisor binds; the held-prefix read is the build caller's; a step's output is never readable through the record that names it `[MUST]` (§7 item 2, §10.2, §11.2)

**From the first host's build of Amendment 3.** Dispatched armed, its first step was refused at the supervisor: *the
caller cannot read that bundle here*. The input was the repository version that the door had just admitted. The same
row with one more entry in the caller's grant, `system/tree` `get` over the held prefix, ran both steps. The host
asked how a step's inputs are readable to the caller a build is armed with.

### 12.1 What the supervisor binds, and what the door reads `[MUST]`

An input a step binds is a **held bundle** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3): the host holds the bundle of
each repository version it offers to build, as its own act (`PROPOSAL-APP-CONVENTION-REPOS` 13g.3), and the supervisor
holds each output a run produces (WORKLOAD §4.4 step 3). The supervisor admits an input only when the applying caller
can `get` it there (WORKLOAD §4.2). **Armed, the applying caller is the build's caller** (§11.2), so the caller reads
the held prefix or no step that binds an input runs.

- **[MUST] The door reads what the supervisor will read.** §10.2's check at the call, *"the caller can read the
  repository version and every input a step binds"*, is two reads: the version through its repository, and **the held
  bundle each input binds**. §11.2 calls the door *the same rule read early*, and a door that reads only the version
  is a different rule: it accepts a build that fails at its first step. A step's output does not exist at the door.
  It is read at its step, by the supervisor.
- **The entry that admits the second read is the grant writer's**, as the `apply` entry is (§10.2): `system/tree`
  `get` over the held prefix. A grant that admits `build` without it admits a build that cannot run, and the door
  says so, naming the input.

### 12.2 What that entry hands over, and B-578

The held prefix is one namespace for every bundle the host holds, so that entry reads every one of them: the versions
of every repository the host builds, and every step's output. **A grant writer who gives `build` to one principal
hands nothing over by it.** A grant writer who gives `build` and that entry to several principals gives each of them
the others' inputs and outputs. That is the case B-578 names, and §7 item 2's correction stands: the readability
check applies to every build; the posture that makes it safe for several principals is what B-578 designs.

Its design is WORKLOAD's, in the amendment that takes B-578. This amendment rules two inputs to it:

- **A repository version readable through its repository: the road, taken in principle.** `ENTITY-CORE-PROTOCOL`
  §6.8 *Readable* admits an entity bound at a path the operation names, and for a versioned prefix the versions
  reachable from the references its history keeps. An `apply` that names the repository and the version, with the
  bundle derived from it by the supervisor and never taken from the request alone, rests on that and on nothing new.
- **A step's output readable because the build record names its run: refused.** A hash carried inside an entity is
  its author's claim and admits nothing by itself (core §6.8, *Readable*), and a record naming a run names its
  outputs by hash. Having applied a run is not authority over it (WORKLOAD §14.2). A step's output is readable to a
  caller only where it is **bound at a path** a `get` by that caller passes. Which path separates one caller's builds
  from another's is the part B-578 owes.

### 12.3 A restart, and the authority it does not add

`BF-15` stands: a build still `walking` at a restart resumes, and no step that has a run is applied again. **A restart
adds no authority question.** `BF-11` already has the host apply a step on the kept capability after the caller has
gone. A capability is not a session: its chain is verified, and its revocation and expiry read, at each use (core
§5.1), whenever that is. What a restart adds is that the kept capability outlives the process, as every retention the
peer keeps does (core §6.5: the peer's own grants and the authority `register` and `configure` store). Where it is
stored is not observable across peers. Whether the core must name `build`'s retention among those is B-593's
question, not this convention's.

A host that ends such a build `failed` at a restart, and reuses every step that succeeded on the next `build`, has not
built `BF-15`. It is not a fold of this convention until two hosts run it.

### 12.4 Rows

| row | requirement |
|---|---|
| `BF-17` | a caller whose grant admits `build`, every step's `apply`, and the repository read, but not `get` over the held prefix: `build` is refused, naming the step and the input, and nothing is written. **Mutation:** the door reads the version alone (the build is accepted, and its record ends `failed` at the first step that binds an input) |

`BF-16` reads: *cannot read one input the file names*, **at the held bundle it binds or at the version it is made from.**

**Realization (Amendment 4).** Rests on WORKLOAD §4.2, §4.4, §14.2 · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3 ·
`PROPOSAL-APP-CONVENTION-REPOS` 13g.3 · core §5.1, §6.5, §6.8 *Readable*. **Adds one row. No operation, record or
field.**

## §13 Amendment 5 — 2026-12-18: a build lives under its repository; a team's builds are read and run by grants over that repository's paths, and nothing a build binds is at a content-keyed prefix `[MUST]` (§6, §9.3, §11.1, §12; B-578)

**From the owner's direction:** a build host is a multi-user integration point. People work as a team, each running
their own peer and pulling from each other. They publish to a shared repository and start builds on a host that
serves the team. Who may read a repository, read its builds and start them is managed per user now, and through
roles and groups as the identity work lands. Am. 4 (§12.2) left one part owed: the path that keeps one caller's
outputs apart from another's. WORKLOAD Am. 15 (its §23) supplies the mechanism, and this amendment places a build on it.

### 13.1 The ladder: a team, a build host, and who reads what

| a team… | rests on | rung |
|---|---|---|
| keeps a repository on each member's peer, and commits | REPOS §2, 13c, 13e; `EXTENSION-REVISION` commit | 1 |
| pulls from each other | following: `fetch`, and going in is `merge` (`EXTENSION-REVISION`; FOLLOWING) | 1 |
| *pushes to the remote* | **the remote gathers**: the build host's repository follows each member's (REPOS §9.2: no write into another peer's namespace; the publisher gathers). The noun stays and its assumption, a write into the server, is dropped | 2 |
| starts a build on the host | `build` (§11) on the host's repository, under the capability the host issued to that member's peer | 1 |
| runs each step as that member | an armed `apply` (§11.2) | 1 |
| reads sources and earlier steps' outputs | WORKLOAD 23.2: admitted at a path the `apply` names | 1 |
| sees the team's builds, and not another team's | grants over the build's paths, keyed by the repository (13.2, 13.3) | 1 |
| fetches artifacts to their own peers | `system/tree` `get` of the outputs' paths on the host; `app/builds` `get-request` | 1 |
| reuses a teammate's run | the runs found by input within the repository's group (WORKLOAD 23.4) | 2 |
| manages who may do what | today: a policy entry per peer (core `configure`); then a role in a context (`EXTENSION-ROLE` §2.1, §5.1), its entries the ones in 13.3; then a group's members (`EXTENSION-GROUP`) | 1 |
| **builds every new head without a person asking** | a subscription to the repository's head, and a capability kept with no request in flight: **a hole.** It is B-593's declared retention, and is not designed here | hole |

Every row but the last rests on an operation that exists. **The one hole is a standing build trigger**, and it waits
on the core's answer to which handlers may keep a capability (B-593).

### 13.2 A build's space is its repository `[MUST]` (amends §6, §9.3, §11.1)

Every path a build writes is keyed by the **`repo_id`** of the host's repository it builds (REPOS §2):

| what | path |
|---|---|
| the record of a build in progress (§9.3, §11.1) | `app/builds/{repo_id}/started/{id}` |
| the plan (§6) | `app/builds/{repo_id}/plans/{plan_hex}` |
| the plan run (§6) | `app/builds/{repo_id}/runs/{run_hex}` |
| each step's instance (WORKLOAD 23.1) | `host/workload/{repo_id}/{step}`, its runs, logs and outputs beneath it |
| each step's ended run, and the index by input (WORKLOAD 23.4) | `app/builds/{repo_id}/runs/`, `app/builds/{repo_id}/inputs/` |

- **[MUST]** A step's input names its source (WORKLOAD 23.2). **An input from the repository** is
  `{prefix, version}`: the repository's versioned prefix (REPOS §3.1.1) and the version built. **An input that is an
  earlier step's output** is `{path}` at that run's output (WORKLOAD 23.3). An input pinned by `tree` (§3) is
  `{path}` at a binding the caller reads, the repository version it was resolved from where there is one. **Nothing a
  build binds is at the held prefix.** The host holds no bundle for a build's sake (REPOS 13g.3 is no longer what
  admits an input).
- **[MUST] The door** (§10.2, as §12.1 states it) reads: the repository's versioned prefix, `host/workload` `apply`
  over `host/workload/{repo_id}/*` for every step's kind, devices and reach, and `system/tree` `get` over
  `host/workload/{repo_id}/*`, where every later step's inputs will be. Any one missing is a refusal at `build`,
  naming the step and what it lacks, with nothing written.
- **[MUST]** `build` is admitted over `app/builds/{repo_id}/*`. A repository whose id is a name WORKLOAD 23.1
  reserves (`offered`) is refused `400 invalid_params`. REPOS 13b's list takes it (REPOS §13h.2).
- **Until a host's supervisor builds WORKLOAD 23**, §12.1 is what that host builds: inputs at the held prefix and the
  caller's `get` over it. That posture keeps several principals apart only where each has a host of its own.

### 13.3 What a grant writer gives, per repository

Two bundles of entries, each over paths keyed by one repository, and **no entry over a content-keyed prefix**:

| | handler | operations | resources |
|---|---|---|---|
| **read R** | `system/tree` | `get` | R's repository and its versioned prefix · `app/builds/R/*` · `host/workload/R/*` · `host/workload-log/R/*` |
| | `app/repos` | `get-request`, `get-version-request` | R's versioned prefix |
| | `app/builds` | `get-request` | `app/builds/R/runs/*` |
| | `system/subscription` | `subscribe`, `unsubscribe` | `app/builds/R/*` · `host/workload/R/*` · `host/workload-log/R/*` |
| **build R** | everything in *read R*, and: | | |
| | `app/builds` | `build` | `app/builds/R/*` |
| | `host/workload` | `apply`, `stop` | `host/workload/R/*`, with `allowances` naming the payload kinds, devices and reach R's steps use (WORKLOAD §15, §20) |

- **These are the model:** the paths, and that every one is keyed by R. **Which bundles a host ships, and what it
  calls them, are defaults**, which a host may change. A deployment that manages them with `EXTENSION-ROLE` defines
  each as a role in R's context. With the repository's id as that context, `{context}` in the resources above is R
  (`EXTENSION-ROLE` §2.1), and assigning a peer, or later an identity or a group's members, to *build* in R issues
  exactly these entries (§5.1 there).
- **Managing a peer directly and assigning it a role produce one kind of entry.** The role rework in progress
  (`PROPOSAL-ROLE-IS-A-SOURCE-IT-KEEPS-BUNDLES-ASSIGNMENTS-AND-EXCLUSIONS-COMPILES-THEM-INTO-CONTRIBUTIONS-AND-MINTS-NOTHING`,
  held for its compile target) compiles a role into the per-peer policy entries `configure` writes, its templates
  resolved at compile. So a host that grants these bundles per peer today moves to roles, and to identities and
  groups behind them, without changing a path or an entry.
- **Two teams on one host, each given these bundles over its own repository, read nothing of each other's**: not
  sources, records, logs, outputs, or which runs exist. Their identical bytes are still one copy in the content
  store, and that copy is readable to neither through the other's paths.

### 13.4 Reuse, and the trust it carries

- **A build reuses a run only from its own repository's index** (WORKLOAD 23.4). A step whose inputs and description
  match a teammate's earlier run is `reused`. The same step in another repository runs again, and §4's statements
  and substitutes are how hosts share outputs across that line, verified by content.
- **Whoever holds *build R* can place runs that R's builds reuse.** So *build R* is a grant of trust over R's
  results, as permission to publish to R is over R's sources. A grant writer who would not trust a principal's runs
  gives it no *build R*: a fork is an import (REPOS §4.3), and the fork's builds are the fork's.

### 13.5 Rows

| row | requirement |
|---|---|
| `BF-18` | one host, repositories R and S, peer A holding *build R* and peer B *build S*, both building one build file over identical inputs: each build ends `ended`; A's `get` of anything under `app/builds/S/` or `host/workload/S/` is refused, and so is B's under R; neither build is `reused` from the other. **Mutation:** a step's records bound outside its repository's paths (A lists B's run) |
| `BF-19` | a caller holding *build R* and no grant over the held prefix: the build runs, each repository input admitted as `{prefix, version}`. **Mutation:** the input named by its held bundle (refused at the door) |

`BF-17` reads: *a caller whose grant admits `build` and every step's `apply`, but not `get` over
`host/workload/{repo_id}/*`*. Its mutation stands.

### 13.6 Corrections to the body

| where | before | now |
|---|---|---|
| §6 | `app/builds/plans/{plan_hex}`, `app/builds/runs/{run_hex}` | under `app/builds/{repo_id}/` (13.2) |
| §11.1 | `app/builds/started/{id}` | `app/builds/{repo_id}/started/{id}` |
| §12.1 | the door reads the held bundle | it reads the step group (13.2), once WORKLOAD 23 is built |
| §12.2 | *"which path separates one caller's builds from another's is the part B-578 owes"* | the repository's paths (13.2, 13.3) |
| §7 item 2 | open (B-578) | closed by WORKLOAD 23 and 13.2 |
| REPOS §7, *what it hands back* | `app/builds/inputs/{input_hex}/{run_hex}` at a builder | under the repository's `app/builds/{repo_id}/` |

**Realization (Amendment 5).** Rests on WORKLOAD 23.1–23.4 · REPOS §2, §3.1.1, §4.3, §9.2 · `EXTENSION-ROLE` §2.1,
§5.1 · core `configure` (a policy entry per peer) and §5.4 (whole-segment patterns). **Moves every path a build
writes under its repository. Adds no operation, record or field.**

## §14 Correction — 2026-12-18, the same day: there is no core question about keeping a capability, and a standing trigger is a composition (§11.3, §12.3, §13.1)

§11.3's last paragraph, §12.3's last sentence and §13.1's last row treated *a handler that keeps a caller's
capability* as a question for the core (B-593), and a build on every new head as a hole. **Neither holds. B-593 is
withdrawn.**

- **The permission system is the peer's.** Other parties exist: another person's peer, or a second peer of your own.
  Each acts on a peer only by grants that peer issued: to call a handler, to register one, to present a capability.
  A handler that keeps a caller's capability uses authority the peer issued to that caller, inside the handler's own
  grant, which the peer also issued. **The control is the peer's grants.** A peer that does not want a party's
  handlers acting for its callers does not grant that party registration.
- **Time is the token's.** A caller presents a capability whose `expires_at` is as short as it chooses, and it can
  attenuate its own capability to an earlier one without asking its issuer. Chain linkage needs only
  `parent.grantee == child.granter`, a link whose grantee is its own granter resolves (core §5.5), and a child never
  outlives its parent (§5.6). Revocation is read at each use (§5.1). **A capability that has lapsed or been revoked is
  no presented authority, and a dispatch is then decided on the handler's own grant alone** (core §1.4). Keeping a
  capability therefore adds time, and the token bounds the time.
- **The finding feared a grant for its reach.** A grant reaching what it names is never a defect.

**A build on every new head is a composition, and this convention adds nothing for it.** A subscription to the
repository's head delivers to a continuation (`EXTENSION-SUBSCRIPTION`). The continuation's reactive trigger advances
on that delivery under the `dispatch_capability` its installer scoped at install, time-boxed as above
(`EXTENSION-CONTINUATION` §3.1b, §3.2), and its step dispatches `build`. Results reach an inbox by `deliver_to`
(`EXTENSION-INBOX`). Every part is rung 1. **How to wire it is a guide's to show** (`GUIDE-PEER-COMPOSITIONS`; B-594),
never a convention's to define: an extension that built its own event chain would duplicate the ones that exist.

§11.3's *"No longer than the build"* is this convention's rule about `build`, not a limit the core imposes. §12.3
stands without its last sentence.

## §15 Amendment 6 — 2026-12-18: a build is keyed by the hash of the versioned prefix it builds, and names its repository by absolute path `[MUST]` (corrects §13.2, §13.3; REPOS §13i)

**From the first host to build a repository it keeps** (AR-18c-1). §13.2 keyed every path a build writes
by *"the `repo_id` of the host's repository it builds"*. A `repo_id` is unique **within its publisher** (REPOS §2), and
a repository's identity is the absolute path of its record, `/{publisher}/app/repos/{repo_id}/`. A host holds
repositories at other peers' addresses as well as its own: one it keeps (keep §8.5's `repository` kind), or one a
teammate's peer follows into it. Two such repositories with one `repo_id` would share one build space, one reuse index
and one set of grants. **The key was true only of a host's own repositories, and collapses across publishers.**

### 15.1 The key is `{H}`, the versioned prefix's hash `[MUST]` (corrects 13.2)

**Every path 13.2 keys by `repo_id` is keyed by `{H}`**: the hex prefix hash `EXTENSION-REVISION` §3.1 defines, the
hash of the repository's **absolute** versioned prefix (REPOS §3.1.1). It is the `{H}` a repository's refs are already
read under (REPOS §3.2).

| what | path |
|---|---|
| the record of a build in progress | `app/builds/{H}/started/{id}` |
| the plan · the plan run | `app/builds/{H}/plans/{plan_hex}` · `app/builds/{H}/runs/{run_hex}` |
| each step's instance (WORKLOAD 23.1, `{H}` as the group) | `host/workload/{H}/{step}` |
| the index by input (WORKLOAD 23.4) | `app/builds/{H}/inputs/` |

- **`{H}` is where a build is filed, never what is compared.** It hashes the absolute prefix, `/{publisher}/{prefix}`, so it names *one publisher's claim*: two people who each name a repository `hello-world` hold two claims, two prefixes and two `{H}`, and one host files their builds apart. **Whether the two are one project is answered by their content**, never by the key: a trie is hashed under prefix-relative keys with no peer in them (`EXTENSION-TREE` §3.1), a version carries no location (`EXTENSION-REVISION` §2.1), and two claims that share versions are in agreement where they share them (§6.3's four answers). A run is keyed by its input `bundle`, a content hash (WORKLOAD 23.2), so two claims at one version hand a builder the same input under two filings.
- **One tree has one `{H}` at every peer that holds it**, because it is held at its author's address (keep §8.5;
  REPOS §13i.2). Two publishers' repositories have two prefixes, so two `{H}`. **A fork is an import into another
  prefix** (REPOS §4.3), so its `{H}` is its own and 13.4's *"the fork's builds are the fork's"* holds unchanged.
- **Nothing here is new.** `{H}` is how `EXTENSION-REVISION` already names a versioned prefix's state
  (`system/revision/{H}/…`); a build is one more thing kept beside a versioned prefix, keyed the same way.
- **13.2's `offered` refusal is withdrawn.** A hex `{H}` is never `offered` (WORKLOAD 23.1), so no repository is
  refused for its id, and REPOS 13h.2's addition is withdrawn with it (REPOS 13i.1).

### 15.2 `build` names its repository by absolute path `[MUST]` (corrects §9.2's `repository`; answers AR-18c-1)

**`repository` is the absolute path of the repository's record**, `/{publisher}/app/repos/{repo_id}`. The host reads the
record there, at whichever peer's address it is held, and its declared `prefix` (REPOS §3.1.1); the door (§12.1, 13.2)
reads that prefix. A peer-relative path is the host's own repository, as every path is canonicalized on input (core §1.4, §5.4 `canonicalize`).

- **No `publisher` parameter.** A path that names its peer already says whose repository it is (absolute paths at every
  layer). A second field naming the same peer would be two statements of one fact, and could disagree.
- **A host builds any repository it holds, by the same operation.** There is no *someone else's repository* case: a
  repository is a versioned tree at an address, and the host reads it under the caller's grants (13.2's door), wherever
  it is.

### 15.3 What a grant writer gives (reads 13.3)

13.3's bundles read with **R as `{H}`**: `app/builds/{H}/*`, `host/workload/{H}/*`, `host/workload-log/{H}/*`, and the
repository's versioned prefix at its absolute path. A deployment that manages them with `EXTENSION-ROLE` uses `{H}` as
the role's context. **The *read R* row for the repository itself names the absolute prefix**, so one host's grants over
two publishers' repositories never cover each other.

### 15.4 Rows

| row | requirement |
|---|---|
| `BF-20` | one host holds two repositories with one `repo_id` at two publishers' addresses, and peer A holds *build* over the first's `{H}` only. A builds each: the first ends `ended`, the second is refused at the door; nothing of the first's build is under the second's `{H}`, and no run of one is `reused` by the other. **Mutation:** a build keyed by `repo_id` (the second build finds the first's runs) |
| `BF-21` | `build` with `repository` naming a repository held at another peer's address (kept, §8.5 of the keep draft): the host reads the record and prefix there, and the build ends `ended` with nothing written in the publisher's namespace. **Mutation:** the record read at the host's own address (`404`) |

`BF-18` reads *`{H}` of R* and *`{H}` of S* for *R* and *S*.

### 15.5 Corrections to the body

| where | before | now |
|---|---|---|
| §9.2, `repository` | a repository | the absolute path of its record (15.2) |
| 13.2, every path | `{repo_id}` | `{H}` (15.1) |
| 13.2, *`build` is admitted over* | `app/builds/{repo_id}/*`, and a `repo_id` of `offered` refused | `app/builds/{H}/*`; nothing refused for its id |
| 13.3 | R, a repository's id | `{H}`, and the repository's prefix at its absolute path |
| REPOS §7, *what it hands back* | `app/builds/{repo_id}/inputs/…` | `app/builds/{H}/inputs/…` (REPOS 13i.1) |

**Realization (Amendment 6).** Rests on `EXTENSION-REVISION` §3.1 (`{H}`) · REPOS §2, §3.1.1, §3.2, §4.3 · the keep
draft §8.5 · WORKLOAD 23.1 (a group is any segment but its reserved names) · core §1.4 and §5.4 `canonicalize` (a peer-relative path is the local peer's; an absolute one passes through).
**Re-keys every path a build writes, and adds no operation, record or field**; a proposed field (`publisher`) is not
taken.

## §16 Amendment 7 — 2026-12-19: `build`'s resource is its record's path, and the record does not restate where it is filed `[MUST]` (reads §11.1, 13.2, 15.1)

**From the first host to build Amendment 6** (AR-18k-2). It made two choices the text left open.

### 16.1 The call's resource is the record's own path `[MUST]`

13.2 admits `build` *"over `app/builds/{H}/*`"* and does not say which path the call names. **The resource of a `build`
call is the path of the record it starts or finds, `app/builds/{H}/started/{id}`**, with `id` derived from the caller
and its `key` (§11.1). So the core's path check (`ENTITY-CORE-PROTOCOL` §6.3) judges every `build` against the one
repository it builds, and a grant over one `{H}` never admits a build of another. `BF-20`'s refusal at the door holds
by that check alone.

### 16.2 No `subject` field `[MUST]`

The record is read at its path, and its path names `{H}`. A field carrying `{H}` again would be two statements of one
fact that could disagree, which is 15.2's reason for taking no `publisher` field. And `{H}` is where a build is
filed, never what is compared (15.1): a run is identified by its content, and its filing belongs to its path, not
its bytes. **The record carries no field naming its `{H}`.** If a reader ever needs the repository a build was asked
for, the field to add is `repository`, the absolute path 15.2 names, proposed by amendment.

**Realization (Amendment 7).** Rests on core §6.3 (the path check) · §11.1 · 13.2, 15.1, 15.2 here. **Adds no
operation, record or field, and does not take one.**

## §17 Amendment 8 — 2026-12-23: a pin beside `paths` names the tree of those paths; a plan is computed with no step run; a failure stops only what depends on it; a build may name its steps; which outputs ship is not the build file's `[MUST]` (reads §2, §3, §4, §5, §6, 9.2, 9.3)

**From the first host's review of its own build against §3–§6**, before it builds them, and **its two asks on §2**
(BA-23k-1, BA-23k-2), made when one file came to hold a build for each of two platforms. Each answers a question the
text left open or answered in a way a second host would not reproduce.

### 17.0 Read against other build systems

What this convention takes, and from where. **The goal is the record**: what each build was made from, what it ran
and what it made. A reproducible output is not required (SLSA does not require one either). Where outputs agree,
that is evidence (PACKAGE A4).

| this convention | elsewhere |
|---|---|
| a pin names a commit and the files' hash, checked together (§3, 17.1) | a Nix `flake.lock` entry: `rev` and `narHash`; a SLSA `resolvedDependencies` entry: `uri` and `digest`, `gitCommit` among them |
| a fetch step's statement names what it fetched, and a mismatch fails it (§4) | a Nix fixed-output derivation; a lockfile's integrity digests; a `SHA256SUMS` check |
| a failure stops only the steps that depend on it (17.3) | Bazel `--keep_going`; make `-k`; a CI matrix without fail-fast |
| a build may name its steps, and builds them with what they read (17.4) | a Bazel target; a make target; `nix build .#name` |
| the request is recorded, and so is what it resolved to (17.2, 17.4) | SLSA `externalParameters` and `resolvedDependencies` |
| which outputs ship is the publisher's, in a signed index (17.5, PACKAGE A8) | a release's assets, uploaded by name; a Debian `.changes` file |

### 17.1 Beside `paths`, every pin names the tree the step is handed `[MUST]` (reads §3)

§3 says `tree` names *"exactly the files the step is handed"*, and that `paths` hands *"only those paths of the
version, as a tree of its own"*. It does not say what `version` and `commit` resolve to beside `paths`.

- **With `paths`, `tree` is the bundle name of the tree of those paths** (PACKAGE §3), and `version` and `commit` are
  each resolved to that same tree before they are compared. A version and a tree agree when the version holds those
  files at those paths, whatever else it holds.
- **A pin normally carries `commit` and `tree` together**: the commit says where the files came from, the tree says
  what they are, and the press checks that the two agree (§3). A Nix lock entry carries `rev` and `narHash` for the
  same reason. A repository released as a history of its own has commits of its own, so a build of the release pins
  the release's commit, and the tree is checked against it.

### 17.2 The plan holds what the file pins, and names what a step makes by that step `[MUST]` (reads §5, §6)

§6 had a plan carry each input's `repository`, `version` and `commit` *"beside it as provenance"*, and a step-built
environment as `{step, output, digest}`. Both break `BF-10`.

- **Provenance is the plan run's.** Under `BF-3`, two hosts satisfy one `tree` from two different versions. A plan
  that recorded the version each resolved would have two hashes for one file at one set of pins. **The plan holds
  each input as `{tree}`, with exactly the labels the file wrote beside it. The version a host resolved a pin from is
  recorded in that host's plan run.** An input the file leaves unpinned (§3, *given none*) is in the plan as the
  `{tree}` the press took, so pressing that plan elsewhere presses by tree.
- **What a step makes is named by the step.** §5 lets `oci` be omitted when the layout's index lists one manifest, so
  the digest is known only after the image step has run, and only reproduces if the image builds to the same bytes.
  **The plan names a step-built environment as `{step, output}`, with `oci` exactly when the file gives it**, as §6
  already names an input that is another step's output. Each step's stack hash in the plan is taken over the stack
  as the file writes it, with such an environment as that reference. **The manifest digest a run used is the run's
  fact** (§5 item 4), and the plan run records it.
- **So a plan, and its hash, is computed from the file and its pinned inputs alone**: read, resolved and hashed, with
  no step run and no runner. This is what PACKAGE A3-3 takes a plan to be (*the key computable before the run, its
  parts named*). A plan names what is given by its content and what is made by the step that makes it.

### 17.3 A failure stops the steps that depend on it, and no other `[MUST]` (reads §2, §4, 9.3; BA-23k-1)

§2 said *"a failure stops the press"*. So in a file that builds two platforms, one platform's failure left the other
never tried, and a failure in one made a finished build of the other read as failed. **The rule is Bazel's
`--keep_going`: build every step whose inputs were built.**

- **A step that fails stops every step that reads its output, directly or through another step. Every other step
  runs** (or is `reused` or `obtained`), in dependency order as §2 says. A step not run because an input failed is
  recorded **`not-run`**, naming that input's step, in the build record (9.3) and the plan run (§6).
- **The build ends `failed` when any step failed**, naming each one. Every other step's state stands, and each run
  stands for a later build (§2's reuse).
- **A stale statement stops the steps that depend on its step, and no other** (reads §4's *"the press stops after
  it"*): its step's run stands, its dependents are `not-run`, and the build ends `failed` naming the statement the
  step would now carry.
- **Which steps run at once is the host's.** The record names each step's state by name, never by the order it ran in.

### 17.4 A build may name its steps `[MUST]` (reads 9.2, 11.1, §6; BA-23k-2)

A repository that builds one desktop app for two platforms needs *build the one for this platform* as an operation,
with a record of its own.

- **`build` takes an optional `steps`, a list of step names.** Given it, the build runs those steps and every step
  they read, directly or through another step, and no other. Absent, it runs every step. A name that is no step of
  the file is refused at the call, naming it, with nothing written (as 9.2 refuses a file that does not check).
- **The plan is the plan of what is built: the steps asked and the steps they read**, as a Bazel target, a make
  target or `nix build .#name` builds the target and what it needs. Its entry for each step is the one a plan of the
  whole file holds. **The steps asked are recorded as the request**, in the build record (9.3) and the plan run, as
  SLSA provenance records a build's `externalParameters`.
  So **only those steps' pins are resolved**: a build of one platform's steps is never refused for an input only
  another platform reads. Each step's request, and so its reuse and its agreement with other builders, is unchanged
  by which steps were asked (PACKAGE §2.5).
- **No grant is added.** A build of named steps is admitted by the grant that admits `build` (16.1), and the door
  (13.2) reads what the steps it will run need, so a caller whose allowances cover one platform's steps can build them.
- **`steps` is a parameter of the call**, so 9.2's rule holds as written: a repeat of a `key` with other `steps` is
  refused. It is compared as a set.
- **One build per target** (D4a), its steps in as many files as the repository wants (D3a). The steps two platforms
  share (the source, a library, a toolchain) are named once, addressed by label, and run once for both.

### 17.5 Which outputs ship is a publisher's act, and the build file does not say `[MUST]`

- **Neither the build file nor a press designates a release's downloads, and no reader of this convention's records
  infers them from the steps**: not as the step no other step consumes, nor as any other shape of the graph. An
  output another step consumes may ship, and a step nothing consumes may be a check. Every output is evidence (PACKAGE
  A4-1). **Which of them a peer ships as a release is that peer's act** (PACKAGE A4-4), and its form is PACKAGE §5's
  release index, which names each download by its build record's name (PACKAGE A8).
- **One release may name outputs of several steps**, such as one per platform, from one build or from several (17.4).
  A build file needs no step that only gathers them.

### 17.6 Rows

| row | requirement |
|---|---|
| `BF-22` | an input pinned by `tree` with `paths`, on two hosts each holding another version of that repository with the same files at those paths and different files elsewhere: both press, to one plan hash, and each plan run names the version it resolved. **Mutation:** the resolved version in the plan (two hashes); the tree compared over the whole version (the second host refuses) |
| `BF-23` | `app`'s environment is `image`'s layout, with no `oci`: the plan and its hash are printed before any step runs, and after the press the plan run names the manifest digest. **Mutation:** the digest in the plan (no plan until `image` has run) |
| `BF-24` | a file with two steps that no step consumes, and a release index naming one output of each: a reader of the records takes exactly those two as the release. **Mutation:** the release taken from the steps (refused for two final steps, or a check's output shipped) |
| `BF-25` | a file of two chains, `deps` → `app` and `deps-windows` → `windows`, where `deps` fails: `deps-windows` and `windows` run and end `ran`, `app` is `not-run` naming `deps`, and the build ends `failed` naming `deps`. A second build after `deps` is fixed reuses `deps-windows` and `windows`. **Mutation:** the walk stops at the first failure (`windows` never runs, or runs only in one walk order) |
| `BF-26` | that file built with `steps = ["windows"]` on a host holding no input that only `deps` or `app` reads: only `deps-windows` and `windows` run; the plan holds exactly those two, each entry equal to the whole file's plan's entry for that step, and the build record and plan run name `steps = ["windows"]` as asked. A repeat of the key with `steps = ["app"]` is refused; `steps = ["nope"]` is refused naming it, with nothing written. **Mutation:** the plan taken over the whole file (refused for the input it lacks), or the asked steps written into the plan (one step set, two plan hashes) |

`BF-10` reads *pressed on two hosts, or computed on two hosts with no step run*.

### 17.7 Corrections to the body

| where | before | now |
|---|---|---|
| §6, what a plan holds | each input as `{tree}`, *with `repository`, `version` and `commit` beside it as provenance* | `{tree}` with the labels the file wrote; the version each host resolved is in its plan run (17.2) |
| §6, what a plan holds | the environment *as `{step, output, digest}`* | as `{step, output}`, with `oci` when the file gives it (17.2) |
| §6, what a plan holds | per step by name, every step | every step the build runs: the steps asked and what they read (17.4) |
| §2 | *A failure stops the press* | a failure stops the steps that depend on it (17.3) |
| §4 | *the press stops after it* | the steps that depend on it are `not-run` (17.3) |
| 9.3, per step | `pending` · `running` · `ran` · `reused` · `obtained` · `failed` | and `not-run`, naming the failed input's step (17.3) |
| 9.2 / 11.1, params | `repository`, `version`, `key` | and `steps`, optional (17.4) |

**Realization (Amendment 8).** Rests on §2, §3, §4, §5, §6, 9.2, 9.3, 11.1 here · PACKAGE §2.5, §3, §5, A3-3, A4-1,
A4-4, A8 · FILE-BUNDLE §2.2. **Moves two fields from the plan to the plan run, adds one optional parameter to `build`
(`steps`) and one step state (`not-run`), and adds no operation or record.**
