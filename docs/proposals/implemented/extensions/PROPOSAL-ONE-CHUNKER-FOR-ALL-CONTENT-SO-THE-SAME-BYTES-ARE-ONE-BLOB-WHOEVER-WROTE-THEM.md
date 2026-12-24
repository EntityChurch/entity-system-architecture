# PROPOSAL — one chunker for all content, so the same bytes are one blob whoever wrote them

**Status:** **IMPLEMENTED — folded at `EXTENSION-CONTENT` 3.9 (2026-12-09; §8).** Was: DRAFT 1 — 2026-12-08, **Amendment 1 2026-12-09** (§7: frozen by two implementations; changed only by a new derivation). For build. **It travels with
`PROPOSAL-THE-BLOB-CARRIES-ITS-CHUNK-SIZES-SO-A-READER-CAN-SEEK-AND-A-HANDLER-SERVES-ONLY-WHAT-THE-REQUEST-NAMES` (R1) as
one cutover**: both change what a producer writes, every blob hash changes once, and doing them apart would change it
twice. It folds when two implementations agree on every §4 row and exchange blobs in the shared shape.
**Tier:** extension.
**Proposes:** `EXTENSION-CONTENT` v3.9 — §1.3, §2.1 (`chunking`, `chunk_size`), §3.2, §3.5, §3.6.2, §10.1, §11. Major
for a producer (a `SHOULD` becomes a `MUST`, and the size table and fixed-size production retire); no change for a
reader.
**Configuration space:** **removes two choices**: a producer's chunking algorithm and its target size. The reader's
tolerance of any declared pair (`PROPOSAL-A-CHUNK-SIZE-IS-THE-SENDER-S-CLAIM-…` C2) stays.
**Rests on:** `EXTENSION-CONTENT` §1.2 (dedup across handlers), §2.1 (the dedup identity is the pair `chunking`,
`chunk_size`), §3.3 (reassembly reads the chunk list, never the pair), §3.6 (FastCDC, its gear table and parameters),
§8.3 (a large entity is itself chunked) · `ENTITY-CORE-PROTOCOL` §1.8 (a chunk is verified by its entity hash) and its
frame limit (transport-specific; 16 MiB the suggested TCP default) · `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.1 (which
already locks the chunker for its own content).
**Origin:** two application seats building the file-bundle name found that one file's name depends on how its bytes
were chunked, and that nothing outside the file-bundle draft fixes it. A survey of the reference implementations' content
code (2026-12-08) found every one already producing exactly the configuration pinned here.
**Term:** canonical blob — the blob §3.6 produces from a byte string at the one configuration (§0 OC1).

---

## §0 The verdict

| id | change | home |
|---|---|---|
| **OC1** | **Every producer chunks every blob with FastCDC/NC2 (`chunking: 1`) at a 1 MiB target `[MUST]`**, whatever the content's size, kind or handler. The result is the content's **canonical blob** | §2.1, §3.5, §3.6.2, §11.1 |
| **OC2** | **Fixed-size production retires**, as does §3.5's size table and every *implementation-defined* or *MAY* choice of chunk size or re-chunking (§11.3, §11.4). §3.2 stays as the definition a reader needs to read an old claim, and nothing more | §3.2, §3.5, §11 |
| **OC3** | **A reader accepts any declared pair** (C2 of the chunk-size proposal, unchanged). A blob a producer made otherwise reassembles and verifies. **What it does not do is deduplicate**, and a convention that names content by its blob (`APP-CONVENTION-FILE-BUNDLE` W6) may refuse it | §3.3 |
| **OC4** | **Empty content is a blob with no chunks** (`total_size: 0`, `chunks: []`, and under R1 `sizes: []`). §1.3's *"content smaller than the chunk size produces a blob with a single chunk"* is true only of non-empty content | §1.3 |
| **OC5** | **One cutover with R1.** The blob shape and its producing configuration change together | — |

## §1 The defect

CONTENT's value is that identical bytes are one entity (§1.2): stored once, fetched from anyone who holds them. That is
true only if every producer chunks identically, and **the text lets each producer choose**:

| site | what it lets a producer choose |
|---|---|
| §1.3, §3.6.4 | FastCDC is *RECOMMENDED*; fixed-size is a *MAY* |
| §3.5 | a target size by content size: 1 MiB to 1 GiB, **4 MiB** to 16 GiB, then *implementation-defined* |
| §3.5 | *"Implementations **MAY** use any chunk size"* |
| §11.3 | *alternative target chunk sizes based on content size*; *local re-chunking after transfer* |
| §11.4 | *chunk size selection strategy* and *re-chunking policy* are implementation-defined |

**Each choice splits dedup along it.** A 2 GiB video kept in a person's folder is chunked at 1 MiB (the file-bundle
draft pins it), and the same video served by a media handler following §3.5's table is chunked at 4 MiB: two blobs, two
sets of chunks, no chunk shared, and no holder of one able to serve the other. **The many-holder transfer this
extension's §1.2 describes needs one chunk set per content**, so it inherits every split.

**The choices buy nothing.** The table's 4 MiB tier exists to keep a large file's chunk list short. At 1 MiB a chunk
reference costs about 35 bytes, so a 100 GiB file's blob is about 3.6 MB, and a blob stays inside a 16 MiB frame up to
roughly 400 GiB of content. Beyond that, §8.3 already carries a large entity as content. **And no implementation uses
them**: a reading of the three reference kernels and two application seats on 2026-12-08 found every producer writing
FastCDC at 1 MiB, with fixed-size reachable only from tests.

**A byte-for-byte equal chunker is not yet shown anywhere.** The kernels agree on the gear table, the parameters and
the masks by reading, and one kernel carries a vector set at two other target sizes that no other implementation reads.
No check compares two implementations' boundaries at the one configuration. §4 names the rows such a check must have.

## §2 The design

**Pin the producer, not the reader.** The pair a blob declares is its author's claim (C2); reassembly never reads it,
so a reader that refused a declared pair would refuse bytes it can reassemble correctly, and gain nothing. **The rule
belongs where the split is made: at the one act of turning bytes into a blob.** A blob produced otherwise is still
content. It is just content that shares no chunk with anyone's canonical blob of the same bytes.

**Flat, not tiered.** A tier keyed on `total_size` is deterministic for identical bytes, but it breaks *edit*
stability at its boundary: a file that grows past 1 GiB is re-chunked whole, so the two versions share no chunk.
Content-defined chunking exists to prevent exactly that. With the frame arithmetic in §1, one size covers every file a
peer is likely to hold.

**Why this travels with R1.** R1 adds `sizes` to the blob, so a reader can find the chunk that holds byte *X* without
fetching the ones before it: a seek in a film, a lazy read of a virtual machine's disk image, a scheduler assigning
ranges to several holders. That changes every blob hash. This proposal changes the blob hash of anything a producer
made at a non-canonical pair. **Both are cheapest now**: no installed base holds names over blobs, and the first names
that will be kept for good — bundle names in build records — are about to be computed. Folding the two together means
every name computed from here on is computed once.

**Empty content.** §3.2 and §3.6.3 both produce `chunks: []` from no bytes, and §3.3 would refuse a chunk with an empty
payload, so §1.3's *"a single chunk"* is the one sentence that disagrees. OC4 makes it agree with the algorithms.

## §3 Proposed text

**§1.3, its first paragraph:**

> All content uses the blob+chunk pattern, regardless of size. **Every producer chunks with FastCDC at a 1 MiB target
> (§3.6) `[MUST]`**, so the same bytes are the same blob whoever wrote them (§1.2). Non-empty content smaller than the
> minimum chunk produces a blob with a single chunk; **empty content produces a blob with no chunks.**

and its *"Content-defined chunking (FastCDC) is RECOMMENDED"* paragraph is replaced by:

> **One configuration.** A blob's `chunking` and `chunk_size` (§2.1) record how it was made. A producer writes
> `chunking: 1` and `chunk_size: 1048576` `[MUST]`; a reader accepts any declared pair (§3.3). A blob produced at any
> other pair reassembles, and shares no chunk with the canonical blob of the same bytes.

**§2.1, the `chunking` table:** `0` keeps its row, marked *read only: no producer writes it (§1.3)*. The deduplication
table keeps its three rows; its sentence *"Convergence on both values (recommended …)"* becomes *"A producer writes the
first row (§1.3); the others are claims a reader may meet."*

**§3.2:** a lead sentence: *"No producer writes a fixed-size blob (§1.3). The algorithm is kept so a reader that chunks
again to compare (§3.3) can reproduce a declared `chunking: 0`."*

**§3.5:** the table and the *"Implementations MAY use any chunk size"* paragraph are replaced by: *"The target is 1 MiB
for all content (§1.3). A chunk reference costs about 35 bytes, so a blob stays inside a 16 MiB frame up to roughly
400 GiB of content; a larger blob crosses as a large entity (§8.3)."* The migration note leaves.

**§3.6.2:** the *Default* column header becomes *Value*.

**§10.1:** `DEFAULT_CHUNK_SIZE` becomes `CHUNK_SIZE`, *the one target (§1.3)*. `MIN_CHUNK_SIZE` and `MAX_CHUNK_SIZE`
leave: FastCDC's own bounds (256 KiB, 2 MiB) are the only ones a producer meets, and a reader never checks a chunk's
size against a constant (§3.3).

**§11.1** gains *"Content creation by FastCDC at the one target (§1.3, §3.6)"*, replacing *"fixed-size (§3.2) or
FastCDC (§3.6)"*. **§11.2** loses its FastCDC and default-size rows. **§11.3** loses *fixed-size chunking*, *alternative
target chunk sizes* and *local re-chunking after transfer*. **§11.4** loses *chunk size selection strategy* and
*re-chunking policy*.

## §4 What a check set must drive

**These are the requirements, not the vectors.** The cases are chosen where two implementations of §3.6.3 are most
likely to disagree; the values are computed by the implementations and agreed between two of them.

| row | input | the check |
|---|---|---|
| **OC-1** | the gear table | the first 16 entries, from every implementation |
| **OC-2** | 0 bytes | `chunks: []`, `total_size: 0`: one blob hash across implementations (OC4) |
| **OC-3** | 256 KiB and 256 KiB + 1 of seeded random bytes | one chunk each: the last piece at or below `min_size` is never split |
| **OC-4** | 1 MiB − 1, 1 MiB and 1 MiB + 1 of seeded random bytes | boundaries where the scan crosses from `mask_s` to `mask_l` |
| **OC-5** | 2 MiB, 2 MiB + 1 and 5 MiB of zero bytes | every cut forced at `max_size`, then the remainder |
| **OC-6** | about 10 MiB of seeded random bytes | every boundary, byte offset by byte offset |
| **OC-7** | OC-6 with one byte inserted at a stated offset | only the chunks around the insertion change |
| **OC-8** | the same bytes ingested through two handlers of one peer, and on two peers | one blob hash |

**The seed and generator are part of the case**, written into it, so a third implementation computes the same input.
OC-6 and OC-7 are the interop-critical rows (§3.6.5).

## §5 What it does not do

- **It does not make a reader refuse.** A received blob at another pair is content. A convention that names by blob
  decides whether to accept one; the file bundle refuses (its W6), because its name must be one value for one set of
  files.
- **It does not re-chunk anything on receipt.** A receiver that re-chunked would hold a blob the sender never named,
  under a hash nobody else holds.
- **It adds no field.** R1 adds `sizes`; this proposal changes only what a producer writes into the existing ones.

## §6 Open, for the attack

1. ~~**Should the pair leave the blob?**~~ **Answered 2026-12-09 (Amendment 1): it stays.** It is the blob's own record of
   its derivation, and the file bundle's numbered derivation (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2) rests on it:
   a holder of the bytes detects a non-canonical blob only by comparing the declared pair (W6).
2. **Encrypted content.** `EXTENSION-ENCRYPTION`'s dedup sentence and content-defined chunking's boundary leak are an
   open security finding. A pinned chunker makes chunk sizes a property of the plaintext for everyone. That finding is
   not settled here and is not made worse for content readable only by its grantees. It is made worse for any public
   blob of encrypted bytes, and it is named so the fold reads it.

## §7 Amendment 1 — 2026-12-09: the chunker is frozen by two implementations, and changed only by a new derivation

**From meta's review of the chain** (`ROUTING-2026-12-08-a-entity-system-architecture-THE-BUILD-CHAIN-HOLDS-FOUR-NAMING-FIXES-ONE-RUNNER-RULE-A-KERNEL-BOOT-AND-TRUST-STAYS-A-TOOL`,
MA-08a-2 and MA-08a-3), which agrees with the trade: a name over chunks is fetchable piece by piece from many holders,
and its price is that the chunker never changes in place.

- **The fold condition is the freeze, and nothing earlier freezes it.** The status line's *two implementations agree on
  every §4 row* is the condition: OC-6 and OC-7 byte offset by byte offset, from two code bases that share no chunker
  source. One file cross-checked at one seat (13 MB, 12-08) is evidence of the shape and not the freeze.
- **After the fold, a change to the chunker or its size is a new `chunking` value and a new file-bundle derivation**
  (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2), never an edit to value `1`.
- **No name is published before this cutover lands.** Every bundle name and blob hash computed in the pre-v3.9 shape is
  scratch; a producer that writes the old shape keeps working for itself, and its names are not compared with anyone's.

**Rests on:** §2, §4, §6 item 1 · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.1 (W6), §2.2. **No wire form.**

## §8 Folded — 2026-12-09

**OC1–OC5 fold at `EXTENSION-CONTENT` 3.9, as one cutover** with
`PROPOSAL-THE-BLOB-CARRIES-ITS-CHUNK-SIZES-SO-A-READER-CAN-SEEK-AND-A-HANDLER-SERVES-ONLY-WHAT-THE-REQUEST-NAMES` (R1, R2) and
`PROPOSAL-A-CHUNK-SIZE-IS-THE-SENDER-S-CLAIM-A-CHUNKER-REFUSES-WHAT-IT-CANNOT-COMPUTE-AND-A-RECOMPUTE-THAT-CANNOT-RUN-ANSWERS-DIFFERS`
(C1–C4, also `DOMAIN-LOCAL-FILES` 1.6). The same cut folds
`PROPOSAL-A-TRIE-KEY-IS-ROUTED-BY-ITS-OWN-BYTES-AND-NO-PEER-NORMALIZES-IT` at `EXTENSION-TREE` 4.19.

| item | site |
|---|---|
| OC1 | §1.3 (the `[MUST]`, *One configuration*, the term *canonical blob*), §3.5, §3.6, §3.6.2's *Value* column, §3.6.4, §3.7's FastCDC row, §11.1 |
| OC2 | §2.1's `chunking` table (value `0` read only) and deduplication sentence, §3.2's lead sentence, §3.5 (the size table and the migration note leave), §3.7's fixed-size row, §11.2–§11.4 |
| OC3 | §1.3 (*a reader accepts any declared pair … and shares no chunk*), §3.6's convergence paragraph |
| OC4 | §1.3, §2.1's `sizes` bullet, §3.6.3's loop comment |
| OC5 | one version, one history paragraph |
| §3's §10.1 | `CHUNK_SIZE`; `MIN_CHUNK_SIZE` and `MAX_CHUNK_SIZE` leave. **`INLINE_THRESHOLD` (64 KiB) is new** (below, SA-PY-168) |
| §4 rows | §3.6.5, restated as the surfaces a check set drives at the one configuration |
| §7 (freeze) | §1.3: *a change to the chunker or its target is a new `chunking` value* |

**Every other home moved, enumerated by subject** (`specs/`, `guides/`): `DOMAIN-LOCAL-FILES` §4.1, §4.3, §6 (three
producers: `CHUNK_SIZE`), §4.1, §4.3, §10 (the inline boundary: `INLINE_THRESHOLD`); `GUIDE-EXTENSION-DEVELOPMENT` §4.11
(1.1). `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.1 already locks the same configuration and is unchanged.

**The fold condition, as met: OC-6 and OC-7 byte offset by byte offset, from three code bases that share no chunker
source,** and the two-peer OC-8 in both orders. Go authored OC-1…OC-8 and pinned OC-6 = `00650d79…630a07f`,
OC-7 = `007743d8…dc9fa9`, OC-8 = `00897637…5656d4` (SHA-256 home). Rust's chunker and py's each computed those blob
hashes and every boundary independently, and OC-1…OC-8 pass at all three on the wire; OC-8 crossed rust↔go and py→go.
Gate figures, at the check set they ran: go and py at `check_set_digest
sha256:d753dfd385668c50b4e92fe765cedf00fa48f82e799bcd12c9ab4c873780da9b` (go 2036 P · 9 W · 0 F · 0 S; py 2027 P · 17 W
· 0 F · 1 S, the S its declared §3.3 row), rust at `sha256:8e699894c10f682a912807e8f049fd6c70f7c55b31ac6e4d98f93d4029ebbbf8`
(2025 P · 23 W · 0 F · 0 S). Content and local-files rows also pass at SHA-384 at all three.

**Readings ruled at the fold:**

| reading | ruling | where |
|---|---|---|
| go R-T2: *"two handlers of one peer"* where a peer has one producer | **Accepted.** The row drives two producing **roads** (write, read/index, content-mode exchange) | §3.6.5 *One blob across producers* |
| go R-T4: OC-4's seeds are searched so a boundary falls at the mask switch; OC-4/d is new | **Accepted for the check set.** A random seed at those lengths never exercises the switch | §3.6.5 *The mask switch* |
| py SA-PY-168: §4.3's 64 KiB rested on `MIN_CHUNK_SIZE`, which leaves | **The threshold is its own constant, `INLINE_THRESHOLD`,** justified by §4.3's three concerns alone. Same value; every site that named the old constant names the new one | CONTENT §4.3, §10.1; LOCAL-FILES; the guide |
| rust A-C39-1 (1): `sizes: []` against *"absent, never empty"* | **`sizes` is required, so it is present; empty content is `sizes: []`.** *Absent, never empty* is rust's own house convention, which no specification states for a required field. OC-2's agreed hash already carries `[]` | §2.1 |

**What the fold carries that no kernel has built:** nothing.

**Open item §6.2, read at the fold, as the status line asked.** `EXTENSION-ENCRYPTION` §13.5's backup pattern chunks
the **plaintext** and encrypts each chunk, so a public blob made that way carries plaintext boundaries in its chunk
lengths. Anyone who can guess a candidate plaintext can chunk it and compare the length sequence (confirmation of a
file). **What this cut changes:** the chunker was already fixed by text (§3.6.1's gear table, §3.6.2's derivation) and
every producer already ran it at 1 MiB, so pinning it adds no information. `sizes` puts the length sequence in the
manifest, so it is readable without fetching chunks; for a public blob the chunks were fetchable anyway, so the
information is the same and only the cost falls. **Not a blocker, and not settled here.** The remedy belongs to
ENCRYPTION (padding chunks to buckets, or a keyed chunker per key), whose §19 padding item already owes the dedup
analysis. Carried on `B-138`.
