# Guide: Peer Concerns and Namespace Conventions

**Version**: 1.1
**Status**: Active
**Source:** Grounded in the web-team SDK namespace-and-peer model. The Rev 6 SDK-Identity-Infrastructure pass added §4.1 reserved-prefix entries for `system/attestation/`, `system/quorum/`, `system/identity/`, `system/role/`, `system/group/`, and the cross-impl UI conventions reconciliation (Godot third-impl contribution) added the §3 multi-peer-per-app variant + §4.3 app-id parameterization SHOULD.

---

## What This Guide Covers

How to think about what a peer is, what defines it, and how to organize its tree. These are conventions — the SDK doesn't enforce them. A peer is whatever you configure it to be: its identity, its handlers, its capability grants, and what's in its tree.

---

## 1. What Defines a Peer

A peer is NOT defined by a "type" label. A peer is defined by:

- **Its handlers.** What operations it can process. A peer with `system/tree` + `system/query` + `local/files` serves files and answers queries. A peer with just `system/tree` stores entities.
- **Its capability grants.** What it allows connecting peers to do. A peer that grants `{handlers: ["system/tree"], operations: ["get", "list"], resources: ["public/*"]}` is read-only on `public/`. A peer that grants everything is wide open.
- **Its tree contents.** What's actually in the tree. Handlers installed, types registered, data stored.
- **Its identity.** Ed25519 keypair. Cryptographic root for capability chains.

When we talk about "device peer" or "session peer" below, those are shorthand for common capability/handler/tree combinations. They're archetypes — patterns that recur — not a type system.

---

## 1a. Your data and other peers' data — each act, and the grant it takes

A peer's tree holds two kinds of data (`ENTITY-CORE-PROTOCOL.md` §1.4, *Local view*):

- **Authoritative data** — everything under your own peer id, `/{you}/…`. You hold the key. It is yours, and other
  peers treat it as the canonical source.
- **Cached remote data** — everything under another peer's id in your tree, `/{bob}/…`. It is your copy of what Bob
  has. It may be stale, incomplete, or obtained through someone other than Bob.

**Your peer may write anything anywhere in its own tree** (§1.4, *Authority layers*, layer 1). That includes
`/{bob}/…`: any peer can store a claim about what another peer's tree holds, right or wrong. Such a claim carries no
weight of its own: only Bob's signature says an entity is Bob's (layer 2), and only Bob, or a subscription to Bob,
says it is current (layer 3). **Writing into your own tree never takes anyone else's permission. A grant is needed
only when one peer acts on another peer.**

| you want to | what happens | where it lands | the grant it takes, and who issues it |
|---|---|---|---|
| **look** at a friend's data without keeping it | `system/tree` `get` on your friend's peer | nowhere | your friend grants you `get` on those paths, on their peer |
| **keep a copy** | the same `get`; then your peer `put`s what it got | `/{friend}/…` in your tree: cached remote data | the same read grant from your friend, and nothing else |
| **make it your own** — copy it, change it, commit | your peer writes under your id; `system/revision` `commit` records it | `/{you}/…`: your authoritative data | none: your tree, your key. Bytes you did not change are stored once (§1.7) |
| **let a friend have your version** | your friend reads from your peer and keeps a copy | `/{you}/…` in **their** tree | you grant your friend `get` on your paths. Your namespace and your signature say it is yours; the history says what you changed |
| **let someone else change your data** | they call `put` (or `merge`, `push`) on your peer | `/{you}/…` on your peer | you grant them `put` on those paths. **This is the grant that lets someone else write your claim.** Give it only to someone you want editing your tree |

### 1a.1 When one of your peers does it for another

A person with several peers — a laptop and a home server, say — often wants one to do these acts for the other: *"home
server, keep a copy of Bob's repository, and keep it current."* The same table answers what the laptop needs:

- **For the home server to keep a copy of Bob's data**, the laptop needs a grant from the home server to make that
  request, and nothing over `/{bob}/…`. The home server reads from Bob under the grant **Bob** gave **the home
  server** — the source judges every read against what it granted the peer reading it, never against the laptop
  (`EXTENSION-REVISION.md` §9.4) — and stores at `/{bob}/…` what Bob served.
- **For the home server to write into its own data** — merge a folder into its `files/`, import, fork, build — the
  laptop needs the home server's `put` on those paths. Those writes are the home server's own claim, and the laptop
  steers them: this is the last row of the table.
- **Revoking the laptop's grant stops what it asked for.** A request that kept running after the laptop was revoked
  would be acting on authority nobody holds any more.

⚠ **Do not grant `put` at `/{bob}/…` so that someone can have your peer keep Bob's data.** That grant lets its holder
write anything in your tree under Bob's id, or put back an older copy, and keeping a copy needs neither.

**How often a copy is refreshed is not part of any grant.** Keeping a copy current is the same act repeated: when the
peer starts, when what it is asked to keep changes, when it reconnects to the source, on a subscription's
notification, or on a timer the keeping peer chooses.

---

## 2. The Concern Matrix

Every peer sits somewhere on these dimensions. The dimensions are independent — any combination is valid.

### 2.1 Lifecycle

How long does this peer exist?

| Lifecycle | Description | Example |
|-----------|-------------|---------|
| **Persistent** | Survives restarts. Lives as long as the hardware/service. | Peer on a home server |
| **Long-running** | Extended lifetime, not hardware-bound. | Desktop application's peer |
| **Session** | Created for active use, cached between uses. | User's login context |
| **Ephemeral** | Created for a task, discarded after. | One-off sync worker |

### 2.2 Autonomy

Who controls this peer's lifecycle?

| Autonomy | Description | Example |
|----------|-------------|---------|
| **Autonomous** | Self-managing. Starts on boot, runs until stopped. | Server peer |
| **Managed** | Another peer controls creation/teardown. | Session peer managed by an application |
| **Embedded** | Runs inside an application as a library. | App using entity system internally |

### 2.3 Visibility

Does the user know this peer exists?

| Visibility | Description | Example |
|------------|-------------|---------|
| **Transparent** | User interacts directly. | Peer in entity shell |
| **Abstracted** | User interacts through a UI layer. | Peer behind a desktop app |
| **Invisible** | User has no idea the entity system is involved. | Internal data layer |

### 2.4 Capability Surface

What does this peer allow?

| Surface | Description |
|---------|-------------|
| **Wide** | Broad grants — full tree access, many operations. Development, single-user. |
| **Scoped** | Grants restricted by path prefix, operation set, handler set. Multi-user, production. |
| **Minimal** | Read-only access to specific subtrees. Public-facing, untrusted connections. |

### 2.5 Persistence

How is storage configured?

| Storage | Description |
|---------|-------------|
| **Durable** | SQLite or equivalent. Survives process restarts. |
| **Cached** | Durable but expendable. Can be rebuilt from other peers. |
| **In-memory** | Lost on shutdown. Tests, ephemeral workers. |

---

## 3. Common Archetypes

These are recurring combinations of the dimensions above. They're useful vocabulary, not protocol categories.

### Device Archetype

Persistent + autonomous + durable storage + wide capability surface (for local use).

The peer on a person's device — a machine they own — that exposes its host. Provides persistent storage. Other peers connect to it.

**Typical handlers:** `system/tree`, `system/query`, `local/files`, extensions (subscription, history, revision, etc.)

**Typical tree:**
```
system/                          The entity system's own machinery and state
host/                            The world beneath the protocol, as this peer reaches it (§4.1a)
    filesystem/{root}/           Directories the granter chose, one root each
    process/{id}                 Processes started by grant, and their records
    workload/{name}              Programs this peer keeps running
    platform/                    Facts about the machine, and its live readings
storage/{identity}/              Whose data, on a peer several people share
```

`host/` is what makes it a "device" archetype — it exposes its host. **On a machine running several peers, one of them
is the one whose host reaches the machine**, and it exposes it; the others reach the machine through that peer, by
grant, rather than each exposing it again. *(The filesystem bridge that ships today lives at `local/files`; §4.1a.)*

### Application Archetype

Long-running + autonomous or embedded + variable visibility.

A program using the entity system. Ranges from invisible library usage to fully entity-native interface.

| Integration depth | Visibility | SDK depth |
|-------------------|------------|-----------|
| Library | Invisible | L0-L1 |
| Connected | Abstracted | L1-L2 |
| Native | Transparent | L1-L4 |

**Typical tree (native):**
```
system/                          Protocol infrastructure
app/{app-id}/                    Application state
    workspace/                   UI state
    settings/                    Configuration
```

#### Multi-peer-per-app variant

Native applications **MAY** run more than one peer in a single process. The recurring shape:

- One **app peer** owning `app/{app-id}/workspace/...` and `app/{app-id}/settings/...`. Typically no TCP listener and minimal sync engines so UI ephemera (window state, draft inputs, selections) don't broadcast to the network. Always present, regardless of network state.
- Zero or more **network peers** connected to the entity network. Full sync / replication / TCP listener. Browsed by application UI as data sources. User-managed lifecycle (connect, disconnect, add, remove).

This composes cleanly with the namespace conventions: `app-id` already scopes UI state away from network peers, and the L0/L1 access model treats each peer as an independent tree. Cross-peer routing inside the application uses the same SDK primitives as cross-process routing — `execute()` against the chosen peer, `watch()` against its tree.

**When to use this variant:** native applications where UI state must persist independently of network connectivity (most desktop apps), where the user manages multiple independent peer connections (multi-account UIs), or where embedding the app's own peer at the top of the L0 boundary simplifies capability reasoning. The single-peer-playing-multiple-roles shape (§4.4) remains valid and simpler for less differentiated cases.

### Session Archetype

Session lifecycle + managed + abstracted + scoped capabilities.

Created when a user authenticates. Gets capability grants derived from the user's identity. Connects to device peers to access data.

**Typical tree:**
```
system/                          Protocol infrastructure
app/{app-id}/                    Application state
knowledge/                       Synced content
projects/                        Synced content
```

### Service Archetype

Persistent or long-running + autonomous + scoped capabilities.

Provides functionality to connecting peers. Content at top level, access controlled by grants.

**Typical tree:**
```
system/                          Protocol infrastructure
(whatever the service provides)
```

---

## 4. Namespace Conventions

### 4.0 What a path convention is, and how to place something new

**A peer lays out its tree as it likes.** The core says so in its own words — *"These conventions are choices, not
requirements. The system functions identically with arbitrary path names"* — and it supplies the mechanism that makes
divergence safe: *"the grant's `resources` patterns tell the connecting peer where to find system data on this peer"*
(`ENTITY-CORE-PROTOCOL.md` §1.9). **A peer that diverges is conformant and says where things are through its grants.**
The conventions in this section are offered so that peers which choose them converge; they are not imposed.

**A convention pins a name only when one of two things is true:**

1. **someone must find the thing with nothing to configure and no grant to read** — a stranger reading a published
   index (§4.1b), or a reader constructing a path from a name it already holds; or
2. **two parties would otherwise collide destructively** — an application's private workspace written over a
   convention's published index (§4.1b), a person's save landing under one application's id (§4.2a).

**Everywhere else a convention offers a default**, and grants say where a peer actually put things. Both strategies
are in use: a feed's index is pinned (`APP-CONVENTION-FEED.md` §4.2), while a site lives at any path its publisher
chooses and is found through its pin and manifest (`APP-CONVENTION-SEMANTIC-CONTENT-SITE.md` §2). §4.1c lists the names
some convention pins.

**Four questions place anything new.** Every top-level name below is one answer to them, and every collision found so
far has been two answers sharing one name:

| question | answers | what it decides |
|---|---|---|
| **Audience** — who is it addressed to? | nobody (private) · the person · a stranger (published) | whether it may be projected into a publication |
| **Sync** — does it travel? | with the peer's owner, to their other peers · never: bound to this peer's world · not at all: ephemeral | §6 |
| **Storage or interface** — what is at the path? | entities this peer is the authority for · a live view of something outside the protocol | whether a read is an answer or a look |
| **Layer** — what does it belong to? | the entity system · the application tier · the world beneath | `system/` · `app/`, `files/`, … · `host/`, `ext/` |

**Is it the entity system?** — the question `system/` turns on. The entity system is the machinery that emerges from
the primitives (`ENTITY-CORE-PROTOCOL.md` §1.9): the tree, types, handlers, capabilities, content, compute,
continuation, subscription, inbox, history, revision, identity, the transports that carry entities between peers. Ask
three things:

1. **Subject** — is it about entities and the system's own operation of them, or about something that is not the
   entity system: a machine, an operating-system process, a git repository?
2. **The other side** — is there none, or is it a peer, or a carrier of the system's own bytes (a server holding
   content by hash); or is it something that has never heard of the protocol?
3. **Vocabulary** — is it stated in the system's own terms, or is it a foreign model translated in?

**Three times the first answer ⇒ `system/`.** Otherwise it belongs outside `system/`, however general it is. **Being
an extension does not place something in `system/`**: placement follows the domain, not the fact that a thing is a
handler or an extension (`ENTITY-CORE-PROTOCOL.md` §1.9, *Domain over category*). A filesystem bridge is an extension,
works across many filesystems, and does not live in `system/`.

### 4.1 Reserved Prefixes

> ⭐ **Read this before the table: `app/…` names TWO different namespaces and they are the same bytes.**
>
> - **A type-tag namespace.** `app/feed/entry` is a value in an entity's `type` field. It is not a
>   location and nothing resolves it in a tree.
> - **A tree-path namespace.** `/{peer}/app/…` is a location in a peer's tree.
>
> **They share a spelling, they are not the same space, and a document pinning one MUST say which**
> (`GUIDE-APPLICATION-DEVELOPMENT.md` §2.3). This is stated because it is not a theoretical hazard:
> a static analyzer written by the party that owns this vocabulary has confused the two in four
> distinct shapes — a prefix with a trailing slash, a complete pinned path with none, a parametric
> type family, and a comment *explaining the confusion*, parsed as an emission. **A heuristic is the
> only available discriminator between them and it fails on exactly the case a convention pins.**
>
> **And inside the tree-path space there are two opposite purposes**, which §4.1b separates: an
> application's **private** working state, and a convention's **published** index addressed to a
> stranger.

Each extension's own spec is the authority for the namespace it owns and the layout inside it; the rows below are the reserved prefixes an implementer meets first, not the whole set. **Installation** at `system/*` is governed by two different rules on two different paths: `ENTITY-CORE-PROTOCOL.md` §6.2 (the dispatch path — authorized by the standard dispatch capability check like any other registration; the protocol reserves nothing there, and a peer that refuses `system/*` installs is applying deployment policy through that same capability check, so its refusal is the check's DENY — `403 capability_denied`, §3.3) and `SDK-OPERATIONS.md` §11.6 (the in-process path — how a peer's own standard extensions are installed, and not constrained by §6.2). The `(When EXTENSION-X registered.)` rows below are the output of that second path.

| Prefix | Meaning | Who uses it |
|--------|---------|-------------|
| `system/` | **The entity system's own machinery and state** — what passes §4.0's three questions. Handlers, types, identity, capabilities, the state of the extensions that are the system's own, config. | Every peer. Application code reads via SDK operations but doesn't write directly. |
| `system/attestation/` | (When EXTENSION-ATTESTATION registered.) Substrate signed-claim entities. **Application code MUST NOT write directly via `tree:put`** — go through `system/attestation:create` / `:supersede` / `:revoke` per `EXTENSION-ATTESTATION.md` v1.2 §6 and the closed-namespace ownership rule §7. | Substrate-aware peers. |
| `system/quorum/` | (When EXTENSION-QUORUM registered.) K-of-N node entities + self-event attestations. Closed-namespace ownership per `EXTENSION-QUORUM.md` v1.2 §3.4 — other extensions MUST use their own top-level namespace (`system/history/...`, `system/role/...`), NOT nest under `system/quorum/{q}/`. Use `system/quorum:create` / `:update` / `:publish` / `:verify` for writes. | Quorum-aware peers. |
| `system/identity/` | (When EXTENSION-IDENTITY registered.) Identity infrastructure. `peer-config`, identity-cert attestations (per audience tier `internal/public/relationships`), identity-binding helpers, controller-events stream. Application code MUST NOT write directly — go through `system/identity:configure` / `:create_attestation` / `:supersede_attestation` / `:revoke_attestation` / `:publish_attestation` per `EXTENSION-IDENTITY.md` v3.5 §6. Bootstrap (the first `:configure` call) goes through the L0 helper library defined in `SDK-IDENTITY-INFRASTRUCTURE.md` §7. | Identity-aware peers. |
| `system/role/` | (When EXTENSION-ROLE registered.) Role infrastructure. Role definitions, assignments, exclusions, derived-token linkage. Per role v2.0, role-definition writes go through `system/role:define` (default) — direct `tree:put` to role-namespace paths is reserved for system-extension and administrative use. | Role-extension-aware peers. |
| `system/group/` | (When EXTENSION-GROUP registered, v1.5 sweep landing post-substrate.) Group infrastructure. Member entities, subgroup entities, governance entities, acting-on-behalf-of attestations. Same write discipline as identity. | Group-extension-aware peers. |
| `system/runtime/` | Runtime-instantiated machinery that doesn't fit any single extension's namespace. Per-call, ephemeral; system-privileged; unfitted-elsewhere. Parallel to `app/{app-id}/` for application content. Specs describing particular purposes enumerate sub-purposes. See `SDK-OPERATIONS.md` §11.6.7. | SDK / kernel runtime. |
| `host/` | **The world beneath the protocol for this peer, as this peer reaches it** — the files, processes, devices and networks of whatever this peer executes on (§4.1a). Never published; never travels. | Peers that expose their host (device archetype). |
| `app/{app-id}/` | **Private** per-application state. Workspace, settings. **Addressed to nobody** — not published, and a publisher's projection excludes it. | Peers running applications. Scoped by app ID so multiple apps can coexist. `{app-id}` is claimed by writing (`GUIDE-ENTITY-WORKBENCH-APP.md` §3), **subject to the closed exclusion set in `GUIDE-PEER-CONCERNS-AND-NAMESPACES.md` §4.1b (this guide, below)**. |
| `app/{convention}/` | **Published** application-convention data — an index or well-known path a convention pins, **addressed to a stranger**. The declaring convention's own spec is the authority for the layout inside it. | Every peer publishing under that convention. **The set is closed and enumerated in §4.1b**; it is not open to an application. |
| `local/` | **The filesystem bridge's home, and nothing else.** `local/files`, with associated config at `system/config/local-files/...` (or similar per the handler's convention). It predates `host/` and keeps what ships; nothing new goes here (§4.1a). | The filesystem bridge. |
| `ext/` | **What reaches outside the entity system, other than this peer's host** — today, the bookkeeping of a foreign system reached across a boundary: version control, mail, a package store, a third-party web origin — one segment per technology, `ext/<technology>/`. Never the imported content itself (§4.1a). | Peers running a bridge to that technology. |
| `storage/{identity}/` | **A scope, not a kind of data:** whose data, on a peer several people share. Each identity with data on the peer — a person's, or a group's — has one, and inside it the one-person layout repeats: `storage/{identity}/files/` and so on (§4.2a). A peer one person uses needs none. The word is under review (§10 Q7). | Peers several people share (device archetype). |

#### 4.1a `host/` versus `local/` versus `ext/` — what the split means

**Three of the prefixes above hold the world outside the protocol, and the line between them is *what we are standing on* versus *what we are reaching out to*:**

- **What this peer executes on is stood on.** Its filesystem and its processes, first of all. The system runs **on**
  these; they are substrate as well as something to adapt. That is `host/` — and, for the one bridge that predates it,
  `local/`.
- **Another system is reached across a boundary.** Version control, a package store, mail, a third-party web origin:
  optional integrations a deployment may or may not have. That is `ext/`.

**The test, when it is unclear: is it part of what this peer executes on, or another system?** A git repository on
this host's disk is reached through the filesystem, and its files are `host/`'s. Git as a technology — its objects,
its remotes, its names for things — is a bridge, wherever the repository is.

**What `host/` is.** It is the world beneath the protocol for this peer, as this peer reaches it. It is relative to the peer:
`/{peer_id}/host/` is that peer's world, whoever supplies the reach. Six consequences, the first being where readers
most often go wrong:

1. **In a browser, the host is the browser, as this origin.** A browser peer's `host/` holds what the person handed
   over — a directory they picked is a root — and nothing else. **The origin's own storage
   is not `host/`**: it is where the peer keeps its own entities. **An embedding page is not this peer's host either**:
   it is an application-tier host, a different meaning of the word (§4.3).
2. **Nothing under `host/` is ambient.** A directory is reachable as a root the granter chose and named,
   `host/filesystem/{root}/`, and nothing outside the roots is reachable at all.
3. **One level, always.** A layer further down — a hypervisor beneath a guest, a machine beneath a container — reaches a
   peer only as one more root its host chose to present. There is no `host/host/`.
4. **One peer exposes a machine.** On a machine running several peers, the peer whose host reaches the machine exposes
   it, and the others reach it through that peer by grant (§3, device archetype).
5. **It is never published and never travels.** It is also non-deterministic by nature: two peers reading "the same"
   `host/` path read two different worlds. Determinism ends where `host/` begins.
6. **Access to it is its own danger class.** A grant over `host/` grants the authority of the account the peer runs as
   — for processes, the same as remote login. A grant reaching into `host/` should name it literally. A broad grant
   issued before a host interface existed was not consent to it.

**Layout:** `host/filesystem/{root}/` for directories, one root each; `host/process/{id}` for processes started by
grant and their records. Each is named for the technology it reaches, in the singular for the set
(`STYLE-NAMING-CONVENTIONS.md`: one name per domain, not inflected). Two more sit beside them:

- **`host/workload/{name}`** — a program this peer keeps running on the host: a service, a container, a virtual
  machine, kept in the state it was asked for by a supervisor. A process record is one run that nobody restarts; a
  workload is kept alive. It is not the entity system (§4.0): what runs is a foreign program, and it acts with the
  host account's authority, which is why its grants belong under the prefix that names it (consequence 6).
- **`host/platform/`** — facts about the machine: what it is (operating system, processor, memory installed) and live
  readings (memory and disk free). They describe the world beneath, not the peer's own state.

**Which handlers this peer can dispatch is the entity system's own fact** and is answered by the system, not from
`host/`. **Which kinds of program the host can run** — a plain process, a container, a virtual machine — is the
workload's.

**`local/` — kept for what ships, closed to anything new.** The filesystem bridge lives at `local/files`, and that is shipped fact. It predates `host/`, and its name asserts
*locality*, which a network-mounted filesystem falsifies: the same interface reaches it and it is not local. A prefix
naming *whose world* survives that case; one naming *how near the bytes are* does not. **The successor is additive** —
`host/filesystem/`, alongside, not a rename — and **nothing new goes under `local/`.**

**`ext/` — what reaches outside the entity system, other than the host.** The name is short and deliberately broad: it
is the entry to a namespace that branches widely below it, and it reads as *external*, *extension* and *extra* alike —
a deliberate exception to §4.3's full-words rule. **Two rules keep the breadth safe:** each segment under it has one
owner, and **the segment after `ext/` names a technology or an extension, never a peer** — another peer's data lives
at that peer's own path (`ENTITY-CORE-PROTOCOL.md` §1.4), never at `/{me}/ext/{other-peer}/…`.

**Its occupants today are bridges.** A bridge's state lives under `ext/<technology>/`, `<technology>` the technology's
own name in lowercase (`ext/git/`, `ext/nix/`). The spellings `bridge/…`, `system/bridge/…` and `app/bridge/…` found in
older text are not this convention: a bridge is neither the entity system (§4.0) nor an application.

**What is under it is bookkeeping:**

- descriptors of the foreign endpoints the bridge talks to, and their sync state;
- the correspondence between each of our names and the foreign system's name for the same bytes, carried verbatim;
- observations of what a foreign source said, and when;
- anything the bridge must retain to be checked later.

**What is not under it is the content.** Imported bytes become ordinary entities named by their own hashes, and they
are stored once however many systems they arrived from. They sit wherever their consumer puts them: a build cites them
by hash and needs no path; a repository convention keeps versions under its own prefix; a person's arrivals go to
`imports/` (§4.2a).

**The correspondence is found from our name**, at a path a reader on another peer can construct with nothing to
configure. That is why this prefix is pinned rather than left to free placement (§4.0). The discipline every bridge
shares is `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT.md`.

#### 4.1b The declared convention namespaces under `app/` — a closed set

**A published application-convention namespace under `app/` is drawn from this set, and this set is
the whole of it.** A convention that pins a tree path declares its namespace in its own specification
(`GUIDE-APPLICATION-DEVELOPMENT.md` §2.3) and it is listed here.

| Namespace | Declared by | What is under it |
|---|---|---|
| `app/feed/` | `APP-CONVENTION-FEED.md` §4.2 | the index head and its pages; any further well-known path that convention pins |

**[MUST NOT] An application-chosen `{app-id}` is equal to a namespace in this table.** Everything else
about claiming an app-id is unchanged: there is still no registry and no reservation step, because the
forbidden set is small, closed and published, so an app can check it without asking anyone.

**Why this rule and not a separate root for published data.** *Partition by root* — a reserved
top-level segment for convention data, leaving `app/{app-id}/` unambiguously private — is the cleaner
design, and it makes *"what does this peer publish"* answerable by looking rather than by rule.
**It is rejected on cost and not on merit:** it moves both of the feed convention's pinned paths,
which shipping implementations already publish *and* read, to buy a partition this table delivers
without moving a byte. ⚠ **If this set ever grows past a handful, revisit that** — a rule scales by
enumeration and a root scales by construction.

**What the collision was, so the rule is not mistaken for tidiness.** `{app-id}` is claimed by
writing, with no mechanism preventing any particular name. An application claiming the app-id of a
convention writes its **private** workspace over that convention's **published** index path. Both
documents were correct in isolation and neither acknowledged the other.

#### 4.1c Top-level names some convention pins

**A convention that pins a top-level name, or a name directly under one, says so in its own specification and is
listed here** — the same practice as §4.1b, one level up. **Each row is owned by the document that pins it.** The
table is how anyone sees what is claimed: nothing in it is forced on a peer, and a new row says why the thing cannot
be left to free placement (§4.0).

| Name | Pinned by | Why it is pinned rather than free |
|---|---|---|
| `system/…` paths named in the core | `ENTITY-CORE-PROTOCOL.md` §1.9 | a recommended layout; only `system/protocol/connect` is structurally fixed, and every other location is communicated through grants |
| `app/{convention}/` | §4.1b, and each convention's own specification | a stranger reads a published index cold |
| `files/`, `imports/` | §4.2a | a second host must open the same content; a save under one application's id collides |
| `ext/<technology>/` | §4.1a | a reader on another peer constructs a correspondence path from a name it already holds |
| `host/` | §4.1a | not for discovery — a host is never published — but so that a grant reaching it is visible as what it is |

**What is not pinned, and why that matters.** A **site** lives at any path its publisher chooses: the content-site
convention reserves `sites` as the first segment of an HTTP URL (`APP-CONVENTION-SEMANTIC-CONTENT-SITE.md` §11), **not
as a tree path**. A type string, a tree path and a URL segment are three different namespaces that can share a
spelling, and reserving one does not reserve the others.

### 4.2 Content Domains

Beyond the reserved prefixes, peers can use whatever top-level paths make sense. Common choices:

- `knowledge/` — user's knowledge base, articles, notes
- `projects/` — project-scoped content
- `public/` — content intentionally shared with other peers
- `temp/` — ephemeral working state

**These are examples of free placement, not reservations.** Applications define their own content domains, and a path
used as an example in any specification is an example, not a claim on the name.

#### 4.2a The user-content domain — `files/` and `imports/`

**Two content domains are named rather than open, because their whole value is that every host uses
the same one.**

| Domain | What is in it |
|---|---|
| `files/` | **A person's own content.** Documents, saves, working files — the things that belong to the person rather than to an application. |
| `imports/` | **Staging for a subgraph that arrived from elsewhere.** `imports/{stamp}/`. |

**[MUST] A person's own content is addressed under `files/`, not under an application namespace.**
`app/{app-id}/` is *per-application* state by definition, and a person's documents are not an
application's working state — they outlive any particular application and a second host should open
the same ones. A person's save file living under one application's id is what this rule exists to
stop.

**[MUST NOT] A host projects `files/` into the published root as a side effect of a write to it.**
A user-content domain is addressed to nobody until its owner addresses it to someone; publication of
anything under it is a separate explicit act.

> **This is a rule about publication and deliberately not about the grant table.** A deployment's
> grant posture is the deployment's choice and is not a convention's to mandate. What this says is
> what the domain **means** — and a deployment that wants its connections to exclude a person's
> files now has a declared name to express that against, which is the half that did not exist.
>
> **Who can read the bytes is the grant table's, and the content store already scopes it.** Under the
> namespace-scoped topology — the production default, and a MUST for any multi-party deployment
> (`EXTENSION-CONTENT` §6.4.1) — a content read under a namespace returns a blob only if it is bound in
> that namespace (§6.4.2), and only to a caller granted that namespace. Knowing a hash grants nothing.
> **So a person's files are readable by exactly the parties granted a namespace their blobs are bound
> in**, and a deployment keeps them private by binding them in a namespace it does not grant broadly.
> ⚠ That does not hold in the opt-in single-trust-domain topology, where any hash resolves for any
> capable caller, and a host MUST NOT describe a `files/` entry as private while running in it.
> ⚠ **Nor does it hold on a static publication**, which has no caller to grant: its content store is
> readable by anyone who has the hash. A host MUST NOT describe a `files/` entry as private while its
> blob is reachable from a static publication.

**[MUST] An imported subgraph lands under `imports/`, never directly in `files/`.** The reason is
provenance: an import merges a subgraph somebody else authored, and once it is indistinguishable from
the person's own content, no later act can recover the difference. Staging keeps *I made this* and
*this arrived* separable until a person places it.

**On a shared peer these nest inside the identity scope** — `storage/{identity}/files/…` — rather than
sitting at the top level. One rule, two deployments. *(Derived; no implementation runs this today.)*

⚠ **`host/filesystem/` and `local/files` are not this.** Those are the host's directories reached through a
handler — *the machine's* files. These are entities the peer is the authority for, and they travel with their owner.
Two different things with a similar-sounding name: which is why the host's side is named for the technology.

### 4.3 Naming Principles

- Full words: `host/` not `/dev`, `temp/` not `tmp/`. **One deliberate exception, `ext/`** (§4.1a): a short entry to a
  widely branching namespace whose contents are not yet known, kept broad on purpose. An exception is stated where it
  is made, never inferred.
- **Name a root for what is in it**, not for the mechanism that put it there or for where its bytes happen to be.
- **One word, one meaning.** `files/` is the person's content; the host's side is `host/filesystem/`, named for the
  technology, so the person's word stays theirs.
- **The set, singular:** `host/process/{id}`, not `processes/` — one name per domain across handler, type and path,
  not inflected for English (`STYLE-NAMING-CONVENTIONS.md`).
- `system/` is the entity system's own machinery (§4.0), not a role, and not every extension.
- **Two meanings of *host*.** Standing alone near `host/`, *host* means the world beneath a peer (§4.1a). The program
  that presents peers and applications to a person — a browser shell, a desktop application, an embedding page — is
  also called a host; write **application-tier host** (or *L5 host*) for that one wherever both are in play. They are
  at opposite ends of the stack.
- **Examples are examples.** A path used to illustrate a rule in any specification is not a reservation.
- Application state at `app/{app-id}/` — scoped so multiple apps coexist.
- No language-specific prefixes (`rust_workspace/` → `app/{app-id}/workspace/`).
- App-side path helpers **SHOULD** parameterize `{app-id}` rather than hardcoding it as a constant. A constant turns multi-app coexistence on a peer into a refactor; a parameter keeps the door open at no cost. Default values are fine; the helper signature should accept an override.

### 4.4 One Peer, Several Roles

A single peer may play several roles. It then uses all the conventions in one tree:

```
/{peer-id}/
    system/                      The entity system's own machinery and state
    host/                        The world beneath, as this peer reaches it (if exposed)
        filesystem/{root}/       Directories the granter chose
        process/{id}             Processes started by grant
    ext/<technology>/            Bookkeeping for a foreign system (if bridged)
    app/{app-id}/                Application state — PRIVATE, not published
        workspace/               UI state
        settings/                Config
    app/{convention}/            Convention data — PUBLISHED (the §4.1b set)
    files/                       The person's own content
    imports/                     Staged arrivals, awaiting placement
    knowledge/                   Content
    projects/                    Content
    public/                      Shared
    temp/                        Ephemeral
```

**The two `app/` lines are the ones to read twice.** They are adjacent in the tree, they are
indistinguishable by shape, and one is addressed to a stranger while the other is addressed to
nobody. §4.1b's table is what sorts them, and it is the only thing that does.

As the system matures, these paths distribute across peers naturally. Same paths, different peers owning them.

---

## 5. Application State Conventions

### 5.1 Type Names

| Concept | Recommended type name |
|---------|----------------------|
| Generic setting | `app/state/setting` |
| Selection state | `app/state/selection` |
| Window configuration | `app/state/window` |
| The live window set | `app/state/window-index` |

`app/state/` prefix is language-neutral. Not `rust_workspace/settings`. Not `go_workspace/state`.

**`GUIDE-ENTITY-WORKBENCH-APP.md` §4.2 is the authority for this set**; the rows above are the common ones, not the whole table. An earlier `app/state/layout` row is **retired**: window *arrangement* — splits, ratios, sizing, stacking — is renderer decoration and stays per-implementation. What is portable is window *membership*, which `app/state/window-index` carries (`GUIDE-ENTITY-WORKBENCH-APP.md` §4.2a — **not** §4.2a of this guide, which is the user-content domain).

### 5.2 Path Convention

```
app/{app-id}/
    workspace/                   UI state (windows, layout, selection)
    settings/                    Application configuration
```

The `{app-id}` scoping lets multiple applications coexist on one peer without colliding.

---

## 6. Sync

**What travels follows §4.0's sync question**, so a new prefix's sync class is decided when it is placed, not listed
afterwards:

| class | what | why |
|---|---|---|
| **travels with the owner** | the person's content (`files/`, `imports/`, open content domains); identity-scoped data on shared peers (`storage/{identity}/`); application state, where the application chooses | it belongs to someone, not to a machine |
| **bound to this peer, never travels** | `host/` — another peer's host is a different world; `system/` — each peer's own; a bridge's endpoint descriptors and sync state | it describes or reaches *this* peer's world |
| **ephemeral** | `temp/` | nobody needs it later |

**Granularity:** Per prefix, per peer, or on demand.

---

## 7. Multi-User

Handled through capability grants, not namespace mechanisms.

Each user identity gets grants scoped to their `storage/{identity}/` namespace on shared peers. Login creates a session with limited grants. No special multi-user infrastructure — the capability system provides it.

---

## 8. Progressive Usage

**Level 0 (CLI):** Run peers from command line. Entity shell. No application layer.

**Level 1 (Manual multi-peer):** Multiple peers, manual connections, CLI administration.

**Level 2 (Application):** Install an entity application. Login. Session peer handles everything. Infrastructure transparent.

**Level 3 (Organization):** Server peers with administered grants. Users connect through their applications.

Same protocol, same operations, same capability model at every level.

---

## 9. Combining Archetypes

An implementation's peer kinds are combinations of the archetypes in §2–§3, not new archetypes. A peer that fuses
application and management concerns, a device-like peer that provides connectivity, and an application peer that
manages N network peers are all expressible in the conventions above. Name a peer kind by the concerns it carries,
and do not reuse `system`, which collides with the `system/` path.

---

## 10. Open Questions

1. ~~**Content domain organization.** Should there be a container for user content on session-archetype peers, or is the peer's tree implicitly "the user's space"?~~ ✅ **ANSWERED — §4.2a.** There is a container and it is `files/`. *The peer's tree is implicitly the user's space* was the reading that let a person's documents sit under one application's id, which is how the question arrived back: from a shipping host that had to put them somewhere and had nothing declared to put them in.
2. ~~**Bridge placement.** Identity-bound bridges (my git repo) vs machine-bound bridges (git repo on disk). `bridge/` on application peer vs `host/` on device peer?~~ ✅ **ANSWERED — §4.1a.** The line is *stood on* versus *reached across*: a repository on this host's disk is reached through the filesystem (`host/`); git as a technology is a bridge (`ext/git/`) wherever the repository is, and its state is bookkeeping on the peer that runs the bridge.
3. **Session persistence.** How much state does a managing application cache between sessions?
4. **Peer discovery.** How do peers in a user's network find each other? Bootstrap config, network discovery, or capability chain?
5. ~~**The word at the root of a bridge's state.**~~ ✅ **ANSWERED — §4.1a: `ext/`.** `bridge/` named the mechanism;
   `foreign/` collides with *another peer's*; `external/` and one root per technology were weighed too. `ext/` is short,
   deliberately broad, and an exception to §4.3 stated where it is made.
6. ~~**Programs a peer keeps running, and facts about the platform beneath it.**~~ ✅ **ANSWERED — §4.1a:**
   `host/workload/{name}` and `host/platform/`. Neither is the entity system; both are stood on.
7. **The word for `storage/{identity}/`.** It names a mechanism — where bytes are kept — for what is a scope: *whose*
   data. Operating systems use *home*, *Users* and *usr* for the same thing, and none of them is obviously right here,
   because who a scope belongs to — a peer, a person managing several peers, an identity spanning them — is the
   identity layer's question, not the tree's. **Deferred to that work;** `storage/{identity}/` stands until then. The
   person's own content (`files/`) and what an application holds are built from the system's own abstractions, so the
   word chosen there need not follow an operating system's.
8. **An application-tier host's own infrastructure** — which applications it has installed, the peers it runs, their
   saved state — is neither one application's private state nor a convention's published index. Today it is kept under
   that host's own `app/{app-id}/`. A root of its own beside `system/` is the clean layering, and is earned when a
   second application-tier host on one peer needs to read what the first installed.

---

*These are conventions, not requirements. The SDK operations spec (SDK-OPERATIONS.md) defines the normative interface. These patterns help peers compose well in multi-peer scenarios.*
