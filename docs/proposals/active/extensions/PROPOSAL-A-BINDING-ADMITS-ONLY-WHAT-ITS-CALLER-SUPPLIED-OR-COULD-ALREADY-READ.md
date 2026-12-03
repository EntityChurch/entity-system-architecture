# PROPOSAL — a binding admits only what its caller supplied or could already read

**Proposes:** ⛔ **a security fix to landed text.** Every extension operation that binds, serves, follows or answers
about an entity it reaches by a hash the request names is brought under one core rule. Under that rule the entity is
admitted only when the principal supplied it in the operation or may already read it, and an inadmissible hash answers
exactly as a hash not held. The rule is the core's (`ENTITY-CORE-PROTOCOL` §6.2, by
`PROPOSAL-POST-0.8.3.33-L-A-HASH-THE-CALLER-NAMES-IS-AUTHORITY-TO-NOTHING`). This document lists its instances, about
thirty sites in nine documents, and gives each one's change.
**Status:** DRAFT 3, Amendment 1 — 2026-11-20 (§12, §13): **the first pass.** §12 names the rows that build and fold now with the core
half, rules the review's eight questions, and adds seven rows. The rest of the class moves to
`PROPOSAL-EVERY-OTHER-OPERATION-THAT-TAKES-A-HASH-IS-AN-INSTANCE-OF-THE-SAME-RULE` (a placeholder). DRAFT 2, Amendment 1 — 2026-11-19 (§11). **DRAFT 2 replaced DRAFT 1 in full.** DRAFT 1 put the rule at the binding, and it failed its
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

## §12 DRAFT 3 (2026-11-20): the first pass

From a reference implementation's review of DRAFT 2 (2026-11-20).
One reference seat drove the class at about 45 sites and wrote 27 failing tests, then drove six rows over the wire at all
three reference peers. Five of the six are open at all three; the sixth (a write-only caller's `409` naming the current
hash) is open at one. **The core floor holds by construction**: every road is an extension operation that takes a hash in
place of an entity. The core half's Amendment 2 rules the review's questions on the rule itself (anchor, references,
exemptions, wielding by reference). This section rules the rest and splits the work.

### §12.1 What the first pass is

**The first pass is every row above that a reference seat has driven, plus the rows in §12.3. It builds and folds with
the core half.** The rows that no seat has driven, and the sites the review found that no row yet states, move to the
placeholder (§12.4), which folds separately. A site in the placeholder is still bound by the core rule once it folds: the
placeholder corrects each extension's text, and the behaviour is the core's.

**Build order:** CONTENT (`get` through the namespace, inline chunks, ingest) · TREE `merge`
(envelope, source, conflict) and TRANSACTION · TREE `diff` and `extract since` · the REVISION family · CONTINUATION and
SUBSCRIPTION arming · COMPUTE closure bindings · SUBSCRIPTION lean notifications · SIGNALING carriage. The first four are
the ones open on the wire.

### §12.2 The review's questions, ruled

| ask | ruling |
|---|---|
| **G-20a-3** | *Readable* is decided from the anchor the request names, by a walk or by an index that answers as the walk would now (core half, Amendment 2, item 1). **REVISION §4.4.10 `find-ancestor` gains a required `prefix`** (§3's row stands). TREE `diff` and `merge` by `source` gain the anchor in §12.3 |
| **G-20a-4** | **A version is in a prefix's history when it is reachable from any reference the history keeps**: its head, its branches, its tags, and its remote-tracking references (core half, Amendment 2, item 2). Every REVISION row above that says *"in this prefix's DAG"* means this. A `fetch` writes the remote-tracking reference under the principal's read at the remote (§4's `fetch` row), so `fetch` then `merge` admits the fetched version with nothing carried between the two |
| **G-20a-5** | **TREE §11's `diff` exemption is an instance of the rule** (core half, Amendment 2, item 3). §4.2's sentence *"operates on stored snapshots — no path-level authorization"* and §11's row are replaced (§12.3) |
| **G-20a-6** | **No exception for wielding by reference** (core half, Amendment 2, item 4). SIGNALING's instance is corrected (§12.3) |
| **G-20a-8** | **CONTENT §4.3's inline chunks and §6.5's table are in the first pass** (§12.3) |
| REVISION `merge` reads `source_envelope` before its path check (review §3 item 6) | **No change.** Storing supplied bytes leaks nothing once holding admits nothing (core L3), as §1's TREE row already says. Admission must precede **binding**, not storage |
| SUBSCRIPTION `Engine.Load` (review §5, S-3) | **Not a text change: a seat defect against landed text.** SUBSCRIPTION §1.1 and §5.6 put subscriptions at `system/subscription/*`; an engine that arms a subscription-typed entity bound anywhere else arms something no subscribe and no direct put to that namespace wrote. A direct put **inside** the namespace is §4's row (never armed) |

### §12.3 Rows added by DRAFT 3

| site | today | change |
|---|---|---|
| **TREE §4.2 `diff`, §11's row** (replaces §3's TREE §4.2 row) | *"Diff operates on stored snapshots — no path-level authorization"*; any held snapshot | **each snapshot is admitted by *supplied* or *readable*.** *Supplied*: its entity and every trie node the diff reads arrived in the request. *Readable*: the request names a `prefix` (new, optional) the principal may `get` under, and the snapshot is that prefix's current snapshot or the snapshot of a version reachable from a reference of its history, which the principal may read. A request with no `prefix` admits by *supplied* only. Otherwise `404 snapshot_not_found`, as for a snapshot not held. §4's note that diff *"does not require tree access"* stays true of a client computing a diff from entities it holds |
| **TREE §5.4 `merge`, `source`** (sharpens §1's row) | — | the anchor is `source_prefix`: the snapshot is admitted as in the `diff` row with `source_prefix` as its prefix. *"The result of an extract the principal could run now"* is withdrawn: it asked the peer to recompute an extract to answer admission, which is a search |
| **TREE §6 `extract`, `since`** | a `since` version names a delta base; the answer differs between a version of the prefix and any other held version | `since` is admitted as a REVISION version is (§1, G-20a-4). Otherwise the answer a `since` not held gets |
| **REVISION §4.4.7 `fetch-entities`** (Amendment 1, item 2) | membership is checked against the caller's `snapshot`, whose root counts as a member | the `snapshot` is admitted first, as a version's snapshot reachable from a reference of this prefix's history. A caller-named root that is not one is `404`, as not held |
| **CONTENT §4.3 inline include; §6.5's table** | a blob's inline chunks are carried out with it; §6.5 says *"Ownership check: None — serves any hash in scope"* | **each inline chunk is admitted as the blob's chunks are (§4's ingest row)**, so a caller's own blob carries out no chunk it could not read. §6.5's row becomes *"the hash is bound under the namespace (§6.4.2), or the topology is single-trust (§6.4.1)"*, matching §6.2's corrected pseudocode |
| **COMPUTE §2.3 `compute/scope`, N4 (with §4.3 `load_scope`)** | *"the resolve rides the authorization already granted to the closure … the closure was authorized at creation"*; a closure reached by a caller-named hash (SA-1, a pre-computed closure as an argument) resolves every `kind:"entity"` binding from the store | **N4 holds for a closure this peer's evaluation created**, which is an entity the peer computed from admitted entities. A closure reached by a hash the request names has each binding admitted by *supplied* or *readable*; an inadmissible binding is `scope_unreachable` (N8), exactly as an unheld one |
| **SUBSCRIPTION §2.3, §4.2, a lean notification** | a caller holding `subscribe` and not `get` receives `hash` and `previous_hash` for every path under the pattern | **a notification names a hash only to a subscriber whose capability covers `get` over the pattern**, checked at subscribe time as `include_payload`'s read is (a pattern subject, core §6.3). A subscription that fails that check is accepted as **hashless**: its notifications carry `subscription_id`, `event` and `uri`, and no hash. Partial coverage is hashless, which fails closed. Both hash fields are already optional, so the type does not change. §2.3's use case, *"react to the fact of a change"*, is kept whole: the fact is the event, and a hash is the content's name, which confirms a guess about the content and is a read |
| **SIGNALING §6.5, *Symmetric origination authority*, Carriage (the wielding phase)** | the dialer delivers the reciprocal grant's hash; the acceptor wields it by naming that hash in an EXECUTE's `capability` field; the dialer supplies the grant from its ledger | **the dialer delivers the grant as an entity, and the acceptor carries it** in the wielding EXECUTE's `included`, like every other capability. The ledger stays as the dialer's record of what it minted and delivered, and is no longer a resolution source. Core §6.5: *a capability named only by hash is not presented* |

### §12.4 What moves to the placeholder

`PROPOSAL-EVERY-OTHER-OPERATION-THAT-TAKES-A-HASH-IS-AN-INSTANCE-OF-THE-SAME-RULE` carries:
- **rows above that no seat has driven:** REVISION §4.4.8 `pull` and §4.4.9 `push` skipping held hashes; REVISION §5.3,
  the delegated merge handler's result (and §5's `max_scope` ruling with it); QUERY §4.1's pathless entities;
  DOMAIN-LOCAL-FILES' reverse write (already carried by its v1.6 proposal);
- **sites the review found that no row states:** IDENTITY `publish-attestation` and the attestation family; REVISION
  `config` and `merge-config` (no path check, and a `409` that names the bound hash); REGISTRY `revoke` and `renew`
  answering by type; HISTORY rollback's `not_in_history` and the other put-only confirmation oracles (§6, shared with
  the core backlog);
- **the second independent review** (§8): the corpus read by subject, every request field typed as a hash, against
  the landed text and not against these tables.

### §12.5 Conformance

§7's rows stand, with the TREE `diff` row reading *"`404 snapshot_not_found`, identical for a snapshot not held,
with and without `prefix`"*. Added: **`extract since`** with a version of `/{P}/other/` (the not-held answer); **a
pre-computed closure** whose binding names H(X) (`scope_unreachable`, as unheld); **a lean subscription** by C on
`/{P}/other/*`, then a bind there (a notification with `event` and `uri`, no hash); **a wielding EXECUTE** that names a
reciprocal grant by hash without carrying it (refused as a capability not presented). The reviewing seat's register
(`TestHoleWire`) drives six of these over the wire already; its rows are requirements a check set meets, and they are
the seat's.

### §12.6 Review — the seven questions, for the delta

1. **Rules added and removed.** No new rule: every row is the core rule's instance. One sentence withdrawn (TREE §5.4's
   *"result of an extract the principal could run now"*), one exemption replaced (TREE §4.2 and §11), one resolution
   source retired (SIGNALING's ledger lookup).
2. **Remove-one.** Without the `diff` row, any held root lists a private subtree. Without the COMPUTE row, a closure is
   a read of any held entity. Without the SUBSCRIPTION row, `subscribe` is a read of every hash under a pattern.
   Without the SIGNALING row, the corpus keeps two ways to present a capability.
3. **Derivation.** The core rule (`-L` §3) and its Amendment 2.
4. **Defect first.** Each row is a failing test at one reference seat, and the first four families are open on the
   wire at all three.
5. **The ledger.** +0 MUST; one optional request field (`diff.prefix`); −1 resolution source.
6. **Reduction verdict.** The split leaves one rule and two documents of instances: one for what is driven, one for
   what is not.
7. **Band and regime.** Band A: an authority invariant.

## §13 Amendment 1 to DRAFT 3 (2026-11-20): what building the first pass found

From a reference implementation's build of the first pass (2026-11-20). Nine findings, ruled with the core half's
Amendment 3. **Two of DRAFT 3's own rulings are withdrawn:** §12.2's G-20a-4 row (it said `fetch` writes a
remote-tracking reference, and in the landed text it writes none) and §12.2's *no change* to staging supplied bytes.

### §13.1 Rows changed or added

| site | DRAFT 3 | Amendment 1 |
|---|---|---|
| **REVISION §4.4.6 `fetch`; §9.5's table** | writes no reference; §12.2 said it did | **`fetch` writes `system/revision/{H}/remotes/{peer_id}`** to the remote head it received, under the handler grant, **after** that version's trie is admitted (core half Amendment 3, item 2). §9.5's table gains the row. `push` keeps its row: after a push, the remote's head is the local head, so both writes mean *their last known version* (§3.1) |
| **REVISION §4.4.8 `pull`, §4.4.9 `push` as receiver, §6.3** | in the placeholder (§12.4) | **in the first pass**, as §4's row: a trie node the remote names is admitted only if it was received in this operation, under the principal's read at the source, or the principal may read it locally. **A held node that is neither is fetched.** Without this row a remote's version can root a trie in a hash held here for someone else, and the reference then makes it reachable |
| **REVISION §9, the references** | — | one sentence: **a grant of `put` over `system/revision/{H}/` administers that history** (core half Amendment 3, item 3). Operations that move a reference are the handler's, and a principal reaches them through the operation, never by `put` |
| **REVISION §4.4.10 `find-ancestor`** | gains a required `prefix` | **stands, and it is a breaking change to one SDK whose `FindAncestor` sends none.** That SDK sends the prefix. An optional prefix with *supplied-only* when absent would make the caller carry the whole graph, which no caller of `find-ancestor` can do |
| **TREE §4.2 `diff`** (replaces §12.3's row) | *readable* includes the snapshot of a version reachable from a reference of the prefix's history | **that arm is withdrawn.** It made TREE's admission depend on REVISION's state. **A snapshot is admitted by *supplied*, or as the current snapshot of a `prefix` the principal may `get` under.** Another state of a prefix is diffed through REVISION §4.4.14, whose versions are history. A caller diffing two snapshots it took earlier carries both tries, or keeps the prefix under REVISION. **Point-in-time TREE `diff` of a non-current snapshot by hash alone is withdrawn**: no peer can tell an old root of this prefix from a root of any other prefix |
| **TREE §5.4 `merge`, `source`** (sharpens §12.3's row) | admitted *as in the `diff` row* | the same narrowing: `source_prefix`'s current snapshot, or supplied. A merge from a version is REVISION `merge` |
| **TREE §5.4 `merge`, `included`; REVISION `merge`, `source_envelope`** (replaces §1's *may stay* and §12.2's *no change*) | supplied bytes are stored before the check | **supplied bytes are staged for the operation, and the peer persists only what the operation binds and the nodes it computes `[MUST]`.** `dry_run` and a refused merge persist nothing. Storing first leaks nothing (core L3), but it lets one principal grow the store without bound, and that was half of an earlier storage defect |
| **TREE §5.4 `merge`, interior nodes** | — | every trie node the merge reads is admitted like a leaf (core half Amendment 3, item 5). Nodes an envelope omits as unchanged are nodes of the target's trie, which the principal reads. **A node that is neither answers as a node not held**, so *held, not admitted* and *not held* give one answer |
| **SUBSCRIPTION §2.3, §4.2, a lean notification** (replaces §12.3's row) | hashless: `subscription_id`, `event`, `uri` | **each field is carried only to a subscriber whose capability would reveal it**, decided at subscribe, over the pattern, as `include_payload`'s read is: **a hash** with `get`, **the `uri`** with `list` or `get`, and otherwise **`subscription_id` and `event` only**. A `uri` is a path name, and under a content namespace or a signature slot the leaf is a hash, so a path is a read wherever a hash is. Partial coverage takes the narrower answer |
| **SUBSCRIPTION, the subscription entity; `Engine.Load`** | the verdict is not stored | **`subscribe` stores the verdict on the subscription entity, as `disclosure` (`hashes`, `paths` or `event`), with the hash of the capability the subscriber carried**, whose entity `subscribe` stores. A loading engine reads both, and arms no subscription without them |
| **SUBSCRIPTION, delivery** | the subscriber's read is checked at subscribe only | **at each delivery the engine checks that the stored capability is still live** (not revoked, not expired, its record held under -K). When it is not, the subscription delivers nothing further and ends. Payload bodies (`include_payload`) are bound the same way. A revoked subscriber otherwise keeps receiving hashes and bodies |
| **SIGNALING §6.5, carriage** | the end state (§12.3) | **the text states only the end state.** Implementations deploy it in two steps: first every acceptor carries the grant, its signature and the granter's identity when it wields (every receiver already accepts this), and only then does any dialer stop resolving a grant by reference. A dialer that stops first refuses every acceptor that has not moved |

### §13.2 Moved to the placeholder

- REVISION §5.1's strategy `additional_bindings` and §5.3's delegated merge result, which bind without admission (§1's
  rows, not yet driven).
- REVISION tag create by `has` (§2's row stands; recorded with its build).
- **CONTINUATION, arming.** `executeDispatch` arms whatever the entry at the path names. *A direct put is never armed*
  (§4) needs a mark no peer keeps, the same finding as core half Amendment 3 item 3. The rule that holds without one
  is core §6.5: the engine presents only a capability it carries, and it carries only what install stored.
- CONTINUATION install's chain resolver, which falls back to the store for parent links and granter identities.
- **CONTENT `ingest` of a blob whose chunks are held only for others.** It ranks first in the placeholder, because
  inline admission (§12.3) rides ingest's bindings.
- COMPUTE `resolve`, which falls back to the content store for any compute-typed entity.
- TREE §6 `extract since`, which admits a REVISION version and so has the same layering as the withdrawn `diff` arm.

### §13.3 Conformance

Added to §12.5:
- **`fetch` then `merge`** of the fetched head: admitted, with nothing carried between the two.
- **A remote whose version names a root held here for another principal**: the node is fetched, and nothing of the
  other principal's is bound.
- **`find-ancestor` with no `prefix`**: the answer a missing required field gets.
- **TREE `diff` of an earlier snapshot by hash, with `prefix`**: `404 snapshot_not_found`, identical to an unheld one.
- **A refused merge, and a `dry_run`, carrying N bytes in `included`**: the store holds none of them afterwards.
- **An interior node held for another principal and not supplied**, against one not held: identical answers.
- **A subscriber with `list` and not `get`**: a `uri` and no hash. **With neither**: `event` only.
- **A subscriber whose capability is revoked after subscribing**: no further notification.

### §13.4 Review — the seven questions, for the delta

1. **Rules.** +1 MUST (staging), +1 stored field pair on the subscription, +1 delivery-time check, +1 reference write
   (`fetch`). −1 admission arm (TREE `diff` by version). Two of DRAFT 3's rulings withdrawn.
2. **Remove-one.** Without the `pull` row, the remote road of the core half's item 2 is open. Without the delivery
   check, revocation does not reach a subscription. Without staging, a refused merge grows the store.
3. **Derivation.** The core rule and its Amendment 3.
4. **Defect first.** Each is a finding from one seat's build against its own code. The `fetch` premise was checked
   against `EXTENSION-REVISION` §9.5's table.
5. **The ledger.** As item 1.
6. **Reduction.** TREE no longer reads REVISION state for admission. The withdrawn arm is served by REVISION's own diff.
7. **Band.** A: an authority invariant.
