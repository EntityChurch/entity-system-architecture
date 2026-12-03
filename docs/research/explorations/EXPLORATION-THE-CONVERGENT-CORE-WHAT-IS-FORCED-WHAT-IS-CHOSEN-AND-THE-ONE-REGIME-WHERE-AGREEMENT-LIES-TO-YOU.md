# EXPLORATION — the convergent core: what is forced, what is chosen, and the one regime where agreement lies to you

**Status:** Exploration. A design-space study, not normative, and nothing here is ruled.
**Date:** 2026-11-21. **Companion to**
`EXPLORATION-CONVERGENT-SPECIFICATION-AND-THE-FOUR-CHANNELS-OF-INDEPENDENCE`, which states the method;
this one states what the method can and cannot discover.

**The thesis under examination.** If a specification is validated by independently built
implementations, and separately reduced by asking what each mechanism actually requires, then the two
together imply **a convergent core** — a reduced form that meets the requirements, with some design
freedom remaining inside it. Discovery of that form is the iterative
*specify → implement → feedback → reduce* loop.

**The finding, in one line.** The thesis is right and it is incomplete in a way that matters: **the
reduced form is not one thing discovered by one process. It decomposes by what governs each decision,
and each part is closed by a different instrument — so a single question like "are we confident yet?"
is malformed.** The sharp half is the third part: there is one class of decision where agreement
between independent implementations is **guaranteed and worthless**, and it is the class most likely
to be mistaken for success.

---

## §1 Does a minimal form exist, and is it unique?

Worth separating, because the two questions have different answers and the second is where the
thesis needs care.

**Existence: yes, nearly trivially.** Order candidate designs by *contains less mechanism*. Any
descending chain of removals terminates, so **minimal** elements — designs from which nothing further
can be removed without failing a requirement — exist.

**Uniqueness: no, not in general.** *Minimal* is not *minimum*. Existence gives locally irreducible
designs; it does not give one globally least design. Uniqueness is the additional property that if
two different reductions both apply, their results can be brought back together — confluence, in the
Church–Rosser sense. **That has to be argued per reduction relation, and it does not hold for all of
them.**

⇒ So the honest form of the thesis is: **a minimal form exists; a unique one exists only where the
reduction relation is confluent.** The useful work is identifying *which* reductions are confluent,
because those are the parts that are genuinely discovered-once rather than negotiated.

---

## §2 Three reduction relations, and only one of them needs the loop

This project's specification corpus already carries the decomposition, as two informative axes of its
system architecture document — *constraint regime* (what governs a decision) and *divergence band*
(how many defensible designs the landscape holds), each with a study behind it. What follows joins
those axes to the question of **what evidence can close a decision**.

| | **I — Substrate** | **II — Design space** | **III — Accumulated technology** |
|---|---|---|---|
| **governed by** | mathematics and computer science | coherence; we choose | the deployed world — address translation, the browser sandbox, cache semantics |
| **design freedom** | none in structure | **real** | none, for a *contingent* reason |
| **whose complexity** | nobody's; irreducible — simplifying it means being wrong | **ours**, and the only regime where it is fully ours to remove | not ours, and not optional: it can be placed and quarantined, never deleted |
| **reduction is** | **derivation** | **negotiation** | **discovery of a fact** |
| **confluent?** | **yes** — a theorem has one answer | **no** — real alternatives compose differently | **yes, but the fixed point is outside the system** |
| ⭐ **what closes it** | **proof** | ⭐ **independent implementation** | ⭐ **contact with the real substrate** |

**A regime applies to a decision, not to a component.** Every component is a mixture, and a Regime I
structure routinely carries Regime II parameters: *that* a hash is collision-resistant is necessary,
*which* hash is arbitrary — which is why a self-describing `(format code, digest)` pair exists and a
fixed-width assumption is a defect.

### 2.1 Regime I — the part a theorem decides, so N implementations add nothing

The worked instance in this project is the CALM theorem (Hellerstein & Alvaro, *Keeping CALM: When
Distributed Consistency is Easy*): **a program has a consistent, coordination-free distributed
implementation if and only if it is monotonic.** Applied to this system's communication pattern, the
reduction came out as *monotone accumulation of independently-signed claims over coordinates any
party can compute* — four nouns and one law, where claim sets merge by union.

**What makes it Regime I is that the consequences are forced, not chosen.** A list of the system's
honest limits — that cross-author completeness is impossible without a single writer at some scope,
that absence cannot be distinguished from withholding on a partial view, that deletion cannot be
recalled, that a convergent asset needs a version history — turned out to be **one boundary
encountered repeatedly, not a set of independent compromises.** Each is a non-monotone operation, and
the theorem says non-monotone operations must coordinate.

⇒ **Here, building the thing twice independently is a waste of the second build.** The answer is
entailed; the only question is whether a given mechanism *is* monotone, and that question is settled
by argument or by analysis, not by seeing whether two implementations agree. Two implementations that
agree on a non-monotone mechanism have agreed on something false together.

⚠ **And this project's own study is honest that the argument has not been mechanized:** the
monotonicity classification is *an argument, not a proof*, and a per-mechanism audit is named as
well-posed work that has not been done. The published technique for doing it mechanically exists —
dataflow analysis for the *taint* of non-monotonicity, producing what the Bloom line of work calls
**points of order**: the code locations where someone must reason about consistency, with the lattice
generalization in Bloom^L supplying monotone-function and morphism typing beyond growing sets. The
analyses are **conservative** — sound but incomplete — and CALM is not a constructive result: it tells
you *whether* coordination is needed, never how to write the program.

⇒ ⭐ **A hand-maintained list of non-monotone sites and a mechanically derived set of points of order
are the same artifact at two confidence levels, and the gap between them is tooling rather than
theory.**

### 2.2 Regime II — the part the loop is for

Real alternatives, enumerable or wide, each defensible. This is where the independently-built
implementations earn their cost, because nothing else decides the question: a divergence localizes an
ambiguity in the text, and convergence across genuinely independent lineages is real support.

**The band structure matters inside it.** Where independent designers reliably arrive at the same
answer — content addressing, Merkle structure, capability chains, three-way merge — a disagreement
usually resolves to a fact and one side is wrong, so the correct review is for **correctness** and
conformance checks are the gate. Where the landscape is genuinely wide — routing, relaying,
discovery, where overlapping problems have several working architectures — **disagreement is data
rather than defect**, and closing the space wrongly costs more than leaving a choice open. Where taste
and front-end reality dominate, only the cross-implementation contract — the bytes and the format — is
the specification's to settle.

⇒ **The same instrument reads differently per band.** A divergence in a convergent band is a defect
report. The identical divergence in a wide band is evidence the specification should expose a knob.
**Reading the second as the first is how a design space gets pruned by accident.**

### 2.3 ⭐⭐ Regime III — where agreement is guaranteed and worthless

The deployed world imposes facts no one chose: that intermediaries are needed at all because
reachability is not universal; that a browser cannot listen; that a cache serves what it was asked to
serve. **There is no design freedom, and the fixed point is outside the system** — which is exactly
why the loop fails here, and fails *quietly*.

**The failure mode, stated generally.** Every implementation builds from the same specification text.
If that text carries an incomplete model of an external fact, **every implementation inherits the same
incomplete model**, and they agree. Worse, they agree *under test*, because the test environment is
built from the same model — so the harness cannot exhibit the condition that would separate them.
**Independence of authorship gives no independence from a shared wrong model of the world.**

**The instance in this project, and it is the reason this section exists.** Two independently written
implementations, in different languages, built one connection-establishment step the same wrong way
from the same ambiguous sentence — each collapsing a hole-punching layer into a handshake-role layer,
each concluding that one side dials and the other listens. **Both were non-traversing by
construction.** Both passed every same-implementation test, because with no address translation in the
path a listen-only peer is still reachable. The agreement of two independent implementations did not
catch it; **a different substrate did** — emulated dual translation, cross-implementation — and the
specification now names real-world diversity as the terminal gate for that surface.

⇒ **The rule this yields, and it is the paper's point:**

> **In Regime III, convergence between implementations is not evidence. The only instrument is contact
> with the real substrate, and a claim about what bytes a route returns or what a path resolves to is
> not validated until something outside the model exercises it.**

**The standing discipline that follows** — and this project already states it as a rule — is to keep
Regime III complexity out of Regime I and II structure: transport profiles become data rather than
branches in a dispatcher; routing sits behind a seam rather than inside the relaying component; a
browser's inability to listen becomes one row of a dispatch table. **Each is a place where an external
fact was made into data so that it could not become structure** — which is also what makes it
replaceable when the world changes.

---

## §3 When does confidence rise, and what can actually be isolated

The natural question — *with two or three independent check suites and three independent
implementations, or forty, how much do we know?* — has a cleaner answer than a count.

**The confound.** When implementations and instruments disagree, exactly one of three things is true:
the specification was ambiguous, an implementation is wrong, or a check is wrong. With **one**
instrument you cannot separate the first from the third, because the instrument's own errors are
scored by the judgement that wrote it.

**What each added dimension buys:**

| configuration | newly separable | still confounded |
|---|---|---|
| 1 instrument, N implementations | implementation defects that are not shared | *all implementations wrong* vs. *instrument wrong* |
| 2 independent instruments, N implementations | instrument defects; specification ambiguity surfaces as instrument disagreement | *specification defect* vs. *defect shared by one implementation lineage* |
| 2 instruments × **≥2 implementation lineages** | ⭐ the above: a defect present in one lineage and absent in another is an implementation defect; present in all is the specification or the world | *correlated misinterpretation across every lineage* |
| any configuration | — | ⛔ **Regime III: a wrong shared model of the external world** |

⭐ **So the dimension that pays is LINEAGE, not membership.** Forty implementations generated from one
generator by one party is **one** source — a generator defect is forty correlated failures that read
as forty confirmations. A set of forty built as thirty-six from one generator, three from another
tool, and one by hand is **three** lineages, not forty, and reporting it as forty is the most common
way this method is oversold. The same sentence is true of the instruments: a check suite authored by
the same party, in the same language, with the same cryptography library as the reference
implementation is not a second opinion.

**Which gives the honest answer to *when are we confident*:**

1. **Confidence is per regime, with a different instrument each**, so there is no single number. A
   convergence-green result about a Regime II decision is strong; the identical result about a
   Regime III decision is close to worthless.
2. **The ceiling is set by the external-anchor surface, not by N.** The recursion of oracles does not
   bottom out in an artifact. It stops in exactly three places: a fixture written by people outside
   the project who cannot be leaned on; a **construction** rather than an authority — supply the same
   input with the one thing under test corrected and confirm the behavior changes, which needs no
   trusted third party at all; and an adjudicated disagreement, which converts a measurement problem
   into an authority problem on purpose. **Everything else is correlated to some degree.**
3. ⭐ **There is a measurable finish line, and it is not a coverage percentage:** *a newly built,
   genuinely independent instrument finds nothing.* Until that happens, every disagreement is worth
   more than every agreement.
4. ⛔ **Confidence decays.** Measured in this project's own verification tooling: of four check axes,
   **the one that went stale was the only one authored with no external referent.** An artifact whose
   correctness rests on nobody else's judgement rots first, so it carries the heaviest obligation
   rather than the lightest. **Confidence is not monotone in effort; it has a decay term.**

### 3.1 The judgement that none of this supplies

**Running the loop is not the same as knowing what the design should be.** The loop tells you where
the text was ambiguous; it does not tell you which of two defensible designs composes better with the
rest of the system, and it never proposes the reduction. Regime II is settled by taste informed by a
landscape survey, and a third axis this project names separately is explicit that a large class of
decisions — document naming, namespace shape, which document a rule lives in, the component
decomposition itself — is **underdetermined by the mathematics, forced on us anyway, and optimized
for how cheaply another mind can build a correct model of the system.** Coherence is a property of the
artifact; comprehensibility is a property of the artifact relative to a reader, and the two come
apart. **No convergence loop measures the second**, and a method paper that implies otherwise is
selling the easy half.

---

## §4 What would make this definable rather than advisory

Everything above is currently **guidance**: a reader is expected to ask *which regime is this decision,
and which band is this area* before asking *is this right*. Nothing declares the answer, so nothing
can check it. Three mechanizations follow directly, in increasing cost:

1. ⭐ **Declare the regime and band on the decision.** One line in the document that proposes it, in
   the same shape as an existing required declaration of what configuration a change adds. **The
   declaration is cheap; its value is that it makes the next step possible.**
2. ⭐⭐ **Let the declaration select the evidence that closes it.** A Regime I decision owes a
   derivation; a Regime II decision in a convergent band owes a cross-implementation check; a Regime II
   decision in a wide band owes a landscape survey and may legitimately leave a knob; a Regime III
   decision owes an exercise **on the real substrate** and may not be closed by agreement at all. This
   is a check on a pair of declared fields against the evidence a document actually cites — not a
   methodology, and it decides nothing about *what* to build.
3. **Mechanize the Regime I classification** — dataflow analysis for non-monotonicity over a declared
   operation set, producing points of order, replacing a hand-maintained list of coordination sites
   with a derived one.

⚠ **None of this enforces a method.** It records which kind of question is being answered and checks
that the evidence offered is the kind that can answer it. **The failure it prevents is the specific
one §2.3 describes: a green result from the wrong instrument, which is indistinguishable from a green
result from the right one.**

---

## §5 What this does not establish

- **Nothing here is normative, nothing was measured for it, and the regime and band axes it builds on
  are informative in their own source** — this document adds the *evidence-selection* consequence and
  the Regime III warning; it does not promote the axes.
- **The Regime III claim rests on one instance.** One connection-establishment case is an existence
  proof that convergence can be worthless, not a measurement of how often it is. **The prediction —
  that correlated failures concentrate in Regime III — is falsifiable and untested.**
- **The confluence argument in §1 is informal.** Whether the dependency-structure reduction and the
  monotonicity reduction are confluent in a precise sense is not shown here, and "a theorem has one
  answer" is a gloss, not a proof about this system.
- **The identifiability table in §3 is a reasoning aid, not a statistical result.** It says which
  comparisons become possible, not with what power. ⭐ **The quantity that would make any of this a
  method rather than a practice — how many specification defects the second independent
  implementation finds, and the third — is unmeasured here and unpublished anywhere.**
- **The decay observation is a single measurement** of four axes in one repository, reported by the
  party that made it.

## §6 Sources

**The reduction.** J. M. Hellerstein and P. Alvaro, *Keeping CALM: When Distributed Consistency is
Easy*, CACM / arXiv:1901.01930 — Theorem 1 and the garbage-collection example · N. Conway, W. Marczak
et al., *Logic and Lattices for Distributed Programming* (Bloom^L) · P. Alvaro et al., *Consistency
Analysis in Bloom: a CALM and Collected Approach*, CIDR 2011 — **points of order** · the Blazes
dataflow analysis, and the Hydro line of work as the current successor.

**Minimality and confluence.** Standard rewriting theory: Church–Rosser confluence and Newman's
lemma; the uniqueness of the transitive reduction of a directed acyclic graph.

**The measurement stack, the three terminators, the decay observation and the independence ledger.**
The conformance seat's `docs/PROCESS.md` and `docs/MODEL-THE-MEASUREMENT-STACK.md`, and the
conformance-anchor seat's `docs/VERIFICATION-ARCHITECTURE.md` — whose three kinds of verification
artifact (census probe · pinned transcription · independent check) are the per-artifact form of §3's
argument. **Both are other parties' work and both are the place to read it properly.**

**This project's own axes.** `SYSTEM-ARCHITECTURE` §13.5a (constraint regime; divergence band) and
§13.5b (the organization axis), with the studies behind them; `EXTENSION-SIGNALING` (the
connection-establishment case and the real-world terminal gate); `EXTENSION-REVISION` (the merge
cascade as the declared coordination point).
