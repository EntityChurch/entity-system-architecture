# PROPOSAL — `APP-CONVENTION-BUILD-FILE`: a repository names its build as steps, a press resolves it to a plan by content, and a pin names what it was made from

**Status:** DRAFT 1 — 2026-12-16. **Amendment 3 — 2026-12-17 (§11): the operation is `build`; each step is dispatched armed with the caller's kept capability, so `apply` reads the caller's own entries; what presenting a capability to `build` hands over, and what it never does.** **Amendment 2 — 2026-12-17 (§10): every step runs on the caller's own capability, kept by the host and re-checked at each step; no token is delegated.** **Amendment 1 — 2026-12-17 (§9): the host walks a press, `press` is the one operation that asks it to, and each step is applied under a capability the caller delegates.** **A prototype specification: build against it.** It records the format the first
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

