# EXPLORATION — what this method would be as a product: five layers, two postures, and where it does not pay

**Status:** Exploration. A design-space study. **Nothing here is a product commitment, a roadmap, or a
decision to build anything.** **Date:** 2026-11-21.

**Third in a set.** `EXPLORATION-CONVERGENT-SPECIFICATION-AND-THE-FOUR-CHANNELS-OF-INDEPENDENCE`
states the method; `EXPLORATION-THE-CONVERGENT-CORE-…` states what it can and cannot discover; this
one asks what it would be if it were a *thing other people could use*, and — more usefully — **where
it would not be worth using.**

**The question.** Several practices have been described separately: a specification validated by
independently built implementations, a reduction that asks what each mechanism actually requires, a
measurement stack with an explicit independence ledger, a repository-management layer, and a
contribution pipeline. **Taken together, do they constitute a development environment of a different
kind — and if so, what is its domain?**

**The short answer.** They constitute **five layers with one unifying invariant**, the invariant is
*the actor cannot reach the authoritative state directly*, and the method's real product claim is
narrower and more interesting than "a better IDE": ⭐ **it is a review-capacity technology.** It
converts a class of correctness question from *a human reading a diff* into *two independent
implementations disagreeing* — and review capacity, not authorship capacity, is the binding
constraint in 2026. **Its domain is specifications with more than one implementer and artifacts that
outlive their authors. Outside that, it is overhead, and §5 says so plainly.**

---

## §1 The invariant, because the layers are only coherent once it is stated

Every layer below, independently arrived at for its own reasons, enforces the same thing:

> ⭐ **The actor cannot reach the authoritative state directly. It can only propose, and what it
> proposes is checked by something it does not control.**

That sounds like ordinary access control. It is not, because of what "authoritative state" turns out
to mean in each layer — and because the mechanism is always **a constraint on an artifact or a
capability, never an instruction to the actor.** Five independent derivations of that one move have
now been observed in one ecosystem:

| the actor | must not reach | mechanism |
|---|---|---|
| a contributor | the canonical branch | **holds no credential that can write to anything public**; it can fork and propose, and the only path across is a local fail-closed gate |
| a conformance-suite author | the expected answers | ⭐ the **auto-injected operating guide carries no recorded result** — because the author cannot decline injected context, so the constraint has to live in the file |
| a second-lineage check | a published conformance number | the artifact **writes only to a scratch path and may not emit the report file** the publishing gates read |
| a coding agent | a denied operation | a **typed capability** at the operation boundary, not a text match on a command — *deny `deploy` and an actor who can edit policy writes `deploy2`* |
| any repository tool | history | **no force-push and no history rewrite, baked into the tool** rather than written in a rule |

**None of these was designed from the others.** They are five teams solving five problems and landing
on one shape, which is the strongest evidence available that the shape is load-bearing rather than
stylistic. ⚠ **And it is still a convention rather than a necessity** — consistency across
derivations shows the move is *useful*, not that a system must make it. The necessity argument, where
one exists, is per-layer.

---

## §2 The five layers

### Layer 1 — Workspace and composition: declared, content-addressed, reconciled

- **Composition is declared, not discovered.** A manifest names each repository and the branch it is
  expected to be on; the tool's job is to make reality match the declaration. **Isolation is by
  non-containment** — the managed repositories are not inside the managing one, so there is no
  submodule coupling and a fresh clone of the manager is just the manager.
- **The reconciler is idempotent and dry-run by default**: it reports what it sees and what it would
  do, and *the second run is a no-op.* That is a controller loop over repositories rather than a
  script, and it is why "what state is the fleet in" is a question with an answer.
- ⭐ **Coverage is equal by construction, not by two maintained lists.** The fleet-wide push
  *discovers* repositories the same way the status sweep does — so its coverage **equals** the
  sweep's, structurally. The alternative, two independently maintained inventories, is the single
  most common way a check goes quietly narrow.
- **Content addressing is what makes forking cheap.** Where a workspace is a prefix-scoped snapshot
  over one content store rather than a copied checkout, N parallel workspaces share by construction.
  ⚠ **With a real caveat**: on a substrate metered by object count rather than bytes, many small
  objects is the case that inverts — a dedup measurement must report **object count beside bytes** or
  it measures the half nobody doubted.

### Layer 2 — Process: roles as separated capability contexts, and the arc as a durable chain

- **A role is a context with its own credentials and no visibility into the other's.** The
  contribution and maintenance flows are kept *physically* separate — own config, own helpers, own
  diagnostics — so neither can read the other's material and either can relocate independently. **One
  person can run both; the contexts still cannot see each other.**
- **The gate is local and fail-closed**, and it runs before anything leaves: a leak audit, a
  conformance audit, and a build. The remote forge is where the proposal *lands*, not where it is
  first checked.
- ⭐ **The long-running arc is a durable-execution problem and should be named as one.** *Propose → N
  parties build independently → reports arrive → triage → fold* is a process with durable waits on
  external parties, a fan-in with a deadline, and an approval step. The industry primitives for this
  are established — journal every nondeterministic boundary, wait durably on a signal without
  holding compute, fan in with a completion policy — and a method that carries its arcs in hand-
  written status documents is running a journal with no runtime. ⚠ **Durable execution buys
  reproducibility and operational robustness; it does not establish semantic correctness.**

### Layer 3 — Evidence: the decision declares what can close it

This is the layer that does not exist in any product, and it is the one that makes the rest a method
rather than a toolchain.

**A decision is classified by what governs it** — mathematics (no design freedom) · design space
(real freedom) · the deployed world (no freedom, for a contingent reason) — and separately by how
many defensible designs the landscape holds. ⇒ **the classification selects the evidence that can
close it:** a derivation, an independent implementation, a landscape survey, or an exercise against
the real substrate. ⛔ **And one cell is a prohibition: where the external world decides, agreement
between independent implementations is not evidence at all** — they all inherit the same incomplete
model from the same text and agree, including under test, because the harness is built from that
model.

**The checkable form is small**: a declared field on the decision, and a gate that verifies the *kind*
of evidence cited matches it. **It verifies the kind, never the truth.**

### Layer 4 — Provenance: the chain a third party can verify

Deployed supply-chain standards bind an artifact to its build inputs and sign the result. What they do
not model is the development step itself — which session, which model, which tools, whether a person
reviewed it. ⇒ **source → agent run → commit → build → artifact, each link content-addressed, as one
chain anyone can check.** Two limits belong in it from the first line: **a record of what an agent did
is not evidence that it was right**, and **a run record is a disclosure** — it carries prompts, file
contents and reasoning, so redaction belongs at record time, before anything is written.

### Layer 5 — Communication: derived state, and the one thing nobody builds

- **What is open between two parties is derived from the record**, not from a hand-kept file — the
  documents exchanged are the log, and the open set is computed from them. **A hand-maintained index
  of obligations is a second source of truth that silently diverges.**
- **Delivery is instrumented**: a watermark per counterpart, a receipt row per item, and the explicit
  rule that *archived is not delivered* and *a record that someone owes something is not a delivery
  to them.*
- ⛔ **And the thing no coordination product has: an embargo.** Every mechanism in wide use optimizes
  delivery — faster, more complete, with a receipt. None has a concept of **a result that must not be
  delivered yet, because the recipient's ignorance is the measurement.** Hand someone the expected
  answer before they build and their agreement stops being evidence and becomes compliance; the two
  are indistinguishable afterwards. ⭐ **The mechanism already exists in a different domain** — the
  role separation in Layer 2 withholds *credentials* from a context that must not have them. An
  embargo is the same separation applied to *results*.

---

## §3 Two postures, one invariant — and this is the practical half

The method has to work for the way most projects actually operate, which is not the way it was
developed. Both postures are in use in the ecosystem this document comes from, and the useful finding
is that **they are not two methods.**

| | **internal-first** | **proposal-first (the common one)** |
|---|---|---|
| day-to-day work | private remotes, deliberately chaotic | a fork or a branch |
| what stops the actor | ⭐ **it holds no credential that can write to canonical** | ⭐ **the branch is protected and checks are required** |
| where the gate runs | **locally, fail-closed, before any push** | **remotely, on the forge, before merge** |
| who closes it | the gate | a reviewer, plus the gate |
| crossing is | a deliberate, audited step | a merge |

⇒ **Same invariant, two realizations: in one the actor cannot write, in the other the target cannot be
written. The checks are the same checks.** A product should express the invariant and let the posture
be configuration — and should expect a project to move between them, since a repository is typically
prepped once by the internal flow and then develops through the proposal flow forever.

### 3.1 ⭐ Why the proposal-first posture is where this method's value actually shows

**Because its bottleneck is now review, and the method is a review-capacity technology.** The 2026
evidence is consistent across independent sources **[3P, and several are vendor analyses]**:

- time-to-merge **up ~56%** in the year after coding-agent adoption across a 655-firm study, with PRs
  opened per worker-month up ~36% — **the delay is queue depth, not work**;
- agent-authored proposals waiting **5.3×** longer for reviewer pickup than unassisted ones, across
  ~8.1M pull requests; high-adoption teams merging ~98% more while review time rose ~91% and delivery
  improved ~10%;
- agent-authored changes carrying **~1.7× more issues** per proposal;
- ~**28%** of agent-authored proposals hitting merge conflicts in a large merge simulation, and the
  structural point that **two independently-passing changes can combine into a broken trunk**;
- ⛔ and the adaptation that matters most: when queues grow, **rigor is what gives** — one dataset
  reports ~31% more changes merging with **no review at all.**

**The field's own mitigations are capacity management**: tier the changes so mechanical ones
auto-merge and human reading is reserved for interfaces, authority, money and migrations; watch
*reviewer utilization* rather than change count, because beyond ~80% utilization queue wait grows
several times faster than the review itself takes.

⇒ **This method attacks the same constraint from the other side.** A divergence between two
independently built implementations is **a correctness signal about the specification that consumes no
human attention**, and it is a signal about the thing that matters — the shared meaning — rather than
about one diff. It does not replace review: it removes a class of question from review's queue and
tells you which questions must stay in it (design-space choices, and anything the external world
decides). ⭐ **And the rigor-collapse failure has a structural answer the field does not usually
reach for: a ratchet** — a published number that may only move one way, lowered by work and never by
editing it, with the build failing if it rises.

⚠ **Honest asymmetry, and it is the biggest risk in this document.** The posture most projects use is
the one this ecosystem exercises *least*. The internal-first flow is proven across a release; the
proposal-first pipeline is **built and lightly exercised.** A product recommending it would be
recommending its own least-tested path.

---

## §4 If it were a product, what kind — and the scoping rule that applies

The established vocabulary for this category is **platform engineering**, and three of its findings
apply directly.

**The portal is not the platform.** The interface — a catalog, a UI, a window manager — is the part
most visible and least load-bearing. A platform is the provisioning interfaces, the templates, the
automation and the guardrails behind it; a catalog with none of that behind it is *a catalog with no
inventory*. **A platform does not require a portal at all.** ⇒ The window is a product in its own
right, differentiated by taste, and it is **not** where this method's substance is.

⭐ **The golden path must be easy, not mandatory.** The field's rule is *maximize paths, minimize
gates*: mandate without an escape hatch and teams route around it, and a platform routed around is an
expensive catalog nobody trusts. ⚠ **This is the sharpest criticism available of the method as
described**, because it is gate-heavy — roughly twenty checks and a long table of triggers. **The
defence is a real distinction and it has to be held to:** these gates constrain *what may be
asserted*, not *what may be built*. A disclosure that records an uncovered requirement is not a block;
a precondition that forbids every change until coverage exists is — and the second was considered and
rejected in this ecosystem for exactly that reason, because *a condition that cannot be met is not a
strict gate, it is an unenforced one.* **A product version that forgot the distinction would be all
gates and no paths.**

**Scope absurdly small: exactly one golden path.** The field's advice is to pick the single most
common, most painful journey and resist five. ⇒ **For this method the one path is unambiguous:**

> **propose a normative change → have it built independently by two parties → triage the divergence
> as specification gap, implementation bug, or check bug → fold once it is validated.**

Everything else — packaging, hosting, application conventions, the editor — is **not** that path.
Note that a known gap sits beside it: in the ecosystem described here, packaging and distribution is
the one pipeline decided and never built, and **it is not on the golden path either.**

**And platform-as-a-product means the obligations that come with it:** versioning, a changelog, a
deprecation path per component, and the acceptance that *a golden path is never done.*

---

## §5 ⛔ Where this does not pay — the most useful section

**A method stated without its domain is advertising.** This one has a narrow one.

**It pays when all four hold:**
1. **There is a specification worth writing** — a contract between parties who cannot coordinate
   continuously.
2. **There will be more than one implementation**, by parties who do not share a code base. One
   implementation means divergence is unavailable and Layer 3 collapses to a derivation.
3. **The artifact outlives its authors**, so an ambiguity resolved once pays forever and the
   compounding in the method's favour actually accrues.
4. **A wrong invariant is expensive** — wire formats, authority models, storage layouts, anything
   with an installed base.

**It is marginal when:** there is one product and one team, but the interfaces are long-lived; here
Layers 1, 2 and 4 pay on their own and Layer 3 is theatre.

⛔ **It does not pay, and is actively harmful, when:**
- **The code is short-lived or exploratory.** The method's cost is coordination, and coordination
  against a throwaway artifact is pure loss.
- **There is no second implementer and no prospect of one.** Then the independence ledger is a table
  of ones, and *forty members of one lineage reported as forty sources* is the overclaim this whole
  method is otherwise built to prevent.
- **Speed of a single change matters more than the durability of the agreement.** The method
  deliberately slows the fold — it exists to stop a specification landing before it has been built
  against.
- ⭐ **The team would adopt the gates without the ratchets.** Gates without a number that may only
  improve become a checklist; the checklist gets widened under load, which is *precisely* the
  rigor-collapse the field already measures in merge queues. **Half of this method is worse than none
  of it.**

**And three things it does not supply, at any scope:**
- ⛔ **Judgement.** The loop tells you where the text was ambiguous. It never tells you which of two
  defensible designs composes better, and it never proposes the reduction. A large class of
  decisions — naming, decomposition, where a rule lives — is underdetermined by the mathematics,
  forced anyway, and optimized for *how cheaply another mind can build a correct model.* **No
  convergence measurement reaches that.**
- **Fitness for purpose.** Two implementations reading one text identically can still be the wrong
  text.
- **Any protection against a shared wrong model of the external world** (§2, Layer 3).

---

## §6 What this does not establish

- **Nothing here is a product commitment.** No decision was taken, nothing was scoped for delivery,
  and no component described as missing is thereby planned.
- ⚠ **The five-derivation claim in §1 is an observation across one ecosystem**, not a result. Five
  teams landing on one shape is suggestive; it is not evidence of necessity, and §1 says so.
- ⚠ **Every quantity in §3.1 is third-party**, several from vendor analyses of their own customers'
  data, and none was reproduced here. They establish *that review capacity is the constraint*; the
  specific multiples should be checked before being repeated.
- **The platform-engineering findings in §4 are practitioner consensus**, not measurements.
- **The asymmetry in §3.1 is the honest state:** the posture most projects use is the one least
  exercised here, and no claim is made that the proposal-first path has been proven at scale by this
  method's authors.
- **Layer 3 is unbuilt.** It is the layer that distinguishes the method, it is a declared field plus a
  gate, and it exists in no product including this ecosystem's own tooling.
- **No measurement of the method's own value exists.** The quantity that would settle it — how many
  specification defects the second independent implementation finds, and the third — is unmeasured
  here and unpublished anywhere.

## §7 Sources

**Review capacity under agent-authored change** **[3P]** — the 655-firm time-to-merge study; LinearB's
reviewer-pickup analysis over ~8.1M pull requests; MSR 2026 on defect density per change; Faros on
review skipping under queue pressure; the merge-queue throughput and bisection analyses; GitHub's
native stacked pull requests.

**Platform engineering** — the portal-versus-platform distinction; *golden paths must be easy, not
mandatory* and *maximize paths, minimize gates*; the one-path scoping rule; platform-as-a-product and
the CNCF Platform Engineering Maturity Model; DORA's framing of platform engineering as a
sociotechnical discipline.

**Durable execution** — the event-sourced-replay, durable-RPC and database-checkpoint architectures,
and their shared caveat that reproducibility is not correctness.

**Supply-chain provenance** — in-toto, SLSA and Sigstore, and the development-step gap they do not
model.

**The method itself** — the two companion explorations in this set, and the measurement and
verification documents of the conformance and conformance-anchor seats they credit.
