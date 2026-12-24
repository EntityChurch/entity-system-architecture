# PROPOSAL — a chunk size is the sender's claim: a chunker refuses what it cannot compute, and a recompute that cannot run answers *differs*

**Status:** **IMPLEMENTED — folded at `EXTENSION-CONTENT` 3.9 and `DOMAIN-LOCAL-FILES` 1.6 (2026-12-09; §6).** Was: DRAFT 1 — 2026-11-25. Security. For build. It folds when two seats have built it and the §4 rows agree.
**Tier:** extension.
**Proposes:** `EXTENSION-CONTENT` §3.2 and §3.6.2 (the chunkers' domain) and §3.3 (what a blob's `chunk_size` is, and a
comparison by re-chunking); `DOMAIN-LOCAL-FILES` §5.3 and §5.5 (the circuit-breaker recompute). Minor on each: a
`MUST` is added.
**Configuration space:** adds none.
**Rests on:** core §4.9 (a) and (b), *no livelock* and *bounded resource use* under any input a peer admits · CONTENT
§2.1 (`chunking`, `chunk_size` on the blob) · §3.3, reassembly reads the chunk list, never `chunk_size` · §3.6.2's
derivation · LOCAL-FILES §5.5's circuit breaker, which compares chunk lists, so an equal answer is equal bytes.
**Origin:** a reference implementation's report (2026-11-25) that a chunk size of zero hung its chunker until the host ran
out of memory, with a reading of how each reference implementation treats such a blob.
**Term:** none new.

---

## §0 The verdict

| id | change | home |
|---|---|---|
| **C1** | **Each chunker has a stated domain, and outside it the chunker refuses `[MUST]`**: it returns an error and never loops or allocates without bound. Fixed-size: `chunk_size ≥ 1`. FastCDC: `4 ≤ target_size < 2^62`, where every §3.6.2 parameter is defined and representable in 64 bits | CONTENT §3.2, §3.6.2 |
| **C2** | **A blob's `chunking` and `chunk_size` are the sender's claim about how it was made**, read only by a reader that chunks bytes again. A value outside the domain does not make a blob malformed: its chunk list still reassembles | CONTENT §3.3 |
| **C3** | **A comparison of bytes with a blob by chunking them again answers *differs* whenever it cannot chunk `[MUST]`**, and never suppresses or drops the operation it guards | CONTENT §3.3; LOCAL-FILES §5.5 |
| **C4** | The circuit-breaker recompute uses the incoming blob's `chunking` as well as its `chunk_size` | LOCAL-FILES §5.3, §5.5 |

**Not proposed: refusing such a blob on receipt.** §2 says why.

## §1 The defect

A blob carries `chunking` and `chunk_size` (§2.1). Another peer chooses both. Reassembly does not read them (§3.3: *"if
the blob hash validates, the chunk list is authoritative"*), so for most readers they are inert. **They are consumed by a
reader that chunks bytes again and compares**: LOCAL-FILES §5.5's circuit breaker, which MUST chunk the on-disk file at
the incoming blob's `chunk_size`, and any host's unchanged-bytes check built the same way.

§3.6.2 derives FastCDC's parameters from `target_size` with `floor(log2(target_size))` and `bits - NC`. At `0` the
logarithm has no value; for targets 1–3 `bits - 2` is negative; and §3.6.3 read literally at `0` never advances. The text
gives no domain, so one blob declaring `chunking: 1, chunk_size: 0` reaches a computation with no defined answer, at a
peer that did not choose the value. What the reference implementations did:

| reader | with `chunk_size: 0` | which way it fails |
|---|---|---|
| one kernel's chunker, before its fix | looped, appending empty ranges, until the host ran out of memory | **availability**: a remote peer's one entity took the host down. Core §4.9 (a) and (b) already forbid it |
| one kernel's reverse write | the chunker raises; the handler catches only I/O errors, so the listener logs and **drops the write** | **integrity**: the person's file never receives the synced bytes |
| the other two | error or substitute, then write | safe |

## §2 The design, from what the comparison is for

**An equal answer certifies itself.** The circuit breaker compares two chunk lists by hash, and equal chunk hashes mean
equal bytes. So whatever parameters a reader chunks at, *equal* can only be said of equal content, and a reader that
substitutes a usable size can only lose an optimization, never an edit.

**Only *could not compute* needs a rule, and its safe direction is *differs*.** *Differs* costs one write of bytes the
file may already hold. *Equal*, or dropping the operation, loses the person's edit. That is C3: the error direction is
stated, as it is for `patterns_overlap` in the core.

**Why the chunker must refuse rather than compute something.** A chunker given a value outside its domain has no
defined output. If it returns some answer, two implementations return different ones, which is a divergence with no
spec to settle it. If it loops, it breaks core §4.9. Returning an error is the one behaviour that is the same everywhere.
That is C1, and the domain is where §3.6.2 is defined: `bits ≥ NC` needs `target_size ≥ 4`, and `mask_s = (1 << (bits +
NC)) - 1` stays inside 64 bits for `bits ≤ 61`, which is every `target_size < 2^62`.

**Why not refuse the blob on receipt.**
- Nothing at receipt reads `chunk_size`. A receipt check would refuse an entity whose bytes reassemble correctly, and
  would put a numeric range on the wire that every receiver has to agree on. A range is a dedup question (§3.5,
  §10.1), and C1's domain is only where the arithmetic exists.
- **It would not remove the hazard.** `chunk_size` is never checked against the chunks it claims to describe (§3.3), so
  an in-range value is just as much a claim. The safety has to come from the one place the value is used. With C1 and
  C3 in place, an out-of-range value costs that place one write.

**Premise attack: "the fix is the kernel's, not the spec's."** Two kernels already behave safely. But the third built
the text: §5.5's MUST names the incoming blob's `chunk_size` and says nothing about a value it cannot chunk at, and
§3.6.2 has no domain. Three readings, two failure directions. That is a spec gap.

## §3 Proposed text

**CONTENT §3.2, after `create_blob`:**

> **Domain `[MUST]`.** `create_blob` is defined for `chunk_size ≥ 1`. Given `0`, it returns an error and produces no
> blob.

**CONTENT §3.6.2, after the table:**

> **Domain `[MUST]`.** The derivation is defined for `4 ≤ target_size < 2^62`, where `bits ≥ NC` and every mask fits in
> 64 bits. Given a `target_size` outside it, `create_blob_cdc` returns an error. It never loops and never allocates
> without bound (`ENTITY-CORE-PROTOCOL` §4.9).

**CONTENT §3.3, after *"…content-defined chunking (§3.6) produces variable-size chunks."*:**

> **A blob's `chunking` and `chunk_size` are its author's claim about how it was made.** Reassembly does not read them,
> and a value outside the chunker's domain (§3.2, §3.6.2) does not make a blob invalid. **A reader that compares bytes
> with a blob by chunking them again** — LOCAL-FILES §5.5's circuit breaker, or any check for unchanged bytes — **answers
> *differs* wherever it cannot chunk at the blob's parameters `[MUST]`**, and never suppresses or drops the operation the
> comparison guards. An *equal* answer needs no such rule: equal chunk hashes are equal bytes.

**LOCAL-FILES §5.3, the reverse-write pseudocode:**

```
  if exists(fs_path):
    current_bytes = read_file(fs_path)
    ; Chunk at the incoming blob's own parameters (§5.5). Where they cannot
    ; be chunked at (CONTENT §3.3), the comparison answers differs: write.
    current_blob, err = build_blob(current_bytes, blob.data.chunking,
                                   incoming_chunk_size)
    if err is null and content_hash(current_blob) == incoming_blob_hash:
      return    ; Filesystem already matches — skip
```

**LOCAL-FILES §5.5,** in *Circuit-breaker recompute MUST use the incoming blob's `chunk_size` field*, after its first
sentence, add:

> It chunks with the incoming blob's `chunking` as well. **Where the recompute cannot run at those parameters, the
> comparison answers *differs* and the write proceeds `[MUST]`** (CONTENT §3.3). A recompute failure never drops the
> write.

## §4 The checks this moves

| row | setup | before | after |
|---|---|---|---|
| **CS-1** | chunk `n` bytes, `n > 0`, with FastCDC at `target_size` 0, 1, 2, 3 and `2^62` | undefined; one kernel looped | **an error**, promptly, with bounded memory |
| **CS-2** | fixed-size chunking at `chunk_size` 0 | undefined | **an error** |
| **CS-3** | a local-files binding whose file holds bytes B; a remote write binds a blob of different bytes B′ that declares `chunk_size: 0` | the write is dropped at one kernel | **the file holds B′** |
| **CS-4** (control) | as CS-3, but the blob is of B itself, declared at `chunk_size: 0` | — | the file holds B, whether the handler writes or skips |
| **CS-5** | a blob declaring `chunk_size: 0` is received and reassembled | accepted | **accepted**: reassembly does not read it |
| **CS-6** | as CS-3, with a blob declaring `chunking: 0` at a valid `chunk_size`, of bytes equal to the file's | rewritten (the recompute used FastCDC) | **skipped** |

CS-3 is the row that fails quietly: the peer stays up and the person's file is stale. CS-6 is availability only.

## §5 Open, for the attack

1. **The producing side's range.** §3.5 says *"implementations MAY use any chunk size"*, and §10.1 says no chunk may be
   smaller than `MIN_CHUNK_SIZE`. Those two disagree for a producer, and that is a dedup question about what a peer
   writes, not about what it must survive. It is not settled here.
2. **Other readers that consume `chunk_size`.** Any extension or convention that chunks again to compare is reached by
   C3 through §3.3. A fold enumerates them by subject, never by the token.

## §6 Folded — 2026-12-09

**C1–C4 fold at `EXTENSION-CONTENT` 3.9 and `DOMAIN-LOCAL-FILES` 1.6**, in the cut that folds
`PROPOSAL-ONE-CHUNKER-FOR-ALL-CONTENT-SO-THE-SAME-BYTES-ARE-ONE-BLOB-WHOEVER-WROTE-THEM` (its §8 is the main record).

| item | site |
|---|---|
| C1 | CONTENT §3.2 (*Domain* and the pseudocode's guard), §3.6.2 (*Domain*), §3.6.3's guard, §3.7's *Chunker domain* row, §11.1, Appendix A (`outside_domain`, an internal predicate) |
| C2 | CONTENT §3.3, *a blob's `chunking` and `chunk_size` are its author's claim* |
| C3 | CONTENT §3.3, the *differs* rule; §11.1; LOCAL-FILES §5.3 pseudocode, §5.5 |
| C4 | LOCAL-FILES §5.3 (`build_blob(…, blob.data.chunking, …)`), §5.5 |

**The fold condition, as met:** CS-1…CS-6 pass at go, rust and py; CS-5 also through a content-mode write at py.

**§5's open items, closed by the cut:** (1) the producing side's range is settled by the one-chunker proposal: a
producer writes the one configuration, and `MIN_CHUNK_SIZE` and `MAX_CHUNK_SIZE` leave §10.1. (2) The readers that chunk
again to compare, enumerated by subject in `specs/` and `guides/`: `DOMAIN-LOCAL-FILES` §5.3/§5.5 only. Both carry C3.

**What the fold carries that no kernel has built:** nothing.
