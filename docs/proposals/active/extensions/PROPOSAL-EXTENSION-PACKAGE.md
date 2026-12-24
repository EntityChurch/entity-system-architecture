# PROPOSAL — the build record (`EXTENSION-BUILD`; filed as EXTENSION-PACKAGE): which builds agree, which should, and how many builders stand behind an output

**Status:** DRAFT 4 (2026-12-04; DRAFTs 2 and 3 the same day; DRAFT 1 2026-07-24; what changed: §13). **A prototype
specification: build against it, and it is refined by amendment as builders build.** It folds when two independent
builders attest one artifact through it and a consumer counts them (§10). *The file keeps its first stem because
routed packets cite it by that stem; what it proposes is the extension named in the title.*
**Target:** a new `specs/extensions/EXTENSION-BUILD.md` — L2.5, Tier 3 (`SYSTEM-ARCHITECTURE` §13.1; §13.2 reason 3:
every build system and package store records how an artifact was made, and nothing in the corpus says how two
records are compared). Owner segment **`system/build/`**. **Back at L2.5 in DRAFT 4:** DRAFT 3 moved it to L5 because
software trees were an L5 convention; they now sit at L2.5 (`PROPOSAL-EXTENSION-SOFTWARE-TREE` §1a), and the bridges
that cite this record and the repository convention above it both need it, so it sits below both. It **defines no new
entity type**: it defines the `build-provenance` attestation kind on `EXTENSION-ATTESTATION`, which leaves a kind, its
shape and its storage path to the extension that defines it (§3.2 there). **The `build-` prefix names the owner**, as
that section requires of a kind visible across extensions.
**Provenance:** `EXPLORATION-CONTENT-ADDRESSED-SUPPLY-CHAIN` + `-EXECUTION-AND-REPO-ARCHITECTURE`, reconciled by
`ANALYSIS-SUPPLY-CHAIN-LANDSCAPE-ALIGNMENT`. DRAFT 2 from
`EXPLORATION-REPOSITORIES-FORKS-AND-BUILDS-READ-FROM-SOURCE-WHAT-EXISTS-WHAT-THE-FIELD-LEARNED-AND-THE-SIX-DESIGN-QUESTIONS`
§2, §5 (E5), §13, and from reading a deployed browser builder's record (§2a).
**Depends on (each authoritative for its own rules):** `PROPOSAL-EXTENSION-SOFTWARE-TREE` §2, §2.2, §2.3, §3 (what an
input and an output are, and their names) · `EXTENSION-ATTESTATION` 1.10 §3.1, §3.2, §5.4 · `EXTENSION-CONTENT` 3.8 ·
`EXTENSION-SUBSTITUTE` 1.4 §1, §4, §7.1 · `EXTENSION-TREE` §3, §6 · `EXTENSION-REVISION` §2.1 ·
`SPECIFICATION-FORMAT` §8.4.6. **It depends on no bridge and no application convention**; the bridge model cites it.
**Scope:** the record a builder writes for one build, so that two builders' records are comparable, a consumer can
count agreeing builders, and an artifact can be walked back to its source. It applies to any build whose output
the entity system did not evaluate itself (Lane B, §6), which today is every build.

---

## 1. The one-paragraph design (why this is tiny)

A content-addressed software supply chain decomposes into three planes, and **two of the three already ship**:
**integrity** (`tree = path→hash` + `EXTENSION-CONTENT` blobs, and software trees for what a build reads and writes),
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
  attested:   content-hash,                     ; THE OUTPUT, by its tree name (§2.1)
  properties: {
    kind:          "build-provenance",
    schema:        "3",
    output:        tstr,                         ; the request's name for this output ("out", "dev", "lib" …);
                                                 ; "" where the request format names none (§2.1)
    source_ref:    entity-ref,                   ; the source tree, by tree name (§3)
    build_inputs:  [* entity-ref],               ; every other input, the FULL closure, by tree name (§3)
    request:       { format: tstr, hash: content-hash },
                                                 ; the build request as the builder received it: the format it is
                                                 ; written in, and the hash of its canonical form (§2.2)
    target:        tstr,                         ; what the output is FOR — part of what was requested:
                                                 ; "aarch64-linux", "wasm32", … (§2.5)
    environment:   {                             ; THE RUNNER: everything the output is claimed not to depend on
      system:      tstr,                         ; the platform the builder ran ON, e.g. "x86_64-linux"
      engine:      { name: tstr, digest: content-hash },
                                                 ; the build tool and the digest of the files it ran from
      sandbox:     bool,                         ; REQUIRED — whether the build ran isolated (§8)
      ? runner:    { * tstr => content-hash },   ; what the builder wrote from the request before running it
                                                 ; (a derivation file, a job script), and what it ran inside
    },
    artifact_size: uint,                         ; bytes of the output — references carry no size (§5)
    ? artifact_media:  tstr,
    ? capability_manifest: manifest,             ; §4
  },
  ? not_before, ? expires_at, ? supersedes,
}
entity-ref = { subgraph_type: "content", hash: content-hash, ? version: content-hash }
                                                 ; hash: a tree name (SOFTWARE-TREE §2.2); version: the
                                                 ; repository version it was taken from, provenance only (§3)
```

**[MUST]** A builder stores each record it mints at **`system/build/provenance/{attested_hex}/{attestation_hex}`**:
by the output it names, so a holder of an artifact finds the records about it from the artifact alone. *Reading by
field (`find_attestations_targeting`, `EXTENSION-ATTESTATION` §5.4) works wherever a record is stored; the path is so a
record can be fetched by someone who holds only the output's name.*

**[MUST] Every hash's disposition** (`SPECIFICATION-FORMAT` §8.4.6 requires each to be stated):

| hash | disposition | why |
|---|---|---|
| `attested`, `source_ref.hash`, every `build_inputs[].hash`, `{attested_hex}` | **derive-to-meet** — the floor tree name (`PROPOSAL-EXTENSION-SOFTWARE-TREE` §2.2) | two builders compute them independently and must match |
| `request.hash` | **derive-to-meet** — floor, over the request's canonical form | two builders handed one request must show one hash (§2.5) |
| `environment.engine.digest`, every `environment.runner` value | **derive-to-meet** — floor | a consumer compares them across builders to see independence (§2.4) |
| `entity-ref.version`, `supersedes`, `{attestation_hex}` | **hold-and-fetch** | each names a stored entity, as its holder holds it |

- **The signature is the provenance.** `attesting` signs the claim, so *who built this, from what, how* is a signed
  edge attached by reference to the immutable output.
- **`schema`** stays in `properties`, because `EXTENSION-ATTESTATION` has no predicate-type field.
- **No foreign name rides in the record.** A git commit, a store path, a NAR hash, a tarball's sha256 are statements
  a bridge makes **about** one of these names, kept by the bridge and found from our name. The record points at
  nothing a bridge defines.

### 2.1 **[MUST]** The output is named by its tree name

**[MUST]** `attested` is the output's **tree name** (`PROPOSAL-EXTENSION-SOFTWARE-TREE` §2.2): for a directory, the
marker-free trie root over its entries; for **one file, its `file` entry's hash**, so two binaries that differ only in
the executable flag have two names. A bare blob is `attested` only for an output that is not a file. The output is
produced from the file system the run wrote (that proposal's §3, first row), flags and links as written. **[MUST NOT]**
A foreign name (a store path, a NAR hash, a per-file sha256 list, an image digest) be `attested`.

**[MUST] One record per output.** A request that produces several outputs (a Nix derivation's `out`, `dev`, `lib`)
yields one record for each, each carrying the request's name for it in `output`. *Without it, two outputs of one
build read as two builders disagreeing about one output.*

### 2.2 The request is named, not defined

**[MUST]** `request.hash` is the floor hash of the request's canonical form, and `request.format` names the vocabulary
it is written in. **This proposal does not define a request format.** A request vocabulary is defined by the party
that builds with it, and is proposed here only once a second independent party runs requests in it. What this
record needs is only that two builders handed **one** request can be seen to have been handed one request.

### 2.3 **[MUST NOT]** A cache hit is attested as a build

**[MUST NOT]** A builder mint `build-provenance` for an output it obtained rather than built: a cache hit, a
substitute, a copy. **Agreement counts builds**; an attestation over a fetched output is a second key on the first
builder's work, and would raise the witness count of a build that ran once. A builder that serves a fetched output
**[MAY]** pass on the attestation it fetched, as that builder's statement.

### 2.4 ⭐ The witness count, and independence

**[MUST]** The **witness count** of an output is the number of **distinct `attesting` parties** holding a
`build-provenance` record over its `attested` name, with no disagreement between them (§2.5). **[MUST]** It is
**computed**, never asserted: `EXTENSION-ATTESTATION` §5.4's `find_attestations_targeting`. Its default is **1**: one
builder, its own claim.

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

**Agreement is on the output, and nothing else.** Two records with one `attested` and one `output` are two builders
agreeing, **whatever their requests**: two copies of one Nix derivation, or a Nix build and a Guix build of the same
program that reach the same bytes. The second kind is the stronger evidence, and §2.4 makes it visible. **[MUST NOT]**
A consumer require one `request.hash` before counting agreement.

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
the same `request.format` and `request.hash`; the same `output`; the same `target`, byte for byte; the same
`source_ref.hash`; and the same **set** of `build_inputs` hashes, compared sorted, **`version` ignored**. **[MUST]**
Two records under one key with **different** `attested` are a **disagreement**: a consumer counting agreement reports
it, and counts **neither** as a witness of the other. *A disagreement says the runner reached the output (a non-hermetic
step, §8) or an input went unnamed (§3).* A different `target` or `output` is a different artifact, never a
disagreement.

**[MUST]** A record with `environment.sandbox: false` is **outside the key**: its output may depend on the build
directory, so it is neither counted toward a witness count by a consumer that requires reproducibility (§8) nor
reported as a disagreement.

**Across request formats there is no key.** A Nix request and a Guix request are different requests, so this
extension predicts nothing about them: if they agree, they count (above); if they do not, nothing is reported. A
party's claim that two requests in two formats should agree is a statement this draft does not define (§11).

**A run that is not deterministic** still yields a real, content-named output and a valid record. Its witness count
stays 1, and the key above shows every later disagreement.

## 2a. A deployed builder's record, mapped

One browser-based Nix builder already writes a record per build (`used`, version 1). This is how each of its
fields maps, so that its builds can be attested without changing what it measures.

| `used` v1 field | here |
|---|---|
| `outputs` (`path`, `sha256`, `size` per file) | `attested` = the output's tree name (§2.1), whose trie commits to every file; `artifact_size` is the sum. **The separate executable list (`exec`) becomes the tree's own flags.** The per-file sha256 list is not carried |
| `inputs` (a tar's `path`, `sha256`, `size`) | `source_ref` / `build_inputs` = **the tree's name** (§3). The tar's sha256 and any git commit it names are foreign names, kept by whoever lowered the tar, as a bridge does. ⚠ The record has no tree name for an input today: that is the field to add |
| `key.recipe` | `request.hash`; `request.format` = the recipe vocabulary and its version |
| `key`, `action` | the builder's own cache key. Not carried: everything it covers is carried by name above |
| `system` | `environment.system` (the platform it ran on); `target` (the platform the output is for) |
| `engine` (`name`, `digest`, `files`) | `environment.engine` |
| `runner` (`job`, `cmd`, `shell`, `nix`) | `environment.runner` |
| `packages` (store paths, NAR hashes), `closure` | `build_inputs`, **the full closure**, each by its tree name — computed from the NAR the builder holds (`PROPOSAL-EXTENSION-BRIDGE-NIX`). Store paths and NAR hashes are the Nix bridge's |
| *(absent)* | `output` — the request's name for each output; `environment.sandbox` — **REQUIRED**. That builder measured that an unsandboxed build produced different bytes, so a record without it cannot be read as evidence |
| `cached` | `true` ⇒ no attestation (§2.3) |
| `started`, `ended`, `clock` | not carried: a time orders nothing here. `not_before` **[MAY]** carry the build's end |
| `stdout`, `stderr` | not carried; **[MAY]** be kept by the builder |

## 3. `source_ref` and `build_inputs` — tree names of bytes the builder held

`entity-ref` names an input by its tree name: **[MUST]** a tree by its **tree name**
(`PROPOSAL-EXTENSION-SOFTWARE-TREE` §2.2), one file by its `file` entry, and a bare blob only for content that is not a
file. A repository version is never the name — a version root depends on deletion history, so two versions of the
same files can disagree (that proposal §2.2) — and **[MAY]** ride as `version`, provenance only, ignored by the key. A
chosen subset of a version's paths is a tree of its own (`EXTENSION-TREE` §6, `tree:extract` with `paths`), and so is
a vendored dependency or a set of wheels.

**[MUST]** `build_inputs` lists **the full closure**: every tree the output may depend on, not only the direct ones.
*A direct dependency's tree may refer to others by a foreign name inside its bytes, so its name does not commit to
theirs; two builders with the same direct inputs and different closures would otherwise share a key.*

**[MUST]** An input is named by **computing its tree name from bytes the builder held** before the build ran.
**[MUST NOT]** A foreign identifier (a git commit, a tarball's hash, a store path, a registry `name@version`) be an
input. A build that used something it did not hold as bytes and name — a network fetch during the build, a tag
resolved inside it — is not hermetic (§8), and its record says so through `environment.sandbox` and is outside the key.
*(DRAFT 1 listed `git` as a `subgraph_type`; that contradicted this rule and is removed.)*

**Obtaining an input by its name.** A builder obtains a tree from a party that holds it
(`PROPOSAL-EXTENSION-SOFTWARE-TREE` §2.3), as a read of the held prefix under a grant the builder holds, or through
that party's substitute sources (`EXTENSION-SUBSTITUTE` §1, §4: consulted on a content miss for a **claimed source
peer**, from endpoints that peer signed, the bytes verified against the hash asked for). **[MUST]** Either way the
builder **recomputes the tree name** over what arrived and refuses a mismatch: a holder of another home format serves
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

A package artifact is an ordinary content blob, so distribution is **already shipped**:

- **Fetch by hash** — the artifact rides `EXTENSION-SUBSTITUTE` v1.0 (ordered priority sources, **signature-MUST on
  the entry, no transitive trust, no wildcards**, opaque polymorphic `endpoint`). A package needs *no new
  substitute type*; the named-future `nix-cache` / `peer-to-peer` types are the **bridge to external hashed
  subgraphs** when wanted.
- **Release index** — a signed `name/version → artifact_hash` index is an `EXTENSION-REGISTRY` §6a.7
  `system/registry/binding-manifest` (signed, `seq` anti-rollback, `coverage: partial|complete`, delegated/sharded)
  — **TUF-tiered** per §7. No package-specific index is invented.
- **`size` gap (verified):** a content reference is a bare 33-byte `system/hash` with **no byte size**. So the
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
  signature, to their source + recipe + environment + manifest. **This is the whole reason `EXTENSION-PACKAGE`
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
  hash is the signal (§2), verified by `make verify`, never asserted.

## 8. The build contract — hermeticity MUSTs `[the pitfalls, pinned]`

For Lane-B builds (the field's hard-won lessons → MUSTs):

- **Hermetic or it doesn't count.** Pin the build environment by **digest** (`environment.engine`; a base image the
  output is built on is an input, §2.5, named by content, never a tag); **no network in the build step** (every input is named in `source_ref` /
  `build_inputs`, §3.2); **record `environment.sandbox` truthfully**; `SOURCE_DATE_EPOCH` and stripped timestamps and
  paths; deterministic output. **[MUST NOT]** A record with `sandbox: false` be counted toward a witness count by a
  consumer that requires reproducibility: the output may depend on the build directory.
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
  independent re-derivation (multiple `attesting` over one `attested`) makes it verifiable. State it honestly;
  never over-claim (Guix ~75% / nixpkgs ~69–91% are the field's real numbers).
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
| P5 | a record with no `environment.sandbox` — refused |
| P6 | two builders with identical `request.hash` and `environment.runner` **vs** different ones — both count; the records tell them apart (§2.4) |
| P7 | two builders with **different request formats** reaching one output: count **2**; the records show two formats (§2.5) |
| P8 | one convergence key, two different outputs: a consumer reports a **disagreement** and counts neither as the other's witness (§2.5) |
| P9 | two outputs differing only in one file's executable flag: two `attested` names — as trees and as single files (§2.1) |
| P10 | a record found from the output's name alone, at `system/build/provenance/{attested_hex}/…` (§2) |
| P11 | one request with three outputs: three records, each with its `output`; no disagreement is reported among them (§2.1) |
| P12 | two records whose `build_inputs` list one set in two orders, with different `version`s: one key (§2.5) |
| P13 | a record with `sandbox: false` and a different `attested` under an otherwise equal key: neither counted nor reported as a disagreement (§2.5) |
| P14 | an input obtained from a holder whose home format is not the floor: the builder recomputes the floor tree name and refuses a mismatch (§3) |
| P15 | two records equal but for `target`: two artifacts, no disagreement; equal but for `environment.system`: one key (§2.5) |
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
  `PROPOSAL-EXTENSION-SOFTWARE-TREE` DRAFT 5's O9.*
- **How a base image is named as an input.** An image whose files the output is built on is an input (§2.5), and a
  container image's root file system carries owners and modes a software tree does not
  (`PROPOSAL-EXTENSION-SOFTWARE-TREE` §1). Its name is a container bridge's to define; until one exists, such a build
  cannot name that input and is outside the key (§3).
- **A claim that two requests in two formats should agree** (§2.5) — the statement that would give a Nix request and a
  Guix request a shared key. Deferred until two formats build one program.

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

## 13. What DRAFT 4 changed, and why

| finding | DRAFT 4 |
|---|---|
| ⛔ **the layer**: software trees moved to L2.5 (`PROPOSAL-EXTENSION-SOFTWARE-TREE` §1a), and both the bridges and the repository convention need this record | **back to L2.5**, target `EXTENSION-BUILD`, segment `system/build/`; the kind keeps `build-provenance`, whose prefix now names its owner (`EXTENSION-ATTESTATION` §3.2) |
| ⛔ **an L2.5 record depending on the bridge model** — the witness count, the correspondence record, the declared external root | §2.4 **defines the witness count**; the `correspondences` field is removed (a foreign name is a bridge's statement about our name, found from our name); an input is named from bytes the builder held, so a foreign-name-only input is a non-hermetic build (§3) |
| ⛔ **multi-output builds read as disagreements** | `output` in the record and the key; one record per output (§2.1). P11 |
| ⛔ **the key compared input lists, versions included**, and the inputs were only the direct ones | the key compares a sorted set of hashes, `version` ignored; `build_inputs` is the full closure (§2.5, §3). P12 |
| every hash's disposition was unstated | §2's table |
| a one-file output and a bare blob were not told apart | §2.1, §3: a file is its `file` entry; a bare blob only for content that is not a file |
| `environment.image` sat on the runner side although the output can be built on it | removed: an image the output is built on is an input; one a build merely ran inside is `environment.runner` (§2.5). Naming a container image is open (§11) |
| `target` compared loosely; `sandbox: false` records joined the key; a disagreement's effect on the count unstated | byte-exact; outside the key; neither is a witness of the other (§2.5). P13 |
| `environment.system` read as the platform the output is for | it is the platform the builder ran on (the runner); `target` is what the output is for, part of the request. P15 |
| §3 described fetching as a bare-hash Mechanism A under a grant — SUBSTITUTE consults only for a claimed source peer, and Mechanism A takes no grant | §3: a read of the holder's held prefix, or the holder's substitute sources; the builder recomputes the floor name either way. P14 |

## 13a. What DRAFT 3 changed, and why

| change | why |
|---|---|
| **Target moved to L5: `APP-CONVENTION-BUILDS`** (the file keeps its stem) | it names software trees, an L5 convention; a layer depends on nothing above it |
| **§2.1: `attested` is a tree name**; a single-file output is its `file` entry; the runner extracts the output | two outputs differing only in a flag or a link must differ (`PROPOSAL-EXTENSION-SOFTWARE-TREE` §1) |
| **§3: inputs are tree names; a version rides as `? version`**; `revision` removed as a `subgraph_type` | a version root depends on deletion history, so it cannot be a source's one name |
| **§3: fetching needs a grant**, not only a name | knowing a hash grants no bytes |
| **§2: a storage path** `app/builds/provenance/{attested_hex}/{attestation_hex}` | `EXTENSION-ATTESTATION` §3.2 leaves the path to the kind's owner; DRAFT 2 declared none |
| **§2.5: agreement is on the output; the convergence key; input vs runner by the closure test; across formats, no key** | whether the build tool is an input or the runner decides which builds should agree: the tool is the runner, its toolchain an input |
| **§4: one runner identity** for admission and provenance | `offered` names without identifying (`AD-17`) |
| **P7–P10** | each new rule has a check |

## 13b. What DRAFT 2 changed, and why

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

