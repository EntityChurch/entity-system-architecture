# EXPLORATION — convergent specification, and the four channels of independence

**Status:** Exploration. A design-space study, not normative, and not a specification of anything.
**Date:** 2026-11-21.

**What this is.** A model of software development in which the specification is the product, several
implementations are built independently from its text, and **the disagreements between them are the
primary output.** The practice is old and widely used under other names; what it has never had is a
statement as a *development* method, with its validity conditions and its blind spot written down.
This document states it, places it against the published work, and names what it requires that no
existing tool supplies.

**Why now.** The method's only serious objection was always cost: N implementations of one
specification is N times the work, which confined the practice to specifications with several
commercial vendors behind them. That objection has weakened considerably. The objection that
replaced it — that implementations built with heavy machine assistance are *less* independent than
their count suggests — is real, is measured, and is the subject of §4.

**On authorship, stated up front because this document's credibility depends on it.** The
measurement half of this model is not ours. It was developed, in considerably more depth than it
appears here, by the seat that builds this project's conformance instrument, and is published in
that repository as its process and measurement-stack documents. Everything in §3 and the fourth
channel in §4 is theirs; this document's contribution is the join — placing their result against the
literature, and adding the authoring-side half (§5, §6) that no seat owned. Where this document and
theirs disagree about measurement, theirs is right.

---

## §1 The claim, and the three different things N implementations can buy

Build the same specification more than once, independently. Where the implementations diverge, **the
text admitted both readings** — so the divergence localizes a defect in the specification, not
merely in a program.

That sounds like an old idea because it is adjacent to one, and the adjacency is where most of the
confusion lives. **N implementations can be used for three different purposes, and they are three
different claims with three different validity conditions.**

| | use | what N buys | what defeats it |
|---|---|---|---|
| **1** | **Runtime reliability** — N-version programming, as introduced by Chen and Avizienis (1977) | a voter masks a minority fault while the system runs | **correlated failure.** Knight and Leveson (1986) found independently developed versions fail together; the result has held up |
| **2** | **Implementation-bug finding** — differential testing, after McKeeman (1998) | a divergence localizes a bug with no oracle needed | correlated *misinterpretation*; and the requirement that every test input have one defined meaning |
| **3** | ⭐ **Specification-defect finding** — this model | a divergence localizes an **ambiguity in the text** | correlated misinterpretation **bounds what it can find; it does not invalidate what it finds** |

**The asymmetry in the last column is the whole argument.** In use 1, correlated failure is fatal to
the claim: if the versions fail together, the system is not as reliable as the arithmetic said, and
the arithmetic was the product. In use 3, correlated failure costs **recall and never precision.**
Every divergence actually observed is a true positive about the text — two competent parties read
one sentence and did different things, therefore the sentence admitted both. The defects the method
*misses* are invisible, which is a bound to state plainly (§7), not a refutation.

This distinction matters right now because the 2026 literature has produced strong negative results
about failure independence in machine-generated code, and they are frequently read as retiring the
whole family. They retire **use 1**:

- **N-Version Programming with Coding Agents** (Ron, Baudry, Monperrus, 2026) rebuilt the
  Knight–Leveson experiment with 48 agent-generated implementations of the Launch Interceptor
  Program specification, scored against a shared oracle over 1,000,000 randomized inputs, varying
  agent system, model and language. It found **substantial common-mode failure, consistent with the
  original result**, with many co-occurring failures traceable to ambiguous regions of the
  specification — while still reporting mean failures falling from 387.44 for single versions to
  130.99 for three-version units, which the authors read as evidence the technique is useful.
- **A Systematic Methodology for Evaluating Failure Independence in LLM-Generated Code** (Nogueira,
  Pattabiraman, Vieira et al., 2026), over 224 problems, twelve models, five languages and three
  prompting strategies, reports that three- and five-version ensembles realize only **0.43 and 0.44
  of the reliability gain independence would predict, and below 0.3 for same-model ensembles** —
  and, in manual fault analysis, that **dissimilar failure patterns frequently share a root cause.**
- **Galápagos** (Ron Arteaga, Gaspar, Cabrera Arteaga, Baudry, Monperrus; ACM TOSEM / FSE 2026
  journal-first) goes the other way on the cost question, generating and formally validating
  equivalent program variants, including across languages.

Read as statements about voting, these are decisive and this document does not dispute them. Read as
statements about **use 3**, they are something better than a refutation: *"many co-occurring failures
traceable to ambiguous areas of the specification"* is this method's thesis, reported as a nuisance
by researchers measuring something else. The same observation appears in the differential-testing
literature, where divergence among engines implementing one specification is noted as evidence the
**specification** may be defective, with the suggestion that fuzzing might deliberately target a
specification's grey areas.

### 1.1 Two further asymmetries, and they are what make it a development method

**The output compounds; a voter's does not.** A voting ensemble's reliability gain exists only while
N versions run, and is paid for continuously. A disambiguated sentence is disambiguated for every
implementation that will ever be written, including the ones not yet started. The implementations are
spent once; the specification keeps the gain.

**The implementations are not redundant.** In use 1, N−1 versions are overhead — they exist to vote
and nothing else. In use 3 they *ship*: they are the reference implementations, each with its own
language, dependency story and audience. The marginal cost of the method is the **coordination**,
not the code — which is precisely why §5 and §6 are about coordination rather than about testing.

---

## §2 The precedent that does not call itself N-version

The method is not a proposal. Two standards bodies have run it for decades, and their rationale is
exactly use 3.

- **IETF.** Under RFC 2026 §4.1.2, advancement required *at least two independent and interoperable
  implementations from different code bases*, applied to **all** options and features — and a
  feature not demonstrated in two interoperable implementations **had to be removed** before
  advancement. RFC 6410 reduced the standards track to two maturity levels and consolidated the
  evidence at the top rung, where reaching Internet Standard requires *at least two independent
  interoperating implementations with widespread deployment and successful operational experience.*
- **W3C.** The Process requires only *adequate implementation experience*, but the conventional
  Candidate Recommendation exit criterion groups write for themselves is **two interoperable
  implementations of each feature, documented in an implementation report** — with the companion
  mechanism that features marked **at risk** which do not get two implementations are **removed from
  the specification** before it advances. Independence is defined negatively and explicitly: *two
  products re-using the same codebase for a particular feature are not considered independent.*

**Both bodies' stated reason is the thesis of §1:** two independent code bases are the minimum
empirical proof that a specification is unambiguous enough to be implemented **from its text**,
rather than by copying a reference implementation. That is why both exclude shared code bases, and
why both tie the test to *deleting* features that fail it.

So: a thirty-year-old, institutionally mandated practice, with an enforcement mechanism —
**under-implemented features are removed** — and no name as a development method, because the cost
of the second implementation restricted it to specifications with several vendors. Note what the
bodies put at the *removal* end: the evidence gate is attached to **promotion**, a rare event with a
small population, and not to each individual edit. §6 returns to this.

---

## §3 The oracle problem, and the three places the regress actually stops

*This section is the conformance seat's model, summarized. The depth is in their repository.*

A single instrument cannot distinguish *"the implementation is wrong"* from *"the instrument is
wrong."* Every check it runs is scored by the same judgement that wrote it, so its own errors are
invisible **by construction** — and they do not stay in the instrument, because every implementation
is fixed until it passes, so the instrument's defect becomes the observed behavior of the whole
implementation set and is then indistinguishable from the protocol.

Stated generally, as **the propagation rule**:

> **A defect at layer N is canonicalized by layer N+1, because N+1 fixes everything until it
> agrees.**

Which gives the uncomfortable ranking: a defect in one implementation is the cheap case and the only
one most projects are good at; a defect in the *generator* of a generated set is N correlated failures that
read as N confirmations; a defect in the instrument becomes the specification; a defect in whatever
checks the instrument is an instrument that is wrong and *verified* wrong. **The rows get worse going
up and the effort nearly always concentrates at the bottom** — which is why *"we ran forty
implementations instead of four"* is not progress. It is more evidence at the layer where evidence
was already cheap.

**And defects propagate through documents, not only through code.** An onboarding brief or an
operating guide has no reviewer by construction, and an error that reaches one is handed to a fresh
author with the code step skipped entirely. Treat such a document as instrument surface.

**Where the recursion stops.** It does not bottom out in an artifact, and expecting it to is the
trap. There are exactly three terminators:

1. **Outside the project.** A fixture written by people who never saw this system and cannot be
   leaned on — the test vectors in an RFC. The only true terminator, and it covers a small fraction
   of any real specification's surface.
2. ⭐ **A construction rather than an authority.** Send the same input with the one thing under test
   corrected, and confirm the behavior changes. This is a differential against the *same*
   implementation; it needs no trusted third party at all, and it scales to every check. The most
   underrated instrument in the set.
3. **An adjudicated disagreement.** Two instruments differing is not resolved by adding a third. It
   is resolved by an authority ruling, which converts a measurement problem into an authority
   problem **on purpose** — and never by re-running it. A rerun is what you do to a flaky
   measurement; two judgements differing is the information.

**What is not a terminator, however tempting: more implementations, more runs, or agreement.**
Agreement is the weakest signal in a correlated stack — it is what shared lineage gives away for
free. The operational form of that rule: every comparison also lists the checks another instrument
ran for which this one has **no requirement at all**, and *that* list, not the agreement, is the next
batch of work. **Agreement is not coverage.**

---

## §4 Independence is the entire asset, and it leaks through four channels

The method's value is a function of which independence claims are real, and counts flatter a project
everywhere. The channels below are ordered by how hard they are to see.

**1 — Shared code.** The channel both standards bodies legislate against. Visible in a dependency
manifest; the easy case.

**2 — Shared language and library.** A shared language is shared idioms and a shared library is a
shared bug. The failure mode is quiet: an implementation that refuses an input because its language
will not represent it **has not measured that input**, and its report looks exactly like one that
did. The measured instance in this project: a first instrument written in the reference
implementation's language, signing with the reference implementation's cryptography library, agreed
beautifully, skipped twenty corpus inputs for language reasons rather than protocol reasons, and was
discarded. The remedy is structural — no instrument in the reference implementation's language, no
instrument on a library the implementations share, and codecs and cryptography implemented from the RFCs
rather than imported. Sharing the *substrate* is fine; sharing *assertions* is not.

**3 — Shared model lineage.** New, and now quantified — §1's numbers are this channel measured. Two
forms:

- *Model homogeneity.* Implementations from one model are structurally and behaviorally similar;
  same-model ensembles realize under 0.3 of the independence-predicted gain; even cross-model
  implementations fail the same tests more often than independence predicts, and dissimilar-looking
  failures frequently share a root cause.
- *Generation lineage.* A set generated from one generator by one party is **one source, not N.**
  A generator defect is N correlated failures that read as N confirmations. The honest unit is
  **lineages, not members** — a set of forty implementations drawn from one generator, one composer
  and one hand-built peer is *three* sources, and reporting it as forty is the single most common way
  this method is oversold.

**4 — ⭐ Shared authoring context. The channel with no manifest.**

Two implementations whose authors read the same prior result are not independent **on that result**,
and nothing in either code base records it. Where the authors are machine agents this becomes the
dominant channel, for a mechanical reason: context is injected **before the author's first
instruction** and the author cannot decline it. An operating guide, an onboarding brief, a handoff
note, a status log — each is a delivery mechanism with no review step.

> **A recorded result reaching a fresh author is an answer key delivered before their first
> instruction, and an implementation that agrees for that reason is worse than no second
> implementation at all — because it reads as confirmation.**

This project has one measured instance and it was found the only way it could be: the author of a
second instrument read the injected guide, could not refuse it, and disclosed it unprompted in the
first line of their report. The exposure was small and the agreement was not explained by it; the
boundary was breached regardless.

**The remedy is not a gate on the author. It is a constraint on the artifact** — an auto-injected
operating guide carries no verdict, no outcome, no measured per-requirement result, no expected
value and no digest of an obligation, in a table cell or a parenthesis or an illustration. An author
cannot decline injected context, so the only place the control can live is in what gets injected.

### 4.1 ⛔ The corollary, which is the load-bearing claim of this whole document

**Every practice that makes an individual author more effective erodes the independence of the set.**

Longer context, durable memory across sessions, thorough handoffs, a well-indexed corpus of prior
findings, and a reliable channel that delivers every ruling to every party — each one raises
per-author quality and *lowers the information content of the set's agreement.* The two goals
pull in opposite directions, and **only one of them has a dashboard.** Delivery is measurable, gets
instrumented, and gets celebrated. Independence erosion shows up as *agreement*, which is
indistinguishable from success.

This is not an argument against any of those practices. It is the reason the method needs a
discipline that no project and no tool currently supplies, which is §5.

---

## §5 What the method requires that no tool supplies: an embargo

Every coordination mechanism in wide use — issue trackers, notification queues, agent-fleet control
planes, shared plan documents, memory systems — optimizes **delivery**: get the right information to
the right party, faster, more reliably, with a receipt. None of them has a concept of information
that **must not be delivered yet, because the recipient's ignorance is the measurement.**

Call it an **embargo**, and it has three parts:

- **Its unit is a result, not a document** — a verdict, an expected value, a peer outcome, or a
  ruling that settles a contested reading. Not the specification text, which everyone needs.
- **Its scope is the parties who have not yet built the thing.** It expires on their build, not on a
  date.
- **It is enforced on artifacts, not on people**, for §4's mechanical reason.

**Ordering is part of the method, not scheduling.** The same ruling delivered at two different times
produces two different epistemic states:

| order | what their agreement then means |
|---|---|
| rule first, then they build | **compliance.** It measures the channel, and the specification is untested |
| they build, then rule | **evidence about the text.** Divergence is a defect found; convergence is weak but real support |

Both are legitimate and they are **not interchangeable**, so the artifact must say which one it is.
A set of implementations that agrees because it was told reads exactly like one that agrees because the text is
clear, and no instrument distinguishes them after the fact. ⇒ **A convergence claim states the
order, or it is not a measurement.**

This project has a price tag for getting the order wrong, from its own revision history: in the
`0.8.3` series, folding specification text before the implementations had been built against the draft accounted
for **eleven of twenty-three revisions** as rework. The discipline that replaced it — publish a
draft, let the implementations be built from it, refine the *draft* by amendment, and fold once when
it has been validated — is the ordering rule above, arrived at as a cost-control measure before
anyone here understood it as an independence measure.

---

## §6 The honest gap list — what this model needs and this project does not yet have

**A boundary at which coverage debt is paid or the feature is withdrawn.** This project discloses,
at each specification fold, which conformance cells the change touches and whether a check has ever
been driven against each — with the deliberate decision that an *undisclosed* cell blocks the fold
while an *undriven* one does not. The reasoning for that is sound and worth repeating: requiring
every cell driven before any fold may land is the stronger rule and is **not available**, because
while most cells carry no check it forbids every fold, and a condition that cannot be met is an
unenforced gate wearing a strict one's clothes. Disclosure converts an invisible omission into a
countable one, which is the move available to a party that does not run the checks.

**But a countable omission still needs a place where it is counted and acted on**, and the standards
bodies put it exactly where per-edit disclosure cannot: at **promotion**, where the population is
small and the consequence is deletion. This project has the disclosure and not the boundary — debt
accrues against the check-set author at every fold and is discharged by nothing in particular.
⇒ **The missing mechanism is a release-boundary review at which each accumulated undriven cell is
either driven or the feature is withdrawn**, which is the at-risk rule, and it is the one part of the
standards-body arrangement this project has not reproduced.

**A lineage count wherever a convergence claim is made** (§4, channel 3) — reporting members is
reporting the wrong number.

**An ordering stamp on every convergence claim** (§5).

**An embargo discipline** (§5) — of which exactly one instance exists anywhere this document's
authors could find: the constraint on what an injected operating guide may carry.

### 6.1 What closes the blind spot, since divergence cannot

Divergence cannot find a defect every implementation shares, by construction. Two complements:

**Anchor the checks in the specification rather than in consensus.** The 2026 work here is **SPECA**
(Specification-to-Checklist Agentic Auditing for Multi-Implementation Systems), which converts
normative requirements into checklists, maps each to code locations, and reuses them across
implementations — evaluated on **11 production Ethereum clients** in a live audit contest with 54
submissions. Two of its numbers are directly relevant: **cross-implementation checks produced 76.5%
(13 of 17) of its valid findings**, and **its own misses concentrated in specification ambiguities
at 57.1%.** The first is the method working; the second is the blind spot refusing to close even
when you aim at it.

The institutional version of the same idea is a **separate party that states what the specification
requires**, under three prohibitions, each of which is a way of becoming the thing it was built to
check: never implement the protocol (then it is writing its own exam); never author the
specification (a requirement nobody agreed to proves nothing when passed); and never read another
instrument's source while authoring a requirement (transcribing it makes you a second copy of it,
which costs everything and measures nothing).

**Keep the referee out of the game.** Ethereum's execution layer is the largest live instance of
this whole model: an executable reference implementation of the specification, a multi-client test
harness, and six-plus independent production clients. Its known structural weakness is instructive
— the fixtures every client is validated against are generated **by the reference implementation**,
so a defect there is a correlated failure in every client, and the specification is simultaneously
referee and player. The mitigations are to run the specification itself as a client under the
harness, to keep several independent transition tools, and to keep differential fuzzing alongside
the fixtures. ⇒ **Three roles — decide, implement, state-the-requirements — belong to three
parties. A project that merges any two has given up its ability to discover it was wrong about the
thing it merged.**

### 6.2 Where this sits relative to spec-driven development

The 2026 tool category closest to this model in rhetoric is spec-driven development, whose premise
is that a structured specification is the source of truth and code is its generated output. The
published criticism of it is precisely the half this model is about: *the specification is the source
of truth for the build, and it is not the source of truth for the test* — the tooling that
popularized the practice hands the spec to an agent and stops. One critique puts the epistemic
objection in one line: **a spec that cannot be wrong is not a spec.**

That is the gap this model fills, and it fills it with people and prohibitions rather than with a
file format. Convergent specification is spec-driven development with the verification half built,
institutionally separated, and *expected to produce disagreements.*

---

## §7 Limits — what this model does not establish

- **It needs a specification worth the cost.** For most software there is no second implementer and
  no specification worth writing; the method is then pure overhead, and saying so is part of stating
  it honestly.
- **Correlated misinterpretation is unbounded by it.** The only instance measured in this project is
  the counterweight to everything above and belongs in plain sight: two independently written
  implementations, in different languages, built one NAT-traversal step the same wrong way from the
  same ambiguous sentence — each collapsing a hole-punching layer into a handshake-role layer — and
  both were **non-traversing by construction** while passing every same-implementation test, because
  with no NAT in the path a listen-only peer is still reachable. Their *agreement* did not
  catch it. A different instrument did, under emulated dual-NAT, cross-implementation. That is
  Knight and Leveson's result inside a working set of implementations, and it is also the bound in §1's third row
  being paid.
- ⭐ **Nobody has the central number, including this project.** Every published figure about N
  versions measures *voting reliability*. The quantity this model lives on is different:
  **ambiguity recall as a function of N and of the four channels** — how many specification defects
  does the second independent implementation find, and the third, and what does each channel of
  shared lineage cost. No published work measures it; neither does this project, though it holds
  several years of divergence records that could. **Until that number exists, the model is a
  well-motivated practice with a precedent, not a quantified method**, and the honest form of every
  claim in it is conditional.
- **A specification two implementations read identically can still be the wrong specification.** The
  method produces agreement about meaning, not fitness for purpose, and nothing here closes the gap
  between them.
- **Nothing in this document is normative**, nothing in it was measured for it, and the two
  measurements it does carry — the eleven-of-twenty-three revision figure and the traversal case —
  are this project's own history, cited so they can be checked against the specification text and
  revision record rather than taken on trust.

---

## §8 Sources

**N-version programming and failure independence.** L. Chen and A. Avizienis, "N-version
programming: a fault-tolerance approach to reliability of software operation" (1977) · J. C. Knight
and N. G. Leveson, "An experimental evaluation of the assumption of independence in multiversion
programming," IEEE TSE (1986) · J. Ron, B. Baudry, M. Monperrus, "N-Version Programming with Coding
Agents," arXiv:2606.20158 (2026) · M. Nogueira, K. Pattabiraman, M. Vieira et al., "A Systematic
Methodology for Evaluating Failure Independence in LLM-Generated Code," arXiv:2607.02808 (2026) ·
J. Ron Arteaga et al., "Galápagos: Automated N-Version Programming with LLMs," ACM TOSEM
(doi:10.1145/3785363), FSE 2026 journal-first.

**Differential and metamorphic testing.** W. M. McKeeman, "Differential testing for software,"
Digital Technical Journal (1998) · X. Yang, Y. Chen, E. Eide, J. Regehr, "Finding and understanding
bugs in C compilers," PLDI (2011) — Csmith, including the single-meaning design constraint and the
authors' note that they saw no evidence of correlated errors · V. Le, M. Afshari, Z. Su,
"Compiler validation via equivalence modulo inputs," PLDI (2014) · "A Survey of Modern Compiler
Fuzzing," arXiv:2306.06884.

**Standards-body practice.** RFC 2026 §4.1.2, *The Internet Standards Process — Revision 3* ·
RFC 6410, *Reducing the Standards Track to Two Maturity Levels* (BCP 9) · W3C Process Document,
Candidate Recommendation exit criteria and the "features at risk" mechanism.

**Specification-anchored auditing and multi-implementation systems.** "SPECA: Specification-to-
Checklist Agentic Auditing for Multi-Implementation Systems — A Case Study on Ethereum Clients,"
arXiv:2602.07513 (2026) · the Ethereum Execution Layer Specifications (executable reference
implementation) and the Hive multi-client test harness, including the 2026 work running the
specification itself as a client under the harness.

**Spec-driven development and its verification gap.** B. Böckeler, "Understanding Spec-Driven
Development," martinfowler.com (2025) · the spec-driven-verification critique, qa.tech (2026).

**This project.** The conformance seat's `docs/PROCESS.md` and `docs/MODEL-THE-MEASUREMENT-STACK.md`
— the source for §3 and §4's fourth channel, and the place to read them properly ·
`EXTENSION-SIGNALING` (the traversal case and its cross-implementation finding) · `GUIDE-CONFORMANCE` (fold
disclosure and the drive-state vocabulary).
