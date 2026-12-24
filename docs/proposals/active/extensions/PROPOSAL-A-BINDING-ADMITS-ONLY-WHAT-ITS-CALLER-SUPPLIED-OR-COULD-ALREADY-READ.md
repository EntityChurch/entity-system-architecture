# PROPOSAL — a binding admits only what its caller supplied or could already read

**Proposes:** ⛔ **a security fix to landed text.** Every extension operation that binds, serves, follows or answers
about an entity it reaches by a hash the request names is brought under one core rule. Under that rule the entity is
admitted only when the principal supplied it in the operation or may already read it, and an inadmissible hash answers
exactly as a hash not held. The rule is the core's (`ENTITY-CORE-PROTOCOL` §6.2, by
`PROPOSAL-POST-0.8.3.33-L-A-HASH-THE-CALLER-NAMES-IS-AUTHORITY-TO-NOTHING`). This document lists its instances, about
thirty sites in nine documents, and gives each one's change.
**Status:** ⚠ **PARTIALLY FOLDED 2026-11-25 (§17), and its REVISION rows at `EXTENSION-REVISION` 3.18 on 2026-12-14** (the list is *Fold* at the end) — **Amendment 14 — 2026-12-14 (§27): a write that binds what is already bound ends no proof.** **Amendment 13 — 2026-12-13 (§26): ARM-REPLAY-2 runs at each wire-triggered site and drives the trigger, whatever the kernel's mechanism.** **Amendment 12 — 2026-12-13 (§25): ⛔ every write that ends or replaces a record ends its proof, the handler's own and any other writer's; ARM-REPLAY-1 is enumerated by the ENDERS; §24.2 holds at each such writer.** **Amendment 11 — 2026-12-12 (§24): ⛔ a proof ends with its record (a signature alone is a replay); *read as absent* is a reader's rule, and a create-if-absent writer treats an unproved record as present.** **Amendment 10 — 2026-12-11 (§23): §22.4's executing handler is the one whose operation makes the access; nothing to read is an answer; §16.1's writer with no principal; a record that arms nothing anchors nothing; an arrival that does not verify is not read and not unbound; own code at three more sites.** **Amendment 9 — 2026-12-10 (§22): ⛔ §20.2 becomes the one list of sites, with four more (COMPUTE's subgraph record, CONTINUATION's records as §4's row already said, an extension's own records, IDENTITY's peer configuration); §20.1 covers a record an extension writes from its own code; and a record that IS the authority it confers is the administration rule's, not §20's.** **Amendment 8 — 2026-12-10 (§21): §16.3's code is `502 incomplete_walk`, not `incomplete_fetch`.** two instances landed with the core rule (`ENTITY-CORE-PROTOCOL` 0.8.3.35): `EXTENSION-REVISION` 3.17 §9.2 (§15.3's gate and per-path answers) and `EXTENSION-COMPUTE` 3.39 §4.2 (§15.4). Every other row stays here, and the document is not complete. **Amendment 7 — 2026-12-10 (§20): ⛔ a record arms only if its own validating operation wrote it, shown by something a tree `put` cannot produce, and no record arms by an absent field; three more sites (REVISION's apply completion, the keep's member record, ROLE's definition observer).** **Amendment 6 — 2026-12-10 (§19): the COMPUTE row is carried by the COMPUTE road proposal, and the TREE `extract since` row is withdrawn.** **Amendment 5 — 2026-11-30 (§18): a liveness check that could not complete is not a verdict; it withholds and ends nothing.** DRAFT 3, **Amendment 4 — 2026-11-23 (§16): the LOCAL-FILES reverse write is a hole by §15.5's rule and closes before the tag**; one refusal code named; *readable* on a handler's own access. Amendment 3 — 2026-11-22 (§15). **Amendment 2 — 2026-11-21 (§14)**: two of Amendment 1's rows corrected (a disclosure level that named a nonexistent operation; a staging site that named an undeclared field), eleven rows from three builds, and the wildcard check-set rule. DRAFT 3, Amendment 1 — 2026-11-20 (§12, §13): **the first pass.** §12 names the rows that build and fold now with the core
half, rules the review's eight questions, and adds seven rows. The rest of the class moves to
`PROPOSAL-EVERY-OTHER-OPERATION-THAT-TAKES-A-HASH-IS-AN-INSTANCE-OF-THE-SAME-RULE` (a placeholder). DRAFT 2, Amendment 1 — 2026-11-19 (§11). **DRAFT 2 replaced DRAFT 1 in full.** DRAFT 1 put the rule at the binding, and it failed its
independent review the same day (§9 keeps that review). DRAFT 2 states the rule once, at the dereference and in the
core, and every site is an instance of it. **For build.** It folds with the core half, when two seats have built both and
§7's rows agree.
**Target:** `EXTENSION-TREE` §4.2, §5.1, §5.2, §5.4, §7.1–§7.2, Appendix A (4.15 → 4.16) · `EXTENSION-REVISION` §4.4.2,
§4.4.4, §4.4.5, §4.4.8, §4.4.9, §4.4.10–§4.4.16, §4.4.19, §5.1, §5.3, §7.3, §9.5 (3.18 → 3.19; §9.2 landed at 3.17) · `EXTENSION-TRANSACTION`
§5.1 (0.3 → 0.4) · `EXTENSION-CONTENT` §4.4, §6.3, §6.4.2, §7.1–§7.2 (3.9 → 3.10: 3.9 is the one-chunker cutover, 2026-12-09, whose §4.4 already scopes step 1 to the request's resource; this document's §4.4 row adds chunk admission on top of it) · `EXTENSION-CONTINUATION` §1.1, §3.2 ·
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
| **DOMAIN-LOCAL-FILES §5.2–§5.3 reverse write** | follows `file_entity.data.content` under the handler's grant | **§16.1 (Amendment 4), before the tag; the remote half stays with the v1.6 proposal.** Was: *carried by the v1.6 proposal* (§3.2 item 3: a chunk held locally stands in for a fetch only when a handler record in the same root references it). `-L`'s *a hash a principal placed is never made the peer's own act* is the rule it rests on |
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

## §14 Amendment 2 to DRAFT 3 (2026-11-21): what three builds and three questioners found

From two reference kernels' builds of the first pass, a third kernel's ten text questions, and an SDK's report that
its two-peer measurements all ran under a wildcard grant. **Two of Amendment 1's rows are corrected because they were
wrong**, not because a seat disagreed: §14.1's subscription row named an operation that does not exist, and §13.1's
staging row named a field that is declared nowhere.

### §14.1 Rows changed or added

| site | before | Amendment 2 |
|---|---|---|
| ⛔ **SUBSCRIPTION §2.3, §4.2, a lean notification** (replaces §13.1's row) | three levels: a hash with `get`, the `uri` with `list` or `get`, else `event` | **two levels: `hashes` (the subscriber's capability covers `get` over the pattern) or `event`.** **No `list` operation exists**: the tree handler has two operations, `get` and `put` (core §6.3; `EXTENSION-TREE` §2), and a listing is a `get` on a trailing slash whose entries carry their `hash` (core §3.9). So no capability reveals a path without its hash, and the middle level could not be reached. **`uri` becomes optional** (a type change). The subscription handler's declared `max_scope` stays `get` only, as `EXTENSION-SUBSCRIPTION` §996 says, and a `list` entry in it is removed |
| **SUBSCRIPTION, the subscription entity; `Engine.Load`** (sharpens §13.1's row) | a loading engine reads the stored verdict and capability, and arms no subscription without them | **the stored verdict is never authority.** A stored record is input a `put` could have written: §1.1 already says a direct `tree:put` *"bypasses the subscribe operation's validation."* At load the engine **re-decides** from the stored capability `[MUST]`. The capability must be held, decode, verify and be live, as at delivery. **Its leaf grantee equals `subscriber_identity`.** It must grant **`subscribe` over the stored pattern**, which is §325's check asked again of the same immutable token: true by construction for any record `subscribe` wrote. **The pattern is absolute.** Disclosure is re-derived under the declared `max_scope`, and the narrower of stored and re-derived is armed. A record failing any of these arms nothing. The stored member is named **`subscriber_capability`** |
| **SUBSCRIPTION, a liveness end** | — | an end caused by the delivery-time check binds §4.7's `lost` marker with `{reason}` = the code the failed check answers (`capability_revoked`, `capability_expired`). **No new vocabulary**: §4.7 already requires a `lost` marker on capability rejection. §5.4's table gains the row |
| ⛔ **REVISION §4.4.6 `fetch`, client mode** (replaces §13.1's `fetch` row's premise) | `fetch` writes `remotes/{peer_id}` after that version's trie is admitted | **`fetch-params` gains `remote`**, as `push-params.remote` has. With it, the peer runs the transfer as `pull` does, and **is authorized as `pull` is: a caller holding only `fetch` is refused `403` before any outbound act.** Without this, a grant of `fetch` meant for reading this peer's history lets its holder make this peer dial a third peer and write this peer's references (a confused deputy). **The reference is `remotes/{peer_id of the responder}`**, never a caller-chosen string. §6.3 step 3 reads: *"a `fetch` naming A (or a `pull`) on B."* |
| ⛔ **REVISION `fetch`, `pull`: what is admitted before the reference** (sharpens §13.1's rows) | the trie of the version received | **the trie of every version the operation makes reachable `[MUST]`**, ancestors included. A remote can otherwise name, in a parent version, a root held here for another principal, and the reference then makes that parent readable. The core rule is the core half's, as its Amendment 5 |
| **REVISION §9.3; `fetch-entities`: a mixed node** | — | **a trie node is served only to a principal who may read every binding beneath it; otherwise it answers as not held.** A hash is a read (§12.3, §13.1), so a node naming an unreadable binding discloses it. **A partial reader cannot follow a whole history by transfer.** Its road is the history of a view (`EXTENSION-TREE` §8) whose every binding it may read. §9.3's *"a peer syncing … only sees paths their capability allows"* is false for transfer and is rewritten to name that road. ⚠ *Residue, stated:* a version's root hash still confirms a guess about a low-entropy binding the principal cannot read |
| **TREE §5.4 `merge`, interior nodes** (sharpens §13.1's row) | nodes an envelope omits are the target's | **the target is the placement prefix of `EXTENSION-TREE` §5.2**: `target_prefix`, then `source_prefix`, then peer-relative paths. *"The caller-filtered current trie"* is the trie **as stored** at that prefix. A re-rooted filtered trie has different hashes and admits nothing |
| **Staging: what persists, and when** (sharpens §13.1's row) | the peer persists only what the operation binds and the nodes it computes | **the bound set is persisted as one step `[MUST]`**: every entity the operation binds and every node it computes, after every check has passed and **before the first binding lands**, so no binding names a hash the store does not hold, and every hook a binding fires reads what the other bindings name. Where `EXTENSION-REVISION` H-11's `applying` record is written, the set is persisted before it. **A refused or `dry_run` operation persists none of it. A supplied entity staged but not bound is discarded when the operation ends** |
| ⛔ **The staging row's sites** (corrects §13.1) | TREE `merge` `included`; REVISION `merge` `source_envelope` | **REVISION `merge` declares no `source_envelope`** (§4.4.4 `merge-params`), so the row named a field that exists at one implementation only. Under MUST-ignore, a peer that does not declare it drops it silently, and one request gets two answers across peers. **The sites are TREE `merge` (`included`, `source_envelope`), REVISION `pull`, a receiving `push`, and `fetch`'s client half.** A REVISION `merge` that takes bytes needs its own proposal and a use case. §4.4.4's sentence licensing a `SourceEnvelope` parameter is removed as hygiene at the fold |
| **TREE §6.2, a withheld leaf** | — | **R1 reaches a leaf value entity exactly when the operation's result carries or depends on its bytes**: extract's `included`, the transfer and closure collectors, and `fetch-entities`' walk. It does not reach walks that read only keys and `value_hash` (enumeration, lookup, diff, merge classification). **§6.2's *"`included` contains what is locally available … Receivers can request missing entities separately"* is removed**: it contradicts §6.2's own MUST that walking the returned root never reaches an entity outside `included`. An extract that cannot resolve a leaf is `502 incomplete_walk`, with `declared_by` the bucket node. ⚠ **Three implementations omitting the leaf alike is agreement among readers of one text, not evidence for the reading** |
| **REVISION: one answer for "not held", per object** (extends §3's row) | four spellings across sites | **version: `404 version_not_found`** at `merge`, `checkout` by version, `cherry-pick`, `revert`, `diff`, `log`'s `start_at`, `find-ancestor`, a branch's `from` and a tag's `version` · **snapshot at `fetch-entities`: `404 snapshot_not_found`** · **base at `fetch-diff`: `404 base_not_found`** · names keep `branch_not_found` / `tag_not_found`. `find-ancestor` answers `null` only for two **admitted** versions, and an inadmissible one is `version_not_found`, never *no ancestor*. `missing` is per hash, inside an admitted snapshot only |
| **COMPUTE §2.3, §4.3: an environment, N4, `content_store_access`** (extends §12.3's row) | — | **an unheld or inadmissible environment is `scope_unreachable`**, as a binding is. §4.3's `not_found` is replaced. **N4 holds within one evaluation only**: spanning evaluations would need a *"this peer created it"* mark, which no peer has. **`content_store_access` admits only when the principal's own authority carries it**: it is a declared whole-store read |

### §14.2 For implementers — how to find this class in your own code

> **The defect shape is a request that names a hash and carries neither the entity nor a path the caller may read.
> It compiles. It passes wherever a peer acts for itself. And its refusal is, by design, the *not held* answer, so it
> gives you nothing to debug from.** Because L2 makes the refusal uninformative on purpose, the class can only be
> found from the caller's side, by search. Search every call site that sends a hash, and check that it also sends
> the entity in `included`, or the anchor: `prefix`, `resource` or `source`.

This is guidance, not a new MUST. It folds into `GUIDE-EXTENSION-DEVELOPMENT` with the rule.

### §14.3 Conformance — a cross-peer check under a wildcard grant drives nothing

**Every row in §7, §12.5 and §13.3 is cross-principal, so every one is void when run under a wildcard grant.** Two
seats found the same shape independently: one SDK's every folder-pull result, and one kernel's every multi-peer relay
row. **Added to §7, and folding into `GUIDE-CONFORMANCE` as a check-set requirement:**

> **A cross-peer check run under a wildcard grant does not drive the guard `[MUST]`.** A wildcard in a fixture
> claims that authorization is out of scope, and that claim stays true only until the feature ships. **A feature that
> crosses a peer boundary has, in its check set, at least one run under the least grant set its own text names. That
> run asserts the positive half and, per grant entry, a negative half with that entry removed.** A feature whose only
> cross-peer coverage runs under a wildcard is **not covered**. A result measured under a wildcard is published with
> that condition stated.

§13.3's row *"A subscriber with `list` and not `get`: a `uri` and no hash"* is **withdrawn** with §14.1's first row. In its
place: **a subscriber holding `subscribe` and not `get` receives `event` only; a record planted by `put` naming a
capability that grants no `subscribe`, or a different grantee, or a non-absolute pattern, arms nothing at load.**

### §14.4 Review — the seven questions, for the delta

1. **Rules.** +4 MUST (load re-decision, all-versions admission, the bound set persisted as one step, a mixed node
   not served) · one disclosure level removed · one field added (`fetch-params.remote`) · one code table · one
   paragraph removed from TREE §6.2 · one staging site removed (REVISION `merge`).
2. **Remove-one.** Without the load re-decision, write access to the subscription slot becomes a change feed. Without
   client-mode authorization as `pull`, a `fetch` grant is a grant to dial out. Without all-versions admission, an
   ancestor version roots another principal's trie.
3. **Derivation.** The core rule; core §3.9 and §6.3 for the operation set; SUBSCRIPTION §1.1 and §325.
4. **Defect first.** Each row is a seat's finding, checked against the landed text. Two were defects in this
   proposal's own Amendment 1.
5. **The ledger.** As item 1.
6. **Reduction.** The subscription disclosure loses a level that no capability could reach.
7. **Band.** A: authority invariants.

## §15 Amendment 3 to DRAFT 3 (2026-11-22): what two more builds found

From two reference kernels' builds of Amendment 2: one kernel's questions and the other's interim readings, and the
sites it had not built. **Two rows below are
holes in this proposal's own text** (§15.4, §15.5). One is a sentence of ours that contradicted §14.1 (§15.1).

### §15.1 An incomplete transfer keeps nothing it received `[MUST]`

§14.1's staging row already names `pull` and `fetch`'s client half as staging sites, and says *"a refused … operation
persists none of it. A supplied entity staged but not bound is discarded when the operation ends."* **A transfer that
does not complete is a refused operation**, so it persists nothing it received. An arch ruling of 2026-11-21 called
persisting the received entries *"harmless"*. **That sentence is withdrawn: it contradicted §14.1**, and it is wrong
in the one case that matters. An existing reference can already reach a version whose entry is not held, below a
`since`. Persisting that entry later makes its root readable through the reference, and a remote that authored the
version chose that root. `-L` Amendment 5 item 1 (*"or persists a version entry a reference reaches"*) governs every
entry a transfer persists, complete or not.

**What a transfer receives is supplied to that operation**, exactly as `included` is to a request. A hook that needs a
signature the remote sent over a statement the transfer binds finds it carried, so a statement synced by `pull`
verifies as one delivered in `included` does.

### §15.2 The bound set includes what a hook binds as the operation's effect

§14.1's *"the bound set is persisted as one step"* reads: **every entity the operation binds, including every binding
its hooks make as that operation's effect, and every node it computes.** A hook may make a carried entity a binding
only when it is bound, or supplied, by the same write. A signature kept over a statement the write binds is that
case. Persisting the bound set without the hooks' bindings leaves a binding naming a hash the store dropped.

### §15.3 A history's readability, and its references `[MUST]`

- **`-L` Amendment 5 item 2's refusal is `403 capability_denied`**, decided by the caller's capability alone, before
  anything is read. It is the same answer whether or not the history exists, so it discloses nothing.
- **It gates every operation that reads a history's references or walks from them**: `log`, `fetch`, `fetch-diff`,
  `diff`, `find-ancestor`, `status`, and `branch` and `tag` `list`, which disclose version hashes.
- **Within an admitted history, `diff` and `status` answer per path** (`-L` Amendment 3 item 6). A path the caller
  cannot `get` does not appear in `added`, `removed`, `changed` or `unchanged`. A history operation that answers per
  path at the holder and returns an excluded path's hash breaks its caller's `exclude`. **That is a
  confidentiality hole**, not a gap to defer.
- **Remote-tracking references are references of the history, and anchors.** `remotes/{peer_id}` is written
  only after the trie of every version it reaches is admitted (§14.1), so every version it reaches was admitted on
  the way in. Excluding it makes a fetched version unmergeable by name, and it closes no hole.

### §15.4 ⛔ COMPUTE Tier 1: being a compute type admits nothing by itself `[MUST]`

`EXTENSION-COMPUTE` `validate_compute_resolvable` Tier 1 returns any held entity whose type is a compute type, for any
caller who names its hash. `compute/literal` carries arbitrary data and `compute/result` another principal's result,
so **Tier 1 is a by-hash read of every compute-typed entity this peer holds**: the defect `-L` names. Tier 1 becomes
membership in the **expression the caller supplied**: a compute-typed entity resolves when it was supplied in
`included`, created by this evaluation (N4, §14.1), sealed into the installed subgraph (Tier 2), or bound at a path
the principal may `get`. Otherwise it is unresolved, the same answer as not held (`scope_unreachable` where §14.1
says so).

### §15.5 ⛔ `DOMAIN-LOCAL-FILES` §4.3 content-mode `write` reads a blob by hash `[MUST]`

A `write` naming `content` reassembles the blob from the store by its hash. **A caller holding `write` can therefore
put any blob this peer holds into a file it can read**: the `-L` defect, live. The hash admits only as `-L`
Amendment 5 item 3 says: bound at `{namespace}/{hex(H)}` with `get` of that leaf passing in `system/content`'s
frame, or supplied in `included`. Otherwise it answers `404 content_not_found`, the answer for not held. **This needs
no LOCAL-FILES design.** It is the core rule applied at one more site, and the bridge text follows at its fold.

### §15.6 Rulings on the interim readings

| reading | ruling |
|---|---|
| **CONTENT `get`: check order** | **The caller's check runs before the binding lookup.** An order whose observable behaviour differs by whether the leaf is bound discloses that it is bound. Authorization precedes handler work (core §5.2) |
| **The current trie for a narrower reader** | **The trie as stored at the placement prefix** (§14.1's TREE `merge` row). A re-rooted, filtered trie has other hashes and admits nothing |
| **A supplied snapshot of the wrong type** | **Supplied → `400 invalid_params`.** The caller sent the bytes, so naming its type discloses nothing. **Named and not supplied → the not-held answer**, because a type answer would confirm a held entity |
| **A subscribe that serves no principal** | **Two cases, and neither stores a record to re-arm.** The peer's own subscription (a lifecycle subscription its own code makes) is the peer's own act. It is armed for the process, re-made by its owner at start, and never re-armed from a stored record, because a record carries no capability to re-decide from. A subscribe that serves no principal and is not the peer's own act refuses `403`, stores nothing (H-13). **A `500` is neither** |
| **A closure's readability** | §15.4 |
| **Carried-only `install`** | **As built.** Carried-only holds for every caller, the owner's SDK included: an owner's authority is its grant, with no exception. The `404 dispatch_capability_not_found` before the creator check is `EXTENSION-CONTINUATION` §3.2's pseudocode order |
| **A pull from the peer itself** | **A sub-dispatch carries its operation's principal.** A `pull` made for a caller dispatches its `fetch` as that caller, and the peer's own pull as the peer's own act. A sub-dispatch with no principal is H-13's refusal, so a self-pull refused at its own `fetch` is a sub-dispatch that lost its principal |
| **`pull`'s outbound credential** | **The session credential is correct.** The remote authorizes this peer under what the remote granted it (core §6.2's presented credential, minted by the target). The local principal's capability was issued here and authorizes nothing there, and propagating it is the confused deputy §6.2 forbids. The caller's `pull` is checked locally, before the outbound act (§14.1) |
| **What is below a withheld node** | **As built.** A node that is not served cannot be walked, so what is beneath it is withheld with it |
| **`diff`, `status`, `branch`/`tag` `list`** | §15.3 |

### §15.7 The not-built sites, against a release line that closes every known hole

| site | hole? | |
|---|---|---|
| TREE staging: a refused or `dry_run` merge stores what it carried | **No.** An entity no binding reaches is readable by nobody (`-L` Amendment 5 item 4), and every binding now admits what it names. The cost is storage | after |
| REVISION §5.3 delegated merge-handler result · §5.1 `additional_bindings` · QUERY §4.1 pathless entities · CONTINUATION direct-put arming | **The placeholder (§6), unchanged**, with one condition on QUERY: **a QUERY that returns a pathless entity to a caller is a by-hash read** and closes before a tag. One that returns none has nothing to close | after |
| COMPUTE Tier 1 | **Yes** (§15.4) | **before** |
| LOCAL-FILES §4.3 content mode | **Yes** (§15.5) | **before** |
| `diff` / `status` per path | **Yes** (§15.3) | **before** |

### §15.8 For implementers: a REVISION operation is authorized by tree grants too

§14.2 gains one sentence. **The grant for a REVISION operation is not only a REVISION grant.** Admission is a
`system/tree` `get` on the prefix (`-L` Amendment 5 item 2), so a follower, a mirror or a folder pull granted
`system/revision:fetch` alone is refused. Mint the `get` beside it. A caller whose readable set is emptied by the
filter is answered `200` with what it may read. **A withheld count would disclose what the caller may not read**, so
the loud answer is the one above: the anchor's `403`, decided by the capability alone.

### §15.9 Review — the seven questions, for the delta

1. **Rules.** +3 MUST (a transfer keeps nothing on failure · COMPUTE Tier 1 · LOCAL-FILES content mode); two code
   rulings; one sentence of ours withdrawn.
2. **Remove-one.** Without §15.4 a compute literal is a read of anything wrapped as one. Without §15.5 a `write` grant
   is a read grant over the store. Without §15.1 a remote picks the root of a version a reference already reaches.
3. **Derivation.** `-L` and its Amendments 3 and 5; core §5.2, §6.2; this proposal's §14.1.
4. **Defect first.** Each row is a seat's finding, checked against the landed text and, for `diff`, against one
   seat's source.
5. **The ledger.** As item 1.
6. **Reduction.** None; two holes close.
7. **Band.** A: authority invariants.

## §16 Amendment 4 to DRAFT 3 (2026-11-23): the reverse write is §15.5's hole by another road

From reading three reference kernels' `DOMAIN-LOCAL-FILES` reverse writes against §15.7's table, and from one kernel's
recorded readings. **The first row is a hole that §15.7 omitted while saying it closed every known one.**

### §16.1 ⛔ `DOMAIN-LOCAL-FILES` §5.2–§5.3: a reverse write reads a blob by a hash a tree writer placed `[MUST]`

**The defect.** A tree write of a file entity under a mapped prefix makes the handler's reverse-write subscription
reassemble `data.content` from the store and write the bytes to disk. The writer chose the hash. The handler reads
the blob under its own grant, so **any blob the peer holds lands on disk at a path the writer holds, and is read back
through that path.** Each of the three kernels loads the blob from its content store with no admission check.

**It is §15.5's hole.** The precondition is a write grant under `local/files` (`system/tree:put` on a mapped prefix,
which every sync peer holds, `DOMAIN-LOCAL-FILES` §7.3). The effect is a read of the store. §15.5 ruled that pair a
hole for the content-mode `write`. §15.7 listed §15.5 and not this road, because §1's table had parked it as
*"carried by the v1.6 proposal"*. That proposal names the same disclosure in its own words, and it has not folded.
**The rule's subject is every road that turns a caller-named hash into bytes on disk, not the operation that carries
the name `write`.**

**The rule — the core rule, at one more site.** A reverse write writes a file only when its blob and every chunk the
blob lists are admitted **for the principal whose tree write placed the binding**, by `-L` Amendment 5 item 3:
supplied in that write, or bound and readable by that principal. A chunk referenced by this handler's own record for a
path **in the same root** (the v1.6 proposal's §3.2 item 3) is also admitted. **Otherwise nothing is written,** the
file on disk stays as it was, and the write waits for its bytes. That is the same as a blob not yet synced (`EXTENSION-CONTENT`
`503 blob_pending_sync`).

**What it costs.** The reverse write must know which principal's write placed the binding. That is the capability §6.8
of the core propagates for attribution (*context propagation*); here it is read to decide the admission, exactly as the
content-mode `write` reads its caller's. A kernel that cannot yet carry it MAY admit only by the handler's own record,
which fails closed: a new file synced into a mapped folder then waits rather than being written. The v1.6 proposal's
remote half — fetching the bytes from the peer that authored the write, through its `get-request` — stays with that
proposal.

### §16.2 §15.7, corrected

| site | hole? | |
|---|---|---|
| **LOCAL-FILES §5.2–§5.3 reverse write** | **Yes** (§16.1) | **before** |

The row joins §15.7's *before* rows. §1's table entry for the reverse write now reads *"§16.1; the remote half stays
with the v1.6 proposal"*.

### §16.3 A fetch round that receives nothing it asked for is answered `502 incomplete_fetch`

§15.1 makes an incomplete transfer a refused operation that keeps nothing, and names no code. Two kernels already
answer `502 incomplete_fetch`. **A remote caller of `pull` sees the code**, so two kernels that pick different codes
diverge at a peer boundary. **The refusal is `502 incomplete_fetch` `[MUST]`**, the same family as `502
incomplete_walk` (`EXTENSION-TREE` §3.8, *a node the walk needed and could not resolve*). It is named here and folds with §15.1.

### §16.4 *Readable* on an access a handler makes on its own behalf

`-L` §3 defines *readable* for a principal. Core §6.8's table has a second row: an access a handler makes **on its own
behalf** is authorized by *"the executing handler's own grant, and only that"*. **For such an access, every predicate
in this proposal that says *readable by the principal* is judged under the executing handler's own grant.** Admitting
any bound blob is wider than that grant. Admitting nothing is narrower than it. A peer-root dispatch (row 3) is not
checked, as §6.8 says. No new rule: this is §6.8 applied to this proposal's predicate, written down because two kernels
read it two ways.

### §16.5 Review — the seven questions, for the delta

1. **Rules.** +1 MUST (§16.1, a road of §15.5's rule); one code named (§16.3); one reading stated (§16.4).
2. **Remove-one.** Without §16.1 a `system/tree:put` grant on a mapped prefix is a read of the store. Without §16.3 a
   remote caller's error handling depends on which kernel it reached.
3. **Derivation.** `-L` Amendment 5 item 3; core §6.8; the v1.6 proposal's §3.2 item 3.
4. **Defect first.** §16.1 was read in three kernels' reverse writes, not inferred.
5. **The ledger.** As item 1.
6. **Reduction.** *Already covered by* `-L` and §15.5: §16.1 is an instance, not a new rule. Searched: every
   `DOMAIN-LOCAL-FILES` operation that turns a hash into bytes (`write` content mode, reverse write, `get-request`).
7. **Band.** A: authority invariants.

## §17 Partial fold (2026-11-25): what landed, what did not, and three holes at one kernel

The core rule folded at `ENTITY-CORE-PROTOCOL` 0.8.3.35 (§6.8). **The test for an instance landing with it: built at two
or more reference kernels, and driven by a check that runs across implementations.** Prose review does not validate a
claim about what a route returns. A census of every row in §1–§4 and §12–§16, read in each kernel's source on 2026-11-25, found that most rows are built at two or three kernels and driven only by
each kernel's own tests.

### §17.1 Landed

| row | landed as | driven by |
|---|---|---|
| §15.3 the history gate and per-path `diff`/`status` | `EXTENSION-REVISION` 3.17 §9.2 | `diff_answers_per_path_under_an_exclude`, `branch_list_needs_get_on_the_prefix` |
| §15.4 COMPUTE Tier 1 | `EXTENSION-COMPUTE` 3.39 §4.2 | `tier1_held_literal_bound_only_where_excluded_is_not_found` |

§15.3's remote-tracking bullet did not land with it. Remote-tracking references are written by `fetch`'s client mode
(§14.1), which is built at one kernel.

§15.5 (LOCAL-FILES content mode) is driven at all three (`write_content_mode_held_not_admitted`). It lands with the
LOCAL-FILES v1.6 proposal that carries the bridge text, as §15.5 says.

### §17.2 Built, not driven across implementations — stays here

Each row is **authored, and not yet exercised across implementations**. A row for each is a requirement on the check
set.
- **Built at all three:** TREE `merge` leaves, `source`, conflict `existing_hash`, interior nodes, the withheld leaf; TREE
  `diff`; REVISION version admission, `resolve`, `branch` and `tag` pointers, `diff`/`log`/`find-ancestor`, the parent
  ladder, `fetch-diff` `base`, `fetch-entities` `snapshot`, `pull` node admission, one not-held code per object;
  SUBSCRIPTION re-decided at load and lean notifications; COMPUTE N4 bindings; LOCAL-FILES reverse write (§16.1; at one
  kernel the peer's own act admits the store, which §6.8's row 3 permits).
- **Built at two:** CONTENT inline chunks; SUBSCRIPTION delivery liveness; REVISION every reachable version admitted
  (§14.1); REVISION mixed node (§14.1); COMPUTE environment access; `502 incomplete_fetch` (§16.3); SIGNALING carriage end
  state.
- **Built at one, or at none:** TRANSACTION (no kernel has the extension); TREE view `create`; CONTENT handler-mediated
  `get`, ingest and namespace binding; REVISION `fetch` client mode; the one-step persisted bound set; §15.1's incomplete
  transfer keeping nothing.
- **Placeholder or after, unchanged:** §15.7's rows, `additional_bindings`, the delegated merge result, QUERY pathless,
  CONTINUATION direct-put arming.

### §17.3 ⛔ Three holes at one kernel, read in its source — they ride the tag

| row | what that kernel does | why it is a hole |
|---|---|---|
| §14.1 **a mixed node** | serves a trie node when any leaf below it is readable (`servable_node`: `readable or not unreadable`) | a principal whose `get` excludes a subtree receives the node, and with it the names and hashes bound under the excluded subtree |
| §14.1 **every version a reference makes reachable is admitted** | walks only the received head's trie | a remote names, in a parent version, a root this peer holds for another principal; the reference then makes that parent readable |
| §14.1 **`fetch` client mode** | authorizes it as `fetch` and keys `remotes/{remote}` on the caller's string | a read grant causes a reference write; and a caller can write the remote-tracking reference of a peer it is not |

The other two kernels are correct on the first two rows. The third is built at one other kernel, correctly, and absent at
the third. **No check in the frozen set drives any of them**, so a clean score on that set says nothing about them.

### §17.4 Divergences that are not holes — triaged

| row | the readings | triage |
|---|---|---|
| version anchors (§1, §15.3) | two kernels count `remotes/*` as an anchor; one excludes it | narrower, fail-closed. A gap only once that kernel has `fetch` client mode. Impl, after the tag |
| §16.3 code | two answer `502 incomplete_fetch`; one answers `502 remote_fetch_failed` | §16.3 pins the code: impl bug, after the tag |
| CONTENT §6.2 order | one kernel looks up the binding before the caller check | both answer *missing*. §15.6 rules the check first. Impl, after the tag |
| COMPUTE environment code | two answer `scope_unreachable`; one `not_found` | §14.1 names `scope_unreachable`: impl, after the tag |
| SIGNALING carriage | one kernel still resolves a grant named by reference from its ledger | not a hole (the grantee check and chain walk run, core `-L` Amendment 2 item 4); the end state is the carried grant |
| supplied arms in version admission and `fetch-diff` `base` | two kernels add a supplied or carried arm | *supplied* admits by the core rule; the rows did not name it. Spec gap in the rows, closed by reading §6.8's *Supplied* |
| delivery-liveness reasons | two kernels emit more reasons than the row's two | the `lost` marker's reason is `result.data.code`; extra codes are the codes. Not a divergence |
| an own-behalf access (§16.4) | narrower at one, wider at one | the wider reading is §6.8 row 3, a peer-root act, which is unchecked. The narrower refuses. Both conformant to the landed text; a row is owed |

### §17.5 The third kernel's delivery liveness, measured from an application (2026-11-28)

§17.2 lists SUBSCRIPTION delivery liveness as *built at two*. The third kernel was measured missing it by an
application host, not by a check. A peer takes back a folder share and revokes the reader's tokens. The reader's own
`tree:get` of the folder then answers `403`, and the peer still delivers the reader's head subscription on the next
edit. The kernel's delivery path checks the deliver token's expiry and nothing about the stored subscriber capability.
A second host measured the other kernel, whose subscription survives the revoke, is never delivered on again, and is
terminated at the next event, binding §4.7's `lost` marker. That is §13.1's row and §14.1's *liveness end* exactly.

**Triage: an implementation hole against this row, not a gap in the text.** The text that answers it is here and not
yet in `EXTENSION-SUBSCRIPTION` §5.4, so a reader of the landed extension who looks for a termination trigger finds
none. That is the cost of a partial fold, and it is why §5.4's row is the first SUBSCRIPTION site to fold. With
`include_payload` the hole discloses content, not only when and where a change happened, so it is the same class as
§17.3's rows.

**A precondition worth stating to every host:** the check can fire only if the withdrawal revokes the token
(`APP-CONVENTION-SHARE` §3.1 Amendment 1, both steps). A host whose take-back only rewrites a policy row sees every
kernel keep delivering, and would attribute it to the kernel.

## §18 Amendment 5 to DRAFT 3 (2026-11-30): a liveness check that could not complete is not a verdict

**The question.** §13.1's *SUBSCRIPTION, delivery* row ends a subscription when its stored capability *"is not"* live,
and §14.1's *liveness end* binds `lost` with *"the code the failed check answers"*. Both name a verdict. Neither says
what happens when the check cannot be completed, because a store read it needs fails. Two implementations withhold the
notification and keep the subscription; a third ends it.

**The rule `[MUST]`.** **Only a verdict ends a subscription.** The verdicts are the ones §14.1 names: the capability is
revoked, or expired, or its record is not held. A check that could not be completed, because a read it needs failed, is
not a verdict. The engine **withholds that notification**, payload included, **binds §4.7's `lost` marker with `{reason}`
`storage_error`**, and **does not end the subscription**; the next delivery checks again. The same holds at load
(§14.1's *re-decided* row): a record whose check could not be completed is not armed and is not destroyed.

**Why.**
1. **Withholding is the property.** §13.1 exists so that a reader who is no longer entitled receives no hash and no body.
   A withheld notification discloses nothing, so ending the subscription adds no protection on a failed read.
2. **An end is justified by what the check says about the capability.** Revoked, expired and *record not held* are
   answers about the capability. A failed read is not an answer about anything, and the next read may succeed. Ending
   on it destroys a subscription whose capability may be fully live, and the subscriber must notice and re-subscribe
   before any later change reaches it.
3. **The core already draws this line.** `ENTITY-CORE-PROTOCOL` §5.1: *"A store failure reading a marker fails the
   operation with `500 storage_error`; it is never read as a marker that is absent."* Reading a failure as a refusal is
   the same move in the other direction: one predicate would answer two ways depending on who called it.
4. **The gap is still visible.** One `lost` marker per withheld event is the record of what was not delivered, and the
   subscriber reconciles by reading, as §5.5 says. A fault that persists produces one marker per event, which is that
   record.

**Homes, by subject:** §13.1's delivery row, §14.1's *liveness end* row and §14.1's load row. All three fold together:
the delivery and end rows into `EXTENSION-SUBSCRIPTION` §4.7 and §5.4, the load sentence with the load row. **No new vocabulary:** `storage_error` is the core's code, and
§4.7's marker already takes a code as its reason.

**The check this moves.** It cannot be driven across implementations, since no check set can make a peer's store fail
on demand. Each implementation keeps its own row: the capability's body made unreadable, a write delivers nothing and
binds `lost` with `storage_error`, the subscription record stays, and once the store reads again the next write is
delivered. **Mutation-red** against an engine that ends the subscription on the failed read.

**The seven questions.** (1) Added: one sentence, deciding an input the rows leave open. (2) Remove it, and two
conformant engines answer one fault two ways: one subscriber keeps receiving changes after the fault clears and the
other has lost them. (3) Derived from §5.1's store-failure rule and §4.7's marker; no new mechanism, field or code.
(4) The divergence was read from three implementations' own reports. (5) Ledger: +1 normative sentence, applied at
three rows. (6) Reduction: §5.1 already governs marker reads; this extends it to the engine's own decision about the
subscription. Searched: `EXTENSION-SUBSCRIPTION`, this proposal's §13–§17, and core §5.1. (7) Band A: an
authorization-adjacent lifecycle rule; disclosure is unchanged.

## §19 Amendment 6 (2026-12-10): the COMPUTE row is carried by the road proposal, and the TREE `extract since` row is withdrawn

**The COMPUTE row (§12.3, extended by §14.1) moves to one home.** N4 holds only for a closure this evaluation created,
and any other closure's environment and bindings are admitted by *supplied* or *readable*. All three kernels built it.
`PROPOSAL-EXTENSION-COMPUTE-A-CLOSURE-S-AUTHORITY-FOLLOWS-ITS-ROAD-NEVER-ITS-BYTES-AND-A-MEMO-NEVER-CROSSES-AN-AUTHORITY`
§9.2 restates N4 and `load_scope` to this row and folds it into `EXTENSION-COMPUTE`. **From this amendment that
proposal is the row's home.** It is not restated here, and it is marked folded here when that proposal folds.

**The TREE `extract since` row is withdrawn** (§12.3's *TREE §6 `extract`, `since`*, its §12.5 check, and §13.2's
placeholder entry). `EXTENSION-TREE` withdrew `since` from `extract` in 3.15, and 4.19 says *"`tree:extract` filters by
`paths` only"*. The row names a parameter the extension does not have. Incremental transport is `EXTENSION-REVISION`
`fetch-diff`, whose base admission is §1's REVISION row. A peer that still accepts `since` on `extract` serves a
parameter no text defines, and removes it.

## §20 Amendment 7 (2026-12-10): the never-armed row, sharpened, and three more sites it covers

**Origin.** One kernel's build report found a completion that reads its authority from a record a tree `put` can write
(the kept-version draft's §3j). Reading the drafts for the same shape found two more. **The rule is §4's row
*CONTINUATION §1.1, §3.2 step 4; SUBSCRIPTION §1.1*: *"the engine wields only authority its own validating operation
stored … A direct-put entry is never armed."* §20 states what that takes, and names the sites the row did not list.**

**Landed:** `ENTITY-CORE-PROTOCOL` §6.8, read whole, the two sentences after *An inadmissible hash*. A `put` over a
handler's managed namespace carries what that handler's **own grant** reaches by following what is written there, and
*"a handler that follows a reference out of an entity a caller wrote follows it for that caller"*. §6.5: a capability
named only by hash is not presented, and a handler that stores authority for later keeps the chain itself. Core decides
the direction. Each site below is an extension design that reads authority from a record, and its fix is in the
extension.

### 20.1 What *stored by its own validating operation* takes `[MUST]`

Re-deciding at load from the stored token (§14.1's SUBSCRIPTION row) is enough only when the token checks **every**
parameter of the act. Where one is a free choice no token checks, such as the version an apply binds or the remote a
keep merges from, a record that names a real stored capability beside a parameter of the writer's choosing passes
that re-check. **So only a record that the validating operation itself wrote arms anything, and the handler can tell
such a record by something a tree `put` cannot produce.** Two ways meet that: the handler retains the record's content
hash when its operation writes the record and arms only a record whose hash it retained, or the record carries a
signature by the peer. The mechanism is the implementation's. The proof covers the record's path and its content
together, because some parameters are in the path (a keep's folder and remote). **No record arms by an absent field.**
A record that names no authority arms nothing. It is never read as *"made locally, by the owner"*: a local act is made
by the same validating operation, under the owner's own capability, and leaves the same proof.

### 20.2 The sites

| site | what reads authority from a record | under §20.1 | home of the change |
|---|---|---|---|
| `EXTENSION-REVISION`, completing an unfinished apply | the completion reads `applying.capability`, so a writer of `system/revision/{H}/applying` names another principal's retained capability and a version of its choosing | only an `applying` record the apply wrote arms its completion. Any other is removed and binds nothing | `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3l |
| the keep draft's member record (`app/files/member { authority }`) | a writer of a member path names another asker's armed capability with a folder and remote of its own choosing, and a member with no `authority` arms the owner's | the member record retires with the folder rework. Whatever replaces it is under §20.1 from its first draft | `PROPOSAL-A-PERSON-S-DEVICE-TELLS-ANOTHER-OF-THEIR-PEERS-WHAT-TO-KEEP-AND-READS-HOW-IT-IS-GOING`, at its retirement |
| `EXTENSION-ROLE` §8.2, §9.6, the definition observer | a definition written by tree `put`, or arriving by sync, runs a cascade that mints for every assignee with no caller | a definition written other than by `define` triggers nothing | `PROPOSAL-ROLE-MINTS-ONLY-UNDER-A-CALLER-S-CAPABILITY-REFUSES-AT-ISSUE-WHAT-ITS-HOLDER-COULD-NOT-USE-AND-DECLARES-ITS-GRANT` R1 |

### 20.3 Rows

The never-armed row's check, for every site that has a wire road to plant a record: a record planted by `put`, naming
a capability the handler really retained for another principal and a parameter of the planter's choosing, **runs
nothing**, and the control (the same operation made through its validating operation) runs. Each home's own rows
drive it (H11-AUTH-3, ROLE-OBSERVE-1). A cross-peer check has not yet driven §20.1, so it is not yet validated.

## §21 Amendment 8 (2026-12-10): §16.3's code is `incomplete_walk`

§16.3 named `502 incomplete_fetch` for a fetch round that receives nothing it asked for, *"the same family as `502
incomplete_walk`"*. It is not a family: it is one condition. The remote did not serve what the version it answered
declares, which is `EXTENSION-TREE` §3.8 R1 (b). `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
H-14 names `incomplete_walk` for the same remote leg. **§16.3's refusal is `502 incomplete_walk` `[MUST]`**, carrying
`missing_hash` and `declared_by` (TREE §3.8 R3), terminal (R5). A kernel that answers `incomplete_fetch` renames it.
A transport failure during the round is not this code: it is the transport's, as H-14's first row says.

## §22 Amendment 9 (2026-12-10): ⛔ one list of sites, five more on it, and a record an extension writes from its own code

**Origin.** Two kernels' build reports on §20. One found two more sites live in its own code, and found that its fix for
one of them broke an extension that writes records of that kind from its own code: after a dropped connection, nothing
redialled. The other asked which list of sites its rows should name, since §20.2 and an earlier routing named different
ones.

**Landed:** as §20. `ENTITY-CORE-PROTOCOL` §6.8, row 1 (*a standing capability a principal armed for this handler to
exercise*) and row 2 (*the executing handler's own grant, and only that*); §6.5, a handler that stores authority for
later keeps the chain itself. Core decides the direction at every site below. Each fix is in the extension.

### 22.0 Which records §20 covers, and which it does not

§20's harm is specific: a `put`-holder makes the handler spend authority that was stored for **someone else**. So §20
covers a record that names authority stored for a principal other than its writer (a retained capability, a
`dispatch_capability`, an installation grant, the authority a mint is `minted_under`), beside a parameter the stored
authority does not check, and any record that arms because a field is absent.

**A record that IS the authority it confers is not §20's.** A role definition or assignment, a peer's initial grant
policy, a filesystem root: each names no stored capability, and what it confers is the peer's own, by the deployment's
design. Landed core already rules that kind for its own records (`ENTITY-CORE-PROTOCOL` §6.2 *Writing policy entries*:
direct `tree:put` there *"also works"*, and *"write authority over `system/capability/policy/` … is authority over
everything an entry there can grant … Grant it as you would grant administration"*), and `EXTENSION-ROLE` §1.3 and
§1.3a.2 rule it the same way for role data. For such a record the extension states that write authority over its
path is administration, and the remaining rule is core's: no road mints with no caller and no own grant to bound it
(core §6.2 *Mints at a caller's request*).

### 22.1 A record an extension writes from its own code `[MUST]`

§20.1 says a record arms only if its validating operation wrote it. Some records are written by code that is not that
operation: an extension that binds records of another extension's kind from its own code, as `EXTENSION-NETWORK` §4.1
binds `maintain-peer`'s continuation graph. **Code that writes such a record is that record's validating operation for
that write, and leaves the same proof** (§20.1: the retained content hash, or the peer's signature). **The authority the
record names is one that code holds itself:** its own grant, or a capability it stored for a caller through its own
validating operation. A record whose proof is missing arms nothing, whoever wrote it. So an implementation that adopts
§20.1 checks every writer of each armed kind, not only the operation that kind belongs to. The defect it prevents is
silent: a record written without the proof is skipped, and nothing reports it.

### 22.2 §20.2, the sites — one list

This table replaces §20.2's, and it is the list every row cites. Where one wire road plants a record at more than one
site, each site is a row.

| site | what reads authority from a record | under §20.1 and §22.1 | home of the change |
|---|---|---|---|
| `EXTENSION-REVISION`, completing an unfinished apply | `applying.capability`, beside a version of the writer's choosing | only an `applying` record the apply wrote arms its completion | `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3l |
| `EXTENSION-CONTINUATION` §1.1, §3.2 step 4: a continuation, and a join | the advance dispatches the record's target, operation and params under its `dispatch_capability`, and mints its `deliver_to` token | §4's row, unchanged: only a record `install` wrote arms, on the forward advance, the join-slot advance and the deadline sweep. A record naming no `dispatch_capability` is still refused as malformed first, because no `install` could have stored it | this proposal, §4's row |
| `EXTENSION-NETWORK` §4.1: `maintain-peer`'s graph | NETWORK's own continuations (on disconnect, on reconnect, the backoff), bound from its own code under its own grant | §22.1: `maintain-peer` is their validating operation and leaves the proof; a graph that survives a restart arms only with it | this proposal, §22.1 |
| `EXTENSION-SUBSCRIPTION` §1.1, and the deliveries it makes into `EXTENSION-INBOX` | a subscription entry names the capability its deliveries run under | §4's row, unchanged: only an entry `subscribe` wrote is armed | this proposal, §4's row |
| `EXTENSION-COMPUTE`: a subgraph record at `system/compute/processes/{id}` | re-evaluation under the record's installation grant, and the result written at its `result_path` | only a subgraph record `install` wrote arms re-evaluation. The proof covers the whole record, since `result_path` and the expression are free parameters the grant does not check | `EXTENSION-COMPUTE`, with the road proposal |
| the keep draft's member record (`app/files/member { authority }`) | another asker's armed capability, beside a folder and remote of the writer's choosing; a member with no `authority` arms the owner's | the member record retires with the folder rework. Whatever replaces it is under §20.1 from its first draft | `PROPOSAL-A-PERSON-S-DEVICE-TELLS-ANOTHER-OF-THEIR-PEERS-WHAT-TO-KEEP-AND-READS-HOW-IT-IS-GOING`, at its retirement |
| `EXTENSION-ROLE` §4, §8.2, §9.6: the observer | a definition or assignment written by tree `put`, or arriving by sync, runs a cascade that mints for every assignee with no caller | not §20's kind (§22.0): role data is the authority it confers. The defect is the mint with no caller, and the observer route is removed. `assign`, `re-derive` and §4.7's resolver read role data as landed §1.3 says, each under its own bound | `PROPOSAL-ROLE-MINTS-ONLY-UNDER-A-CALLER-S-CAPABILITY-REFUSES-AT-ISSUE-WHAT-ITS-HOLDER-COULD-NOT-USE-AND-DECLARES-ITS-GRANT` R1, Amendment 1 |
| `DOMAIN-LOCAL-FILES` §2.5: a root mapping | a host directory, mounted and written back to, named by a record at `system/config/local/files/{name}` | not §20's kind (§22.0): the record is the authority. LOCAL-FILES states that write authority over `system/config/local/files/` is authority over every host directory a root can name, administration | `PROPOSAL-WRITING-A-LOCAL-FILES-ROOT-IS-ADMINISTRATION-AND-THE-HANDLER-S-GRANT-COVERS-EVERY-ROOT-IT-SERVES` |
| `EXTENSION-IDENTITY`: the peer configuration | `peer_config`'s quorum, controllers and `controller_grants`, which arm the arrival hook's controller-capability mint; a record with no `minted_under` has been read as live | only a peer configuration `configure` wrote arms the mint, and no field's absence arms it (§20.1, last bullet) | the identity cluster, `EXTENSION-IDENTITY` §7.6 |

### 22.3 Rows

§20.3's check, for each new site with a wire road to plant a record:

| row | input | expected | control |
|---|---|---|---|
| **COMPUTE-PLANT-1** | a subgraph record bound by tree `put` over an installed one at `system/compute/processes/{id}`, naming the installation grant the peer retains for that installer and a `result_path` of the writer's choosing; then a trigger | no re-evaluation; nothing is written at the chosen `result_path` | the same expression through `install` → it re-evaluates on the trigger and writes its result path |
| **CONTINUATION-PLANT-1** | a continuation bound by tree `put` over an installed one, naming the `dispatch_capability` the peer retains for it and a target of the writer's choosing; then its trigger | nothing is dispatched to the chosen target, and no `deliver_to` token is minted | the same continuation through `install` → it advances |
| **NETWORK-OWN-RECORD-1** (§22.1) | a relationship through `maintain-peer`; the connection is dropped | the peer redials: NETWORK's own reconnect graph is armed | a record of the same shape planted by tree `put` at the same path arms nothing |
| **IDENTITY-CONFIG-PLANT-1** | a `peer_config` bound by tree `put` with no `minted_under` and a quorum, controllers and `controller_grants` of the writer's choosing; then an arrival that would mint | no controller capability is minted | the same configuration through `configure` → the arrival mints |

Each is in process where its extension's planting road has no wire form at the peer under test, and says so. LOCAL-FILES' and ROLE's rows are in their homes. A cross-peer check has not yet driven §20.1, so it is not yet validated.

### 22.4 *Readable* on an own-behalf access, confirmed

§16.4 stands as written: an access a handler makes on its own behalf is judged under **the executing handler's** own
grant (core §6.8 row 2), never the grant of the handler that dispatched to it. A kernel that judges it under the
dispatching handler's grant moves. Where that leaves an extension unable to read what its own operation needs, as
`EXTENSION-ATTESTATION`'s supersede is today, the fix is that extension's declared grant, not a wider predicate.

## §23 Amendment 10 (2026-12-11): which handler executes, a record that arms nothing anchors nothing, and an arrival that does not verify is not read

**Origin.** Three kernels' reports on §20 and §22: one built §22.4 at three sites, one built §22.2's IDENTITY row, one
built §22.1 at twelve sites. Each was built as stated. Nobody waits on this. The sentences below keep a kernel that reads
§22.4 or §22.2 literally from undoing what they rest on.

### 23.1 §22.4's *executing handler* is the handler whose operation makes the access `[MUST]`

§22.4 says an own-behalf access is judged under *"the executing handler's own grant … never the grant of the handler
that dispatched to it"*. An earlier ruling on the tree's row 2 says the opposite in the same words: a handler's own-behalf
**tree** access is judged under the grant of the handler that dispatched to the tree, never under `system/tree`'s.
Otherwise any handler borrows the tree's authority by sub-dispatching to it. **Both are one rule.** The handler whose
operation makes the access is the one whose grant is read. A handler that reads `previous_hash` as a step of its own
operation makes the access. The tree, serving another handler's `get`, does not: it serves the access of the handler
that dispatched to it.

**Proposed text.** §22.4's first sentence gains: *"The executing handler is the handler whose operation makes the
access: never one that dispatched to it, and never one that only serves another handler's access, as the tree serves a
`get` (core §6.8 row 2)."*

### 23.2 Nothing to read is an answer `[MUST]`

Under §16.4, where the executing handler's grant names no read of a namespace, an own-behalf access admits nothing
there, and a hash bound only there answers as a hash not held. That is the predicate working, not a gap. An extension
that needs the read declares it in its grant, as §22.4 says of `EXTENSION-ATTESTATION`. **§16.4 gains:** *"Where the
executing handler's grant names no such read, nothing is admitted."*

### 23.3 §16.1's writer with no principal `[MUST]`

§16.1 admits the reverse write's blob *"for the principal whose tree write placed the binding"*. A writer with no
principal is a handler's own-behalf write. It reached the tree by a sub-dispatch, so by §23.1 it was judged under the
grant of the handler that made it. **That grant, as it stood at the write, is what §16.1 judges the blob under.** It is
never `DOMAIN-LOCAL-FILES`' grant, which only consumes the binding later. A kernel that does not yet record it admits
nothing, as §16.1 already permits: the file waits for its bytes. **§16.1 gains, after its rule:** *"Where the write
had no principal, the blob is judged under the grant of the handler that made the write, as it stood at the write
(§16.4)."*

### 23.4 A record that arms nothing anchors nothing `[MUST]`

§22.2's IDENTITY row names the arrival hook's controller-capability mint. But `peer_config`'s quorum is also the agent
anchor every recognition reads, and `EXTENSION-ROLE` §4.7's recognize-on-attestation mints an initial role from it. A
planted quorum that armed no mint would still have anchored those. **A record without §20.1's proof is read as absent
by every reader of it, not only by the mint §22.2 names.** For IDENTITY: an unproved peer configuration is *not
configured* for the arrival mints, the agent anchor, and every recognition that reads the anchor. The identity cluster's
`EXTENSION-IDENTITY` §7.6 says the record *arms nothing and anchors nothing*.

**`configure` under a chain that leaves every controller capability no lifetime** is refused before its first write,
`403 capability_expired`, whatever `controller_grants` holds. A controller capability is minted for each controller
whatever its grants, so an empty `controller_grants` still asks for a mint that can have no lifetime.

### 23.5 An arrival that does not verify is not read, and is not unbound `[MUST]`

`EXTENSION-IDENTITY` §6.3's arrival half seeds a contact's anchor from a `quorum-publish`. One kernel judges an arriving
publish, in any namespace, and unbinds one that does not verify. Another seeds only from what verifies and writes
nothing about the rest. **The second.** The check that protects is at the reader: a publish that does not verify
anchors nothing (§23.4). Unbinding adds no protection, since the same record can be bound again at once. It is a write in
another party's namespace, triggered by data another party sent. It also destroys a record that may verify later, once
the identity it names arrives. So IDENTITY's own code writes nothing under `/*/system/quorum/*`, and its declared grant
names no such write. A kernel that unbinds stops, and drops the path from IDENTITY's grant. IDENTITY's text says so with
the identity cluster.

### 23.6 Own code at three more sites (core §6.8, `PROPOSAL-POST-0.8.4-C` Amendment 8)

No text moves. Each is the core rule applied, stated so the rows name the same grant.

- **`EXTENSION-TREE` §3.4's root tracker** (the structural summary consumer) is the tree extension's own code: a hook on
  every write. Its writes at `system/tree/root/*` are under the tree handler's grant. A kernel that runs it as the
  peer's own act moves, and declares that grant. `EXTENSION-TREE` states the grant its consumer needs with the other
  declared grants (arch B-515).
- **`EXTENSION-CONTINUATION`'s sweeps and marker collection** are its own code and go through the same enforcement
  point as every other site. That its declared grant covers everything today is a finding about the grant, never a
  reason to leave the writes unjudged. The grant shrinks to CONTINUATION's own records, because each advance runs under
  the `dispatch_capability` its record keeps (§22.2), not under the handler's grant. Stating that grant is owed with
  the other declared grants.
- **`EXTENSION-NETWORK`'s backoff timer** is NETWORK's code and runs under NETWORK's grant, as `-C` Amendment 8 names
  timers. An earlier ruling that it is the peer's own act is superseded.

## §24 Amendment 11 (2026-12-12): a proof ends with its record, and *read as absent* is a reader's rule

From one kernel that built §20.1 at every site of §22.2 on one mechanism and mutation-checked each arm. It found a live
replay in its own REVISION `applying` record, and a writer that §23.4's wording would have turned into an identity
replacement.

### 24.1 ⛔ A proof that outlives its record is a replay `[MUST]`

**The defect.** §20.1 names two ways to tell a record the validating operation wrote: a retained content hash, or the
peer's signature. It does not say when the proof ends. **A signature never ends.** A record this peer signed, then
consumed and unbound, arms again when a `put`-holder binds the same bytes back. That makes a one-shot continuation run
twice and a finished apply re-apply. A replaced peer configuration arms again too, which is a rollback to authority the
owner withdrew. A retained hash has the same flaw unless the retention is withdrawn when the record is consumed. The
kernel measured the replay in its own `applying` record, which was signed alone. A raw write put head back at the
record's `from` and bound the record again, and completion re-applied the version.

**The rule.** §20.1 gains: *"The proof ends with the record. An operation that consumes, replaces or removes the record
withdraws its proof, so the same bytes bound again arm nothing. A signature proves who wrote the record. It does not
prove that the record is still armed, so a signature that can outlive its record is paired with something the ending
operation removes."* The mechanism stays the implementation's.

*Row.* **ARM-REPLAY-1**, at every §22.2 site that consumes or replaces its record. The record is armed and then
consumed, or replaced by its validating operation. A `put` binds the old bytes at the same path, and the record arms
nothing. Control: the record before it is consumed arms.

### 24.2 *Read as absent* decides what a reader may act on, not what a writer may replace `[MUST]`

**The edge.** §23.4 reads an unproved record as absent *by every reader of it*. That is right for every reader that
acts on the record. A writer that writes only where nothing is bound, such as an idempotent bootstrap, is a different
case. If it reads an unproved peer configuration as absent, it mints a new quorum over an existing identity. Every peer
configured before the proof existed would hit that on its first start after the upgrade.

**From first principles.** Read as absent, the record grants nothing, and that is the security property. Read as
present by a writer, the record blocks an overwrite. That can deny a write, but it never grants authority, and the
owner removes the block with an explicit act. Replacing an identity is irreversible. Refusing to replace one is not.

**The rule.** §23.4 gains: *"Absent answers what a reader may act on, not what a writer may replace. An operation that
writes only where nothing is bound treats an unproved record as present. It writes over the record only on an explicit
act of the record's owner, and it reports the record as unproved."* The validating operation itself (`configure`) is
not such a writer. It replaces the record and proves the new one, as before.

*Row.* **ARM-UNPROVED-WRITER-1:** an unproved peer configuration bound, then the bootstrap writer runs → nothing is
written, and the answer names the record as unproved. With the owner's explicit act, the writer replaces the record and
the new record is proved.

### 24.3 The mechanism's names stay the implementation's

The kernel offered its statement type and armed prefix as shared names. **Not taken.** A proof never crosses the wire,
because a record that arrives by sync carries no proof of this peer's and arms nothing (§22.2's *arriving by sync*).
Two kernels can therefore differ in the mechanism and agree on every row. A shared name would be a convention with no
reader.

## §25 Amendment 12 (2026-12-13): every write that ends a record ends its proof, whoever writes it

**From both kernels' builds of §24.** Each ran ARM-REPLAY-1 at every §22.2 site, and each found defects the row as
worded did not reach:
- One kernel failed it at three sites (CONTINUATION, COMPUTE, SUBSCRIPTION). Its proof was built to survive the
  handler's own replacing write.
- The other failed it at two enders the row did not list: a start-up sweep, and a bind that replaced a bound record.
  It also found a second create-if-absent writer.

**And the two kernels read one sentence two ways.** A record is replaced by a writer other than the handler, then the
handler's last record is put back. At one kernel it arms nothing. At the other it arms again, because that kernel
reads §24.1 as requiring only the handler's own ends.

### 25.1 ⛔ Every write that ends or replaces the record ends its proof `[MUST]` (the divergence ruled)

§24.1's *"an operation that consumes, replaces or removes the record withdraws its proof"* means **every committed
write or removal at the record's path, whoever makes it**:
- the validating operation's consume and replace;
- **the handler's own replacing write**;
- a host's own removal (a start-up sweep);
- a bind that replaces a bound record;
- **a write by any other writer**.

**The first reading is the text, and the second is ruled out.**

**From first principles: why a foreign write must end it.** An owner who removes an armed continuation, or overwrites
it, has cancelled it. A proof that survives that write lets anyone who can `put` at the path undo the cancellation by
binding the old bytes back. That is §24.1's own defect, *a rollback to authority the owner withdrew*, reached by a
second road.
- **Ending the proof on a foreign write grants nothing.** The writer could already remove or overwrite the record.
- **It is observable on the wire.** Arm the record, replace it by `put`, put the old bytes back, then drive the
  trigger: one kernel dispatches and the other does not. So it is pinned.

**Why the handler's own replacing write must end it.** A proof keyed to something the handler's rewrite preserves (a
generation per path and authority, say) survives that rewrite. The bytes from before the rewrite are then a replay.
One kernel measured exactly this: a continuation installed for two executions dispatched three times. **The mechanism
stays the implementation's (§24.3).** One kernel ends every mark but the bound record's on any committed write, and the
other ends the proof per road. Both must reach every road above.

*Rows.*
- **ARM-REPLAY-1** is enumerated by the **enders**, never by the callers of a disarm helper. It runs at each road the
  first list names, at every §22.2 site where that road exists. A call-site gate pins callers, and an ender that calls
  nothing is invisible to it. That is how a start-up sweep was missed.
- **ARM-REPLAY-2 (new):** an armed record is replaced by a `put` from another writer, or removed, and then its old
  bytes are bound back. It arms nothing. Control: the record left in place arms.

### 25.2 §24.2 holds at each writer that writes only where nothing is bound `[MUST]`

§24.2 names a bootstrap. It applies to **each** writer that writes only where nothing is bound, at every kernel.
Restoring from a bundle is the second one found.
- **ARM-UNPROVED-WRITER-1 runs at each such writer.** A kernel that sweeps for one writer finds one.
- The owner's explicit act is that writer's own forcing form.

**Realization.** §20.1, §22.2, §24.1–§24.3 here. **No wire form.** The rows are driven in process wherever no wire caller
can construct the state (`GUIDE-CONFORMANCE` §5.2b.1). ARM-REPLAY-2 has a wire arm wherever the trigger is a wire
operation.

## §26 Amendment 13 (2026-12-13): ARM-REPLAY-2 is measured at every site, whatever the kernel's mechanism

**From the first kernel to build §25.1.** It ends every proof with one consumer of every committed write, and asked
that ARM-REPLAY-2 run once on the wire at such a kernel, with an internal gate showing that every site's reader calls
the one predicate.

**Declined, and the row made explicit.** A check set observes behavior, never architecture. §24.3 leaves the mechanism
to the implementation, so a row cannot be conditioned on it. A check set that ran ARM-REPLAY-2 once at a kernel *that
says* it has one consumer would be measuring the kernel's description of itself. The case the row exists for is a road
that skips the consumer. That kernel names one itself: a deployment with no write pipeline, where each site's own
disarm is all there is.

- **ARM-REPLAY-2 runs at each §22.2 site whose trigger is a wire operation, and drives that site's trigger** after the
  foreign write and the bind-back. *"Arms nothing"* means the trigger does not dispatch, not that an internal
  predicate answers false. Where the trigger is not a wire operation, the row is driven in process (`GUIDE-CONFORMANCE`
  §5.2b.1).
- **The cost is one shape repeated.** The arm, the foreign `put` and the bind-back are the same at every site; only
  the trigger differs. That belongs in the shared check set, once, where every kernel runs it.
- **A kernel's own gate pinning its readers to one predicate is good engineering**, and it stays that kernel's. It is
  not a substitute for the row.

**Realization.** §22.2, §24.3, §25.1 here. No wire form.

## §27 Amendment 14 (2026-12-14): a write that binds what is already bound ends nothing

**From a third kernel's catch-up build of §25.** §25.1 ends a proof at *every committed write or removal at the
record's path*. A write that binds the hash already bound there changes no binding: the record is the record it was,
and nothing was cancelled or replaced. **It ends no proof `[MUST]`.** A proof ending on it would let any writer who can
rebind a record's own bytes disarm it, which is a removal the writer did not make. ARM-REPLAY-1 and ARM-REPLAY-2 are
unchanged; a control arm is added to ARM-REPLAY-2: the armed record rebound to its own hash by another writer still
arms.

## Fold — 2026-12-14, the REVISION rows at `EXTENSION-REVISION` 3.18

**Folded at 3.18:** §13.1's `fetch` row (the remote pointer, written after the trie is admitted; §9.5's row) · §14.1's
`fetch` client mode (`remote`, authorized as `pull`, the pointer keyed by the responder) and its *every version the
operation makes reachable is admitted* row · §15.1 (an incomplete transfer keeps nothing) · §15.3's remote-tracking
bullet · §15.6's *`pull`'s outbound credential* and *a pull from the peer itself* rulings · §21's code · §20.2's
REVISION site, §24.1, §25.1 and §27 at the `applying` record · §13.1's `find-ancestor` `prefix`, which 3.17's §9.2 gate already needed. **Not folded, still open here:** the mixed-node row and §9.3's rewrite, the one-step persisted bound
set, the staging row, and every non-REVISION row.
