# PROPOSAL — every normative rule has one home, and every other mention is a reference

**Status:** DRAFT 1 — 2026-12-02; §1 rule 5 amended 2026-12-06 (history beside the specification). **Due: `0.8.4` has shipped.** Applied to the core corpus first, by core `PROPOSAL-POST-0.8.4-B-THE-CORE-TEXT-STATES-EACH-RULE-ONCE-AND-ITS-HISTORY-LIVES-BESIDE-IT`.
**Proposes:** a **uniqueness property** for every specification in the corpus, core and extension alike: each
normative statement — a requirement, a code assignment, an order, a scope, a bound — is stated in **exactly one
home**, and every other place that needs it **refers** to that home and carries no normative content of its own. A
gate enforces it, and a reader tool inlines what a section depends on, so the source can be defined once and still
read whole.
**Depends:** `SPECIFICATION-FORMAT.md` §8.4.2 (a type is owned by one spec and never restated), which this widens from
types to rules · `PROPOSAL-EVERY-TECHNICAL-TERM-IS-DEFINED-IN-ONE-GLOSSARY-AND-A-NEW-TERM-IS-ADOPTED-ON-ACCEPTANCE-NOT-BY-DECLARING-IT`,
the same property for terms · `PROPOSAL-CORPUS-REFERENCE-INTEGRITY`.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: specification authors and anyone building tooling over the corpus.

---

## §0 Why

A specification here is meant to be implementable with the coherence of a program: one definition per rule, every
use bound to it. The core text is not built that way. It restates a rule wherever a reader might be when they need
it — the section that owns it, a code table, the dispatch pseudocode, the conformance inventory — and names which copy
is authoritative. Labelling the authority keeps the labels consistent. It does not keep the copies equal, and a copy
that drifts is a second rule.

**Measured on the core corpus at `0.8.4`:**

| measure | value |
|---|---|
| `ENTITY-CORE-PROTOCOL` | 771 KB, 5,971 lines |
| Passages that declare themselves a restatement or name a normative home | 135 in `ENTITY-CORE-PROTOCOL`, 8 in `ENTITY-CBOR-ENCODING`, 5 in `ENTITY-NATIVE-TYPE-SYSTEM`, 0 in the channel bindings. **A floor:** a restatement that does not say so is not counted |
| §9, *Conformance* | 80 KB: 95 MUST bullets and 12 conformance rows, nearly all restating §1–§7 |
| Pseudocode | 2,765 lines, about 46% of `ENTITY-CORE-PROTOCOL`'s lines |
| Inline revision history (*"(0.8.x — this read …)"*) | 53 paragraphs |
| Declared pointers whose authority moved since they were pinned | 38, reported in reader mode, gating nothing |
| Core revisions whose purpose was to make restatements agree again | six since 2026-09-30; one of them carried 28 such items |

The pre-establishment refusal rule alone was stated at about ten homes. Every defect in its last two review rounds sat
in a restatement, and `PROPOSAL-POST-0.8.3.42-A-BEFORE-ESTABLISHMENT-ONLY-AN-AUTHENTICATE-THE-RESPONDER-CAN-READ-IS-ANSWERED`
DRAFT 4 is this proposal applied to that one rule.

## §1 The rule

1. **One home per normative statement `[MUST]`.** A requirement, a code assignment, an order, a scope or a bound is
   stated in one section of one document. That section is its home.
2. **Everywhere else is a reference `[MUST]`.** Another section that needs the statement names the home (*"§4.2
   governs"*) and adds nothing normative to it: no paraphrase, no partial list, no scope restated. A reference may
   say **what it is for** (*"how a frame ends before establishment: §4.2"*); it may not say **what the rule is**.
3. **Conformance sections are references plus drive notes.** A conformance row names its home and says how a check
   reaches the requirement — the input, where it is driven, what is observable. It does not restate the requirement.
4. **Pseudocode is one of two things, declared.** Either it is the home of an algorithm and the prose refers to it, or
   it is informative and every rule in it is a reference. Never both.
5. **Rationale lives in proposals; history lives beside the specification.** A specification states the rule. Why it
   reads that way belongs to the proposal that changed it. What it read before — version stamps, superseded wording,
   which revision narrowed it — moves to a provenance file per specification beside the repository's `specs/`,
   internal and never published, so the trail stays one file away for anyone digging and is absent from the text an
   implementer reads. `spec hygiene --record` writes it from the diff that removes each entry.
6. **A list after a general rule is illustrative and says so.** A rule is stated by what it binds; where examples
   follow, they follow the general statement, so an omitted example never reads as an exemption.

## §2 Enforcement

- **`spec unique` — a gate.** Each normative statement's home is declared (or derived from where it is defined), and
  a normative sentence outside its home whose subject has a home elsewhere fails. Detection rests on declared homes
  and on normalised-sentence matching across sections; a candidate the gate cannot classify is reported, never
  passed silently.
- **`spec pointers` moves from reader mode to a gate.** A reference whose home moved is re-read before anything
  folds.
- **Every new or amended rule names its home** in the proposal that introduces it, and a fold that edits a home lists
  every reference to it from the gate's index rather than from memory.

## §3 Readability — a reader tool, not restatement

Restatement exists so a reader does not have to chase references. A tool does that instead:

- **`spec context <doc> <section>`** traverses the references a section makes, transitively, and renders the section
  with each referenced home inlined in place and labelled with its source. The source stays defined once; the reader
  sees the whole closure.
- The same traversal serves an implementer or an agent working on one area: give it a section or a subject and it
  emits exactly the text that area depends on.
- Rendered views are generated, never edited, and never a second source.

## §4 Scope and order

1. The core corpus: `ENTITY-CORE-PROTOCOL`, `ENTITY-CBOR-ENCODING`, `ENTITY-NATIVE-TYPE-SYSTEM`, the channel bindings.
2. The extension, SDK, bridge-extension and application-convention specifications, and the guides that restate them.
3. `SPECIFICATION-FORMAT` gains §1's rule beside §8.4.2.

Each document is rewritten in one revision of its own, under its own version, after the gate exists, so the gate
measures the rewrite rather than trusting it. **No obligation moves.** Where the copies of a rule disagree today, the
rewrite does not pick one: the disagreement is filed and ruled as a finding before that document is rewritten.

## §5 Open

1. Whether `spec unique` derives homes from structure alone or needs an explicit declaration per rule.
2. Whether the conformance inventory stays inside each specification or moves to its own document.
3. How references to a home in another document are pinned so that a move is detected across corpora.
