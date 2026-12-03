# PROPOSAL — `EXTENSION-BRIDGE-NIX`: the package-store bridge, four foreign names for one artifact, and the one that is not a name at all

**Status:** DRAFT 1 — 2026-11-28. **Preliminary** — authored so the
graft onto a foreign package store is designed rather than sketched. **It folds when a peer consumes a
foreign store artifact into a chain and a second peer re-derives the same content hash.**
**Amendment 2 — 2026-11-29:** §3.1a (⛔ **§3.1 over-assigns Lane B** — a fixed-output fetch against an
independently-obtained digest is Mechanism A, and the cache is a **transport**, not an authority),
§3.1b (**a fourth purpose: source for a reader**), `C12`, `C13`. From
`exploration EXPLORATION-A-SUBSTRATE-IS-GRAFTABLE-WHEN-IT-CAN-CLOSURE-ITS-INPUTS-AND-A-SOURCE-CACHE-IS-A-TRANSPORT-NOT-AN-AUTHORITY`
§5 (`SC-42`, `SC-43`). **Four foreign statements fetched and quoted first-hand.**
**Amendment 1 — 2026-11-29:** §4.1a (the imported reference set is a foreign claim) and `C11`, from
`review REVIEW-2026-11-29-THE-BUILD-SYSTEM-BRIEF-MAPPED-EIGHT-PARTS-ARE-ALREADY-SPECIFIED-AND-SIX-FINDINGS-BITE`
(`F-4`; `SC-39`). **Also: the mount path a foreign binary needs is still not a stage input** — §3.6's
`C1` already says so, and an ingest performed through a NEW canonicalizer destroys the ability to check
the foreign cache's signature, which is over the **NAR** hash (model §2's two digests, collapsed to one).

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever builds on top of foreign package artifacts, or serves them.
**Tier:** bridge extensions (`specs/bridge-extensions/`). **Reached-across, not stood-on.**

**Proposes:** a new `specs/bridge-extensions/EXTENSION-BRIDGE-NIX.md`, named as *planned* in
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.

**Rests on:** `PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES`
(**the model; read it first**) · the ecosystem's **interchangeable-bridge-substrates design** (internal, not published — the pair, the
lossiness lattice, **and the sibling-store test this draft is written to pass**) ·
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §4 · `review REVIEW-2026-11-28-A-GIT-CLONE-OFF-A-CDN-IS-TWO-STATIC-MECHANISMS-THE-NIX-GRAFT-POINT-IS-A-SHA1-AND-A-GIT-READER-IS-A-SEPARATE-CONSUMER`
(`SC-26`, `SC-27`, `PA-16`).

**Depends on:** `PROPOSAL-EXTENSION-PACKAGE` §2–§3 · `EXTENSION-SUBSTITUTE` §2.2, §6, §7.1 ·
`EXTENSION-CONTENT` · `EXTENSION-TREE` · the Nix reference manual (store/file-system-object content
addressing, the 2.36.0 experimental-features list), the nixpkgs manual's image builders, and the Guix
manual, each fetched and grepped first-hand.

**Configuration space:** adds the install mode, the set of trusted foreign cache keys on ingress, and the
signing identity on egress. A header line is owed on fold.

**Terms:** store object — one foreign store entry (a path and its contents)
**Terms:** NAR — the foreign store's normalized archive serialization
**Terms:** request name — a name derived from how an artifact was asked for, not from what it contains; §3.6

---

## §1 What this bridges — a store, not a build system

**[MUST]** This bridge translates **store objects and requests**. **[MUST NOT]** It schedule, evaluate or
orchestrate a foreign build: *"installing a convention makes its handler discoverable"* is the whole
integration model, and a bridge that drives a foreign evaluator has stopped being a pair of pure functions
(model §1.1).

⇒ **Three things it is for:** consuming a foreign store artifact as a build input · serving our content to
a foreign client that speaks that store's protocol · **recording the correspondence that lets one artifact
be recognized across both systems.**

⭐ **And one thing it is emphatically not for: competing on the layer the foreign store already does well.**
That store answers *what is this step*, *what does it depend on and why*, *what changed between two
results*, *is it deterministic*, *what did it print*, and *what is the history* — with shipped commands, per
`PA-16`. ⛔ **What it leaves empty is PROVENANCE**: no official command emits an attestation, and a
community statement measured this year is that *"provenance is currently completely lacking"* in both its
CI and its cache. **That hole is what this bridge plus the chain fill.**

## §2 Modes

**[MUST]** One extension, three modes: `ingress-only` (consume), `egress-only` (serve), `both`; a
mode-restricted deployment **refuses** the other direction with a capability error.

## §3 The seven questions

### 3.1 Authority assignment

**[MUST]** An ingress is attributed to **the peer that performed it.** A foreign cache's signature over a
store object is **evidence about that cache**, not a principal here, and **[MUST NOT]** be presented as
authorship or as a protocol capability.

**[MUST]** A deployment names the foreign cache keys it trusts. **[MUST]** An artifact admitted on a
foreign signature is recorded as **Lane B** (model §4.4) — accepted on a signature, not re-derived.

#### 3.1a ⛔⭐⭐ But not everything from that cache is admitted on a signature — the FOD source case `[Am. 2]`

**The paragraph above over-assigns Lane B, and the half it gets wrong is the half a reader needs.**

**A fixed-output store object — the form every fetched SOURCE takes — has its digest declared in the
foreign expression, independently of the cache.** ⇒ the receiver checks the **bytes against a digest it
obtained elsewhere**, and a substituting or tampering cache is **detected, not trusted.** The foreign
project states this outright: ***"Since the derivation is fixed-output, the contents can be verified
against the hash in nixpkgs and there's no need to trust the cache."***

⇒ ⭐ **That is `EXTENSION-SUBSTITUTE` §7.1's Mechanism A, exactly** — a bare-hash fetch whose answer is
verified against the hash that was asked for. **The foreign cache used this way is one more source of
bytes for a hash we already hold**, which is what a substituter is and why this system never had to
trust one.

**[MUST]** The two cases are recorded **differently**:

| what is fetched | what the receiver can check | record it as |
|---|---|---|
| a **build output** named by its **request** (a default store path) | only the cache's signature | **Lane B**, witness 1 (model §4.4a) |
| a **fixed-output object** whose digest came from **somewhere other than the cache** | ⭐ **the bytes, against that digest** | **the ordinary content-addressed fetch** — ⛔ **[MUST NOT]** be downgraded to Lane B |

⛔ **[MUST]** The digest be obtained from a source **other than the serving cache**, and **[MUST]** the
record name where it came from. **[MUST NOT]** A deployment take the digest from the same cache that
serves the bytes and still claim this case: **that is the authority case wearing the transport case's
clothes**, and it is the one way to get this wrong.

⇒ **[MUST]** `build_inputs` still cite the content-derived name (§3.6). **This rule changes the LANE, not
the naming.**

### 3.1b ⭐ A fourth thing this bridge is for: source for a READER `[Am. 2]`

§1 names three purposes. **A fourth follows from §3.1a and is a capability, not a restatement:** serving
a **source tree** to a reader — an editor, a browser, a review tool — **by content, verified against an
independently-obtained digest, from infrastructure that deliberately retains it.**

**The retention is stated policy, quoted first-hand:** *"we want to preserve **all fixed output
derivations** to the best of our knowledge"*, *"old nixpkgs checkouts might rebuild, but the source code
needed will still be available from the cache"*, and *"Even if the upstream sources were deleted, due to
the fixed output derivations being kept in the cache, you should be able to rebuild."*

⚠ **Three limits, stated so the capability is not overstated. [MUST]** A deployment honour them:
① **no forge is involved and none is implied** — this is a tree at a point, **not history**, and
**[MUST NOT]** be presented as a repository; ② the granularity is **whole store objects**, not files;
③ §3.1a's digest-provenance rule is what the whole property rests on.

**[MUST]** On egress, our own content is signed by **our** identity. ⇒ *"Lane A for us, Lane B for their
consumer"* — their tooling cannot evaluate our graph, so what they get is a signature, and the record says
so rather than implying more.

### 3.2 Capability translation, both directions

**None, both directions, deliberately.** Read access to a foreign cache grants nothing here; a protocol
capability grants nothing there. **[MUST]** A deployment's trust in a cache key be **configured**, never
derived from reachability.

### 3.3 Namespace convention

**[MUST]** `bridge/nix/…` (model §1.3).

| path | holds |
|---|---|
| `bridge/nix/caches/{cache_id}` | a foreign cache descriptor: its URL, its trusted keys, its mode |
| `bridge/nix/caches/{cache_id}/sync` | sync state (§3.4) |
| `bridge/nix/correspondence/{digest_hex}` | one correspondence per foreign name, keyed by its digest |
| `bridge/nix/requests/{drv_digest_hex}` | a retained **request** descriptor (§4.2) |

⛔ **Imported content lands as ordinary entities**, not under this prefix. `bridge/nix/` holds bookkeeping
only.

### 3.4 Sync-state visibility

**[MUST]** Observable, with the states `never-asked` / `asking` / `held` / `not-substitutable` /
`unreachable` / `refused`.

⭐ **`not-substitutable` is a real and distinct state here and it is not optional**: a foreign store
legitimately answers *"I do not have this and nobody has built it"*, which is **not** an error, **not**
absence of the artifact, and **not** unreachability. **[MUST NOT]** It collapse into any of the other
three.

### 3.5 Cache invalidation

**[MUST]** NAR content is **never invalidated** — it is content-derived, so a held NAR is an answer
forever.

⛔ **[MUST NOT]** The same be assumed of a **store path**. See §3.6: a store path can be re-realised by a
different builder with different bytes, legitimately. **[MUST]** A held path→content binding be treated as
**one observation by one builder**, with the observer and the time recorded, and **[MUST NOT]** as the
definition of that path.

### 3.6 ⛔⭐⭐ Hash-identity translation — four foreign names, and one of them is not a name

**This is the section the rest of the bridge is organized around.** The foreign store gives **four
different names** to things in the neighbourhood of one artifact, and they answer different questions:

| foreign name | derived from | what it answers | correspondence |
|---|---|---|---|
| **NAR hash** | **the content** | *what is in it* | `foreign_kind: "nar"`, `mutable: false` |
| **store path** (default) | ⛔ **the REQUEST** — every input, the builder and the platform | *how it was asked for* | `foreign_kind: "store-path"`, ⛔ **`mutable: true`** |
| **derivation hash** | the request, canonically | *what was asked for* | `foreign_kind: "derivation"`, `mutable: false` |
| **git-tree hash** (experimental) | the content, **git's way** | *is this the same tree as that git tree* | `foreign_kind: "git-tree"`, `mutable: false` |

⛔⛔ **[MUST]** A default store path is recorded with **`mutable: true`**, and **[MUST NOT]** be cited as a
stage input until resolved to a content-derived name (model §1.4).

**Why, and this is not pedantry.** With the default addressing, *"the output path is a function not of the
output itself, but of the derivation that produced it."* ⇒ **the path does not determine the bytes.** Two
builders can both legitimately produce *that path* with *different contents* — which is precisely what the
sibling ecosystem's own verification tool exists to detect: it *"compar[es] the build outputs of several
independent builds of any given store item"* across servers and reports per-item hash mismatches, with a
file-level diff. **A tool whose entire purpose is finding two different byte-strings under one store path
is proof that the path is not a content name.**

⇒ **[MUST]** `build_inputs` cite the **NAR hash** (or our own content hash over the imported bytes), with
the store path carried **beside** it as correspondence. ⭐ **This is `SC-9` in its sharpest form: key the
REQUEST and the OUTPUT CONTENT separately, and then it does not matter which addressing mode the foreign
store is using** — input-addressed, content-addressed, or the experimental build-trace form.

**And the git-tree correspondence is the cross-substrate join.** The foreign store can address a file-system
object *"just as with regular Git, files and symlinks are hashed as git 'blobs', and directories are hashed
as git 'trees'"*, under an experimental feature whose manual entry reads: *"Allow creating
(content-addressed) store objects which are hashed via Git's hashing algorithm."* ⇒ **one hash can show
that a store object and a git tree are the same tree, with neither side inventing a name.**
⛔ **[MUST]** It be recorded as correspondence only — **it is sha1**, and four further constraints are
stated in §6.

### 3.7 Idempotency on egress

**[MUST]** Serving the same content twice is idempotent. **[MUST]** An upload into a foreign cache is a
**put by path**, which is idempotent **only when the bytes are identical**; on a differing existing entry
**[MUST]** the bridge **refuse and report**, never overwrite. ⇒ **overwriting is how one builder's
non-reproducible output silently replaces another's**, and the refusal is what makes it a finding.

## §4 Ingress

### 4.1 The lowering, and why NAR is the good case

**[MUST]** A NAR is lowered into ordinary entities. **It is the clean substrate for this**, and it is worth
saying why: a NAR node is **exactly** a regular file (an **executable flag** plus contents), a symlink (a
target), or a directory (named entries) — **no mtime, no uid/gid, no permission bits beyond the executable
flag.** ⇒ `entities → NAR → entities` round-trips exactly.

⛔ **One field has nowhere to live, and it is the SAME gap the version-control bridge hits:** the
**executable flag**. `tree = path → hash` carries no mode. ⇒ **[MUST]** The lowering carry it, and
**[MUST NOT]** drop it.

⭐ **Two independent bridges want one field** — a git tree's mode bits and a NAR's executable flag are the
same need at different granularity. **That is the generalization payoff, and it is an ask on the tree or
repository layer, not a thing either bridge should invent privately.** Routed, not written here.

### 4.1a ⛔⭐ The reference set arrives as a FOREIGN CLAIM, and this document was asymmetric about it `[Am. 1]`

**§5 egress emits *"the content hash, the references, and our signature."* §4.1 ingress said nothing
about references at all** — and the closure edges are not optional bookkeeping, they are what makes an
imported artifact a closure rather than a loose blob.

**Three facts decide the rule, and none of them is ours to change:**

1. **The foreign store discovers references by SCANNING output bytes** for the hash strings of its
   inputs. ⇒ **it is a measurement, not a derivation.**
2. ⛔ **We cannot re-derive it.** What those embedded strings spell are **store paths** — `mutable: true`
   (§3.5), and forbidden as stage inputs (§3.6).
3. ⇒ **It is Lane B data by construction** — accepted on the producer's word, never checked.

**[MUST]** An imported store object's reference set is recorded as **the foreign store's claim**, with
the cache it was obtained from and the time of observation, and **[MUST]** the stage record carry
**Lane B** for it (model §4.4, §4.4a — **witness count 1**, since one cache's `.narinfo` is one party's
statement however many peers serve it). ⛔ **[MUST NOT]** An imported reference set be presented as a
derived closure: **an unmarked foreign reference set is an undeclared external root wearing a derived
closure's clothes** (model §4.3).

⚠ **And the inverse, so a future editor does not import the mechanism with the data: [MUST NOT] this
bridge adopt byte-scanning as a way to find references among OUR entities.** Scanning is a workaround
for a store whose references are **not declared** — it is **unsound** (a hash string inside a compressed
or encoded blob is missed) and **over-approximate** (a hash in a log line fabricates an edge).
**`build_inputs` is our declared reference set, and `GUIDE-GC` §2.1's live-root categories already
answer reachability.**

### 4.2 The request is retained, not just the result

**[MUST]** When an artifact is consumed as a build input, the bridge retains the **request** — the
derivation descriptor — at `bridge/nix/requests/{drv_digest_hex}`, and **[MUST]** the stage record name it
in `build_recipe`.

⇒ ⭐ **This is the recipe-as-a-request piece (`SC-10`) arriving from the foreign side: the foreign store has
had a first-class "build this" object all along**, and retaining it is how a chain stops being a record of
what happened and starts being something that can be asked again. ⚠ **It does not make the chain
re-derivable** — model §4.5 — because our own stages still have no request form. **It is the half we can
have now.**

### 4.3 The source door, both ways

**[MUST]** For a foreign build to consume **our** source, the bridge emits a **declared, canonical
lowering** of a tree root and records **two digests** (model §2): the tree root, and the serialization
digest the foreign tool pins (for a fixed-output derivation).

⛔ **[MUST]** That serialization be canonical — byte-identical for one subgraph across implementations and
across time. **This is the single open dependency of the entire graft** (model §9), and **[MUST NOT]** a
stage claim a serialization digest as a name for a subgraph it cannot re-serialize identically.

## §5 Egress — serving a foreign client

**[MUST]** Reached through `system/emit/nix:produce` with an opaque descriptor (model §3).

**[MUST]** Two emissions are specified: a **content serialization** (a NAR of a subtree) and a **metadata
record** carrying the content hash, the references, and **our** signature. ⇒ a peer that can reconstruct
the serialization can serve a foreign client, which is a capability the ecosystem's own planning already
observed exists.

**[MUST]** Our signature says what it is: *this peer asserts these bytes.* **[MUST NOT]** It be presented
as the foreign project's signature, or as a claim that the foreign build was reproduced.

**[MUST]** Refuse or report (model §3.1). The lossy instance on this edge, from the lattice: a git-sourced
subtree **carrying mode bits or a gitlink** has no NAR analog — one executable bit, and no submodule
pointer. **An emitter meeting a gitlink refuses or reports it per item; it does not drop it.**

## §6 The experimental features this does NOT rest on

**[MUST NOT]** Any rule in this document require an experimental foreign feature. Named so that a future
editor does not quietly build on one:

| feature | state, read first-hand | may be used for |
|---|---|---|
| **git hashing** | *"Allow creating (content-addressed) store objects which are hashed via Git's hashing algorithm"* — experimental in 2.36.0; **sha1 only**; not plumbed into the fetchers; daemon-side enablement; stabilisation overdue since **May 2024** | **correspondence only** (§3.6) |
| **content-addressed derivations** | experimental in 2.36.0: *"Allow derivations to be content-addressed in order to prevent rebuilds when changes to the derivation do not result in changes to the derivation's output"* | **a better store-path story when it lands. Nothing here waits for it** |
| **build-trace entries / realisations** | the record mapping *(derivation, output)* → a content-addressed path, signed | **an additional correspondence**, when present |

⚠ **The plumbing and milestone claims are single-source and date-sensitive. Re-verify before restating.**

⇒ ⭐ **The design point: because the chain keys the request and the output content separately (§3.6), this
bridge works today with default addressing, works unchanged if content-addressing stabilises, and treats
the git-hash feature as a convenience.** **Nothing in it is waiting on a foreign roadmap.**

## §7 The Guix test — and this draft is written to pass it

That design's own §8 sets the falsifiable test: **substrate *n+1* must be cheaper
than substrate *n***, and names the sibling store as the experiment because it *"uses a Nix-derived store
and the same NAR serialization — so it differs in identity spelling and signing authority, and in nothing
the transform pair touches."* ⇒ ***"If Guix requires a second lowering, the first lowering was written
against Nix rather than against NAR."***

**[MUST]** Therefore this document's lowering is specified **against the serialization**, not against the
store that popularized it: §4.1 defines it in terms of **NAR node kinds**, and every store-specific thing
— the path layout, the hash spelling, the signing authority, the cache protocol — is in a **descriptor**
(§3.3), never in the transform.

⇒ **A sibling store is added by supplying an identity spelling and a trusted-key set. [MUST NOT] A second
lowering be authored for it.** If one turns out to be needed, **this draft is falsified at §4.1** and
should be said to be.

⚠ **What is NOT established:** that the sibling store's serialization is **byte-identical** to this one's.
The shared daemon lineage and the shared base32 hash spelling are documented and the inference is strong;
**the byte-level claim was not found stated anywhere and is not asserted.** It is the cheap experiment that
decides §7 and it needs no ruling.

## §8 How it connects to `entity-repo` and `entity-builds`

| | |
|---|---|
| **`entity-repo`** | **Only as a source.** A repository version is lowered (§4.3) into something a foreign build can pin. **No repository semantics are added or read** |
| **`entity-builds`** | ⭐ **This is the main connection.** A foreign store artifact enters a chain as a stage input **named by its NAR hash**, with store path and derivation as correspondence (§3.6), the request retained (§4.2), and the stage declaring **Lane B** when the artifact was admitted on a foreign signature (§3.1) |
| **the chain** | A foreign artifact with no attestation behind it is a **declared external root** (model §4.3). ⛔ **An undeclared one is a chain claiming more than it has** — and since a foreign cache's signature is *about the cache*, **a signed foreign artifact is still an external root** |

## §9 Conformance — what a check must discriminate

| # | check |
|---|---|
| C1 | ⭐⭐ a **store path** cited as a stage input — **refused**; a **NAR hash** cited — **accepted** (§3.6) |
| C2 | ⭐ two differing byte-strings observed under one store path — **both recorded as observations, neither as the path's definition**; the conflict is a **finding**, not an overwrite (§3.5, §3.7) |
| C3 | `not-substitutable` vs *absent* vs *unreachable* — **three answers, never one** (§3.4) |
| C4 | an artifact admitted on a foreign cache signature presented as **Lane A** — non-conformant (§3.1) |
| C5 | an executable flag surviving `entities → NAR → entities` — **round-trips**; dropping it is non-conformant (§4.1) |
| C6 | a gitlink or a mode bit raised into a NAR — **refused or reported per item** (§5) |
| C7 | ⭐ two implementations lowering one subgraph for a foreign fixed-output consumer produce **byte-identical** output (§4.3) |
| C8 | an upload into a foreign cache where the existing entry differs — **refused**, never overwritten (§3.7) |
| C9 | ⭐ **the sibling store added with no second lowering** — a descriptor and a key set only (§7) |
| C10 | a rule in a deployment that **requires** an experimental foreign feature — non-conformant (§6) |
| C11 | ⭐ an imported store object's **reference set** presented as a derived closure — non-conformant; recorded as the foreign store's claim with its cache and observation time, at **Lane B** — conformant (§4.1a) `[Am. 1]` |
| C12 | ⭐⭐ a **fixed-output** object fetched against a digest obtained **independently** — recorded as the ordinary content-addressed fetch, **NOT Lane B**; the **same** object with its digest taken from **the serving cache** — **Lane B**, and recording it otherwise is non-conformant (§3.1a) `[Am. 2]` |
| C13 | a source tree served to a reader and presented as **history or a repository** — non-conformant (§3.1b) `[Am. 2]` |

⛔ **Not ratifiable on prose.** C2, C7 and C9 are the three prose cannot settle. **The honest state of this
draft is: authored; not yet exercised** — and C9 is the one that decides whether the abstraction is real or
merely tidy.

## §10 Out of DRAFT 1, deliberately

- **Driving a foreign evaluator.** §1. A bridge that evaluates is not a pair of pure functions.
- **The recipe as OUR request form** (`SC-10`) — §4.2 retains the foreign one; **ours is unspecified**, and
  model §4.5 says what that costs: walkable and attested, never re-derivable end to end.
- **Remote builders, cross-compilation, emulation, builder selection.** Scheduling. Not a bridge.
  ⚠ **One fact that is nonetheless normative for the record shape:** the platform is an input of every
  request, so **an aarch64 result and an x86_64 result are two different requests by design** — what is
  comparable across platforms is the source and the request, **never the bytes**. ⇒ **[MUST]** A stage
  record carry the platform, and **[MUST NOT]** two platforms' outputs be compared as a reproducibility
  result.
- **Image and container emission.** It is a *different* substrate with its own content-addressed names, and
  it deserves its own bridge rather than a corner of this one. **Named as the next candidate, not drafted.**
- **Trust policy for foreign cache keys.** Configured; a deployment concern.

## §11 What this does not establish

- **No implementation exists**, and no artifact has been consumed into a chain.
- **The experimental-feature plumbing claims (§6) are single-source.**
- **The sibling store's byte-level serialization equivalence (§7) is explicitly not established.**
- **Nothing about any sibling repository's build state**, and no work order on any seat.
