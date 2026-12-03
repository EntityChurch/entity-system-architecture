# EXPLORATION — the app as a transferable unit: one envelope, a payload profile, and the three things an app asks for

**Status:** EXPLORATION (2026-10-20). Living — refined in place until it maps cleanly enough to split
into proposals (§11). Nothing here is ruled; rows marked DERIVED are argued from the invariants and
await a proposal.

**What this pulls together.** Applications, files and folders, byte streams and the generic host have
each been studied alone. They are one design question seen from four sides:

- an app is a **unit someone else made**, that has to reach you, be chosen, run somewhere, be
  removed;
- while it runs it **asks for things** — data from outside, files that are yours, a continuous stream;
- what it produces **becomes your files**, which you then sync and share;
- and **which hosts can run it** is the same hostability question the generic host already answers for
  compute programs.

**Read alongside, not instead of:** `EXPLORATION-L5-APP-HOSTING-UNIFICATION` (the three axes —
payload, isolation, boundary contract — and its seven open decisions, which this document's §10 takes
up), `PROPOSAL-SUB-PEER-ISOLATION-MODEL`, `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM`,
`EXPLORATION-GENERIC-HOST-AND-DESCRIPTOR`, `EXPLORATION-BRIDGE-HOST-AND-ANY-NATIVE-COMPUTE`, and
`EXPLORATION-BUILDING-THE-ONE-VERB-PRODUCTS-ON-THIS-SUBSTRATE-SEND-A-FILE-SEND-A-MESSAGE-AND-THE-PIPE-WE-DECLINE`.

**Method.** §2 is a measurement of a deployed app suite and two hosts, read as source. Everything after
it is derived from the five load-bearing invariants (`tree = path → hash`, content dedup, the universal
address space with local-view authority, absolute paths, and the two HTTP mechanisms) and from text
that has already landed. Where a conclusion leans on something not yet landed it says so.

---

> **Vocabulary note.** This exploration says *envelope*, *bundle*, *profile* and *import record*. The
> proposal it led to renamed them **release**, **dataset**, **payload kind** and **adoption record**,
> because each earlier word already names something else in this corpus. Read them as the same things.

## §0 The short version

1. **An app is an envelope plus a payload.** The envelope — who published it, what it is, what it
   needs, what it carries — is the same for every kind of app. The payload is opaque and comes in
   **profiles**: a web document, a compute program, an entity peer, later a native binary. *"Can this
   host run it?"* is *"is this profile among what the host offers?"* — the question the compute-program
   draft already asks of `offered`. **A host that cannot run a profile can still hold, cache, serve and
   pass the app on**, because the envelope and the bytes are just entities.
2. **Distribution needs no new protocol.** Every part of an app is entities and content blobs, so it
   moves by tree reads, the content store and chunked transfer; a static HTTP publication and a live
   fetch carry the same bytes. **What is missing is the convention**, not the machinery: today the only
   kind of app that crosses between peers is the one with no specification.
3. **An app asks for three kinds of thing**: **reach** (anything outside the entity system — a weather
   API, a radio stream), **host services** (assets, a workspace, files, streams), and **access to the
   person's files and folders**. Each is **declared** by the app, **granted** by the person, and
   **enforced** by the host. The convention owns the first, the person the second, the host the third.
   Nothing is ambient.
4. **Holding is not republishing** (DERIVED). A copy that was fetched, cached or installed is never
   published under the holder's own name as a side effect; whether the holder answers others' reads of
   its cache is its grant table's decision. Republication is a deliberate act, so **every publication has a
   party who chose to make it** — the property that keeps each layer's responsibility attributable.
5. **The data can be separate from the tool.** An app's large data is a named bundle, and the contract
   lets a bundle come from the app's publisher, from another source, or from the person. **Which of
   those an app uses is the app's design, not the convention's** — the convention only makes all three
   expressible. Isolation, where a deployment wants it, is expressed by **which sources it points at**,
   not by a trust label.
6. **Files and folders already have a shape, forced by the substrate**: a folder is a prefix; a file is
   a small named record pointing at a content blob. At least seven types in deployed code are this one
   thing. **The name belongs in the path, not in the record** (DERIVED), or identical files stop
   deduplicating.
7. **Every stream is chunks.** A source is cut into a chunk when a time limit or a size limit is reached,
   whichever comes first. Each chunk is a content blob, and the stream is a set of chunks that grows. So
   streams need **no new primitive** — only a format for the growing set, and that format is the shape the
   chat convention already uses. A live media track is a lower-latency transport for the same stream, not
   a different kind of thing.

---

## §1 The layer map — who owns which question

| layer | what lives there | owns, for this arc |
|---|---|---|
| **core** | entities, the tree, hashing, the session, capability grants | nothing new; every mechanism below already exists |
| **extensions** | content (blobs, chunks), tree, subscription, relay, compute, the filesystem bridge | progressive content delivery (exists); a relayed byte circuit (deferred) |
| **L5 conventions** | formats only — site, feed, share, embed, reference | **the app envelope and catalog** (§3–§4); **the file and folder record** (§7); the request vocabulary (§5) |
| **hosts** | a browser, a desktop app, a headless server | enforcement (§5.3), consent UI, the app manager, which profiles they run |
| **apps** | anyone builds, hosts, transfers them | their payload, their declared requests |
| **live sources** | the world outside: public APIs, broadcasters, the open web | **nothing — and the boundary to it is the point** (§6) |

**Every row above the core is optional.** A peer can speak the core protocol alone, add its own
extensions, and adopt none of these conventions. A convention is an interoperability agreement for
parties who want to exchange a particular kind of thing, never a layer every peer must carry. **The
test for whether something belongs in a convention is whether two independent hosts must agree on it
to exchange the thing.** If only one host's users ever see it, it is that host's design.

**Conventions define format and only format.** That keeps most of this arc out of normative text: the
manager, the consent dialog, the launcher are host UI. What a convention must pin is what two
independent hosts have to agree on to exchange an app — the envelope, the record shapes, the request
vocabulary, and the few rules a reader cannot infer (§4.4, §4.5).

---

## §2 What exists — one deployed suite and two hosts, measured

A suite of roughly forty HTML/JS apps and games, two hosts, and a handful of compute programs.

**Three lineages, one distribution path.**

| lineage | what it is | how it reaches another peer |
|---|---|---|
| **web document** | a self-contained HTML file in a sandboxed frame, talking to its host over a message lifecycle | **published as three entity types** — a catalog, a bundle, an asset index — at `/{peer}/apps/{set}/…`, fetched and cached by other peers |
| **compute program** | descriptor + step IR + initial state, deterministic across runtimes | **not at all** — compiled into the host at build time |
| **entity-peer app** | a minimal peer behind the frame boundary | a single test fixture |

**The only kind that crosses peers is the one with no convention.** The kind with a draft convention has
no distribution path. Those are the same gap, seen from the two ends.

**The host contract has five families on top of a base lifecycle**: `x-assets` (named data bundles,
fetched key by key), `x-files` (a file out to the person, a file in from them), `x-workspace` (a
per-app working directory with a version check for multi-window safety), and two telemetry messages.
Two of its properties are worth keeping in any specification:

- ***the host never learns what a key means, and the app never learns where the bytes came from***;
- ***the host makes an offer and the app checks it*** — capability is what the host says it provides,
  not what the app claims to need.

**Reach, measured across the suite.** Most of the suite contacts nothing outside. Three apps do:

| app kind | origins | enumerable? |
|---|---|---|
| a regional weather app | ~15 public-agency and open-data hosts, some only as images | yes — the source carries a literal table |
| a world weather app | ~13, plus one tile host handed over at runtime | almost — one origin is data-driven |
| a world internet-radio app | one map host, **plus every broadcaster in its directory: ~62,000 stations, ~14,000 distinct stream hosts** | **no** — the origins are data |

The suite's own test harness already keeps a two-sided origin table (every origin in a bundle declared,
every declared origin reached) — **the declaration exists, one file short of the manifest that a host
could read.** The frame's `sandbox` attribute governs origin, script, popups and navigation, **not
outbound requests**; no host emits a content-security policy, so today nothing enforces any of it.

**Weight.** Asset bundles range from nothing to **48,571 keys / ~368 MB compressed** (a finance
terminal's dataset), and **~62,000 station records in 4,360 keys / 41 MB** (the radio directory). A VM
app ships its disk image as **a tree index plus ~2,800 content-named blobs, fetched lazily** — which is
the shape `EXTENSION-CONTENT` already defines, in a private format.

**Every verb is whole-blob.** An asset, a file in, a file out, a workspace file: each is one buffer,
whole, with no progress. Nothing in the contract can carry a continuous source.

**Files.** One host keeps four file types of its own (a person's file, a file an app kept, a file
offered to peers, a workspace file); the other maps real folders through the filesystem bridge and
re-types them as five document kinds. **The two hosts share no file type**, which is why a folder
synced from one cannot be read as files by the other.

**Management.** A host resolves **one** app publisher per set (first match); a second publisher is
unreachable; nothing can be uninstalled. A host with no web engine can neither browse nor hold another
peer's apps.

---

## §3 The unit: an envelope and a payload profile

### 3.1 The envelope — what every app has, whatever it is

Sketch, not schema. The names follow the deployed catalog where one exists.

| field | what it says | why it is in the envelope |
|---|---|---|
| **identity** | the publisher's peer, an app id within it, a version | two publishers shipping `calculator` must coexist; identity is `{peer, id}` |
| **presentation** | name, description, glyph/icon, category, preferred size | so a host can show an app it cannot run |
| **profile** | which payload kind (§3.2) and its minimum requirements | so a host can decide *runnable here* without opening the payload |
| **payload** | a pinned reference to the payload entity or blob | content-addressed, so a cached copy cannot go stale |
| **bundles** | named data bundles: each a pinned or live reference, a size, and **who may supply it** (§4.1) | weight before the pull; separable data |
| **requests** | reach, host services, file access (§5) | what the person is asked to grant |
| **state** | whether it keeps saves, and their envelope version | so a host can back them up and keep them on remove |

**The envelope is the only part a host must read.** Everything a manager, a launcher, a consent dialog
or a cache needs is here. The payload stays opaque — `EXPLORATION-L5-APP-HOSTING-UNIFICATION`'s *P1,
the host is blind to the payload*, applied to distribution.

### 3.2 Payload profiles

| profile | payload | needs from the host | usual isolation (the host's choice, per `SUB-PEER-ISOLATION`) |
|---|---|---|---|
| **web document** | one HTML document | a web engine; the frame lifecycle; host services | sandboxed frame, opaque origin |
| **compute program** | descriptor + step IR + state (the compute-program draft) | `EXTENSION-COMPUTE`; port drivers by `(role, shape)` | the generic host's sub-tree |
| **entity peer** | a peer image (WASM today) | a peer runtime; a transport to the host | its own peer, its own keypair |
| **native** | a binary per instruction set and OS | a run environment (process, container, microVM) | a native sub-peer |

**A profile is a point on the three axes, named.** The axes stay the analysis; the profile is the
vocabulary an envelope carries, because a host needs one word to match, not three to combine.

**Runnable here = the profile and its requirements are in what the host offers.** The compute-program
draft already matches a program's `imports` against `system/device/host/offered`, deny-by-default, and
the substrate convergence analysis found `offered` to be *one hostability contract* read by both the
device sensor and admission. **Extending `offered` to name the profiles a host runs makes app admission
the same check, for every kind of app.** (Lean; §10 Q3.)

**Virtual-machine apps are the case that uses every part at once.** A deployed suite already runs PC
emulators as web documents: the engine is a payload; the disk image is a tree of content-named files
fetched lazily; packages are a second tree mounted in; the network card is answered by the host; files move
in and out; the console is a stream; a saved state resumes only when every input hash matches. **Each of
those is a request or a bundle this envelope already names**, which is the best evidence so far that the
envelope is the right size. Whether a machine description deserves its own profile is the environment
spike's question (`EXPLORATION-SPIKE-REPO-BUILD-ENVIRONMENT-…`).

### 3.3 Holding without running

A host with no web engine meets a web-document app. It can read the envelope, show it, fetch the
payload and bundles, cache them, and serve them to a peer that *can* run it. **It is a full participant
in distribution without being a runtime.** This falls out of §3.1 and costs nothing; the only thing a
specification must say is that a host that cannot run a profile still treats the app as data, and does
not refuse to hold it.

The same is true the other way: a browser host can hold a native app it will never execute.

**And a host can gain a profile by gaining a runtime.** A desktop host or a game engine that embeds a web
engine runs `web-document` apps from then on, with no change to any app or to the format. HTML, CSS and
JavaScript are the most portable interface layer available, so this is the likeliest path to one app running
on every host. Bundling one engine everywhere also removes the rendering differences between platform web
views.

### 3.4 Everything is entities, so distribution is machinery we already have

- The envelope and catalog are entities at tree paths; reading them is a tree read.
- The payload and bundles are content blobs; they dedup, chunk and transfer resumably by
  `EXTENSION-CONTENT`.
- A static publication over HTTP and a live fetch from a peer carry **the same bytes**, verified the
  same way — the CDN is not a special category. A host that publishes statically today needs no change
  of format to serve live tomorrow.
- A bundle of ~2,800 lazily fetched blobs is exactly a content manifest with lazy chunk fetch. **The VM
  disk image should be a content blob plus a directory index, not a private format** — and then it
  dedups against every other copy of the same image on the network.

---

## §4 Distribution: sources, choosing, keeping current, removing

### 4.1 Sources — one mechanism for apps and for data

A **source** is a publisher's catalog that a person has chosen to look at. A host holds **many**
sources; resolving one publisher per set is the defect, not the design.

- **Finding a source** is name resolution, which is shared with sites and feeds. Nothing new.
- **Holding the list** is a flat set of follow records keyed by publisher — the shape feeds already
  use for following, which is proven, self-healing and readable per call.
- **A data bundle can name its own sources.** The envelope says a bundle is *"supplied by the app's
  publisher"*, *"supplied by a source the person chooses"*, or *"supplied by the person"* (an import).
  This is what §6 rests on.

### 4.2 Reading is not adopting

A person must be able to **look at a source's catalog without installing anything**. A host that fetches
a foreign catalog straight into its launcher has merged two acts that need different consent: browsing
costs a catalog read; adopting costs weight, grants, and a place in the launcher.

### 4.3 The import record — `pinned` and `live`

Adopting an app writes an **import record** in the person's own space: which app, from whom, **the
version taken (`pinned`)** and **what the publisher publishes now (`live`)**.
`APP-CONVENTION-REFERENCE`'s atom has exactly these two arms. **The difference between the arms is
what an update prompt is**: `live` moved and `pinned` did not. Adopting an update re-pins it, and
holding back means not re-pinning. Requests that grew between versions are re-asked, never inherited
(§5.2).

### 4.4 Holding is not republishing — DERIVED

**The rule: a copy a peer fetched, cached, or installed is never published under the holder's own name
— its own catalog, its own content namespace — as a side effect of holding it. Republishing is an explicit
act of the person or the deployment. Answering other peers' reads of the cached copy at the publisher's
paths is governed, like all cached data, by the holder's grants.**

**From the invariants:**

- `files/` is already ruled this way: a person's content *MUST NOT be published as a side effect of a
  write*. A cache is the same situation from the other direction — bytes in your space that you did not
  decide to publish.
- `SYSTEM-DATA-EXCHANGE` states closure as a **capability, not a permission**: a peer that holds an
  entry *may* republish it, byte-identical with author-anchored evidence. *May* is the whole point. A
  default that republished everything held would turn that capability into an obligation nobody chose.
- **What breaks if the rule is broken:** every peer that opens an app becomes a distributor of it, and
  of every bundle it pulled, without knowing. A person who previews a radio app republishes 62,000
  stream addresses. A deployment cannot say *"we do not distribute this"* about anything a user ever
  opened. **And the failure is invisible**: holding and republishing are the same bytes at the same path,
  so nothing distinguishes them after the fact.

**What it does not forbid:** deliberately re-hosting an app, pinning a mirror, or seeding a bundle
you chose to seed. Those are what closure is for. The rule only takes away the *default*.

**Where a held copy lives, and what the rule can and cannot govern.** Core §1.4 already answers the
first: a cached remote entity lives at its publisher's paths in the holder's tree. **Whether the holder
answers other peers' reads of those paths is its grant table's decision**, like every cached remote entity.
A convention does not mandate a grant posture. What the rule does govern is the holder's **own**
publication: a held app is never listed in the holder's own catalog, nor bound in the holder's own
published content namespace, as a side effect. Republishing under one's own name is the explicit act. The
proposal states this as R7.

### 4.5 Removing splits by owner — DERIVED

An installed app is five things with two owners:

| thing | owner | on *remove app* |
|---|---|---|
| catalog row / import record | the person's choice | removed |
| payload | the publisher's bytes | dropped from the cache |
| data bundles | the publisher's (or a source's) bytes | dropped, unless another app uses them |
| saves | **the person's** | **kept**, unless the person deletes them separately |
| workspace and kept files | **the person's** | **kept**, unless the person deletes them separately |

**The publisher's bytes can be fetched again; the person's cannot.** A remove that silently takes the
person's data is a data-loss defect. The convention's part is small: it says which records belong to
whom, so any host's remove can follow that split. How the dialog looks is host UI.

**Forgetting a source** is the same split one level up: the source's catalog and cached bytes go, and
apps already adopted from it keep their import records (pinned) until the person removes them.

---

## §5 What an app asks for — declared, granted, enforced

### 5.1 Three kinds of request

| kind | examples | declared as |
|---|---|---|
| **reach** — anything outside the entity system | a weather API; a broadcaster's stream; a map tile server | a list of origins, **or the explicit class *any origin*** for data-driven reach (§5.4); per element kind where it matters (requests · media · images) |
| **host services** | assets, workspace, files in/out, a stream port | the family names — what the deployed contract already declares with `x-assets` / `x-files` / `x-workspace` |
| **the person's files and folders** | "read `files/music/`", "write `files/recordings/`" | prefixes in the person's `files/` space, read or write (§7.4) |

**Nothing is ambient.** An app that declares no reach gets none, and an app that declares no file access
sees none. This is `SUB-PEER-ISOLATION`'s I-2 (*deny-by-default, prefix-scoped grants*) stated for
every profile, not only for entity peers.

### 5.2 Consent is the person's, at install and afterwards

The host shows the requests before an app is adopted, and the person grants them, some of them, or
none. The person can revoke a grant later, in a manager. A request that appears in an update is asked
again; it is never carried over from a grant of the old version. **This is the security gate the embed
convention already names (G1 — its audit-prompt hook, condition C2) applied to apps**, so it is designed once.

**Reach does not have to be all-or-nothing per app.** An app can run with its reach denied and degrade
— a weather app without its radar layer, a radio app that only plays files the person brought. Whether
it degrades well is the app's business. The host's job is to make denial safe.

### 5.3 Enforcement is the host's, per profile

| profile | how a host enforces reach | how it enforces host services and files |
|---|---|---|
| **web document** | a per-frame content-security policy **built from the granted declaration**: request origins → `connect-src`, media origins → `media-src`, image origins → `img-src`; *any origin* → the wildcard for that kind; nothing granted → `'none'` | the host mediates every family over the message lifecycle and refuses what was not granted — the app never touches storage |
| **compute program** | **none is possible from inside**: a program has no ambient I/O at all; reach exists only as a host-provided transport port (§8.3) | ports and imports matched against grants at admission |
| **entity peer** | its transports are host-provided; reach is a grant to a named endpoint | ordinary capability grants — which needs the app to have an identity (`SUB-PEER-ISOLATION` I-5) |
| **native** | the run environment's network policy | the run environment's mounts |

⚠ **A web-document policy that covers only requests misses the commonest path.** An `<audio>` element
fetches through `media-src` and an `<img>` through `img-src`; a policy written for `fetch()` alone leaves
the radio and weather apps' main traffic ungoverned. The declaration therefore needs the element kind,
or a host must conservatively apply one list to all three.

**A rate governor belongs on the host side too.** The suite's per-host request governor (concurrency,
rate, backoff, accounting) is compiled into the bundle it is meant to restrain, so an app that does not
call it is unaffected. Where a host mediates reach (§8.3), the governor moves to the only party that
can enforce it.

### 5.4 Unenumerable reach is a class, not a failure of declaration

The radio app's origins are its data: there is no list to declare. Pretending otherwise produces a
declaration that is always wrong. The honest form is a distinct request — **reach any origin, for
media** — which a host shows differently and a person grants knowingly. It is also a class a deployment
can refuse wholesale. That is a sharper lever than any per-app label.

### 5.5 A trust tier is not a type or a path

A tempting shortcut is to mark some apps "high risk" with a type tag or a path prefix. That creates a
second permission system beside the real one, and the two drift. The real one is: what an app declared,
what the person granted, **and who published it**. *"Isolate the media apps"* is said by publishing them
from a different source and choosing which sources a deployment ships pointed at. A tier label is
fine as UI, **derived** from the declaration and the source, never stored as a separate fact.

---

## §6 Live sources, and where the contract stops

**The boundary to the world outside belongs to the app and the person, not to the convention.** The
convention's job is to make every crossing **declared, granted and attributable**. What an app reaches,
and how it gets its data, is the app's design.

What the contract offers, and why each piece matters at this boundary:

- **Reach is a request** (§5). An app that talks to public weather agencies declares fifteen origins.
  An app whose origins are data declares *any*. The person sees the difference before granting, and a
  deployment can refuse a class wholesale.
- **A bundle names its supplier** (§3.1). Data can ship with the app, come from a source the person
  adds, or come from the person. A directory-style app can be built any of these ways; the convention
  does not prefer one.
- **Holding is not republishing** (§4.4). Whatever an app's data is, a peer that merely holds it does
  not become its publisher. Every publication is an act some party chose.

**Each act therefore has exactly one responsible party**: the app's publisher for what it ships, a
source for what it lists, the person for what they import or grant, the host for what it enforces.
That is a layering property, not a policy about any kind of content. **It is the same separation the
layer map (§1) draws everywhere else, extended to the edge of the system.**

---

## §7 Files and folders

### 7.1 The duplication

Counting only deployed code across two hosts and the filesystem bridge, **at least seven types are a
file**: the bridge's file record, four host-private types (a person's file, an app-kept file, an offered
file, a workspace file), the site convention's named asset, and a desktop host's document types (five
kinds, one shape). Each re-derives *"a name, some metadata, and a pointer to a content blob"*, and none
can be read by the others. **Files keep reappearing because every feature that touches a person's data
needs one, and there is no shared record for them to reach for.**

### 7.2 The shape the substrate already forces

- **A folder is a prefix.** `EXTENSION-TREE` binds `path → hash` and forbids file-or-directory
  constraints: a path may hold an entity and have children. A folder needs no entity to exist.
- **A file is a small named record pointing at a content blob.** `EXTENSION-CONTENT` deliberately
  keeps all metadata off the blob, *not even a filename*, because metadata would break dedup. So the name
  and type must live on a referencing entity, and every deployed file type already has this shape.
- **A folder record is optional** — an entity at the folder's own path, for what a prefix cannot say:
  that an empty folder exists, a display name, an icon, a sort order, share settings. The tree allows
  it without making it mandatory.

### 7.3 The name belongs in the path, not in the record — DERIVED

The filesystem bridge's file record carries its own `path`. **Two identical files at two paths are then
two different entities**, and the record-level dedup the substrate promises is lost. Every copy, move
or rename mints a new entity. The pre-split archive argued this exact point for the original files
domain: a name is a location concern, so a rename should create no new entity. Core's own illustrative
example (one hash bound at two file paths) assumes that reading and is false under the bridge's current
record.

**Lean: the portable file record carries `{media_type, size, modified_at?, content}` and no name or path.
The name is the last path segment.** Then a copy is one new binding, a rename is a re-bind, identical
files are one entity, and a shared folder's manifest deduplicates across everyone who holds it.

**The cost, stated:** a display name that is not a legal path segment (characters, length,
normalization) needs a home — the folder record (§7.2), or a `display_name` that is excluded from what
makes two files the same. That is a real design choice and is §10 Q8.

### 7.4 Access: grants by prefix — and the gap under it

**An app's access to a person's files is a grant over prefixes in `files/`**, read or write. The grant
model already has the `resources` dimension for exactly this, and runtime delegation lets a host
attenuate its own authority down to one app. Two prerequisites:

1. **The app needs an identity to be a grantee.** Grants name an identity hash. For an entity-peer app
   that is its keypair (I-5). For a web-document app the host is the party that enforces, so it can hold
   the grant on the app's behalf and mediate over the message lifecycle. **The person-facing model is the
   same either way: "this app may read `files/music/`."**
2. **The bytes are as private as the namespaces they are bound in.** A content read is capability-gated
   twice — the handler, then the namespace path — and under the namespace-scoped topology (the production
   default, and a MUST for any multi-party deployment) a read under a namespace returns a blob only if it
   is bound there (`EXTENSION-CONTENT` §6.4.1–§6.4.2). **Knowing a hash grants nothing.** A person shares
   bytes by granting a namespace — their whole default one (rare), or a named one holding exactly what they
   share — and in either case the grant that reveals the hashes is the grant that delivers the data. So
   the file convention gets privacy from the grant table, with no new mechanism. It only has to say that a
   person's files are bound in a namespace that is not granted broadly.

**"Open a file from my files" is a host service, not an app capability.** The deployed `x-request-file`
opens the device's file chooser. The same message can open a chooser over the person's `files/`. That
grants **one** file for **one** use, the way an operating system's picker does, and it needs no
standing grant at all. This is the commonest case and the least privilege.

### 7.5 Sync, share and transfer are already built from these parts

| operation | mechanism | lands |
|---|---|---|
| sync a folder across my devices | subscription on the prefix + content closure; the filesystem bridge on each end that mirrors to a real disk | `DOMAIN-LOCAL-FILES` §5–§6; `PROPOSAL-KEEPING-A-COPY-CURRENT` |
| share a file or a folder | a share record whose target is `{blob}` or `{prefix}` | `APP-CONVENTION-SHARE` |
| move the bytes | chunked, resumable, pull-based transfer; served by anyone holding the chunks | `EXTENSION-CONTENT` |
| concurrent edits | last-arrival-wins by default; merge through revision history when it matters | `DOMAIN-LOCAL-FILES` §1.1; `EXTENSION-REVISION` |

**What a shared file record buys is that these compose across hosts.** A folder synced by a desktop
host from a real disk is readable as files by a browser host, and an app's recording saved in the browser
appears in the desktop's mirrored folder. Today each host's types stop at its own boundary.

### 7.6 The save path, end to end

An app records something → hands the bytes to the host (a host service) → the host stores a content blob
and binds a file record at a path in the person's `files/` that the person chose, or that a write grant
covers → the person shares the folder, or syncs it to another device. **The app never learns where the
bytes went, and the person's file is theirs, not the app's**, which is why it survives the app's removal
(§4.5).

---

## §8 Streams

### 8.1 Every stream is chunks

Almost every system that moves a continuous source moves it in packets, and this one can too. **A stream
is a source cut into chunks**: bytes accumulate with their timestamps, and a chunk is closed when a time
limit or a size limit is reached, whichever comes first. Each closed chunk is a content blob. The stream
is **a set of chunks that grows**, and its live edge is the newest one.

| | what it is | what it needs |
|---|---|---|
| **a large finite object** (a VM disk, a dataset, a video file) | a blob already chunked by `EXTENSION-CONTENT` | progressive delivery over the host contract — ranged reads or chunk iteration, with progress. No new primitive |
| **a continuous source** (radio, live TV, a microphone, a sensor, a terminal) | a growing set of time-or-size chunks | **a format for the growing set** (§8.2). No new primitive |

**So the format is the work, not the mechanism.** Chunks are content; the set grows; a reader subscribes
to the set's head. All three exist.

### 8.2 The format is the chat shape, lifted

The chat convention already solved a set that grows with time and is followed live: a genesis entity
whose hash names the conversation, each author's entries in their own tree, a reader's view as the union,
and subscription for delivery. **A stream is the same shape with one author**, and a multiplayer game with
two:

| | genesis | entries | reader |
|---|---|---|---|
| a chat | the conversation | messages, per author | the union, ordered |
| a stream | the stream (source, codec, chunking limits) | chunks, in sequence | follows the head; plays or records |
| a turn-based game | the game (app format, players) | moves, per player | replays both logs |

**Lean: extract the shape from the chat proposal into one pattern** (a genesis, per-participant
append-only logs, a union view), and let chat, streams and games each be a small vocabulary on top of it.
The growth rule (`SYSTEM-DATA-EXCHANGE` §2.5, a bounded head plus pages) keeps a long stream's index
bounded. Recording comes free: a recording is the chunks already held. Any holder of the chunks can serve
them, so one-to-many comes free too.

### 8.3 Where a stream enters an app: the host

An earlier study declined an application-level byte pipe, and that still holds. An app does not open
sockets. **The host hands it chunks and takes chunks from it**, as the `stream` service the app wrapper
reserves. The generic host's compute-program draft already has a `stream` port kind; a web document gets
the same service over its lifecycle; an entity peer gets it as a transport. The host opens, governs (§5.3)
and accounts for every stream.

**A live media track** (WebRTC audio or video) is a **transport optimization** for the same stream, for
when chunk latency matters — a call, a duet, a game. It needs a media section in signaling, which is
extension work in another lane. It is not a different model: the chunks can be recorded from it the same
way.

### 8.4 A stream becomes a file when it ends

A recording, a capture or a downloaded episode is its chunks, joined into a blob, with a file record
(§7.6). **Streams end where files begin**, and the file record is the hand-off point.

---

## §9 Where the generic host fits

The generic host work stopped at a clean seam, and this arc lands on it.

- **`offered` is the one hostability contract** (§3.2): extend it from compute imports to app profiles,
  and admission is one check for every kind of app.
- **Host services are ports.** `x-assets`, `x-workspace`, `x-files` and a future stream service are, in
  the generic host's terms, ports with roles and shapes that the host binds to drivers. **Describing the
  web-document contract in that vocabulary gives one request language for every profile**, which is what
  §5.1 needs.
- **The bridge host's open list** (a transport-shape home, an import-provider contract — today *zero
  providers* — and connection lifecycle) **is the stream work of §8.3.** It needs no separate track.
- **Native apps** are the run-environment study's driver family (process, container, microVM, WASM). A
  native profile is a run environment named in an envelope, and nothing about distribution changes.

---

## §10 Open decisions

Numbered for reference while this document is refined. Leans are leans.

| # | question | lean |
|---|---|---|
| **Q1** | One app convention with profiles, or one per profile sharing an envelope? (Hosting unification §5.1) | **one envelope convention; each profile's payload format is its own document** — the compute-program draft becomes the compute profile |
| **Q2** | Where do catalogs live — the deployed `/{peer}/apps/{set}/…`, or a declared convention namespace? | declare it; whether `{set}` (games/apps) is a path level or a catalog field is open — **it is a presentation category, which argues for a field** |
| **Q3** | Does `offered` name app profiles? | yes (§3.2) |
| **Q4** | The host-service wire names: keep the experimental `x-` prefix or name them as a convention? | **rename once, when they enter a convention, while the rename is still one table.** A name marked experimental that becomes standard either breaks everyone or misleads forever |
| **Q5** | Where does a held copy live versus a republished one (§4.4)? | **answered by core §1.4**: held → the publisher's paths in the holder's tree, served or not by grant posture; republished → the holder's own catalog and content namespace, by explicit act |
| **Q6** | Is an import record the same record type for apps and for data bundles? | yes, if the reference atom carries it — one mechanism (§4.1) |
| **Q7** | The request vocabulary: per element kind (requests / media / images) or one list? | per kind, with *any* as an explicit value (§5.3, §5.4) |
| **Q8** | The file record: name in path only, or a separate display name? (§7.3) | path only, display name on the folder record; to be tested against non-ASCII and long names |
| **Q9** | Does the filesystem bridge adopt the portable file record, or map to it? | **map**: the bridge's record describes a disk, the portable record describes a file, and the bridge projects one onto the other |
| **Q10** | Folder record: mandatory, optional, or absent? | optional (§7.2) — needed for empty folders, which the folder-sync milestone left open |
| **Q11** | Streams for web documents: host-mediated chunks, direct media reach, or both? | both, named separately in the request (§8.3); chunks are the model, direct reach is a grant |
| **Q12** | Can chat's shape be extracted into one pattern that carries chat, streams and turn-based games? (§8.2) | yes, lean; the house-radio spike measures the stream half |
| **Q13** | What is the identity of a web-document app for grants: its own key, or a host-held grant per app? (§7.4) | host-held for the web profile; own key for the entity-peer profile; one model for the person |
| **Q14** | Does "L5" name a layer or a kind of thing? (register `AT-8`) | **a kind**: this arc puts presentation conventions (site, feed), an execution envelope (apps) and a data record (files) side by side, and none is above another |

---

## §11 Order of work

1. **This document**, refined in place as the hosts and the app suite build against it.
2. **Two proposals:**
   - **the app envelope — first, written as `PROPOSAL-APP-CONVENTION-APPLICATION` (DRAFT 1)** — §3, §4 and §5: the envelope, catalog, profiles, sources, import record,
     remove split, request vocabulary, and the holding rule. The schema half is co-authored with the
     app suite that already ships the catalog, because they own that format today;
   - **the file and folder record — second** — §7: the record, the folder record, the `files/` paths, the grant
     shape, and how the filesystem bridge maps onto it.
3. **Spikes, in parallel with the proposals** — each answers one question by building the smallest thing:
   `EXPLORATION-SPIKE-FILES-FOLDERS-AND-THE-SWARM-…` (one file record across two hosts; one file from three
   holders), `EXPLORATION-SPIKE-LIVE-STREAMS-AND-MULTIPLAYER-…` (the house radio; a chess game between
   two people; a terminal into an environment), `EXPLORATION-SPIKE-REPO-BUILD-ENVIRONMENT-…` (a VM image as
   a tree; one app built twice; one repository cloned).
4. **Streams after both**, because they need the envelope's request vocabulary and the file record as
   their end point. The chunked-stream format (§8.2) can be measured any time.
5. **In parallel, by building** — nobody waits on this document:
   - a web host measures what each app contacts, then enforces the granted declaration per frame;
   - the app suite moves its existing origin table into its manifests;
   - a host that cannot run web documents learns to browse and hold them;
   - compute programs get a real fetch instead of a build-time embed.

---

## §12 What this does not establish

- **Nothing here is ruled**; DERIVED rows are arguments awaiting a proposal and cross-host review.
- The measurement in §2 is one suite and two hosts at one point in time. The counts are for shape, not
  for citation.
- The legal posture of any deployment is not assessed (§6). This document only makes each act separately
  attributable.
- **No conformance check exercises any claim here.** A claim about what a route returns, what a path
  resolves to or what dedups — §3.4, §4.4, §7.3 — is not validated until a cross-host check drives it.
