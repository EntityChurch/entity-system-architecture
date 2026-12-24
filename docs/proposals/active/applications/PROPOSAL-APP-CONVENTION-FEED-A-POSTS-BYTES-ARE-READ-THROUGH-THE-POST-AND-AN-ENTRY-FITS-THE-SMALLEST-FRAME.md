# PROPOSAL — `APP-CONVENTION-FEED`: a post's bytes are read through the post, and an entry fits the smallest frame

**Status:** DRAFT 1 (2026-12-12). **Amendment 1 (2026-12-13, §5): `fallback` is bounded in bytes; EMBED states the whole-entity bound for every container (the first review's answer).** **§1 is for build.** **§2 is for review** by the three application seats that locked
`APP-CONVENTION-EMBED`'s spine.
**Proposes:**
- (P-1) the handler that serves the bytes a feed entry names, `app/feed` `get-request` on the entry's own path, admitted
  by the entry bound there;
- (P-2) the reason `APP-CONVENTION-EMBED` §3's inline ceiling exists, written beside the number, and a bound on the whole
  entry, which is what the ceiling was meant to protect and does not.

**Target:** `specs/applications/APP-CONVENTION-FEED.md` 0.3.1 → 0.4: §2.3 (the entry's size), a new §2.5 (the handler),
§10, §11 · `specs/applications/APP-CONVENTION-EMBED.md` §3 (the ceiling's stated reason) ·
`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b (`app/feed` named as a handler as well as a namespace).
**Rests on:** `EXTENSION-CONTENT` §4.1 (a capability for a handler's path reaches the content that handler manages), §4.2
(`get-request`), §4.4 (step 1: the record at the request's resource) · `APP-CONVENTION-FEED` §1.1 (the author is the
namespace), §2.3 (`body` is an embed node) · `APP-CONVENTION-EMBED` §3 · `ENTITY-CORE-PROTOCOL` §1.6, §4.10 (a) (a
finite frame bound) · `PROPOSAL-POST-0.8.3.38-C-A-RECEIVER-DECLARES-ITS-FRAME-MAXIMUM-AND-A-SENDER-READS-IT` C3 (the floor
a receiver may declare, 65,536 bytes) · `APP-CONVENTION-FILES` Amendment 5 (the same road for a folder) and Amendment
18 (A18-4: one rule, two rows).
**Term:** frame floor — the smallest frame payload a conformant receiver may declare, 65,536 bytes (core `-C` C3)
**Configuration space:** none. A reader still chooses whether to fetch a body. An author still chooses inline or pointer
under the ceiling.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`

---

## §0 Where this came from

An application host's feed carried long posts as `{tag: "pointer", hash}`, as EMBED §3 requires above 16 KiB. Over a live
connection nothing served that blob, so a reader drew the post's fallback and lost its body. FEED, EMBED and
`SYSTEM-DATA-EXCHANGE` §2 place no road for those bytes. The host built the road `EXTENSION-CONTENT` §4.1 already
describes, measured it on two peers, and asked for its name to be pinned (its `A-12a-1`). It also asked what EMBED's
16 KiB protects that CONTENT's 64 KiB and the frame budget do not (`A-12a-2`). The number is widely read as a
system limit, and it is not one.

## §1 P-1 — a post's bytes are read through the post `[MUST]`

**The ladder, walked** (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0).
- *Step 1:* no extension operation serves a blob because an entry at a path names it. `system/content` `get` is scoped
  to a content namespace, and `system/tree` `get` answers the entry, not its bytes.
- *Step 2:* `EXTENSION-CONTENT` §4.1 is the road. A client with a capability for a handler's path reaches the content
  that handler manages, and §4.2's `get-request` serves it. §4.4 step 1 admits a blob only through a record at the
  request's resource that the handler wrote or validated, and *never a binding a caller could have written*.

**So nothing is designed except the handler's name**, which two hosts must agree on.

> **The bytes a feed entry names are served by the handler `app/feed`, operation `get-request`** (`EXTENSION-CONTENT`
> §4.2: `{blob_hash, hashes}` → `system/content/content-response`). **The resource is the entry's path**, under
> `/{author}/app/feed/`, and dispatch checks the caller's grant on that path before the body runs. The body serves only
> what the entry at that path says:
>
> 1. **No `app/feed/entry` is bound at the path:** `404 not_found`, the answer a tree `get` of the path gives.
> 2. **`blob_hash` is neither the entry body's `pointer` hash nor a rendition's `pointer`**, or a requested hash is neither
>    that blob nor one of its chunks: that hash is answered **exactly as a hash not held**, in `missing`.
> 3. **Otherwise** the blob and the requested chunks are served as `found`.

**Why the entry itself is step 1's proof here.** Only the author binds under `/{author}/app/feed/` (§1.1: the author
is the namespace), so no caller could have written the entry. **A host that relies on this MUST NOT write any grant
that lets another party write under its `app/feed/`.** A host that writes such a grant admits by the principal whose
write placed the entry, as `APP-CONVENTION-FILES` A5-2 says for a folder. This is the feed row of `APP-CONVENTION-FILES`
A18-4. A folder and a feed are one rule (who wrote the record at this path) with two answers to who can write there.

**The grant.** Whoever may read an entry may read its bytes. A share of a feed grants `system/tree` `get` on the feed's
paths **and `app/feed` `get-request` on the same paths**, and no `system/content` entry.

**Why this name.** The entry types are `app/feed/*`, and a handler sits beside its types, as `app/files` does beside
`app/files/*`. `app/feed/` is already in `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b's closed set as this convention's
namespace. §4.1b's row gains *"and the handler `app/feed`"*.

**Not covered here.** A gatherer's mirror (§6) holds other authors' entries under their own paths. A reader of a mirror
reads each entry's bytes from its author's `app/feed` road, or from a gatherer that serves them under its own proof.
The second is not designed, and waits for a host that needs it.

*Rows (§11).*
- **`FEED-15`:** a post above the inline ceiling is read live. The entry's body arrives whole through
  `get-request`. Without the grant, the read is `403` at dispatch.
- **`FEED-16` ⛔:** at an entry whose body does not name a blob the peer holds for something else, that blob's hashes
  are not held. *The falsifier for step 2.*

## §2 P-2 — what the inline ceiling protects, and the bound it was missing

### 2.1 The three numbers, read

| number | where | what it governs |
|---|---|---|
| **16,384 bytes** | `APP-CONVENTION-EMBED` §3, `inline-payload` `.size (1..16384)` | the largest byte string the `inline` arm may carry. Above it, `pointer` |
| **65,536 bytes** | `EXTENSION-CONTENT` §4.3, `INLINE_THRESHOLD` | whether a handler sends a small blob's **chunks along with** its metadata response, to save a round trip. **Not a size limit on anything.** Content of any size is a blob |
| **16 MiB** | `ENTITY-CORE-PROTOCOL` §1.6, §4.10 (a) | a *default* frame bound. The MUST is only that a bound exists |

### 2.2 The ceiling's written reason does not hold

EMBED §3 says *"Inline bytes inflate trie nodes + `.list`"*. A trie maps a path to a hash. An entry's body lives in the
entry entity, never in a trie node, so the trie does not grow with it. The number came from one seat's report of an
inline payload over 10 MB failing, and from there it was set at *"icons/SVG only"*. No derivation of 16 KiB exists in
the corpus, the pre-split archive, or the seats' documents.

### 2.3 What a ceiling must actually protect

- **An entry is one entity, and an entity is never split across frames.** A response that cannot fit an entity refuses
  it (`EXTENSION-CONTENT` §4.2).
- **An entry is written once, for readers its author cannot see**, so the author cannot read their frame budgets. Any
  bound must hold at **every** conformant reader. That makes it a fixed number, not a per-session one.
- **The smallest frame a conformant reader may declare is 65,536 bytes** (core `-C` C3).

So **every entry must fit in 65,536 bytes, with its envelope.** That is what the ceiling protects, and it is why
CONTENT's 64 KiB **cannot** be the inline ceiling: an entry carrying a 64 KiB inline payload exceeds the floor, and a
reader at the floor can never fetch it.

**The ceiling alone does not protect it.** `fallback` is an unbounded `tstr`. `renditions`, `params` and `reply` add
bytes too. One host's first long-post build copied the whole text into `fallback`. Each payload stayed under 16 KiB,
while the entry as a whole had no bound.

### 2.4 The change (for review)

- **FEED §2.3 gains `[MUST]`:** *"An entry's encoding is at most 61,440 bytes. The bound is the frame floor (65,536)
  less 4,096 for the envelope and the entry's signature. An author with more to say uses a `pointer` body."* A reader
  refuses a larger entry as invalid. A cross-peer seam, pinned.
- **EMBED §3's ceiling stays 16,384.** It leaves the entry three-quarters of the floor for its other fields. Every seat
  has already built it, and nothing measured argues for a different value. **Its stated reason is replaced:** *"An
  entity carrying an inline payload must fit, whole, in the smallest frame a conformant reader may declare. The
  ceiling leaves room for the rest of the entity. A container convention bounds the whole entity (FEED §2.3)."*
- **`fallback` SHOULD be short**: a line or a title, never the body again. A host that derives it from the body takes
  the first line.

*Rows (§11).*
- **`FEED-17`:** an entry encoding to 61,441 bytes is refused by a reader as invalid. One at 61,440 is accepted.
- **`FEED-18`:** an entry whose inline payload is under the ceiling and whose `fallback` repeats a 50 KiB body is
  refused.

**For review, specifically:** the 4,096-byte envelope margin; whether EMBED should state the whole-entity bound itself
for every container, or leave it to each container convention as written here.

## §3 Realization

| rule | rests on |
|---|---|
| P-1 the road | `EXTENSION-CONTENT` §4.2 `get-request`, at handler `app/feed`, resource = the entry's path · §4.4 step 1 against the entry bound there |
| P-1 the grant | core `system/capability` `configure`, writing `system/tree` `get` and `app/feed` `get-request` on the feed's paths |
| P-2 the entry bound | the entry's ECF encoding (`ENTITY-CORE-PROTOCOL` §1.2), checked by the reader on decode. **No operation** |

## §4 What builds against this draft

§1 is built at one host and measured on two peers. A second host builds it to fold. §2 is reviewed by the three seats
that locked EMBED's spine before it is for build. **No host's current posts change**: a host already writing pointer
bodies above 16 KiB, with a first-line fallback, already meets §2.4.

## §5 Amendment 1 (2026-12-13): a line is not a bound, and the whole-entity bound has one home

**From the first review.** The first host to review §2 changed one thing in its own build. Two more reviews are still
due.

### 5.1 `fallback` is bounded in bytes `[MUST]` (A-12c-2)

*"A line"* bounds nothing: a long post pasted with no newline is one line. The first host's first build of 2.4 made an
83,999-byte fallback from an 84,000-byte post. **2.4's third bullet becomes:**

> *`fallback` is at most 1,024 bytes of UTF-8. A host that derives it from a longer text cuts at a character boundary
> and MAY end it with `…`. A reader refuses an entry whose `fallback` is longer, as it refuses one past the entry
> bound.*

Without a byte bound, only hosts that happen to cut meet the 61,440 entry bound. 1,024 is far inside it. *Row:*
**`FEED-19`**: an entry whose `fallback` is 1,025 bytes is refused, and one of 1,024 is accepted.

### 5.2 The whole-entity bound is EMBED's, stated once for every container

The first review answered §2.4's second question **yes**. The derivation (one entity, never split, at the frame floor) belongs
to every container of an embed node, not to the feed. **EMBED §3 states the whole-entity bound itself: 61,440 bytes for
any entity that carries an inline payload.** FEED §2.3 cites it rather than restating it. The margin of 4,096 was
accepted by the first reviewer.
