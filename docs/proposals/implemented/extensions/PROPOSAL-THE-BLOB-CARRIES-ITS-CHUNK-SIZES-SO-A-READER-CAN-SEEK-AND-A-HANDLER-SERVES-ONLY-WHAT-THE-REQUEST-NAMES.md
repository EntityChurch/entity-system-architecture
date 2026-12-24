# PROPOSAL — `EXTENSION-CONTENT` v3.9: the blob carries its chunk sizes, so a reader can seek; and a handler serves only what the request names

**Status:** **IMPLEMENTED — folded at `EXTENSION-CONTENT` 3.9 (2026-12-09; §7).** Was: DRAFT 2 — 2026-11-03 (DRAFT 1 the same day; §6 lists what an independent review changed). **A prototype specification: build against it, and it is refined by
amendment as implementations build.** It folds once two implementations exchange blobs in the new shape
and one serves a ranged read the other selected. **Amended 2026-12-08: R1 travels with
`PROPOSAL-ONE-CHUNKER-FOR-ALL-CONTENT-SO-THE-SAME-BYTES-ARE-ONE-BLOB-WHOEVER-WROTE-THEM` as one cutover**, so every blob
hash changes once. File-bundle names are computed in the v3.9 shape from the start, which is why R1 is wanted now rather
than later: it also gives a many-holder fetch its ranges, and a lazily read disk image its offsets.

**Target:** `EXTENSION-CONTENT` v3.8 → **v3.9** — §2.1, §3.2, §3.3, §3.6.3, §3.6.5, §3.7, a new §3.8,
§4.4, §11, Appendix A.

**Tier:** `extensions/`.

**Companion to:** `PROPOSAL-A-READ-DOES-NOT-COPY-THE-FILE-A-FOLDER-S-BYTES-ARE-READ-THROUGH-THE-FOLDER-AND-THE-DISK-CAN-REFUSE-WHAT-A-GRANT-ALLOWED`.
Its ranged read (§4) needs R1 here, and its §12 left R2's general form to this document.

**Configuration space:** no change. No choice is added or removed. R1 changes the blob's shape for
every producer, and R2 narrows a check every handler already makes.

**Term:** request resource — the `resource` an EXECUTE names (`ENTITY-CORE-PROTOCOL` §3.2), as resolved by `effective_targets` (§5.2)


---

## §1 R1 — the blob records each chunk's size

### 1.1 The defect

A blob lists its chunks' hashes in order and a **nominal** `chunk_size`. Under FastCDC, every chunk but the final one is between a quarter of and twice the target. **So a reader holding the blob cannot say which chunk holds
byte *X* without the sizes of every chunk before it**, which means fetching them. A media player that
seeks to minute forty of a film downloads the first forty minutes first. Every handler that wants a
ranged read today, and the file bridge's companion amendment in particular, hits the same wall.

### 1.2 The rule

`system/content/blob` gains **`sizes`**: `{array_of: {type_ref: "primitive/uint"}}`, **required**.

- **`sizes[i]` is the byte length of the chunk `chunks[i]` names `[MUST]`.**
- A blob is **well-formed** only if `len(sizes) == len(chunks)`, every size is at least 1, and
  `sum(sizes) == total_size` `[MUST]`. A consumer MUST NOT use a malformed blob for chunk selection or
  reassembly. `verify_content` (§3.3) gains the per-chunk check `length(payload) == sizes[i]`, which
  returns `size_mismatch` like the existing total check: an internal predicate, never a wire code.
- **Fixed-size blobs (`chunking: 0`) carry `sizes` too**, and are well-formed only if every non-final
  size equals `chunk_size`. Their sizes are implied, and carrying them anyway keeps `EXTENSION-CONTENT`
  §1.3's one code path for all content.
- **A reader that selects by range MUST check `length(payload) == sizes[i]` on every chunk it receives
  `[MUST]`**, not only when it runs `verify_content`. A ranged reader never runs the full verification.

**Why this costs no deduplication.** Sizes are determined by the bytes and the `(chunking, chunk_size)`
pair, so two producers that agree on §2.1's deduplication identity produce the same `sizes` and the
same blob. **The identity does not gain a member. The blob gains a field the identity already fixes.**

**What this buys, exactly: commitment, not trust.** The blob's author supplies `sizes`, as it supplies
the chunk list. Covering them by the hash binds every offset to one blob. A server cannot place a byte
differently for two readers of the same blob, and any reader that fetches the whole blob detects a lie.
What it cannot do is make an author's blob honest. That was already true of the chunk list.

**Why it must be inside the blob hash.** A size list the blob hash did not cover was considered, as a
separate chunk-index entity, and it is **not verifiable**. Misstate one early chunk's size and every
later offset moves. A reader that fetched only the chunk it wanted receives a correctly hashed chunk for
the wrong byte range and cannot tell. **The only range a reader can trust is one computed from a list the
blob hash covers.** For the same reason, a server-supplied offset in a ranged response was rejected.

**Required, not optional.** An optional field would give one content two blob shapes and two hashes,
and would split deduplication along whichever producers emit it. There is no installed base to keep
reading the old shape: **a blob without `sizes` is not a v3.9 blob.**

> **Correction 2026-12-13: two sentences above were false.** *"There is no installed base to keep reading the old
> shape"* and *"content stays reassemblable either way"*. Neither was checked against a tree. Every 0.11.0 profile of
> the desktop host, and every development profile written before the cutover, holds blobs without `sizes`. A v3.9
> reader refuses them for reassembly, as §2.1 requires. It does not reassemble them, so a person's own files read
> as *malformed*. A desktop host reported it from its own users' content.
>
> **What follows, and what does not.** The rule stands: a blob without `sizes` is not a v3.9 blob, and nothing a peer
> produces, serves or answers a completeness verdict for may be one. **What a peer does with its own stored bytes,
> which never cross the wire in the old shape, is its own implementation's.** Each of these is conformant:
> - re-chunking each held old blob's bytes with the canonical producer, once, and re-pointing what names it;
> - reading the old shape privately, deriving its sizes from its own chunks, never trusting them from a peer.
>
> The specification gains no sentence for either. A sentence would put a migration path in the specification, and the
> specification carries none. The lesson is about the claim, not the rule: *"no installed base"* is a claim about
> other teams' trees, and it is checked by opening them.

### 1.3 Every blob hash changes, once

This is the cost, and it is stated rather than hidden. **Every `system/content/blob` hash in every
implementation and every conformance vector changes at the cutover**, and so does every hash built on
a blob: site roots, tree roots over content, signed pins. Content stays reassemblable either way. What
peers running both shapes lose during the cutover is deduplication between them. **The fold discloses the
crossed cells per `GUIDE-CONFORMANCE` §5.3a**, and every vector pinning a blob or site-root hash
regenerates.

`APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.1 locks the *chunker*, not the blob shape, so its lock holds.
Its reproducible-publish test still asserts one root from two publishers, now in the v3.9 shape.

### 1.4 Selecting the chunks for a range — new §3.8 (Reference)

```
chunks_covering(blob, offset, length):
  ; Reference per §3.7. Returns (index, start) for every chunk that overlaps
  ; [offset, min(offset + length, total_size)). The blob hash commits to every
  ; position (§1.2); the reader checks each chunk's hash and its length.
  if not well_formed(blob): return error("malformed_blob")     ; internal predicate (§2.1)
  if length == 0 or offset >= blob.data.total_size: return []  ; nothing to read
  stop  = min(offset + length, blob.data.total_size)           ; a range past the end is clamped
  out   = []
  start = 0
  for i in 0 .. len(blob.data.chunks) - 1:
    end = start + blob.data.sizes[i]
    if start >= stop: break
    if end > offset: out.append((i, start))
    start = end
  return out
```

The reader asks the serving handler for `[blob.data.chunks[i] for (i, _) in out]` through that
handler's `get-request` (§4.2) or `system/content:get` (§6.2), and slices the first and last chunks to
the range. **No operation is added, and no response shape changes.**

---

## §2 R2 — a handler serves only the content the request's resource references

### 2.1 The defect

§4.4's step 1 asks that *"this handler manages content referencing this blob."* The check exists so the
handler is not *"an open proxy to the content store,"* and against an outside caller it does that job.
**Against a caller holding part of the handler's namespace, it does not.** Grants are path-scoped. A
caller granted `get-request` on one folder can name a blob from another folder and pass step 1, because
the handler does manage content referencing that blob. Step 2 then passes, because the chunks are that
blob's. **The caller receives bytes from a path its capability does not cover**, and the only barrier
left is the secrecy of a hash, which §6.5 says grants nothing.

### 2.2 The rule

**Step 1 is scoped to the request's resource, and made against a reference the handler authored
`[MUST]`.** The blob MUST be referenced, for the request's resource, by a record **the handler itself
wrote or validated**: what it computed, ingested or bound. For a handler whose resource names a prefix,
that is a record under it that the caller's capability covers. It is never merely some entity the
handler manages, **and never a binding a caller could have written.** A tree entry under the handler's
prefix that another party may `put` does not satisfy step 1, because the party that wrote it chose the
blob it names.

```
validate_get_content(handler, ctx, blob_hash, requested_hashes):
  ; Step 1 — scoped to the request's resource, not to the handler
  if not handler.authored_reference_at(ctx.resource, blob_hash):   ; never a caller-writable binding
    DENY
  ; Step 2 — unchanged: every requested hash is in the blob's list
  ...
```

§3.7's landed row — *"Handler blob ownership check (§4.4 step 1) | Implementation-defined | … The check's
verdict is local"* — is **replaced, not supplemented**. **What the check verifies — the scope — is Conformance. How it
verifies it** — a tree read at the resource, an index keyed by path — **stays implementation-defined.**
A handler whose namespace has no sub-path grants is unaffected in practice, because its resource is
then the whole namespace.

**What the DENY answers** is the handler's own code. The file bridge's answer is `409 hash_mismatch`
when the path holds other content and `404` when nothing is bound there. A handler with no such
distinction answers `403 capability_denied`, which is what a scope failure is.

---

## §3 The spec delta, by section

1. **§2.1** — the `sizes` field, the three well-formedness rules, and the deduplication paragraph's
   *"the identity does not gain a member."* The §2.1 hash and dedup tables are unchanged in meaning.
2. **§3.2, §3.6.3** — both creation algorithms append each chunk's length to `sizes` and emit it.
3. **§3.3** — the per-chunk size check. **§3.6.5** — the ECF byte-equality surface now covers `sizes`.
4. **new §3.8** — `chunks_covering`, Reference. **§3.7** — a §3.8 row (Reference). The landed step-1 row
   is **replaced** by: scope Conformance, mechanism Implementation-defined. The "Hash validation" row
   gains *"scoped to the request's resource"*.
5. **§4.4** — R2's step 1, with the pseudocode above. **The rule's other homes move with it:** §4.1's
   handler-steps list (*"validates blob belongs to this handler"*), §6.5's comparison table
   (*"Handler validates blob belongs to its content"*), and §11.4's *"Handler blob ownership check
   mechanism"*, which stays implementation-defined as mechanism only.
6. **§11.1** — *"Blob `sizes`, well-formed (§2.1)"* and *"get-request scoped to the resource (§4.4)."*
7. **Appendix A** — the note on §3.3's internal predicates gains `size_mismatch`'s per-chunk use and
   `malformed_blob` (§3.8), both internal predicates. **No new wire code.**
8. **Document history** — one v3.9 paragraph, naming the cutover cost from §1.3.

## §4 What a check set must drive

- **CT-SIZES** — every produced blob is well-formed. A blob with a wrong size, a missing size or a
  wrong sum is refused for selection and reassembly.
- **CT-RANGE** — for a fixture blob at the default chunker, two implementations select the same chunks
  for the same `(offset, length)`, including ranges that start or end exactly on a boundary, a
  zero-length range (none), and a range past the end (clamped).
- **CT-SCOPE** ⭐ — a caller granted `get-request` on resource A, naming a blob that only resource B
  references, receives none of it — **including after binding, at a path in A it may write, an entity
  that names B's blob.** **The security cell, cross-peer by nature.**
- **CT-SHAPE** — the ECF byte-equality vectors regenerate for the v3.9 blob. Two implementations agree on
  the blob hash for the same input.

## §5 Not in this proposal

- **A ranged operation.** None is needed (§1.4), and one would invite the unverifiable offset §1.2
  rejects.
- **An SDK `read_range` affordance.** It is owed in `SDK-EXTENSION-OPERATIONS` once two implementations
  have built §3.8, so the SDK states what they converged on.
- **Chunk-peer discovery** — who else holds a chunk — is `GUIDE-NETWORKING-MODEL`'s open row, and this
  does not touch it.

## §6 What changed from DRAFT 1 — an independent review, the same day

| change | why |
|---|---|
| **R2 is made against a reference the handler authored**, never a caller-writable binding (§2.2) | DRAFT 1's *"the entity bound at the request's resource"* is satisfied by an entity the caller bound there itself |
| §3.7's step-1 row **replaced**, and §4.1, §6.5 and §11.4 move with it (§3) | DRAFT 1 added a Conformance row beside a landed *"implementation-defined, verdict local"* row for the same check |
| **commitment, not trust**; a ranged reader checks every chunk's length; fixed-size non-final sizes equal `chunk_size` (§1.2) | the author supplies `sizes`, so DRAFT 1's *"nothing the server says places a byte"* overclaimed |
| `chunks_covering` edges: zero length → none, past the end → clamped; `malformed_blob` named as an internal predicate (§1.4, §3) | DRAFT 1 left both edges undefined and minted a token while saying it minted none |


## §7 Folded — 2026-12-09

**R1 and R2 fold at `EXTENSION-CONTENT` 3.9**, as one cutover with
`PROPOSAL-ONE-CHUNKER-FOR-ALL-CONTENT-SO-THE-SAME-BYTES-ARE-ONE-BLOB-WHOEVER-WROTE-THEM`, whose §8 is the fold's main
record (the gate figures, and the readings ruled for the chunker).

| item | site |
|---|---|
| R1 `sizes`, well-formed, *commitment, not trust*, inside the hash | §2.1 (field, bullet, *Well-formed*, *Why `sizes` is inside the blob hash*) |
| R1 creation | §3.2, §3.6.3 pseudocode |
| R1 verification; a ranged reader checks every chunk | §3.3 (pseudocode and prose), §3.7's verification row |
| R1 `chunks_covering` | new §3.8; §3.7's row (Reference) |
| R2 step 1 | §4.4 (pseudocode, rule, DENY), §4.1, §4.2, §6.5's table, §3.7 (the landed step-1 row **replaced**), §11.1, §11.4 |
| Appendix A | the internal predicates, `malformed_blob` and the per-chunk `size_mismatch` among them |
| §3 item 8 | the v3.9 history paragraph |

**The fold condition, as met.** **Exchange in the new shape:** OC-8 crosses rust↔go and py→go with `sizes` (the row failed
at rust's parent on *"the blob carries no sizes"*). **R2 (CT-SCOPE, the security cell):** passes at go, rust and py; py
built `local/files:get-request` to carry it. **CT-SIZES** passes at all three. **A ranged read one peer selected and
another served:** the serving half is OC-8's, since a get-request answers hash by hash and a selected subset is served
as the whole list is. The selecting half is §3.8, Reference, which each kernel implements and tests at its edges
(zero length, past the end, a boundary). **CT-RANGE as a two-peer row: authored, not yet exercised.**

**Readings ruled at the fold:**

| reading | ruling | where |
|---|---|---|
| go R-T1, py, rust A-C39-1 (3): no wire code for a malformed blob or a wrong-length chunk at a content-mode write | **`400 invalid_params`, and nothing is kept**, for any operation that reassembles or selects from a blob its params carry. All three already answer it | §2.1, Appendix A |
| rust A-C39-1 (2), py §3 item 11: **security** — does R2's *authored reference* bind `system/content:get`, which admits a hash bound at `{namespace}/{hex(H)}`, a binding a `tree:put` holder there can write? | **No new hole, and R2 does not extend to §6.** `tree:put` carries the entity itself, so a binding admits only the entity the caller supplied; and a hash an entity carries is its author's claim, never an admission (`ENTITY-CORE-PROTOCOL` §6.8, *A hash the request names*). So a caller who binds a blob, its own or one naming another's chunk hashes, is served under the namespace only the blob it wrote. A chunk is served there only if it is bound there itself (binding a chunk means supplying its bytes) or reached by a hop whose admission was guaranteed when it was written (§6.8): the blob of an ingest, which admitted its chunks, and **never a blob bound by `put`**, which admitted none. **The one site that does not yet say so is §6.2's pseudocode**, which reads the store directly where §6.4.2's prose resolves through the namespace binding. That is `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`'s CONTENT §6.2 row, drafted for build; this fold neither closes nor widens it. **Py's `system/content:get` is that row's to move, not this fold's** | — |

**What the fold carries that no kernel has built:** nothing.
