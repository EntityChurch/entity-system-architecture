# PROPOSAL — the bridge pair, the correspondence record, and a chain that binds an artifact to its history across substrates

**Status:** DRAFT 3 — 2026-12-04 (DRAFT 2 the same day; DRAFT 1 2026-11-28; what changed: §11). **The generalization both bridge drafts
instantiate.** It folds when two bridges and one multi-stage pipeline have been built against it. **DRAFT 2 brings it
to the record it chains** (`PROPOSAL-EXTENSION-PACKAGE` DRAFT 4) **and the trees it names**
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` DRAFT 6), both L5 conventions the bridges rest on.
**Amendment (namespace) — 2026-12-05:** ⛔ **read every `bridge/…` tree path below as `ext/…`** — `bridge/<technology>/`
is now `ext/<technology>/` (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a), with the same rules: bookkeeping only, one
owner per segment, the next segment a technology and never a peer. The body is re-spelled at the next numbered draft.
The target directory is `specs/extra-extensions/` (`SYSTEM-ARCHITECTURE` §13.1 *Extra extensions*); a bridge is one kind
there.
**Amendment 4 — 2026-12-04:** contradictions with the drafts that rest on this one, each corrected to the
narrower text. §3.2–§3.2a and C14: a raise is reference-free until a runtime reference set is declared (the Nix
bridge's egress), never references from `build_inputs`. §4.2's lockfile instance, §5b.1, C12–C13: an entry is cited by
its unpacked tree name and its integrity digest is the independent digest that makes it a source, never an input name.
§1.2 and §5 hop 6: an image archive is a one-file software tree, as the build record attests it. §4.4a and Terms: the
count is per convergence key, with no default; which key an edge carries is open (§9).
Two more, the same way: C4 ends a walk at an unattested intermediate as a **declared** external root, as §4.3 defines
it; §1.2 names a retained request by its `request.hash`, derive-to-meet, as the build record carries it. §9 gains two open
questions for whoever builds a walker: the source/input partition, and how a lane is computed.
**Amendment 3 — 2026-12-04:** the software tree and the build record are L5 conventions again (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1a); placement and namespace wording only.
**Amendment 2 — 2026-11-29:** §5b (⭐⭐ **the admission criterion — closure of inputs — which this
document lacked entirely**, with its three rungs), §3.2 (**the reverse direction: raise a closure as
declared-digest objects**), §3.2a (the inbound/outbound reference asymmetry), `C13`, `C14`. From
`exploration EXPLORATION-A-SUBSTRATE-IS-GRAFTABLE-WHEN-IT-CAN-CLOSURE-ITS-INPUTS-AND-A-SOURCE-CACHE-IS-A-TRANSPORT-NOT-AN-AUTHORITY`
(`SC-41`, `SC-43`, `SC-44`).
**Amendment 1 — 2026-11-29:** §4.4a (the witness count) and §4.2's lockfile instance, from
`review REVIEW-2026-11-29-THE-BUILD-SYSTEM-BRIEF-MAPPED-EIGHT-PARTS-ARE-ALREADY-SPECIFIED-AND-SIX-FINDINGS-BITE`
(`F-1`, `F-5`; `SC-35`, `SC-38`). **A DRAFT's language is refined by amendment, never by a spec revision.**

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever authors a bridge, whoever runs a build pipeline, whoever has to answer *"where did
this artifact come from?"*
**Tier:** extra extensions, the bridge kind (`specs/extra-extensions/`). **It defines one record shape and one convention-dispatch surface**; everything else is
a rule over mechanisms that already exist.

**Proposes:** a new `specs/extra-extensions/BRIDGE-MODEL.md`, plus the egress convention surface named in
§3. ⚠ **Not an umbrella bridge extension** — `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §2 rejects one and this
proposal agrees: **what the family shares is knowledge and two records, not a runtime.**

**Why it exists, in one sentence.** `entity-repo` and `entity-builds` are first-class, our builds run
containers on top of foreign package artifacts, and **nothing in the corpus says how an artifact at the end
of a multi-substrate pipeline is bound to the source at the beginning** — the field's own standard for that
question is best-effort and explicitly does not chain (§7).

**Rests on:**
the ecosystem's **interchangeable-bridge-substrates design** (internal, not published — the lowering/raising pair, the lossiness lattice, lanes per edge, and the two items it records as owed here: an egress convention and a refuse-or-report rule) — **this proposal discharges both** · `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §1–§6 (the three layers, the seven questions, the
hazards) · `review REVIEW-2026-11-28-A-GIT-CLONE-OFF-A-CDN-IS-TWO-STATIC-MECHANISMS-THE-NIX-GRAFT-POINT-IS-A-SHA1-AND-A-GIT-READER-IS-A-SEPARATE-CONSUMER`
(`SC-21`…`SC-27`, `PA-16`).

**Depends on (each authoritative for its own rules):** `PROPOSAL-EXTENSION-PACKAGE` §2–§3 (the
`build-provenance` record, one per output; §2.4 the witness count; §2.5 the convergence key; §3 inputs) ·
`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2, §2.3, §3.2 (bundle names, held bundles, a lossless production) · `EXTENSION-ATTESTATION` (the signed-claim primitive) ·
`EXTENSION-SUBSTITUTE` §6 (convention dispatch, and the MUST-NOT-tighten ruling §3 mirrors) · §7.1
(Mechanism A) · `EXTENSION-CONTENT` (chunking and dedup) · `EXTENSION-REVISION` §2.1 (what a version entry
is) · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1 (the `bridge/` prefix, decided in §1.3).

**Configuration space:** adds one choice a peer makes — **which emit conventions are installed** — of the
same kind and shape as `EXTENSION-SUBSTITUTE` §6's `substitute_type` set. A header line is owed on fold.

**Terms:** foreign identity — a name a substrate outside this system gives to bytes or to a request
**Terms:** correspondence — a signed record that one foreign identity and one entity name denote the same thing; §1.2
**Terms:** lowering — foreign bytes → entities (ingress). **Raising** — entities → foreign bytes (egress)
**Terms:** stage — one hop of a pipeline: inputs named by content, one request, outputs named by content
**Terms:** chain — the DAG of stage records reachable from an artifact; §4
**Terms:** lane — A: re-derivable by the receiver · B: accepted on a signature. Per edge, and per path; §4.4
**Terms:** witness count — how many distinct parties hold an agreeing build record over one output, under one convergence key; defined in
`PROPOSAL-EXTENSION-PACKAGE` §2.4, used by the chain in §4.4a

---

## §0 What this is, and what it deliberately is not

**It is two records and one rule.**

| | |
|---|---|
| the **correspondence record** (§1.2) | one foreign identity ↔ one entity name, signed. The only new type |
| the **stage record** (§4.1) | `PROPOSAL-EXTENSION-PACKAGE`'s `build-provenance` attestation, **used per hop instead of per release** — no new type, one new obligation |
| the **rule** (§4.3) | **every hop's output is content-named and attested before the next hop consumes it.** That is what makes the chain walkable, and it is the whole of the "complete pipeline" question |

**It is not a build system, a scheduler, or a recipe language.** It says what records a pipeline leaves
behind so that an artifact can be bound to its history. **Who runs the build, in what order, with what
cache, is out of scope and stays out.**

⛔ **It is not an umbrella extension** (§2 of the bridge guide). The two bridge drafts are separate
specifications with separate conformance sections; what they share is this document.

## §1 What every bridge is, and the one piece that was missing

### 1.1 The pair — adopted unchanged

**A bridge is a pair of pure functions over a foreign identity type** — `lowering: foreign bytes →
entities`, `raising: entities → foreign bytes` — with the impure part isolated to the fetch, which
`EXTENSION-SUBSTITUTE` §6's convention dispatch already owns. **This is the bridge-substrates design
§5 and this proposal adopts it without amendment**, including its three consequences: a lowering can be a
COMPUTE expression and therefore content-addressed; two peers can agree on a lowering by **re-derivation**
rather than by trusting an implementation; and adding a substrate becomes publishing an object.

⚠ **Its own falsifier stands:** *"if a lowering turns out not to be pure"* — if a real substrate needs a
tree read or a dispatch mid-transform, the three consequences collapse. **Nobody has tried it. Both bridge
drafts are written so that the pair's purity is a property to be tested, not an assumption their records
depend on.**

### 1.2 ⭐⭐ The correspondence record — the piece that was missing

**A bridge's seventh question is *hash-identity translation*** (bridge guide §4.7): a foreign identifier is
not a content hash, so **state the mapping, and state what happens when the foreign system changes the
bytes under a stable identifier.** The corpus has never had a shape for that answer, and every bridge would
otherwise invent one.

```cddl
correspondence = {
  type: "bridge/<substrate>/correspondence",   ; each bridge's own type, this shape
  data: {
    substrate:   tstr,            ; "git" | "nix" | "oci" | … — the bridge that owns the spelling
    foreign:     tstr,            ; the foreign identity, in the substrate's OWN spelling, verbatim
    foreign_kind: tstr,           ; what KIND of foreign thing (a tree, a commit, a store path, a layer)
    entity:      hash,            ; the entity name for the same bytes
    entity_kind: tstr,            ; "file-bundle" | "version" | "content" | "attestation" (below)
    recomputable: bool,           ; REQUIRED — whether `foreign` can be recomputed from `entity` (below)
    ? lowering:  hash,            ; the lowering object this was produced by, when there is one (§1.1)
    ? observed:  uint,            ; when the foreign side was read
    ? mutable:   bool,            ; TRUE when the foreign identity is not content-derived (§1.4)
  }
}
```

**[MUST]** A correspondence is signed by the peer that **computed** it, at the invariant pointer, and
**[MUST NOT]** be treated as a statement by anyone else — including whoever served it.

**[MUST] `entity_kind` names which of our names `entity` is**, because one foreign object can correspond to two of
them and they must not collapse:

| `entity_kind` | `entity` is | disposition (`SPECIFICATION-FORMAT` §8.4.6) |
|---|---|---|
| `file-bundle` | a bundle name (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2), one entry's hash for a one-file bundle | derive-to-meet: floor |
| `version` | a `system/revision/entry` — the history's name, which depends on deletion history | hold-and-fetch |
| `content` | a bare blob: bytes that are never a file's — a git blob, a retained request. *An image archive is a file, so it is a one-file `file-bundle`* | hold-and-fetch; **a retained request's `entity` is its `request.hash`** (`PROPOSAL-EXTENSION-PACKAGE` §2.2): derive-to-meet, floor, so a reader holding a build record finds it |
| `attestation` | a build record (`PROPOSAL-EXTENSION-PACKAGE` §2) | hold-and-fetch |

*A git commit corresponds to a `version`; its tree to a `file-bundle`. DRAFT 1's `tree-root` could not tell the two
apart, and they differ for any version with deletions in its history.*

**[MUST] `recomputable` is true only when a party holding the entity side can compute `foreign` from it alone**: a tree
whose lowering was **lossless** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §3.2) against a foreign tree identity (a git tree
id, a NAR hash) — **or a foreign content id that is a function of bytes we hold** (a git blob id over a blob's bytes).
A consumer **[MAY]** then check the correspondence by recomputing rather than trust its signer. **Every other
correspondence is false** — a lossy lowering, a commit or tag (signed, metadata-bearing), a store path — and is
checkable only against the foreign bytes the bridge retained, which each bridge's own retention rule covers. *A foreign
object whose bytes we hold only inside an entry — a git blob that is a link's target — gets no correspondence: it is
reached through its tree's.*

**[MUST]** Each bridge defines its correspondence type as `bridge/<substrate>/correspondence`, with this shape: the
`bridge/` prefix is shared by every bridge, and one segment has one owner (`SPECIFICATION-FORMAT` §8.4.4).

**[MUST] A correspondence is found from our name.** A bridge binds each one at
**`bridge/<substrate>/correspondence/{entity_hex}/{correspondence_hex}`**. `{entity_hex}` has `entity`'s disposition
above; `{correspondence_hex}` is hold-and-fetch. *The build record carries no foreign name
(`PROPOSAL-EXTENSION-PACKAGE` §2), so this lookup is the join between a chain and a foreign system's records.* **The
path is on the bridge's peer**: a walker asks the peer it obtained the input from, or a bridge peer it already knows;
finding bridges is discovery, not this model's.

**[MUST]** `foreign` is carried **verbatim, in the foreign system's own spelling.** No normalization, no
re-encoding into our hash format, no stripping a prefix. ⛔ **A translated foreign name cannot be checked
against the foreign system**, which is the only thing it is for.

⇒ **Three questions it answers that nothing else does:** *is this the same tree as that one?* across two
substrates · *what did the foreign system call what we hold?* for a consumer who only has the foreign name ·
and **the chain's join in §4**.

### 1.3 ⛔ The namespace, DECIDED: `bridge/<substrate>/…`

`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.1 says a bridge author finds **three plausible prefixes and no
rule**, and that **the first bridge specification authored decides it.** Two are authored together with
this proposal, so it is decided here, from the reserved meaning rather than from precedent:

**[MUST]** Bridge state lives under **`bridge/<substrate>/…`**, and **`<substrate>` is the technology's own
name**, lowercase.

**Why, in order:**

1. `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1 reserves `bridge/` for exactly this subject —
   *"External system connections **reached across a boundary** — version control, mail, a package store, a
   third-party web origin. **Reserved; no occupants yet.**"* **Git and a package store are two of the four
   examples named.** A reserved prefix whose declared subject keeps landing elsewhere **loses its subject
   with nothing noticing**, which is the failure §6.1 of the bridge guide describes.
2. `host/` is the prefix for what we **stand on** (filesystem, processes); `bridge/` is what we **reach
   across** (bridge guide §6.2). **Git and Nix are reached across. The distinction is already encoded in
   the two prefixes and this honours it.**
3. ⇒ **`app/bridge/git` — the spelling in `EXTENSION-REVISION` §10.2's sketch — is SUPERSEDED**, and that
   section's own text says it would be: *"the `app/bridge/` prefix used below is this sketch's own and is
   NOT settled."* **A bridge is not an application.**
4. ⇒ **`system/bridge/…` is NOT adopted** for reached-across bridges, and this is the one place the
   decision overrides existing corpus spelling: the forward references to a web bridge spell it.
   **Rationale: `system/` is protocol infrastructure every peer has; a reached-across bridge is an optional
   integration most peers do not install.** ⚠ **Those forward references now disagree with this decision
   and are a hygiene item owed on fold** — named here rather than left to be discovered.

### 1.4 ⛔ A mutable foreign identity is a different thing, and must say so

**[MUST]** `mutable: true` when the foreign identity is **not derived from the bytes** — a git branch name,
an OCI tag, a Nix channel, a URL.

**[MUST NOT]** A correspondence with `mutable: true` is used as an input name in a stage record (§4.2).
**[MUST]** It is resolved to a content-derived identity first, and **that** correspondence is what a stage
cites.

⇒ **This is the bridge guide's time-of-check/time-of-use hazard given a record shape**: a mutable foreign
name is a *lookup*, and a lookup recorded as an identity is the wrong-success this rule exists to prevent.

## §2 ⭐ The two-digest rule — and the container world already agrees

**[MUST]** A bridge that serializes an entity subgraph for a foreign consumer records **two** names: the
**entity name** (a bundle name, or a content hash for bytes that are not a tree — what this system keys on) and the **serialization digest**
(what the foreign system pins). **[MUST NOT]** Either stand in for the other.

**Why it is not bookkeeping.** An archive's hash names **one serialization**, not a tree: change one file
and the name moves wholesale, every byte re-ships, and two versions sharing almost all their content
**share nothing in the foreign store** — against `tree = path → hash` and content-store dedup. Yet the
foreign tool cannot be handed a tree root; it pins what it can hash. **Both are true at once, so both are
recorded.**

⭐ **The OCI image specification arrived at the same distinction independently, and warns about it in the
same breath:**

> *"A layer DiffID is the digest over the layer's **uncompressed** tar archive… **NOTE: Do not confuse
> DiffIDs with layer digests**, often referenced in the manifest, which are digests over **compressed or
> uncompressed** content."* — and *"Layers **SHOULD** be packed and unpacked reproducibly to avoid changing
> the layer DiffID."*

⇒ **Two independent systems carry two digests per artifact for the same reason, and the second one's rule
about keeping the serialization stable is a SHOULD.** ⛔ **Ours is a MUST, and that is the difference §4.3
turns into a checkable property:**

**[MUST]** Any serialization a bridge emits for naming purposes is **canonical** — the same entity subgraph
produces **byte-identical** output across implementations and across time. **[MUST NOT]** A bridge claim a
serialization digest as a name for a subgraph it cannot re-serialize identically.

⚠ **This is the open generalization of `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0–§6.1** (closure-complete,
canonical-encoding-only, with a two-publisher reproducible-publish check) **from a site root to any
subgraph root. The constraint is already written and gated for one case; this says it is the general rule.**

## §3 The egress convention — `bridge/<substrate>/emit:produce`

`EXTENSION-SUBSTITUTE` answers *given an identity, get the bytes.* **Nothing answers the mirror**, and
that design §4 records that gap with the fix already named. **Its §10 defers
it to arch "once there are two consumers." There are now two** — a git surface and a package-store
surface — **so this discharges it.**

**[MUST]** Each emit target is a **separately-installed bridge** registering a handler at
`bridge/<substrate>/emit:produce`, in its own namespace. *DRAFTs 1–2 put it under `system/emit/`, which no specification
owns and which §1.3's own reason 4 rules out for a reached-across integration.* Dispatch is ordinary handler-URI dispatch: **installing a convention makes
its emitter discoverable, uninstalling makes it unavailable, and there is no new registry surface.**

**[MUST]** The target descriptor is **OPAQUE** (`primitive/any?`). **[MUST NOT]** The substrate pin it to a
single concrete shape. **An implementation that tightens the descriptor to one target type is
non-conformant**, for the same reason `EXTENSION-SUBSTITUTE` §2.2 gives on the ingress side: it forecloses
every other convention. ⇒ **the symmetry is the point** — ingress already has this rule, and an egress
without it is the naive design the ingress side was explicitly built to avoid.

### 3.1 **[MUST]** Refuse or report — never drop

that design §6 records the lossiness lattice and leaves the rule owed. It is
stated here:

**[MUST]** An emitter asked to raise something the target cannot carry **refuses**, or **emits with a
declared, enumerated loss**. **[MUST NOT]** It silently drop the unrepresentable part.

**[MUST]** A declared loss is **enumerated per item**, not summarized — *which* entries lost *which*
property. A count is not a report.

**The worked instance, from that document:** git trees carry `100644`, `100755`, `120000`, `40000` and
`160000` gitlinks, plus legacy spellings (`100664`); a NAR node carries **one executable bit and has no analog for a
submodule pointer**. Our entries carry git's canonical set and NAR's exactly (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2).
⇒ `git → entities` loses only a non-canonical spelling (reported, the original retained) and has nowhere to put a
gitlink, while `entities → NAR → entities` round-trips exactly. **An emitter meeting a gitlink has one correct behaviour
and it is not best-effort.**

### 3.2 ⭐ The reverse direction — handing a closure BACK `[Am. 2]`

**The obstacle is specific and it is not the serialization.** Where a foreign store derives an output's
name from the **request** that produced it, our artifact has no natural name there: we did not perform
that request, and the bytes do not determine the name.

⇒ ⭐ **The declared-digest form is the escape, and it is §5's source mechanism run backwards.** An object
presented **with its digest declared** is a first-class citizen of such a store — that is what the form
*is*. **[MUST]** A bridge raising a closure present each artifact as a **declared-digest object**
carrying its canonical serialization (§2) and our signature (§3).

⚠ **Its reference set is open.** A foreign store's references are an object's **runtime** closure; `build_inputs`
(§4.2) is the build-time set, and nothing here declares a runtime one. **[MUST]** Until something does, a raise is
**reference-free**: an object with references is refused (§3.1). The Nix bridge's egress (§5 there) is the instance.

- ⭐ **[MUST NOT]** This wait on an experimental foreign feature. Declared-digest objects are
  long-standing; a content-addressed output mode would make the fit tidier and **nothing here depends on
  it.**
- ⛔ **[MUST]** The claim be *"here is a closure you can CHECK"*, and **[MUST NOT]** be *"here is a build
  you can REPRODUCE"*: **what crosses is the closure, not the request**, because our request form is not
  expressed in the foreign language (§4.5).

**[MUST]** A round-trip claim state the asymmetry of §3.2a rather than implying equivalence.

### 3.2a ⚠ The reference set is derived outbound and ACCEPTED inbound `[Am. 2]`

**[MUST]** A round trip **not** report its two directions as equivalent. Outbound, we state **no** references until a
runtime reference set is declared (§3.2). Inbound, a foreign object's reference set was discovered by the
foreign system **scanning bytes for its inputs' names**: a measurement we cannot repeat, since what the
embedded strings spell are names we may not cite (§1.4).
⇒ **The serialization round-trips exactly; the CLOSURE does not**: inbound it is accepted, outbound it is not yet stated.

## §4 ⭐⭐ The chain — what binds an artifact to its history

**This is the section the whole proposal is for.** A pipeline is **not** one build; it is a sequence of
stages across different substrates, and the question *"what source produced this artifact?"* is answered by
a walk, not by a field.

### 4.1 A stage is a `build-provenance` attestation, used per hop

**[MUST]** Each stage emits one `build-provenance` attestation (`PROPOSAL-EXTENSION-PACKAGE` §2) **per output**,
carrying `output`, `source_ref`, `build_inputs`, `request`, `target` and `environment`.

⇒ **No new type.** The only change is **when** one is minted: **per hop, not per release.** A release-level
attestation over a final artifact, with the intermediate stages unrecorded, is a claim with a gap in the
middle — and the gap is invisible in the record.

### 4.2 **[MUST]** A stage names its inputs by THEIR entity names

**[MUST]** Every `build_inputs` entry is a **bundle name** (`PROPOSAL-EXTENSION-PACKAGE` §3), never a version entry,
whose hash depends on deletion history; the version **[MAY]** ride as provenance. **[MUST NOT]** A foreign identifier
appear in an input position.

**[MUST]** A bridge through which an input was obtained writes the correspondence for it (§1.2), found from the
input's name — **that is the join** between our chain and the foreign system's own records. The stage record itself
carries none.

⇒ ⭐ **This is the rule the whole design turns on, and it has now arrived from three directions:** an
imported commit id (`APP-CONVENTION-REPOS` §7), an exported one (a git egress), and a foreign build name
(Nix's store path). **One statement: a foreign name travels as correspondence, never as the chain's name.**
*(The imported commit id's case is a repository's; it is cited as an arrival, not as a dependency.)*
Stated once, here, generally — not patched per bridge.

> ⭐ **The worked instance a real pipeline hits first, and it is not a bridge `[Am. 1]`.** A
> **language-ecosystem lockfile** — npm, cargo, pip, go — is the fourth arrival of the same rule and the
> most likely place it gets broken, **because a lockfile LOOKS like a pin and is only sometimes one.**
> A vendoring step that resolves `name@version` against a registry carries, in an input position, **two
> identities not derived from the bytes**: the version string and the registry URL. **[MUST]** Both are
> `mutable: true` (§1.4) and **[MUST NOT]** be stage inputs.
> ⇒ **The content-derived evidence is already in the file:** the per-entry **integrity digests**
> (`sha512-…`, cargo's `checksum`, a go `h1:` sum). Each is a digest over a package archive, **not a
> bundle name**, so it is not cited as an input either. **[MUST]** The stage cites the **bundle name of the
> unpacked entry**; the integrity digest is the **independent digest** the entry's bytes were verified
> against on arrival, which makes it a **source** (§4.3), as the Nix bridge's fixed-output case is (§3.1a
> there). It rides beside the entry as a correspondence, never in the record; the version strings and
> registry URLs ride as correspondences, **verbatim.** ⛔ **[MUST]** A lockfile entry carrying **no**
> integrity digest be treated as a **declared external root** (§4.3) — **[MUST NOT]** a resolver's
> answer be recorded as a pin. **A hash of the vendored directory names one serialization of one
> resolution; it is not the inputs' names** (§2).

### 4.3 **[MUST]** No gap: every output is content-named and attested before the next hop consumes it

**[MUST]** A stage's output is named by content, and its attestation exists, **before** a subsequent stage
cites it as an input.

⇒ **A chain is then a DAG that can be WALKED**, and the walk is the answer:

```
  artifact  ──its attestation──▶  inputs  ──each input's attestation──▶  inputs  ──▶ … ──▶  a source tree
```

**[MUST]** The walk terminates at one of three things, and reports which:

| end | what it is |
|---|---|
| a **source** | a record's `source_ref`, a bundle name held where the reader can fetch it (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3), its version, where given, provenance; **or** a foreign object whose bytes were verified on arrival against a digest obtained independently of whoever served them (a fixed-output source, the Nix bridge §3.1a) |
| a **declared external root** | an input with no build record and no independent digest — **including one admitted on a foreign cache's signature**: that signature is evidence about the cache, kept on the bridge's observation, and **never a witness** (`PROPOSAL-EXTENSION-PACKAGE` §2.4 counts build records only, and §2.3 forbids minting one for a substitute) |
| an **undeclared external root** | the same, not reported as such — non-conformant | **[MUST NOT]** An unattested input be
silently indistinguishable from an attested one: **a chain with an undeclared external root is a chain
claiming more than it has.**

> ⛔ **The failure this forbids, stated plainly.** Every stage individually true, and the artifact still
> unbound to the source — because one hop in the middle named its input by a path, a tag, or a filename.
> **Each record passes review; the chain does not exist.** This is the cross-peer seam shape the corpus
> already carries, one layer up: *"every stage is attested"* and *"the artifact is bound to its source"* are
> one claim locally and two along a path.

### 4.4 **[MUST]** The claim is the weakest lane on the PATH, not on the edge

The bridge-substrates design states that **a build's lane is its weakest edge**, with
lanes per edge so that a Lane B input cannot be presented under a Lane A claim. **A multi-stage pipeline
generalizes it:**

**[MUST]** A chain's lane is the **weakest lane over every edge on every path** from the artifact to a
root. **[MUST]** The walker **computes** each edge's lane from the records the input has — its build records and their
count, its sources, the bridge's observations and correspondences — and states the result in its report; it never
reads a lane off a label. **[MUST NOT]** A record carry a lane: a build record states facts, and what they amount to is
the walker's judgment. **[MUST NOT]** A path containing one Lane B edge be presented as Lane A.

| edge | lane |
|---|---|
| entity → entity | **A both sides** — the derivation is expressed, re-derivable, attested |
| entity → Nix / Guix / OCI | **A for us, B for their consumer** — their tooling cannot evaluate our graph, so they receive a signature |
| git → entity | **B** — bytes this system did not evaluate, unless the git content is itself entity-native |

### 4.4a ⛔⭐⭐ Lane B is not one lane — it carries a witness count `[Am. 1]`

**Two lanes are not enough, and the gap is an equivalence collapse in §4.4 above.** An input accepted on
**one** builder's signature and an input accepted on **three independent builders agreeing on the same
output digest** are both "not re-derived by me" ⇒ **both Lane B, and §4.4 as written cannot tell them
apart.** ⛔ **They are one claim locally and two along a path:** the second degrades gracefully when a
single builder is compromised or simply wrong, and **the first has nothing behind it but one key.**

**[MUST]** A Lane B edge carries the output's **witness count**, defined in `PROPOSAL-EXTENSION-PACKAGE` §2.4:
distinct `attesting` parties with agreeing records under one convergence key, computed, never asserted, and a
disagreement under one key witnessing neither side.

**[MUST]** §4.4's weakest-edge rule then minimizes over **`(lane, witnesses)`**, not over `lane` alone:
a path's claim is Lane A only if every edge is A, and otherwise it is **Lane B at the LOWEST witness
count on any path.** **[MUST NOT]** A chain report a witness count higher than its weakest Lane B edge
carries.

⇒ **The count is the build record's** (`PROPOSAL-EXTENSION-PACKAGE` §2.4); **this section gives it a place in the
chain's algebra**, where otherwise it would be a per-artifact observation the chain discarded. That it is not a trust
decision, and that it is empirical rather than structural, are stated there. **[MUST NOT]** Any witness count be
presented as Lane A: **agreement is evidence that a build reproduces; it is never re-derivation by the receiver.**

### 4.5 What makes a chain re-derivable rather than merely recorded

**[MUST]** For a chain to be claimed re-derivable (Lane A end to end), **every** stage's request must be
expressed — not just its result. That is `SC-10`'s recipe-as-a-request, and it is **not yet specified**;
§9 lists it as the one piece this proposal depends on that does not exist.

⇒ **Until it does, the honest claim is: the chain is WALKABLE and each hop is ATTESTED; it is not
RE-DERIVABLE end to end.** Those are different claims and the record must not blur them.

## §5 The worked case — a container built on top of foreign package artifacts

**A container built on top of foreign package artifacts, with the binding point named at each hop and the weak links marked.**
Every row's mechanism was read first-hand; nothing here is built.

| # | hop | what names the output | binding point | state |
|---|---|---|---|---|
| 1 | our source | its **bundle name**, held (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3); the version entry as provenance | the revision DAG for history; the bundle name for the files. **This is the chain's root** | **drafted** |
| 2 | source → foreign-fetchable form | **two names** (§2): the tree root, **and** the serialization digest the package manager pins | a correspondence (§1.2) + the canonical-lowering MUST | ⛔ **the canonical lowering is OPEN** — the one blocker |
| 3 | a package build | its **store path**, plus the output's own content digest | ⛔ **weak: store paths are input-addressed by default** — the producing request, builder and platform are in the name, so **swapping a builder moves the name even when the bytes are identical** | foreign, understood |
| 4 | store objects → image layers | **one layer per store object**, each a **DiffID** = digest over the layer's **uncompressed tar** | ⭐ **1:1 and explicit** — the cleanest hop in the chain | foreign, shipping |
| 5 | layers → image | the **manifest digest**; config referenced **by digest**; `ChainID` is a recursive digest over the ordered layer stack | ⭐ **content-addressed sha256 throughout** | foreign, shipping |
| 6 | image → artifact | the image archive's **bundle name**: it is one file, so its `file` entry's hash (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2), as the build record attests it. *What the archive holds — a root file system — is not what is named* | the stage record (§4.1) + correspondence to the manifest digest | **ours, expressible today** |

⭐ **The finding that matters for planning: the container half is already sha256 content-addressed end to
end.** The OCI manifest spec's first stated goal is *"content-addressable images, by supporting an image
model where the image's configuration can be hashed to generate a unique ID for the image and its
components"*, `config` is referenced **by digest**, and layers are addressed twice (§2).
⇒ **OCI is a well-behaved bridge target.** **The weak links are hop 3 (input-addressing) and hop 2 (a
serialization), and the sha1 substrate is git — not the container.**

**And hops 4–5 are reproducible by construction when the generator cooperates**, which is checkable rather
than hopeful: the layer builder *"will attempt to create one layer per object in the Nix store"*, and the
reproducibility turns on two fields — a static creation date (*"this allows `buildImage` to produce
reproducible images"*, default `1970-01-01T00:00:01Z`) and a constant `mtime`, with the manual's own
caution that `"now"` means *"the generated image will not be reproducible anymore"* and that
*"using a non-constant date will cause built layers to have a different hash."*

⇒ **[MUST]** For an image hop, **the fields that decide reproducibility** — the creation date and mtime policy — are
part of the **request** (they decide the output, so `request.hash` covers them), and the builder **[MUST]** hold the
request it hashed. **A record whose request cannot be read cannot explain a digest mismatch**, which is the only
question anyone will ask of it.

## §5b ⭐⭐ The admission criterion — what makes a substrate graftable at all `[Am. 2]`

**This document had no membership test.** It said what a bridge *is* (§1.1) and what records a chain
leaves (§4), and left *"which foreign systems can participate"* to be decided per technology — which is
how a bridge collection with per-technology semantics gets built by accident.

> **[MUST]** A foreign substrate is admitted to this model exactly when it can **closure its inputs** —
> when, for any result it produces, it can state the **complete** set of inputs that result depended on,
> each named **by content.**

**Everything else is a parameter** and lives in the substrate's descriptor: hash spelling, path layout,
protocol, signing authority, and **whether its own output names are content-derived.** ⇒ ⭐ **the
criterion is what makes the semantics stable across technologies, and the descriptor is what makes a
technology cheap.**

**[MUST]** Both halves be checked, because each fails differently and **both failures pass review:**
drop *complete* and the walk silently omits a dependency; drop *content-named* and no later reader can
confirm an entry is the bytes the build consumed — **a label is a lookup whose answer may have changed**
(§1.4).

### 5b.1 **[MUST]** Three rungs, and the middle one is populated

| rung | the substrate can state | **[MUST]** treat it as |
|---|---|---|
| **full closure** | every input of a result, by content, completely | **a hop** — the walk continues through it |
| **per-entry closure** | a content digest per **named** input, while the **resolution** from name to entry is not itself closed | **a hop only for entries verified against their digest**, each cited by its bundle name (§4.2); the names ride as correspondence and **the resolution step is a declared external root** (§4.3) |
| **no closure** | inputs by label, path or version only | ⛔ **never a hop — always a declared external root** |

⇒ **This is what §4.2's lockfile instance is an instance OF** `[Am. 1]`: a language ecosystem is the
**per-entry** rung, and *"a pin per entry, not a pin as a whole"* is the rung's general statement.

⚠ **[MUST NOT]** Admission be confused with reproducibility. **A substrate that closures its inputs but
builds non-deterministically is still graftable**; what it lacks is independent confirmation, which
§4.4a records separately as a witness count. **Conflating the two excludes most of the field for the
wrong reason.**

⛔ **[MUST]** A version-control system **not** be admitted as a build substrate: it closures a *tree*
perfectly and has **no notion of a result's inputs.** ⇒ **it is a SOURCE substrate**, and the criterion
is what separates the two — not the fact that both are "foreign systems we bridge to."

## §6 ⭐ Four substrates, to test that the abstraction is not shaped like one of them

**The test, from that design §8: substrate *n+1* must be cheaper than
substrate *n*. If it is not, the mechanism is still tech-shaped whatever the spec says.**

| substrate | foreign identity | what it teaches the abstraction | cost under this model |
|---|---|---|---|
| **git** | commit / tree / blob **sha1**; refs are mutable | ⛔ **a foreign name that CANNOT be the chain's name** (sha1), and the lossiness lattice's hard case (gitlinks, mode bits) | correspondence + §3.1's refusal. **No new mechanism** |
| **nix** | store path (**input**-addressed), NAR hash, derivation hash; `git-hashing` can name a tree **as git does** | ⛔ **two naming modes for one artifact**, and `SC-9`'s rule: key the **request** and the **output content** separately, so it does not matter which mode the bridge reads | correspondence ×2 + a stage record. **No new mechanism** |
| **OCI** | manifest digest, layer digest, **DiffID**, `ChainID` — **all sha256, content-derived** | ⭐ **the well-behaved case**, and **independent confirmation of §2's two digests** | correspondence. **Cheapest of the four** |
| **Guix** | a Nix-derived store, NAR serialization, **its own identity spelling and signing authority** | ⭐ **the designed-in falsifier:** it should need **no second lowering** — only an identity spelling and an authority. **If Guix needs its own lowering, the Nix lowering was written against Nix instead of against NAR** | **should be near-zero. UNMEASURED** |

⚠ **Guix's NAR-byte-equivalence with Nix's is NOT established by this pass.** The shared daemon lineage and
the `nix-base32` hash spelling are documented and the inference is strong; **the byte-level claim was not
found stated anywhere and is not asserted here.** It is the cheap experiment that decides §6 and it needs
no ruling.

## §7 What the field has, and the one thing it does not

**Read first-hand this session, and this is the honest competitive statement:**

- ⛔⭐⭐ **SLSA provenance v1 does not chain.** `resolvedDependencies` is *"an unordered collection of
  artifacts needed at build time"* whose purpose is *"to facilitate recursive analysis of the software
  supply chain"* — and **completeness is *"best effort, at least through SLSA Build L3."*** The schema
  **does not address multi-step supply chains or chained provenance attestations.** ⇒ **the field's standard
  for the question this proposal answers is best-effort and single-hop.**
- **OCI already has a chain construct, one level down:** `ChainID(L₀) = DiffID(L₀)`,
  `ChainID(L₀|…|Lₙ) = Digest(ChainID(L₀|…|Lₙ₋₁) + " " + DiffID(Lₙ))` — **a Merkle chain over ordered
  application of changesets.** It binds an image's layers, not a build's history, **but it is the same
  shape**, and it is evidence that the shape is the natural answer rather than our invention.
- **Guix has the working two-builder comparison:** `guix challenge` *"compar[es] the build outputs of
  several independent builds of any given store item"* against multiple servers, reporting per-item hash
  mismatches and a file-level diff. ⇒ **the reproducibility test we describe is deployed somewhere, at
  scale, and its output shape is worth copying.**
- **Nix leaves provenance empty** — no official command emits an attestation (`PA-16`).

⇒ ⭐ **Our contribution is not a better attestation format. It is that the chain is STRUCTURAL rather than
best-effort**, because every hop's inputs are content names this system already holds, and §4.3 forbids the
gap that makes a chain unwalkable. **That is a claim we can be held to, and §8 is how.**

## §5a Realization — what each rule rests on

| § | rule | rests on |
|---|---|---|
| §1.2 | the correspondence record | `tree:put` at a declared namespace; `EXTENSION-ATTESTATION` for the signature; the invariant signature pointer |
| §1.3 | `bridge/<substrate>/…` | `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1's reservation |
| §1.2 | a correspondence found from our name; `recomputable` | `tree:put` at `bridge/<substrate>/correspondence/…`; `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §3.2 |
| §2 | two digests, canonical serialization | `EXTENSION-CONTENT` chunking; `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0–§6.1 generalized |
| §3 | `bridge/<substrate>/emit:produce` | ordinary handler-URI dispatch, exactly as `EXTENSION-SUBSTITUTE` §6 |
| §3.1 | refuse or report | the emitter's own refusal arm; no new mechanism |
| §4.1–§4.3 | the stage record and the walk | `PROPOSAL-EXTENSION-PACKAGE` §2–§3; `EXTENSION-ATTESTATION` |
| §4.4 | lanes per path | nothing mechanical — a stated claim, checked by C6 |
| §5 | the worked chain | each foreign hop's own specification, cited |

**Nothing above is at rung 7 of `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0.** §1.2 and §4.1 are **rung 4**
— *a record two hosts must agree on*; §3 is **rung 2** — dispatch at a declared surface; the rest are rung 1.

## §8 Conformance — what a check must discriminate

| # | check |
|---|---|
| C1 | a correspondence signed by the peer that computed it **vs** the same bytes under another peer's path — **the second is refused** |
| C2 | a `foreign` field carried **verbatim vs normalized** — a normalized one **cannot be checked against the foreign system** and is non-conformant |
| C3 | a correspondence with `mutable: true` used as a stage input — **refused** (§1.4) |
| C4 | ⭐ a chain whose every hop is attested **vs** one with an unattested intermediate — **the second ends at that intermediate as a declared external root**, reported as such; a report that presents it as attested is non-conformant (§4.3) |
| C5 | a chain terminating at a source **vs** at a **declared** external root **vs** at an undeclared one — three distinct answers, never two; an artifact admitted on a foreign cache's signature ends at a declared external root, a fixed-output source verified against an independent digest at a source |
| C6 | a path containing one Lane B edge presented as **Lane A** — non-conformant (§4.4) |
| C7 | ⭐ two implementations serializing one subgraph for a foreign target produce **byte-identical** output (§2) |
| C8 | an emitter asked to raise an unrepresentable item (a gitlink into a NAR) **refuses or reports per item** — a summarized loss is non-conformant (§3.1) |
| C9 | an implementation that tightens the emit descriptor to one target type — **non-conformant** (§3) |
| C10 | an image hop whose request, holding the fields that decide reproducibility, the builder cannot produce — cannot explain a mismatch, and is non-conformant (§5) |
| C11 | ⭐ **one** builder's attestation over an output **vs three** independent agreeing ones — **two distinct witness counts, never one Lane B verdict**; and a chain reporting a count above its weakest edge's is non-conformant (§4.4a) `[Am. 1]` |
| C12 | a lockfile entry **with** an integrity digest, cited by the bundle name of its unpacked entry and verified against that digest — **accepted, a source**; the same entry cited by the digest itself or by `name@version`, or an entry with no integrity digest cited as a pin — **refused** (§4.2) `[Am. 1]` |
| C13 | ⭐⭐ a substrate at each of the **three closure rungs** — full, per-entry, none — yields **three distinct treatments**: a hop · a hop only for digest-verified entries with the resolution as a root · never a hop. **Collapsing any two is non-conformant** (§5b.1) `[Am. 2]` |
| C14 | a closure raised into a foreign store and claimed **re-derivable there** — non-conformant; claimed **checkable** — conformant (§3.2); a raise asked for an object with references — **refused** (§3.2); and a round trip reporting its two reference directions as **equivalent** — non-conformant (§3.2a) `[Am. 2]` |
| C15 | ⭐ a correspondence over a lossless tree lowering says `recomputable: true` and a consumer recomputes the foreign id from the entries; one over a lowering that reported a drop, or over a commit, says `false` (§1.2) |
| C16 | a correspondence found from the entity name alone, at `bridge/<substrate>/correspondence/{entity_hex}/…` (§1.2) |
| C17 | one git commit with deletions in its history: a `version` correspondence and a `file-bundle` correspondence, with two different `entity` hashes, never one (§1.2) |
| C18 | a walker's report gives each edge's lane computed from the input's records; a record carrying a lane field is non-conformant (§4.4) |
| C19 | a git blob's correspondence is `content`, `recomputable: true`; a link-target blob has none (§1.2) |

⛔ **Not ratifiable on prose.** C4, C7 and C8 are the three that cannot be reviewed into correctness: each
is a claim about what bytes a mechanism produces or refuses. **The honest state of this draft is: authored;
not yet exercised.**

## §9 Out of DRAFT 1, and what it depends on that does not exist

- ⛔ **The recipe as a request** (`SC-10`) — **§4.5 depends on it and it is not specified.** Until it is, a
  chain is *walkable and attested*, never *re-derivable end to end*.
  ⚠ **One obligation on whoever specifies it, so it is not discovered later `[Am. 1]`:** a recipe key is
  a value **two parties compute from an agreed input in order to match**, which
  `SPECIFICATION-FORMAT` §8.4.6 classifies as **derive-to-meet — pinned to the ECFv1-SHA-256 floor, and
  never the authoring peer's home format** — and that section requires every hash a specification
  introduces to **state its disposition.** ⛔ **A recipe key left on a home format means two builders
  running different formats compute different keys for one build and silently never meet.** `SC-36`.
- ⛔ **Early cutoff, and it is a tension between two of our own drafted rules `[Am. 1]`.**
  `PROPOSAL-EXTENSION-PACKAGE` §8 requires a build cache key to *"cover the full declared closure +
  `environment` + a salt"* — **an input-addressed key, which forecloses early cutoff by
  construction**: an upstream recipe change moves it even when every output byte is identical.
  ⇒ **`SC-9`'s separation is the resolution** — the closure-covering key answers *"has this REQUEST been
  answered"* (and PACKAGE's actual target, *"cache nothing on unclear success"*, is untouched), while
  early cutoff needs the **request → output content** mapping with downstream stages keyed on the
  **output content.** **A correction owed to PACKAGE §8 on fold, not an edit to this document.** `SC-37`.
- ⛔ **The canonical lowering** — §2's MUST is the general form of a constraint that is locked for one case
  only. **Hop 2 of §5 is blocked on it**, and it is the single thing standing between this design and a
  demonstrable chain.
- **Whether a lowering is a COMPUTE expression** — that design's owed-items list, item 2,
  recorded as *"unowned, cheap"* and still untried. §1.1's three consequences rest on it.
- **The source/input partition in the walk.** The convergence key ignores which input is the source
  (`PROPOSAL-EXTENSION-PACKAGE` §2.5, P16), but §4.3 ends a walk at a *source* only through `source_ref`, so two records
  under one key can give two verdicts for one artifact. Make the walk partition-free (an input with no build record is a
  source if it is a held bundle name the reader can fetch or was verified against an independent digest, whichever field
  names it), or keep one input set and drop `source_ref`. Open until two builders partition one set differently.
- **How the walker computes a lane** (§4.4). No rule maps the records an input has to a lane; an entity-native input
  has no build record and so ends as a declared external root, which leaves Lane A unreachable while §4.5's request form
  is unspecified; a git source has a lane and no count. And *lane* means a toolchain in `PROPOSAL-EXTENSION-PACKAGE` §6
  and a per-edge property here. Open until a walker is built; a decision table from (records found, independent digest,
  entity-native) to (end, lane, count) is the likely shape.
- **Which records a Lane B edge is built from** when its output has records under more than one convergence key, and
  what a disputed key contributes. `PROPOSAL-EXTENSION-PACKAGE` §2.4 counts per key; §4.4a consumes one number per
  edge. Open until a walker meets an output built under two keys.
- **The Guix delta measurement** — §6's falsifier. Unmeasured.
- **Scheduling, caching, distributed build, builder selection.** Not this document, ever.
- **Mail, web and filesystem bridges.** The model is written to fit them; **no claim is made that it
  does** until one is authored against it.
- **A web bridge's resource contention with a web transport** — the bridge guide §7 flags it as
  unadjudicated. Untouched here.

## §10 What this does not establish

- **No bridge has been built against this.** Two drafts accompany it; neither is implemented.
- **No pipeline has been walked.** §5 is a mechanism table read from four specifications, not a run.
- **The foreign facts are pinned to documents, not to our experience of them:** the OCI image spec, the
  Nix manual and nixpkgs manual, the SLSA v1.0 provenance spec and the Guix manual, each fetched and
  grepped first-hand this session. **Nothing about a sibling implementation's build state is asserted.**
- **It does not say this is worth doing now.** Sequencing is not this document's to decide; the drafts
  exist so that the decision is made against a design rather than against a sketch.

## §11 What DRAFT 3 changed, and why

| finding | DRAFT 3 |
|---|---|
| ⛔ **three drafts required a record to declare a lane, and the record has no field** | the lane is the walker's, computed from the input's records; no record carries one (§4.4). C18 |
| ⛔ **a substituted artifact was "Lane B, witness 1" in one draft and a declared external root in another** | a declared external root; a foreign signature is evidence on the observation, never a witness. A fixed-output source verified independently ends a walk as a source (§4.3). C5 |
| `recomputable` was false for every non-tree id, though a git blob id is a function of the bytes | true for a foreign content id over bytes we hold; a link-target blob has none. C19 |
| `system/emit/` had no owner and contradicted §1.3; `bridge/correspondence` likewise | `bridge/<substrate>/emit:produce`; `bridge/<substrate>/correspondence` |
| correspondences "found from our name" on a peer the walker may not know | said: on the bridge's peer; finding bridges is discovery |
| stale "tree root"; the tier line; an internal design cited by name; C14's order | fixed |

## §11a What DRAFT 2 changed, and why

| finding | DRAFT 2 |
|---|---|
| ⛔ **stale against the record it chains**: §4.1 named `build_env_digest` and `build_recipe`; §4.4a quoted PACKAGE text that no longer exists | §4.1: `request`, `environment`, `target`, `output`, one record per output. §4.4a cites PACKAGE §2.4, which now defines the witness count, and keeps only the chain's algebra |
| ⛔ **`entity_kind` could not tell a version root from a tree name** (`tree-root`), which differ for any version with deletions | §1.2: `software-tree` · `version` · `content` · `attestation`, each with its disposition. C17 |
| ⛔ **"recomputable" was claimed for every tree correspondence** | §1.2: `recomputable` is required, and true only over a lossless lowering. C15 |
| ⛔ **the join had no lookup**: PACKAGE DRAFT 4 removed `correspondences` from the build record, because a record below the bridges cannot point at a bridge's records | §1.2: bound at `bridge/<substrate>/correspondence/{entity_hex}/…`, found from our name; §4.2: the bridge writes it. C16 |
| the chain's root was a revision entry | a source **tree name**, held, its version as provenance (§4.3, §5 hop 1) |
| §3.1's worked instance said git → entities loses mode granularity | it loses only non-canonical spellings and gitlinks: our entries carry git's canonical modes |
| the image hop's reproducibility fields were put in fields that no longer exist | they are part of the request, which the builder holds (§5). C10 restated |

