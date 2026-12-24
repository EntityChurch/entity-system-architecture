# PROPOSAL — `APP-CONVENTION-BUILD-FILE`: a repository names its build as steps, a press resolves it to a plan by content, and a pin names what it was made from

**Status:** DRAFT 1 — 2026-12-16. **Amendment 7 — 2026-12-19 (§16): `build`'s resource is its record's own path, so a grant over one `{H}` admits only that repository's builds; the record carries no field naming its `{H}`.** **Amendment 6 — 2026-12-18 (§15): a build is keyed by `{H}`, the hash of the versioned prefix it builds (EXTENSION-REVISION §3.1), never by `repo_id`, which is unique only within its publisher; `build` names its repository by absolute path, so a host builds any repository it holds by one operation; no `publisher` field.** **Correction — 2026-12-18 (§14): keeping a caller's capability is no core question (B-593 withdrawn); the permission system is the peer's and time is the token's; a build on every new head composes subscription, continuation and inbox, and is a guide's to show.** **Amendment 5 — 2026-12-18 (§13): a build lives under its repository: every record, step instance, log, output and the reuse index is keyed by `repo_id`, inputs are admitted at the repository version or the earlier run's output (WORKLOAD 23), and *read R* / *build R* are two bundles of grants over R's paths, which `EXTENSION-ROLE` issues per repository; a standing build trigger is the one hole (B-593).** **Amendment 4 — 2026-12-18 (§12): the door reads the held bundle the supervisor binds, not only the version; the held-prefix read is the build caller's, and what it hands over is B-578's; a step's output is never readable through the record naming its run; a restart adds no authority question.** **Amendment 3 — 2026-12-17 (§11): the operation is `build`; each step is dispatched armed with the caller's kept capability, so `apply` reads the caller's own entries; what presenting a capability to `build` hands over, and what it never does.** **Amendment 2 — 2026-12-17 (§10): every step runs on the caller's own capability, kept by the host and re-checked at each step; no token is delegated.** **Amendment 1 — 2026-12-17 (§9): the host walks a press, `press` is the one operation that asks it to, and each step is applied under a capability the caller delegates.** **A prototype specification: build against it.** It records the format the first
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
**Terms:** statement — a step's record, in the build file, of the content its outputs were made from and the content they are (§4)
**Configuration space:**
- **Added:** the build file's author chooses the steps, which are given the network, each input's pin, and each
  statement. A host that presses chooses whether to obtain a stated output from its holders before running the step (§4).
- **Unchanged:** reach is admitted by the grant writer's `allowances.reach` (WORKLOAD §20).

**Intake:** the first host's build of its own release through a two-step build file, and the five gaps it met doing
that; and an existing builder's model of a *spec*, a *pin* and a *plan* (`build-plan/3`, and its statement of
`entity-build-plan` under PACKAGE A3-3), which this draft is read against.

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
commit  = "680d2eb9"     # a git commit: a label, resolved through the repository's import record; never a pin alone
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
  neither is available, the step runs. **An output that differs from the statement fails the step**, naming both names.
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
