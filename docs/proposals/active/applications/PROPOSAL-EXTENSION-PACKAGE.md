# PROPOSAL — the build record (`APP-CONVENTION-BUILDS`; filed as EXTENSION-PACKAGE): which builds agree, which should, and how many builders stand behind an output

**Status:** DRAFT 6 (2026-12-04, amended the same day, **2026-12-05: Amendment 1, §13-A1, 2026-12-06: Amendment 2, §13-A2, and 2026-12-08: Amendment 3, §13-A3, and Amendment 4, §13-A4 (every run is evidence; canonical is a publisher's act), and 2026-12-09: Amendment 5, §13-A5 (tools show every record; a request introduced here is an entity), 2026-12-15: Amendment 6, §13-A6 (a format's statement fixes what runs; a run is found from its inputs; the record carries `isolation` and `instance`), and 2026-12-20: Amendment 7, §13-A7 (what a peer may collect; a key's evidence is removed whole or not at all, and never while its output is held), and 2026-12-23: Amendment 8, §13-A8 (a release index names each artifact by its build record's name, and is how a publisher says which outputs ship; A8-3 the same day: the release index is its own type, `app/releases/index`, bound at that path; §8: pin by digest only an environment the build did not make), each read over the body**; DRAFTs 2–5 the same day; DRAFT 1 2026-07-24; what changed: §13). **A prototype
specification: build against it, and it is refined by amendment as builders build.** It folds when two independent
builders attest one artifact through it and a consumer counts them (§10). *The file keeps its first stem because
routed packets cite it by that stem; what it proposes is the convention named in the title.*
**Target:** a new `specs/applications/APP-CONVENTION-BUILDS.md` — an L5 convention, because every build system and
package store records how an artifact was made and nothing in the corpus says how two records are compared. Owner
segment **`app/builds/`**. **Back at L5 in DRAFT 6:** DRAFTs 4–5 moved it to L2.5 with the software tree, on a misreading
of `SYSTEM-ARCHITECTURE` §2 (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1a). A build record is a data model, not something
a peer runs; the bridges and the repository convention rest on it at L5. It **defines no new
entity type**: it defines the `build-provenance` attestation kind on `EXTENSION-ATTESTATION`, which leaves a kind, its
shape and its storage path to the document that defines it (§3.2 there). **The `build-` prefix names the owner**, as
that section requires of a kind visible across documents.
**Provenance:** `EXPLORATION-CONTENT-ADDRESSED-SUPPLY-CHAIN` + `-EXECUTION-AND-REPO-ARCHITECTURE`, reconciled by
`ANALYSIS-SUPPLY-CHAIN-LANDSCAPE-ALIGNMENT`. DRAFT 2 from
`EXPLORATION-REPOSITORIES-FORKS-AND-BUILDS-READ-FROM-SOURCE-WHAT-EXISTS-WHAT-THE-FIELD-LEARNED-AND-THE-SIX-DESIGN-QUESTIONS`
§2, §5 (E5), §13, and from reading a deployed browser builder's record (§2a).
**Depends on (each authoritative for its own rules):** `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2, §2.2, §2.3, §3 (what an
input and an output are, and their names) · `EXTENSION-ATTESTATION` 1.10 §3.1, §3.2, §5.4 · `EXTENSION-CONTENT` 3.8 ·
`EXTENSION-SUBSTITUTE` 1.4 §1, §4, §7.1 · `EXTENSION-TREE` §3, §6 · `EXTENSION-REVISION` §2.1 ·
`SPECIFICATION-FORMAT` §8.4.6. **It depends on no bridge**; the bridges cite it.
**Scope:** the record a builder writes for one build, so that two builders' records are comparable, a consumer can
count agreeing builders, and an artifact can be walked back to its source. It applies to any build whose output
the entity system did not evaluate itself (Lane B, §6), which today is every build.

---

## 1. The one-paragraph design (why this is tiny)

A content-addressed software supply chain decomposes into three planes, and **two of the three already ship**:
**integrity** (`tree = path→hash` + `EXTENSION-CONTENT` blobs, and file bundles for what a build reads and writes),
**distribution** (`EXTENSION-SUBSTITUTE` 1.4 — the ratified Nix-substituter model — + the `EXTENSION-REGISTRY` §6a.7
signed release manifest), and **provenance** (`EXTENSION-ATTESTATION` 1.10, Draft — a general in-toto-style signed
claim whose `attested` subject may be *any* hash, incl. "content … software binary"). The **only missing surface** is
the *shape* of a build-provenance claim: a registered attestation **kind** binding an artifact's name to how it was
built. So a "package" is **not a new noun** — it is a **`build-provenance` attestation over a content-named output.**
This proposal defines that kind and the build contract around it; it invents no entity type, no wire change.

**Load-bearing scope cut (from the review):** entity-native content has **no build** — the subtree *is* the
artifact, executable in place (Unison + our own legacy agree). So a build record is needed **only for Lane B** —
artifacts from a non-entity-native toolchain. **For Lane A (entity-native), there is no package** (§6).

## 2. The `build-provenance` attestation kind `[the only new normative shape]`

A build record is a `system/attestation` (`EXTENSION-ATTESTATION` §3.1) with a `build-provenance` kind, **one record
per output**:

```cddl
system/attestation = {
  attesting:  peer-hash / quorum-hash,          ; the builder that ran the build
  attested:   content-hash,                     ; THE OUTPUT, by its bundle name (§2.1)
  properties: {
    kind:          "build-provenance",
    schema:        "3",
    output:        tstr,                         ; the request's name for this output ("out", "dev", "lib" …);
                                                 ; "" where the request format names none (§2.1)
    source_ref:    entity-ref,                   ; the source tree, by bundle name (§3)
    build_inputs:  [* entity-ref],               ; every other tree the runner was handed, by bundle name (§3)
    request:       { format: tstr, hash: content-hash },
                                                 ; the build request as the builder received it: the format it is
                                                 ; written in, and the hash of its canonical form (§2.2)
    target:        tstr,                         ; what the output is FOR, in the request format's own
                                                 ; spelling, taken from the request (§2.5)
    environment:   {                             ; THE RUNNER: everything the output is claimed not to depend on
      system:      tstr,                         ; the platform the builder ran ON, e.g. "x86_64-linux"
      engine:      { name: tstr, digest: content-hash },
                                                 ; the build tool and the digest of the files it ran from
      sandbox:     bool,                         ; REQUIRED — whether the build ran isolated (§8)
      hermetic:    bool,                         ; REQUIRED — whether every input the run used is named here (§3)
      ? runner:    { * tstr => content-hash },   ; what the builder wrote from the request before running it
                                                 ; (a derivation file, a job script), and what it ran inside
    },
    artifact_size: uint,                         ; the bytes of the output's closure (§6 of the tree model):
                                                 ; every blob and chunk, once each — references carry no size (§5)
    ? artifact_media:  tstr,
    ? capability_manifest: manifest,             ; §4
  },
  ? not_before, ? expires_at, ? supersedes,
}
entity-ref = { subgraph_type: "content", hash: content-hash, ? version: content-hash }
                                                 ; hash: a bundle name (SOFTWARE-TREE §2.2); version: the
                                                 ; repository version it was taken from, provenance only (§3)
```

**[MUST]** A builder stores each record it mints at **`app/builds/provenance/{attested_hex}/{attestation_hex}`**:
by the output it names, so a holder of an artifact finds the records about it from the artifact alone. *Reading by
field (`find_attestations_targeting`, `EXTENSION-ATTESTATION` §5.4) works wherever a record is stored; the path is so a
record can be fetched by someone who holds only the output's name.*

**[MUST] Every hash's disposition** (`SPECIFICATION-FORMAT` §8.4.6 requires each to be stated):

| hash | disposition | why |
|---|---|---|
| `attested`, `source_ref.hash`, every `build_inputs[].hash`, `{attested_hex}` | **derive-to-meet** — the floor bundle name (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2) | two builders compute them independently and must match |
| `request.hash` | **derive-to-meet** — the floor hash of the request's bytes **as one `system/content/blob`**, chunked as `EXTENSION-CONTENT` §2.1 says | two builders handed one request must show one hash (§2.5); a request is content, not a file in a tree |
| `environment.engine.digest`, every `environment.runner` value | **derive-to-meet** — floor | a consumer compares them across builders to see independence (§2.4) |
| `entity-ref.version`, `supersedes`, `{attestation_hex}` | **hold-and-fetch** | each names a stored entity, as its holder holds it |

- **The signature is the provenance.** `attesting` signs the claim, so *who built this, from what, how* is a signed
  edge attached by reference to the immutable output.
- **`schema`** stays in `properties`, because `EXTENSION-ATTESTATION` has no predicate-type field.
- **No foreign name rides in the record.** A git commit, a store path, a NAR hash, a tarball's sha256 are statements
  a bridge makes **about** one of these names, kept by the bridge and found from our name. The record points at
  nothing a bridge defines.

### 2.1 **[MUST]** The output is named by its bundle name

**[MUST]** `attested` is the output's **bundle name** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2): for a directory, the
marker-free trie root over its entries; for **one file, its `file` entry's hash**, so two binaries that differ only in
the executable flag have two names. A bare blob is `attested` only for an output that is not a file. The output is
produced from the file system the run wrote (that proposal's §3, first row), flags and links as written. **[MUST NOT]**
A foreign name (a store path, a NAR hash, a per-file sha256 list, an image digest) be `attested`.

**[MUST] One record per output.** A request that produces several outputs (a Nix derivation's `out`, `dev`, `lib`)
yields one record for each, each carrying the request's name for it in `output`. *Without it, two outputs of one
build read as two builders disagreeing about one output.*

### 2.2 The request is named, not defined

**[MUST]** `request.hash` is the floor hash of the request's bytes taken as one blob (§2's table), and
`request.format` names the vocabulary it is written in. **[MUST]** A request format is **stated by the document that
introduces it**: its `format` string, its one byte form where its requests are not already a byte string (a request
held as several files), and how its records spell `target` (§2.5). **[MUST]** A record in a format with no such
statement is **outside the key** (§2.5) until one exists: two builders cannot be seen to share a request whose
spelling nobody fixed. *Corrected by Amendment 4: such records predict nothing about each other, and are kept and
read like any record.* **This proposal does not define a request format.** A request vocabulary is defined by the party
that builds with it, and is proposed here only once a second independent party runs requests in it. What this
record needs is only that two builders handed **one** request can be seen to have been handed one request.

### 2.3 **[MUST NOT]** A cache hit is attested as a build

**[MUST NOT]** A builder mint `build-provenance` for an output it obtained rather than built: a cache hit, a
substitute, a copy. **Agreement counts builds**; an attestation over a fetched output is a second key on the first
builder's work, and would raise the witness count of a build that ran once. A builder that serves a fetched output
**[MAY]** pass on the attestation it fetched, as that builder's statement.

### 2.4 ⭐ The witness count, and independence — one definition

**[MUST]** The **witness count** of an output **under one convergence key** (§2.5) is the number of **distinct parties**
holding a `build-provenance` record under that key whose `attested` is that output. **[MUST]** It is **computed**, never
asserted, over the records the counting party holds or has fetched (`EXTENSION-ATTESTATION` §5.4's
`find_attestations_targeting`); a record names its `attesting` party, so a record found anywhere can be checked. One
builder's own record counts **1**.

- **Distinct parties.** A quorum and any of its members are **one** party: a member's own record does not add to the
  quorum's.
- **A disagreement** under a key — two outputs — leaves each output's count as it is, and **marks the key disputed**. A
  consumer reports a disputed key; it never counts one output's records toward the other. *Corrected by Amendment 4
  (A4-2): no key is disputed; two outputs under one key are evidence the build is not deterministic under it.*
- **Agreement across keys** — a Nix build and a Guix build reaching one output, or two unrelated builds with one empty
  output — **is not in the count.** It is reported beside it, as records under other keys naming the same bytes. *A
  record under another request says nothing about whether this source produced this output, which is what the count
  is for.*
- **Where records come from** is not this convention's: a builder's records are at its own
  `app/builds/provenance/{attested_hex}/…`, and finding the builders of an output is a discovery question. The count is
  over what the counting party has found, and a report says so.

- ⚠ **A count is not a trust decision.** Which builders a consumer accepts, and how many it requires, is the
  consumer's configuration (§7). **[MUST NOT]** *Trusted builder* or *witness* become a field of any record: the record
  carries signed claims, which every layer can count, and nothing here decides who deserves counting.
- ⚠ **A count is empirical, not structural.** Agreement is evidence that a build reproduces; it is never re-derivation
  by the receiver (Lane A, §6).
- **Whether two witnesses ran independent recipes or one derivation twice is visible in `request` and
  `environment.runner`**, and **[MUST NOT]** be inferred from the count. Two identical `runner` digests show one recipe
  re-run, which is reproduction evidence and nothing more.

*A chain of builds across foreign systems, and the claim it supports, is the bridge model's, which counts with this
number.*

### 2.5 ⭐ Which builds agree, and which should

**Agreement is counted under a key, and seen across keys.** Two records under one key (below) naming one `attested`
are two builders agreeing; that is the witness count (§2.4). Two records under **different** keys naming one
`attested` — a Nix build and a Guix build of one program reaching the same bytes — are reported beside the count: strong
evidence that two requests agree, and no evidence about either one's source. *DRAFTs 3 and 4 counted both together,
which let two unrelated builds with one empty output witness each other.*

**An input and the runner are told apart by one test** (a substrate's inputs are its *closure*,
`EXPLORATION-A-SUBSTRATE-IS-GRAFTABLE-WHEN-IT-CAN-CLOSURE-ITS-INPUTS-…`):

- **An input is anything the output may depend on**, and is named by content in `source_ref` or `build_inputs`: the
  source, the compiler, the standard build environment, a vendored dependency, **a base image whose files the output
  is built on**. *In Nix these are the derivation's closure, so the toolchain is an input, not the tool.*
- **The runner is everything the output is claimed not to depend on** — `environment.system`, `environment.engine`,
  `environment.runner`: whether it ran in a VM, a container or on the metal, the host's operating system, an image a
  sandboxed build merely ran inside. **Moving the runner must not move the output**: that is the claim a second
  builder tests.

**Which builds should agree — the convergence key.** **[MUST]** Two records are under **one key** when they have:
the same `request.format` and `request.hash`; the same `output`; the same `target`, byte for byte; and the same **set
of input names** — `source_ref.hash` together with every `build_inputs` hash, compared as a sorted set, **`version`
ignored**. *Which input is the source does not change the key: two builders that partition one set differently agree.*
**[MUST]** `target` is the request format's own spelling, **taken from the request**, never the builder's; a format whose
requests do not state what they are for spells it as its statement says (§2.2). **[MUST]**
Two records under one key with **different** `attested` are a **disagreement**: a consumer counting agreement reports
it, and counts **neither** as a witness of the other. *A disagreement says the runner reached the output (a non-hermetic
step, §8) or an input went unnamed (§3).* A different `target` or `output` is a different artifact, never a
disagreement.

**[MUST]** A record with `environment.sandbox: false` **or `environment.hermetic: false`** is **outside the key**: its
output may depend on the build directory or on something unnamed, so it is neither counted toward a witness count nor
reported as a disagreement. *Corrected by Amendment 4 (A4-1): such a record is a run under those settings, kept and
read as one; no reader drops it.*

**Across request formats there is no key.** A Nix request and a Guix request are different requests, so this
extension predicts nothing about them: if they agree, the agreement is reported beside each key's count (above); if
they do not, nothing is reported. A
party's claim that two requests in two formats should agree is a statement this draft does not define (§11).

**A run that is not deterministic** still yields a real, content-named output and a valid record. Its witness count
stays 1, and the key above shows every later disagreement.

## 2a. A deployed builder's record, mapped

One browser-based Nix builder already writes a record per build (`used`, version 1). This is how each of its
fields maps, so that its builds can be attested without changing what it measures.

| `used` v1 field | here |
|---|---|
| `outputs` (`path`, `sha256`, `size` per file) | `attested` = the output's bundle name (§2.1), whose trie commits to every file; `artifact_size` is the sum. **The separate executable list (`exec`) becomes the tree's own flags.** The per-file sha256 list is not carried |
| `inputs` (a tar's `path`, `sha256`, `size`) | `source_ref` / `build_inputs` = **the bundle name** (§3). The tar's sha256 and any git commit it names are foreign names, kept by whoever lowered the tar, as a bridge does. ⚠ The record has no bundle name for an input today: that is the field to add |
| `key.recipe` | `request.hash`; `request.format` = the recipe vocabulary and its version |
| `key`, `action` | the builder's own cache key. Not carried: everything it covers is carried by name above |
| `system` | `environment.system` (the platform it ran on); `target` (the platform the output is for) |
| `engine` (`name`, `digest`, `files`) | `environment.engine` |
| `runner` (`job`, `cmd`, `shell`, `nix`) | `environment.runner` |
| `packages` (store paths, NAR hashes), `closure` | `build_inputs`, **the full closure**, each by its bundle name — computed from the NAR the builder holds (`PROPOSAL-EXTENSION-BRIDGE-NIX`). Store paths and NAR hashes are the Nix bridge's |
| *(absent)* | `output` — the request's name for each output; `environment.sandbox` — **REQUIRED**. That builder measured that an unsandboxed build produced different bytes, so a record without it cannot be read as evidence |
| `cached` | `true` ⇒ no attestation (§2.3) |
| `started`, `ended`, `clock` | not carried: a time orders nothing here. `not_before` **[MAY]** carry the build's end |
| `stdout`, `stderr` | not carried; **[MAY]** be kept by the builder |

## 3. `source_ref` and `build_inputs` — bundle names of bytes the builder held

`entity-ref` names an input by its bundle name: **[MUST]** a tree by its **bundle name**
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2), one file by its `file` entry, and a bare blob only for content that is not a
file. A repository version is never the name — a version root depends on deletion history, so two versions of the
same files can disagree (that proposal §2.2) — and **[MAY]** ride as `version`, provenance only, ignored by the key. A
chosen part of a version is a tree of its own, rooted where it is handed (below), and so is a vendored dependency or a
set of wheels.

**[MUST]** `build_inputs` lists **every tree the runner was handed** besides the source: not only the direct
dependencies, but everything made available to the run — what a sandbox exposes is exactly this set, so a runner can
check it. *A direct dependency's tree may refer to others by a foreign name inside its bytes, so its name does not
commit to theirs; two builders with the same direct inputs and different closures would otherwise share a key.* The
request itself is not an input: `request.hash` names it.

**[MUST] An input is named as it was laid out for the runner.** A subdirectory handed to the run as a root is named as
the tree rooted there — its paths relative to it, as a git subtree object or a store path names the same files — never
as a subset keeping its original paths.

**[MUST]** An input is named by **computing its bundle name from bytes the builder held** before the build ran.
**[MUST NOT]** A foreign identifier (a git commit, a tarball's hash, a store path, a registry `name@version`) be an
input. A build that used something it did not hold as bytes and name — a network fetch during the build, a tag
resolved inside it, a base image it could not name — **records `hermetic: false`**, whatever its sandbox, and is outside
the key.
*(DRAFT 1 listed `git` as a `subgraph_type`; that contradicted this rule and is removed.)*

**Obtaining an input by its name.** A builder obtains a tree from a party that holds it
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3), as a read of the held prefix under a grant the builder holds, or through
that party's substitute sources (`EXTENSION-SUBSTITUTE` §1, §4: consulted on a content miss for a **claimed source
peer**, from endpoints that peer signed, the bytes verified against the hash asked for — **which reaches a bundle name only
from a holder whose home format is the floor**, that proposal §2.3). **[MUST]** Either way the
builder **recomputes the bundle name** over what arrived and refuses a mismatch: a holder of another home format serves
hashes that are not the floor name (that proposal §2.3). *Knowing a name grants no bytes.*

**§3.2 Controlled impurity (the fixed-output lesson).** A hermetic build (§8) has no network. An input that must be
fetched is fetched **before** the build and named in `build_inputs`, so the build's closure is fully named.

## 4. The capability manifest — admission, reconciled to `offered`

`capability_manifest` is the artifact's **imports/offers** — what it needs and provides. It is the **admission
contract**: a host (W-HOSTING) matches it against `system/device/host/offered` (`PROPOSAL-SYSTEM-DEVICE` §7) before
running the artifact — the sense→actuate seam. For a WASM component the manifest is *also* extractable from the
artifact (a WIT world), so a host MAY verify the claimed manifest against the artifact rather than trust the
builder's claim. Manifest shape reconciles to the run-environment work (`EXPLORATION-RUN-ENVIRONMENTS`); this
proposal pins only that a package **carries** one and that admission reads it.

⚠ **One runner identity, two readers.** `offered` names what a host can run without saying *which* implementation
(`PROPOSAL-SYSTEM-DEVICE` §7a), while `environment.engine` carries a digest. Admission and provenance should read the
same identity; it is written once, where `offered` gains it.

## 5. Distribution — reconciled, not invented `[no new distribution surface]`

A package artifact is an ordinary file bundle — trie nodes, entries, blobs, chunks — so distribution is **already
shipped**:

- **Fetch by hash** — the artifact's blobs and trie ride `EXTENSION-SUBSTITUTE` 1.4 (ordered priority sources, **signature-MUST on
  the entry, no transitive trust, no wildcards**, opaque polymorphic `endpoint`). A package needs *no new
  substitute type*; the named-future `nix-cache` / `peer-to-peer` types are the **bridge to external hashed
  subgraphs** when wanted.
- **Release index** — a signed `name/version → artifact_hash` index is an `EXTENSION-REGISTRY` §6a.7
  `system/registry/binding-manifest` (signed, `seq` anti-rollback, `coverage: partial|complete`, delegated/sharded)
  — **TUF-tiered** per §7. No package-specific index is invented.
- **`size` gap (verified):** a content reference is a bare `system/hash` with **no byte size**. So the
  package carries `artifact_size` explicitly (§2) as the allocation/DoS bound a consumer needs before fetching.
  *(The general "refs carry no size" gap is logged for core, not fixed here.)*

## 6. Lane A vs Lane B — a package is a Lane-B thing `[the scope ruling]`

- **Lane A — entity-native.** The source subtree (`EXTENSION-REVISION` / content) **is** the runnable artifact —
  content-addressed, self-verifying, executable-in-place, capabilities travel with it (Unison's model; our legacy
  "no build step"). **No package, no build-provenance-of-a-foreign-output is required.** A build-provenance
  attestation MAY still be minted to record *which* transform produced a derived subtree, but there is no separate
  artifact to wrap.
- **Lane B — foreign toolchain.** cargo/rustc/podman produces bytes the entity system did not evaluate. The
  `build-provenance` attestation is the **on-ramp**: it lifts those bytes into the content store and binds them, by
  signature, to their source + recipe + environment + manifest. **This is the whole reason the build record
  exists.**

## 7. Trust — three planes, our position on the forks `[from the alignment analysis]`

- **Integrity** = the artifact hash (bytes only). **Provenance** = this signed attestation (who/how). **Freshness**
  = REGISTRY §6a.7 (`seq` + resolver **highest-seen** enforcement; the `seq` MUST be inside the signature — the IPNS
  rollback-CVE lesson), TUF-tiered (offline content key / online freshness key).
- **Key-pinned, not keyless.** Trust roots in `EXTENSION-IDENTITY` / `-QUORUM` (K-of-N via `attesting = quorum_hash`),
  **not** Sigstore-style OIDC/CA/public-log — we have the former substrate, not the latter. *(DRAFT 1 named
  `EXTENSION-HISTORY` as a transparency-log analogue. It is not one: a history can be rolled back.)*
- **Which builders a consumer accepts, and how many, is the consumer's configuration** (`EXTENSION-SUBSTITUTE` §4:
  no transitive trust). This record supplies the count; it never decides who deserves counting.
- **Re-derivation is a *free* verification gate for Lane A** (the compute corpus, 330/330 three-way, proves
  independent evaluators agree byte-for-byte) — a gate almost no other system can offer. For **Lane B**,
  reproducibility is **empirical, not structural**: two independent `attesting` peers agreeing on one `attested`
  hash **under one convergence key** is the signal (§2.4), verified by `make verify`, never asserted. *Corrected by
  Amendment 4: a `make verify` rebuild is one more run under the key (A1-3), and the signal is read from every record
  under it, shown with every other output (A4-2, A4-3).*

## 8. The build contract — hermeticity MUSTs `[the pitfalls, pinned]`

For Lane-B builds (the field's hard-won lessons → MUSTs):

- **Record the settings truthfully; every run is evidence** (A4, A5-1). Pin by **digest** a build environment **the build did not make**
  (`environment.engine`; a base image the output is built on is an input, §2.5, named by content, never a tag). *An
  environment the build makes from a recipe it reads is a step's output with a record of its own, never a digest
  written in (`APP-CONVENTION-BUILD-FILE` D3e; reworded 2026-12-23, when a build pinned its own image and so recorded
  nothing of how it was made)*; **no
  network in the build step** (every input is named in `source_ref` / `build_inputs`, §3.2); **record
  `environment.sandbox` and `environment.hermetic` truthfully**; `SOURCE_DATE_EPOCH` and stripped timestamps and paths;
  deterministic output. A record with either `false` is a run under those settings, read as one: the output may depend
  on the build directory or on something unnamed, and the records under its key show whether it did (A4-2).
- **No false cache hits.** If a build result is cached, the cache key MUST cover the full declared closure +
  `environment` + a salt; **cache nothing on unclear success** (the Bazel poisoning class).
- **`make package` / `make verify`.** One new build verb — `make package` = build (hermetic) → put the artifact
  blob → mint the signed `build-provenance` attestation. `make verify` = rebuild and assert the `attested` hash
  matches (the second-builder gate). Extends the `build`/`test`/`lint`/… vocabulary (AGENTS-STANDARD); everything
  else unchanged.
- **Referrers-aware GC.** `GUIDE-GC` MUST NOT reclaim a `build-provenance` attestation while its `attested` artifact
  is pinned (the OCI/cosign orphan-signature failure). Pin the subject↔attestation edge.

## 9. Security

- **Forgery** — the attestation is IDENTITY-signed by `attesting`; an unsigned/mis-signed claim is invalid (per
  `EXTENSION-ATTESTATION`). A false `attested` hash simply names different bytes (content-addressing).
- **Artifact substitution** — impossible without changing `attested` (the hash *is* the artifact); SUBSTITUTE's
  signature-MUST + no-transitive-trust prevents a relay forging a source claim.
- **Reproducibility is a claim, not a proof** — a single builder's attestation attests *its* build; only
  independent re-derivation (multiple `attesting` over one `attested`, under one convergence key, §2.4) makes it
  verifiable. *Read with Amendment 4 (A4-3): that agreement is shown with every other output under the same key.*
  State it honestly; never over-claim (Guix ~75% / nixpkgs ~69–91% are the field's real numbers).
- **Manifest lie** — a builder could claim a false `capability_manifest`; a host SHOULD verify against the artifact
  where the artifact is self-describing (WASM WIT), and admission is still gated by `offered` regardless.

## 10. Conformance & posture

- **No wire change; no new entity type.** New surface = one attestation `kind` (+ its `properties` schema + `schema`
  version field), one build verb, and normative build/GC MUSTs. Entities are existing `system/attestation` /
  `system/content` / `system/registry/binding-manifest`.
- **Cross-impl-observable surface to pin (MUST):** (1) the canonical encoding of the `build-provenance` `properties`
  (so the attestation hash is well-defined across impls — the address-determinism lesson); (2) `artifact_size`
  matches the artifact; (3) resolver **highest-seen `seq`** on the release manifest; (4) the fixed-output rule (a
  hermetic build with an unpinned network fetch is non-conformant).
- **What a check must discriminate:**

| # | check |
|---|---|
| P1 | an output tree attested by its trie root **vs** by a per-file hash list or a store path — the second is refused (§2.1) |
| P2 | an input named by entity name **vs** by a tarball hash or a commit id in an input position — the second is refused (§3) |
| P3 | two builders, one request, one output: witness count **2**; the same builder twice: **1** |
| P4 | a cached output attested as a build — non-conformant (§2.3) |
| P5 | a record with no `environment.sandbox`, or no `environment.hermetic` — refused |
| P6 | two builders with identical `request.hash` and `environment.runner` **vs** different ones — both count; the records tell them apart (§2.4) |
| ~~P7~~ | *withdrawn: it counted two request formats together, which §2.4 forbids. P18 is the check* |
| P8 | one convergence key, two different outputs: a consumer reports a **disagreement** and counts neither as the other's witness (§2.5) |
| P9 | two outputs differing only in one file's executable flag: two `attested` names — as trees and as single files (§2.1) |
| P10 | a record found from the output's name alone, at `app/builds/provenance/{attested_hex}/…` (§2) |
| P11 | one request with three outputs: three records, each with its `output`; no disagreement is reported among them (§2.1) |
| P12 | two records whose `build_inputs` list one set in two orders, with different `version`s: one key (§2.5) |
| P13 | a record with `sandbox: false` and a different `attested` under an otherwise equal key: neither counted nor reported as a disagreement (§2.5). *Corrected by Amendment 4; see its rows.* |
| P14 | an input obtained from a holder whose home format is not the floor: the builder recomputes the floor bundle name and refuses a mismatch (§3) |
| P15 | two records equal but for `target`: two artifacts, no disagreement; equal but for `environment.system`: one key (§2.5) |
| P16 | two builders partitioning one input set differently between `source_ref` and `build_inputs`: one key (§2.5) |
| P17 | builders A and B agree on X under one key, C produces Y: X counts 2, Y counts 1, the key is reported disputed (§2.4). *Corrected by Amendment 4; see its rows.* |
| P18 | a Nix and a Guix record naming one output: each counts 1 under its own key, and the agreement is reported beside the counts, not in them (§2.4) |
| P19 | a quorum's record and one of its member's records naming one output under one key: count 1 (§2.4) |
| P20 | a sandboxed build with one unnamed input records `hermetic: false` and is outside the key (§3). *Corrected by Amendment 4; see its rows.* |
| P21 | one request's bytes, hashed by two builders: one `request.hash` (§2.2) |
- **Validation gate:** not real until a run **builds an artifact hermetically from a source named by entity name,
  mints and signs the attestation, distributes the output by hash, and a second builder attests the same `attested`
  hash, which a consumer counts as 2.** Prose does not prove a build pipeline. **The first run available is the
  browser builder of §2a against a native builder running the same request.**

## 11. Open / deferred

- **How a build is requested of a builder.** Live, it is an EXECUTE to the builder's peer, whose reply names the
  attestation; the operation is not specified here, and is proposed when a second builder takes requests (Phase 2 of
  the build plan: communication after data models).
- **Who signs a build whose runner holds no key** (a run inside a sandboxed application). `attesting` must be a party.
  If the party hosting the run signs, it attests to a run it hosted but did not perform. *Moved here from
  `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` DRAFT 5's O9.*
- **How a base image is named as an input.** *Answered for an image held as an OCI image layout by `PROPOSAL-APP-CONVENTION-BUILD-FILE-A-REPOSITORY-NAMES-ITS-BUILD-AS-STEPS-AND-A-PRESS-RESOLVES-IT-TO-A-PLAN-BY-CONTENT` §5 (2026-12-16): the layout is plain files with a bundle name, and its layers carry owners and modes inside their own bytes. A registry, a platform index and signing stay the OCI bridge's.* An image whose files the output is built on is an input (§2.5), and a
  container image's root file system carries owners and modes a file bundle does not
  (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1). Its name is a container bridge's to define; until one exists, such a build
  cannot name that input and is outside the key (§3). *Corrected by Amendment 4: it records `hermetic: false` and is
  read as a run under that setting (A4-1, P20).*
- **Who counts as a party, and which records count** (§2.4). A holder of another builder's record is not its
  `attesting` party; whether a counted record must verify and be live (`EXTENSION-ATTESTATION` §4.1, §4.3 — revoked,
  expired, superseded) is unsaid; a quorum's membership changes, and fetching a quorum's record can lower a count its
  members' records had raised. Open until a consumer counts records it did not fetch from the builders themselves.
- **What `artifact_size` measures** (§2, §5): the files' bytes, each blob once, or the encoded closure — which differs
  between home formats. §10 makes it observable, so one of the two is owed before two builders compare it.
- ~~**A claim that two requests in two formats should agree** (§2.5) — the statement that would give a Nix request and a
  Guix request a shared key. Deferred until two formats build one program.~~ **Answered, §13-A2 A2-2:** two formats
  built one program and share no key; what they can share is a conformance result under one check set.
- **Whether A2-2 stands now that the request for it is withdrawn.** For a content-addressed build, agreement is
  identical bytes, and an output passing a suite is a fact about the program, not a relation between builds. A2-2 never counted as agreement, but it still adds a kind and a reported relation
  (*conformance-equivalent*, P27, P28) that no consumer now asks for. Lean: withdraw A2-2 by Amendment 3; A1-2 then
  answers §11's cross-format bullet alone, and A2-3 is unaffected.

- **OCI-manifest-style bundling object** — if an artifact becomes multi-part or multi-arch (a binary + assets; a
  fat/multi-target set), a `system/package` *bundling* entity (one hash → {artifacts, manifest, attestations}) may
  earn its place, à la the OCI image index. **Deferred until multi-part demands it** — v1 is one attestation over
  one artifact (avoid speculative structure).
- **Verified sub-blob range-fetch** — `EXTENSION-CONTENT` verifies whole chunks (flat list, no chunk-Merkle); a
  BitTorrent-v2 / BLAKE3 verified-range layer for large artifacts is a **distribution-efficiency** future, not a
  package concern. Logged.
- **`predicate_type` versioning in `EXTENSION-ATTESTATION`** — we encode `schema` in `properties`; if versioned
  predicates become common across kinds, promoting it to a first-class ATTESTATION field is a future core note.
- **`nix-cache` substitute type** — the concrete bridge to Nix's own store; named-future in SUBSTITUTE §6, a
  natural follow-on to reference external hashed subgraphs.

## 12. References

- **Reused:** `EXTENSION-ATTESTATION` 1.10, Draft (§3.1 the claim, §3.2 kind-ownership), `EXTENSION-CONTENT` 3.8
  (the artifact blob), `EXTENSION-SUBSTITUTE` 1.4 (distribution), `EXTENSION-REGISTRY` §6a.7 (release manifest),
  `EXTENSION-REVISION` 3.17 (source subgraph), `EXTENSION-IDENTITY`/`-QUORUM` (signing), `PROPOSAL-SYSTEM-DEVICE` §7
  (`offered` admission).
- **Design:** `EXPLORATION-CONTENT-ADDRESSED-SUPPLY-CHAIN`, `-EXECUTION-AND-REPO-ARCHITECTURE`,
  `ANALYSIS-SUPPLY-CHAIN-LANDSCAPE-ALIGNMENT` (the fork-positions + pitfalls).
- **Consuming end:** W-FLEET / W-HOSTING (`WORKSTREAMS.md`); the connection node as the first demonstrand.

*The one sentence: a package is not a new noun — it is a signed `build-provenance` attestation (existing
`EXTENSION-ATTESTATION`) binding a content-addressed foreign-build artifact (existing `EXTENSION-CONTENT`) to its
source, environment, recipe, and manifest, distributed by the existing substituter and release manifest — so the
only genuinely-new surface is one attestation kind plus a hermetic-build contract, and reproducibility is proven,
for entity-native artifacts, by the re-derivation gate almost no other supply chain can offer.*

## 13-A8. Amendment 8 to DRAFT 6 — 2026-12-23: a release index names each artifact by its build record's name, and is how a publisher says which outputs ship

**Why.** A4-4 makes *canonical* a publisher's act and §5 gives it a form, the release index. Neither says which name an
index entry carries, and A3-5 measured that two names for the same bytes keep a release from reaching its build. A
publisher without an index took its downloads from the shape of the build: the one step no other step consumes. That
is a guess, and it became a constraint on how the build was written (`APP-CONVENTION-BUILD-FILE` Am. 8, 17.5).

**A8-1 — an index entry names its artifact by its bundle name `[MUST]`.** A §5 release index (`EXTENSION-REGISTRY`
§6a.7 `binding-manifest`, unchanged) binds each `name/version` entry to the artifact's **bundle name, as §2.1 names the
output** (for one file, its `file` entry's hash). So a reader holding an index entry finds the records that attest it
(`EXTENSION-ATTESTATION` `find_attestations_targeting`) with no second name to translate. A plain digest a site serves
beside a download (a `.sha256`) is a convenience for a reader outside the system, and is not the index's name.

**A8-2 — the index is the publisher's, and no build record designates a release `[MUST NOT]`.** The index is signed by
the publisher that ships the release (§7: freshness by `seq`, key-pinned). Which outputs it names is that publisher's
act (A4-4): **a reader [MUST NOT] infer a release from the records**, from the steps of a build, or from which outputs
other steps consumed. Outputs of several runs and several steps may be named by one index.

**A8-3 — the release index is a type of its own, signed as a registry manifest is, and bound at one path `[MUST]`**
(2026-12-23, the same day; corrects A8-1's *`binding-manifest`, unchanged*). A registry's binding-manifest maps a name
to a **registry binding's** hash, and its reader treats every value that way (`EXTENSION-REGISTRY` §6a.7). A8-1 put an
artifact's bundle name in the same type, so one type carried two meanings for its values, and a registry resolver
handed a release index would read each download as a binding and fall through. **One type, one meaning:**

```cddl
release-index = {                         ; type app/releases/index
  seq:           uint,                    ; freshness, inside the signed bytes (§7; SUBSTITUTE §7.2)
  snapshot_at:   uint,                    ; ms since epoch, the publisher's clock; orders nothing, seq does
  ? predecessor: hash,                    ; the previous index this publisher signed
  releases:      { + tstr => hash },      ; "name/version" → the artifact's bundle name (A8-1)
}
```

- **The mechanism is §6a.7's**, unchanged: signed by the publisher over the entity's floor-format hash, checked against
  a peer id the reader pinned, `seq` never below the highest seen, a missing, stale or invalid index read as no index.
  **No `coverage`**: an index names what this release ships and says nothing of any other name. **No `registry_id`**:
  the signer is the publisher.
- **`name`** is the deliverable's name (`APP-CONVENTION-BUILD-FILE` D3, `[a-z0-9]+(-[a-z0-9]+)*`), and **`version`**
  the release's, non-empty, with no `/`.
- **[MUST]** **The publisher binds its current index at `app/releases/index`** in its own tree, and keeps the
  signature through `system/signature:keep` **before** binding it, so a reader that reaches the index finds its
  signature on the first read (as `EXTENSION-REGISTRY` §6a.8 does for a binding). Earlier indexes are reached through
  `predecessor`.

**What it reads in the body:** A3-5's seam is closed for a release published by an index. It stays open for
`PROPOSAL-APP-CONVENTION-APPLICATION`'s `payload`, which names a release by `content-hash`, and is owed with that
amendment.

**Rests on:** §2.1, §5, §7, A3-5, A4-4 · `EXTENSION-REGISTRY` §6a.7 · `EXTENSION-ATTESTATION` §5.4 ·
`APP-CONVENTION-BUILD-FILE` Am. 8. **A8-1 and A8-2: no new kind, field, or wire form. A8-3 adds one type,
`app/releases/index`, over §6a.7's signing mechanism, and one path.**

## 13-A7. Amendment 7 to DRAFT 6 — 2026-12-20: what a peer may collect (`GUIDE-GC` §9), and the unit it removes is a key's evidence

**From** the GC sweep (backlog B-575): every run is kept (A4-1), each is bound again under each input (A6-2), and
nothing said what a builder may reclaim. **Read with WORKLOAD §25**, which declares the run's own bindings, so that
the two say one thing. At the fold, A7-2 becomes the convention's *Lifecycle and retention* section.

**A7-1 — a peer removes a key's evidence whole, or none of it `[MUST NOT]`.** A4-2 reads the records under one key
against a prediction, and A4-3 shows a summary with every other output under the key. **A retention that removes some
of them and keeps the rest changes what they say**: remove the runs that produced a second output, and a build that is
not deterministic reads as one that is. That is the hidden record A4-1 and A5-1 forbid a tool, hidden at the store
instead. So the unit is fixed by the key, not by what its members contain:

- **The unit** is everything a builder holds under one request (`format` and `hash`), one `target` and one input set,
  as §2.5 compares them: every run, and every record for every `output` name. A run that produced several outputs is
  in exactly one unit.
- **[MUST NOT]** A builder removes some of a unit's runs and records and keeps others. It removes the unit whole, or
  nothing of it.
- **[MUST NOT]** A builder removes anything of a unit while it holds an output a record in that unit attests: bound at
  any path in its tree (core §6.2), whoever bound it. This is §8's *referrers-aware GC* bullet, said as a peer's act (a
  guide reclaims nothing), and widened from the one record to its unit for the reason above.
- Records a peer fetched from other builders are cached content (`GUIDE-GC` §3.3). A7-1 governs a builder's own.

**A7-2 — the declaration (`GUIDE-GC` §9).**

- **Entities.** A `build-provenance` record at `app/builds/provenance/{attested_hex}/{attestation_hex}` (§2). A plan
  at `app/builds/plans/{plan_hex}` and a run at `app/builds/runs/{run_hex}` (A3-3), bound again at
  `app/builds/inputs/{input_hex}/{run_hex}` for each input (A6-2). A run a workload hands on is bound at both paths
  under `app/builds/{group}/` instead (WORKLOAD 23.4); A3-3's and A6-2's paths read that way for such a run. A log is a
  blob a run names (§2a).
- **Roots and reachability.** Every binding is a root. A run bound at several paths is one entity, held while any of
  them is bound. A plan is kept while a run that names it is kept.
- **Removing a run** unbinds its index entries first and its `runs/` binding last, so that every run listed by input
  is a run listed by run.
- **Functional or historical.** Evidence: historical for the builder, which runs nothing from it, and load-bearing for
  every consumer that counts it (§2.4, A4-3). A record removed is a witness fewer in every later count, so `GUIDE-GC`
  §4.7's caution for attestations applies. The floor is A7-1.
- **What removing a unit does not remove.** The bytes. Outputs and logs are held by the bindings their own documents
  give them: a workload run's under its run (WORKLOAD 23.3, 21.1), an output published as a held bundle by that act
  (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3). **The evidence may outlive the bytes it describes; while the bytes
  are held, the evidence stays** (A7-1).
- **Retention knobs.** None. Which units a builder keeps, and for how long, is its policy, applied to units.
- **Cross-peer.** Records and runs are read by other peers by path (by output, §2; by input, A6-2). Removing them here
  does not reach what another peer fetched.
- **Cross-extension.** `EXTENSION-ATTESTATION` (the record is an attestation), WORKLOAD §25 (removing a workload run
  removes none of these bindings), `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3.
- **Conformance impact.** None that a check can drive: when a peer collects is local. A7-1 is observable only as a
  key whose evidence is complete or absent.
- **Signatures kept after the request.** The record's own, as `EXTENSION-ATTESTATION` declares it: kept over the
  record, lasting while the record is held. Nothing else.

**Rests on:** §2, §2.4, §2.5, §2a, §8, A3-3, A4-1, A4-2, A4-3, A5-1, A6-2 · core §6.2 (bound is held) ·
`EXTENSION-ATTESTATION` (its signature declaration) · WORKLOAD 21.1, 23.3, 23.4, §25 · `GUIDE-GC` §3.3, §4.7, §9.
**Realization:** a declaration and two prohibitions on what a builder removes, at rung 4 on core tree bindings. **No
new kind, no new operation, no wire form.**

## 13-A6. Amendment 6 to DRAFT 6 — 2026-12-15: a format's statement fixes what runs; a run is found from its inputs; the record carries `isolation` and `instance`

**From reading the first runner's records against this convention** (a rootless container supervisor that mints one
record per output and keeps every run at `app/builds/runs/`). Its records follow §2 and WORKLOAD §4.6 as written. Each
item below is a place where the text it followed was short.

**A6-1 — a request format's statement fixes everything the run executes but the runner `[MUST]`.** §2.5 puts the runner
outside the key, and §2's `environment.runner` includes *"what the builder wrote from the request before running it"*.
That holds only where the request decides what runs. In the first runner's own end-to-end check the request is one line
of prose and the build is the stack's command, which `environment.runner` carries as `container_stack`, outside the key.
**Two builders handed one request and one input set, running two different commands, share one key**, and their two
outputs read as a build that is not deterministic (A4-2's second row) when the cause is a request the key never held. It
is 18.2's collapse in the runner draft, one level up: each party's own records are consistent, and only a second party
shows it. **So §2.2's statement gains one item:**

- **[MUST]** The statement says **which parts of the stack that runs a request are the runner**: chosen by the builder,
  and claimed not to move the output. **Every other part of what the run executes is fixed by the request's bytes**,
  either because it is in them or because the statement derives it from them. **[MUST]** A builder recording a run
  under a stated format refuses a stack that differs from the request in a part the statement fixes.
- A Nix or Guix format states the whole stack as the runner: the derivation names its own builder and arguments, and
  the stack only invokes it (`PROPOSAL-A-DOWNLOAD-IS-THE-RELEASE-…` A2-1 reads this case, and stands).
- **The stack can itself be the request.** The runner draft states that format (its §22): `{kind}-stack`, where
  `request.hash` is the stack's hash and only the runner chain (`{kind}_runner`) is the runner. A plain step, whose
  command *is* its recipe, is recorded under it.
- An unstated format's records still predict nothing about each other (§2.2, as A4 reads it). This item is why that
  rule is not a formality.

**A6-2 — a run is found from any input it was handed `[MUST]`.** §2 binds a record by its output so that a holder of an
output finds the records about it. **The reverse road was never laid:** a holder of a source, typically a repository
version's bundle name (`PROPOSAL-APP-CONVENTION-REPOS` §7), cannot find what was built from it. The two lookups that
look like they answer it do not:
- `find_attestations_targeting` (`EXTENSION-ATTESTATION` §5.4) matches `attested` only.
- `EXTENSION-QUERY` §2.2's reverse hash index finds a hash through the holder's type definition, and `properties` is
  `map_of: primitive/any`, so `source_ref.hash` is not visible to it. A static publication runs no query handler at all.

So the road is a path, for the reason §2 gives for the output's:
- **[MUST]** A builder binds each run it keeps (A3-3, A4-1) at **`app/builds/inputs/{input_hex}/{run_hex}`** as well, for
  every input the run was handed, `{input_hex}` the bundle name it was named by (§3). One entity at several paths; the
  store holds it once.
- A reader holding a version's bundle name lists that prefix and gets **every run that read it**, failed ones included.
  From a run, its outputs are read as its type states them (WORKLOAD §3.6 for a workload run), and from each output its
  records, at `app/builds/provenance/{attested_hex}/`.
- **Runs, not records, are indexed.** A record bound a second time is returned twice by every `find_attestations_*`
  call, and a failed run has no record to index.
- `{input_hex}` is **derive-to-meet** (§2's table): two builders handed one tree compute one prefix.
- A source that reached the runner as the `source` of one run and as a build input of another is found by both: the
  index is over the input set, as the key is (§2.5).

**A6-3 — the record carries `isolation` and `instance` `[MUST]`.** A5-1 names them among the settings a tool presents,
and A5-3 says a record carries `isolation` beside `sandbox`. §2's CDDL never gained either, and WORKLOAD §4.6 maps only
`system`, `sandbox` and `hermetic`. The runner built what the CDDL says. `environment` gains:

```cddl
      ? isolation: { network: bool, files: bool, privilege: bool },  ; the runner draft 12.3, 14.1: derived per property
      ? instance:  "fresh" / "shared",                               ; the runner draft 12.5
```

**[MUST]** A builder whose run record carries them copies them into each record, verbatim. Absent, they are read as not
stated (A5-3), never as `false`.

**Rows.** **P30** two runs with one request file and one input set, whose stacks' commands differ, under an unstated
format: their records predict nothing about each other, and the reader says so. Under `container-stack`, the two
requests differ. **P31** a run whose input `T` is a repository version's bundle name: the run is bound at
`app/builds/inputs/{T}/{run_hex}`, and a reader holding only `T` reaches the run, its outputs and their records. **P32**
a failed run is found from its inputs as a succeeded one is. **P33** a record minted from a run carrying `isolation` and
`instance` carries both, equal to the run's.

**Rests on:** §2, §2.2, §2.5, §3, A3-3, A4-1, A5-1, A5-3 · `EXTENSION-ATTESTATION` §5.4 · `EXTENSION-QUERY` §2.2 · the
runner draft 12.3, 12.5, 14.1, 18.2, §22 · WORKLOAD §3.6, §4.6. **Realization:** A6-1 and A6-3 are rung 4 (fields and a
rule of a record two hosts compare); A6-2 is rung 4 on a core tree binding, the shape §2's output path already has. **No
new kind, no new operation, no wire form.**

## 13-A5. Amendment 5 to DRAFT 6 — 2026-12-09: a reader's tools show every record; a request this ecosystem introduces is an entity; A4 is in the body

**From meta's review of the chain** (`ROUTING-2026-12-08-a-entity-system-architecture-THE-BUILD-CHAIN-HOLDS-FOUR-NAMING-FIXES-ONE-RUNNER-RULE-A-KERNEL-BOOT-AND-TRUST-STAYS-A-TOOL`,
MA-08a-4 and MA-08a-7) and entity-apps' BH-25.

**A5-1 — A4-1 states what a tool shows, not what a reader accepts `[MUST]`** (MA-08a-7). A4-1's *"No reader drops,
discounts or hides a record because of its settings"* is a rule over what a person accepts, and §7 and A4-3 leave that
to them: a consumer that requires hermetic runs is configured that way, and is right to be. What has to hold for every
reader is that the evidence is **visible**. A4-1's `[MUST NOT]` sentence is replaced by:

> **[MUST]** A tool that presents the records for an output presents every record it holds under the output's key, each
> with its settings (`sandbox`, `hermetic`, `isolation`, `instance`, the runner chain). What a person accepts from them is
> their configuration (§7, A4-3), and a tool **[MUST NOT]** present a configured acceptance as a property of the records.

**A5-2 — a request format introduced here names its requests as entities `[MUST]`** (MA-08a-4). §2.2 asks a format's
statement for *one byte form*, and the first format to arrive shows why that is not enough: one builder's two writers of
one canonical-JSON form disagree on key order (code point vs UTF-16 unit) and on floats (`1.0` vs `1`), so equal
requests got two hashes. That loses agreements, never makes false ones, and it re-solves a problem the ecosystem has
already solved once, with a conformance corpus: the entity encoding (`ENTITY-CBOR-ENCODING`). So:

- **[MUST]** A request format introduced in this ecosystem (a plan, a step a builder writes itself) states its requests
  as **entities**, and `request.hash` is the request entity's hash in the floor format. A plan at
  `app/builds/plans/{plan_hex}` (A3-3) is named the same way.
- A **foreign** format whose requests are already a byte string (a Nix `.drv`, a Guix derivation) keeps §2.2 as written:
  the floor hash of those bytes as one blob. Its own name for the request (a store path) is a correspondence, never the key.
- A format with no statement yields records that predict nothing about each other (A4's reading of §2.2), as before.

**A5-3 — `sandbox` is observed; the chain's isolation is the runner's** (BH-25). §2's `environment.sandbox` keeps A1's
meaning: what the build tool itself enforced, observed. What the runner chain isolates is `isolation`, derived per
property (`PROPOSAL-SYSTEM-RUNNER-ONE-INTERFACE-FOR-EVERY-RUNNER-A-STACK-IS-AN-ENVIRONMENT-PLUS-A-COMMAND-AND-A-RUNNER-MAY-BE-AN-APP`
§12.3), and a record carries both. A record that carries only one is read as carrying only that one.

**A5-4 — A4 is now in §8's body.** §8's first bullet is rewritten to read as A4 does (below); A4's list of what it
replaces stands for the other sections until the fold carries them.

**Rests on:** §2, §2.2, §7, §8, A1, A3-3, A4 · `ENTITY-CBOR-ENCODING` · the runner draft §12.3. **No new kind, no wire form.**

## 13-A4. Amendment 4 to DRAFT 6 — 2026-12-08: every run is evidence, and canonical is a publisher's act

**The principle.** A run neither counts nor fails to count: every run is evidence. Agreement is a witness of
determinism and difference a witness of non-determinism, and both are the build's history. Any output may be the one a
peer or organization chooses to publish as its canonical binary.

**Why.** DRAFTs 3–6 and A3-1 sorted records into *counted*, *outside the key* and *disputed*. That sorting discards
the evidence the convention exists to keep. The one build-directory dependence measured so far was visible only in
runs the draft excluded. It also merges two acts that are separate: what the runs show, and which output somebody
ships. **This amendment replaces the sorting, and supersedes A3-1.**

**A4-1 — every run is a witness `[MUST]`.** Every run yields a record of what it did under the settings it ran with
(§2, `environment`; A3-3's plan run for a run that produced no output). **[MUST NOT]** No reader drops, discounts or
hides a record because of its settings. A run with `sandbox: false` or `hermetic: false` is a run under those settings,
and is read as one.

**A4-2 — the key is a prediction, not a filter.** §2.5's convergence key is unchanged. What changes is what it says:
**records under one key are predicted to name one output.** Reading the records under a key against that prediction:

| the records under one key | are evidence that |
|---|---|
| name **one** output, across runs that differed in some setting (party, machine, build directory, sandbox, runner, time) | the output does not depend on what differed. **Determinism**, as far as what varied reaches |
| name **two or more** outputs | the build is **not deterministic** under that key, or an input went unnamed (§3). Comparing the settings of the runs on each side locates it |
| come from **one party** only | the build repeats at that party, and nothing more |

**Nothing is *disputed*.** Two outputs under one key are a finding about the build, not a conflict between builders.
Records under **different** keys naming one output (a Nix and a Guix build reaching the same bytes) are evidence that
two requests agree, as §2.4 already reads them, and say nothing about either one's source.

**A4-3 — a summary never replaces the records.** A reader may summarize the evidence for an output: how many distinct
parties produced it under a key (a quorum and its members are one party), how many runs, and across which settings.
§2.4's *witness count* is that first number, and its *computed, never asserted* rule stands. **[MUST]** A summary is
shown with the settings it spans and with every other output under the same key. Which summary a consumer requires is
its configuration (§7), not a field of any record.

**A4-4 — canonical is a publisher's act, not a property of the evidence.** Any output, from any run, deterministic or
not, may be published by a peer or organization as **the** version it ships. That is a release naming the output
(`PROPOSAL-APP-CONVENTION-APPLICATION`; the seam is A3-5). It is how a current build system's release binary works. The
evidence does not designate the canonical output, and publishing one does not change the evidence. A reader holding a
canonical output can read the runs behind it (A4-2). **[MUST NOT]** *Canonical* becomes a field of a
`build-provenance` record.

**What it replaces in the body and earlier amendments:**
- §2.2: an unstated format's records are runs whose request cannot be compared, so **they predict nothing about each
  other**. They are kept and read like any record. (Was *outside the key*.)
- §2.4: the *disagreement* bullet. Two outputs under a key are A4-2's second row, and **no key is *disputed***.
- §2.5: the `[MUST]` paragraph on `sandbox: false` / `hermetic: false`. Those are settings (A4-1), and the key is
  unchanged by them. The paragraph *Agreement is counted under a key* now reads *agreement is evidence under a key*.
- §8: *a record with either `false` is outside the key* → *is a run under those settings*.
- A1-3: a `make verify` rebuild is one more run under the key. Its outcome (A2-3: agreed · differs · did not run) is
  reported as that run's evidence, with its settings.
- A3-1: **superseded** by A4-1 and A4-3.
- *Missed when this list was written, and pointed at 2026-12-11:* A1-1 (*`false` is outside the key*), A2-3 (*a
  rebuild outside the key*), §7 (*verified by `make verify`*), §9 (agreement read without the other outputs) and §11
  (*a base image is outside the key*). **Every entry in this list now has a pointer beside the sentence it replaces.**
- A3-3: a plan run is a record of a run (*it counts nothing* is struck). A run that produced no output is evidence
  that the run failed, and still mints no `build-provenance` record (A2-3).
- Rows: **P13** → *a `sandbox: false` record with a different `attested` under an equal key is shown with its settings,
  as evidence of a host-dependent output*. **P17** → *A and B produce X, C produces Y under one key: both outputs are
  shown, with their parties and settings, and the build is reported not deterministic under that key*. **P20** → *a run
  with one unnamed input records `hermetic: false` and is read as such*. **P24** → *a `sandbox: false` rebuild whose
  `attested` differs is shown as a run under those settings that produced a different output*. P3 stands, as a
  summary (A4-3).

**Rests on:** §2, §2.4, §2.5, §7, A2-3, A3-3, A3-5 · `EXTENSION-ATTESTATION` §5.4. **No new kind, no wire form.**

## 13-A3. Amendment 3 to DRAFT 6 — 2026-12-08, from a builder's plan, its runs, and a file that ships

**Why.** A builder ran one plan of four to six steps across two stores, recorded every run with its settings, failed
ones too, and shipped one file from it. Three runs gave that file (one with no sandbox, on one machine). Four
questions came back. Read against the body and A1, A2, and against `PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES` §4.5 and register
`SC-10`.

~~**A3-1 — a record outside the key is reported beside the count, with what put it there**~~ **Superseded the same day by A4-1 and A4-3**: no record is outside the evidence.
§2.5 keeps such a record out of the count and out of disagreement because its output may depend on the build directory
or on something unnamed. That is a reason not to count it and not to dispute with it. It is not a reason to hide it:
the one build-directory dependence measured so far was visible only in such runs. **[MUST]** A party reporting a
witness count reports the records outside the key that name the same request and `output`, beside the count, as §2.4
reports agreement across keys. It reports each with the `environment.sandbox` and `environment.hermetic` that put it
outside, and with whether its `attested` equals the counted output. It counts for nothing and **[MUST NOT]** mark the
key disputed. P24 now reads: *a rebuild with `sandbox: false` whose `attested` differs is reported beside the count,
as outside the key and different. No disagreement is reported and nothing is counted.*

**A3-2 — a delivered file is one output, attested by its `file` entry** `[confirms §2.1; §11 unchanged]`. A file that
ships on its own, such as an AppImage, is an output like any other. Its `attested` is its `file` entry hash (§2.1),
which includes the executable flag, so a step whose output is that file attests that file. No bundling object is
needed for one file, and §11's stays deferred. A step whose output is a directory holding the file attests the
directory, which is a different output and a different name.

**A3-3 — a plan is a chain's request, and a plan run is a builder's record, not an attestation** `[new, at the hole
§4.5 and SC-10 name]`.
- **The plan is the recipe for a chain.** It names every step's request, inputs and substrate by content, and steps
  feed each other by step. It is what `PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES` §4.5 says is missing before a chain can be claimed
  re-derivable, and `SC-10`'s *key computable before the run, its parts named*. A plan carries no run settings.
- **It is a request format under §2.2 and nothing more.** The document that introduces it states it: its `format`
  string (kebab, per `STYLE-NAMING-CONVENTIONS`; the version is in the bytes, not the string), the bytes `request.hash`
  is taken over, and how `target` is spelled. It is proposed into this convention once a second independent party runs
  plans in it (§2.2). Nothing waits on that: each step is still recorded and counted under its **own** request (§2.5),
  so a delivered file's witness count is its step's (A3-2).
- **A plan run is the builder's record of one run**: the plan, the settings, each step's result and log, the closure,
  the delivered file, and where a failed run stopped. **It is not a `build-provenance` record** (a failed run has one,
  and A2-3 mints no attestation without an output). It counts nothing. It is attributable as anything in the builder's
  tree is, by its signed root. Every run is one, whatever its settings, so a run outside the key is still in the tree
  (A3-1). *Corrected by Amendment 4: *it counts nothing* is struck; a plan run is a record of a run, and no run is
  outside the evidence (A4-1).*
- **Where they live.** Under this convention's `app/builds/`: a plan at `app/builds/plans/{plan_hex}` and a run at
  `app/builds/plan-runs/{run_hex}` (*`runs/` is WORKLOAD 23.4's, each job's run; corrected 2026-12-23*), each named by the hash of its bytes, beside §2.4's
  `app/builds/provenance/{attested_hex}/{attestation_hex}`. A log is a blob the run names (§2a: *may be kept*).
- ⚠ **Open, for the statement to answer:** a plan names its runners by digest. §2.5 places the runner outside the key
  for a substrate whose inputs are named (Nix, Guix with the package set named), and inside it where the image's files
  are what the output is built on (a plain step). A plan-level key that hashed every runner digest would separate runs
  §2.5 says should agree. Lean: no plan-level key is needed, because steps carry the keys.

**A3-4 — the closure across stores is a run's fact, and a load check is a step** `[answers where; SOFTWARE-TREE §6
unchanged]`. `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §6's closure is one tree's own nodes and blobs: what a holder
needs to have that tree. The set of output trees a product refers to across stores, and the references among them, is
a different object: a fact the run establishes, and recorded in the plan run (A3-3). Whether the product loads in that
closure is a check, run as a step with a result. A builder that will not publish an output that fails it is making its
own choice. Neither moves the tree model.

**A3-5 — named, not ruled: an app release does not reach its build.** `PROPOSAL-APP-CONVENTION-APPLICATION` names a
release's `payload` by `content-hash`: a blob for one file, or an `app/application/file-set` entity (§5.2) whose entries
carry no executable flag and no symlink. This convention names an output by its file bundle (§2.1). **For the same
bytes the two names differ**, so `find_attestations_targeting(payload)` finds no build record, and the release's
`derivation` is non-authoritative data provenance. The chain is walkable from source to output and stops there. This is
the seam between the two conventions. Its shape is the bridge model's: a correspondence between two names for one set of
bytes, which can be recomputed from the bytes only where the lowering is lossless (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`
§3.2). It is owed with the `APPLICATION` amendment that writes it.

**Rests on:** §2.1, §2.2, §2.4, §2.5, §2a, A1-3, A2-3 · `EXTENSION-ATTESTATION` §5.4 · `EXTENSION-TREE` §3.3a ·
`PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES` §4.5 · register `SC-10`. **No new kind, no new operation, no wire form.**

## 13-A2. Amendment 2 to DRAFT 6 — 2026-12-06, from a second builder lineage and a probe

**Read this section over the body and over §13-A1; the body is re-spelled at the next numbered draft.** From a
builder's measurements: one protocol peer written in C, built by Nix 2.36 and by Guix from one tree, and a probe of the
sandbox under three regimes (asks A-05c-1, BH-15, BH-16). **Rests on:** `EXTENSION-ATTESTATION` §3.1 (a record is its `attesting` party's signed claim about the
`attested` subject) and §3.2 (a consumer extension owns its namespaced `properties.kind`) · `GUIDE-CONFORMANCE` (a
published result is `N·0F @ <check_set_digest>`, and a skip counts as a failure) · this draft's §2.4–§2.5 (the count and
the key) and §8 (`make verify`). **One new kind (A2-2). No new field on `build-provenance`.**

**A2-1 `[MUST]` A1-1's observation may be made by a probe, when the probe's regime is the run's.** (A-05c-1)
A witness inside the run changes the request, and so every key. So the observation may be made by a probe that the same
builder builds **immediately before** the run, and it stands for the run only when all three hold:
- **the same builder ran both**: one build daemon, on one machine, under one configuration. *Realization:* a Nix
  distributed build chooses a machine for each derivation, so a probe and a run that may each go to a remote builder
  are not observed together unless both ran locally, or the record names the machine each ran on and they match;
- **the request does not opt out of the isolation the probe observed.** This is read from the request's bytes, never
  from the builder's configuration. *Realization:* under `sandbox = relaxed`, a derivation that sets `__noChroot` runs
  without the sandbox while a probe without it runs inside one;
- **nothing reconfigured the builder between them.** A builder that cannot rule that out probes again after the run,
  and the two observations must agree.

**[MUST]** If any of the three cannot be established, the record says `false` (A1-1). A probe that did not run is no
observation: a builder's own log may hold `null` and the reason, and the record says `false`. *This replaces A1-1's
first bullet's "an observation made from inside the run". The rest of A1-1 stands.*

**A2-2 A conformance result about an output is its own record, kind `build-conformance`.** (BH-15)
`attested` equality (A1-2) stays the only agreement, and two keys still count one each. The statement `entity-apps`
measured is different: **an output passes a check set**. It is about the output, not about a run, and the party that
ran the suite need not be the party that built the output. So it is not a field of `build-provenance`. It is a second
kind:
- **[MUST]** Its `attested` is the output's bundle name, as in `build-provenance` (§2.1). Its properties name the check
  set by **`check_set_digest`**, name every input of the harness (the suite and anything linked with the output to run
  it) by content, as §3 names build inputs, and carry the result as **`pass`, `warn`, `fail`, `skip`** counts.
- **[MUST]** Two outputs are **conformance-equivalent under `d`** only when each has a verified `build-conformance`
  record under one `check_set_digest` `d`, with **`fail` and `skip` both 0**. A skip is a failure (`GUIDE-CONFORMANCE`).
- **[MUST]** A consumer reports conformance equivalence **beside** the counts, as it reports agreement across keys
  (§2.5), and names `d` when it does. **[MUST NOT]** It raise a witness count, or be reported as agreement or as a
  disagreement.
- *Why the digest is load-bearing, measured:* one changed byte in the encoder moved both lineages' outputs and passed
  the suite, because its vectors encode only varints below 64. The statement is exactly as strong as `d`'s coverage, so
  `d` is part of it.

**This answers §11's cross-format bullet.** Two formats have now built one program, and under `attested` equality they
share one file in seven, by design: different libc, libsodium and packaging. A shared key across formats would predict
equality that the formats do not produce. What two formats can share is A2-2's statement. **Equality modulo a
normalization stays deferred** (A1-2): nothing has measured it.

**A2-3 `[MUST]` `make verify` reports three outcomes, and only one of them reads two records.** (BH-16)
`agreed` and `differs` are §2.5 applied to the rebuild's record and the original's (A1-3). **`did not run`**, with the
reason, is the third. A rebuild that produced no output mints no record, because a record attests bytes and there are
none. So **[MUST NOT]** a rebuild that did not complete be reported as `differs`, or as a pass. *Realization:* Nix's
`--check` exits 0 for agreement, 104 for a difference, and anything else for a run that failed; Guix's `--check`
without the chroot rebuilds at the request's own `$out`, finds the valid read-only output there, and fails with
`EPERM`. That is a run that did not happen, and neither a difference nor a rebuild outside the key (P24). *Corrected
by Amendment 4: P24's rebuild is a run under its settings; a run that did not happen is still neither.*

| # | check (added to §10) |
|---|---|
| P26 | a probe and a run on different machines, or a run whose request opts out of the isolation: the record says `false` (A2-1) |
| P27 | two outputs with `build-conformance` records under one `d`, `fail` = `skip` = 0: reported beside the counts as equivalent under `d`; witness counts unchanged (A2-2) |
| P28 | a `build-conformance` record with `skip` > 0: not conformance-equivalent to anything (A2-2) |
| P29 | a rebuild that fails before producing an output: `make verify` reports `did not run` with its reason, never `differs`; no record is minted (A2-3) |

**Review (`docs/agents/DESIGN-PRINCIPLES-AND-THE-QUESTIONS-A-REVIEW-ASKS.md`).** ① *Rules:* A2-1 widens A1-1's first
bullet (named above); A2-2 adds a kind and two MUSTs, and replaces §11's cross-format bullet; A2-3 adds a MUST on §8's
verb. ② *Remove-one:* without A2-1, a builder whose run must not change has no conforming way to fill `sandbox` except
`false`, so it can never enter a key. Without A2-2, the one cross-lineage witness has nowhere to be stated, and the
statement gets folded into agreement. Without A2-3, a failed rebuild reads as `differs` and a consumer reports a
disagreement that never happened. ③ *Derivation:* A2-2 is an attestation of a consumer-owned kind (`EXTENSION-
ATTESTATION` §3.2); nothing new below it. ④ *Defect:* all three were measured at a builder (the packets above).
⑤ *Ledger:* +6 MUST/MUST NOT, −1 replaced. ⑥ *Reduction:* `GUIDE-CONFORMANCE` and `EXTENSION-ATTESTATION` searched for an
existing conformance-result kind; none (§3.2 enumerates only `revocation`), so A2-2 adds one, scoped to this convention.
⑦ *Band:* a builder's honest report against its own tool (A2-1, A2-3); A2-2 is about evidence, not about authority.
⑧ *Rests on:* A2-1, the builder minting its own record (the `sandbox` parameter, under its write to its own record
path); A2-2, the attesting party minting a `build-conformance` record under the same write; A2-3, §8's verb, a local
tool's report. No term from a higher layer is a precondition.

## 13-A1. Amendment 1 to DRAFT 6 — 2026-12-05, from a builder's measurements

**Read this section over the body; the body is re-spelled at the next numbered draft.** From `entity-apps`' measured
asks BH-7…BH-13 (`ROUTING-2026-12-05-b-entity-system-architecture-ten-build-layer-asks-from-measurement-the-sandbox-bool-is-a-determinism-regime-and-make-verify-manufactures-its-own-difference`).
**Rests on:** `EXTENSION-ATTESTATION` §3.1 (a record is a signed claim about the run) · this draft's §2.4–§2.5 (the
count and the key) · §3 (inputs named from bytes held). **No new field, no new kind.** Every rule below is the existing
key read correctly. The one hole is in how `sandbox` is filled, and it is closed here.

**A1-1 `[MUST]` `environment.sandbox` is the run's EFFECTIVE isolation, never the requested one.** (BH-8)
- **[MUST]** A builder derives it from **an observation made from inside the run**, of something the isolation is
  claimed to hide. *Realization:* a host path that an unisolated run can see and an isolated one cannot. Under a Nix
  build, whether a host mount is visible from inside it was measured to decide the case. The tool's configuration
  and its report about itself were measured to read `true` in runs that were not isolated.
- **[MUST NOT]** It be filled from configuration, a flag that was passed, or the build tool's own report.
- **[MUST]** A builder that cannot make the observation records **`false`**. *`false` is outside the key (§2.5), so an
  unknown state can never put a record into a count. Writing `true` from configuration is worse than omitting the
  field: it admits exactly the runs the key exists to exclude.* *Corrected by Amendment 4 (A4-1): a `false` record is a
  run under those settings, kept and read like any other. What `false` protects is the reading: a `true` written from
  configuration presents an unisolated run as an isolated one, so its difference reads as the build's.*
- **The "determinism regime" is this field plus the toolchain**, and the toolchain is already named. It is an input,
  named by content (§2.5), and `environment.engine` names the tool. Two toolchains whose defaults differ are two
  input sets, so two keys. *The measurement behind it: one `ar` stable under `rcs` and another not, told apart by
  its digest alone.* No regime field is added.

**A1-2 `[MUST]` Agreement is equality of `attested`, and nothing weaker.** (BH-7, BH-10)
The relation is the output's bundle name (§2.1): its bytes, flags and links. **[MUST NOT]** Equality modulo a
normalization, or behavioural equivalence (a conformance result), be counted as agreement under this convention. A
party claiming either makes a different statement, deferred with §11's cross-format claim. A record names no
relation, because there is only one. **For a Nix output, `attested` equality is NAR-hash equality** whenever the
lowering is lossless (`PROPOSAL-EXTENSION-BRIDGE-NIX` §3.6). *Inputs that differ while outputs agree* (one byte of
`ar` mtime in a foreign input moved every downstream name and no output byte) are **two keys**: each counts 1, and
the shared output is reported beside the counts. That is §2.4, at an input instead of a format.

**A1-3 `[MUST]` `make verify` is a second record under the same key, compared as §2.5 compares any two.** (BH-12)
- **[MUST]** A verifying rebuild runs **the request as written**, which includes any location the request fixes for
  its output. In Nix that is `$out`, from which stdenv derives `-rpath` and `-frandom-seed`, and which a Go link
  hashes. **A run that writes its output elsewhere did not run that request**, and its result verifies nothing.
- **[MUST]** The rebuild's result is its own record: its `attested`, its **effective** `sandbox` (A1-1), and its
  `hermetic`. *It is not a pass/fail reported apart from that state.* A rebuild whose record is **outside the key**
  shows **neither a disagreement nor agreement**. *Corrected by Amendment 4: it is one more run under the key, its
  outcome reported as that run's evidence, with its settings.* Its difference is the instrument's, which is what was measured: an
  unsandboxed `--check` manufactured the difference it reported, and pinning the two location-derived values removed it.
- The verifier's record counts toward nothing it did not already count: **the same builder twice is 1** (§2.4, P3).
  `make verify` shows that the builder reproduces itself. Only a second party raises the count.

**A1-4 `[MUST]` The two-builder gate (§10) is one request, pinned.** (BH-9) A recipe that each builder resolves on its
own (a package-name list, a channel) is **not a request**. Resolving it is a step before the request, and two
resolutions are two requests: `go` 1.27.3 against 1.27.4 is two `request.hash`es and two keys. §10's gate is passed by
two builders handed **one** `request.hash`. Pinning is its precondition, as `entity-apps` read it.

**A1-5 A tool whose default is nondeterministic** (BH-13, §8's pitfalls). Pinning the clock does not reach a tool that
stamps its own clock by default. *Realization:* `ar` without `D` writes the time into each member header, including
the symbol table's, and `SOURCE_DATE_EPOCH` reaches neither header. `ar rcsD` / `--enable-deterministic-archives`
zeroes both. **The rule is the class**: a deterministic build names each tool's deterministic mode where the default
is not. A toolchain whose default already is deterministic differs from one whose default is not **by its digest**.
That is A1-1's last point, and it was measured.

| # | check (added to §10) |
|---|---|
| P22 | one recipe resolved by two builders to two `request.hash`es: two keys, each count 1, and any shared output reported beside (A1-4) |
| P23 | a record with `sandbox: true` from a run in which the host path the isolation hides was visible: non-conformant (A1-1) |
| P24 | a rebuild with `sandbox: false` whose `attested` differs: no disagreement reported, and nothing counted (A1-3). *Corrected by Amendment 4; see its rows.* |
| P25 | a rebuild that writes to a location other than the one the request fixes: not a verification (A1-3) |

**Not changed, and confirmed by measurement:** `environment.engine` as `{ name, digest }` (BH confirm, A1-1).

## 13. DRAFT 6, amended 2026-12-04 (from the fifth review)

| finding | amendment |
|---|---|
| ⛔ **P7 counted two request formats as 2 and P18 as 1 each, for one fixture**; §2.5's last paragraph, §7 and §9 still counted agreement without a key | P7 withdrawn; §2.5, §7 and §9 say *under one convergence key*, and agreement across keys is reported beside the counts |
| ⛔ **a format was told to "state" its byte form and its `target` spelling**, with no site for the statement and no consequence without one | §2.2: the document that introduces a format states both, and its `format` string; until it does, its records are outside the key |
| who counts as a party and what `artifact_size` measures were a builder's choice | §11, open |
| §8 made excluding an unsandboxed record a consumer's choice, against §2.5, and never named `hermetic`; P5 checked `sandbox` only; a hash width was pinned; §6 named the old target | §8 cites §2.5 for both fields; P5 checks both; the width removed; *the build record* |

## 13a. What DRAFT 6 changed, and why

| change | why |
|---|---|
| **an L5 convention again**: target `APP-CONVENTION-BUILDS`, records at `app/builds/provenance/…` | a build record is a data model, not something a peer runs. DRAFTs 4–5 followed the software tree to L2.5 on a misreading of `SYSTEM-ARCHITECTURE` §2; L5 has its own dependency structure (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1a) |
| the Tier and `SYSTEM-ARCHITECTURE` §13.2 justification removed | they classify system extensions |

## 13b. What DRAFT 5 changed, and why

| finding | DRAFT 5 |
|---|---|
| ⛔ **the key could not be computed identically**: how a request is hashed, how `target` is spelled, which input is the source, what "full closure" covers, how a subdirectory is named | `request.hash` over the request's bytes as one blob; `target` from the request; the key over the **set** of input names; inputs are what the runner was handed; a subdirectory is named re-rooted. P16, P21 |
| ⛔ **two definitions of the witness count**, and no effect of a disagreement | §2.4: per key; a disagreement marks the key disputed; a quorum and its members are one party; agreement across keys is reported beside the count. P17–P19. *This narrows DRAFT 3's "agreement whatever the request"* |
| `sandbox` carried two meanings | `hermetic` REQUIRED beside it; the key needs both. P20 |
| records found "from our name" only on a peer the reader knows | §2.4 says the count is over what was found |
| the substitute route to a tree name in a non-floor holder | §3 states it |
| `artifact_size` undefined for a tree; §5 called the artifact a blob; SUBSTITUTE pinned at 1.0 | the closure's bytes; a software tree; 1.4 |

## 13c. What DRAFT 4 changed, and why

| finding | DRAFT 4 |
|---|---|
| ⛔ **the layer**: software trees moved to L2.5 (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1a), and both the bridges and the repository convention need this record | **back to L2.5**, target `EXTENSION-BUILD`, segment `system/build/`; the kind keeps `build-provenance`, whose prefix now names its owner (`EXTENSION-ATTESTATION` §3.2) |
| ⛔ **an L2.5 record depending on the bridge model** — the witness count, the correspondence record, the declared external root | §2.4 **defines the witness count**; the `correspondences` field is removed (a foreign name is a bridge's statement about our name, found from our name); an input is named from bytes the builder held, so a foreign-name-only input is a non-hermetic build (§3) |
| ⛔ **multi-output builds read as disagreements** | `output` in the record and the key; one record per output (§2.1). P11 |
| ⛔ **the key compared input lists, versions included**, and the inputs were only the direct ones | the key compares a sorted set of hashes, `version` ignored; `build_inputs` is the full closure (§2.5, §3). P12 |
| every hash's disposition was unstated | §2's table |
| a one-file output and a bare blob were not told apart | §2.1, §3: a file is its `file` entry; a bare blob only for content that is not a file |
| `environment.image` sat on the runner side although the output can be built on it | removed: an image the output is built on is an input; one a build merely ran inside is `environment.runner` (§2.5). Naming a container image is open (§11) |
| `target` compared loosely; `sandbox: false` records joined the key; a disagreement's effect on the count unstated | byte-exact; outside the key; neither is a witness of the other (§2.5). P13 |
| `environment.system` read as the platform the output is for | it is the platform the builder ran on (the runner); `target` is what the output is for, part of the request. P15 |
| §3 described fetching as a bare-hash Mechanism A under a grant — SUBSTITUTE consults only for a claimed source peer, and Mechanism A takes no grant | §3: a read of the holder's held prefix, or the holder's substitute sources; the builder recomputes the floor name either way. P14 |

## 13d. What DRAFT 3 changed, and why

| change | why |
|---|---|
| **Target moved to L5: `APP-CONVENTION-BUILDS`** (the file keeps its stem) | it names software trees, an L5 convention; a layer depends on nothing above it |
| **§2.1: `attested` is a tree name**; a single-file output is its `file` entry; the runner extracts the output | two outputs differing only in a flag or a link must differ (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1) |
| **§3: inputs are tree names; a version rides as `? version`**; `revision` removed as a `subgraph_type` | a version root depends on deletion history, so it cannot be a source's one name |
| **§3: fetching needs a grant**, not only a name | knowing a hash grants no bytes |
| **§2: a storage path** `app/builds/provenance/{attested_hex}/{attestation_hex}` | `EXTENSION-ATTESTATION` §3.2 leaves the path to the kind's owner; DRAFT 2 declared none |
| **§2.5: agreement is on the output; the convergence key; input vs runner by the closure test; across formats, no key** | whether the build tool is an input or the runner decides which builds should agree: the tool is the runner, its toolchain an input |
| **§4: one runner identity** for admission and provenance | `offered` names without identifying (`AD-17`) |
| **P7–P10** | each new rule has a check |

## 13e. What DRAFT 2 changed, and why

| change | why |
|---|---|
| **`build_recipe {verb, toolchain}` → `request {format, hash}`**; **`build_env_digest` → `environment`** with `system`, `engine`, a REQUIRED `sandbox`, `runner`, `image` | A deployed builder records all of these, and measured that the sandbox decides whether the output is deterministic; one opaque digest could not say which part moved |
| **§2.1: the output is attested by its entity name** (a trie root for a tree); foreign digests ride as correspondences | the bridge-pair two-digest rule, applied to outputs as well as inputs |
| **§2.3: a cache hit is never attested as a build** | otherwise the witness count counts keys, not builds |
| **§2.4: independence is visible in `request` and `runner`** | one derivation re-run by a second copy of one tool is reproduction evidence, not two recipes agreeing |
| **§2a: the deployed builder's record, mapped** | so its builds can be attested now; the one missing field (an input's entity name) is named |
| **§3: `git` removed as a `subgraph_type`**; `content` covers a versionless tree | a foreign name never takes an input position (bridge-pair §4.2) |
| **§7: the transparency-log analogue removed**; acceptance is the consumer's configuration | a history can be rolled back; SUBSTITUTE §4 already makes trust local |
| **Pins updated**: ATTESTATION 1.10 (Draft), CONTENT 3.8, SUBSTITUTE 1.4 | DRAFT 1 cited ATTESTATION 1.3 as Active |
| **§10: checks P1–P6** | each new rule has a check |

