# EXPLORATION — a substrate is graftable when it can closure its inputs, and a content-addressed source cache is a transport rather than an authority

**Kind:** exploration — a design-space study. **Authority:** none; the specifications govern.
**Date:** 2026-11-29.

**The question.** Several mature build and packaging systems can state, by content, the complete set of
inputs a result depends on. Several cannot. **Is "graftable onto this system" a property we decide per
technology, or is there a single admission criterion that decides it — and if there is, what exactly
does a substrate have to be able to do?**

**Why it matters.** A per-technology answer means one integration per technology, each with its own
semantics, and a chain whose meaning changes depending on which foreign system a hop crossed. A general
criterion means **the semantics are fixed by this system and the foreign technology is a parameter.**
That is the difference between a bridge collection and a meta-build layer, and it is decided by whether
the criterion exists, not by how the bridges are written.

**Reading order.** §2 is the criterion. §5 is the finding with the most immediate practical
consequence and is independent of §2–§4. §8 is what remains open.

---

## §1 The shape of the problem

A pipeline that crosses foreign substrates is a sequence of hops. Each hop takes inputs, performs a
request, and produces outputs. Binding the final artifact to the original source means **walking from
the artifact back through every hop to a source identity**, and the walk is only possible if each hop's
inputs are named in a way the next hop can cite.

**Two independent properties decide whether a substrate can participate**, and conflating them is the
error this study is organized to avoid:

| property | the question it answers | what fails without it |
|---|---|---|
| **content-naming** | *can this substrate name bytes by what is in them?* | nothing can be verified on arrival; every fetch is a trust decision |
| **input closure** | *can this substrate state the COMPLETE set of inputs a result depended on, by content?* | the walk reaches a hop and stops; the artifact is unbound |

⇒ **A substrate can have the first and lack the second**, and that combination is the dangerous one: it
looks integrable, every individual record verifies, and the chain still does not exist.

## §2 The admission criterion

> **A foreign substrate is graftable exactly when it can closure its inputs — when, for any result it
> produces, it can state the complete set of inputs that result depended on, each named by content.**

**Everything else about the substrate is a parameter**: how it spells a hash, where it puts its files,
what protocol it serves, who signs what, whether its own output names are content-derived. Those live in
a per-substrate descriptor. **The criterion is what decides membership, and membership is what makes the
semantics stable across technologies.**

**It is a test, not a label**, and it has a procedure: take a result; ask the substrate for its inputs;
check that the answer is **complete** (nothing the result depended on is absent) and **content-named**
(no entry is a version string, a tag, a branch, a URL, or a path). **A substrate that can only answer
with a path or a label fails, however content-addressed its storage is.**

### 2.1 The criterion is a lattice, not a boolean

Applying the test to real systems gives **three rungs**, and the middle one is populated — which is why
a boolean reading of the criterion is wrong:

| rung | what the substrate can state | consequence for a chain |
|---|---|---|
| **full closure** | every input of a result, by content, completely | **a hop; the walk continues through it** |
| **per-entry closure** | a content digest for each *named* input, but the **resolution** from name to entry is not itself closed | **a hop, if and only if each entry is cited by its digest**; the names ride as correspondence and the resolution step is a root |
| **no closure** | inputs by label, path or version only | ⛔ **never a hop. Always a declared external root** |

**Per-entry closure is the common case in language ecosystems.** A lock file typically carries a content
digest per dependency — which satisfies the test *for the entries it covers* — while the act of
resolving a name and a version range to that entry is a network operation that is not itself reproducible
from the file. ⇒ **The honest reading is that such a file is a pin per entry and not a pin as a whole**,
so an entry with a digest is a legitimate input, an entry without one is a root, and the resolution is
never presented as derived.

### 2.2 What the criterion predicts, substrate by substrate

**Written as predictions so they can be checked rather than asserted.** Each row is the criterion applied
from published documentation; **none of these is a measurement of a running integration.**

| substrate | closure rung | the reason, and the catch |
|---|---|---|
| **a package store with a derivation model** | **full** | a request object names every input; **the catch is the output name, not the inputs** — where output paths are derived from the request rather than from the bytes, the *name* does not determine the content and must not be cited as an input |
| **a second store sharing that model and serialization** | **full** | same model, different identity spelling and signing authority ⇒ **the criterion is satisfied by the same transform, which is the whole claim of this study** |
| **a container image format** | **full** | an ordered layer set, each layer digested, with a recursive digest over the ordered stack; **the best-behaved of the four** |
| **a language ecosystem lock file** | **per-entry** | integrity digests per dependency; the resolution is not closed |
| **a distributed build system with declared inputs** | **full** (predicted) | declared inputs by digest is the model's premise; unexamined here |
| **a version-control system** | ⛔ **not a build substrate at all** | it closures a *tree* perfectly and has **no notion of a result's inputs** — so it is a **source** substrate, and its identity is additionally unusable as a chain name where it is a broken hash |

⇒ ⭐ **The last row is the criterion earning its keep.** Treating "foreign systems we bridge to" as one
category puts a version-control system and a package store in one table; **the criterion separates them
on a property that matters** — one answers *what are the inputs of this result*, the other has no results.

## §3 Why this criterion and not a weaker one

**Remove-one.** Drop "complete" and keep "content-named": a substrate may then report a subset of inputs,
every reported input verifies, and the walk silently omits a dependency ⇒ **the artifact is unbound and
nothing in the record says so.** Drop "content-named" and keep "complete": the substrate reports every
input by path or label, the set is complete, and **a later reader cannot confirm that any entry is the
bytes the build actually consumed** — a label is a lookup whose answer may have changed.

⇒ **Both halves are load-bearing, and the failure mode of each is a chain that passes review.**

**What the criterion is deliberately NOT.** It says nothing about determinism, reproducibility,
hermeticity, scheduling, or caching. A substrate that closures its inputs but builds
non-reproducibly **is still graftable**; what it loses is the ability to have its results independently
confirmed, which is a separate property recorded separately. **Conflating "can be grafted" with "builds
reproducibly" would exclude most of the field for the wrong reason.**

## §4 The corollary that keeps the layer general

**If the criterion is what decides membership, the transform must be written against the thing the
criterion is about — the serialization and the input statement — and never against the store that
popularized them.**

⇒ **The falsifiable form:** adding the *second* substrate of a family must cost a **descriptor** — an
identity spelling, a trust configuration, a protocol endpoint — **and no second transform.** If a second
store sharing one serialization requires its own transform, then the first transform was written against
the first store rather than against the serialization, **and this study is wrong at this paragraph.**

**That test is cheap and it has not been run.** It is the single most informative experiment available
here, because it distinguishes a general layer from a collection of integrations **before** either is
built out.

## §5 ⭐ Source: a content-addressed cache is a transport, not an authority

**This finding is independent of §2–§4 and has the shortest path to use.**

A mature package store's cache is widely understood as a *binary* cache. **It is not only that.** Source
trees enter such a store through requests whose output hash is **declared in advance**, which makes the
fetched source an ordinary store object — and therefore substitutable from the same cache as any build
output. **Three published statements, fetched and quoted first-hand:**

- the retention policy is explicit that source is kept on purpose:
  *"we want to preserve **all fixed output derivations** to the best of our knowledge"*, and
  *"old nixpkgs checkouts might rebuild, but the source code needed will still be available from the
  cache"* — the stated mechanism being *"we want to preserve all store paths that **have no
  references** (in the NAR jargon), which is a superset of almost all fixed output derivations"*;
- the durability consequence is stated outright: *"Even if the upstream sources were deleted, due to the
  fixed output derivations being kept in the cache, you should be able to rebuild"*;
- and the trust consequence, which is the architecturally important one:
  ⭐ ***"Since the derivation is fixed-output, the contents can be verified against the hash in nixpkgs
  and there's no need to trust the cache."***

### 5.1 Why that third quote changes a classification

A natural reading of a foreign cache is *an authority whose signature we either trust or do not* — and
for a build output whose store name is derived from its request, that reading is correct, because the
cache's signature is the only evidence on offer.

⛔ **For a declared-digest source fetch it is the wrong reading, and the difference is not a nuance.**
The expected digest is obtained from the expression, independently of the server; the bytes are checked
against it on arrival; **a tampering or substituting cache is detected, not trusted.**

⇒ ⭐ **That is structurally the same thing as this system's own primary fetch**: a bare-hash request
whose answer is verified against the hash that was asked for (`EXTENSION-SUBSTITUTE` §7.1, the
load-bearing baseline, hooked onto a content miss). **The foreign cache, used this way, is one more
source of bytes for a hash we already hold** — exactly what a substituter is, and the reason this system
never had to trust one.

**So the classification is:**

| what is fetched | what the receiver can check | the cache is |
|---|---|---|
| a **build output** named by its request | only the cache's signature | ⚠ **an authority** — accepted on a signature, and recorded as such |
| a **source** with a **declared digest** | **the bytes, against a digest obtained elsewhere** | ⭐ **a transport** — trust in the server is not required |

⇒ **A design that records both of these the same way is throwing away the stronger guarantee on the
half that has it**, and the half that has it is **source** — which is the half a development environment
actually needs.

### 5.2 What this makes available

**A source tree, by content, from infrastructure that deliberately retains it, verifiable without
trusting the server.** For a reader that wants to open real source — an editor, a code browser, a
review tool — that is a complete source door with three properties worth naming together:

1. **no forge is involved** — no account, no API, no repository protocol, no history;
2. **durability the upstream does not provide** — the retention policy above is a stronger availability
   claim than the original host makes, and it is the stated reason the policy exists;
3. **verification independent of the server** — §5.1.

⚠ **Three limits, so the capability is not overstated.** The digest must come from somewhere other than
the cache, or the property in §5.1 is lost and it is an authority again. The granularity is **whole store
objects**, not files — a reader wanting one file obtains the object and reads inside it. And **nothing
here is history**: this is a tree at a point, not a revision graph, so it composes with a
version-control bridge rather than replacing one.

## §6 The reverse direction — reintroducing a closure into a foreign store

**The symmetric question: having built a closure here, can it be handed back to the foreign system?**

**The obstacle is specific and it is not the serialization.** Where a foreign store derives an output's
name from the *request* that produced it, our artifact has no natural name there: we did not perform that
request, and the bytes do not determine the name.

⇒ ⭐ **But the declared-digest form is exactly the escape, and it is the same mechanism as §5 run
backwards.** An object presented **with its digest declared** is a first-class citizen of such a store —
that is what the declared-digest form *is*. So the reverse direction is: **raise each artifact as a
declared-digest store object, carrying its serialization and its reference set, signed by us.**

**Two consequences worth stating:**

- **It needs no experimental foreign feature.** Declared-digest objects are long-standing and stable in
  the stores examined. A content-addressed output mode, where available, would make the fit tidier; **the
  reverse direction does not wait for it.**
- ⚠ **What crosses is the closure, not the derivation.** The foreign system receives bytes it can verify
  and references it can walk; **it does not receive the ability to re-derive them**, because our request
  form is not expressed in its language. ⇒ **the claim to make is "here is a closure you can check",
  never "here is a build you can reproduce."**

### 6.1 The fixed point, and what is known about it

For a round trip to be meaningful, lowering a foreign object and raising it again must return the same
bytes. **The serialization half of this is in good shape and for a stated reason:** a node in the
serialization examined is exactly a regular file with an executable flag, a symlink, or a directory of
named entries — **no timestamps, no ownership, no permission bits beyond the executable flag** — so the
round trip through this system's entity model is exact, with **one field needing a home: the executable
flag**, since a path-to-hash tree carries no mode.

⛔ **The closure half is weaker and the asymmetry is worth naming.** On the way **in**, a foreign
object's reference set was discovered by the foreign system scanning bytes for its inputs' names — it is
**a measurement we cannot repeat**, since what the embedded strings spell are names we may not cite. On
the way **out**, we state references ourselves, from declared inputs. ⇒ **the reference set is derived in
one direction and accepted in the other**, and a round trip that reports both as equivalent is
overstating the inbound half.

## §7 What this would mean, assembled

**If the criterion holds, the layer is thin and most of it already exists:**

- **one membership test** (§2), applied per substrate, with its rung recorded;
- **one transform per serialization family** (§4) — not per technology;
- **a descriptor per substrate** — identity spelling, trust configuration, endpoints;
- **a correspondence record** per foreign identity, carrying the foreign spelling verbatim, since a
  translated foreign name cannot be checked against the foreign system;
- **a per-hop attestation** over each hop's output, so the walk has something to walk;
- **two fetch classifications** (§5.1), because transport and authority are different guarantees.

⇒ **No new transport, no new store, no new naming scheme.** The content store, the path-to-hash tree, the
bare-hash fetch and the signed-claim primitive are the whole substrate this rests on.

## §8 What is open — the questions this study does not settle

1. ⛔ **The canonical serialization, which is the standing blocker.** For a foreign consumer to pin our
   subgraph, our serialization of it must be byte-identical across implementations and across time. The
   constraint is already written and gated for one case — a closure-complete single-file form of a
   subtree root, canonical-encoding-only, with one pinned chunker parameterization and a
   two-publisher identical-root check (`APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0–§6.1). **Generalizing
   it from that root to any subgraph root is the open item, and §5 and §6 both wait on it.**
   ⚠ **And the answer is probably "one per target, not one universal":** a universal internal
   serialization is hashed by nobody on the far side of a bridge, because each foreign system pins what
   *it* can hash — while on this side a path-to-hash tree already content-names a tree **without
   serializing it at all.**
2. **The second-substrate cost** (§4). Unmeasured, cheap, and the test that decides whether this is a
   general layer.
3. **Whether a transform is expressible as a computation in this system**, which would make transforms
   themselves content-addressed and agreeable by re-derivation rather than by trusting an
   implementation. Untried.
4. **Where the executable flag lives** (§6.1). Two independent substrates want one field at different
   granularities; it belongs to the tree or repository layer, not to any single bridge.
5. **The request form.** A chain of per-hop attestations is *walkable* and *attested*; it is not
   *re-derivable end to end* until every hop's request is expressed, which is not specified.
   **Those are different claims and nothing here should blur them.**
6. **Whether the per-entry rung needs its own record** (§2.1), or whether citing each entry by digest and
   treating the resolution as a root is sufficient. The latter is assumed here and is untested.

## §9 What this does not establish

- **Nothing here is built, and no integration has been exercised.** The criterion is a proposal about how
  to decide membership; the lattice in §2.2 is the criterion applied to published documentation.
- **The substrate-by-substrate predictions are predictions.** The rows marked *predicted* were not
  checked against the systems' behavior at all.
- **§5's three quotations are from published statements of policy and practice, fetched first-hand.**
  They establish what the maintainers say they intend to do; **they are not a measurement of what the
  cache contains**, and no availability number is claimed.
- **The second-substrate claim (§4) is explicitly unmeasured**, including whether the two stores'
  serializations are byte-identical — the shared lineage is documented and the inference is strong, and
  the byte-level claim **was not found stated anywhere and is not asserted.**
- **No conformance claim.** A normative statement about what bytes a route returns or what a name
  resolves to is not validated by prose review; each rule implied here would need a cross-implementation
  check before it could be relied on.
