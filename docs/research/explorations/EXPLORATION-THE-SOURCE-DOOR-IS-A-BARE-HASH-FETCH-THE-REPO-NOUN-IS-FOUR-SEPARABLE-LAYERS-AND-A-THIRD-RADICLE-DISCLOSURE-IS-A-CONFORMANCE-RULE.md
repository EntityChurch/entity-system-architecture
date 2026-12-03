# EXPLORATION — the source door is a bare-hash fetch, the repo noun is four separable layers, and a third Radicle disclosure is a conformance rule, not a design change

**Status:** EXPLORATION (2026-11-28). Written to be attacked. **Nothing here is ruled**, and no type is
proposed. Two small corrections to drafts in flight are ruled elsewhere; this document is the research
that frames them.

> ⛔⭐⭐ **§3A was added the same day, after a second pass asked the better question — *do the site, feed
> and app exchange patterns already give us a repository?* — and the answer is YES, far more than this
> document first said. §3A CORRECTS TWO OF §0'S FINDINGS AND IS THE MAIN RESULT. Read §3A before §3 and
> §4.1.** The corrections, stated here so the summary is not read alone:
> **① §0.3 and §4.1 claim the snapshot serialization is an undeclared hole. It is not** — the site
> convention's `.entsite` is locked, closure-complete, canonical-encoding-only and **chunking-pinned
> with a two-publisher reproducible-publish conformance test** (§3A.2).
> **② §0.6 and §3's table report layer F *"unowned in every system examined."* True of the three outside
> systems, FALSE of this corpus** — `SYSTEM-DATA-EXCHANGE` v0.3 specifies the entry-layer closure and
> the republication rules that are exactly that layer's mechanism (§3A.4).
> **③ §3 reports the repo noun absent as though unstarted. The app convention is a deployed
> single-publisher, linear-history repository convention under another name**, and what a code
> repository adds to it is **three small deltas** (§3A.5, §3A.6).

**Kind**: exploration · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever writes the repository convention, the recipe type, or the build-provenance
attestation; and the seats building against Nix today.

**Why now.** An app seat has spent four weeks building Nix derivations inside a browser tab and has now
asked for the one thing it cannot build itself: **a way to be handed a source tree it can name.** Its
own note puts the request precisely — *"when architecture's repo noun and the entity-repos kind exist,
the host fetches a tree by its name into the same place, exactly as a NAR arrives by its narinfo. The
recipe does not change."* That sentence contains a hypothesis about what is missing, and **the
hypothesis is wrong in a way that is good news**: what they need is not the repo noun. It is one route
that has been Active in this corpus since v1.0 of a landed extension, and has never had a consumer.

Separately, the forge landscape moved twice since this corpus last read it (2026-09-22), and one of the
two movements lands directly on a rule we already carry.

**Marks.** **[V]** read at primary source this session · **[M]** measured this session · **[R]** reported
by another seat in its own document, re-read there but not independently reproduced here · **[I]**
inference.

**Regions searched, so the negatives below are reviewable.** ⓵ **This corpus** — `specs/`, `guides/`,
`docs/proposals/`, `docs/research/`, and the design register. ⓶ **The pre-split archive** — 1,068
documents, reached and searched full-text, not only by title index. ⓷ **The paper corpus** — 909
markdown files, searched full-text. ⓸ **Sibling seats' `docs/` and the meta repos' design tree** —
the build-contract design, the clone-resolution sketch and the backlog's repository section, plus the
app seat's own build research. Per-term counts are in §5.4 and §7.

---

## §0 The result

**Seven findings. The first unblocks a seat today; the seventh is the main result and was found on a
second pass.**

> ⚠ **The filename understates the document and is deliberately NOT changed.** Three packets committed
> earlier the same day cite this document by its full stem, and a rename would make every one of those
> citations resolve to nothing, which is the whole point of citing by a stem that keeps resolving.
> **The title is the first pass; §3A is the result.**

1. **The source door is `EXTENSION-SUBSTITUTE` §7.1, which is Active and has no consumer.** Mechanism A
   is a **bare-hash fetch over HTTP — the load-bearing baseline, explicitly specified to work with no
   manifest.** *"Fetch these bytes, I already know their name"* is the whole of what the app seat asked
   for, and it needs **no new type, no new operation and no new convention.** §2.
2. **The repository work is four layers, and they are separable — which is the design, not a caveat.**
   Source door → snapshot → history → forge. The seat that asked is blocked at the *bottom* layer; the
   repo noun, the revision DAG and the clone verb all sit above it and **none of them is on that seat's
   path.** Ordering the layers from the bottom is what makes the first one deliverable now. §3.
   ⛔ **Amended by §3A: the layers are right and their STATES as given below are wrong — three of the
   four have a landed or deployed instance.**
3. **A source snapshot must be named by its tree hash, not by the hash of a tar of it** — and this is a
   correction to the shape now built, not a preference. A tar's hash names the *serialization*: change
   one file and the name moves, every byte re-ships, and nothing dedups. That contradicts two of this
   corpus's five load-bearing invariants (`tree = path → hash`; content-store dedup). **The tar is a
   lowering of a snapshot, never its name.** §4.1. ⛔ **The naming conclusion stands; the claim that the
   serialization is UNDECLARED is withdrawn in §3A.2 — the site convention locked it, with a
   two-publisher conformance test.**
4. **The recipe entity — named as the missing piece by this corpus's own 2026-10-20 spike — has been
   built, at prototype scale, by the app seat.** A request hash plus a key computed *before* the run
   from named parts (recipe · inputs · closure · engine · system) answers *"has this been built"*
   without building it. That is one instance and therefore a **candidate**, not a ratified shape — but
   it is the strongest input the build track has, and it carries one improvement on the prior art worth
   specifying: **naming the key's parts says which part moved when two builds differ**, which Nix
   recovers only after the fact with a separate tool. §4.2.
5. **Radicle disclosed a third and fourth vulnerability on 2026-09-23, after this corpus's study of its
   first two, and these are not in the design — they are in whether the design was exercised.** The
   node completed a Noise handshake and then **discarded the resulting cipher states**, so every byte
   after the handshake travelled in cleartext, in **every version ever released.** No design review
   catches that and none did. **This is our own CDN-corridor meta-rule, in the largest instance the
   field has produced**, and it sharpens it into a check-set requirement: *a check that a channel
   binding is in force reads the bytes on the wire; it never reads the handshake's result.* §5.1.
6. **Tangled — a federated forge that shipped on 2026-10-30 — is absent from all four regions, and its
   central mechanism is a confirmation of this design with one sharp edge.** It writes an author's
   attestation into the author's own account for every record a repository server holds, *to stop the
   server forging records.* We do not need that mechanism, because our authority is a key and our paths
   are peer-qualified. **But the attestation also pays for a per-record author signature that this
   corpus's own verification-ladder study recorded as unpaid** — so a third independent system has now
   reached that gap, and one of them has shipped a payment. §5.2.
7. ⭐⭐ **THE MAIN RESULT, and it is §3A.** Read as data-exchange patterns rather than as documents about
   their own subjects, **`SYSTEM-DATA-EXCHANGE`, the site convention, the feed convention and the app
   convention already supply a repository**: the signed head, the closure-complete single-file
   serialization with its reproducibility check, the three set shapes a repository needs, the
   third-party-write mechanism, and — in the app convention, deployed over 48 apps — succession,
   divergence detection, a remote, a fork, and a per-input build-provenance claim. **And
   `EXTENSION-REVISION` §2.1 says commit metadata is *"managed by application convention"* — a hole it
   has carried since it landed, which no convention ever occupied. THAT is the repository convention.**
   The deltas from what already runs are three: **succession cardinality one → N, a signed pin over a
   DAG head, and layer F's vocabulary.** §3A.

**What this document does NOT do.** It proposes no type, rules nothing normative, and does not schedule
anything. Three of the six findings are candidates on one instance each.

---

## §1 What was asked, and what the asker actually needs

### 1.1 The request, in the asker's words

The app seat's recipe work added, this week, an input form: a source tree handed to a build as
`{ name, path, tree: true, sha256, commit? }` — a tar, unpacked into place before the command runs,
**named by its sha256**, with a commit id **checked against the archive's own header rather than
carried as the name.** Once taken, the tree is kept by that sha256 beside the build cache, and any later
recipe naming the same tree finds it and never asks again. **[R]**

Their note is explicit that the slot is deliberately left open for us: *"that slot is where hosting plugs
in … the host fetches a tree by its name into the same place, exactly as a NAR arrives by its narinfo.
The recipe does not change."* **[R]**

And the framing recorded in the same note scopes it further: entity repositories eventually, but **at
minimum a point-in-time snapshot, uploaded, with a holder keeping the bundle.** **[R]**

### 1.2 Reading the three sentences together

**That minimum is the specification of the ask, and it is much smaller than "entity repositories."** A
point-in-time snapshot, uploaded, kept by a holder names: one immutable tree, one upload, one holder.
**It names no history, no branches, no merge, no clone, no issues and no review.**

The asker's sentence names the repo noun because that is the word in reach — but what the sentence
*requires* is only that a tree arrive **by its name**, through the same door a cache entry arrives
through. **A name and a route.** Which is why the answer is §2 and not the repository convention.

### 1.3 The ladder walk, as the tier requires

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0 requires that every application step be traced to the part
the substrate already specifies, or named as a hole. Walked, for the source door:

| step of the feature | §0 rung | rests on |
|---|---|---|
| name a set of bytes | **1 — an extension operation** | `EXTENSION-CONTENT`: a content blob is named by its hash |
| name a tree of named bytes | **1** | `EXTENSION-TREE`: a snapshot is `path → hash`, named by its root |
| fetch bytes whose name I hold, from a holder, over HTTP | **1** | `EXTENSION-SUBSTITUTE` §7.1, Mechanism A — bare-hash fetch |
| decide *which* holder, in what order, and refuse an unsigned one | **1** | `EXTENSION-SUBSTITUTE` §2.1, §4 — ordered sources, signature-MUST on the entry, no transitive trust |
| keep what arrived, keyed by that name | **6 — one host's own surface** | the asker's build cache already does this |
| **serialize a snapshot to one file, reproducibly** | **7 — A HOLE** | §4.1 |
| say *this prefix is a repository*, with a name and a default branch | **7 — A HOLE** | §3, layer H — **and not on this path** |

**Six of seven rungs are rung 1.** One hole is on the path (§4.1) and one is not (the repo noun). That
ratio is the finding: the tier's reduction discipline says design only what is left, and what is left
here is one sentence about bytes.

---

## §2 The source door is already specified, and it has never had a consumer

`EXTENSION-SUBSTITUTE` is **v1.4, Active.** Its §7 ships the `http` convention, and §7.1 is **Mechanism A
— bare-hash fetch**, described in the document's own words as *"the load-bearing baseline; no
manifest."* §5 hooks it onto `EXTENSION-CONTENT`'s local-miss path: ask for a hash you do not hold, and
the chain is consulted. §4 is the trust contract — a source entry MUST be signed, there is no transitive
trust and no wildcards. §2.1 orders the sources. **[V]**

**That is a narinfo-shaped door, and it predates the request by sixteen months.**

| what a Nix consumer does | what SUBSTITUTE already specifies |
|---|---|
| asks a binary cache for a store path it lacks | CONTENT local miss → SUBSTITUTE chain consultation (§5) |
| tries substituters in configured order | ordered `system/substitute/source` entries (§2.1) |
| verifies the narinfo signature before trusting bytes | signature-MUST on the entry, no transitive trust (§4) |
| falls back to building when no cache has it | chain exhaustion, with its own status and error codes (§3.2) |

**And the gap is named in the document.** §6 and the header both record `nix-cache` and `peer-to-peer`
as **named, unbuilt** convention types, each to ship in its own extension. So the bridge to Nix's own
store is not an unconsidered direction — it is a reserved slot with nothing in it. **[V]**

> **The finding, stated flatly: the app seat is not waiting on a design. It is waiting on the first
> consumer of a landed extension.** What they would build against is `http`/Mechanism A, which needs
> nothing from us; what would make the Nix side symmetric is the `nix-cache` type, which is a named
> future with no occupant.

**Why this was not obvious, and the lesson is ours.** The asker searched for *"the repo noun"* and
*"entity repos"* — the artifact they expected. The answer lives in a section of a document titled for
something else, under a mechanism name (*bare-hash fetch*) that shares no token with *source*, *tree*,
*repo* or *git*. **This is the search-by-subject-not-by-filename failure, arriving from the outside**,
and it cost four weeks of a seat building around a door that was open. The remedy is not a rule; it is
that the register should answer *"how do I obtain bytes whose name I hold"* in the family a reader will
actually search.

---

## §3 The repository work is four layers, and they are separable

Everything the corpus, the archive and the meta tree hold about repositories sorts into four layers.
**They are listed bottom-up, because that is the order in which each becomes useful on its own.**

| | layer | the question it answers | what it rests on | state |
|---|---|---|---|---|
| **S** | **source door** | *give me these bytes — I hold their name* | CONTENT blob · SUBSTITUTE §7.1 | **Active, no consumer.** Zero new spec |
| **R** | **snapshot** | *what is in this name, as a tree* | TREE snapshot | ⛔ **CORRECTED in §3A.2: landed AND serialized AND chunking-pinned AND cross-impl-gated** — the site convention's `.entsite`. Only its *generalization* is owed |
| **H** | **history** | *what came before, who says so, and what is this prefix* | REVISION DAG + **the repo noun** | ⛔ **CORRECTED in §3A.5–§3A.6: REVISION landed and converged; its refs ship; and the app convention is a DEPLOYED single-publisher linear-history instance.** The noun is the named occupant of REVISION's own deferred-metadata hole |
| **F** | **forge** | *issues, patches, review, who may write* | the collaborative-object layer + L5 authorization | ⛔ **CORRECTED in §3A.4: unowned in the three OUTSIDE systems; the MECHANISM is `SYSTEM-DATA-EXCHANGE` v0.3's entry-layer closure + the feed convention's mirror.** What is absent is the **vocabulary** |

**Three properties of this stack are the design.**

1. **Each layer is useful without the one above.** S alone serves a pinned source tree to a build. S+R
   alone is the stated minimum — a snapshot, uploaded, kept by a holder — complete, with no history and
   no forge. S+R+H is a thing you can clone and commit to. F is what a person calls a forge, and it
   is last.
2. **The asker is blocked at S, and S is the layer with nothing left to design.** The repo noun is at H.
   Routing the ask to H is what made it look like a research project.
3. **F is unowned in every system studied, including the two that ship.** §5.3. That is an argument for
   this ordering rather than a gap in it.

### 3.1 What H actually needs, and it is small

This corpus's 2026-10-20 spike already proposed the shape: a repository is **a REVISION-versioned prefix
plus a small record** — a name, an optional description, a default branch, optional readme and licence
paths, and a source — plus **a publisher's repository list, followed the way a person follows a
publisher's apps.** Cloning is a fetch of the prefix and its history; forking is a new prefix whose
first revision names the original. *Neither needs anything new.* **[V, in-corpus]**

The spike also carries the warning that applies, and it is the one §5.1 and §5.2 both circle: a signed
assertion over a mutable coordinate must bind **the coordinate, the target and a predecessor**, or it can
be grafted or replayed.

And `EXTENSION-REVISION` §10.1 already holds the git mapping, mechanically: entry ↔ commit, snapshot ↔
flattened tree, content blob ↔ blob, parents ↔ parents, head ↔ ref. §10.2 is explicit that the bridge
itself is **planned, not authored**, and that **the first bridge specification authored settles the
prefix** — the corpus currently spells it two ways. **[V]**

> **So H is one record, one list, and a prefix decision that is already flagged as owed.** It is not a
> research track. It has been un-started for a different reason: the backlog's own note that the blocker
> was *a missing consumer, not a missing primitive.* **The consumer has now arrived, and it arrived
> asking for S.**

### 3.2 A region-scoping correction this document owes

This corpus's 2026-09-22 federated-repositories study opened with a measurement: *"Radicle: 0. ForgeFed:
0."* **That was true of this corpus and is not true of the archive.** Searched and opened this session:
the pre-split archive holds Radicle in **seven** documents, including a v5.0-era comparative analysis
that maps Radicle onto the entity system row by row — *Repository (RID) → an entity at a `…/repos/{rid}`
path; Signed Ref → an entity carrying a ref signature* — and concludes that Radicle fixes its domain
choices at the protocol level where this system defers them to handlers. **[M, counts; V, the document]**

**Nothing in the 09-22 study is wrong**, and its two CVE findings stand. But the opening measurement was
scoped to one region and read as a statement about our knowledge. **The archive had a repository-path
sketch the whole time**, which is the same failure mode §2 describes, pointed inward.

---

## §3A ⭐⭐ The patterns we already run — and a repository is mostly already specified

**This section replaces the framing above's weakest move.** §3 lists the repository layers and reports
the repo noun *absent*, as though it were unstarted design. **It is not.** Read the conventions this
system already runs **as data-exchange patterns**, and three of the four layers turn out to have a
landed or deployed instance, and the fourth has its mechanism. **What is left is a cardinality change
and a vocabulary.**

**The four documents, read for what they exchange rather than for what they are about:**

| document | state | what it exchanges |
|---|---|---|
| **`SYSTEM-DATA-EXCHANGE`** v0.3 | DRAFT; the closure chapter and the growth rule, and nothing else | **closure** — what a peer obtains it may republish, and the output is the same kind of object as the input |
| **`APP-CONVENTION-SEMANTIC-CONTENT-SITE`** | landed; §2, §6.0, §6.1 LOCKED | **a signed pointer at a tree root**, and **one closure-complete file for it** |
| **`APP-CONVENTION-FEED`** | landed | **three set shapes** — the unbounded index, the bounded collection, the gathered mirror |
| **`APP-CONVENTION-APPLICATION`** | DRAFT 7, deployed across a 48-app corpus | **a release, its succession, a publisher's pointer list, and how its inputs were made** |

### 3A.1 SITE already ships the head, and says so in those words

`APP-CONVENTION-SEMANTIC-CONTENT-SITE` §2 is a publisher's signed pointer at a subtree root. **The
specification describes its own shape as *"the 'commit-wraps-tree' shape without a revision DAG."***

```cddl
site-root-pin = { root: content-hash, seq: uint, site_id: tstr, ? passthrough_of: peer-id }
```

- **signed by the publisher's identity-entity**, not a raw key;
- **signing target is the canonical encoding of the pin entity's `(type, data)`** — the same canonical
  bytes the content hash is over. *One signing surface*, explicitly rather than an ad-hoc concatenation;
- `seq` monotonic, **verifiers take the highest valid `seq`**, gaps tolerated — *"simple-publisher tier,
  no revision DAG required"*;
- `passthrough_of` **rides inside the signature so it cannot be stripped**, naming the origin peer when
  a front end republishes a site it did not author.

> **That is a ref.** A signed, monotonic, publisher-owned pointer from a name to a tree root — which is
> what a branch head is. **SITE is the degenerate case of a repository: one branch, no history.**

### 3A.2 And SITE already answers §4.1's hole — ⛔ **this document's §4.1 is WRONG and is corrected here**

§4.1 above says *"what bytes IS a snapshot, for a consumer that wants one file"* is undeclared, so two
holders could answer honestly with different bytes. **That is false of this corpus, and the thing I said
was needed is already LOCKED with a conformance vector attached.**

`APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0 — **`.entsite`**:

- **not a new envelope format** — a naming and packaging convention over the core's existing
  materialized envelope, with three constraints;
- `root` **is a tree-snapshot root**, and **MUST equal the signed pin's root** when a pin travels,
  binding the signed identity to the bundled bytes;
- `included` is **closure-complete** — every page, every transcluded embed, **every asset blob and its
  chunk closure**, every bundled compute entity reachable from the root;
- ⭐ **canonical encoding only, *"so the same site produces a byte-identical `.entsite` across
  impls"*.**

And §6.1 closes the gap that would otherwise defeat it: *"same image → same site root silently breaks
if publishers chunk differently."* So **publishers MUST use one canonical chunker parameterization**,
and — ⭐ — **a reproducible-publish conformance test ingests one fixture under two publishers and asserts
an identical root.**

> **That is exactly the check §4.1 demands and claims does not exist.** The correction, stated plainly:
> **the snapshot lowering is specified, locked, chunking-pinned, and cross-impl-gated — for sites.**
> `.entsite` is site-specific only by its three constraints, and **the first of them is the only one
> that would change**: *root is a site subtree root* becomes *root is a revision root*. **The remaining
> work is a generalization, not an invention**, and it is far smaller than §4.1 priced it.

⛔ **And the register row `SC-8` as first written is wrong in the same way.** Amended, with the cause
recorded: **the search was for a gap and it found one, because it was keyed to the vocabulary of the
seat that reported it** — *tar*, *source tree*, *snapshot* — and not to **the family a reader would
search**, which is *how a publisher serializes a closure-complete subtree reproducibly*. **That is this
document's own §2 lesson, committed by this document, two sections later.**

### 3A.3 FEED ships the three set shapes, and a repository needs all three

`APP-CONVENTION-FEED` separates three kinds of set, on explicit tests, and **a repository has one of
each**:

| FEED shape | its test | the repository object |
|---|---|---|
| **index** (§4) — bounded head + key-addressed pages, a reader holds a **cursor** | grows forever; *"show me all of it"* is not a sane operation | **the commit log · the publisher's repository list · the issue stream** |
| **collection** (§5) — bounded, complete, **order is authored and is content** | *"this IS the album"*; a collection re-sorted is a different collection | ⭐ **a patch series** — ordered, authored, bounded, complete; **and a release's file set** |
| **mirror** (§6) — a gathered view over a **coordinate**, in the gatherer's namespace | membership grows **with participation** | ⭐ **"every patch filed against this repository, by anyone"** |

**Two of FEED's rules are the ones a forge gets wrong, and both are stated as costs rather than tastes.**

- ⭐ **Index pages are addressed by key, never chained by hash** (§4.3 rule 1) — *"a hash back-chain makes
  page N's identity depend on page N−1, so editing one old page forces rewriting every page after it —
  the archive gets republished to remove one entry."* With key addressing, rewriting one page is
  `O(tree depth)`, **the same cost as posting.** **Pages are never renumbered, merged or compacted,
  because renumbering invalidates every reader's cursor.**
- ⭐ **The index MUST NOT be the authority** (§4.3 rule 6, a floor obligation) — *"were the index
  authoritative, it would be a place for a publisher to lie by omission about their own posts, and a
  reader would have no way to tell an omission from an absence."* **An entry absent from the index is
  still a valid entry.**

**And the reason the index exists at all is general and reaches a repository unchanged:** *"verifying a
known region of a published tree costs the tree's depth. But discovering what is new under a prefix
costs the whole tree, because the trie is keyed by hash bits rather than by path locality."* ⇒ ***"what
commits are new", "what repositories does this publisher have", "what patches were filed" are all
"what is new under a prefix", and all pay that cost without an index.*** The index is *"a prerequisite
of the reader loop rather than a later optimization"* — and that sentence is about social posts only by
accident.

### 3A.4 ⛔ `SYSTEM-DATA-EXCHANGE` owns layer F's mechanism — **§0 finding 6 and §3's table are WRONG**

Above, layer F is reported **"unowned — in every system examined."** **That is true of the three
outside systems and false of this corpus**, and the correction is the most load-bearing thing in this
document.

`SYSTEM-DATA-EXCHANGE` §1.1:

> **What a peer obtains through a data-exchange mechanism, it MAY publish. A published result is the
> same kind of object as the sources it was built from — signed entries in the publishing peer's own
> namespace — and MUST be verified, attributed and rendered by the identical code path.** The fixed
> point is **`gathered → gathered`.**

**And §1.2's layer split is what makes it a forge:**

| layer | closed? | the repository reading |
|---|---|---|
| **entry** — decode, obtain the author's detached signature, verify, attribute, render | **YES**, one code path, and *"an implementation MUST NOT have a second, weaker path for republished entries"* | **a commit, a patch, an issue, a comment** — one verify-and-attribute path whoever handed it over |
| **set** — how a reader finds the entries | **NO** — an author's own set and a gatherer's set *"are different shapes, and they are allowed to be"* | **a branch head is the author's and only the author may publish it; a gathered patch queue is the gatherer's** |

**With the prohibition that closes the forgery:** *"an implementation MUST NOT publish, under its own
namespace, an author's own set-layer object over content that author did not place there."* The spec
says why, and the sentence is the best in the document: *"a reader following the unqualified sentence
builds a forgery and every byte of it verifies."*

**Then §2.2 supplies the instrument** — authorship evidence that **survives detachment from the
author's signed root**: a detached per-entity signature at the invariant pointer
`/{signer_peer_id}/system/signature/{target_hash_hex}`, which travels with the entity because *"a
canonical peer id is a commitment to its public key, so such a signature verifies with no key
distribution and no second fetch."* **And §2.3's four rules:** republish the original bytes; carry the
author's signature and **never supply one**; attribute by the entry's own author field, or render
**unattributed**; and **MUST NOT claim completeness — *"a republished set can OMIT but never
SUBSTITUTE."***

> ⇒ ⭐⭐ **This is the layer the three outside systems stop at, and it is written down here, at a tier
> above any one convention.** Their forge's visibility problem documented as open; the seven-year
> federation effort that has not shipped cross-instance issues; the forge that made its server the
> holder and then needed an author attestation to stop the server forging — **all three are the
> *"anyone can collect, and a collection is itself collectable"* problem, and §1.3 states its answer as
> a structural property: *"a mechanism closed under its own output has no privileged tier to centralize
> into."***
>
> **So what layer F is missing is NOT the exchange pattern. It is the vocabulary** — what a patch is,
> what an issue is, what a review is. **That is a much smaller and much more ordinary thing to be
> missing**, and it is the thing the federation effort's vocabulary is the best available map of.

### 3A.5 ⭐⭐ And the apps corpus is a deployed repository convention, under another name

**This is the strongest evidence, and it is the thing asked for: the apps themselves.**
`APP-CONVENTION-APPLICATION` is deployed over a 48-app corpus. Read it as a repository:

| a forge's noun | the app convention's, shipped |
|---|---|
| a repository | an app — identity `{publisher, id}` |
| a tag / a release | `app/application/release`; **the release hash is the identity**, `version` is *"a label for people"* |
| the commit chain | ⭐ **`replaces: content-hash`** — *"the release this one succeeds"* |
| fast-forward vs. divergence | ⭐⭐ **"a catalog entry whose release does not descend from the taken one is *different, not newer*"** — and a host must show it as such, *"because a stale or withheld catalog must not be able to offer a silent rollback"* |
| `refs/heads` | **the catalog** — *"the publisher's one mutable pointer, and everything below it is named by hash"*, authoritative per entry, one `id` never listed twice |
| liveness / `git fetch` | *"a reader's refresh of the catalog is the liveness mechanism for every app the publisher lists"* |
| a remote | ⭐ **a source** — *"a publisher's catalog path that a person watches, the same reader-driven relation as following. The publisher never learns who watches"* |
| clone / checkout | **adoption** + **holding** the release's closure at the publisher's own paths |
| a fork | ⭐ *"a fork of a held closure binds new references to the same blobs (content-store dedup) and signs a new release over them"* |
| vendored inputs | `datasets`, and **`source_dataset` — *"which of `datasets` is this release's own source"*** |
| build provenance | ⭐ **`derivation = { ? recipe, inputs: [* derivation-input] }`**, each input carrying **`reproducible: bool`** — *"false: a snapshot, a key, or a source that will not answer again"* — and `digest`, *"the upstream artifact's own digest, opaque here; never a content-hash"* |
| *is this collection bounded?* | §2.7 answers `SYSTEM-DATA-EXCHANGE` §2.5 explicitly: **both are author-bounded**, neither grows with participation |

**Three of these deserve to be read twice.**

**① *"Different, not newer"* is divergence detection, and it is deployed.** A release that does not
descend from the one you hold is not an update. That is `git merge --ff-only` refusing, expressed as a
rule about what a host may show a person — and it exists because a withheld catalog must not be able to
roll someone back silently.

**② `source_dataset` is the source door, as a field, already.** A release can name which of its own
datasets *is its source*. **The thing §1 of this document treats as an absent mechanism has a deployed
spelling in the app tier**, and the general form is `PROPOSAL-EXTENSION-PACKAGE` §3's `source_ref`.

**③ `derivation`'s per-input `reproducible: bool` is more honest than the supply-chain frameworks.** It
does not claim a build is reproducible; it marks, per input, which ones will answer again and which are
a snapshot or a key that will not. **That is the distinction `SC-9`'s whole argument turns on, already
written, at the app tier, by the seat that had to ship it.**

### 3A.6 The derivation — what a repository convention actually is

**Put the four together and the repository convention is not a new design. It is the named occupant of
a hole `EXTENSION-REVISION` has carried since it landed.**

`EXTENSION-REVISION` §2.1's version entry is **two fields**:

```
system/revision/entry := { root: <hash>, parents: [* <hash>] }    ; 0 = initial, 1 = linear, 2+ = merge
```

— **content-addressed, parents sorted by hash so two peers performing the same merge produce the
identical entry hash, location-independent, and carrying no author, no timestamp, no message and no
signature.** And the specification says where those went:

> **"Metadata is tree content.** Commit metadata (author, timestamp, message) is stored as entities at
> paths in the tree, **managed by application convention.**"

⭐⭐ **No application convention was ever written. That is the entire gap, and it has a name.** It also
already ships the refs: `system/revision/{H}/head`, `{H}/active-branch`, `{H}/branches/{name}`,
`{H}/tags/{name}`.

**So:**

```
  APP-CONVENTION-REPOS  =  REVISION's DAG and refs            (landed, three-way converged)
                        +  a SITE-shaped SIGNED PIN over a head   (§3A.1 — REVISION entries are unsigned)
                        +  the metadata REVISION defers to "application convention"  (§3A.5 shows its shape)
                        +  FEED's three set shapes for logs, series and queues        (§3A.3)
                        +  SYSTEM-DATA-EXCHANGE's closure for third-party writes      (§3A.4)
```

**And the deltas from what is already running are three, all small:**

| # | delta | from | to |
|---|---|---|---|
| **1** | **cardinality of succession** | the app tier's `replaces: content-hash` — **one** parent, which buys *"different, not newer"* and no merge | REVISION's `parents: [*]` — **0, 1 or N**, which buys merge, and REVISION's deterministic three-way merge is landed and converged |
| **2** | **a signed pointer over a DAG head** | SITE signs a pin over a **snapshot root** with a `seq`; REVISION's head is **unsigned** | sign a pin whose `root` is a **revision** root. ⭐ **And the repository case is strictly better off than SITE's:** a signed assertion over a mutable coordinate must bind **its coordinate, its target and its predecessor** — the coordinate so it cannot be grafted into a context where it is false, the predecessor so an older valid assertion cannot be replayed — and the outside forge's 2026-03 replay disclosure is the measured case that a monotonic counter is not the same thing. **A revision carries its predecessor in `parents` by construction** — so the repo head gets for free the field SITE has to approximate with a monotonic counter |
| **3** | **third-party writes** | the app tier has none — one publisher per app, by design | **FEED's mirror over a coordinate** + `SYSTEM-DATA-EXCHANGE`'s entry-layer closure. **Mechanism present; vocabulary absent** |

**The ladder walk, as the tier requires, for the repository convention rather than for the source door:**

| step | §0 rung | rests on |
|---|---|---|
| a tree of files at a version | **1** | REVISION `entry.root` → a TREE snapshot |
| what came before; a merge | **1** | REVISION `parents`; the landed three-way merge |
| branches, tags, the current head | **1** | REVISION `{H}/branches/{name}`, `{H}/tags/{name}`, `{H}/head` |
| a publisher's signed claim about which version is current | **2 — a composition already described** | SITE §2's pin, with `root` naming a revision |
| one file carrying a version and its whole closure | **2** | SITE §6.0's `.entsite`, with constraint 1 generalized (§3A.2) |
| the commit log; the publisher's repository list | **2** | FEED §4's paged index, with its key-addressing and non-authority rules |
| a patch series | **2** | FEED §5's collection — ordered, authored, bounded |
| every patch anyone filed against this repository | **2** | FEED §6's mirror + `SYSTEM-DATA-EXCHANGE` §1–§2 |
| obtaining bytes whose name you hold | **1** | `EXTENSION-SUBSTITUTE` §7.1 (§2) |
| **commit author, message, timestamp** | **4 — a record two hosts must agree on** | ⛔ **the hole REVISION names and leaves. This is the convention** |
| **what a patch, an issue and a review ARE** | **4** | ⛔ **the hole. Layer F's vocabulary, and the only genuinely new design** |

> ⭐ **Two holes, both at rung 4 — *a record two hosts must agree on* — which is a convention's format
> and the cheapest kind of hole there is.** Everything else is rung 1 or rung 2: an operation that
> exists, or a composition a specification already describes. **Nothing is at rung 7.**

### 3A.7 What this does not establish, and the caution is the same one

**Five shapes rhyming is still a convention and not a necessity** — the 2026-10-20 spike's caution
holds and this section does not retire it. **But the claim here is stronger than a rhyme and should be
read as the narrower, checkable thing it is:** not *"these all look alike, so a repository can share
their shape"*, but **"a repository's objects are instances of set shapes and exchange rules that are
already specified, each with a test that decides which shape applies, and a conformance check already
written for the hardest one."**

**What would falsify it:** a repository object that passes none of FEED's three tests, or that needs
the set layer closed rather than the entry layer. **None was found.** A patch series tested as a
collection, a patch queue as a mirror, a commit log as an index — and the issue-vocabulary hole is a
*missing record*, not a missing pattern.

---

## §4 The build chain

### 4.1 The hole on the path: what bytes a snapshot is

**The one thing on the asker's path that only we can write.**

Today their source tree is named by **the sha256 of a tar** that `git archive` produced. It works, it is
checkable, and the commit-in-the-pax-header check is a nice touch — a tar claiming the wrong commit is
refused in those words. **[R]** But the tar hash is the wrong long-run name, for reasons that are in this
corpus's own foreground invariants:

- **`tree = path → hash`, and the content store dedups.** A tar's hash names one serialization of a
  tree. Change one file and the name moves wholesale: every byte re-ships, and two snapshots that share
  99% of their content share **nothing** in the store. Nix has exactly this problem and answers it with a
  NAR plus a store path; **our answer is already the tree, and the tar discards it.**
- **A tar hash cannot answer *what changed*** without fetching both tars. A snapshot root can: walk the
  trie and fetch only the subtrees that differ. That is the whole point of the structure.

**So the shape is:** a source snapshot is a **TREE snapshot hash**; a tar at a given sha256 is **one
lowering of that snapshot** for a consumer that wants a single file; and the git commit id stays exactly
where the asker already put it — **checked, not carried** — because a commit is a *foreign* name for the
same bytes and belongs in the provenance record, not in the content name.

**This is already the field in the draft.** `PROPOSAL-EXTENSION-PACKAGE` §3 defines
`source_ref = { subgraph_type: git | revision | content, hash }` and states the position plainly: *git and
REVISION are peers, not a migration — content-addressing is the general case that unifies them.* **[V]**
**The source door is `source_ref` plus a route.** The proposal has the field; what no document has is the
sentence that makes the lowering reproducible.

> **The hole, named: what bytes is a snapshot, for a consumer that wants one file?** Until that is
> declared, two holders asked for "the tar of this snapshot" may answer with different bytes, both
> honestly. **And this is precisely the CDN-corridor meta-rule's shape** — a normative claim about what
> bytes a route returns — so it is not validated by prose review at any length. It is validated when two
> implementations serialize one snapshot and the hashes match.

### 4.2 The recipe entity: named absent by us, built by them

The 2026-10-20 spike stated the build equation and named the gap: a build is
`artifact_hash = build(source_snapshot_hash, environment_hash, recipe_hash)`; the *record* of a build that
happened is the build-provenance attestation, which exists as a draft; and **what is missing is the
recipe as an entity, so that a build can be asked for rather than only recorded afterwards** — so that a
substituter can answer *"has anyone built this triple?"* before anyone builds it. **[V, in-corpus]**

**The app seat has built that, and did not set out to.** Their recipe is a request with a hash; their
`used` record names the closure by store path, the engine by file digest, the inputs, the clock and the
outputs; and **`used.action` is computed before the run** from the named parts. Four generated peers in
four languages build as derivations in a browser tab, and a native Nix rebuilds each to the same
derivation and archive hash — *which worked only because the record kept exact store paths.* **[R]**

**One instance, so: a candidate.** By the promotion ladder it is applied, not claimed to generalize. But
it carries one thing worth specifying, and it is an improvement on the prior art rather than a copy of
it:

> **The key's parts are named, so two differing builds say *which part moved*.** Nix's derivation hash is
> a single value; recovering *why* two of them differ needs a separate tool run after the fact. A key
> whose parts are named — recipe · inputs · closure · engine · system — answers it by construction.

### 4.3 The ruling the PACKAGE draft needs: key the request and the output separately

**The sharpest external finding in the app seat's research, and it should change a specification.** Their
§5, re-read here: **[R]**

- Nix's default output paths are **input-addressed** — the path is a function of the derivation that
  produced it, builder and platform included. **So substituting our own builder for one step changes that
  step's path and every path downstream, even when the bytes are byte-identical.** Nothing in the names
  can express *"ours and theirs agree."*
- Nix's **content-addressed** form fixes that, via a realisation — now being renamed a *build trace
  entry* — mapping a derivation output to a path derived from the output's content. **It remains
  experimental**, with an open defect where signatures are not checked on registration.

Their conclusion: **the entity record should key a build by its REQUEST and by its OUTPUT CONTENT
separately.** Then the bridge reads either Nix form, and *"replace the foreign builder piece by piece"*
is checkable **without waiting for an experimental feature of someone else's system to stabilize.**

**`PROPOSAL-EXTENSION-PACKAGE` §2 is already that shape** — `attested` is the artifact's content hash and
the request lives in `properties` — **but the shape is not stated as a requirement with its reason**, so a
later editor could collapse the two without noticing what was lost. It should be stated, and the reason
is the one above. The proposal's own §2 already reads independent attestations over one `attested` hash
from distinct builders as **the reproducibility signal**; keying on output content is what makes that
signal expressible at all against an input-addressed foreign store.

### 4.4 How this aligns with the build track that already exists

The meta tree's build contract has a ladder — clean clone, inputs named by content, byte-identical across
clones, byte-identical across machines, and then the build as a content-addressed record — and its own §7
maps each of its five pipeline layers to an entity successor: inputs → revision/tree/content, the
pipeline run → a compute record, publishing → a repository, provenance → an attestation. It also records
the ruling that the container stays the general interface with Nix underneath, and the ruling to **climb
the ladder in order**. **[V, read in that tree]**

**That track and this stack are the same five layers, and they do not compete.** The ladder is the
*schedule*; §3 and §4 are the *shape*. What is missing between them is one sentence, and it is worth
writing down because it relocates where entity-native work starts:

> **The entity-native successor of a build input is a `source_ref`, and `source_ref` is what the source
> door serves.** So the first entity-native piece of that pipeline is available at its **input** layer —
> the layer the track has not started — rather than at its publish and provenance layers, where the entity
> words have been sitting unbuilt. **The cheapest real step is the one at the bottom.**

---

## §5 The forge landscape, re-read

This corpus last read this field on 2026-09-22. **Both of the systems it read have moved, and a third
shipped.**

### 5.1 Radicle's third and fourth disclosures are not about design — and that is the finding

**Disclosed 2026-09-23, opened at the project's own disclosure page this session. [V]**

| | what |
|---|---|
| **Cleartext transport** | *"Network traffic between nodes is not encrypted and not authenticated."* The node performs a Noise handshake at connection setup and then **discards the resulting cipher states**, leaving the derived keys unused. Everything after the handshake — gossip, repository ids, other nodes' addresses, git objects, private repositories — crosses a plain socket. Traced to a logic error in the write path, where conditions written for proxy support were reused for the secure transport **[V, cause: reported]** |
| **Peer authentication** | *"An attacker can connect to your node and present a Node ID that is not its own"* — so an allow-listed peer can be impersonated and private repositories disclosed |
| **Affected** | *"All versions of Radicle that were released to date are vulnerable."* |
| **Advice** | stop using private repositories over the network until the update ships; block seeding of private repositories |
| **Fix** | replace the custom Noise protocol with an off-the-shelf peer-to-peer networking stack, in a backwards-incompatible major version |

**Three things to take, and only the third is new to us.**

**① The design was right and the implementation did not run it.** The handshake existed, completed, and
produced keys that nothing used. **No prose review catches that, and for the project's entire released
history, none did.** This corpus already carries the rule — *a normative claim about what bytes a route
returns is NOT VALIDATED until a cross-impl conformance test exercises it; prose review does not catch
it.* **This is the largest instance of that rule the field has produced**, and it is worth citing by name
the next time the rule is questioned as over-cautious.

**② And it sharpens the rule into something checkable.** A negotiated security property that is then not
applied is **indistinguishable, at every layer above the wire, from one that is applied.** Every
local assertion holds: the handshake succeeded, the keys are correct, the session is established. So:

> **A check that a channel binding is in force reads the bytes on the wire. It never reads the
> handshake's result.** A conformance cell that asserts *"the handshake completed"* is satisfied by a
> peer that encrypts nothing.

That is a requirement a check set must satisfy, which is this seat's to own and the anchor's to drive. It
is also **the cross-peer seam equivalence-collapse shape** this corpus already warns about: *handshake
succeeded* and *traffic is protected* are one claim locally and two claims at the seam.

**③ The replacement is a stack this corpus has already studied**, which makes the comparison cheap to
re-take rather than a new read.

**What does NOT transfer:** the second flaw — a peer presenting an identity that is not its own — is the
class this corpus's core track closed in its own session work earlier this autumn, when a responder was
found to be unauthenticated. **The lesson is not "check this"; it is that this class recurs in every
implementation of the pattern, and it is a standing conformance cell, not a one-time fix.**

### 5.2 Tangled: absent from all four regions, and the mechanism is a confirmation with an edge

**Measured this session. [M]** `tangled` as a forge, `knot2`, Gitea, sourcehut and jujutsu: **zero hits
in `specs/`, `guides/`, `docs/proposals/` and `docs/research/`; zero in the 1,068-document archive;
zero in the 909-file paper corpus.** The three in-corpus and forty-five archive/paper hits for the string
are the English word, checked. The system shipped its federated forge on **2026-10-30**, after this
corpus's 09-22 study — so the absence is a date, not an oversight.

**What it is, read at the project's own announcement. [V]**

- A **knot** is the repository server: it holds the bare repositories, speaks a custom git server and an
  SSH server from one binary, and exposes an RPC surface.
- **Issues, pull requests, comments, reactions, labels, collaborators, members and the blocklist are
  stored on the knot beside the code, as collaborative objects — chains of git objects in the repository
  itself.** That is the second independent arrival at the model this corpus's revision extension already
  specifies: a content-addressed DAG whose merge is union, with the CRDT as a merge-time artifact rather
  than a storage format.
- **A knot has no identity of its own.** It serves repositories and organizations, which hold the
  accounts. It looks like a personal data server and is not one.
- **And then the mechanism:** every time a person creates or edits a record on a knot, the application
  **also writes an attestation record into that person's own account**, pointing at *that exact version*
  of the record and the change behind it. The project calls this **two-way verification**, and states its
  purpose plainly — **to stop the knot forging records.**

**Read against this design, it is a confirmation with a sharp edge, and both halves matter.**

**The confirmation.** Tangled needs a second record in a second store **because its repository server is
host-as-authority**: it holds the bytes, it is not the author, and a reader cannot distinguish a real
issue from one the server invented. We do not have that problem and the reason should be stated once
rather than re-derived: **authority here is a key, and a path is absolute and peer-qualified.** An entry
under one peer's prefix, signed by that peer, is that peer's wherever it is held — **a holder is a
holder, never a voucher.** This is the same property this corpus's 09-22 study credited for closing
Radicle's graft attack; here it closes a different attack in a different system, for free. **Two systems,
two unrelated failures, one structural answer.**

**The edge, and it is the more useful half.** Their attestation points at *that exact version* of the
record. **That is a per-record author signature** — and this corpus's own verification-ladder study
recorded exactly that as the rung we do not pay for: *"we currently pay for neither, because nothing
signs individual entities."* So:

> **Three independent systems have now reached the same layer and stopped, and one of them has shipped a
> payment for it.** Radicle's own RFC declines to specify authorization and leaves it to applications.
> ForgeFed's gap is the same one. **Tangled did not decline — it paid, with an author-signed pointer per
> record version, in a store the holder does not control.** That is promotion-ladder evidence that the
> composer contract is a real obligation and not an over-refinement, and it is the first *mechanism* in
> the field rather than another statement that the layer is unowned.

**One caution, stated rather than skipped:** their payment buys a *weaker* property than ours would. It
proves the author asserted a version; it does not make the record self-authenticating wherever it travels,
because the record still lives in the server's store and the attestation is a second lookup elsewhere.
**Our paths would make it one object.** That is a reason to look at the mechanism and not to copy its
shape.

### 5.3 ForgeFed and Forgejo: the read holds, and the timeline is the new information

This corpus's 09-22 contrast stands unchanged: a server-to-server federation vocabulary over
ActivityPub, whose standing critique is that **anyone can run a server and claim to be a given
authority** — host-as-authority again, which self-certifying peer identities dissolve by construction.

**What is new is the schedule, and it is the argument for §3's ordering. [V, project's own reports]**
Federation remains **experimental and explicitly not production-ready as of November 2026**, with
breaking changes possible and a warning that enabling it can permanently burn the domain for future
federation. What has landed is cross-instance following and starring plus a federated activity feed,
limited to three implementations. **Cross-instance pull requests and issue collaboration remain
long-term, with no timeline.** In development since 2019, with public funding, and the primary
implementer is the only serious adopter.

> **Seven years of work by the field's main federation effort has not shipped layer F.** That is not an
> argument that we are ahead of anyone — **it is evidence about where the difficulty actually is.** The
> transport and the object model are the tractable parts; *who may write, and what a reader should
> believe about what they gathered* is the part nobody has. **Putting F last is reading the field
> correctly, not deferring the hard thing.**

Their vocabulary — tickets, patches, reviews, pushes as federated objects across heterogeneous
implementations — remains the best available map of what layer F needs, and remains freely licensed.

### 5.4 The four regions, per term

| term | this corpus | pre-split archive | paper corpus |
|---|---|---|---|
| Radicle | 9 documents | **7** (§3.2) | 5 |
| ForgeFed | 5 | 0 | 0 |
| Forgejo | 1 | 0 | 0 |
| heartwood / sigrefs | 4 / 3 | 0 | 0 |
| **Tangled** (the forge) | **0** | **0** | **0** |
| Gitea · sourcehut · jujutsu | 0 | — | — |

Sibling and meta trees were read for the build track, not for forges; they hold no forge study. **Counts
are a search's shape, not a measure of knowledge** — the per-document surface is what makes them
reviewable, which is why §3.2 exists.

---

## §6 The system as a whole

```
   consumers         a build in a browser tab · a cohort build · a release pipeline
                                          │ asks for a source it can name
  ────────────────────────────────────────┼────────────────────────────────────────
   F  forge          issues · patches · review · who may write        UNOWNED, everywhere (§5.3)
   H  history        the repo noun · the revision DAG · clone         DAG landed; NOUN ABSENT (§3.1)
   R  snapshot       a tree, named by its root                        landed; LOWERING UNDECLARED (§4.1)
   S  source door    a blob by its hash, from an ordered holder       ACTIVE, NO CONSUMER (§2)
  ────────────────────────────────────────┼────────────────────────────────────────
                                          │ feeds
   build request     { source_ref, environment, recipe, system }      RECIPE ENTITY: candidate (§4.2)
   build key         the four, hashed, in NAMED parts, BEFORE the run prototyped once (§4.2)
   build result      a build-provenance attestation over the artifact  draft (§4.3)
   distribution      hash → bytes, plus a signed release index        landed
  ────────────────────────────────────────┼────────────────────────────────────────
   bridges, both ways
     git   ↔ entity   commit ↔ entry · tree ↔ snapshot · blob ↔ blob  mapping landed; BRIDGE UNAUTHORED
     Nix   ↔ entity   a NAR is a serialization; a store path is a tree  SLOT RESERVED, EMPTY (§2)
```

**Four observations the diagram is for.**

1. **One column, not two systems.** Source, build, artifact, distribution and runtime are five views of
   one content-addressed graph — which this corpus derived years ago and recorded as *the work is the
   assembly, not the primitives*. **The diagram is that conclusion with today's state written in.**
2. **The unbuilt pieces are at the top and the bottom, and the middle is done.** Distribution, the
   revision DAG and the content store are landed and converged. What is missing is the **noun** at the
   top and the **first consumer** at the bottom.
3. **Both bridges are the same mechanism read in two directions.** A NAR is a serialization of a store
   path; a store path is a tree. A git tree is a snapshot. **So §4.1's hole — what bytes is a snapshot —
   is the hinge both bridges turn on**, which is why it is the one hole on the critical path.
4. **"Replace the foreign builder piece by piece" is a property of this column, not a migration.** Key a
   build by request and by output content separately (§4.3) and each step can be answered by a second
   builder, with agreement checkable and disagreement a located finding. **That is what replacing a
   foreign builder piece by piece requires, and §4.3 is the single decision that keeps it open.**

---

## §7 What is needed, cheapest first

Each row is independently useful, and the order is by cost rather than by importance.

| # | what | layer | whose | why this order |
|---|---|---|---|---|
| 1 | ⭐ **Generalize `.entsite`'s constraint 1** — *root is a site subtree root* → *root is a revision root* — so one closure-complete file can carry a source snapshot. **Everything else about it already holds**: canonical encoding, closure completeness, pinned chunking, and a two-publisher reproducible-publish check | R | **ours** | ⛔ **REPLACES the first pass's *"declare what bytes a snapshot is"*, which was wrong — the site convention declared it and gated it.** This is a generalization, and the smallest item here (§3A.2) |
| 2 | **First consumer of the source door** — a holder serving a snapshot by bare-hash fetch to a build that holds the name | S | a host seat; ours to confirm it needs nothing new | zero new spec (§2). Exercises 1 by using it |
| 3 | ⭐⭐ **`APP-CONVENTION-REPOS`, written as the named occupant of `EXTENSION-REVISION` §2.1's deferred-metadata hole** — commit author, message and timestamp as tree content, which that section already assigns to *"application convention"* and nobody ever wrote. Plus a signed pin whose `root` is a revision root, and the feed convention's paged index for the log | H | **ours** | **the largest single win available, and it is mostly assembly.** Three deltas from what already runs, and every other step of its ladder walk is rung 1 or rung 2 (§3A.6) |
| 4 | **The recipe entity**, promoted from candidate on the prototype's evidence, keyed by request and output content separately, key in named parts | build | ours | the spike named it absent; one instance now exists (§4.2, §4.3) |
| 5 | **The build-provenance attestation off draft**, with its validation gate as already written: a cross-impl hermetic build, minted, distributed by hash, and a second builder reproducing the hash | build | ours | the gate is the work, and it is already specified. ⭐ **And the app convention's `derivation.inputs[].reproducible` is a deployed per-input instance of its honesty rule** (§3A.5③) |
| 6 | **The `nix-cache` substitute type** | S | ours, when a seat needs it | a reserved slot; symmetry with Nix's own store (§2) |
| 7 | **Layer F's VOCABULARY — what a patch, an issue and a review ARE.** Not its mechanism | F | ours, later | ⛔ **REPLACES *"layer F is unowned everywhere"*, which was false of this corpus.** `SYSTEM-DATA-EXCHANGE` v0.3's entry-layer closure plus the feed convention's mirror **is** the mechanism; a patch series tests as a collection, a patch queue as a mirror. **What is left is records two hosts must agree on — rung 4, the cheapest kind of hole** (§3A.4, §3A.6) |
| — | **A check-set requirement: an in-force channel binding is checked by reading the wire** | conformance | ours to require, the anchor's to drive | §5.1 |

**Two things that are explicitly NOT on this list.** Translating any sibling's build is that seat's work
after the build track's contract settles. And the schedule — which of these lands before or after a
release boundary — is not this document's to set.

---

## §8 What this does not establish

- **No type is proposed and nothing is ruled.** §4.1 names a hole; it does not fill it.
- **Three findings rest on one instance each** — the recipe entity, the key's named parts, and the
  two-key ruling's urgency. Candidates, applied and not claimed to generalize.
- **The Nix content-addressing and realisation details in §4.3 are re-read from another seat's note, not
  from the manual** — that seat labelled them second-hand and asked that any quote be re-fetched before
  it travels. **They have not been re-fetched here, and must be before any of §4.3 becomes normative.**
  The disclosure in §5.1 and the forge announcement in §5.2 *were* opened at primary source.
- **The four-layer split is a decomposition, not a necessity.** It is useful because each layer is
  deliverable alone. **No mechanism fails if the layers are drawn differently** — so it is a convention
  this document found convenient, and consistency across the four systems examined is evidence that it
  *can* be drawn this way, never that it must be.
- **The repository shapes rhyming with sites, feeds, apps and environments remains a convention and not a
  necessity**, as the 2026-10-20 spike already recorded. This document adds a fifth rhyme and no
  mechanism that breaks when they differ.
- **Nothing here is a build-state claim about any implementation.** Where another seat's work is
  described it is marked **[R]** and attributed to that seat's own document.

---

## §9 Sources

**Opened at primary source this session [V]:** the Radicle network-protocol disclosure of 2026-09-23 and
the project's own update index · the Tangled forge announcement of 2026-10-30 · the Forgejo project's own
federation status reports and the ForgeFed project page.

**In-corpus, opened:** `EXTENSION-SUBSTITUTE` v1.4 (header, §2.1, §4, §5, §6, §7.1) ·
`EXTENSION-REVISION` §5.4, §10.1, §10.2, §11 · `PROPOSAL-EXTENSION-PACKAGE` §2, §3, §7, §8, §10 ·
`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, §1, §2 ·
`EXPLORATION-SPIKE-REPO-BUILD-ENVIRONMENT-…` §0–§5 ·
`EXPLORATION-FEDERATED-REPOSITORIES-RADICLE-FORGEFED-…` §1–§8 · the design register's supply-chain and
environment rows.

**Other trees, read read-only:** the meta tree's build-contract design and its clone-resolution sketch
and backlog repository section; the app seat's recipe document, its build survey and its two Nix research
notes. **Each is that seat's own record and is cited as [R].**

**Searched and not found, with the region named:** Tangled as a forge, Gitea, sourcehut and jujutsu — zero
across this corpus, the 1,068-document pre-split archive and the 909-file paper corpus (§5.4).
