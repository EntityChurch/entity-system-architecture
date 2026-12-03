# EXPLORATION — the entity system as a p2p library: the README, the six concepts, and the cold-start gap

**Status:** EXPLORATION (2026-10-16). Written to be attacked. Nothing here is ruled.

**What this asks, and why it is a different question.** The two companion documents compared
*architectures* and then designed an *application*. Both were the wrong altitude for the question that
keeps being asked, which is: **if this system shipped in the form iroh ships in — a library a developer
installs, reads a quickstart for, and uses — what is it?** Not the protocol, not an L5 convention: the
**core plus extensions, presented as a usable library.** That form is a real thing this system can
take, it has never been written down, and writing it down finds things the other altitudes cannot.

**Scope: core protocol, the extension set, and the SDK operation surface. Nothing above them.**

---

## §0 The previous pitch was bad, and the reason it was bad is instructive

The companion offered *"the entity system addresses data — and the connection is an implementation
detail of reaching it."* ⛔ **That is a category statement, not a benefit**, and it fails the exact test
that same document had just applied to iroh's own front page: *it does not say what the thing is for.*
Writing the criticism and then committing the error is worth recording, because the failure mode is
specific and repeatable: **a system defined by its generality will describe itself by its generality,
and that description is useless to the person deciding whether to install it.**

**A pitch is derived from the pain, not from the category.** So:

- **The pain iroh removes:** two machines cannot talk to each other.
- ⭐ **The pain iroh leaves behind, and nobody advertises:** you now have a byte stream, and you must
  invent a message format, a request/response scheme, a storage layer, a versioning story and a
  permission model — **for every application, again.**

That second one is the pain this system removes, and it is the pitch:

> # entity-core
> ### Peer-to-peer apps without inventing a protocol.
> **Every peer is a tree of typed, content-addressed data. Serving some of it to someone else is a
> write and a grant — no message format to design, no RPC to wire up, no permission system to build.
> The same call reads your own data or theirs; the only difference is who gave you the key.**

And the ladder, redone so each rung names what *moves*:

> Tailscale moves packets between devices. iroh moves bytes between applications.
> ⭐ **entity-core moves data with its meaning and its permissions attached — so the receiving end
> never has to guess what it got, or whether it was allowed to have it.**

---

## §1 The library, as its README would present it

### 1.1 Six concepts

A developer must hold these and nothing else:

| | | |
|---|---|---|
| **peer** | what you create. A keypair, a store, and optionally a listener | *the thing you are* |
| **peer id** | its public identity, derived from the key | *how others name you* |
| **path** | `some/where/like/this` — every peer has a tree of them | *where things are* |
| **entity** | `{type, data}`, addressed by the hash of its content | *what things are* |
| **grant** | what a peer may do, to which paths, with which operations | *who may touch what* |
| **handler** | your code, registered at a path prefix, answering operations | *what you add* |

**That is the whole vocabulary.** Transports, channels, sessions, capabilities-as-chains, chunking,
the content store and the emit pathway are all real and all *below* this line — a developer meets them
when they need them, and the quickstart does not mention one of them.

### 1.2 The quickstart, both sides

**Serving.** The entire server side of a peer-to-peer application:

```
peer = create_peer({
    listen_addr: "0.0.0.0:9100",
    grants:      [ read_only("public/*") ],      ; what a connecting stranger gets
})

peer.put("public/hello", { type: "app/note", data: { text: "hi" } })
```

**Consuming.**

```
peer = create_peer({})
note = peer.get("entity://{alice_id}/public/hello")
```

⭐ **Read the serving side again: there is no accept loop, no message type, no serializer, no
dispatch table and no authorization check.** The grant *is* the authorization check. The entity *is*
the message type. `put` *is* the publish. **The equivalent iroh program has to define an ALPN, run an
accept loop, invent a wire format, and write the permission logic itself** — and every other iroh
program invents a different one.

### 1.3 Adding behaviour is one more concept

```
peer = create_peer({
    handlers: [ handler("app/counter", { "increment": my_function }) ],
    grants:   [ allow("app/counter", ["increment"]) ],
})
```

…and any peer holding that grant calls it:

```
peer.execute("entity://{alice_id}/app/counter", "increment", { by: 1 })
```

**Local and remote are the same call.** If the id in the URI is yours it dispatches in-process; if it
is someone else's it goes over the wire. The developer does not choose.

---

## §2 Six concepts against five — and what the extra one buys

iroh's vocabulary is **endpoint · endpoint id · ALPN · connection · stream** — five, and genuinely
smaller. **But the honest comparison is not five against six:**

| | iroh | here |
|---|---|---|
| concepts the library gives you | **5** | **6** |
| …**and then you must invent** | a message format · a request/response scheme · a storage layer · a naming scheme · **a permission model** | **nothing** |

⭐ **Five concepts plus everything you must invent, against six concepts plus nothing.** That is the
trade, stated so a developer can actually make it — and it is a *real* trade, because a program that
needs none of the second column is better served by five concepts. **A chat relay, a log shipper, a
game netcode layer: iroh is the right tool and we should say so.** The moment two programs written by
two people have to agree on what they are sending, the second column is the entire job, and it is
where this system starts.

**The permission row is the one that does not have a workaround.** A message format can be borrowed
from protobuf; a storage layer from SQLite. **There is no library you install that gives two mutually
distrusting peers a shared, delegable, attenuable, revocable authority model** — that has to be in the
protocol, because both ends must agree on it and neither end can be trusted to enforce it alone.

---

## §3 The one API difference that matters: you never dial

The SDK's own sentence is the cleanest statement of it:

> *There is no "remote peer handle." You operate on your local peer. Your local peer routes to remote
> peers when the URI says so. **The connection is an internal implementation detail** — cached in the
> peer's connection pool, keyed by peer id, reused for subsequent requests.*

So `connect()` exists and is an **optimization**: it pre-warms the pool. The normal path is that you
address a URI and the library walks a normative ladder on your behalf — live connection, then
**reconnect without a fresh handshake** using the durable session entity, then transport-profile
resolution by priority, then a traversal attempt, then **store-and-forward if the peer is not
reachable right now**, and only then a failure.

⭐ **Two consequences that are genuinely better library ergonomics than a connection object, and
neither is advertised anywhere:**

1. **Offline is a case, not an error.** The last rung is store-and-forward. A `connect()`-shaped API
   has to surface *"the peer is down"* to the application; this one can accept the write and deliver
   it later, and the application code is identical. **iroh cannot do this and it is not a defect of
   theirs** — a connection library has nowhere to put an undelivered message, because it has no store.
   We have a store, so we have somewhere to put it.
2. **Reconnection is cheap because authority is durable.** Per-peer auth lives in the tree, not in the
   connection, so it survives a drop *and a process restart* — a reconnect skips waiting for a fresh
   grant. **A library whose auth state dies with the socket cannot offer this.**

⇒ **The README line is *"you never dial, you address"*, and the two bullets above are why that is a
feature rather than a euphemism.**

---

## §4 ⛔ What the library form is missing — and the biggest one is not NAT

Designing the README surfaced a gap that neither companion document found, because it is invisible
until you try to write the quickstart's *second* line.

### 4.1 Cold-start dial-by-identity does not work

`peer.get("entity://{alice_id}/public/hello")` resolves Alice's address from a **transport profile in
your own tree**. ⛔ **If you have never met Alice, it is not there** — and the network extension is
explicit that a consumer holding only a peer id and finding no profile has exactly two conformant
continuations: **obtain a verified transport-set by some means, or fail closed.** It also forbids
reporting that as *"the peer is unreachable"*, because what was established is that *this consumer
could not find a route*, which is not a fact about Alice.

**That rule is right. It is also the quickstart's second line failing.**

⭐ **And it is a bigger library gap than NAT traversal, which is the thing we have been treating as
the gap.** iroh's actual headline — *dial any device by its public key* — is **cold-start dial-by-id**,
and the hole punching is only how they finish the job. They solve the first half with signed records in
DNS or on the mainline DHT. **We solve neither half in the library's default path**, and the first
half is the cheaper one.

**The two answers are already on our books and this is the argument that they are load-bearing rather
than nice-to-have:**

- **Pairwise, out of band:** the serialized shareable reference — the thing the companions kept
  running into. **It is cold-start dial-by-id for one peer, and it is the reason a ticket feels like
  magic:** it carries the route, so there is nothing to look up.
- **Globally:** a signed-record discovery backend of the pkarr/mainline shape, off by default.
  Already identified as the cheapest path to internet-scale discovery.

⇒ ***The serialized reference is not a UX nicety. It is the missing half of dial-by-identity***, and
that reframing is the most useful thing in this document.

### 4.2 The other three, briefly

- **Live reachability behind double NAT** — the known gap; not a floor promise.
- **The grant vocabulary in the quickstart.** `read_only("public/*")` above is my shorthand; the real
  surface is a grant structure a developer must learn before line one of the serving example. **A
  library needs two or three named presets** — *read this prefix · call these operations · nothing* —
  with the full structure underneath for people who need it.
- **No "it just works" default for the listener.** `listen_addr` in the quickstart is a LAN address,
  which is honest and which iroh's quickstart does not have to be.

---

## §5 What the documentation set would look like

The user-facing question *"what would the guides look like"*, answered as a table of contents, because
the shape is the useful part:

| Page | What it must contain | Do we have the material? |
|---|---|---|
| **README** | §0's pitch, the six concepts, the §1.2 quickstart, and *one* honest paragraph on what this is not for | **Yes** — assembled here for the first time |
| **Concepts** | peer · id · path · entity · grant · handler, one page each, in that order | yes, scattered across core §1 and the SDK surface |
| **Quickstart** | serve, consume, add a handler — §1.2 and §1.3 | yes |
| **Permissions** | the grant presets, then delegation and attenuation. ⭐ **The page with no competitor** | yes, and it is the differentiator |
| **Going remote** | *you never dial, you address* · the ladder · offline-is-a-case · durable reconnect (§3) | yes |
| **Working with files** | chunking, dedup, resumable transfer, verification | yes |
| ⛔ **Finding a peer you have never met** | **the page we cannot currently write** (§4.1) | **no** |
| **vs.** | iroh · libp2p · Tailscale · IPFS, with §2's table and the *"use iroh if…"* paragraph kept | yes — and the field explicitly asks for this page |

⭐ **The gap in that table is the finding, not the table.** Seven of eight pages can be written today
from material that already exists. **The eighth is the one every reader of a p2p library opens
first.**

---

## §6 What this says about the design

**The library form is not a diminished presentation of the system — it is a legitimate one**, and
assembling it changed what looks important:

1. **The quickstart is competitive and nobody has seen it.** Six lines to serve typed, permissioned
   data to a stranger, with no protocol invented, is a strong showing against any p2p library, and the
   material has been sitting in the specification unassembled.
2. ⭐ **The honest *"use the other thing"* paragraph makes the pitch stronger, not weaker** (§2).
   A system that says *use iroh for a game netcode layer* is believable when it then says *and use this
   when two programs have to agree what they are sending.*
3. ⭐⭐ **Cold-start dial-by-identity is the gap, and it outranks NAT traversal in the library form**
   (§4.1). It is also *cheaper* than NAT traversal, and the two items that close it are already
   identified and currently filed as conveniences.
4. **Offline-as-a-case and durable reconnect are unadvertised strengths** (§3) that fall out of having
   a store under the connection, and no connection library can copy them.
5. ⚠ **And the §0 failure is worth keeping as a standing caution:** this system will describe itself
   in category terms unless someone makes it describe a pain. **The pitch is derived from what hurts,
   every time.**

**Open, and deliberately not settled here:** what the grant presets are and where they are named
(§4.2); whether the serialized reference's primary framing should be *sharing* or *dial-by-identity*,
given §4.1 argues for the second; and whether the library form warrants a document of its own in the
published set, or stays a lens on the specifications that already exist.
