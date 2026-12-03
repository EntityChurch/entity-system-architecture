# EXPLORATION — iroh at 1.0, re-read: the one-verb product, the layering inversion, and what QUIC is to a channel binding

**Status:** EXPLORATION (2026-10-16). Written to be attacked. Nothing here is ruled.

**Why re-read a system already read.** The earlier comparative read was taken before 1.0 shipped and
before this corpus had a channel layer. Both ends of the comparison have moved: iroh published a
retrospective on how it reached 1.0, and the core protocol now defines a **channel binding registry**
in which a transport is one document and one row. The question *"how does QUIC compare, since it is
foundational to them"* could not be asked precisely before that registry existed. It can now, and the
answer is the most load-bearing part of this document.

**Sources opened at primary or near-primary:** the iroh 1.0 road-to retrospective · the 1.0 release
note · the `sendme` and `dumbpipe` product pages · IETF datatracker state for QUIC multipath, QUIC
address discovery and QUIC NAT traversal · RFC 9000 / RFC 9001 / RFC 8446 / RFC 7250 / RFC 9266 for
the mechanisms each side claims. On our side: the core protocol's §1.6, §2.10, §2.11, §4.0, §4.0a,
§4.2a, §4.2b, §6.11; the three channel-binding documents; `EXTENSION-CONTENT` §1.2–§3.6;
`EXTENSION-NETWORK` §6.1–§6.5 and §10.3; `GUIDE-CONFORMANCE` §7b.

**Regions searched, so the negatives below are reviewable:** **this corpus** (`specs/`, `guides/`,
`docs/proposals/`, `docs/research/`, the design register) — iroh is present in nine documents and two
register rows; **the pre-split archive**, through its title index and then full-text — two documents,
a comparative analysis and a bridge-transport cross-check, both pre-1.0; **the paper corpus** (~505
files) — **zero occurrences** of iroh, `sendme` or `dumbpipe`. So the papers carry no position on this
system, and nothing below contradicts one.

---

## §0 The result

**Three findings, and the second is the one worth the re-read.**

1. **`sendme` and `dumbpipe` occupy that spot because they are one-verb products, and one verb is
   exactly where a data model costs everything and buys nothing.** The overlap with this system is
   real and it is one operation wide. It does not generalize, and the reason it does not is
   structural rather than a matter of maturity (§2).

2. ⭐ **The difference is a layering inversion, and it is sharper than "they lack a data model."** For
   iroh, QUIC *is* the architecture — identity, protocol selection, multiplexing, path management and
   NAT traversal all live **inside** the transport. Here each of those lives **above** the channel, and
   the channel contract asks of a substrate only *an ordered, reliable byte stream.* **That is the
   mechanism behind the intuition that this design is the more agnostic one, and it has a measurable
   consequence: we can adopt QUIC's finished half and decline its unfinished half, because our
   layering does not fuse them. Theirs does** (§3, §5).

3. **The hypothesis that the difference is "types as data" is correct and understated.** The
   difference is not that we have types; it is that **the type travels with the data and is itself
   addressable**, where their protocol identifier is a string chosen in a handshake and meaningful
   only to code that already knows it (§4).

**And one correction to an expectation this read began with.** Their verified streaming was assumed
to be a capability we lack. It is not — this corpus has chunk-level incremental verification and
resumable transfer already, and on the axis that actually distinguishes the two designs
(**edit-stability**) ours is the stronger one and theirs is the cheaper one (§6).

---

## §1 What their own retrospective says, in their words and at their emphasis

1.0 shipped mid-2026 after sixty-five prior versions. The retrospective is mostly a story about
**removal**: blobs, documents and gossip left the core and became separate crates, because *"attempting
to guarantee quality across an expanding API was untenable"* — what remained was *"the intersection of
what all users needed."* The stated end state is *"iroh would be just direct connections dialed by
endpoint id."*

The core, as it stands: an endpoint is an Ed25519 public key; the transport is QUIC and only QUIC
(via a fork of quinn, to get multipath); encryption is TLS with **raw public keys** (RFC 7250) rather
than certificate chains, explicitly to escape what they call the *"Rube Goldberg construction"* of
self-signed certificates; protocol selection is **ALPN at the TLS handshake**, so *multiple protocols
require multiple QUIC connections*, with shared internal state so the hole punch is not repeated;
address lookup is signed DNS records on BitTorrent's mainline DHT, or a centralized service; relays
are a conscious *"compromise on p2p purity."*

The non-decisions are as informative as the decisions: configurable key algorithms **rejected**;
post-quantum **signatures** rejected because the keys are too large *and because the endpoint ID is the
key*, so PQ signatures would require deriving the ID from the key instead; encrypted ClientHello
acknowledged as future work, since ALPN is currently visible to an on-path observer; DHTs of their own
**rejected** outright.

### ⭐ The standards asymmetry — a finding, and it is new

The retrospective's self-description is *"a minimal library that heavily relies on existing
standards,"* and the 1.0 note says they prefer *"open standards, preferring IETF drafts whenever
possible."* That is straightforwardly true where the standard is finished: RFC 9000, RFC 8446,
RFC 7250 are the load-bearing three, and building on them is the right instinct.

**But the three mechanisms that differentiate them are not finished standards, and the most
differentiating one is the least finished.** Checked at the datatracker rather than inferred:

| Mechanism | What it is to them | Standards state |
|---|---|---|
| QUIC **multipath** | transport migration; the reason they forked their QUIC stack | WG draft, in IESG processing toward Proposed Standard |
| QUIC **address discovery** | reflexive address without a separate reflector | WG draft, early |
| QUIC **NAT traversal** | **the hardest-won asset in the system** | **individual draft, never adopted by the working group**; a new revision circulated this month |

⭐ **So a 1.0 that promises wire stability carries, at its differentiator, a moving and unadopted
draft.** They are not hiding this — they keep extension points and say 1.0 means the wire and the API,
not the end of development. The point is not a criticism of their judgement; it is that **"we rely on
standards" is strongest exactly where they are least distinctive, and weakest exactly where they are
most.** A design that wants their connectivity results should know which parts it would be inheriting
as settled and which as in-flight.

---

## §2 `sendme` and `dumbpipe` — why they look like they cover this system's ground

`sendme`: one side runs a send on a directory and gets a pasteable ticket; the other runs a receive on
that ticket and the bytes move directly. Transfers are verified and resumable, sizes unbounded,
**nothing is stored and nothing is named**, and **there is no authentication** — the ticket's secrecy
*is* the authorization. `dumbpipe`: a listen produces a node address, a connect to that address joins
stdin to stdout across the internet. Their own description is *a unix pipe between computers* and *a
200-line wrapper around the iroh crate.* Both were published as demonstrations and both were adopted
far past that, spawning a visible clone population.

**Why they feel like they cover a lot of this system.** Because the two operations they implement —
*move this file to that person* and *give me a socket to that key* — are the two operations where a
data model is pure overhead. Content addressing plus a connection is **sufficient** for both. Nothing
in either product is waiting on a type, a path, a capability or a namespace, so a reader who evaluates
a system by those two verbs will find the comparison flattering to them and puzzling about us.

⭐ **The distinction is at the second verb, and it is not a maturity gap.** The ticket is
`(content hash, endpoint address)` — a *what* joined to a *where*, in one string, with permission
supplied by secrecy. Ask anything that is not "move these bytes once" and it has no place to put the
answer:

| Ask | The ticket's answer |
|---|---|
| has it changed since you sent it? | there is no identity for the thing, only for the bytes |
| give me one file out of that directory | the ticket names the root; paths are not addresses here |
| let my colleague read a subtree, not the whole thing | authorization is ticket secrecy, which does not subdivide |
| prove to a third party that you sent this | nothing is signed; the channel authenticated a key, not a statement |
| keep it, and let me ask again next month | *"files aren't stored server-side; they exist only during active transfer"* |

Each of those is one line here — a path, a subscription, an attenuated capability, an authored
signature, a bound tree entry. **So the honest statement is not that these tools are a reduced form of
this system. They are a different product that overlaps at one operation**, and the overlap is
complete rather than partial *within* that operation, which is why it reads as larger than it is.

### ⭐ What they prove, and it is worth taking seriously: a ticket is a product

The clone population is the evidence. **One pasteable string that carries everything the receiver
needs is a user-interface primitive, and it was enough on its own to produce an ecosystem.** This
corpus has already ruled the identity half of that object — the shareable reference is a **name plus
an anchor**, where the anchor is the content hash of a quorum entity rather than a key, because a key
is the identity's *current address* and rotates. The deployed precedent weighed there was Nostr's
`nprofile` (pubkey plus relay hints, because a bare key does not say where to look).

**iroh's ticket is a third independent derivation of the same object, and it carries a coordinate the
earlier study did not weigh: the content coordinate.** `nprofile` answers *who and where*; the ticket
answers *what, and where to get it*. This system has every component — the anchor, the handle and
transports, the path or hash, and a real capability instead of secrecy-as-authorization — and **no
single serialized form that carries them together.** That is a bounded, concrete gap, and it is the
most transferable thing in this entire read. It is not a core question: the pieces exist, and what is
missing is a convention over them.

---

## §3 ⭐ The layering inversion — the mechanism behind "more agnostic"

Set the two stacks against each other by **where each concern is resolved**:

| Concern | iroh resolves it | This system resolves it |
|---|---|---|
| **who you are** | raw-public-key TLS in the QUIC handshake; the endpoint ID *is* the key | session proofs, **above** the channel (§4.6). ⭐ *"A binding authenticates no identity"* — whatever authentication a binding carries of its own is **never an input** |
| **what you are speaking** | ALPN, fixed at handshake; a second protocol needs a second connection | the entity URI **inside the frame**; one session carries every operation |
| **concurrency** | independent QUIC streams | demultiplexing by the envelope a response names (§6.11(b)); request-level head-of-line blocking is forbidden and driven as a conformance check |
| **surviving a network change** | QUIC connection migration | the session/connection split — the session and its held authority outlive the connection and re-attach |
| **getting through a NAT** | folded **into** QUIC (their punch is not separable as a socket) | a signaling extension; the punched path returns as **an ordinary live transport**, indistinguishable at the entity layer |
| **confidentiality** | QUIC's TLS | a **registered channel binding**, named by the address, never negotiated |

**Read the right-hand column as a single claim and it is this:** the substrate requirement is *an
ordered, reliable byte stream* — the weakest thing one can ask of a carrier — and the core reads
whether a binding is secure **in exactly three places**, an enumeration the specification deliberately
closes. Everything else is indifferent to what is underneath.

⭐ **The consequence, stated as a falsifiable difference rather than a preference.** Take away QUIC
from iroh and nothing survives: identity, multiplexing, protocol selection, migration and traversal
were all QUIC features. Take away any one binding here and the session, the proofs, the authority
model and every operation run unchanged over the next one — which is the registry's explicit promise:
a binding over another protocol *"is a further document and a further row, and changes no rule above
the channel."*

**This is not free, and the cost should be named.** Their fusion is why they get multipath,
migration, stream independence and traversal as one coherent engineering effort, while here each is a
separate piece of work at a separate layer. **Fusion buys integration; separation buys substitution.**
They chose the first deliberately and shipped; this corpus chose the second deliberately and has more
surface to finish. Neither is the mistake the other would call it.

---

## §4 "Types as data" — the hypothesis, tested and sharpened

The hypothesis entering this read was that the setup is broadly ours *minus* types as data. **It
holds, and it is weaker than the real difference.**

Their protocol identifier is an ALPN string: chosen before any application byte moves, fixed for the
connection's life, carried in the handshake where an on-path observer can read it (hence their
interest in encrypted ClientHello), and meaningful only to code that already knows it. There is no
registry a peer can consult and nothing to fetch. **A peer that meets an ALPN it does not know can
only refuse** — and because selection happens at handshake time, *speaking two protocols to one peer
costs a second QUIC connection.*

Here, the type is an entity: content-addressed, fetchable from the type namespace, with inheritance,
declared conformance levels (0 Unaware through 2+ Constrained), and **unknown fields preserved on
storage and forwarding** — a rule that is load-bearing rather than polite, because the content hash
covers all of `{type, data}`, so a peer that strips an unknown field produces a different hash and
breaks content addressing for everyone downstream.

⭐ **So the sharpened statement: the difference is not that we have types, it is that the type travels
with the data and is itself addressable.** The practical consequence is the one that matters: **a peer
that meets data it does not understand can still store it, forward it byte-faithfully, and go and
fetch the definition** — where their peer can only refuse. That is what lets data outlive the code
that wrote it, and it is a property no amount of maturity adds to an ALPN string.

**The counterweight, which should be stated because it is the honest half.** What the ALPN model buys
is that there is nothing to negotiate, nothing to parse, and nothing an attacker can steer. ⭐ **And
we should notice we made exactly their move one layer down**: a channel binding here is *named by the
address, never negotiated*, with **no bytes exchanged to choose one**, so there is no in-band step to
downgrade. **We chose their discipline for the channel and the opposite for the payload — and both
choices are right for their layer**, because a channel is a fixed small set where agility is a
liability, and a payload vocabulary is an open set where extensibility is the whole point.

---

## §5 ⭐ QUIC against the channel contract — what it is to them, what it would be to us

This is the question the channel layer made askable. The contract a binding must satisfy is six
properties: a fresh binding value both ends compute (C-0); whole, ordered transport messages (C-5);
and, for a **secure** binding, confidentiality and integrity under fresh keys (C-1), order and
no-replay (C-2), an exclusive binding value derived from the key exchange (C-3), and a protected
negotiation (C-4).

**QUIC offers a strict superset of that contract — and almost none of the surplus is readable above
the seam.** Streams, flow control, loss recovery, congestion control, 0-RTT and datagrams sit below a
layer whose own specification says *no guarantee of this protocol rests on the binding.* **So for us
QUIC is a performance and reachability improvement; for them it is the architecture.** That sentence
is the whole comparison compressed.

What a `quic` binding document would have to settle — and the first three are already answered by
precedent, which is the point:

- **The binding value.** QUIC uses TLS 1.3's handshake, so a keying-material exporter is available
  (RFC 9001). The existing TLS binding already rules that the binding value *is* the exporter and only
  the exporter, and that a different derivation is a different binding. That transfers unchanged.
- **0-RTT: refused.** Early data is replayable by design, and C-2 is what lets an authored request on
  its own session omit `expires_at`. A binding that admitted 0-RTT would silently break the rule that
  *a request the channel cannot protect protects itself*. The TLS binding refuses early data for
  exactly this reason; the QUIC row inherits the reasoning rather than re-deriving it.
- **Resumption: none.** Same precedent, same reasons — forward secrecy, and identity is re-proven per
  connection regardless.
- ⛔ **The stream question, which is genuinely open and is the only hard one.** The channel contract
  takes *an ordered byte stream*; QUIC offers a set of mutually independent ones. A binding that
  carries the frame stream on **one** bidirectional stream is trivially conformant and uses almost none
  of QUIC. A binding that maps frames onto **many** streams gets stream independence and **breaks C-5**,
  which requires each transport message whole and in order over one stream. *That is a contract
  question, not an implementation detail, and it is where a proposal would have to start.*

### ⭐ The one place QUIC reaches above our channel seam — and it is worth a proposal on its own

A QUIC connection is identified by connection IDs rather than a four-tuple, so it **survives a path
change**, keeping its keys and therefore its exporter. The binding value is the only value of the
channel that the session reads, and each session proof signs it. **So over a QUIC binding, a session
would survive a network change without re-proving anything** — the laptop moving from wi-fi to
cellular keeps its session, its held capabilities and its subscriptions, with no re-handshake.

No current binding gives that. The session/connection split is the analogue we have and it is more
general — it survives a **whole transport swap**, not merely a path change — but it pays a re-dial,
a fresh channel exchange and a fresh proof where QUIC pays a path validation. **This is the strongest
single argument for a QUIC binding, and it is a different argument from the hole-punching one that has
driven every previous discussion of QUIC in this corpus.**

**And the structural advantage, restated in its sharpest form:** a QUIC binding can be specified
against **RFC 9000 and RFC 9001 alone**. Multipath, address discovery and NAT traversal — the three
unfinished drafts of §1 — are not prerequisites, because migration-across-paths, reflexive addressing
and traversal are separable concerns here. ⭐ **They are not separable for iroh, which is why their
1.0 had to take the drafts along.** *We can buy the finished half of QUIC. They could not.*

---

## §6 The correction — incremental verification, and the axis that actually separates us

This read began expecting a gap: their verified streaming rests on BLAKE3's tree structure, so a
32-byte root hash verifies **any range** with a short proof, which is what makes `sendme` both
streaming-verified and resumable. The default content hash here is flat, and a flat hash cannot verify
part of an object. **The inference was that we lack incremental verification. Opening the content
extension shows we do not.**

Content here is a **blob manifest plus chunk entities**: each chunk is verified by its own entity hash
on receipt, the manifest's hash covers the ordered chunk list, and the specification states resumable
transfer as a property — *"a receiver tracks which chunks it has and only fetches missing ones."* The
verification and resumption properties are both present, reached by a different construction.

⭐ **And on the axis that actually distinguishes the two constructions, the result is two-sided and
ours is the stronger half.** Our chunking is **content-defined** (FastCDC recommended), so boundaries
are **edit-stable**: an insertion in one region does not invalidate chunks in the others. A hash tree
over fixed byte offsets has no such property — inserting a byte at the front shifts every chunk and
re-hashes the whole tree. Against that, their root is **32 bytes and needs no manifest fetch**, while
ours costs a round trip and a list that grows with the object.

| | hash tree over fixed chunks | manifest over content-defined chunks |
|---|---|---|
| verify a range | yes, short proof from a 32-byte root | yes, by each chunk's own hash |
| resume | yes | yes |
| fetch before you can start | nothing | the manifest |
| manifest size | none | grows with the object |
| **dedup survives an edit** | **no** | **yes** |

**For moving a file once, theirs is better. For a store that holds versions of the same file, ours
is.** That is the shape of the whole comparison in miniature, and it is also the clearest instance of
the rule this document keeps rediscovering: *they optimized the one verb; we optimized the second one.*

### The same pattern, once more: head-of-line blocking

Request-level head-of-line blocking is **forbidden** here — a fast request must not be gated behind a
slow one, and that is a driven conformance check, not an aspiration. What remains is **frame-granular**:
each frame's bytes are atomic on the channel, so one very large frame delays smaller ones for its
duration. iroh gets per-stream independence from QUIC and does not have this.

⭐ **But our answer is already in the data model rather than the transport: chunking makes the
blocking quantum a chunk.** A ten-gigabyte object is not one frame, it is thousands of chunk-sized
ones. **The same problem, solved one layer apart** — which is this document's thesis stated for the
third time, and the third independent derivation of it is what makes it worth promoting.

---

## §7 Where this leaves us

**What the earlier read got right and should be kept:** iroh occupies the layer below, not the layer
we live in; it is a reference architecture rather than a dependency; its traversal is not borrowable
as a socket; mainline-DHT-style signed records remain the cheapest path to global discovery. **One
earlier claim is now dated rather than wrong** — *"no published protocol specification"* was true
pre-1.0 and their release note still mentions none, but the claim ages continuously and should not be
restated without re-checking.

**What this read adds:**

1. **The cost of catching up on QUIC fell, and it fell for a structural reason.** Before the channel
   registry, "add QUIC" meant touching the connection layer. Now it is **one document and one row**,
   specified against two finished RFCs. That is the catch-up move, and the migration argument (§5) is
   a better reason for it than hole punching ever was.
2. **The one-verb reading is the answer to "what is fundamentally different."** Not maturity, not
   polish — the overlap is one operation wide and complete within it.
3. **The serialized shareable reference is the real gap**, and it is small. A third independent
   derivation of the ticket now exists in the field; this corpus has every component and no one form
   that carries them.
4. **Do not chase their traversal.** Already ruled, and the reasons are stronger now: the mechanism
   rests on an unadopted draft that moved this month.

**Open, and deliberately not settled here:** whether a QUIC binding carries the frame stream on one
stream or many, and therefore whether C-5 holds as written (§5); whether a session surviving a path
change is worth a binding document (§5); and where a serialized shareable reference would live, given
that it is a convention over existing pieces rather than a new mechanism (§2).
