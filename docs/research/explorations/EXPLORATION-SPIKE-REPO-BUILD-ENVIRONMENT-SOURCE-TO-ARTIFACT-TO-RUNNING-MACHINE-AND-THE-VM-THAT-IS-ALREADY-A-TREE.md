# EXPLORATION (SPIKE) — repo, build, environment: source → artifact → running machine, and the VM that is already a tree

**Status:** SPIKE (2026-10-20). A spike is a time-boxed question answered by building the smallest
thing that can answer it. This document states the questions, what the corpus already holds, a
hypothesis for each, and the prototype that would test it. **Nothing here is ruled, and nothing here is
a commitment to specify.**

**Working names.** *Repo*, *build* and *environment* each already carry a meaning in this corpus: the
many-repositories sense of *repo*, the implementations' *build* verbs, and the compute closure's captured *environment*.
*Package*, *bundle*, *manifest*, *profile* and *host* are taken too. These are working titles; any
specification that comes out of this spike names its types afresh.

**Why now.** The app-wrapper work (`EXPLORATION-THE-APP-AS-A-TRANSFERABLE-UNIT-…`,
`PROPOSAL-APP-CONVENTION-APPLICATION`) reserves a `native` profile whose payload is "a run
environment". A deployed suite already ships three virtual machines as web apps. And the supply-chain
studies left the source and environment ends unbuilt. **The three nouns are one pipeline**, so they are
spiked together:

```
repo (source, versioned) ──build──▶ artifact (content blob + provenance) ──▶ environment (a machine that runs it)
```

---

## §0 The short version

1. **Repo** is mostly there: `EXTENSION-REVISION` is a full commit/branch/merge model with a mapping
   onto Git. **What is missing is the noun** — a record saying *this prefix is a repository*, with a
   name, a default branch and a description — and a way to list repositories so others can follow them.
2. **Build** is mostly there too: a build is a function from (source snapshot, environment, recipe) to
   an artifact hash, and its record is a **build-provenance attestation** (`PROPOSAL-EXTENSION-PACKAGE`,
   draft). `EXTENSION-SUBSTITUTE` is the cache. Entity-native content needs no build, because the tree
   is the artifact. **What is missing is the recipe as an entity**, so that a build can be asked for
   rather than only recorded afterwards.
3. **Environment** has no live type at all. **But a deployed browser VM already stores its disk as a
   path → (metadata, sha256) tree, fetched lazily by hash** — which is an entity tree in everything but
   name. **Hypothesis: an environment is a description (engine, image tree, configuration, devices),
   and an instance of it is that description plus a state blob.** Its network, its file exchange and
   its console are exactly the three things an app asks for (reach, files, streams).
4. **Every one of these is a publisher's list that other people follow** — like apps, sites and feeds.
   That is a pattern worth noticing. It is not yet evidence for one generic catalog type (§4).

---

## §1 Repo

### 1.1 What exists

| what | where | state |
|---|---|---|
| commit / log / branch / tag / merge / diff / fetch, conflicts as entities, cross-peer transfer | `EXTENSION-REVISION` | landed |
| a mapping onto Git (revision entry = commit, snapshot = flattened tree, head = ref), and a sketched `app/bridge/git` handler | `EXTENSION-REVISION` §10 | landed text; the bridge is "planned — not yet authored", its prefix unsettled |
| a standalone VCS command over `app/repo/…` | `GUIDE-SHELL-FRAMING` §9.2 | specified; no binary exists; `push` deferred |
| `bridge/` reserved for version control and package stores | `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1 | reserved, no occupants |
| federated repositories: per-peer namespacing, two published CVEs in signed-reference designs, collaborative objects ≈ revision objects | `EXPLORATION-FEDERATED-REPOSITORIES-RADICLE-FORGEFED-…` | explored |
| Git as first-class; source pluggable as `source_ref = {kind: git / revision / content, hash}` | `EXPLORATION-CONTENT-ADDRESSED-SUPPLY-CHAIN` §3a | explored |
| a REPOS L5 slot | `ROADMAP-APPLICATIONS` | "zero design" |

### 1.2 Hypothesis

A repository is **a REVISION-versioned prefix plus a small record**:

```
repo record  { name, ? description, default_branch, ? readme: path, ? license, source: revision | git-bridge }
```

…and a **publisher's repository list**, followed the way a person follows a publisher's apps. Cloning
is a fetch of the prefix and its revision history. Forking is a new prefix whose first revision names the
original. Neither needs anything new.

**The register's warning applies** (S-13–S-15): a signed assertion over a mutable coordinate must bind the
coordinate, the target and a predecessor, or it can be grafted or replayed. Absolute paths resist grafting.
A repo record must not reintroduce the gap.

### 1.3 The spike

**Make one real codebase a followable repository and clone it from a second host.** Concretely:

1. import a small Git repository through the REVISION mapping (§10.1) into a prefix;
2. write the repo record beside it and list it in a publisher's repository list;
3. from a second host, follow the list, clone the prefix, make a commit, and fetch it back.

**It answers:** is the record the only missing piece, or does cloning expose a REVISION gap? How large is
the history of a real repository as entities, and how much dedups against the plain tree? Does `push`
(deferred) block anything a person would actually do?

---

## §2 Build

### 2.1 What exists

| what | where | state |
|---|---|---|
| a package is a `build-provenance` **attestation kind**, not a new type: artifact hash, `source_ref`, build-environment digest, recipe `{verb, toolchain}`, target, inputs | `PROPOSAL-EXTENSION-PACKAGE` | draft |
| a Nix-style substituter: sources in priority order, hash-verified | `EXTENSION-SUBSTITUTE` | landed; `nix-cache` and `peer-to-peer` named, unbuilt |
| a signed binding manifest as a release index | `EXTENSION-REGISTRY` §6a.7 | landed |
| two build lanes — entity-native compute (A) and conventional make + containers (B); stages 0–5; fourteen systems surveyed | supply-chain explorations | explored |
| entity-native content has no build; the work is assembly; four nouns (tree, substituter, registry, manifest); build outside-in | register SC-1…SC-5 | derived |
| the pre-split build design: three integration levels, `build/config · result · artifact`, a Nix bridge with derivations as compute applications, build environments as inputs | archive build-system roadmap | archive |

### 2.2 Hypothesis

**A build is a pure-in-intent function, and its three inputs are all hashes**:

```
artifact_hash = build(source_snapshot_hash, environment_hash, recipe_hash)
```

- The **record** of a build that happened is the build-provenance attestation over `artifact_hash`. That
  exists as a draft.
- The **request** for a build that has not happened is the recipe as an entity — the missing piece. With it,
  a substituter can answer *"has anyone built this triple?"* before anyone builds it. That is the Nix
  binary cache, in our terms.
- **Reproducible** means two builders' attestations over one triple name the same artifact hash. For
  Lane B that is empirical, not structural, and a mismatch is a finding, not a failure of the scheme.

**Where it meets apps:** an app manifest pins a payload hash. **A build-provenance attestation over that
hash is what lets a person check that the app they run was built from the source a publisher shows**,
without trusting the publisher's build machine. Today an app's manifest names a build command, which is a
recipe without an entity.

### 2.3 The spike

**Build one app twice, on two machines, and compare.**

1. take one app from a deployed suite; its build is a make target in a container;
2. record source (a repo per §1), environment (the container image digest) and recipe as hashes;
3. build on two machines, emit two build-provenance attestations, compare artifact hashes;
4. publish the artifact through `EXTENSION-SUBSTITUTE` and have a third machine substitute it instead of
   building.

**It answers:** does the attestation draft carry enough to reproduce? What does the recipe entity need that
the attestation's `{verb, toolchain}` lacks? Is single-file HTML output reproducible at all (minifiers, time
stamps)?

---

## §3 Environment

### 3.1 What exists

| what | where | state |
|---|---|---|
| sense → schedule → actuate; run environments as a driver family (process, container, microVM, WASM), WASM first | `EXPLORATION-EXECUTION-SUBSTRATE-ORCHESTRATION`, `…-RUN-ENVIRONMENTS-AND-WORKLOAD-ACTUATION` | explored |
| a WASM component's world as a statically checkable capability manifest | `…-RUN-ENVIRONMENTS-…` §6 | explored |
| `offered` — what a host can run, read by admission | `PROPOSAL-SYSTEM-DEVICE` §7 | draft |
| `build/environment` (platform, isolation, variables, toolchain, base image); an isolation table from none to deterministic VM; **a proposal to pull out a standalone environment type that the build system consumes but does not own** | archive build-system roadmap §5, §A.2 | archive |
| a content-addressed environment description with a NixOS base | archive distributed-entity-OS roadmap §7.5 | archive |
| **a live `environment` type** | — | **absent** (0 hits in the corpus) |

### 3.2 What a deployed browser VM already does, measured

A web app suite ships three PC emulators running in a sandboxed frame. They are the best available
evidence of what an environment needs, because they had to solve each part in the most constrained host
there is.

| part | how it is done today | the entity-native reading |
|---|---|---|
| **engine** | a vendored x86 emulator (WASM), pinned by sha256 | a payload blob, pinned by hash |
| **disk image** | `fs.json` = a tree of `[name, size, mtime, mode, uid, gid, sha256 \| children \| target]`; each file body fetched by its sha256 **only when the guest reads it**; ~2,800 blobs, 19 MiB, of which a resumed visit fetches about 12 | **an entity tree**: path → file record → content blob. Lazy fetch is chunked content transfer. Two image versions share every unchanged blob |
| **packages** | a signed package repository indexed as its own tree and grafted into the root at a mount point; a visitor who installs nothing pays for a ~10 KB index | **a repo (§1) mounted into an environment** |
| **network** | the guest's network card is answered by a JavaScript TCP/IP stack inside the page, whose HTTP is served from a bundle; nothing leaves the frame; DNS is pinned static so no request bypasses it | **the host is the network.** A guest's reach is exactly an app's reach request (§5 of the app exploration), and here it is granted as *none, except this bundle* |
| **files in / out** | three different hacks: a 9p root with an escape sequence on the terminal; HTTP long-poll through the fake network card; a floppy image swapped live | **one standard device**: a mount of a granted `files/` prefix |
| **console** | a terminal on the serial port | **a bidirectional byte stream** (the stream spike) |
| **saved state** | a snapshot taken at build time (10–34 MiB compressed), resumed only if machine id, image index, package index and settings all match; per-session snapshots not built, and the recommendation is to save *intent* (a package list and files) instead | **an instance = description hash + state blob**; the four-part match is a cache key over hashes |

**Every row is something the app wrapper or the file convention already names.** The VM is not a special
case. **It is the case that uses every part at once.**

### 3.3 Hypothesis

```
environment description  { engine: hash, image: tree-hash, ? mounts: [{at, source: repo | files-prefix}],
                           devices: { ? network: reach, ? console: stream, ? display, ? audio }, settings }
environment instance     { description: hash, ? state: blob-hash, ? intent: { packages, files } }
```

- **The description is content-addressed**, so it is a build input (§2) and a cache key. *"Resume only if
  everything matches"* becomes *"resume only if the description hash matches."*
- **The image is a tree**, so it dedups across versions and across environments, and it can be served by
  any holder.
- **Devices are requests.** Network = reach, mounts = file access, console = a stream service. Consent and
  enforcement follow the app wrapper's rules (declared, granted, enforced).
- **A driver runs it.** In a browser that is a WASM emulator; on a desktop, a container or microVM. The
  description says what is needed; `offered` says what a host can run.

**Where it sits in the layers.** A run-environment driver is a host's. Whether the description is an L5
convention (portable between independent hosts) or a host-private record depends on whether two
independent hosts must agree on it. **The spike is what tells us.** If a desktop host and a browser host
should be able to run the same environment description, it is a convention.

### 3.4 The spike

**Move one VM's disk image into the tree and boot it from there.**

1. import an emulator's `fs.json` image into a prefix as file records over content blobs (the same import
   a filesystem bridge does);
2. serve the emulator's lazy file reads from the tree (`system/content:get` by hash) instead of a static
   directory;
3. import the next image version and measure how many blobs dedup;
4. write the four-part resume key as one description hash;
5. optional: replace one of the three file-exchange hacks with a mount of a `files/` prefix.

**It answers:** is a VM image really just a tree (symlinks, permissions, ownership)? What does dedup save
across versions? What does a description need that the measured four-part key lacks?

---

## §4 The pattern across all three, and a caution

Sites, feeds, apps, repositories, environments: **each is a publisher's list of things that other people
choose to follow**, with versions pinned by hash and the current one found by path. The app convention's
catalog/manifest/import trio could describe all of them.

**That is a convention, not yet a necessity.** Consistency across five cases is evidence that they *can*
share a shape. It is not evidence that they *must*. Necessity would need a mechanism that fails when two
of them differ — for example, a host that has to treat a repository list and an app catalog
interchangeably. **Until a spike produces that case, each keeps its own types**, and this document only
records that the shapes rhyme.

---

## §5 Order, and what each spike unblocks

| spike | needs | unblocks |
|---|---|---|
| environment image-as-tree (§3.4) | nothing new | the `native` profile; a VM app's per-session state; the file-exchange device |
| build twice (§2.3) | a container build of one app | provenance for app payloads; the recipe entity |
| repo clone (§1.3) | REVISION's Git mapping | build inputs; the REPOS slot |

**Recommended first: the environment spike.** It is the cheapest, since the emulator already does lazy
fetch by hash. It is also the one the app work leans on soonest.

---

## §6 What this does not establish

- No type here is proposed; the sketches exist to make the spikes concrete.
- The measured VM figures describe one suite at one time. They show the shape, not a benchmark.
- Whether any of the three becomes an L5 convention, a system component or a host's private design is
  exactly what the spikes are for.
