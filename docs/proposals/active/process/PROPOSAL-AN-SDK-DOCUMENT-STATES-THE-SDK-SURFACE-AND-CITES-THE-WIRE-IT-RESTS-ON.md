# PROPOSAL — An SDK document states the SDK surface and cites the wire it rests on

**Status:** DRAFT 1 (2026-11-10)
**Proposes:** an authoring rule for `specs/sdk/` and `guides/GUIDE-SDK-*`: an SDK document specifies the
language-facing surface — names, composition, access level, what a binding adds — and cites the owning
specification for every request type, result type, path, field and status code it uses, rather than restating them.
**Target:** `specs/sdk/SDK-OPERATIONS.md`, `specs/sdk/SDK-EXTENSION-OPERATIONS.md`,
`specs/sdk/SDK-IDENTITY-INFRASTRUCTURE.md`, `guides/GUIDE-SDK-PATTERNS.md`; `SPECIFICATION-FORMAT.md` §10 gains one
sentence on what an SDK document may restate.
**Rests on:** `SPECIFICATION-FORMAT` §10.3 (a rule belongs in one place) · `SDK-EXTENSION-OPERATIONS` §14 (the
extension is the authority and a disagreeing row is the defect) · `ENTITY-CORE-PROTOCOL` §3.9, §6.3 · the review in §1.
**Terms:** SDK surface — what an SDK binding names and composes, as distinct from the wire it dispatches.
**Configuration space:** none.

---

## 0. What an SDK document is for

An SDK document answers *what does a language binding call, and how does it compose what the protocol offers.* It is
read by someone writing a binding, who will also read the extension, because the extension is what their binding
dispatches. **The wire is already specified, once, by its owner.** A second statement of a request type in an SDK
document says nothing the owner does not, and it is a second home for a fact the owner will go on revising.

## 1. What a review found

A section-by-section review of the four documents against their owners (2026-11-10) found the restated material
wrong almost everywhere it had been restated:

- **Two restatements that leaked authority**, now corrected: a public store-handle `Reassemble`, which
  `EXTENSION-CONTENT` §3.4 forbids, and a revocation cascade that unbinds caps, which `EXTENSION-IDENTITY` §6.4
  replaces with markers because unbinding revokes nothing.
- **A tree surface the core does not have**: `list` and `remove` presented as operations with their own entry shape
  and a MAY where the core has a MUST (`ENTITY-CORE-PROTOCOL` §6.3: a listing is `get` on a path ending `/`, returning
  `system/tree/listing`, and a removal on an unbound path answers `404`).
- **Pre-path-as-resource request shapes** across the per-extension sections — targets in params, fields renamed,
  operations described as SDK compositions that are handler operations.
- **Status codes and code names that drifted**, and **version citations many revisions stale**.
- **Duplication inside the SDK tier** that had itself diverged: one configuration-directory layout in two documents,
  four recipes for one sync.

**Of the 51 schema blocks the SDK documents restate, 4 are pinned to a source** (`spec sdksync`). The other 47 had no
check, and the review is what 47 unchecked restatements look like after a year of the owners moving.

## 2. Ruling — the SDK states the surface, the owner states the wire

1. **An SDK document MUST NOT restate a request type, a result type, a path layout, a field list or a status-code
   table that an owning specification defines.** It names the owner's type and section: *"`list(prefix)` dispatches
   `system/tree:get` on `prefix/` and returns `system/tree/listing` (`ENTITY-CORE-PROTOCOL` §3.9, §6.3)."*
2. **An SDK document MAY state what the binding adds**, and that is its normative content: the binding's name for an
   operation, its arguments in the language's idiom where they map one-to-one onto the owner's fields, which access
   level exposes it (L0/L1), what it composes (`EnsureClosure`, the standing follow), and any constraint the SDK adds
   on top of the owner — never one that contradicts it.
3. **Where an SDK binding presents a different shape** (a list for a map, an exception for a status), the SDK states
   the mapping and the owner's shape it maps from, so a reader can check it.
4. **A worked example is informative** and is checked against the owner when the section around it is edited.

**Why not pin every block instead.** `sdksync` pins prove a restated block is byte-identical to the span it copied at
the last review. That keeps a restatement honest; it does not make it useful, and it charges every owner revision a
second edit in a document that adds nothing at that point. The pins stay for what an SDK document legitimately
quotes; the rest is replaced by the citation.

## 3. The work, in order

| # | document | what changes |
|---|---|---|
| 1 | `SDK-OPERATIONS` §3.3–§3.4, §3.9, §16.1 | `list` and `remove` are restated as bindings of `get` and `put` with the core's listing type, ordering, paging and `404` (done in 1.16) |
| 2 | `SDK-OPERATIONS` §7.1, §11, §12 | status codes and capability operations cite core §3.3, §4.7, §5.2a, §6.1, §6.2 rather than restating them |
| 3 | `SDK-EXTENSION-OPERATIONS` §2–§13 | each per-extension section keeps its SDK names and compositions and replaces its schema blocks with the owner's type names; §4 states that every revision operation is a handler operation (as §14.1 already does); §16's answered questions close |
| 4 | `SDK-IDENTITY-INFRASTRUCTURE` §5, §8, §10 | request shapes cite ATTESTATION §6, QUORUM §6, IDENTITY §6; the configuration-directory text has one home (`SDK-OPERATIONS` §15) and the other points at it; GROUP is no longer a placeholder |
| 5 | `GUIDE-SDK-PATTERNS` | the examples are checked against their owners (`path_prefix` not `path_filter`, transport-profile paths, the handler manifest, compute install); it gains a version header |
| 6 | `SPECIFICATION-FORMAT` §10 | one sentence: an SDK document is a binding over specifications it cites, and restates none of them |

Each row is its own revision of its document. Row 5 changes a guide that implementers build from, so it is announced when it lands.

## 4. What this does not do

It does not decide the SDK surface itself — which bindings exist, what they are called. Those stay as the documents
have them; this changes only where the wire facts live.

## Document history

| draft | date | change |
|---|---|---|
| 1 | 2026-11-10 | first draft |
