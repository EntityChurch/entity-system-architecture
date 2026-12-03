# EXPLORATION — building the one-verb products on this substrate: send-a-file, send-a-message, and the pipe we decline

**Status:** EXPLORATION (2026-10-16). Written to be attacked. Nothing here is ruled.

**Companion to** `EXPLORATION-IROH-AT-1-0-RE-READ`, which established *what* the difference is. **This
one tries to build their products on our substrate**, which is the part that finds gaps a comparison
cannot: a small app designed end-to-end against a large specification is the best instrument we have
for discovering where the specification is silent, awkward, or quietly dangerous.

**Method.** Every step below is traced to the normative text that authorizes it, and the walk was done
against the documents rather than from memory. ⭐ **Three of the findings exist only because the walk
was done** — they are invisible from the comparison, and two of them are about *our* text.

---

## §0 First: what a "ticket" is

**It is iroh's word, not ours, and it names a convenience rather than a mechanism.** A ticket is a
single opaque copy-pasteable string — base32, with a short type prefix — that bundles **everything a
receiver needs to begin, with nothing else required**:

| A ticket carries | Their value | Our equivalent, today |
|---|---|---|
| **who** | the endpoint ID (an Ed25519 public key) | `peer_id` — a multikey over a digest |
| **where** | direct address hints and a home-relay URL | a `system/peer/transport/*` profile entity |
| **what** (a blob ticket) | the BLAKE3 root hash | a content hash, or a tree path |
| **may you** | *nothing — the ticket's secrecy is the authorization* | a capability grant, bound to its grantee |

`sendme send ~/photos` prints one; `sendme receive <ticket>` consumes one; the file moves. That is the
whole user interface, and it is why the tool spread.

**Two properties are worth separating, because only one of them is a trick.** The *bundling* is
ordinary engineering — four values concatenated and base32-encoded. The *self-certification* is the
real content: because the "who" is a public key and the transport authenticates against it, **a
tampered ticket cannot redirect you to an impostor — it can only fail.** A reader who changes the
address gets a connection that does not authenticate; a reader who changes the hash gets bytes that do
not verify. **That property is also ours**, and for the same reason: our dial authenticates the
`peer_id` through the session proofs, and our content verifies against its own hash.

⇒ **So a ticket is not a mechanism we lack. It is a serialization we have never written down**, and
everything below keeps running into that one fact.

---

## §1 The pitch, in their terms

Their line is *"a dial-any-device networking library that just works,"* and the framing that stuck in
public is **"Tailscale connects devices. Iroh connects applications."** Extending the ladder by the
**unit each one names** gets us a sentence of the same shape, and the inversion does the work:

> **Tailscale connects devices. Iroh connects applications.**
> ⭐ **The entity system addresses data — and the connection is an implementation detail of reaching
> it.**

Said the way their README would say it: **you do not dial a peer, you name a thing — and the peer is
wherever that thing happens to be.** The parallel feature-for-feature pitch, with the honest column
kept honest:

| They promise | We promise | Honest state |
|---|---|---|
| dial any device by public key | address any **thing** by `(peer, path)` or by hash | ours, and strictly wider |
| encrypted by default | a mandatory channel floor with a **hybrid post-quantum exchange** | ours, and stronger — theirs is optional |
| works behind NAT | asymmetric NAT and async delivery work; **live double-NAT is not a floor promise** | **theirs, clearly** |
| bring your own protocol over ALPN | the type system — and the type is **fetchable data**, not a string | ours |
| batteries sold separately (blobs, docs, gossip are other crates) | the extension set is the system | different shape, not better or worse |
| one command | **five steps** (§2.6) | **theirs, and it is measurable** |

⚠ **The marketing lesson from their own reception should be taken too:** the loudest public criticism
of iroh was never technical — it was that the page did not say what the thing was *for*. A system
whose pitch is *"addresses data"* is **more** exposed to that failure than one whose pitch is *"sends
a file,"* not less.

---

## §2 Building `sendme` — the walk, against the actual text

**The headline is that most of it already exists and I did not have to design it.** `APP-CONVENTION-SHARE`
defines **`app/share/publication`**: a share with **no audience and no minted token**, authorization at
fetch **none required, pull-only**, and its own summary of the model is *"reaching the bytes is the
whole protocol."* That is the `sendme` product, already specified.

### 2.1 The sender's five steps

1. **Ingest.** The file becomes a `system/content/blob` — a manifest listing ordered chunk hashes —
   plus `system/content/chunk` entities, under **content-defined chunking** (FastCDC recommended).
2. **Bind it where it can be found.** Hash Tree Presence: bind the hash under a content namespace so a
   fetch resolves. *(An SDK closure helper already does this step.)*
3. **Author the publication.** `app/share/publication {title, target: {tag: "blob", hash: H}}` — and
   note the target is **tagged**, `blob` or `prefix`, so sharing a live subtree is the same type.
4. ⚠ **Authorize the read.** `app/share/publication` carries a **MUST** that the target be retrievable
   by a consumer presenting no token — and *"where the peer's connection-time floor does not already
   cover the target, something must authorize that read, and authoring it is part of publishing."*
   **This is the step that is not a formality** (§2.4).
5. **Be reachable.** Publish a transport profile carrying a dial address, or be reachable some other
   way. **This is where we are weaker than they are** (§2.5).

Then the one thing that does not exist: **print a string.**

### 2.2 The receiver's walk

Dial the address; the responder's **first frame** carries its `hello`, its `system/peer` and its
session proof, so the receiver authenticates the sender **before identifying itself** and checks that
identity against the `peer_id` it was given. Then a hash-addressed fetch returns the blob manifest;
the chunk hashes come from the manifest; **each chunk is verified by its own entity hash on receipt**;
reassembly follows the manifest order. Interrupted, it resumes — the receiver tracks which chunks it
holds and asks only for the rest.

**So verification and resumption are not things we would have to add.** They fall out of the content
extension as specified.

### 2.3 ⭐ What the entity-system version gets for free that `sendme` cannot have

This is the §2-of-the-companion claim — *the difference is at the second verb* — made concrete:

- **Share a subtree, not a snapshot.** `prefix-target` is the same type with a different tag. The
  receiver can come back and the contents can have changed. A blob ticket names frozen bytes forever.
- **Give an audience instead of a secret.** `app/share/record` is the same object with an `audience`,
  and the audience is **the minted token's grantee** — so access is **revocable**, which a secret URL
  is not. ⚠ *And the convention spends its §1.1 on the trap here: the audience goes in the grantee,
  **never** in the grant's `peers` scope, which is the network dimension — populating it fails
  **silently and totally** at the cross-peer seam while passing every local test.*
- **Subscribe.** The receiver can watch the prefix instead of re-fetching it.
- **Dedup on arrival.** Chunks the receiver already holds are not transferred, across *all* content
  it has, not just this transfer — and because chunking is content-defined, **an edited file re-sends
  only the edited region.**
- **The bytes keep their identity afterwards.** They land as entities in the receiver's own tree, not
  as a file that has forgotten where it came from.

### 2.4 ⛔ The first thing the walk found, and it is about our text

**Step 4 has exactly one mechanism available to it, and that mechanism has a documented second
effect in the opposite direction.**

The policy table is keyed by `{peer_pattern}`, and that key is **closed to three forms**: an identity
hash, a Base58 peer-id, or the literal `default`. **Partial prefixes are refused**, deliberately. So
*"anyone may read this"* has one spelling — a **`default` entry** — and the scope narrowing has to
happen inside the entry's grants rather than in who it matches.

That part is fine. The hazard is that **the same entry is read at two trigger points with opposite
senses**: at authenticate-response it is a **union term** (it *adds* to the floor), and at
capability-request time it is a **per-peer ceiling**. With no entry at all there is no request-time
ceiling, because that step *"only enforces bounds that exist."*

⭐ **So creating a `default` entry in order to publish one file converts *no request-time ceiling* into
*this request-time ceiling*, for every peer that holds no entry of its own — and the failure is silent
in the direction that matters.** The publication becomes reachable, which looks like success, while
unrelated requests from unlisted peers begin failing subset-validation.

**The convention already names this and answers it with a `[SHOULD]`: write the entry as the union of
the publication's grants with whatever the deployment already intends to allow.** That is the right
rule. **But it is a rule addressed to a human author, for a step that a one-command tool performs
invisibly** — and *"the tool wrote a `default` policy entry for you"* is not a sentence any publishing
UI is going to show. ⇒ **This is the strongest argument for a composite publish operation, and it is a
safety argument rather than a convenience one.**

### 2.5 The second thing: reachability is the real gap, and it is not news

Their sender is reachable because hole punching plus a relay fleet makes it so, and they quote
10–20% of connections needing the relay. Our sender must have a dial address, and the honest floor is
asymmetric NAT plus async delivery, with live double-NAT sessions not promised. **For a
send-a-file-to-a-friend product this is the binding constraint, not the data model** — everything in
§2.1–§2.3 is moot if the sender cannot be dialed.

⭐ **But the walk sharpens what the fix has to be.** `sendme`'s shape needs *live* reachability because
the bytes exist only during the transfer — *"files aren't stored server-side; they exist only during
active transfer."* **Our publication does not have that constraint**: the blob is an entity in a tree,
so a publication can be served by **anything that holds the chunks and is reachable**, and the
receiver verifies every chunk against the manifest regardless of who served it. ⇒ **the
mirror/async path is a first-class answer here where it is not one for them** — which is a different
and cheaper answer to NAT than punching, available for exactly the product under discussion.

### 2.6 ⭐ Five steps against one — the measurable onboarding cost

This is the clearest number the exercise produced. Their sender: **one command.** Ours: ingest, bind,
author, authorize, be-reachable — **five**, one of which (§2.4) is a documented footgun and one of
which (§2.5) may not be satisfiable at all on a home connection.

⚠ **The right reading is not "the design is too complex."** Four of the five steps are exactly what
buys §2.3's list, and a product that wants none of §2.3 should not be paying for it. **The reading is
that the composite is missing**: *publish-this-file-to-anyone* is a known, frequent, safety-sensitive
composition of five primitives, and it is currently assembled by hand every time. **That is an SDK and
convention question, not a protocol change** — the primitives are right.

---

## §3 Building the mail case — and the property email cannot have

Reading the second example as a *send-a-message* tool rather than a file transfer leads somewhere more
interesting, because the inbox extension has already made a strong, unusual choice.

⛔ **CORRECTED 2026-10-16. The first version of this section led with *"there is no unsolicited
inbox,"* and that is wrong — it reads as *impossible* when the truth is *default-deny*.** Grant anyone
the authority to write at a path and you have an unsolicited inbox; whether you want one is a separate
question. **And it is not an inbox feature at all** — it is a grant at a path, which is the same
mechanism that publishes a file (§2.4). The inbox extension's own phrase is scoped to the
**`deliver_to` async-result path**, where a delivery requires a `deliver_token` naming who may deliver
where and is refused without one. **That is one rule about one field, not a property of the system.**

**What is actually true, and it is enough:** reaching another peer at all is an authorized operation,
so **a stranger with no grant is refused at the capability check before any handler runs** — and a
deployment that wants strangers admitted says so, in a grant, scoped to a path. *Default-deny,
switchable, and the switch is the same one everything else uses.*

### 3.1 ⭐ The address is a grant, so the address is revocable

Restating it as a product:

| Email | Here |
|---|---|
| your address is a **bearer identifier** — anyone who learns it can use it, forever | reaching your inbox is an **authorization**, held by a named party |
| blocking a sender is a filter applied **after** delivery | withdrawing a grant means the message is **never admitted** |
| spam is the cost of being reachable by strangers | reachability by strangers is **a thing you switch on**, and scope-limit |
| leaking your address is permanent | a grant is revoked, or expires on its own |

⭐ **The one-sentence version: handing someone your address and granting them a capability are the
same act here, which makes "unsubscribe" a real operation rather than a request.**

### 3.2 But the honest cost is introduction, and it is the whole value of email

**Email's defining property is that a stranger can reach you**, and a system where that requires a
prior grant has not beaten email, it has **changed the subject.** So a mail-shaped app needs a
deliberate **introduction surface** — a public, deliberately narrow, cheap-to-withdraw way for someone
you have never met to say one thing to you.

The mechanism exists and it is §2.4's: a **`default` policy entry** granting `system/inbox:receive`,
scoped by its grants to one contact path and nothing else. A mailbox flap — anyone may push something
through it, it opens onto one small room, and it can be nailed shut without changing your identity or
telling anyone.

⛔ **Three things that shape is missing, and they are an app-convention gap rather than a protocol
one:**

- **Nothing bounds volume.** A capability says *may*, never *how much*. An open flap is an open flap,
  and the anti-abuse question that content publication answers with probe-and-precedence has no
  counterpart here.
- **The withdrawal is all-or-nothing against unknown peers.** The policy key admits no prefixes, so
  *"anyone except this one"* is spelled by adding a specific entry per bad actor — workable for a few,
  not for a flood.
- **`default` is the same single entry §2.4 already fights over.** A peer that publishes files *and*
  accepts introductions is writing both into one entry, and their union is the thing that must be got
  right.

⇒ **The composite argued for in §2.6 and the one needed here are the same composite.**

---

## §4 The pipe we decline — and what it is evidence of

A `dumbpipe` equivalent would be `app/pipe`, an operation carrying opaque bytes, joining two streams.
**It would work, and it would be a bad idea**, and the reason is the companion document's thesis
running in reverse: every EXECUTE here is authored, signed and capability-checked, so a byte pipe
would pay a signature and an authorization check per chunk to deliver something `netcat` does for
free. The substrate's price buys properties a pipe explicitly does not want.

⭐ **But their 200-line wrapper spawning an ecosystem is data, and the honest reading is not
dismissive: there is real demand for *a socket to a key*, and we do not serve it, because our
transport primitive is not a product.** That is the deliberate consequence of §3's layering in the
companion — the layer above the transport *is* the product here — and the price of it is that this
particular demand is one we route elsewhere rather than meet. **If it were ever to be met, the honest
shape is a bridge at the transport seam, never an application type.**

---

## §5 What the exercise says to change

Ordered by how much is earned. **None of this is a protocol change** — which is itself a result, and
the strongest evidence from the walk that the primitives are right.

1. ⭐⭐ **A serialized shareable reference.** Everything above ran into it. It is the *only* thing
   between the existing publication type and a one-command product, it is self-certifying for the same
   reason theirs is, and the companion established that the field has now derived the object three
   times independently. **What it must carry is already enumerated by the slots: who, where, what, and —
   ours alone — may.**
2. ⭐⭐ **A composite publish operation, argued on safety rather than convenience.** §2.4 is a
   footgun with a `[SHOULD]` addressed to a human, sitting inside a step a tool performs invisibly;
   §3.2 needs the identical union written correctly. **A composite is where the union gets written once
   and reviewed once.**
3. ⭐ **An introduction-surface convention for the inbox.** The *no unsolicited inbox* ruling is
   right and it is unusual; what is missing is the deliberate opposite — the narrow public flap, its
   volume bound, and what withdrawal means when the audience is *anyone*.
4. **Say the mirror answer to reachability out loud.** §2.5: because a publication is entities rather
   than a live stream, it can be served by anyone holding the chunks and verified against the
   manifest regardless — **a cheaper answer to NAT than punching, for exactly this product**, and one
   their design cannot use.
5. **Take the pitch seriously as a design input.** §1's ladder is the honest framing, and the honest
   column has two entries in their favour (NAT, and five-steps-against-one). The second is ours to
   close and item 2 is how.

---

## §6 The ledger, kept honest

**Where we are ahead and it is structural:** the second verb (§2.3), revocable access where theirs is
a secret, dedup that survives an edit, a mandatory post-quantum channel floor, a revocable address
(§3.1), and a reachability story that does not require liveness (§2.5).

**Where they are ahead and it is not a maturity gap we grow out of:** live reachability behind
double NAT, and **one command against five**. The first is engineering we have sequenced; **the second
is a composition we have not written, and it is cheap.**

**Where the comparison is simply a category error, in both directions:** they have no data model and
do not want one; we have no byte pipe and should not want one.

**Open, and deliberately not settled here:** what the serialized reference's grammar is and where it
lives (a convention over existing pieces, not a new mechanism); whether the composite publish belongs
in the SDK surface or in the share convention; and whether an introduction surface can bound volume
with anything the capability model already has, or needs something it does not.
