# PROPOSAL — every other operation that takes a hash is an instance of the same rule

**Proposes:** the second pass of a security fix to landed text. The core rule (`ENTITY-CORE-PROTOCOL` §6.2, by
`PROPOSAL-POST-0.8.3.33-L-A-HASH-THE-CALLER-NAMES-IS-AUTHORITY-TO-NOTHING`) is that a hash a request names admits
nothing by itself. `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` DRAFT 3 is the
first pass: the instances a reference implementation has driven. **This document holds the rest**: the instances no
implementation has driven yet, the sites found and not yet stated as rows, and the corpus review still owed.
**Status:** PLACEHOLDER — 2026-11-20. **Not for build as text.** It names the work and its scope. Each item becomes a
row, with its change, when it has been read against the landed text. The behaviour is already bound: once the core rule
folds, a site listed here that admits a hash by *held* alone is non-conformant to the core, whatever its own extension's
text still says. This document corrects that text.
**Target:** to be fixed by the rows. Expected: `EXTENSION-REVISION` §4.4.8, §4.4.9, §5.3, §9.5 and the `config` /
`merge-config` operations · `EXTENSION-QUERY` §4.1 · `EXTENSION-IDENTITY` and `EXTENSION-ATTESTATION` (the attestation
family) · `EXTENSION-REGISTRY` (`revoke`, `renew`) · `EXTENSION-HISTORY` §4.3.2 · `DOMAIN-LOCAL-FILES` §5.2–§5.3 (by its
v1.6 proposal).
**Depends:** the core half, `-L`, and the first pass.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of every extension operation that takes a content hash in its request.
*Supplied*, *readable*, *principal* and *caller-named hash* are the core rule's and the first pass's.
**Configuration space:** none.

---

## §1 Why a second document

The first pass folds the instances a reference implementation has turned into failing tests, at the cost the review
measured. The items here are of two kinds: **rows already written whose sites no seat has driven**, and **sites a seat's
read sweep found that no row states**. Folding them with the first pass would fold text no seat has built, which the
lifecycle does not do (proposal → build → validate → fold). Leaving them unlisted would let the first pass read as the
whole class. This document is the list.

## §2 Rows already written, not yet driven

Moved from the first pass, DRAFT 2 text unchanged (see that document's §1, §3, §4):

| site | first pass's DRAFT 2 row | what is owed |
|---|---|---|
| REVISION §4.4.8 `pull`, §4.4.9 `push` (receiver), §6.3 | a hash the remote's trie names is admitted only if received in this operation or readable locally; a held hash that is neither is fetched | a driven row; the bandwidth cost the core half's §5 names, measured |
| REVISION §5.3, the delegated merge handler's result; §9.5's `max_scope` (A-K34-1) | the result is admitted only if one of the merge's inputs, carried in `included`, or readable by the caller | a seat that can register a custom merge handler |
| QUERY §4.1, `content_store` scope | a pathless entity is in a result only if the principal supplied it | a read of QUERY's whole result path; QUERY's derived index is open in another track |
| DOMAIN-LOCAL-FILES §5.2–§5.3, reverse write | carried by its v1.6 proposal (§3.2 item 3) | that proposal's build |

## §3 Sites found and not yet rows

From a reference implementation's review of the first pass (2026-11-20), and the first pass's Amendment 1 item 3:

1. **IDENTITY `publish-attestation`**, and the attestation family it belongs to. Driven red at one seat. To be read
   against IDENTITY and ATTESTATION's landed text, which an earlier survey found clear (first pass §8); the seat's test
   says otherwise, and the difference is the first thing to settle.
2. **REVISION `config` and `merge-config`**: no path check, and a `409` that names the bound hash.
3. **REGISTRY `revoke` and `renew`**: an answer that differs by the type of the entity a hash names.
4. **The put-only confirmation oracles** (first pass §6): core `put` with `expected_hash`, merge `dry_run`'s `skipped`
   count, HISTORY §4.3.2 rollback's `not_in_history`. Each confirms a guess about a path the caller may write. The core
   one is the core backlog's; whether the extension ones are inherent or removable is this document's question.
5. **Continuation's direct-put advance**, read at one seat and not driven (the first pass's direct-put row covers arming;
   whether advancing is a separate road is open).

## §4 The second independent review

The first pass's §8 owes it: the corpus read **by subject** (every request field typed as a hash, in every `specs/`
document), against the landed text and not against either document's tables. It closes this placeholder: each site it
finds is a row here, and a site it clears is recorded as cleared, by name.

## §5 Conformance

Each row, when written, carries its row in the first pass's rig (§7 there): principal C, entity X bound where C cannot
read, and every refusal byte-identical to the same request naming a hash not held.
