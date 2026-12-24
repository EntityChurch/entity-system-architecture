# EXPLORATION — repositories, forks and builds, read from source: what exists, what the field learned, and the six design questions

**Status:** EXPLORATION (2026-12-04). **Nothing here is ruled.** This document holds the research. The design it frames is
done per question in §6, each on the composition ladder (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0), and none of
it is routed until the questions are decided.

> ⛔⭐⭐⭐ **Read §13 first. It is what this research concluded, and where it differs from any earlier section, §13
> holds.** §6–§12 are kept as the record of how the conclusions were reached, including three wrong turns §13
> corrects: reasoning from static publication as if it were the model (§8.0, §9, §11.3), a missing operation that
> is not missing (§9.5 item 2), and a naming rule that designed nothing (§9.2, §11.1).
>
> ⛔⭐⭐ **§8 was added the same day and supersedes §6's framing. Read §8 before §6.** §6 posed its questions in the
> shapes other systems use — a repository id independent of its publisher, a builder threshold in a fetch path,
> author and committer roles, a file mode in the tree. **This system's own semantics answer most of them already:**
> every authority writes only in its own namespace of the universal tree; everyone else reads, caches under that
> namespace with no conflict, follows if they choose, and reconciles into their own tree however they decide.
> §8 re-reads D1–D6 and the repository draft against that. **E4 is withdrawn** (§8.1). **§9 states the general
> pattern** (one exchange loop; convergent names versus asserted names; agreement is a decision to converge), with
> repositories as its first instance.
>
> ⭐ **§11 is the audit of §1–§10, done from the text the next day's session opened (2026-12-04).** It corrects
> facts in §0–§3, amends E2 and E7, refines §9.2 (a name is convergent *relative to a declared function, declared
> inputs and one hash format*), re-reads the data-exchange authority axis in those terms, and settles what the
> repository draft's head pin is. **Where §11 and an earlier section differ, §11 holds.**
> **§11.1's naming rule was drafted as a proposal and declined the same day:** at the protocol layer every value
> is a hash or a signed statement, and *computed correctly* is a reader's model above it. It stays an interpretive
> aid here, not a rule. **§12 reads the design as an actor system**: messaging is the base model, publication its degenerate case.

**Kind**: exploration · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever writes the repository convention, the recipe and build-provenance types, or the lowering of a
tree to one file; and the seats building repositories, builds and app forking against this corpus.

**Why now.** An app seat asked three questions about its build layer: which bytes a tree snapshot is as one file;
which proposal owns a recipe input's entity name and the mapping from its build record to a provenance attestation;
and who owns a native builder. An earlier pass answered the first from a summary of this corpus, as *"a small
widening of `.entsite`"*. That answer was withdrawn unread: it had not looked at how the seat actually builds, how
apps fork, how forges and build systems do this, or what the implementations hold. This document is that reading.

**How it was read.** Four passes, each from primary sources: the app seat's tree (code, schemas, measurements); this
corpus across all four regions of the search path (specs and guides, proposals, research, register and maps; the
pre-split archive; the paper notes; the sibling seats' and meta repositories' trees); the implementations' source
code; and the outside field (git, forges, AT Protocol, Nix, Guix, rebuilders, SLSA, Sigstore, canonical archive
formats, the GPL). Claims about an implementation name the file and symbol, read 2026-12-04. Claims about the field
carry links in §3; those not re-verified are marked *(unverified)*.

---

## §0 Summary

1. **Nothing anywhere records who changed what, and when, in a form another peer can check.** In all three core
   implementations a version entry is `{root, parents}` and the commit message is accepted and dropped. The only
   author and time record is each peer's own HISTORY transition: local, unsigned and not linked to versions. The
   only design for a shared, signed record is `PROPOSAL-APP-CONVENTION-REPOS` §3.3, and nobody has built it.
2. **Forks are implemented nowhere.** Divergence is implemented (a multi-parent DAG with conflict entities, in all three cores),
   but no implementation has a fork, and the app seat's catalog has no publisher, version, succession, signature or
   source field. An app's id is a flat name that also keys the person's data, so two authors who publish the same
   name share a workspace.
3. **No implementation links a binary to its source by record.** Four separate publishing roads exist, and none
   carries a source reference. No one creates the signed substitute entry that would make a published tree
   fetchable by other peers.
4. **The field converges on six lessons** that bear directly on this design (§3): identity is the canonical tree's
   hash and every transfer encoding drifts; a fork is a namespace over shared storage; authorship is a signature by
   the actor, inside the change or in a separate record pointing at it; the whole set of refs is signed, root
   included, with downgrade refused; a build's trust object is the mapping from request to output, and agreement
   among independent builders has failed every time it was not wired into the accept path; a hash names source
   but does not offer it.
5. **Our own corpus has errors on exactly these questions** (§5): the site bundle restates an envelope shape the
   core no longer has; the repository draft rejects the archive's metadata design with an argument that does not
   hold, without citing it; no format pins the hash a reproducible bundle is compared in; a tree carries no file
   mode; and two of our records credit the app seat with designs that are ours or that do not exist.
6. **The app seat's question 1 is larger than it was answered.** Their source trees are a chosen subset of one
   commit's paths, and one is not from git at all. A lowering has to name a projection of a revision and a tree
   with no history, not only a revision root (§6, D1).

---

## §1 What exists — normative, proposed, built

| subject | normative (`specs/`) | proposed | built |
|---|---|---|---|
| **version** | `EXTENSION-REVISION` 3.17 §1.2, §2.1: `{root, parents}`, location-independent, *"no prefix, author, timestamp, or message"* | REVISION H-1 (retention, closure of a version, §8.6) | go, rust, py: `{root, parents}`; 19 operations; branches, tags, remotes as refs |
| **who / when** | REVISION: *"metadata is tree content … by application convention"*; §4.4.1 `message` *"not stored"*; §6.1 points at HISTORY; §8.5 `lww` blocked for want of it | `PROPOSAL-APP-CONVENTION-REPOS` §3.3 `commit {version, author, ?message, ?authored_at, ?committer}`, signed, beside the prefix | **nothing shared.** HISTORY transitions carry `author`, `timestamp` per path, per peer, unsigned. The message is dropped in every core and in `entity-vcs` |
| **divergence** | REVISION §3.3–§3.4 (`diverged`), §5 strategies, §8.7.3 grafting independent DAGs | — | all three cores. Under the default three-way strategy only one core merges field by field; the other two record a conflict (other strategies resolve in all three) |
| **fork** | TREE §3.3a: *"forking would be two roots for one tree"* (as a hazard) | REPOS §4.3 (new repo, `upstream` pointer, nothing copied); §3.2.2 *"different, not newer"*; APPLICATION R18 (a fork is a different app) | **none** |
| **tree as one file** | `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0–§6.1 `.entsite`, sites only | REPOS §4.2 (root becomes a revision entry, with declared `ancestry`); BRIDGE-NIX §4.3 (*"the single open dependency of the entire graft"*) | none to spec. The app seat names trees by the sha256 of a `git archive` tar |
| **source fetch** | `EXTENSION-SUBSTITUTE` §7.1 Mechanism A; §4: no bare-hash wildcard | REPOS §4.1 (clone is a refs-walk); BRIDGE-NIX §3.1a | An early publishing prototype emits the layout. Consulting a signed source entry: go wired, rust verifies but is not installed as a resolver, py SDK helper only. **Creating one: nobody** |
| **build provenance** | `EXTENSION-ATTESTATION` 1.10 (Draft) as a primitive; **`build-provenance` not registered** | `PROPOSAL-EXTENSION-PACKAGE` §2 (held); the bridge-pair chain (per-hop attestation, lanes, witness count) | none. The app seat's `used` record is unsigned and kept on the device |
| **published head** | TREE §3.3a signed `published-root` | REPOS §3.2 `head-pin` | An early publishing prototype signs a root over one prefix and publishes no history (§11.3: a proof of concept, not a reference) |
| **git** | REVISION §10.1 mapping (import writes metadata to *"application convention paths"*) | `PROPOSAL-EXTENSION-BRIDGE-GIT` DRAFT 1 (signed `equivalence`, Form W / Form C) | the app seat's in-browser git app records git's own author lines; nothing at the entity level |

Also found while reading: `entity-vcs` (a command-line tool shipped by an SDK seat, not by the app seat) is 600
lines with no tests, unchanged since the 0.8.0 kernel, and deleted files are never unbound. Branch, merge and cherry-pick are reachable today through the shell's `revision` command,
not through `entity-vcs`. Hosting checks what it serves by md5 per key, not by content address.

---

## §2 The app seat's build and app model, as built

Read from its tree, 2026-12-04.

**The recipe.** `recipe: 1`, a closed field list, an unknown key refused; its identity is the sha256 of a canonical
JSON form. A `tree: true` input is `{name, path, sha256, required, tree, commit}`: *"a source tree is named by its tar's
sha256"*; `commit` is optional, checked against the tar's pax header and not carried. **There is no field for an
entity name.**

**What a tree is, in practice.** The tars are made by `git archive <commit> <path> <path> …`, so a tree is **a chosen
subset of one commit's paths**, not the commit's tree. One input (a Python wheel set) is a deterministic tar with
**no commit at all**. `git archive` output is not byte-stable across git versions (§3.1), so the name breaks under a
git upgrade on the maker's side.

**Nix already computes an identity that survives this, and nobody keeps it.** The machine writes
`builtins.path { path = ./src; name = "<build.name>-src"; }`, so the derivation names the unpacked tree by a NAR hash
of the directory. That hash depends only on the tree (and on `build.name` in the store path). The build record does
not keep it.

**The build record (`used`).** It carries the recipe, input sha256s, the package closure, the engine, the runner, the
outputs, stdout and stderr. **It does not carry the commit, the sandbox, any builder or observer identity, or any
signature.** The seat measured that an unsandboxed Nix build silently produced different bytes (a random build
directory reached the linker flags and then the compiler's action id), so the sandbox must be in the record. Their
documents disagree on whether the in-tab build is sandboxed at all; that is unresolved on their side.

**The measured agreement.** Go and C peers build in a browser tab and in native Nix to the same derivation path,
output path, NAR hash and per-file hashes. The second build is **the same derivation file re-run by a second Nix**,
not a second party interpreting the recipe. That is evidence of determinism, not of independent agreement.

**The catalog and forking.** The published catalog lists 68 apps with name, description, reach and assets. **It has no
publisher, version, succession, signature or source field.** Forking today is copying an app's published page into
a folder named `Apps/<id> (2)`. Planned forking reuses REVISION §7.3's cross-prefix import. The app id is a flat slug
that keys the person's data; the seat's own model says a fork cannot say what it is.

**Who signs.** Nothing in the seat signs anything; signing is designated a host act, never an app capability.

**What the apps assume of a host.** A sandboxed iframe with an opaque origin and a small `postMessage` contract
(`ready-for-init`, `init`, `state`, `destroy`, `error` and a few more), plus opt-in extensions for assets, files, a
workspace and a file picker. The seat classifies its SDK by what another runtime would have to reimplement: the
contract is about 7% of it, the browser's realization about 16%. The tab build executor is browser-only.

---

## §3 The field

### 3.1 Identity versus transfer encoding

- **Git** names objects by the hash of a canonical, minimal tree: sorted entries, five modes, no timestamps or owners.
  Packs, bundles and archives are transfer encodings whose bytes depend on heuristics and versions.
- **`git archive` broke the world once.** Git 2.38 moved to an internal gzip; when GitHub deployed it on 2023-01-30
  every generated tarball checksum changed and Bazel and Homebrew builds broke. GitHub rolled back and promised one
  year of stability; that lapsed in 2024 and no newer guarantee was found. Git documents archive output as not stable.
  (<https://github.blog/open-source/git/update-on-the-future-stability-of-source-code-archives-and-hashes/>,
  <https://lwn.net/Articles/921787/>)
- **Nix** pins the NAR hash of the *unpacked* tree, not the tarball, so a compressor change does not break the pin.
  NAR is canonical by construction: three node kinds, sorted entries, length-prefixed framing, no ambient metadata.
  It is a single linear stream, so it has no internal dedup.
- **IPFS UnixFS** shows the opposite failure: one file has many identifiers, because the chunker and DAG layout are
  choices. CAR block order is unconstrained, so a CAR is not canonical.
- **BLAKE3 with Bao-style outboards** gives one root per byte string and verified range reads from any holder, at
  the cost of fixed leaves (no shift-resistant dedup). *(details unverified)*
- **The hash algorithm must be self-describing from the start.** Git's SHA-1 to SHA-256 move is in its ninth year;
  the largest forge opened SHA-256 hosting only on 2026-12-03, as a public preview for new repositories, with no
  conversion of existing ones
  (<https://github.blog/changelog/2026-12-03-sha-256-git-repositories-are-now-in-public-preview/>).

### 3.2 Forks, refs and authority

- **Radicle**: every peer's refs live under their own namespace in one shared object store, so a fork is a namespace,
  not a copy. The repository id is derived from the hash of its root identity document, which lists delegates and a
  threshold; since 1.3 the canonical ref for a pattern is computed from a threshold of delegates (heartwood: release
  tags need 2 of 3). Each peer signs its whole ref set, and the root identity ref was added to that set (1.1.0) to close a
  grafting attack. That did not close every attack: a replay against the signed ref set was disclosed in March
  2026 and fixed by a parent pointer on the signed refs (`sigrefs-parent`), not by a counter. Issues and patches are signed commit DAGs. (<https://radicle.dev/guides/protocol>,
  <https://radicle.dev/2025/08/12/canonical-references>)
- **Tangled** (an AT Protocol forge) moved issues, pull requests and comments into git object chains on the hosting
  node in its 1.0 release (2026-10-30), and has every author write an attestation record **to their own account
  repository** pointing at the exact record version. The host holds the data; the author's own signed repository
  holds the proof of authorship. (<https://tangled.org/blog/forge/>) How forks are represented is not stated there; a fork
  appears to be an ordinary repository with a `source` field *(unverified)*.
- **ForgeFed** remains a pre-1.0 vocabulary with experimental deployments; authority is server-asserted by URL.
- **Software Heritage** splits intrinsic identifiers (SWHID, now ISO/IEC 18670) from extrinsic provenance (origin
  and visit). Forks dedup automatically at every shared node.
- **Jujutsu** carries a stable change id inside the git commit header, separate from the content hash; **Pijul**
  puts the author's key inside the hashed change and keeps the key-to-name mapping as a separate signed record.
- **Guix** authenticates a channel by checking each commit against the authorization list in its **parent**,
  starting from an introduction (first commit plus key), and refuses any update that is not a descendant of the
  current state. (<https://arxiv.org/abs/2206.14606>)

### 3.3 Who and when

Two proven shapes, and one gap:

- **The author's key inside the hashed change** (Pijul; Radicle's collaborative-object changes).
- **A separate record, signed by the author, pointing at the content hash** (Radicle signed refs; Tangled's
  attestation records; Nix and Guix narinfo signatures; in-toto statements).
- **AT Protocol keeps a signed current state and no history** (`prev` is null in repository v3), so it cannot
  answer *who changed this, when*. Its permissioned spaces (a proposal, not yet specification) leave private content unsigned in the first draft, so that a
  person cannot be proved to have written it: a signature is non-repudiation, which is not always wanted.

Git's author line is free text anyone can write; a git signature covers the committer's claim, not the author's.
Time is self-asserted (git, Fossil), a logical clock (AT Protocol), or attested by a third party (Sigstore's
timestamp authority).

### 3.4 Builds and agreement

- **Nix** signs `1;<storePath>;<narHash>;<narSize>;<references>` and accepts a path if **any one** trusted key signed
  it. Content-addressed derivations, whose signed object is the *realisation* (derivation output → content path),
  are still experimental. *(No substitution-time threshold in mainline Nix found; unverified.)*
- **Trustix** had the right design: each builder keeps a signed append-only log of input hash → output hash, and
  clients vote M of N. It went dormant, because it was never wired into the substitution path.
- **Debian** rebuilds what it ships (about 95–96% reproducible across the archive, about 98% for
  architecture-independent packages) and since May 2026 its migration gate blocks non-reproducing packages, on the
  results of one rebuilder service.
- **SLSA** trusts a builder's identity, not agreement among builders; v1.2 added a source track (immutable retained
  history at L2, two-party review at L4). Bazel's action cache entries are unsigned.
- **Lesson:** the signed object is the build trace — *(recipe, input closure) → output tree* — and agreement among
  independent builders must sit in the fetch-and-accept path, with each builder's identity and environment
  recorded, or it will not be used.

### 3.5 Source availability

GPLv3 §6(e) permits peer-to-peer conveyance if peers are told where the Corresponding Source is offered under §6(d),
and the scripts that control compilation are part of that source. **A content hash names the source; it does not
offer it.** Someone must commit to keeping it available.

---

## §4 What this corpus already decided or studied

The register's `SC-*` family (supply chain), `PA-11`–`PA-17` (forges), `LK-21` (what content-addressed systems at
scale do for lookup), the federated-repositories exploration (Radicle, ForgeFed, two disclosures), the source-door
exploration, the graftable-substrate exploration, the bridge-pair, BRIDGE-GIT and BRIDGE-NIX drafts, and PACKAGE.
Decided at this team's direction: repositories and builds are first-class rather than an app abstraction; a git
form is a lowering, never an identity; a build substrate that can close over its inputs can be grafted; the recipe
vocabulary is open and follows the app seat's building. The pre-split archive holds a git and Nix bridge design and
an entity build system (v5.0 roadmap), and the structural-version-entries proposal that moved metadata out of the
version entry (§5, E2).

---

## §5 Errors in this corpus, found by this reading

| # | where | what is wrong |
|---|---|---|
| **E1** | `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0 | Restates the core envelope as `{envelope_hash, root: content-hash, included}`. The current core's `system/envelope` is `{root: core/entity, included}`; `envelope_hash` occurs nowhere in the core specification. The shape is from a superseded core line. Generalizing `.entsite` starts by correcting this. |
| **E2** | `PROPOSAL-APP-CONVENTION-REPOS` §2.1 | Rejects in-tree commit metadata as *"circular … every commit is followed by a commit about the previous commit"*. The archive's structural-version-entries proposal (implemented, its §S2.1–§S2.2) put metadata at `{prefix}.meta/{version}/{peer}/` and accepted that the record for version N lands in N+1. That is a lag, not a loop: nothing requires N+1 to get a record. The draft does not cite the proposal. Its conclusion may still stand on other grounds (D2), but the stated reason does not. **Amended (§11.4):** that metadata pattern is the proposal's *informative* §S2 (*"it does not mandate it"*); what was implemented is the structural entry. The same proposal's deferred-conventions section also lists paths *outside* the versioned prefix as an option, and live REVISION §6.1 places per-version timing in HISTORY. The archive chose no placement. |
| **E3** | `.entsite` §6.0–§6.1, REPOS §4.2 | Neither pins the content-hash format a bundle is compared in. REVISION §2.1 says peers on different formats produce different version hashes, so *"byte-identical across implementations"* holds only within one format. |
| ~~**E4**~~ | ~~TREE, CONTENT, `DOMAIN-LOCAL-FILES`~~ | **WITHDRAWN (§8.1).** It said a tree lacks a file mode and that the executable bit a build needs has no home. That is git's and NAR's model, where the tree stores a mode. Here a tree binds paths to typed entities, and whether something executes is decided where it is handed to an operating system: the lowering or materialization that writes it out, driven by the entity's type. No field is missing from the tree. |
| **E5** | `PROPOSAL-EXTENSION-PACKAGE` | §3 allows `git` as a source subgraph type, which contradicts the later rule that a foreign name never takes an input position; §7 calls HISTORY a transparency-log analogue, which the register refutes (HISTORY includes rollback); it pins ATTESTATION *"v1.3 Active"*, and the live document is 1.10, Draft. |
| **E6** | the source-door exploration §3A; tracker credit row | Described the app seat's catalog as *"a deployed single-publisher, linear-history repository convention"* and credited it with succession, *"different, not newer"* and per-input reproducibility. Those are this corpus's application-convention terms, which the seat cited; the deployed catalog has none of them. |
| **E7** | `ROADMAP-APPLICATIONS`, the building map, `GUIDE-SHELL-FRAMING` §9.2 | Stale against the 11-28 drafts: REPOS is called zero design; the bridge namespace is called undecided (the bridge-pair draft decided `bridge/<substrate>/…`). **Amended (§11.4):** the map already names `entity-vcs`; the guide's sentence that no `entity-repo` exists is literally true and omits that `entity-vcs` ships, so the guide is incomplete rather than false. |

---

## §6 The six design questions

Each is placed on the composition ladder. Options are stated with what each rests on; **none is chosen here.**

### D1 — What names a source tree, and what is its one-file form? (the app seat's question 1)

**What must be named:** a revision's whole tree; **a projection of a revision** (a chosen subset of its paths); and
**a tree with no history** (a wheel set, a vendored dependency).

- **Rung 2, a composition.** A projection is a tree. Its name is the root of a trie built over the selected
  `path → hash` bindings, which TREE already defines. *Which revision and which paths it came from* is a record
  beside it, `{revision, paths} → root`, checkable by anyone holding the revision. A history-less tree is named the
  same way, by its root. **No new identity is needed**: the name of any source tree is a tree root.
- **The one-file form is a lowering, never an identity** (field lesson 1; this corpus's git ruling). The open
  question is whether there is **one canonical lowering** (`.entsite` generalized: corrected envelope per E1, pinned
  hash format per E3, a defined file entity and mode per E4, chunking pinned) **or one per consuming system** (an
  entity bundle; a NAR for Nix, which the app seat's machine already computes; git objects), each a signed
  correspondence to the tree root under the bridge-pair draft.
- **What stays the app seat's:** whether their recipe's input carries the tree root as a third field beside the
  tar's sha256 and the commit.

### D2 — Who changed what, and when

- **Shape.** The field's two working shapes (§3.3) both map onto existing parts: **a commit record signed by its
  author, pointing at the version hash** (REPOS §3.3 over the core's detached signature) is rung 4; **the author's
  key inside the hashed change** is ruled out by REVISION's structural version entry, which every core implements.
- **Placement.** Beside the versioned prefix (REPOS) or inside it, one version late (the archive). The arguments that
  survive E2: inside, two repositories with identical content no longer share a root, forks stop deduplicating at
  the root, and a build's source reference names metadata as well as content; beside, the record is signed by its
  own author and a version can carry several authors' records without merging them. **Neither argument has been
  weighed against the archive's own reasons yet.**
- **Roles.** Author and committer (whoever applied the change) as separate signed roles, which git conflates.
- **Time.** Self-asserted in the record; ordering comes from the DAG; a third-party timestamp is optional and
  separate. Whether a merge strategy may ever read it (REVISION §8.5's blocked `lww`) is a separate decision.
- **Who sees it.** Whether every record is signed (non-repudiation) or a class of private content is not (§3.3).

### D3 — What a fork is

- **Rung 2.** A fork is a new repository under its publisher's namespace, sharing content by hash (REPOS §4.3), with
  a pointer to what it came from. Divergence is already a DAG relationship.
- **Open: repository identity.** Publisher plus id (REPOS), or a content-derived id from a root identity record with
  delegates and a threshold (Radicle; REPOS Q2). The second lets *canonical* be computed rather than located, and maps
  onto capabilities.
- **Open: the app case.** An app's identity must not be a bare slug (the app seat's open item); it is the same
  question as repository identity, one tier up.
- **The ref set.** Sign the whole set including the root, and refuse a head that does not descend (REPOS §3.2.2 has
  the second; the first is not stated).

### D4 — What a build attests, and when it is accepted

- **The trust object** is the build trace, *(recipe, input closure, environment including sandbox) → output root*,
  signed by the builder (PACKAGE §2's `build-provenance`, not yet registered; the bridge-pair chain for multi-hop).
- **Independence must be declared**, not assumed: builder identity and environment in the record. A re-run of one
  derivation file by a second copy of one tool is one lineage.
- **Acceptance.** An M-of-N rule over builders, **in the fetch-and-accept path** (SUBSTITUTE), or it will not be
  used (Trustix). Whether that path belongs to SUBSTITUTE or to the consumer is open.
- **The app seat's question 2** (which proposal owns the input's name and the record-to-attestation mapping) is
  answered by deciding D1 and this.

### D5 — Who builds natively (the app seat's question 3)

An ownership question before a design one: a builder that runs a recipe outside a browser, writes the same build
record, and is a second independent party. **It is not a spec question**; who staffs it is a priority decision.

### D6 — Keeping source available

A published binary carries a reference to its source tree root, its recipe and its lock inputs; a hash alone is a
name, not an offer. Availability is a retention commitment by the publisher (REVISION H-1's closure of a version is
the unit). Where the published source is hosted is outside this corpus.

---

## §8 Re-read against this system's own semantics (2026-12-04, later)

### 8.0 The semantics, from the text

- **The universal tree and local-view authority** (core §1.4). Every path is `/{peer_id}/…`. A peer's local view
  holds its own namespace, where it holds the key and is the authority, and cached copies of other peers'
  namespaces, which are *"structurally identical to that peer's own authoritative namespace"* and differ only in
  authority. Alice caching Bob's data binds it under `/bob_id/…` in her tree: it cannot collide with anything of
  hers. Storage is `path → hash` over a deduplicating content store (§1.7), so the same content under any number of
  namespaces is held once.
- **Versioning is per namespace by default** (REVISION §8.7.2). My view of Bob's history lives at
  `/{me}/system/revision/{H}/…` with `{H}` the hash of *his* prefix: his history in my tree, owned by me as a view,
  authored by him.
- **Following is the reader's act** (REVISION §6.3). B subscribes to A's head; A *"doesn't know or care who's
  watching"*; B fetches, then merges into its own DAG by its own strategy. Merging is how B *chooses* to converge;
  nothing obliges it.
- **Version entries are location-independent** (REVISION §7.3): the same version entry, the same DAG, mounted at a
  different prefix. Two peers that share history share version hashes, wherever they keep them.
- **A peer's statement about its own tree is signed once**: `system/peer/published-root` (TREE §3.3a) over a trie
  root with `seq` and `predecessor`. Everything under it is authenticated by the hash walk.
- ~~**Messaging is the same shape.** A party writes in its own tree; the other reads it, or is told to read it
  (INBOX delivery).~~ **Corrected (§13.1):** a message is an EXECUTE sent to a peer, answered by a response its
  responder signs; asynchronous delivery is an authenticated EXECUTE into the recipient's inbox under a deliver
  token (`EXTENSION-INBOX` §1.1). Writing in one's own tree for others to read is static publication, the
  degenerate case.
- **Metadata is tree content** (REVISION §1.2): the version entry is structural; author, time and message are
  entities, added on top of the content change. It always was.

### 8.1 What this withdraws

- **E4** (a file mode in the tree). See the withdrawn row in §5.
- **D3's "repository identity independent of its publisher"** (Radicle's id from a root identity document). A
  repository is a prefix in its author's namespace: `/{alice}/projects/foo/` *is* its identity, and its authority is
  Alice's key. Shared ancestry between two repositories is not an identity question: it is visible in the version
  hashes they share.
- **D4's "an M-of-N builder threshold in the fetch-and-accept path".** Each builder is an authority over its own
  namespace and writes its build records there. A consumer caches the builders it cares about and decides what it
  accepts. Agreement among builders is the consumer's reconciliation policy over several authorities' trees, the
  same act as deciding what to merge. It is local, as SUBSTITUTE §4 already makes trust local (no transitive trust).
- **D2's "author and committer as separate signed roles".** Git needs two roles because one commit object has one
  slot. Here, anyone who has something to say about a version writes it in their own namespace; a second party's
  statement about the same version is simply a second authority's record.

### 8.2 D1–D6, re-read

| | the question | what the semantics already answer | what is genuinely left |
|---|---|---|---|
| **D1** | naming a source tree | **Its trie root.** A projection (some of a revision's paths) is a tree its author writes in their own namespace; its root is its name; which revision and paths it came from is a record beside it, by the same author. A tree with no history is the same. | The one-file form for systems that are not entity-native (Nix, git, a tarball). That is a lowering at a boundary, never a name, and whether there is one canonical lowering or one per target is still open. `.entsite`'s envelope shape (E1) and hash format (E3) must be corrected whichever way it goes. |
| **D2** | who changed what, when | **Entities the author writes in their own namespace, keyed by the version they describe.** Each author's records sit in their own tree, so two authors' records about one version never conflict and nothing needs merging. They are authenticated as everything else in that namespace is: under the author's published root, or by a detached signature when carried alone. Whether the records sit inside the versioned prefix (one version late, as the archive did) or beside it is the author's layout, not a protocol question. | A convention naming the record type and its path, so two hosts read each other's. Nothing more. |
| **D3** | what a fork is | **Bob caches Alice's prefix under `/alice/…` (no conflict), imports it into his own prefix (REVISION §7.3: same version entries, same DAG), and commits on top.** He owns his tree. Alice may follow Bob's and merge what she chooses into hers. *Canonical* is whatever a reader follows. A pull request is Bob telling Alice to read his tree (INBOX), and the gathered-queue design in the repository draft §6.3 is already this shape. | Nothing at the protocol layer. A reader-side display rule ("this head does not descend from the one you hold") is REVISION's own `check_relationship`. |
| **D4** | what a build attests | **A builder writes, in its own namespace, its record of (recipe, inputs, environment) → output root.** Readers cache the builders they trust and accept by their own policy, exactly as they choose what to merge. | The record's type, so two builders' records are comparable, and the environment fields that make two records evidence of independence. `build-provenance` (PACKAGE §2) is the candidate home. |
| **D5** | who builds natively | Unchanged: an ownership decision. | — |
| **D6** | source availability | **The author's own tree is the offer**, and every cache of it is another holder. What a hash cannot do is promise retention: that is the author's (or a publisher's) commitment to keep the closure of a version, which REVISION H-1 already defines as a unit. | Whether a published binary must name its source root and recipe, as a convention. |

### 8.3 The repository draft, read the same way

`PROPOSAL-APP-CONVENTION-REPOS` DRAFT 1 starts from the right place (§1.2: *"the author is the namespace"*) and its
contributions design (§6: a contributor's series in the contributor's namespace; a gathered queue in the gatherer's)
is exactly this system's shape. Several of its records restate, under new types, what the namespace and REVISION
already hold. Each is a candidate for removal in DRAFT 2, to be checked against the text before it is cut:

| draft element | what already holds it | disposition to examine |
|---|---|---|
| `repo.publisher`, `repo.id`; identity `{publisher, repo_id}` | the prefix's absolute path: its first segment is the publisher | identity is the path; keep only descriptive fields (name, readme, license, default branch) |
| `head-pin` (signed, per branch, with `prior`) | REVISION's head and branch pointers in the author's namespace (`system/revision/{H}/…`, public by convention, §12), authenticated by the author's published root (`seq`, `predecessor`) | **check** whether the published root's prefix covers the author's `system/revision/` state; if it does, the head pin is a second signed pointer for one fact |
| `repo.upstream` | the shared version hashes in the DAG | "what I forked from" is a plain record Bob may write; it is not needed for anything to work |
| Q2: an identity independent of the publisher | shared version hashes | not needed (§8.1) |
| `commit.committer` (Q4 already doubts it) | a second authority's own record | cut |
| per-record detached signatures on commit records | the author's published root covers everything under it | needed only for records carried apart from their root, which SYSTEM-DATA-EXCHANGE §2.2 already provides for |
| §2.1's "circular" argument | — | wrong (E2); the placement is the author's layout (D2 above) |

### 8.4 Why §6 went wrong, recorded for the next reading

§6 took the field's solutions as the design space and placed our parts into it. The field's systems mostly have
**one shared mutable place** (a repository, a ref set, a cache) and must then decide who may write it, how to sign
it and how to agree on it. This system has **no shared mutable place**: every writable path has exactly one
authority, and everything else is a reader's cached view. Most of the field's machinery (delegate thresholds,
signed ref sets, repository ids, committer roles, a threshold inside the fetch path) exists to manage a shared
place this system does not have. **The field's lessons that do transfer** are the ones about content, not
authority: identity is the canonical tree's hash and never a transfer encoding (§3.1); a hash names source but
does not offer it (§3.5); a builder's record must say enough about its environment to be evidence (§3.4).

## §9 The pattern: one exchange loop over coordinates

### 9.1 The statement

Take a path and drop its first segment. What remains, the peer-relative path, is a **coordinate**: a place in the
tree that several peers can each bind. **Two peers agree at a coordinate when they bind the same hash there**, which
for a prefix means the same Merkle root, so agreement and divergence are detected by comparison, never by a log.
**Whether agreement is expected there at all depends on the kind of name (§9.2), and seeking it is a decision.**
Every authority writes only in its own namespace. Everyone else learns it by asking that authority under the
grants it gives (or, in the degenerate case, by reading what it published; §13.1), caches it under that namespace with no conflict, follows it if they choose, and reconciles into their own
tree by their own rule. A small set of peers that keep in touch this way, each asking the others under the grants
they hold (or, in the degenerate case, reading what each has published), is the whole network at its smallest. Anything larger, up to a shared search index, is the same loop
over more peers and more coordinates.

### 9.2 ⛔ Two kinds of name, and confusing them is a category error

An earlier version of this section said *"a path you choose yourself is owned by you"* and that comparing two
peers' `projects/foo/` reports divergence *"where there is no shared subject at all"*. **Both are wrong, and in the
same way:** they treat agreement as a property of the path, when agreement is a peer's decision.

| | **convergent name** | **asserted name** |
|---|---|---|
| examples | a content hash; a deterministic build's output for one recipe key; an index shard computed by a pure function | `projects/foo/`; where anything is placed in a tree; what a peer says Project Foo is |
| what fixes the answer | construction: there is one right answer | the peer saying it |
| two peers differ | **one of them is wrong** | **both can be right**: each states what is true in its own tree |
| divergence is | an error to find | expected, and still detected and reported; **its meaning is the reader's to decide** |
| agreement comes from | computing correctly | **a decision to converge** with a chosen party |

**Nobody owns a coordinate.** *(§11.1: "path" in the first form of this sentence contradicted core §1.4, under
which every absolute path has exactly one namespace authority. The precise form: every statement has exactly one
author, the key holder of the namespace it is made in; no coordinate has an owner.)* Every peer asserts its own
tree; a path in it is that peer's statement, and nobody else has to agree. Alice's `projects/foo/` and Bob's `projects/foo/` are two assertions. A reader comparing them sees divergence,
correctly, and that tells it nothing about who is right, because nobody is. If I work with Alice on Project Foo, I
converge with Alice: I follow her tree and reconcile into mine. If I work with Bob's version, I converge with his. My
own tree may call it something else entirely. **The convergence layers exist to carry those decisions**, and nothing
in them decides on anyone's behalf.

**Where convergent names matter, they are what the system leans on**: the version DAG (a version entry is a hash of
`{root, parents}`, so two peers that merged the same inputs hold the same version), deterministic builds, and any
structure whose name is computed from content. There, a peer that does not converge is wrong, and that is what makes
reproducibility checkable.

### 9.3 What agreement needs, without a centre

The field's answer to agreement is a central server. The question here is how to reach it without one, efficiently:

- **Nobody holds the whole network.** A peer needs to know enough to reach the parties it works with, through a chain
  of peers if necessary.
- **Most agreement is small.** Real work is a handful of people agreeing on the state of one repository. Anyone else
  may read it, follow it, republish it; none of that requires them to agree.
- **A peer need not be live** (the degenerate case, §12.2: an implicit public grant). Publishing a tree statically (a CDN, a bucket, a web origin) is enough to take part:
  others read it and pull it when it changes. An offline peer's output can be republished by another peer as that
  peer's own statement of what it read. This is how git is used in practice, and how this corpus's seats coordinate.
- **Divergence is reported, always.** What it means is decided by the reader, by the kind of name (§9.2) and by whom
  the reader has chosen to converge with.

### 9.4 The corpus holds one design of this loop, and it is a candidate, not the answer

The data-exchange proposal (`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`,
"DX"; its closure chapter landed as `SYSTEM-DATA-EXCHANGE`) names the parts of the loop: what is being followed
(subject), where it can be read (source), how currency is checked (witness, by comparison), how far a reader has got
(position, on the reader and subject pair; this corpus's tracker watermarks are exactly that), the standing decision
to follow (intent), and what an arriving change means (the convention's lowering). Its closure property, that what a
peer gathers it may republish as the same kind of object, is the road to shared indexes.

**Its concepts look right; its mechanics are not settled.** Its SDK entry point is unwritten, its placement is an open
decision, its revisions have been corrected by every build round, and its authority axis (`owned`, `shared`,
`ownerless`) must be re-read against §9.2: an axis that classifies *paths* by ownership carries the error that section
corrects. Whether that axis is really *the kind of name* plus *whom a reader converges with* is the first question for
the next review. **Nothing here commits a product to DX's current text.**

### 9.4a Each product, read with §9.2

| product | the name | divergence means | agreement is |
|---|---|---|---|
| **messaging** (an EXECUTE to a peer; an outbox is the static form) | asserted: the sender's signed request | a reader is behind that author | receiving it; the watermark is the reader's position |
| **a repository** | asserted: what its author says it is | readers hold different heads, or authors differ | a decision to converge with chosen authors, reconciled into one's own tree |
| **a fork** | asserted: the forker's own | expected | — ; related to the original through shared version hashes (convergent) |
| **a team project** | asserted, by each member | reported between members | the team's decision to converge, by a rule the members follow |
| **a git bridge** | an observation of an external system, under an external name | an observer is stale, the remote moved, or an observer is wrong about it | comparing observers; the git object id is the external, convergent witness |
| **a build** | **convergent**: (recipe, inputs, environment) → output | the build does not reproduce, or a builder is wrong | computing correctly; each consumer decides what it accepts |
| **an index** | convergent if it is a pure function of declared inputs; asserted otherwise | inputs or function differ, or someone is wrong | choosing indexers; merging indexes into a new one |

### 9.5 What is missing, common to all of them

These are the real design items, in the order the rest depend on them:

1. **The naming rule** (§9.2), written once: which names are convergent (computed from content) and which are
   asserted, and what a reader does with divergence in each case. Without it every convention re-decides it.
2. ~~**The agreement question a peer can be asked**: an operation returning a prefix's fingerprint (its root) without
   enumerating it.~~ **Withdrawn (§13.3): the operation exists.** `system/tree:snapshot` takes a prefix and is
   authorized as a `get` over it (`EXTENSION-TREE` §3.2, §11); a tracked root is one `get` at
   `system/tree/root/{P}` and is subscribable (§3.4.1); for a versioned prefix the head already names the root. What
   is left is cost, and §3.4's incremental maintenance is the specified answer to it.
3. **The loop's mechanics, measured**: how following, position and reconciliation actually run, at what cost, over
   live and static sources. `SDK-DATA-EXCHANGE` is one proposed form of the entry point; it is unwritten, and the
   mechanics should be settled by building and measuring before any form is fixed.
4. **Team convergence in practice**: how a small group decides to converge on one state and what rule they follow;
   DX §6.5 states one version of the obligations, and only the file hub has exercised anything like it.
5. **The records**, which are the only product-specific design left: a commit record (D2), a build record (D4), a
   bridge observation, an index shard. Each is vocabulary on the loop, not a mechanism.

### 9.6 Why repositories are a good first instance

A forge exercises every part of the loop: asserted names (a repository, a fork), team convergence (a project with
several maintainers), an external system (the git bridge), convergent names (builds, the version DAG), and gathering (a contribution queue, already designed in the repository draft §6.3 as a gatherer's own record). A
search index needs all of that plus scale. Working repositories through the loop first tests the naming rule, the
agreement operation and the loop's mechanics on a product whose correct behaviour everyone already knows.

## §10 The build system: the direction this has to serve

Stated so the next design round works toward it:

- **Several build tools behind one abstraction.** Nix, Guix, and a deterministic build of this project's own. The
  third exists to force the abstraction to be right: any tool that offers the same guarantees (a closed set of inputs,
  a recorded environment, a reproducible output) should connect the same way. The record a builder writes (D4) and the
  lowering at the tool's boundary (D1) are where the abstraction lives.
- **Browser builds and native builds are two runners of one recipe, and must be shown to connect.** Today the measured
  agreement is one derivation re-run by a second Nix (§2). A native runner may be a desktop process driving virtual
  machines and may never touch a browser host. Both write the same kind of record into their own tree; agreement
  between them is a convergent-name check (§9.2).
- **Publication is the same loop.** A runner that is offline publishes its tree when it can; another peer, such as a
  browser host with a CDN, may republish that output as its own statement of what it read. Consumers pull from
  whichever source they reach and verify by hash.
- **The end-to-end demonstration** this serves: a build published into the system, downloaded, run, and served from
  the system, including the site; possibly for fewer architectures than the full set.

## §7 What this does not establish

It does not choose between any options above, measure any implementation's performance, or read the app seat's
running code beyond its source text. The field facts marked unverified were not re-fetched. The file-sync
measurements found on the way (pull time linear at about 0.65 ms per file; about 410 stored trie nodes per write on
one implementation's merge path; a predicted break near 12,000 files) belong to the file-sync review, not here.

## §11 The audit (2026-12-04, the following session)

§1–§10 were checked against the text they cite: the core specification, `EXTENSION-REVISION`, `EXTENSION-TREE`, the
data-exchange proposal, the repository draft, the pre-split archive, the implementations' source, and the outside
sources in §3 (re-fetched). What follows is what survived, what changed, and what it settles.

### 11.1 The two kinds of name are already how the core means it; no core text is needed

- **Core §1.4 already separates the three things §9.2 needs.** *Local tree control*: a peer may write anything in its
  own tree, including under another peer's id. *Namespace authority*: only the key holder's statements are
  authoritative **as that holder's statements**. *Freshness*: a third question, answered by re-fetching. So a path
  under `/{bob}/` is Bob's statement and Bob is its one author; the coordinate it sits at has no owner. §9.2's
  "nobody owns a path" is corrected to that wording.
- **`EXTENSION-REVISION` built the distinction in deliberately.** §1.2 removed author, time and message from the
  version entry and made them tree content; §7.2 states why: *"No author, timestamp, or message fields differ
  between peers"*, so two peers merging the same inputs hold the same version. **The version entry was made a
  convergent name by stripping everything asserted out of it.** And §7.2's asymmetric-strategy caveat marks the
  boundary exactly: once a merge reads a peer-dependent input (caller-perspective ordering), its result is no
  longer convergent.
- **Refinement.** A name is convergent **relative to a declared function, declared inputs, and one content hash
  format.** Core §1.2a: across home formats *"nothing matches by hash"*, so two correct peers on different formats
  hold different hashes for the same content. E3 is the instance of this in our own text. The table in §9.2 holds
  with that qualifier on its first column.
- **Consequence for §9.2's binary.** Most products are neither pure kind: they are **a convergent function over
  asserted inputs**. A merge (the parties' heads, a deterministic strategy), a build (a recipe, its inputs, an
  environment), an index (declared sources, a pure function), a shared folder (the members' legs, a declared rule).
  Choosing the inputs and the function is the decision to converge; given that choice, two peers that differ means
  one is wrong. The naming rule (§9.5 item 1) is written in these three terms, and its home is a system-level
  composition document, not the core: the core already supplies every part.

### 11.2 The data-exchange authority axis survives, re-cast in those terms

The axis classifies **subjects**, which that proposal defines as independent of where they are reached, not paths;
and its source-discovery section already says each contributor *"owns only their own namespace"*. It is a different
cut from the error §9.2 corrected, and it maps onto §11.1:

| proposal's value | what a reader converges to | in §11.1's terms |
|---|---|---|
| `owned` | one author's signed succession | an asserted statement; *what that author said at a given point* is convergent for every reader, so a differing reader is stale or wrong |
| `shared` | a declared rule over declared legs, each leg one author's | a convergent function over asserted inputs; binding **on whoever adopts the declaration**, and adopting it is the decision to converge |
| `ownerless` | nothing declared | each reader's gathered view is that reader's own statement |

**Where the wording carries the error, and must change before any of it lands:** `ownerless`' *"convergence
FORBIDDEN"* reads as a prohibition; two readers may adopt the same view (the closure property is how). It should read
*not implied; the reader's decision*. `shared`'s *"REQUIRED"* binds only the parties that adopted the declaration,
not every reader. And the value names (*owned*) collide with the naming rule's vocabulary. **None of the axis has
landed** (`SYSTEM-DATA-EXCHANGE` 0.3 specifies the closure chapter only), so the re-casting costs no published text.

### 11.3 The repository draft's head pin is a second signed pointer for one fact, and what is missing is elsewhere

> ⛔ **Superseded by §13.2.** The conclusion (no head pin) stands, but this section reached it from static
> publication, and the *[MUST]* it proposes below is a rule for the degenerate case only. In the live model a
> reader asks the author for its refs, and the author's signed response is already the signed statement.

- **The specification.** `EXTENSION-REVISION` §12 makes `system/revision/{H}/head`, `branches/*` and `tags/*`
  public by convention, with `{H}` the hash of the versioned prefix, so the refs are already bound to the
  repository. `EXTENSION-TREE` §3.3a's published root carries both `seq` **and** `predecessor`, so the draft's
  argument for a `prior` pointer instead of a counter (§3.2.1 there) does not distinguish the pin from the root. A
  publisher **may** declare `/{peer}/` and publish a chosen subset; the content prefix and its refs under **one**
  signed root is a conforming publication. And signing the whole ref set at once is the field's lesson (§3.2): pins
  signed one branch at a time let a server mix valid pins from different moments.
- **What was built is an early proof of concept, not a reference.** The publishing tool read for this audit was a
  quick demonstration that the direction was roughly right, and its design was never refined or kept. It signs a
  trie over one scanned prefix, reads no revision state and carries no history; none of that is a decision, and
  none of it constrains this design. It is one prototype among the references reviewed. **The design follows from
  the specification and from first principles, never from what an early prototype happened to do.**
- **Ruling for DRAFT 2.** Drop the per-branch head pin. Instead: **[MUST]** a repository's publisher publishes the
  versioned prefix **and** its `system/revision/{H}/` refs under one signed root, and the published closure follows
  version parents. Two things remain genuinely open: whether a single branch head ever needs to travel **apart** from
  the root (an inclusion proof from the signed root is the existing way; nothing found so far needs it), and whether
  the published content trie and the revision version root for the same prefix are the same trie (unchecked).
- **Who signs.** The draft signs pins by an identity; a root is signed by a peer key, and a peer is a device.
  Attributing a device's statements to a person across devices is the identity layer's, the same for every record
  type (the data-exchange proposal reaches the same conclusion for its own subjects). The same qualifier applies to
  §8.1's *"`/{alice}/projects/foo/` is its identity"*: its first segment names a device, and continuity across
  Alice's devices is the identity layer's, not the repository convention's.

### 11.4 Errors E1–E7, checked

| # | verdict | correction |
|---|---|---|
| E1 | **confirmed** | Sharper than stated: `envelope_hash` occurs in no current core text and only in pre-v7 core lines, and the site convention's `root: content-hash` matches **no** core version (the old one carried the entity). Its *"V7, unmodified"* label is false |
| E2 | **partly** | Lag versus loop is right. But the archive's metadata pattern is informative, not implemented, and the archive also listed placement outside the prefix as an option; it chose none (§5 row amended). The draft also quotes REVISION §10.1 as more definite than it is |
| E3 | **confirmed** | And the repository draft is inconsistent with itself: its §1 quotes REVISION's *"same `content_hash_format`"* qualifier, and its bundle section drops it |
| E5 | **confirmed** | The input-position rule is in a draft, not landed text; the ATTESTATION pin was true when written (the document returned to Draft later) |
| E6 | **confirmed** | The deployed catalog's fields are name, description, category, reach, size, icons, tags and type; no publisher, version, succession, signature or source field. Four entries list a source **asset**, which is not a source field |
| E7 | **partly** | See the amended row |

### 11.5 Facts in §0–§3 corrected by the audit

- **Message dropped:** true in all three cores; only one decodes the parameter, the other two ignore it as an unread
  key. HISTORY's author is an identity hash and the record names the authorizing capability: attributable,
  unsigned, not linked to versions (checked in one core).
- **Merging:** see the amended §1 row.
- **Recipe and build record:** confirmed as described. The commit is bound **indirectly**: the recipe's hash covers
  its canonical text, commit included, and the build record carries that hash; it carries no commit field.
- **The file-sync numbers in §7** are three measurements from three different implementations' paths, and the
  ~12,000-file break is one client's sync timeout, not a substrate limit.
- **Field (§3):** corrected in place, namely the largest forge's SHA-256 preview, Radicle's later replay fix, Tangled's
  1.0 release, the status of AT Protocol's permissioned spaces, and Debian's figures. Confirmed: the git archive
  episode, NAR, Nix's signature fingerprint and single-key acceptance (multi-signature counting exists only in a
  verification command), Bao, SLSA 1.2's source track, and Guix's authentication. Trustix's dormancy is confirmed;
  whether it was ever wired into substitution was not.

### 11.6 What the audit leaves for the design work, in order

> ⛔ **Superseded by §13.5.** Items 1 and 2 were interpretive and are dropped; item 3's operation already exists.

1. **The naming rule** in §11.1's three terms: asserted, convergent relative to a declared function and inputs in
   one format, and convergent-over-asserted with adoption as the decision.
2. **The data-exchange axis re-cast** as §11.2 states, in that proposal, before any of it folds.
3. **The prefix-fingerprint operation** (§9.5 item 2), unchanged.
4. **Repository DRAFT 2:** no head pin; one signed root over the prefix and its refs; identity as the path, with
   device continuity left to the identity layer; commit records per author (D2); the hash format pinned in the
   bundle (E3). Whatever publishes repositories is then built to DRAFT 2; the early prototype (§11.3) is not a baseline to patch.
5. **The build record and the build system** (§10).

## §12 The same design, read as an actor system (2026-12-04)

> **Unreviewed.** §12 was written quickly, and its first version contained two errors since corrected (that a
> peer's state is readable without asking, and that a team repository has one owner of canonical state). Review it,
> with §11, before relying on either.

Prompted by a discussion of an operating system built only from actors
(<https://www.timdbg.com/posts/dbgos-actor-model/>, <https://news.ycombinator.com/item?id=50758542>) and a comparable
prototype built on actors, capabilities and a content-addressed store
(<https://tangled.org/dzi-ban.bsky.social/KokoroOS>). **Actor systems answered the shared-mutable-place question (§8.4)
long ago: nothing is shared; one actor owns each piece of state; everyone else sends it messages.** This system is
already built that way, and reading it so turns §9's properties into concrete design.

### 12.1 The correspondence

| actor systems | here |
|---|---|
| an actor's private state; one writer at a time | a peer's namespace (core §1.4); concurrent head advances on one prefix are serialized or compare-and-swapped, and none is lost (REVISION §8.1) |
| a behavior handling one message at a time | a handler, dispatched by EXECUTE |
| a mailbox | `EXTENSION-INBOX` |
| a reply slot (`ReplyTo`), or the sender's id | a continuation and its delivery credential; the caller's identity |
| a capability is the address of an actor; attenuation is a narrower proxy actor | a capability grant, attenuated by delegation; a handler's grant is a ceiling (core §6.8) |
| a shared immutable heap many readers see (BEAM's large binaries; a content-addressed store) | the content store (core §1.7) |
| a recorded log of state transitions, for replay and time-travel debugging | `EXTENSION-HISTORY` transitions; the version DAG |
| bounded run-to-completion handlers | core §4.10's bounds; COMPUTE's budget |
| a write killed half-way must not corrupt state | content is stored before a path is bound, and a head advances by compare-and-swap (REVISION §6.1), so a half-done write is never visible |

### 12.2 The base model is messaging; publication is its degenerate case

**A first version of this section said a peer's state is published and readable without asking. That is wrong.**
The base model is the actor model: **a reader learns a peer's state by asking that peer, and the peer's grants decide
what it answers** (core §5). What a reader knows about a tree comes from one of two places: what that peer gives it
under the reader's grants, or what other peers tell it they learned (their own views, core §1.4). **A static
publication is the degenerate case**: an implicit public grant to read what the peer chose to publish, answered in
advance and servable while the peer is offline (TREE §3.3a). It is one way of answering reads, not the model.

What does differ from a typical actor system is narrower: what one peer learned about another can be handed on to a
third, and where the original is signed or content-addressed, the third can check it without asking the original
(`SYSTEM-DATA-EXCHANGE` §2.2).

### 12.3 What this makes concrete for repositories and builds

| case | the actor answer, in this system's parts |
|---|---|
| a personal repository | Alice's state, in her namespace. Others learn it by asking her, under the grants she gives them, or from peers who already learned it; publishing it is granting everyone that read |
| a fork | a new owner whose state starts from another's: an import into the forker's prefix (REVISION §7.3), sharing version hashes |
| a contribution | a message to the members it is meant for: a patch series in the contributor's namespace, announced to their inboxes (the repository draft §6) |
| a team repository | no owner. Each member versions their own prefix in their own namespace, follows the members they choose to work with (asking them under the grants they hold, REVISION §6.3), and merges into their own history by their own strategy. Members that merge the same inputs deterministically hold the same version (§7.2). *The team's state* is what the members who decided to converge currently agree on |
| a build | a message to a builder ("build this recipe"); the reply is an output root, and the builder's record stays in the builder's namespace |
| agreement among builders | a reader reading several builders' records and choosing: no shared place to agree in |

**Nothing in this table is new design**; each row is a reading of parts the specification already has.

### 12.4 What the discussion raises that applies here

- **Debugging a system that is distributed by construction** is the commonly reported cost of actor systems; the
  answer offered is a recorded log of state transitions. Here that is HISTORY plus the version DAG, and it is only as
  useful as the inspection tooling over it.
- **A handler killed for exceeding its time bound** must leave no half-written state. That holds for a single
  binding; a multi-path change needs a transaction or a version, and the repository draft should say which.
- **Reply slot versus sender id**: both exist here (a continuation, or the caller's identity); conventions should say
  which they use.

## §13 What this research concluded

Each conclusion below was checked against the specification text it cites, and against the live model first.

### 13.1 The model the conclusions are read against

**A reader learns a peer's state by asking it, under the grants that peer gives.** The question is an EXECUTE; the
answer is a response that **its responder signs, and that verifies by its own bytes whatever carried it**
(core §3.3). So an answer relayed by a third party is still the original peer's statement: authentic, though not
proven fresh (core §1.4, the third authority layer). Asynchronous messages are the same shape: delivery is an
authenticated EXECUTE into the recipient's inbox under a deliver token (`EXTENSION-INBOX` §1.1).

**Static publication is the degenerate case**: a peer answers in advance, under an implicit public grant, with a
signed root a reader can walk while the peer is offline (`EXTENSION-TREE` §3.3a). Anything that holds in the live
model and is needed offline is carried by the published root; nothing about repositories needs a rule that exists
only for the static case.

### 13.2 Refs and heads need no new record

- **Following a repository is already specified.** A follower subscribes to the author's
  `system/revision/{H}/head` and calls `revision/fetch` against the author (`EXTENSION-REVISION` §6.3, §4.4.6). The
  fetch result carries the head and the version entries, in a response the author signs. Branches and tags
  (`system/revision/{H}/branches/*`, `tags/*`) are public by convention (§12) and are read the same way.
- **"What I am shipping" is a branch or a tag**, which REVISION already has.
- **Rollback is answered by the DAG**, not by a counter: an offered head that is an ancestor of one held is already
  integrated (§7.2), and one that does not descend is *different, not newer* (`PROPOSAL-APP-CONVENTION-REPOS` §3.2.2).
- **Statically**, the refs sit under the author's published root, which carries `seq` and `predecessor`: the same
  answer, given in advance.

⇒ **The repository draft's head pin (§3.2) is dropped**, and the repository convention needs no publication rule of
its own (§11.3's proposed *[MUST]* is withdrawn). Signing as a person rather than as a device is the identity
layer's, the same for every record.

### 13.3 Asking a peer whether you agree is already specified

`system/tree:snapshot` takes a prefix and is authorized as a `get` over it (`EXTENSION-TREE` §3.2, §11), so any
peer may be asked for a prefix's root under a grant that covers it. A tracked root is one `get` at
`system/tree/root/{P}` and is subscribable (§3.4.1); for a versioned prefix, the head names the root. **No operation
is missing.** What remains is cost: rebuilding a root per request is linear in the prefix, and §3.4's incremental
maintenance (a SHOULD for versioned prefixes) is the specified answer.

### 13.4 The six questions, answered

| | question | answer | rests on | still open |
|---|---|---|---|---|
| **D1** | what names a source tree, and its one-file form | **Its trie root.** A chosen subset of a revision's paths is `extract` with a `paths` filter: a snapshot over the subset as root, the entities in `included`. **The entity-native one-file form is the canonical encoding of that envelope**; a tarball's checksum is a transfer-encoding checksum, never a name | `EXTENSION-TREE` §3, §6; core §3.1.1 | whether the bundle carries the chunk closure of large content; the hash format it is compared in (E3); **`.entsite` restates this envelope wrongly (E1)** and is corrected or retired; lowerings to other systems (NAR, git) are bridges |
| **D2** | who changed what, and when | **A commit record**, written by its author in the author's own namespace, keyed by the version hash, read by asking the author (or carried apart with its detached signature, `SYSTEM-DATA-EXCHANGE` §2.2). **It is never stored inside the versioned prefix**, for a reason the draft did not give: a record about version *N* stored in the prefix makes a new version; if each peer records the merges it makes, two peers that merge the same inputs reach the same version (§7.2) and then each make a different record version from it, so the pair re-diverges after every merge and never comes to rest. §7.2's convergence guarantee does not survive | `EXTENSION-REVISION` §1.2, §2.1, §7.2 | the record's fields and path: **this is the design to write** |
| **D3** | what a fork is | **An import into the forker's own prefix**, sharing version entries and the DAG (`EXTENSION-REVISION` §7.3). A pointer to the origin is an optional descriptive record | §7.3 | nothing |
| **D4** | what a build attests | **A build record**, written by the builder in its own namespace: recipe, input roots, environment (including the sandbox, which the app seat measured changes the output) → output root. A build is requested as an EXECUTE; the reply names the output root in a signed response. Which builders a consumer accepts is the consumer's policy, as trust already is (`EXTENSION-SUBSTITUTE` §4) | core §3.3; SUBSTITUTE §4 | the record type; `build-provenance` in `PROPOSAL-EXTENSION-PACKAGE` §2 is the candidate, and that proposal is held |
| **D5** | who builds natively | an ownership decision, not a specification question | — | who staffs it |
| **D6** | keeping source available | a published binary names its source root and recipe; retention of a version's closure is the publisher's commitment (`EXTENSION-REVISION` H-1) | §8.6 | whether naming the source is a convention's MUST |

### 13.5 What this hands to design, in order

1. **`PROPOSAL-APP-CONVENTION-REPOS` DRAFT 2**: the commit record (D2), outside the versioned prefix for §13.4's
   reason; no head pin (§13.2); a fork is an import (D3); identity is the prefix's path, with continuity across a
   person's devices left to the identity layer; §2.1's *circular* argument replaced by the convergence one.
2. **The build record** (D4): its type and fields, and whether it is unheld from PACKAGE or proposed on its own.
3. **The one-file form** (D1): `.entsite` corrected to the core's envelope and its hash format pinned, or replaced
   by the canonical encoding of an `extract` envelope.
4. **The answer to the app seat's three questions**: from D1, D4 and D5 above.
5. **This corpus's own errors** E1, E3, E5 and E7, each by proposal or wording-only hygiene.

**Dropped:** the naming rule of §9.2 and §11.1 (interpretive, declined as a proposal); the data-exchange axis
re-cast of §11.2 (interpretive; that proposal's own review decides it); the prefix-fingerprint operation (§13.3).
