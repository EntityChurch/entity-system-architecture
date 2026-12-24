# EXPLORATION — Nix needs a language for its package set. A build here is data over content names, and compute walks the plan but never runs a step

**Kind:** exploration — a design-space study. **Authority:** none; the specifications govern.
**Date:** 2026-12-23.

**The questions.** Two, asked together. ① *Shouldn't a build just be a compute graph?* The system already has a
deterministic evaluator over a content-addressed graph (`EXTENSION-COMPUTE`), and a build file resolves to a plan that
is a graph of steps. ② *What is Nix doing that requires it to be bound up the way it is, and does a build here get the
same properties without it?* Nix couples a store layout, a builder and a language; the build file here is plain data
with no evaluation.

**Read with.** Two earlier studies answer neighbouring questions and are not repeated here:
`EXPLORATION-NIX-FUSES-FOUR-THINGS-INTO-ONE-PATH-PULLED-APART-RUNTIME-BINDING-IS-A-STACK-WITH-ITS-INPUTS-BOUND-BY-CONTENT-AND-A-BUILDER-OF-OUR-OWN-CAN-START-FROM-THE-SAME-SEED`
(how a program runs against exactly the libraries it was built with, and what one Nix store path does) and
`EXPLORATION-WHY-THE-COMPUTE-MODEL-FEELS-DIFFERENT-INFORMATION-BEFORE-COMPUTATION-THE-EIGHT-CELL-MAP-AND-THE-FOURTH-EXECUTION-MODEL`
§6 (where Nix sits among systems built from identity, locality and authority). The build design read here is
`PROPOSAL-APP-CONVENTION-BUILD-FILE-A-REPOSITORY-NAMES-ITS-BUILD-AS-STEPS-AND-A-PRESS-RESOLVES-IT-TO-A-PLAN-BY-CONTENT`
(*BUILD-FILE*), DRAFT 3, and the walk of a plan is
`PROPOSAL-SYSTEM-SCHEDULING-A-JOB-IS-PLACED-BY-COMPOSITION-AND-A-PLAN-RUNS-AS-JOBS` (*SCHEDULING*) §4.

---

## §0 The result

1. **Nix is three things, and only one of them needs a language.** A naming model (the store path), a sealed builder
   (the sandbox, with fetches split out), and a package set written as one large program (nixpkgs). The language exists
   for the third: a package set of that size is parameterized, overridden and composed, and that takes functions.
   The naming model and the builder need no language at all.
2. **The coupling comes from the naming model having no home underneath it.** An operating system finds files by path
   and names nothing by content, so Nix writes content-derived names into the paths, and the paths into the programs'
   bytes. Everything that makes Nix hard to mix with other software follows from that (the companion study's §1).
3. **Here the naming model is the substrate, not the build tool's.** Every input, output, image and plan is named by
   its bytes before the build layer says anything. So the build layer carries only the sealed builder and a record,
   and **it can be data** because it has no package set to compute.
4. **The properties carry over, and three are added.** Exact inputs, side-by-side versions, reuse keyed by content and
   early cutoff all hold. Added: a record of who built what and who agrees, mixing build systems joined by content, and
   grants over who may build and read. One Nix property is not supplied by the build layer: the exact runtime closure
   of a program, which the companion study supplies by a different road (a stack with its inputs bound by content).
5. **A build is not a compute graph, but compute has three places in it.** A step cannot be a compute node: a node
   that dispatches an operation is impure, so never memoized; evaluation is bounded and synchronous, and a job is
   neither; compute requires one result everywhere, and a build requires none. Compute fits **under the walk** (which
   steps are ready, with which inputs: pure, recomputable), **as a build system** (a step whose request is a program's
   hash, reproducible by construction), and **as a front end** (a program that emits a plan).

## §1 What Nix is, taken apart

| part | what it does | why it is shaped this way |
|---|---|---|
| **naming** | every build output lives at a path whose hash commits to every input of its request; two requests, two paths, so versions never collide | the operating system looks up files by path. The path is the only place a content-derived name can go that every loader will read |
| **builder** | a build runs with no network and sees only its declared inputs; a download is a separate *fixed-output* request whose result is checked against a stated hash | a sealed build is what lets a request's hash stand for its output |
| **package set and language** | nixpkgs is one lazily evaluated, purely functional program: functions over packages, overrides, overlays. Evaluating it yields derivations, the requests, before anything is built | a package set of that size must change one input (a C library, a compiler flag) and have every dependent follow. That is a program, and a program needs a language |

**Evaluation before building is the language's whole job.** Nix knows every request, and so every output path,
before any build runs (BUILD-FILE's field review, `REVIEW-2026-12-23-THE-BUILD-LAYER-READ-AGAINST-THE-FIELD-QUESTION-BY-QUESTION-AND-WHAT-THE-BUILD-FILE-GETS-RIGHT-WRONG-AND-OMITS`
Q6). That is what makes a binary cache work: a client computes the path and asks whether anyone holds it.

**Where the coupling comes from.** The naming part has no support beneath it, so Nix carries it into everything
above: store paths are written into binaries and scripts, a program's runtime dependencies are found by scanning its
bytes for those hashes, and a store cannot move to another prefix without rebuilding. The companion study traces each
cost (a fixed prefix, the rebuild cascade, a scanned closure, no relocation) to that one fusion. **None of it is
required by the language, and none of it is required by the builder.** Bazel has a sealed builder and content-keyed
reuse with no store path in any output.

## §2 Each part, here

| Nix's part | here | home |
|---|---|---|
| naming | **the substrate.** Every file, tree, image and record is named by its bytes and held once, whoever produced it. Two versions are two names; nothing global collides | `EXTENSION-CONTENT`; BUILD-FILE D2, D6 |
| builder | a step lowers to jobs. **A job that reaches the network is a fetch** and its outputs are named by content before anything reads them; **the job that builds has no reach** and reads only named mounts | BUILD-FILE D5 item 2, D7 |
| reuse and early cutoff | a step is reused when its request and its inputs' content names equal a run that succeeded, so an upstream change that yields identical bytes rebuilds nothing below it | BUILD-FILE D4b |
| request known before building | the plan is computed from the file and the pinned inputs with no step run; its hash is the same on every host that reads one file at one set of pins | BUILD-FILE D4, D4b |
| package set | **not this layer's.** A package set (nixpkgs, a Guix channel, a lockfile) is an input, pinned by content like any other. The layer never chooses versions | BUILD-FILE D2 |
| language | **none.** The build file is data; nothing in it is evaluated | BUILD-FILE D3 |
| runtime closure | not the build layer's. A program runs against exactly its inputs when it runs in a stack whose mounts are bound by content; two pieces of that are not yet drafted | the companion study §4 |

**So the build file can be data because the two things that forced Nix's design are elsewhere.** Content naming
is the substrate's. The package set is someone else's, pinned. What is left to describe is a set of steps, their
environments and their inputs, and that is data.

**A Nix build is one step of a plan, not a rival to it.** A `nix` step lowers to a fetching job that evaluates the
recipe and writes the derivation, and a sealed job that builds it; its record is keyed by the derivation, so it
agrees with a Nix-native build of the same derivation (BUILD-FILE D5). The plan sits one level above derivations,
closer to BuildKit's intermediate graph, or to a CI pipeline, than to nixpkgs.

## §3 What is added, and why: identity, locality, authority

The compute-model study's §6 reads systems by which of three properties they add to plain computation: **identity**
(things named by content), **locality** (separate spaces whose contents can be shown to match) and **authority**
(access granted by capability). It places Nix and other content-addressed build systems at identity alone, and this
system at all three. *That map is a conjecture of the paper corpus it is drawn from, stated without proof.* Read
against a build, each added property is a concrete feature:

| property | what it gives a build | where it is |
|---|---|---|
| **identity** | exact inputs, side by side versions, reuse by content: what Nix has | §2 |
| **locality** | a build moves between machines as content, checked on arrival. **Every output has a record per builder, counted by party**, so two independent builds that agree are visible as agreement and two that disagree are both kept. A cache is transport, never authority | PACKAGE §2.4, §2.5, A4; BUILD-FILE D7 |
| **authority** | who may build a repository, read its builds, or run a step is a grant over that repository's paths; each step runs on the caller's own capability, re-checked | BUILD-FILE Am. 2–7 |

**Nix's trust is one signature on a cache.** A client trusts whoever signed the path it fetched. Whether a second
party built the same bytes is outside the model, which is why rebuild comparison (`nix build --check`,
`guix challenge`) and independent verification projects sit beside it rather than in it. Here a second party's build
is one more record under the same key (BUILD-FILE D7 layer 4).

**Mixing build systems is a consequence of identity being below the build tools.** One plan can chain a container
step, a Guix step and a Nix step, joined by content (BUILD-FILE D6). Neither Nix nor Guix can name the other's
outputs; a substrate that names everything by bytes can.

## §4 Is a build a compute graph?

### 4.1 Why a step is not a compute node

The direct mapping is: each step a compute node whose handler-mode `compute/apply` dispatches the job, the plan a
graph of such nodes, a press an evaluation. It fails on three independent grounds.

| ground | compute | a build step |
|---|---|---|
| **caching** | a handler-mode `apply` is impure (`EXTENSION-COMPUTE` §6.1) and an impure expression **MUST NOT** be memoized (§4.6) | the step's reuse is its own rule (BUILD-FILE D4b), so compute's memo would contribute nothing |
| **time** | evaluation is a synchronous call bounded by an operation budget and a depth (§5) | a job runs for minutes or hours and reports back later, through a delivery and a join (SCHEDULING §2, §4.1) |
| **determinism** | a pure expression **MUST** give the same result on every peer (§8.1) | a build **requires no deterministic output**; two outputs under one key are evidence, both kept (BUILD-FILE D2, D7) |

**The two caches have the same shape and opposite meanings.** Compute's memo maps `(expression_hash, scope_hash)` to
one result (§4.6). The build's reuse key maps a request and its inputs' content names to runs (D4b). Both are keyed
on content. But the memo is sound only because the result **must** be one value, while the reuse key finds records
that **may** disagree, and the disagreement is what a second builder exists to show. Folding one into the other would
either weaken compute's guarantee or make a build claim a determinism it does not have.

### 4.2 Where compute does fit

**① Under the walk.** Which steps are ready, and with which inputs, is a pure function of the plan and the outputs
chosen so far. SCHEDULING S6 and §4.3 already make it a compute program whose output is the set of jobs due, with
effects declared, never performed (`PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` §3), and a driver that places and applies
them. Anyone holding the plan and the plan run can evaluate the same program and check that every job dispatched was
due, with exactly those inputs. Placement is not recomputable and is recorded as a fact. **This is Nix's split
between pure evaluation and effectful building, moved:** in Nix the pure part produces the graph; here the graph is
data and the pure part decides how to walk it. BUILD-FILE Am. 1 §9.1 takes the walk in the **host-managed** model of
COMPUTE-PROGRAM §4a (the walk is host code); the compute-program form remains available beside it.

**② As a build system.** BUILD-FILE D5 admits a build system by a statement: its request format, how a step lowers to
jobs, how the request is derived. A `compute` substrate would be the one whose request is a program's content hash,
and whose second witness is a recomputation rather than a second run, as compute's alternate-engine admission already
reads agreement (`EXTENSION-COMPUTE` §11.1). It is reproducible by construction. The software supply chain register's
reading that **entity-native content has no build** applies: such a step is evaluation, not compilation. No
statement for it is written.

**③ As a front end.** BUILD-FILE D1 admits several front ends that each resolve to a plan. A compute program that
emits a plan is one such front end. See §5.

## §5 Data or a language

**A data file is readable by anyone and evaluates to nothing surprising.** That is its value, and it is the reason
Nix's learning curve is not inherited. Its limit is repetition: forty near-identical steps cannot share a function.
The design meets that pressure twice without a language: a step may declare a **matrix**, expanded before the plan is
computed (BUILD-FILE D3b), and a build may be written across **several files** (D3a).

**When that is not enough, the answer is a front end, not a language in the file.** The field's precedent is
BuildKit, where a Dockerfile and other front ends compile to one intermediate graph, and Bazel, whose rules are
written in a restricted language, Starlark, that produces a fixed action graph *(established knowledge)*. The
property that makes front ends interchangeable here is already stated: **the plan's hash is taken over the plan's
bytes** (BUILD-FILE D4b), so two front ends that produce one plan produce one build, and no host needs to run a front
end to check a record.

**The contrast with Nix is exact.** In Nix the request's hash comes out of evaluating the language, so the language
is part of what every party must agree on. Here the request's hash comes out of the plan, so the language, if any, is
a convenience above the meeting point and never part of it.

## §6 What this does not establish

- **No `compute` substrate is stated**, and no plan walk has been run as a compute program; §4.2 ① and ② are readings
  of drafts, not measurements.
- **The identity, locality and authority map is the paper corpus's conjecture**, unproved there; §3 uses it as a lens.
- **The runtime-closure property rests on two undrafted pieces** (the companion study §4, §12).
- **Nix facts not cited to the companion study's references are established knowledge**, not re-read for this study:
  lazy evaluation, overrides and overlays, Bazel's Starlark.
- **Not read for this study:** `EXTENSION-COMPUTE` §7 in full (reactive mode) and
  `PROPOSAL-COMPUTE-BUDGET-PREEMPTION`, which would bear on whether a long-running walk fits inside compute's budget
  model.

## References

- E. Dolstra, *The Purely Functional Software Deployment Model*, PhD thesis, 2006 — https://edolstra.github.io/pubs/phd-thesis.pdf
- Nix manual — https://nix.dev/manual/nix/latest/ · nixpkgs — https://github.com/NixOS/nixpkgs
- BuildKit — https://github.com/moby/buildkit · Bazel, Starlark — https://bazel.build/rules/language
- `EXTENSION-COMPUTE` §4.6, §5, §6.1, §8.1, §11.1 · `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` §3, §4a ·
  `PROPOSAL-SYSTEM-SCHEDULING-A-JOB-IS-PLACED-BY-COMPOSITION-AND-A-PLAN-RUNS-AS-JOBS` §4 ·
  `PROPOSAL-APP-CONVENTION-BUILD-FILE-A-REPOSITORY-NAMES-ITS-BUILD-AS-STEPS-AND-A-PRESS-RESOLVES-IT-TO-A-PLAN-BY-CONTENT`
  D1–D7, Am. 1 · `PROPOSAL-EXTENSION-PACKAGE` §2.4, §2.5, A4
