# PROPOSAL — a value from another peer is computed or is its signer's statement, and who computed it is a statement beside it

**Status:** DECLINED 2026-12-04, the day it was written. It states properties and builds nothing: no
operation, no record, no extension, no design. At the protocol layer every value is a hash or a signed statement;
whether a value was *computed correctly* is a reader's model one layer up, and two peers may disagree about what a
computation means. Kept for the reasoning; nothing here is to be built or cited as a rule. Was: DRAFT 1 — 2026-12-04. For review, then build. It folds when two implementations have exchanged a computed
value and a statement at one peer-relative path and reported each as the rows of §5 say.
**Tier:** system composition.
**Proposes:** one chapter in `specs/SYSTEM-DATA-EXCHANGE.md`, after §2 (*What a reader may conclude from two peers'
values*), which states the authority layer §4 there lists as unspecified; and a re-casting of the authority axis in
`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` §6.5 (§3 below).
**Configuration space:** adds none.
**Rests on:** core §1.2 (content hashes, one address space per format) · core §1.2a (*"Cross-format, nothing matches
by hash"*) · core §1.4 (local tree control; namespace authority; freshness) · core §3.5 (*"A signed entity counts as
its signer's statement only when its signature verifies … presence in a tree or index is neither"*) · core §4.0 *Scope*
(a byte *"verifies by content hash, or against a statement its owner signed"*) · core §7.3 (a key signs only a content
hash its holder decided to sign) · `EXTENSION-CONTENT` §3.6 (one chunking configuration, one set of chunks) ·
`EXTENSION-REVISION` §1.2, §7.2 (the version entry carries no author, time or message, so that two peers merging the
same inputs hold the same version) · `EXTENSION-COMPUTE` §8.1 (identical result hashes for identical input hashes,
whichever peer evaluates) · `SYSTEM-DATA-EXCHANGE` §2.2–§2.3 (author-anchored evidence; attribution follows the author).
**It adds no operation, no field, no route and no refusal.** It states once what those sections each state for one
artifact.

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: authors of conventions and extensions that keep another peer's data, compare two peers' data, or
publish a value others are meant to check (versions, builds, indexes, gathered views).

---

## §1 The problem

**The corpus has made one move at least twice without stating it, and each new convention re-decides it.**
`EXTENSION-REVISION` took author, time and message out of the version entry so that two peers merging the same inputs
hold the same version (§1.2, §7.2). `EXTENSION-COMPUTE` requires any materialized error field beyond `code` to be
*"a pure function of the IR + inputs (not of impl attribution)"*, so that two peers writing the same error bind the
same hash. The move is the same both times: **to make a value checkable by a second party, take the evaluator out of
it, and say who evaluated it somewhere else.**

Because it is stated nowhere in general, the next conventions get it wrong in both directions:

| where | what goes wrong |
|---|---|
| `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0 (landed) | claims a bundle is *"byte-identical across impls"* and pins no content hash format; under core §1.2a two correct peers on different formats hold different bytes |
| a deployed build recipe | names a source tree by the hash of a `git archive` tarball, a function that is neither declared nor stable across tool versions; the name looks computed and is in fact the maker's statement |
| `PROPOSAL-APP-CONVENTION-REPOS` §3.2 (draft) | adds a second signed pointer for a head the publisher's root already signs, because the draft does not separate *which version* (a statement) from *what descends from what* (computed) |
| the data-exchange proposal §6.5 (draft) | classifies subjects as `owned`, `shared`, `ownerless` and makes reader convergence *REQUIRED* or *FORBIDDEN* by class, which reads as a property of the subject when it is a reader's decision |

And a reader comparing two peers' data has no stated rule for what a difference means: whether it found a defect, or
two parties saying different things, both correctly.

## §2 The change — one chapter in `SYSTEM-DATA-EXCHANGE`

> **C1 — Two roads `[MUST]`.** A value a reader holds from another peer is reached one of two ways (core §4.0):
>
> - **computed** — fixed by a declared function over declared inputs in one content address space: a content hash
>   (core §1.2), a chunking (CONTENT §3.6), a merge under deterministic ordering (REVISION §7.2), a pure compute result
>   (COMPUTE §8.1), or any function a convention declares with the same property; or
> - **a statement** — authoritative only as its signer's (core §1.4, §3.5), and only when its signature verifies.
>
> A convention that publishes a value for others to check **MUST** say which road it is on. **A value is computed only
> if its function and inputs are declared and its content hash format is named; otherwise it is its producer's
> statement**, however it was produced.

> **C2 — A difference in a computed value is a defect `[MUST]`.** Two peers holding different values for the same
> declared function, the same inputs and one content hash format: at least one of them computed wrongly. A reader
> **MAY** recompute to decide which. A difference across formats, or over different inputs, is not a defect and
> **MUST NOT** be reported as one.

> **C3 — A difference between statements is information `[MUST]`.** Two signers' values at one peer-relative path
> (core §1.4) are two statements. Neither is wrong for differing; nothing in the protocol makes a peer-relative path
> any one peer's. A reader **MUST** report the difference when it compares them, and **MUST NOT** resolve it on any
> signer's behalf or present one signer's value as another's (`SYSTEM-DATA-EXCHANGE` §2.3 rule 3).

> **C4 — Converging is a reader's declaration `[MUST]`.** A reader converges with chosen signers by adopting a declared
> function over their statements: a merge strategy with deterministic ordering, a reconciliation rule, an index
> function. The output is then computed (C1), and C2 holds between every reader that adopted the same declaration over
> the same inputs. **A convention MUST NOT make convergence a property of a path or of a subject**; it names the
> declaration a reader may adopt and whose copy of it governs.

> **C5 — Attribution never enters a computed value `[MUST NOT]`.** Who computed a value, when, in what environment, and
> what it was meant to be are a statement by the evaluator **about** the value, carried beside it and pointing at it by
> hash (the commit metadata of REVISION §1.2; the evidence of `SYSTEM-DATA-EXCHANGE` §2.2). A convention **MUST NOT**
> place attribution inside a value it declares computed: a value that names its evaluator cannot be produced by a
> second evaluator, and so is a statement (C1).

**What this does not change.** Who may write a path is unchanged: a peer writes anything in its own tree, under its
grants (core §1.4 layer 1). Signature verification is unchanged (core §3.5, §7.3). A peer's use of its *own* state is
`PROPOSAL-A-TREE-PATH-IS-DATA-FROM-WHOEVER-WROTE-IT-AND-A-PEER-TAKES-AS-ITS-OWN-ONLY-A-ROOT-IT-COMPUTED-OR-A-HEAD-IT-SIGNED`,
which is C1 applied to the two values `EXTENSION-TREE` keeps in a peer's tree; this chapter is the same rule for values
read from other peers.

## §3 The data-exchange authority axis, re-cast

The data-exchange proposal's §6.5 axis classifies **subjects**, which its §6.1 names independently of where they are
reached, and its §6.2.4 already says each contributor *"owns only their own namespace"*. It is not a claim that a path
has an owner, and it survives. Its table is re-cast in C1–C4's terms, and the words that read as a property of the
subject change:

| value | what a reader converges to | stated as |
|---|---|---|
| `owned` → **single-signer** | one signer's signed succession | what that signer stated at a point in its succession is fixed by its signature; two readers holding different values at one point: one is stale or wrong |
| `shared` → **declared** | a declared function over declared signers' legs, each leg one signer's | computed for every reader that adopts the declaration (C4); C2 holds between them. The declaration names the party whose copy of it governs (§6.5 there, unchanged) |
| `ownerless` → **undeclared** | nothing declared | each reader's gathered view is that reader's statement (C3); two readers may adopt one view, which closure makes possible |

The cells *"convergence REQUIRED"* and *"convergence FORBIDDEN"* are replaced by *"C2 holds among adopters"* and *"not
implied; the reader's decision"*. Nothing in the axis has landed (`SYSTEM-DATA-EXCHANGE` 0.3 specifies closure only),
so the re-casting moves no published text. Whether the renamed values are the right final words is left to that
proposal's next revision.

## §4 Instances

| artifact | the computed value | the statement beside it |
|---|---|---|
| a version | the version entry `{root, parents}` | the author's commit record (the repository convention's) |
| a build | the output root for (recipe, input closure, environment) | the builder's record: who built, when, on what |
| a compute result | the result hash | nothing, unless a convention adds an evaluator record |
| a chunked file | the chunk and blob hashes | — |
| a merge two peers each ran | the merge version, under deterministic order | each merger's own record, if any |
| an index | the index, when it is a pure function of declared sources | the indexer's statement of which sources it read |
| a head, a branch, a published root | — | the publisher's statement of what it ships |
| an observation of an external system | — | the observer's statement; the external system's own identifier is the observer's evidence |

## §5 Rows a check set must drive

**Authored; not yet exercised.**

| row | expects |
|---|---|
| two peers merge the same two versions under deterministic ordering, one implementation corrupted to differ | the comparison reports a defect on the computed value (C2) |
| the same merge under caller-perspective ordering with an asymmetric strategy | the two results differ and are **not** reported as a defect: the function was not the same declaration (REVISION §7.2's caveat) |
| two signers bind different values at one peer-relative path | the reader reports a difference, keeps both under their signers' namespaces, and attributes each to its own signer (C3) |
| one content under two home formats | different hashes, not reported as a defect (C2, core §1.2a) |
| a value declared computed that carries its evaluator's identity | a second evaluator cannot reproduce it; the convention under test is non-conformant (C5) |
| control | equal computed values compare equal; one signer's statement read from two holders compares equal |

## §6 Review — the seven questions

1. **Rules added and removed.** +5 (C1–C5), each a statement of rules that exist for single artifacts. The
   data-exchange axis's two convergence cells are replaced, not added to.
2. **Remove-one.** C1: conventions keep publishing names that look computed and are not (the recipe, the site
   bundle). C2: a format or input difference is reported as corruption. C3: a reader resolves two parties'
   statements on their behalf. C4: conventions make agreement a property of a path or subject. C5: the next
   convention puts an author into a value meant to converge, as REVISION and COMPUTE each had to undo.
3. **Derivation.** Every clause is expressed with existing parts: content hashing, signature verification, the local
   view, and the determinism already required of REVISION's merges and COMPUTE's evaluation. No new operation.
4. **Defect first.** One landed (the site bundle's unqualified byte-identity), one deployed (a tarball hash used as a
   computed name), two in drafts (§1's table).
5. **The ledger.** +5 normative sentences in a composition document; −2 cells in a draft.
6. **Reduction verdict.** *Already covered* for each single artifact (core §1.2, §3.5; CONTENT §3.6; REVISION §7.2;
   COMPUTE §8.1); this states the general form once, so that conventions cite one home instead of re-deriving it. If
   review finds the general statement adds nothing a convention author would miss, it reduces to a cross-reference in
   `GUIDE-APPLICATION-DEVELOPMENT` and C1–C5 drop.
7. **Band and regime.** Band A: it follows from content addressing and the authority model, and admits one answer.

## §7 What this does not establish

It does not specify how a reader obtains a prefix's root without enumerating it (the operation every comparison needs
on every pass), how following and position are kept, or any record type: the commit record, the build record and an
index's source statement are each their own convention's. It does not decide the repository convention's open
questions beyond removing the head pin's reason to exist.
