# PROPOSAL — `EXTENSION-BRIDGE-NIX`: the package-store bridge, four foreign names for one artifact, and the one that is not a name at all

**Status:** DRAFT 4 — 2026-12-04 (DRAFTs 2 and 3 the same day; DRAFT 1 — 2026-11-28; what changed: §12). **Preliminary** — authored so the
graft onto a foreign package store is designed rather than sketched. **It folds when a peer consumes a
foreign store artifact into a chain and a second peer re-derives the same content hash.**
**Amendment (namespace) — 2026-12-05:** ⛔ **read every `bridge/…` tree path below as `ext/…`** — `bridge/<technology>/`
is now `ext/<technology>/` (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a), with the same rules: bookkeeping only, one
owner per segment, the next segment a technology and never a peer. The body is re-spelled at the next numbered draft.
**Amendment 3 — 2026-12-05 (§12-A3):** an observation carries the run's effective `sandbox`; N1 stated for the native case (`nix-derivation`, the `.drv` bytes, `system`); `entity-builds` is the seam.
The target directory is `specs/extra-extensions/` (`SYSTEM-ARCHITECTURE` §13.1 *Extra extensions*); a bridge is one kind
there.
**Amendment 4 — 2026-12-04:** a derivation's correspondence names the retained request by its `request.hash`, as the
model's table now says, so a reader holding a build record finds it (§3.6). §4.3 serializes the bindings a tree's name is computed over, so a version holding a
redundant `directory` serializes as its tree name does (C24); §4.1a's account of what egress emitted is in the past
tense, as DRAFT 4 changed it. §10's open questions N1–N3: the Nix format's statement this document owes the build
record (until it is made, Nix records are outside the key), egress naming and signing, a sibling store.
**Amendment 3 — 2026-12-04:** the software tree and the build record are L5 conventions again
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1a); placement wording only.
**Amendment 2 — 2026-11-29:** §3.1a (⛔ **§3.1 over-assigns Lane B** — a fixed-output fetch against an
independently-obtained digest is Mechanism A, and the cache is a **transport**, not an authority),
§3.1b (**a fourth purpose: source for a reader**), `C12`, `C13`. From
`exploration EXPLORATION-A-SUBSTRATE-IS-GRAFTABLE-WHEN-IT-CAN-CLOSURE-ITS-INPUTS-AND-A-SOURCE-CACHE-IS-A-TRANSPORT-NOT-AN-AUTHORITY`
§5 (`SC-42`, `SC-43`). **Four foreign statements fetched and quoted first-hand.**
**Amendment 1 — 2026-11-29:** §4.1a (the imported reference set is a foreign claim) and `C11`, from
`review REVIEW-2026-11-29-THE-BUILD-SYSTEM-BRIEF-MAPPED-EIGHT-PARTS-ARE-ALREADY-SPECIFIED-AND-SIX-FINDINGS-BITE`
(`F-4`; `SC-39`). **Also: the mount path a foreign binary needs is still not a stage input** — §3.6's
`C1` already says so, and an ingest performed through a NEW canonicalizer destroys the ability to check
the foreign cache's signature, which is over a fingerprint holding the **NAR** hash (model §2's two digests,
collapsed to one). *Corrected in DRAFT 3: the fingerprint also holds the store path, the size and the references
(§3.6).*

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever builds on top of foreign package artifacts, or serves them.
**Tier:** extra extensions, the bridge kind (`specs/extra-extensions/`). **Reached-across, not stood-on.**

**Proposes:** a new `specs/extra-extensions/EXTENSION-BRIDGE-NIX.md`, named as *planned* in
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.

**Rests on:** `PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES`
(**the model; read it first**) · the ecosystem's **interchangeable-bridge-substrates design** (internal, not published — the pair, the
lossiness lattice, **and the sibling-store test this draft is written to pass**) ·
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §4 · `review REVIEW-2026-11-28-A-GIT-CLONE-OFF-A-CDN-IS-TWO-STATIC-MECHANISMS-THE-NIX-GRAFT-POINT-IS-A-SHA1-AND-A-GIT-READER-IS-A-SEPARATE-CONSUMER`
(`SC-26`, `SC-27`, `PA-16`).

**Depends on:** `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2, §2.1, §2.2, §3, §3.2 (what a NAR lowers to; its name; a
lossless lowering) · `PROPOSAL-EXTENSION-PACKAGE` §2, §2.1, §2.4, §2.5, §3 (the build record, one per output; the
witness count; which builds should agree; inputs) · the bridge model §1.2 (`entity_kind`, `recomputable`, where a
correspondence is found) · `EXTENSION-SUBSTITUTE` §1, §2.2, §6, §7.1 ·
`EXTENSION-CONTENT` · `EXTENSION-TREE` · the Nix reference manual (store/file-system-object content
addressing, the 2.36.0 experimental-features list), the nixpkgs manual's image builders, and the Guix
manual, each fetched and grepped first-hand.

**Configuration space:** adds the install mode, the set of trusted foreign cache keys on ingress, and the
signing identity on egress. A header line is owed on fold.

**Namespaces:** `bridge/nix/` (§3.3).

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

**[MUST]** A deployment names the foreign cache keys it trusts. **An artifact admitted on a foreign signature ends a
walk at a declared external root** (model §4.3): accepted on a signature, not re-derived, and not built by anyone this
system can count. The signature is kept on the observation (§3.5) as evidence about the cache; **it is never a
witness** — the witness count counts build records (`PROPOSAL-EXTENSION-PACKAGE` §2.4), and no one may mint one for a
substitute (§2.3 there).

#### 3.1a ⛔⭐⭐ But not everything from that cache is admitted on a signature — the FOD source case `[Am. 2]`

**The paragraph above over-assigns Lane B, and the half it gets wrong is the half a reader needs.**

**A fixed-output store object — the form every fetched SOURCE takes — has its digest declared in the
foreign expression, independently of the cache.** ⇒ the receiver checks the **bytes against a digest it
obtained elsewhere**, and a substituting or tampering cache is **detected, not trusted.** The foreign
project states this outright: ***"Since the derivation is fixed-output, the contents can be verified
against the hash in nixpkgs and there's no need to trust the cache."***

⇒ ⭐ **That is verify-on-arrival against an independent digest** — the trust shape `EXTENSION-SUBSTITUTE` rests on
(§1: bytes are trustworthy *"when the returned bytes hash-match the requested content hash — regardless of who served
them"*). **It is not Mechanism A itself:** the digest is the foreign store's fixed-output hash, in its spelling, and
the fetch is from the foreign cache by store path, not by one of our content hashes. **The foreign cache used this way
is one more source of bytes for a digest we already hold**, which is why it need not be trusted.

**[MUST]** The two cases are recorded **differently**:

| what is fetched | what the receiver can check | record it as |
|---|---|---|
| a **build output** named by its **request** (a default store path) | only the cache's signature | a **declared external root** (model §4.3); the signature on the observation |
| a **fixed-output object** whose digest came from **somewhere other than the cache** | ⭐ **the bytes, against that digest** | **verified on arrival: a source** (model §4.3) — ⛔ **[MUST NOT]** be downgraded to an external root |

⛔ **[MUST]** The digest be obtained from a source **other than the serving cache**, and **[MUST]** the
observation name where it came from (`fixed_output`, §3.5) — a build record carries no such field, and needs none: the
walker reads the observation. **[MUST NOT]** A deployment take the digest from the same cache that
serves the bytes and still claim this case: **that is the authority case wearing the transport case's
clothes**, and it is the one way to get this wrong.

⇒ **[MUST]** `build_inputs` still cite the tree name (§3.6). **This rule changes how a walk ends, not the naming.**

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
| `bridge/nix/correspondence/{entity_hex}/{correspondence_hex}` | the correspondences (model §1.2) for one of our names — found from our name |
| `bridge/nix/observations/{store_path_hash}/{observation_hex}` | **every observation of one store path** (§3.5), from every cache or builder that answered for it |
| `bridge/nix/requests/{request_hash_hex}` | a retained **request** descriptor (§4.2), keyed by the `request.hash` a build record carries |

**Which half is which** (`SPECIFICATION-FORMAT` §8.4.6): `{entity_hex}` has the correspondence's `entity` disposition
(a tree name is derive-to-meet, floor); `{store_path_hash}` is the store path's own hash part, verbatim, in the store's
spelling; `{request_hash_hex}` is **derive-to-meet** — the floor value a build record carries, so a reader holding the
record finds the request without knowing the bridge's home format; `{correspondence_hex}` and `{observation_hex}` are
hold-and-fetch, our content hashes of what is held there.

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
definition of that path. **[MUST]** Each is its own record, and a second never overwrites the first:

```cddl
observation = { type: "bridge/nix/observation", data: {
  store_path:  tstr,              ; verbatim
  nar_hash:    tstr,              ; verbatim, in the store's spelling
  nar_size:    uint,
  references:  [* tstr],          ; as the narinfo spells them (base names), verbatim — the foreign claim (§4.1a)
  store_dir:   tstr,              ; the store directory, which the signed fingerprint prefixes to each reference
  source:      tstr,              ; the cache_id or builder that answered
  ? fixed_output: { hash: tstr,   ; the fixed-output digest, in the store's spelling
                    from: tstr }, ; where it was obtained — never the serving cache (§3.1a)
  ? signatures: [* tstr],         ; the signature lines, verbatim
  ? tree:      hash,              ; our tree name for the bytes, once lowered (§4.1)
  observed:    uint,
} }
```

⇒ **two observations of one path with two NAR hashes are both held**, side by side, and the difference is a finding
(§3.7, C2).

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

⇒ **[MUST]** `build_inputs` cite the imported object's **tree name** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2). Each
foreign name is a correspondence (model §1.2) found from that name:

| foreign name | `entity_kind` | `recomputable` |
|---|---|---|
| NAR hash | `software-tree` | **true iff the lowering was lossless** (that proposal §3.2) — every NAR node has an entry, so only a name §1.4 does not admit makes it false |
| git-tree hash | `software-tree` | true iff lossless, likewise |
| store path | `software-tree`, `mutable: true` | **false**: derived from the request, not the bytes |
| derivation hash | `content` — the retained descriptor (§4.2), named by its `request.hash` (derive-to-meet, model §1.2) | **false**: the store computes it modulo its inputs' derivations |

⚠ **The foreign cache's signature is not over the NAR hash alone.** It is over a **fingerprint**: the store path, the
NAR hash, the NAR size and the references. **[MUST]** So the observation (§3.5) keeps the store path and the
references verbatim, and a consumer re-checks a signature by recomputing the NAR hash and size from the entries and
rebuilding the fingerprint from them and from the retained foreign claims — each reference as a full store path, the
store directory prefixed to the narinfo's base name. *What we recompute is the content; what we
retain is the foreign store's statement about it, and the signature covers both.* ⭐ **This is `SC-9` in its sharpest form: key the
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

**[MUST]** A NAR is lowered to **software-tree entries** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2), checked
well-formed (§2.1 there), with the report §3.2 there requires:

| NAR node | entry |
|---|---|
| regular, with the executable flag | `file` with `executable` |
| regular | `file` |
| symlink | `symlink`, its target as bytes |
| directory, empty | `directory` — never at the root: an empty root directory is the empty tree |
| directory, not empty | nothing: inferred from the paths below |
| a root that is not a directory | the tree is that one entry, named by its hash (that proposal §2.2) |
| a name `ENTITY-CORE-PROTOCOL` §1.4 does not admit | refused or reported per item |

**[MUST NOT]** The flag be dropped. *The NAR records the flag itself, so ingress reads no mode; which bit the store
tested when it wrote the NAR is that proposal's O6.*

⭐ **The field this draft asked for now has a home.** A git tree's modes and a NAR's executable flag were the same need
at two granularities. **It is the software-tree convention's**, which both bridges rest on; neither invents it.

### 4.1a ⛔⭐ The reference set arrives as a FOREIGN CLAIM, and this document was asymmetric about it `[Am. 1]`

**§5 egress emitted, until DRAFT 4, *"the content hash, the references, and our signature."* §4.1 ingress said nothing
about references at all** — and the closure edges are not optional bookkeeping, they are what makes an
imported artifact a closure rather than a loose blob.

**Three facts decide the rule, and none of them is ours to change:**

1. **The foreign store discovers references by SCANNING output bytes** for the hash strings of its
   inputs. ⇒ **it is a measurement, not a derivation.**
2. ⛔ **We cannot re-derive it.** What those embedded strings spell are **store paths** — `mutable: true`
   (§3.5), and forbidden as stage inputs (§3.6).
3. ⇒ **It is Lane B data by construction** — accepted on the producer's word, never checked.

**[MUST]** An imported store object's reference set is recorded as **the foreign store's claim**, with
the cache it was obtained from and the time of observation (§3.5). **A walker treats it as one party's statement** —
one cache's `.narinfo`, however many peers serve it — and **[MUST NOT]** count it as a witness of anything; no record
carries a lane for it (model §4.4). ⛔ **[MUST NOT]** An imported reference set be presented as a
derived closure: **an unmarked foreign reference set is an undeclared external root wearing a derived
closure's clothes** (model §4.3).

⚠ **And the inverse, so a future editor does not import the mechanism with the data: [MUST NOT] this
bridge adopt byte-scanning as a way to find references among OUR entities.** Scanning is a workaround
for a store whose references are **not declared** — it is **unsound** (a hash string inside a compressed
or encoded blob is missed) and **over-approximate** (a hash in a log line fabricates an edge).
**`build_inputs` is our declared reference set, and `GUIDE-GC` §2.1's live-root categories already
answer reachability.**

### 4.2 The request is retained, not just the result

**[MUST]** When a peer **runs** a derivation, or holds its descriptor, it retains the **request** — the derivation
descriptor — at `bridge/nix/requests/{request_hash_hex}`, and **[MUST]** a build record built from it name it
in `request` (`PROPOSAL-EXTENSION-PACKAGE` §2.2): `format` the derivation vocabulary, `hash` the floor hash of the
retained descriptor's bytes **as one blob** (that proposal §2.2). **The toolchain the derivation names is an input; the
evaluator that ran it is the runner** (that proposal §2.5). *An artifact obtained by substitution arrives without its
descriptor — a narinfo names the deriver's store path, not its contents — and obtaining one would mean evaluating,
which §1 forbids; such an artifact has no build record here anyway (§3.1).*

**[MUST] One record per output** (that proposal §2.1): a derivation's `out`, `dev`, `lib` … each get a record, with
the derivation's output name in `output`. **[MUST]** The platform the derivation names is part of the request
(`request.hash` covers it); the platform the output is for is `target`; where the builder actually ran — a remote
builder, an emulator — is `environment.system`.

⇒ ⭐ **This is the recipe-as-a-request piece (`SC-10`) arriving from the foreign side: the foreign store has
had a first-class "build this" object all along**, and retaining it is how a chain stops being a record of
what happened and starts being something that can be asked again. ⚠ **It does not make the chain
re-derivable** — model §4.5 — because our own stages still have no request form. **It is the half we can
have now.**

### 4.3 The source door, both ways

**[MUST]** For a foreign build to consume **our** source, the bridge emits a **declared, canonical
lowering** of a software tree and records **two digests** (model §2): the tree name, and the serialization
digest the foreign tool pins (for a fixed-output derivation).

⛔ **[MUST]** That serialization be canonical — byte-identical for one subgraph across implementations and
across time. **For a software tree it is: the NAR of its entries** (§4.1 in reverse) — the bindings its name is
computed over, never a version's markers or redundant `directory` entries (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2). NAR is canonical by its own
definition and one-to-one with the entries, so **the fixed-output digest a foreign build pins for our source is the
NAR hash of the tree**, and any implementation holding the tree computes the same one. **[MUST NOT]** A stage claim a
serialization digest as a name for a subgraph it cannot re-serialize identically — a subgraph that is not a software
tree has no such serialization here.

## §5 Egress — serving a foreign client

**[MUST]** Reached through `bridge/nix/emit:produce` with an opaque descriptor (model §3).

**[MUST] Only reference-free objects are emitted** — source trees, which are what a foreign build pins as fixed-output
inputs (§4.3). For each: a **content serialization** (the NAR of the software tree) and a **metadata record** a foreign
client reads — the store path, which for a reference-free object is the store's **fixed-output path computed from the
NAR hash and a name**, the NAR hash, the size, and no references — with **our** signature over the fingerprint those
make. ⚠ **General egress is open**: a store object's references are its *runtime* closure, and nothing here declares
one — `build_inputs` is the build-time set, and §4.1a forbids finding references by scanning. ⇒ a peer that can reconstruct
the serialization can serve a foreign client, which is a capability the ecosystem's own planning already
observed exists.

**[MUST]** Our signature says what it is: *this peer asserts these bytes.* **[MUST NOT]** It be presented
as the foreign project's signature, or as a claim that the foreign build was reproduced.

**[MUST]** Refuse or report (model §3.1). **Software-tree entries raise one-to-one**, so a git-sourced tree loses
nothing on this edge: its modes are already the executable flag and links. The one lossy instance left is a **gitlink**,
which has no NAR analog — and the git bridge already refuses or reports it on import. **An emitter meeting one refuses
or reports it per item; it does not drop it.** What a software tree does not carry (owner, times, other permission
bits) never reaches this edge.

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
| **`entity-repo`** | **Only as a source.** A version's software tree is serialized as its NAR (§4.3) into something a foreign build can pin. **No repository semantics are added or read** |
| **`entity-builds`** | ⭐ **This is the main connection.** A foreign store artifact enters a chain as a stage input **named by its tree name**, with the NAR hash, store path and derivation as correspondences found from it (§3.6), the request retained when it was run here (§4.2), one record per output; an artifact admitted on a foreign signature ends the walk at a declared external root (§3.1) |
| **the chain** | A foreign artifact with no attestation behind it is a **declared external root** (model §4.3). ⛔ **An undeclared one is a chain claiming more than it has** — and since a foreign cache's signature is *about the cache*, **a signed foreign artifact is still an external root** |

## §9 Conformance — what a check must discriminate

| # | check |
|---|---|
| C1 | ⭐⭐ a **store path** or a **NAR hash** cited as a stage input — **refused**; the **tree name** cited with both as correspondences — **accepted** (§3.6) |
| C2 | ⭐ two differing byte-strings observed under one store path — **both recorded as observations, neither as the path's definition**; the conflict is a **finding**, not an overwrite (§3.5, §3.7) |
| C3 | `not-substitutable` vs *absent* vs *unreachable* — **three answers, never one** (§3.4) |
| C4 | an artifact admitted on a foreign cache signature presented as **Lane A** — non-conformant (§3.1) |
| C5 | an executable flag surviving `entities → NAR → entities` — **round-trips**; dropping it is non-conformant (§4.1) |
| C6 | a gitlink raised into a NAR — **refused or reported per item**; an executable file and a symlink — **carried** (§5) |
| C7 | ⭐ two implementations lowering one subgraph for a foreign fixed-output consumer produce **byte-identical** output (§4.3) |
| C8 | an upload into a foreign cache where the existing entry differs — **refused**, never overwritten (§3.7) |
| C9 | ⭐ **the sibling store added with no second lowering** — a descriptor and a key set only (§7) |
| C10 | a rule in a deployment that **requires** an experimental foreign feature — non-conformant (§6) |
| C11 | ⭐ an imported store object's **reference set** presented as a derived closure — non-conformant; recorded as the foreign store's claim with its cache and observation time, and never counted as a witness — conformant (§4.1a) `[Am. 1]` |
| C12 | ⭐⭐ a **fixed-output** object fetched against a digest obtained **independently** — a walk ends at it as a **source**, its observation naming where the digest came from; the **same** object with its digest taken from **the serving cache** — a **declared external root**, and treating it otherwise is non-conformant (§3.1a) `[Am. 2]` |
| C13 | a source tree served to a reader and presented as **history or a repository** — non-conformant (§3.1b) `[Am. 2]` |
| C14 | ⭐ NAR → software tree → NAR reproduces the NAR hash, for a fixture with an executable file, a symlink, an empty directory and a single-file root (§4.1) |
| C15 | the NAR-hash correspondence for an imported object **recomputed** from its entries matches, and the foreign cache's signature verifies against it (§3.6) |
| C16 | ⭐ two implementations holding one software tree compute **one fixed-output digest** for it, and a foreign build pinning that digest accepts either's bytes (§4.3) |
| C17 | two caches answering for one store path with two NAR hashes: **two observation records**, neither overwritten (§3.5) |
| C18 | ⭐ a cache's signature re-checked from an observation: the fingerprint rebuilt from the retained store path and references and the NAR hash and size recomputed from the entries, and it verifies; with the references dropped it cannot be checked (§3.6) |
| C19 | a derivation with three outputs: three records, each with its `output`, and no disagreement among them (§4.2) |
| C20 | a fixed-output source verified on arrival against an independent digest, from a cache whose key is not trusted: accepted, a source (§3.1a) |
| C21 | a substituted build output nobody here built: no build record, a declared external root, its cache signature on the observation and counted nowhere (§3.1) |
| C22 | a reader holding a build record's `request.hash` finds the retained request at `bridge/nix/requests/{request_hash_hex}` on a SHA-384-home bridge peer (§3.3) |
| C23 | an egress of a source tree: a NAR, its fixed-output store path, no references; an egress asked for an object with references refuses (§5) |
| C24 | a version binding `d → directory` and `d/g` serializes to the NAR, and the NAR hash, of the tree with only `d/g` (§4.3) |

⛔ **Not ratifiable on prose.** C2, C7 and C9 are the three prose cannot settle. **The honest state of this
draft is: authored; not yet exercised** — and C9 is the one that decides whether the abstraction is real or
merely tidy.

## §10 Out of DRAFT 1, deliberately

- **Driving a foreign evaluator.** §1. A bridge that evaluates is not a pair of pure functions.
- **The recipe as OUR request form** (`SC-10`) — §4.2 retains the foreign one; **ours is unspecified**, and
  model §4.5 says what that costs: walkable and attested, never re-derivable end to end.
- **Remote builders, cross-compilation, emulation, builder selection.** Scheduling. Not a bridge.
  ⚠ **One fact that is nonetheless normative for the record shape:** the platform is part of every
  request, so **an aarch64 result and an x86_64 result are two different requests by design** — what is
  comparable across platforms is the source and the request, **never the bytes**. ⇒ §4.2: the request
  carries the platform it names, `target` the platform the output is for, and two `target`s are two artifacts
  (`PROPOSAL-EXTENSION-PACKAGE` §2.5), never a reproducibility result.
- **Image and container emission.** It is a *different* substrate with its own content-addressed names, and
  it deserves its own bridge rather than a corner of this one. **Named as the next candidate, not drafted.**
- **Trust policy for foreign cache keys.** Configured; a deployment concern.

### Open questions — for whoever builds against this

| # | question | settled by |
|---|---|---|
| N1 | **[Am. 3: stated for the native case in §12-A3; the cross-build `target` stays open]** ⭐ **The Nix request format's statement** (`PROPOSAL-EXTENSION-PACKAGE` §2.2), which this document owes as the one introducing the format: the `format` string; the byte form hashed (the `.drv` file, or another rendering of the same derivation); and how `target` is taken, since a derivation's own platform field names where it builds, and a cross build's output platform may not be a field at all. **Until it is stated, Nix records are outside the key** | a browser builder and a native builder running one derivation and comparing `request.hash` and `target` |
| N2 | **Egress naming and signing.** The fixed-output path depends on a name and a store directory, which nothing here pins, so two egress peers may serve one tree at two paths; and a Nix client checks a signature against its configured key kind, which a peer of another key type cannot produce. What the egress descriptor carries, and which key signs | the first foreign client fetching from an egress peer |
| N3 | **A sibling store** (§7's Guix test) under `bridge/nix/`, or its own document and namespace, since the model makes `<substrate>` the technology's own name? | the first sibling store bridged |

## §11 What this does not establish

- **No implementation exists**, and no artifact has been consumed into a chain.
- **The experimental-feature plumbing claims (§6) are single-source.**
- **The sibling store's byte-level serialization equivalence (§7) is explicitly not established.**
- **Nothing about any sibling repository's build state**, and no work order on any seat.

## §12-A3 Amendment 3 — 2026-12-05, from a builder's measurements `[Am. 3]`

**Read over the body.** From `entity-apps`' measured asks (`ROUTING-2026-12-05-b-entity-system-architecture-ten-build-layer-asks-from-measurement-the-sandbox-bool-is-a-determinism-regime-and-make-verify-manufactures-its-own-difference`).
**Rests on:** `PROPOSAL-EXTENSION-PACKAGE` §2.2 (a format is stated by the document that introduces it) and its
Amendment 1 (effective `sandbox`; one relation; one pinned request) · this draft's §3.5, §3.1a, §8.

**A3-1 An observation of a build run here carries the run's effective isolation.** (BH-7/8) §3.5's `observation`
gains `? sandbox: bool`, present when `source` is a build this peer ran, and derived as PACKAGE A1-1 requires: by
observation, never from configuration. **[MUST]** Two such observations of one path with two NAR hashes are a
**finding about the path** (C2) only when both ran with `sandbox: true`. Otherwise both are held, and the difference is
recorded as the regime's, not the path's: an unsandboxed rebuild was measured producing three NAR hashes for one
`.drv` and one output path. Observations answered by a cache are unchanged: they are the cache's claims, and C17 stands.

**A3-2 N1, stated for the native case.** (BH-5) The Nix request format's statement, which PACKAGE §2.2 requires of
this document:

| | |
|---|---|
| `format` | **`"nix-derivation"`** |
| the bytes hashed | **the `.drv` file exactly as the store holds it** (the `Derive(…)` text). Its store path is computed over these bytes and their references, so two builders holding one `.drv` path hold one byte string |
| `target` | **the derivation's `system` field, for a build that is not a cross build.** A cross build's output platform is not a field of the derivation. **That half of N1 stays open** |

- **The request boundary is the derivation, as measured.** A package-name list in an expression is resolved into a
  derivation by evaluation. That is the step before the request (PACKAGE A1-4), and the list cannot say what the
  derivation can: `libsodium.overrideAttrs (o: { dontDisableStatic = true; })` was needed for a deterministic
  fixture.
- **A Guix derivation is the same syntax and a different format** (`"guix-derivation"`, stated by whichever document
  introduces it). Its store prefix, output-path hashing and fetcher differ, so **one syntax is not one request**, and
  across formats there is no key (PACKAGE §2.5). This is why §7's sibling-store test needs a descriptor and not a
  second lowering: the format is named twice, and the code is shared.
- **Not exercised by two builders.** One builder measured a stable `.drv` across runs. N1's own settlement test, two
  builders comparing `request.hash`, has not run.

**A3-3 `entity-builds` is the seam, and each item `entity-apps` listed already has a home.** (BH-11)

| the seam declares | where it lives |
|---|---|
| store root | the observation's `store_dir` (§3.5) |
| build-system identity, by content | `environment.engine`, and the toolchain as inputs by tree name (PACKAGE §2, §2.5) |
| determinism regime | effective `sandbox` (PACKAGE A1-1) plus the toolchain's names |
| the crossing: method, hash, name | the observation: `fixed_output.hash` in the store's spelling, which carries the hashing method, `nar_hash`, and `store_path` |
| the declared expected content | `fixed_output.hash` from a source other than the serving cache, with `from` (§3.1a) |
| which equivalence relation | one relation only: `attested` equality (PACKAGE A1-2) |

**A crossing costs no hermeticity, and this matches PACKAGE §3.2.** The crossing is a store operation before the
run, so the input is named from bytes held, and an isolated build that could not see the host mount still consumed
it. *Measured once: one builder consuming another's output, and a trivial static C consumer.* Not two builders, and
not the Go build that is the counterexample.

**Confirmed, no change:** §3.6's two digests, where a tar's sha256 differed and the NAR sha256 was identical for one
tree; and §3.1a's verify-on-arrival, which went red both ways (wrong bytes, wrong hash), with re-entry by content and no
build.

## §12 What DRAFT 4 changed, and why

| finding | DRAFT 4 |
|---|---|
| ⛔ **a substituted artifact was "Lane B, witness 1" here and a declared external root in §8 and the model**, and the computed count for it is 0 | a declared external root; the signature is evidence on the observation, never a witness (§3.1, §3.1a, §4.1a) |
| ⛔ **MUSTs on a record to carry a lane and a digest's provenance, with no field** | the lane is the walker's; the digest's provenance is the observation's `fixed_output` |
| `{drv_hex}` was home-format, so a reader holding a record's `request.hash` could not construct it | `{request_hash_hex}`, derive-to-meet |
| the request was retained "when an artifact is consumed", which a substituted artifact cannot satisfy | when a peer runs or holds the derivation |
| egress stated references from build-time inputs and named no store path | egress is reference-free objects at their fixed-output path; general egress open |
| `system/emit/`; the fingerprint's references are full paths, the narinfo's base names | `bridge/nix/emit:produce`; `store_dir` on the observation |

## §12a What DRAFT 3 changed, and why

| finding | DRAFT 3 |
|---|---|
| ⛔ **§8 still named a stage input by its NAR hash** | by its tree name, the foreign names found from it (§8) |
| ⛔ **a cache's signature was said to be over the NAR hash** — it is over a fingerprint: store path, NAR hash, size, references | §3.6: the observation keeps path and references verbatim, and a signature is re-checked by rebuilding the fingerprint. C18 |
| one store path was held as one binding although several caches may answer for it differently | §3.5: one observation record each, at `observations/{store_path_hash}/…`. C17 |
| §3.1a called a fixed-output fetch *"Mechanism A, exactly"* — Mechanism A fetches by our content hash; this fetches by store path against a foreign digest | restated as verify-on-arrival against an independent digest, the trust shape SUBSTITUTE rests on. C20 |
| every hash's disposition was unstated | §3.3 |
| multi-output derivations; where the platform goes | §4.2: one record per output; the platform the derivation names is in the request, `target` what the output is for, `environment.system` where it ran. C19 |
| correspondences had no kind or recomputability | §3.6's table, per the bridge model DRAFT 2 |
| the NAR lowering table lived in the tree model's document | §4.1 |

## §12b What DRAFT 2 changed, and why

| change | why |
|---|---|
| **§4.1: a NAR lowers to software-tree entries**; the executable flag's home is `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` | DRAFT 1 asked the tree or repository layer for it; that convention answers |
| **§3.6: `build_inputs` cite the tree name**; the NAR hash and store path are correspondences, the NAR one recomputable | the build record names inputs by entity name only (`PROPOSAL-EXTENSION-PACKAGE` §3); DRAFT 1 put a foreign name in an input position |
| **§4.2: the retained derivation is named in the build record's `request`**; the toolchain is an input, the evaluator the runner | DRAFT 1 named a `build_recipe` field PACKAGE no longer has |
| **§4.3: the canonical serialization of a software tree is its NAR**, so the fixed-output digest is computable by anyone holding the tree | the open dependency of the graft, closed for software trees |
| **§5: only a gitlink is lossy on egress** | modes are carried by the entries |
| C1, C6 revised; C14–C16 | each changed rule has a check |
