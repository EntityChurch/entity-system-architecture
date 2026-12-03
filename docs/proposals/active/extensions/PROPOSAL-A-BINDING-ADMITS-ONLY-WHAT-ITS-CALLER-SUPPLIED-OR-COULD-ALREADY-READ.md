# PROPOSAL — a binding admits only what its caller supplied or could already read

**Proposes:** ⛔ **a security fix to landed text.** Every extension operation that binds, serves, follows or answers
about an entity it reaches by a hash the request names is brought under one core rule. Under that rule the entity is
admitted only when the principal supplied it in the operation or may already read it, and an inadmissible hash answers
exactly as a hash not held. The rule is the core's (`ENTITY-CORE-PROTOCOL` §6.2, by
`PROPOSAL-POST-0.8.3.33-L-A-HASH-THE-CALLER-NAMES-IS-AUTHORITY-TO-NOTHING`). This document lists its instances, about
thirty sites in nine documents, and gives each one's change.
**Status:** DRAFT 2, Amendment 1 — 2026-11-19 (§11). **Replaces DRAFT 1 in full.** DRAFT 1 put the rule at the binding, and it failed its
independent review the same day (§9 keeps that review). DRAFT 2 states the rule once, at the dereference and in the
core, and every site is an instance of it. **For build.** It folds with the core half, when two seats have built both and
§7's rows agree.
**Target:** `EXTENSION-TREE` §4.2, §5.1, §5.2, §5.4, §7.1–§7.2, Appendix A (4.15 → 4.16) · `EXTENSION-REVISION` §4.4.2,
§4.4.4, §4.4.5, §4.4.8, §4.4.9, §4.4.10–§4.4.16, §4.4.19, §5.1, §5.3, §7.3, §9.5 (3.17 → 3.18) · `EXTENSION-TRANSACTION`
§5.1 (0.3 → 0.4) · `EXTENSION-CONTENT` §4.4, §6.3, §6.4.2, §7.1–§7.2 (3.8 → 3.9) · `EXTENSION-CONTINUATION` §1.1, §3.2 ·
`EXTENSION-SUBSCRIPTION` §1.1 · `EXTENSION-QUERY` §4.1 · `EXTENSION-NETWORK` §6.5.6 (one informative sentence) ·
`DOMAIN-LOCAL-FILES` §4.3, §5.2–§5.3 (by the v1.6 proposal that already carries the fix).
**Depends:** the core half, `-L`. **Required by:** `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
H-3 and H-4, and `PROPOSAL-APP-CONVENTION-FILES` F-6, which are rewritten on this rule once it is validated.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of every extension operation that takes a content hash in its request.
**Terms:** caller-named, caller-named hash — a hash that arrives in a request, or inside an entity, trie, envelope or version the request supplied or named, rather than being computed by the peer (`-L` §3)
**Terms:** independent review — a review by a party that did not write the draft, traced from the specifications rather than from the draft's own list
**Terms:** delegated merge — `EXTENSION-REVISION` §5.3's dispatch of a conflict to a custom merge handler
*Supplied*, *readable* and *principal* are the core rule's (`-L` §3).
**Configuration space:** none. One reading (*held is enough*) is removed everywhere.

---

## §0 The rule, and how this document uses it

**The core rule (`-L`, §6.2 as proposed):** when a handler, in service of a request, binds an entity, serves its bytes,
follows a reference from it, or answers whether it is held, and it reaches the entity by a hash the request names, the
entity is admitted only when the principal **supplied** it in this operation, or **may already read** it at a path the
operation names (or by the structure it reads from there). **Holding is never admission.** **An inadmissible hash is
answered as a hash not held**: the same status, code and body, at the same step.

**Every section below is an instance of it.** Where a site has its own not-found answer, that is the answer. Where a site
has none, the change names one. A site that cannot name a readable path admits only what was supplied.

**Two models already in the corpus, which the instances copy:**
- REVISION `fetch-entities` (§4.4.7) answers only for a snapshot referenced by a version in this prefix's DAG, and only
  for hashes in that snapshot's trie.
- COMPUTE's install audit (§3.3 Phase 2b) reads the entity at the path hint under `check_caller_path("get", …)`, and
  refuses `400 no_authorization_path` with no hint.

## §1 Binding a caller-named hash after only a `put` check

| site | today | change |
|---|---|---|
| **TREE §5.4 `merge`, `source_envelope`** | binds every leaf hash of the caller's trie after `check_caller_path("put", target)` | each leaf hash is admitted only if supplied (its entity is in the envelope, keyed by the hash **the peer computes**, never by the map's key), already bound at its target, or readable at `source_prefix` + its relative path. Otherwise `403 capability_denied` (road 1 does not depend on what the peer holds, so it confirms nothing). Atomic: nothing is bound |
| **TREE §5.4 `merge`, `source`** | `content_store.get(params.source)`; `404 snapshot_not_found` only if not held | the snapshot is admitted only if it is readable, as a version root in a prefix history the principal may read, or as the result of an `extract` the principal could run now. Otherwise `404 snapshot_not_found`, alike for not held. Each leaf as above |
| **TREE §5.4, `included` stored before the check** | `content_store.put` of every `included` entry runs first, `dry_run` too | **may stay**: storing supplied bytes leaks nothing once holding admits nothing (`-L` L3). `dry_run` runs admission identically and binds nothing |
| **REVISION §4.4.4 `merge`, `remote_version`; §4.4.12 `checkout`; §4.4.15 `cherry-pick`; §4.4.16 `revert`; §7.3 import** | the version is fetched by hash and its trie bound, checked only by `put` on the paths | **a version is admitted only if it is in this prefix's DAG** (reachable from its head or a ref) **and the principal may read the prefix's history**, or it was supplied in this operation (received by `pull` / `push`). Otherwise `404 version_not_found`. A fast-forward is a merge and is admitted the same way |
| **REVISION §5.1, strategy result and `additional_bindings`** | every returned hash is bound | every returned hash is one of the merge's admitted inputs, or an entity the peer computed from them |
| **REVISION §5.3, the delegated merge handler's result** | `result.data.entity` is bound | the returned entity is admitted only if it is one of `base`/`local`/`remote`, an entity carried in the merge-response's `included` (supplied by the handler, under the caller's authority), or readable by the caller. Otherwise the path stays a conflict entity, as for a malformed response |
| **REVISION §4.4.5 `resolve`** | `content_store.has(resolved)`, then bound | `resolved` is admitted only if it is bound at the conflict's original path or conflict path and the principal may `get` that path. Otherwise `404 resolved_not_found`, alike for not held. **New content is written first** with `system/tree:put`, then resolved by its hash |
| **TRANSACTION §5.1 `execute`** (and §5.3, §5.5, which reuse it) | `put(binding.path, binding.hash)` after only a `put` check; not even `has` | each `binding.hash` is admitted only if its entity is in the request's `included` (supplied), already bound at `binding.path`, or readable by the principal at a path the binding names. Otherwise `403 capability_denied` for the whole transaction, before anything is bound |
| **DOMAIN-LOCAL-FILES §4.3 `write`, content mode** | `content_store.get(params.content)`, then the bytes land on disk | **carried by the v1.6 proposal** (`PROPOSAL-A-READ-DOES-NOT-COPY-THE-FILE-…` DRAFT 4 §3.2 item 6: a bare hash is refused unless supplied or readable). Its `404 content_not_found` merges with *not readable* |

## §2 Pointer writes with no check

| site | today | change |
|---|---|---|
| **REVISION §4.4.11 branch create, `from`** | `tree.put(.../branches/{name}, from)` under the handler grant; nothing checked | `from` is admitted only if it is in this prefix's DAG and the principal may read the prefix's history. Otherwise `404 version_not_found`. **The pointer write stays the handler's; the hash it writes is the caller's, and is judged as the caller's** (`-L`: a hash a principal placed is never made the peer's own act) |
| **REVISION §4.4.13 tag create, `version`** | the same | the same |

## §3 Answering or serving by *held* alone

| site | today | change |
|---|---|---|
| **TREE §5.1, §5.4 conflict `existing_hash`** | reported to a caller who holds only `put` | reported only when a `get` of the target path by the principal would pass `check_caller_path`; otherwise the conflict carries `incoming_hash` and `resolution` only |
| **TRANSACTION §5.1, CAS miss `actual_hash`** | returned to a caller who holds only `put` | the same rule as the merge conflict: present only when the principal may `get` the path |
| **TREE §4.2 `diff`** | *"no path-level authorization"*; any held snapshot | each snapshot is admitted as a `merge` `source` is (§1), or supplied in the envelope. Otherwise `404 snapshot_not_found` |
| **REVISION §4.4.14 `diff`, §4.4.2 `log` `start_at`, §4.4.10 `find-ancestor`** | any held version; `find-ancestor` takes no prefix | every version named is admitted as in §1 (in this prefix's DAG, history readable). **`find-ancestor` gains a required `prefix`.** Otherwise `404 version_not_found` |
| **REVISION §4.4.15–§4.4.16, the parent ladder** | `version_not_found`, `no_parent`, `invalid_parent`, `ambiguous_parent`, `parent_not_found` disclose a held version's shape | the version is admitted first (§1). The ladder then answers about an admitted version, whose parents are history the principal may read, and stays as it is |
| **REVISION §4.4.19 `fetch-diff`, `base`** | `404 base_not_found` vs `400 base_not_a_version`: a three-valued oracle over the store | `base` is admitted only if it is a version in this prefix's DAG and the principal may read the history. Otherwise `404 base_not_found`. **`base_not_a_version` is retired** |
| **CONTENT §4.4 handler-mediated `get`** | the handler checks it manages the blob and that the chunk is in the blob's list; the list is caller-authored | a chunk is served only if the blob is admitted for the principal and the blob was admitted **with its chunks supplied or readable** (§4). A blob whose manifest lists a chunk nobody supplied is not admitted (§4) |
| **CONTENT §6.2 `get`, namespace-scoped topology** (Amendment 1) | `handle_get` reads `content_store.get(hash)` for every requested hash. §6.4.2 says a namespace-scoped `get` resolves through `tree:get({namespace}/{hex(H)})`; the pseudocode never does. A reference built from the pseudocode serves any held hash to any caller with `get` on any namespace | **§6.2's pseudocode resolves through the namespace binding** under the namespace-scoped topology, as §6.4.2 already states, and only the single-trust arm reads the store directly. The namespace is the operation's anchor (core -L Amendment 1). A hash not bound under the namespace is `missing`, exactly as an unheld one |
| **QUERY §4.1, `content_store` scope** | *"pathless entities pass if type authorized"* | a pathless entity is in a result only if the principal supplied it. Otherwise it is not readable at any path and is excluded. `ref_filter`'s per-result `check_caller_path` already conforms |

## §4 Following a hash inside an entity a caller wrote, or inside a remote trie

| site | today | change |
|---|---|---|
| **CONTENT §6.3 ingest, §7.1–§7.2 transfer** | a chunk already held is skipped, so a blob is *complete* from chunks held for others | a blob is admitted only when **every** chunk it names was supplied in this operation or is readable by the principal. A held chunk that is neither is fetched or sent like a missing one; storage still dedups |
| **CONTENT §6.4.2, a namespace binding** | the blob is checked; its chunks are not | the blob's admission is the ingest's (above), so its chunks were admitted with it. A merge into a namespace is a merge (§1) |
| **REVISION §4.4.8 `pull`, §4.4.9 `push` (receiver), §6.3** | a hash already held is skipped, then bound | a hash the remote's trie names is admitted only if it is received in this operation, under a read the principal is authorized for at the source, or the principal may read it locally. **A held hash that is neither is fetched.** Unchanged trie nodes a `fetch-diff` omits are nodes of the local base, which the principal reads, so they are admitted |
| **REVISION §4.4.6 `fetch`, `remote_prefix`** | whose capability is presented at the remote is unstated | the principal's (core §6.8 row 1), never the peer's session capability. One sentence |
| **CONTINUATION §1.1, §3.2 step 4; SUBSCRIPTION §1.1** | a direct `tree:put` to `system/continuation/suspended/*` or `system/subscription/*` *"is permitted but bypasses"* validation, and the engine later wields the capability hash the entry names | **the engine wields only authority its own validating operation stored** (install, subscribe), never authority named by hash in an entry it did not write. A direct-put entry is never armed. CONTINUATION's `404 dispatch_capability_not_found` and `403 embedded_cap_unauthorized` merge as core §6.5 already requires: a capability not carried is not presented |
| **TREE §7.1–§7.2 view `create`, `capability`** | *"MUST reference a valid capability in the content store"* | **the capability is carried in the request and its leaf grantee is the author** (core §6.5: named only by hash is not presented). Otherwise `403 capability_denied`, and `capability_not_found` is retired |
| **DOMAIN-LOCAL-FILES §5.2–§5.3 reverse write** | follows `file_entity.data.content` under the handler's grant | **carried by the v1.6 proposal** (§3.2 item 3: a chunk held locally stands in for a fetch only when a handler record in the same root references it). `-L`'s *a hash a principal placed is never made the peer's own act* is the rule it rests on |
| **NETWORK §6.5.6 `published-set`** | serves the closure reachable from a published root | **no change; an informative sentence**: the published set is only as sound as admission upstream, which this proposal closes. `whole-store` serves every stored hash by declaration, so under it nothing is secret, and a deployment choosing it says so |

## §5 What A-K34-1 adds: what bounds the delegated merge

§5.3 says the caller's capability authorizes the dispatch to a custom merge handler, never the revision handler's grant,
and cites core §6.8. Row 1 there is the caller's capability **and** the handler's serve bound. §9.5 pins the revision
handler's `max_scope` to `system/tree`, so **no conformant peer can make the dispatch** (one kernel measured it refused
`403 capability_denied` on a default peer).

**Ruled:** §9.5's `max_scope` gains one entry, `{handlers: {include: ["*"]}, resources: {include: []}, operations:
{include: ["merge"]}}`, and the delegated `EXECUTE` carries no `resource`. Row 1 then holds as written. The caller's
capability must reach `merge` at that handler, so no caller gains a reach it lacks. The bound only narrows, and the
revision handler's own grant stays out of it. **The cost §6.8 names for any declared `max_scope` applies:** a misfiled
own-behalf dispatch to a merge handler would be authorized by a principal. The handler's **result** is admitted by §1's
row, so a custom handler cannot return a hash the caller could not read.

## §6 Residue, recorded and not closed

- **A put-only caller's confirmation oracles**, inherent to compare-and-set on a path the caller may write: core `put`
  with `expected_hash` (409 against 200), merge `dry_run`'s `skipped` count, HISTORY §4.3.2 rollback's `not_in_history`.
  Each confirms a guess about a path the caller may write, and reveals no hash it does not already know. It is shared
  with the core. Recorded for the core backlog.
- **CONTENT §6.2 under the single-trust topology** serves any held hash in scope. That is the topology's declaration
  (§6.4.1, opt-in): every principal with `content:get` reads everything. Under it this rule changes nothing, and the
  topology must be declared, as it already must.

## §7 Conformance — the requirements a check set must satisfy

Requirements, not vectors. **Nothing here has been exchanged between two implementations.** The rig is the same for
every row:
- principal C holds `put` and `get` on `/{P}/c/` only;
- the peer binds entity X (bytes C never received) at `/{P}/other/x`;
- prefix `/{P}/other/` is versioned, and its history is not readable by C.

**Every refusal row is checked byte-identical against the same request naming a hash the peer does not hold.**

| row | drive | correct |
|---|---|---|
| merge, envelope | trie `{x: H(X)}` without X | `403`; nothing bound. With X included: `200` |
| merge, source | a held snapshot naming H(X); then one not held | `404 snapshot_not_found`, both identical |
| transaction | binding `{/{P}/c/x, H(X)}` | `403`; nothing bound |
| checkout / merge / cherry-pick / revert by version | a version of `/{P}/other/` | `404 version_not_found`, as for a hash not held |
| branch / tag | `from` / `version` = a version of `/{P}/other/` | `404 version_not_found`; no pointer written |
| resolve | `resolved` = H(X) | `404 resolved_not_found`, as not held |
| fetch-diff | `base` = H(X); a version of `/{P}/other/`; a hash not held | `404 base_not_found`, all three identical |
| diff (TREE, REVISION), log, find-ancestor | snapshots or versions of `/{P}/other/` | the not-found answer, identical |
| conflict / CAS, write-only | C holds `put`, not `get`, at the target | no `existing_hash` or `actual_hash` |
| ingest | a blob whose chunk list names a chunk of X, chunk not supplied | the blob is not admitted; `get` of its bytes at C's path fails as not held |
| pull | a remote trie naming H(X), the remote never sending X | the peer fetches X from the remote, or binds nothing; it never binds the local X |
| subscription / continuation by direct put | an entry naming a capability C never held | never armed; no delivery, no advance |
| view create | `capability` = a held token not carried | `403` |
| delegated merge | a custom handler returning H(X) | the path stays a conflict entity |
| delegated merge, authorized | the caller holds `merge` at the handler | the handler runs (A-K34-1) |

## §8 Before routing

- **The independent review is done** (§9) and its direction is taken. DRAFT 2 owes a **second** independent review,
  traced from the landed text rather than from this document's tables. A survey of the corpus by subject (every request
  field typed as a hash, in every `specs/` document, 2026-11-19) is where §1–§4 come from. It found no site in GROUP,
  ROLE, IDENTITY, ENCRYPTION, ATTESTATION or QUORUM, and INBOX's carried request is supplied.
- **Read at the other implementations.** One kernel's merge handler was read (it binds each incoming hash after only a
  `put` check). The other sites are unmeasured.

## §9 History — DRAFT 1 and its independent review

DRAFT 1 (2026-11-07) placed the rule at the binding primitive (`EXTENSION-TREE` §5.4a) with three roads (supplied,
already bound, readable at a named path) and instances in TREE, REVISION §4.4.5/§4.4.19/§5 and CONTENT §6.4.2. **Its
independent review, the same day, found the rule at the layer where the symptom showed while the class is wider:**
any server that dereferences a caller-named hash, by binding it, serving it, or following a reference to it, is a road.

| # | blocker | DRAFT 2 |
|---|---|---|
| R-1 | hash-only binding outside merge: TRANSACTION §5.1, and its CAS miss returning `actual_hash` | §1, §3 |
| R-2 | the *peer's own bindings* carve-out launders a caller-named version (branch, tag, import, checkout, cherry-pick, revert, merge by version) | §1, §2; the carve-out is keyed on who supplied the hash (`-L`) |
| R-3 | the bound entity's references: core `put` supplies an entity naming foreign hashes, and reference-following servers serve them | the rule is at every dereference (`-L`); §3, §4 |
| R-4 | write by caller-named blob hash (LOCAL-FILES) | §1, carried by the v1.6 proposal |
| R-5 | road 1 trusted `included`'s keys | *supplied* is the hash the peer computes (`-L` §3, §1 here) |
| R-6 | road 1's fetch arm reduced to *held*, and fetched with the peer's authority | §4: received in this operation, under the principal's read |

The eight further findings are closed as follows:
- *Alike* needs byte-identical bodies at the same step. That is `-L` L2.
- `dry_run` runs admission identically. That is §1.
- The legitimate flows (pull and push, the omitted unchanged trie nodes, a three-way merge's synthesized entity) are
  admitted. That is §4, and `-L`'s *computed from admitted*.
- The missed disclosures (TREE `diff`, REVISION `diff`, the cherry-pick parent ladder, HISTORY rollback) are closed in
  §3. Rollback is residue (§6).
- `included` is stored before the check. That stays, and is harmless under L3 (§1).
- Road 3's canonicalization is core §1.4 and §5.4's, as for any request path.
- Road 2's snapshot-equality oracle is residue (§6).
- A chain's authority is the §6.8 principal's. That is `-L`.

## §10 Review — the seven questions (arch, 2026-11-19, before any seat reads it)

1. **Rules added and removed.** No rule of this document's own: each row is an instance of `-L`. Landed sentences
   replaced, each a reversal of *held is enough*: TREE §4.2's *"no path-level authorization"*; TREE §7.2's *"in the
   content store"*; REVISION §4.4.5's `has` check; REVISION's `base_not_a_version`; CONTINUATION's and SUBSCRIPTION's
   *"permitted but bypasses"*; QUERY's *"pathless entities pass if type authorized"*. Added: `find-ancestor`'s `prefix`;
   §9.5's `max_scope` entry (A-K34-1).
2. **Remove-one.** Drop any row and its site reads the peer's store on a caller's behalf, as §7's rig drives.
3. **Derivation.** `-L` is §6.2's path rule applied to hashes. The instances copy `fetch-entities` and COMPUTE Phase 2b,
   which already conform.
4. **Defect first.** TREE §5.4 as landed, read in one kernel. The survey's four shapes, each in landed text.
5. **The ledger.** About thirty instance sentences, each replacing or tightening one landed sentence. One new required
   field and one `max_scope` entry.
6. **Reduction verdict.** **Merged:** DRAFT 1's own rule (§5.4a, three roads) moves to the core as one rule, so no
   extension restates it. **Already covered:** LOCAL-FILES by its v1.6 proposal; NETWORK and CONTENT single-trust by
   declaration (§4, §6). Searched: every `specs/` document, by the type of each request field.
7. **Band and regime.** Band A throughout. §5's `max_scope` shape is the one interpretive choice, and it follows core
   §6.8's own rule for a declared bound.

## §11 Amendment 1 (2026-11-19): what a reference implementation's read sweep added

A reference implementation built the attack on two roads (a merge, and a direct `system/content:get`) and read the
rest of its own code against this list. The sweep matches it, with three additions and one confirmation:

1. **CONTENT §6.2's pseudocode is the site, not only §4.4** (the row added to §1's table). `system/content:get` served
   any held hash with no write at all.
2. **REVISION `fetch-entities`**: membership is checked against the caller's own `snapshot`, whose root counts as a
   member. That is the *supplied* arm reached through a caller-named root. The row above already bounds it by the
   prefix's DAG; the build checks that the root is the DAG's and not the caller's.
3. **IDENTITY `publish-attestation`**: possibly exposed, not yet driven. To be read at the build, then added or cleared
   here.
4. **Confirmed**: TREE `diff` has no path check, so any snapshot hash, including one carried in `included`, expands to a
   full listing (§1's TREE §4.2 row).
