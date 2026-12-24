# PROPOSAL — a guide to composing the application tier: every application step rests on a part the substrate already has, and the map that says which

**Status:** DRAFT 1 — 2026-11-10. **A prototype guide: hosts build against it, and it is refined by amendment as they
build.** It lands as a guide when the files and application conventions fold, and its map is re-drawn at every fold
that moves a part. *Amendment 1 (2026-11-11) follows `PROPOSAL-APP-CONVENTION-FILES` DRAFT 4: `pull` converges a
folder's records and its bytes are a second leg; `pull` is one operation a host reaches, not three it assembles; the
attachment is* versions*, which is `EXTENSION-REVISION`; and a folder's merge rule is the folder's. §12 lists the
changes. Amendment 2 (2026-11-11) follows FILES DRAFT 5: a folder's rule is passed on the `pull`, never written as a
peer-wide merge config; every version binds a delete. §12a. Amendment 3 (2026-11-20): §2's parts are named, not numbered as layers, and placed in `SYSTEM-ARCHITECTURE` §2's stack. §12b. Amendment 4 (2026-12-14): the shell is a part, and every operation a person reaches is a shell verb first; a window is a render context of it. §12c. Amendment 5 (2026-12-14): Amendment 4 sent a window through the verb. The shared thing is one typed operation below every face; the verb is its name and its headless proof, and a window calls the operation, never the verb's text. §12d.*

**Proposes:** a new guide, `guides/GUIDE-APPLICATION-COMPOSITION.md` (`Kind`: `subject-guide`). The tier has a guide
for authoring a convention (`GUIDE-APPLICATION-DEVELOPMENT`) and one for building an extension
(`GUIDE-EXTENSION-DEVELOPMENT`). **Nothing tells a host author which parts of the substrate a person-facing feature
is made of**, and without that a host builds beside the substrate instead of on it. This guide is that map.

**Rests on:** `SYSTEM-ARCHITECTURE` §2 (the layers, which §2 here places its parts in), §13.5a (constraint regimes; design divergence by band), §13.5b
(the ladder must be walkable) · `GUIDE-APPLICATION-DEVELOPMENT` §2 (a convention defines format), §4 (composition
recipes are guides) · `SDK-EXTENSION-OPERATIONS` §14 (the operation surface) · `GUIDE-SHELL-FRAMING` §1–§4 (the shell: the verbs every render context shares), **§8.1 (the verb-op seam: one typed op every face drives; normative, and the section Amendment 4 restated the rule without)** and §12 ·
`EXPLORATION-THE-PERSON-S-FILES-AND-APPS-AS-ONE-SYSTEM-ONE-SYNC-ROAD-THREE-APP-KINDS-AND-THE-SEAMS-TO-GET-RIGHT` §1
(the scenarios), which this document supersedes as the tier's map.
**DX** below is `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`; §6.5 is its
authority axis.

**Depends on (drafts it maps, each authoritative for its own rules):** `PROPOSAL-APP-CONVENTION-FILES` ·
`PROPOSAL-APP-CONVENTION-APPLICATION` · `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` ·
`PROPOSAL-A-READ-DOES-NOT-COPY-THE-FILE-A-FOLDER-S-BYTES-ARE-READ-THROUGH-THE-FOLDER-AND-THE-DISK-CAN-REFUSE-WHAT-A-GRANT-ALLOWED`
(`DOMAIN-LOCAL-FILES` v1.6) · `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
(`EXTENSION-REVISION` 3.17).

**Kind**: proposal · **Authority**: non-binding; the guide it proposes is informative except where it quotes a MUST,
and the MUST belongs to the document quoted · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: authors of hosts, SDKs and launchers; authors of application conventions.
**Configuration space:** no change. A guide adds no choice.
**Terms:** substrate SDK — the operation surface a host or peer builds on: the extensions' operations and the bindings that call them (`SDK-*`)
**Terms:** app SDK — the library an app links to speak the host↔app contract well (file menus, save flows, linked documents)
**Terms:** host↔app contract — the messages a running app and its host exchange about the person's files: offer, pick, read, write, watch, versions, refusals (§5)
**Terms:** realization — the operations that discharge a rule, cited by the section that specifies them

---

## §0 The one rule

**Every step of an application feature rests on a part the substrate already specifies, or it is a hole that is named.**
Before anything is designed or built for the application tier, walk the ladder `SYSTEM-ARCHITECTURE` §13.5b requires
to be walkable — *application convention → the extension it depends on → the core protocol → the mathematics* — and
ask, for each step, in this order:

| # | question | if yes, it goes |
|---|---|---|
| 1 | **Is it an extension operation?** Read the extension's own manifest, not a summary of it | use it. Nothing is built |
| 2 | **Is it a composition of operations a spec already describes?** (`EXTENSION-REVISION` §6.3's follow is the worked case) | compose it, as described |
| 3 | **Is the operation there and the binding missing?** (a wrapper, a parameter builder) | the substrate SDK — a binding change, not a new mechanism |
| 4 | **Is it a record two hosts must agree on?** | a convention's format |
| 5 | **Is it a message between a running app and its host?** | the host↔app contract (§5) |
| 6 | **Is it visible only inside one host's own surface?** | the host's choice |
| 7 | **None of the above** | **a hole.** Name it, prototype it against the nearest part, and route what the prototype finds back into the spec |

**Step 7 is where design happens, and it is the only place.** Everything above it is already decided, and a host that
designs at steps 1–6 builds a second answer to a question the substrate has answered once. The second answer is not
neutral: two hosts that each built their own admits, syncs or grants do not interoperate, and **the point of the tier
is that they do.**

**Every operation is one typed function below every face, and its shell verb comes first** (`GUIDE-SHELL-FRAMING`
§3.6, §8.1). Whatever step a part lands on, an extension's operation (1), a composition (2), a binding (3) or a
convention's record (4), the person reaches it through **one typed operation** that runs with no window: the verb-op of
`GUIDE-SHELL-FRAMING` §8.1, held by the extension's or the convention's SDK once it is stable (its §12). **The shell
verb is that operation's name and its proof**: Tier E for an extension's operation, Tier A for a convention's (§4.2–§4.3
there), and a line of text against a real host is how anyone, a second host included, shows the operation works
without a window. A window, a palette, a command line and a program driving the host are **faces over the same typed
operation**: the command line reaches it through the verb's parser, and a window or a palette calls it directly with
typed arguments. **The order of work is the operation and its verb first, with a check that runs it headless, and a
window after.** **Step 6 is the face only: what a window draws, never what it does.** A window that composes substrate
calls itself has built a second surface beside the operation. So has a window that reaches the operation through a
line of text, or through a port that hands back formatted text. A feature reached only through such a window cannot be
run from a command line, driven by a program, or run by a second host against the first.

## §1 Why the tier is built this way

**The substrate is the product.** The core protocol is small, isolated and derived from first principles — content
addressing, Merkle structure, capability chains, three-way merge — where independent designers converge
(`SYSTEM-ARCHITECTURE` §13.5a, Band A). Each extension adds one capability on top of it and narrows the space of
answers for everything above. The application tier is the outermost band, D: the most degrees of freedom, where taste
and front-end reality dominate.

**An application convention gets close to the core's rigour by resting on extensions, not by re-deriving them.** Every
part a convention borrows arrives with its proofs, its conformance checks and its independent implementations already
done. Every part a convention or a host builds for itself arrives with none of those, and is wrong in some way nobody
has found yet. So the tier's design discipline is reduction: **say what the feature is made of, find each part in the
substrate, and design only what is left.**

**Build once, check in isolation, compose, check the composition.** An extension is specified, implemented
independently more than once and checked in isolation. A convention composes extensions and is checked where two
independent hosts exchange its records. A host composes conventions for a person. Each stage tests a claim the stage
below could not: a composition can be wrong where every part is right.

**The hosts are instruments as much as products.** A host that builds a draft finds its assumptions; the draft is
amended; a second, independent host builds it and finds the assumptions the first one shared with the authors. **A
scenario is done only when two independent hosts run it against each other**, because every scenario crosses a peer
boundary, and a reading that holds locally can collapse distinctions that spring apart there.

## §2 The parts, and what each must not know

**These are parts, not layers.** *Layer* is `SYSTEM-ARCHITECTURE` §2's stack, and the last column places each part in it. Everything from *conventions* down this table lives inside that stack's L5.

| part | owns | must not know | in `SYSTEM-ARCHITECTURE` §2 |
|---|---|---|---|
| **machine** | disk, operating system, hardware | anything above | below L_native |
| **the substrate** — core and extensions | bytes and their addresses (core tree, `EXTENSION-CONTENT`); versions (`EXTENSION-REVISION`, `EXTENSION-HISTORY`); who may do what (core capabilities, `EXTENSION-ROLE`, `EXTENSION-GROUP`); who is who (`EXTENSION-IDENTITY`, `EXTENSION-ATTESTATION`); reactions (`EXTENSION-SUBSCRIPTION`, `EXTENSION-INBOX`, `EXTENSION-CONTINUATION`); finding (`EXTENSION-QUERY`); reaching other peers (`EXTENSION-DISCOVERY`, `EXTENSION-SIGNALING`, `EXTENSION-NETWORK`, `EXTENSION-RELAY`, `EXTENSION-REGISTRY`); running programs (`EXTENSION-COMPUTE`) | files as a person thinks of them; apps | L0–L2.5 |
| **the disk bridge** — `DOMAIN-LOCAL-FILES` | mapping a disk directory onto a folder; watching; writing back; the edge of the person's files | apps; which peers a folder is kept current with | L5, bridge extensions |
| **the substrate SDK** | calling the substrate from a host or peer: the bindings, parameter builders, the peer builder (`SDK-*`) | any convention's records | L3–L4 |
| **the operations** | each operation a person reaches, as one typed function over the substrate SDK with typed arguments, a typed answer and typed refusals (`status`, `code`): an extension's operation or a convention's (`GUIDE-SHELL-FRAMING` §8.1's verb-op; SDK Layer 3 once promoted, its §12) | any face: the shell, windows, palettes | L5, on the substrate SDK |
| **the shell** | the named verbs over the operations: parsing a line into a typed call, projecting the typed answer to text, Tier C (tree, handlers, connections), Tier E (each extension's operations), Tier A (each convention's); a session's state (`GUIDE-SHELL-FRAMING` §1, §4, §8.1) | any render context: windows, terminals, palettes. **It holds no logic an operation lacks** | L5, on the operations (`GUIDE-SHELL-FRAMING` §3.1) |
| **conventions** — files, application, share, feed, site, chat | the records two independent hosts must agree on, and **which substrate operations each rule rests on** | any one host's interface | L5 |
| **host** | enforcement, consent, the picker, its faces over the operations (windows, and a command line through the shell), which app kinds it can run | an app's formats | L5 |
| **the host↔app contract** | the messages a running app and its host exchange: offer, pick, list, read, write, watch, versions, refusals | tree paths, peers, hashes | L5 |
| **app kinds** | how one kind of payload is run and wired to the contract: a web document, an entity-native program, a peer image, a native or WASI binary, a machine | what the person's files are made of | L5 |
| **the app SDK** | helping an app speak the host↔app contract well | the substrate | L5 |
| **apps** | their formats | where anything is | L5 |

**There are two SDKs, and they face opposite ways.** The substrate SDK faces the substrate: a host is built on it, and
a host that does not inventory it rebuilds it. The app SDK faces the contract: an app is built on it and never sees the
substrate. Calling both "the SDK" is how a host comes to believe the substrate's operation surface is not its concern. **The
operations sit on the substrate SDK, and the shell and a host's windows are both faces over them.** A window calls the
operation its verb calls. It never sends a line of text through the shell, and it never composes substrate calls of its
own.

**What the substrate gives an app, the app receives as ordinary file behaviour.** Sync, history, dedup and capability
checks reach it as handles, relative paths, versions and refusals (§5).

## §3 The person's files — the hub, its attachments, and the disk

`PROPOSAL-APP-CONVENTION-FILES` §0 is the authority; this section says how it composes.

**A folder is a prefix, and everything that touches a person's data attaches to it.** A folder is `files/{id}/` with
its record at `.folder`; a file record is its bytes and its name is its path (F-1, F-2). The attachments, each owned
by its own document (F-7):

| attachment | what it is | rests on |
|---|---|---|
| ⛔ **mount** — *withdrawn 2026-12-13 (`APP-CONVENTION-FILES` Am. 19): a folder is never a root; it is linked to one, `PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §15* | the folder bound to a disk directory | `DOMAIN-LOCAL-FILES` §4 (`read`, `write`, `list`, `delete`, `watch`), §5 reverse write, §6 the watcher |
| **share** | the folder held by another peer, kept current in a direction | `EXTENSION-REVISION` `pull` on the prefix (F-11) and a capability grant (§4) |
| **versions** | every change kept, with its bytes | `EXTENSION-REVISION` `config` with `auto_version` (§4.4.17, §6.1). Not `EXTENSION-HISTORY`, which is a separate audit of who changed what |
| **app slot** | the folder granted to an app | `PROPOSAL-APP-CONVENTION-APPLICATION` §6.2, §6.4 |
| **publication** | the folder offered beyond the people granted it | `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a, `APP-CONVENTION-SHARE` |

**The disk bridge and the hub are different things, and the relation is one direction.** The bridge is how the
substrate meets a file system; the hub is what a person's files are, with or without a disk. A browser holds a
person's files and has no disk to bridge. When a disk directory is mounted on a folder, the bridge binds the hub's own
file record at every mapped path and keeps what it observed about the disk in a host-local record of its own (v1.6
§11a, L-1). So a disk folder joins the hub as **a mount on a folder**, and a folder is never defined by a disk. ⚠ *2026-12-13: the bridge binds only under `host/filesystem/{root}/`, and a folder is linked to a root; which record the root binds is open (`PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §15.3, item 0). This paragraph is re-read when that is decided.*

**Deduplication, stated by store.** Inside the content store, the same bytes are one blob, everywhere they are bound
(`EXTENSION-CONTENT` §2). Across producers, chunks dedup only when the producers chunk alike, which is why the chunking
is pinned (v1.6 §6). **A disk and the content store do not dedup with each other:** the file system keeps its own copy
in its own layout. A mount that is not versioned and not shared reads through to the disk and copies nothing into the
store (v1.6 §2.1). A mount whose folder has versions or a share must retain its bytes (v1.6 §2.2), because a version
has to keep every byte it names, and the disk can change under it. **That second copy is the price of versions, and it
is inherent.**

## §4 Keeping a folder the same, and who may see what

**The road (F-11).** On demand: `system/revision:pull` on the folder's prefix, which is `fetch` (§4.4.6), then
`fetch-entities` (§4.4.7), then `merge` (§4.4.4) in one operation (§4.4.8). Standing: the follower subscribes to the
other side's head (`system/revision/{H}/head`, `EXTENSION-SUBSCRIPTION`), the notification lands in its inbox
(`EXTENSION-INBOX`), and a standing continuation (`EXTENSION-CONTINUATION`) runs the pull. **`fetch` alone returns the
version entries and their root trie nodes; the pull's `fetch-entities` rounds deliver the folder's records.**

- **`pull` is one operation the host reaches, not three it assembles.** `EXTENSION-REVISION` §4.2 classes it
  *convenience*: composable by an implementation that holds the content store. Between the fetches it ingests what
  arrived and walks the version's trie for what is missing, and a host over dispatch has neither. A host whose kernel
  does not offer `pull` cannot keep a folder current, and does not write its own walk (FILES F-11).
- **A `pull` converges the records, not the bytes.** Which files exist, at which paths, naming which hashes, is the
  same on both sides after it. A file's bytes are a second leg, fetched by hash from a holder. When that leg runs is the
  device's choice, and a host never reports a pull's success as the folder being on this device (FILES F-14).

**Deletes and conflicts are already specified.** A delete is a version binding the canonical deletion marker; mere
absence is not deletion (`EXTENSION-REVISION` §4.4.4), and every version binds it, made by `commit` or by auto-version
(§6.1). Delete against edit is the `deletion_resolution`, and edit against edit the merge strategy (§2.3). For a
folder, both are passed on the `pull` itself (§4.4.8, 3.17 H-7): a `merge-config` (§4.4.18) is peer-wide and cannot
name one folder. A deleted file is recoverable from
any version kept before the delete (`checkout`, `revert`).

**The merge rule is the folder's, not each device's.** A folder on one person's several devices has several writers
and must converge, so it is a `shared` subject, and a shared subject's rule belongs to the subject (`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`
§6.5, §6.5.2). The folder record carries it, each host passes it on the `pull`, and a merge applies it only
when both sides carry the same rule (FILES F-13).

**A share grants what its policy entries grant, and following versions is a separate grant.** Reading a folder is `system/tree`
`get` over its prefix — a path, or the prefix as a listing (`ENTITY-CORE-PROTOCOL` §6.3) — and `system/content` `get`; watching it is `system/subscription` over the same prefix,
which discloses *when* something changed and nothing a reader could not already read. **Following its versions is
`system/revision` `fetch` and `fetch-entities` on the prefix**, and it discloses every kept version, including files
the person deleted, as deep as the granter's retention goes. Fetched versions cannot be recalled. So:

- **between a person's own devices**, the versions grant is what keeping a folder the same means, and it is the default;
- **between two people**, a share does not carry versions unless the person granting it says so, in a sentence that
  names past versions and deleted files;
- **a reader without the versions grant has a live read-only view**, not a folder kept current (F-11);
- **the choice is expressed at the wire**, on the share record and as capability policy entries, so every peer reads
  it the same way whatever it is written in.

⚠ **Not settled by this map:** whether a reader with tree and content read can reach an old blob by naming its hash.
That is the general rule for every dereference of a caller-named hash, open in
`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`.

**Admission is a decision with a grant.** A device or a person is admitted by `EXTENSION-DISCOVERY` §2: a backend
surfaces a candidate; the person decides *ignore*, *track*, *grant limited* or *grant more*; a decision that grants
names a core capability grant (§2.1; V7 §6.2 `request`, `delegate`, `revoke`, `configure`). Backends differ — a LAN
scan, a rendezvous key over `EXTENSION-SIGNALING`, a one-shot code — and the decision does not. **A host's named
access levels are a way to fill the grant, not a second admission path.** Which of a person's peers are theirs is
`EXTENSION-IDENTITY` (agent certificates, §4.2, §11.3).

## §5 Apps — one contract, many kinds

**An app reaches the person's files through one contract, whatever runs it.** The host mints a handle for what the
person picked; an address is the handle and a relative path; versions identify bytes; refusals are a closed set. The
contract is a set of verbs: offer, pick, list, stat, read, write, make a folder, move, remove, watch, and versions of a
file. Its first complete statement is the one a deployed suite of web-document apps runs against, and it is the
evidence the convention's text is written from.

**The kind of app decides how the contract is wired, never what it says.** `PROPOSAL-APP-CONVENTION-APPLICATION` §5
names the payload kinds; each kind's own document wires the same verbs:

| kind | what runs it | the contract arrives as |
|---|---|---|
| `web-document` | a sandboxed frame | messages over the frame's channel |
| `compute-program` | the generic host's sub-tree | ports (`PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` §2–§3) |
| `entity-peer` | a peer the host boots, with its own keypair | the entity protocol, under real grants |
| `native` (reserved), WASI, a machine | a process, a WASI runtime, a virtual machine | **not yet specified** — a machine is one more kind behind the same contract, and its files arrive through it like any app's |

**So moving files into or out of a virtual machine is moving them into or out of an app.** The machine is on the far
side of the application abstraction, and the person's files reach it through the same handles, grants and refusals as
they reach a web document.

**A grant to an app is the same kind of thing as a grant to a peer.** The direction is that an app slot or a kept pick
is a capability over the granted prefix, held by the host for the app's identity, with revocation meaning one thing
(`PROPOSAL-APP-CONVENTION-APPLICATION` Q17). Three facts already found constrain it: not every authorization is a read
(a standing follow also needs the reverse right to deliver); a surface that shows a record must not imply it read the
enforcement; a grant made after a connection opened reaches it only at the next authentication.

## §6 Content and the swarm

`EXTENSION-CONTENT` is already the substrate a many-holder swarm uses: content-defined chunks (§2, §3.6), `get` over a
list of hashes (§6.2), `ingest` (§6.3), transfer (§7), and substitution from configured sources (`EXTENSION-SUBSTITUTE`).
**The files hub connects to it without a new type**: a file record names a blob, and a blob is chunks any holder can
serve, verified by hash wherever they came from. Scheduling which holder to ask is local policy; the only thing that
crosses between peers is a batch of *which of these do you hold*, and the lookup key is derived from what authorizes
the reading, never from the content hash alone
(`EXPLORATION-THE-CONTENT-ADDRESSED-LANDSCAPE-WHAT-SURVIVED-WHAT-DIED-AND-THE-LOOKUP-NOBODY-BUILT` §3). Seeding is a
decision the person makes, not a side effect of holding.

## §7 The map — each scenario and the parts it rests on

The scenarios are the tier's acceptance test. Each one is done when two independent hosts run it against each other,
**through their shells' verbs** (§0): a step a host offers only in a window is not done.

| # | the person | rests on | not yet specified |
|---|---|---|---|
| **S1** | connects two of their machines, over any transport | `EXTENSION-DISCOVERY` §2 (candidate, decision, grant), §5.5 (rendezvous) · `EXTENSION-SIGNALING` §3–§4 · `EXTENSION-NETWORK` §4, §6.5 (transport profiles) · `EXTENSION-RELAY` §4 · core capabilities V7 §6.2, connection `authenticate` · `EXTENSION-IDENTITY` §4.2, §11.3 | discovery's browser-side backends are still being found by building |
| **S2** | keeps a folder the same on both | FILES F-1, F-11, F-13, F-14 · the authority axis: a folder on several devices is `shared` (DX §6.5.2) · `EXTENSION-REVISION` `config` §4.4.17, `pull` §4.4.8 · standing: `EXTENSION-SUBSCRIPTION` + `EXTENSION-INBOX` + `EXTENSION-CONTINUATION` (REVISION §6.3) · `EXTENSION-CONTENT` §2 | auto-version and follow on one prefix at once (FILES Q7) |
| **S3** | edits on one, continues on the other | S2 · a write through the host↔app contract (§5) | the contract's normative text |
| **S4** | deletes on one; gone on the other, recoverable | `EXTENSION-REVISION` §4.4.4 (marker), §2.3 `deletion_resolution`, §4.4.8 `pull` with the per-call rule (3.17 H-7), `checkout` / `revert` · FILES F-13 | a retention bound (H-1 keeps every byte a kept version names; how long a version is kept is not specified) |
| **S5** | asks an app what a file looked like yesterday | `EXTENSION-REVISION` `log`, `checkout` · for *yesterday*: `EXTENSION-HISTORY` `query`, a separate audit each peer keeps for itself · `EXTENSION-CLOCK` | a *versions* verb in the contract; a version entry carries no time, so *yesterday* comes from HISTORY, which each peer keeps for itself |
| **S6** | edits the same file on both while apart; both survive | FILES F-13 (the folder's rule; `three-way`, `keep-both`, `manual`) · the authority axis (DX §6.5) · `EXTENSION-REVISION` §2.3, §2.2 conflict entity, `resolve` §4.4.5 | whether keep-both is the files default (FILES Q6) |
| **S7** | takes another person's app and runs it on their files | APPLICATION release, catalog, adoption · `EXTENSION-TREE` §3.3a (signed published root) · `EXTENSION-CONTENT` §6.4 · `EXTENSION-REGISTRY` (names) · §5's contract | app grants as capabilities (Q17); a publisher who is a person rather than one device |
| **S8** | moves files into and out of an app of any kind, a machine included | §5's contract, wired per kind · `EXTENSION-COMPUTE` for entity-native programs | the `native`, WASI and machine kinds' documents |
| **S9** | shares a folder with another person, read-only | core capabilities V7 §6.2 · `EXTENSION-ROLE`, `EXTENSION-GROUP` · `APP-CONVENTION-SHARE` · §4's versions grant | composing `EXTENSION-ENCRYPTION` with a share |
| **S10** | fetches a large file a dozen peers hold, quickly | `EXTENSION-CONTENT` §2, §3.6, §6.2, §6.3, §7 · `EXTENSION-SUBSTITUTE` | a batch presence exchange; a ranged chunk read; a many-holder schedule (local policy, §6) |
| **S11** | uses a disk folder as one of their folders | `DOMAIN-LOCAL-FILES` §4–§6, v1.6 §11a (the bridge binds the hub's record) · §3's dedup | where the bridge's own disk record is bound (v1.6 §13) |

## §8 The holes — where design is still owed

Each is a step-7 answer: prototype it against the nearest part, and route what is found into the spec named.

1. **The host↔app contract's normative text**, including *versions of this file* (S3, S5) → `PROPOSAL-APP-CONVENTION-APPLICATION`, the `web-document` kind document first.
2. **A retention bound** for kept versions (S4) → `EXTENSION-REVISION` 3.17.
3. **Auto-version and follow on one prefix** (S2–S6) → FILES Q7, decided by two hosts running it.
4. **Time for a version** (S5) → whether *yesterday* is a HISTORY question or a REVISION one.
5. **Many-holder fetch**: batch presence, ranged chunk reads (S10) → `EXTENSION-CONTENT`.
6. **The `native`, WASI and machine kinds** (S8) → their kind documents.
7. **App grants as capabilities** (S7–S9) → Q17.
8. **Encryption with a share or a sync** (S9) → `EXTENSION-ENCRYPTION`, which defines no operations today.
9. **A publisher who is a person** (S7) → `EXTENSION-IDENTITY` with the application convention.
10. **Admission from a browser** (S1) → `EXTENSION-DISCOVERY`'s backends, found by building.

## §9 What the corpus says twice — to resolve before the guide lands

Each is two documents stating different things about one subject. Neither is ruled here; each is listed so a host
building against one of them knows the other exists.

1. **Is the application tier a layer or a kind?** `SYSTEM-ARCHITECTURE` §2 stacks it; the transferable-unit
   exploration (Q14) leans *a kind*.
2. **A chat message: its own type or a feed entry?** The content-taxonomy exploration §5.2 against
   `PROPOSAL-APP-CONVENTION-CHAT`.
3. **What *stream* means** — a chunked growing set (transferable-unit §8.3) or a lossless byte stream per connection
   (the bridge-host exploration §2).
4. **How file bytes are kept private** — by the namespaces they are bound in (`EXTENSION-CONTENT` §6.4, as the earlier
   explorations read it) or by the folder grant alone (`DOMAIN-LOCAL-FILES` v1.6 §3.2). The later draft is the
   direction.
5. **How far dedup reaches** — "across everyone who holds it" (transferable-unit §7.3) against v1.6's limits (§3 above).
6. **Format only, or runtime rules too?** `GUIDE-APPLICATION-DEVELOPMENT` §2 restricts a convention to format;
   `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` §3–§5 carries runtime MUSTs. The resolution this guide proposes: a
   convention defines format **and names the operations each rule rests on** (§10); runtime wiring belongs to a kind
   document.
7. **How a convention ratifies** — by joint vectors (`ROADMAP-APPLICATIONS`) or by exercise
   (`GUIDE-APPLICATION-DEVELOPMENT` §3).

## §10 How the map is kept true

A map that is not checked goes stale and keeps being believed. Three checks keep this one honest:

- **Every convention carries a *Realization* section**: each MUST that names a mechanism, and the operations that
  discharge it, by spec section. A convention's header says *"defines no operation; rests on §R"*, never *"no required
  SDK surface"*. A check reads that every cited operation is in the extension's manifest.
- **`SDK-EXTENSION-OPERATIONS` §14 is derived from the extensions' manifests**, never written by hand.
- **The type vocabulary of the drafts is measured** against what hosts emit, so a host building a draft is visible.

## §11 What this does not establish

- **No rule.** Every MUST quoted belongs to the document quoted.
- **Not how to build a peer.** Which extensions a deployment installs is the deployer's choice; this map says what a
  feature rests on, so a deployer can see what leaving one out costs.
- **Not the scenarios' completeness.** Eleven scenarios are the ones the tier is judged by today; a new one is added by
  amendment, with its parts.

## §12 Amendment 1 — 2026-11-11

- **§4:** `pull` is one operation a host reaches, not three it assembles; it converges records, and the bytes are a
  second leg whose timing is the device's (FILES F-11, F-14). The merge rule is the folder's (F-13), with the authority
  axis cited.
- **§3, §4, S4, S5, S9:** the attachment is *versions* (`EXTENSION-REVISION`). `EXTENSION-HISTORY` appears only where it
  is used for itself: S5's *yesterday*, as a separate audit.
- **S2:** the alternative road *"or `fetch` + `fetch-entities` + `merge`"* is removed; S2 and S6 cite the authority
  axis. S6's strategies are FILES F-13's.

## §12a Amendment 2 — 2026-11-11

Follows `PROPOSAL-APP-CONVENTION-FILES` DRAFT 5.

- **§4 deletes and conflicts:** a folder's `strategy` and `deletion_resolution` are passed on the `pull`
  (`EXTENSION-REVISION` §4.4.8, the 3.17 draft's H-7), not set by `merge-config`, which is peer-wide. Every version
  binds a delete, by `commit` and by auto-version alike.
- **§4 the merge rule:** *each host sets its `merge-config` from it* becomes *each host passes it on the `pull`*.
- **§7 S4:** the row rests on `pull`'s per-call rule, not on `merge-config`.

## §12b Amendment 3 — 2026-11-20

- **§2 is *the parts*, not *the layers*.** It numbered nine rows 0–8, plus a 1a, beside `SYSTEM-ARCHITECTURE` §2's L0–L5,
  which this draft rests on. That made two numbered stacks, and their numbers collide: this draft's *layer 1* is the
  substrate, `SYSTEM-ARCHITECTURE`'s L1 is the core alone, and core §6.9a.0's *L1* is an authority mode. One host
  counted fourteen layers inside its own crate from this vocabulary. The rows are now named, and a column places each
  in the one stack. *Layer* means that stack and nothing else. The structure inside one implementation is its modules
  and packages.
- **The disk bridge is placed with the bridge extensions** (`SYSTEM-ARCHITECTURE` §2's L5 bearing *out*), not between
  the substrate and its SDK as *1a* placed it.

## §12c Amendment 4 — 2026-12-14

- **The shell is a part (§2), and every operation is a shell verb first (§0).** `GUIDE-SHELL-FRAMING` has placed the
  shell between the substrate SDK and every render context since its 1.0: every extension operation is a verb (Tier
  E), each application registers its own (Tier A), and a window, a palette and a command line render the same verbs
  (its §2, §3.6). This draft's map had no part for it and its ladder no rule, so a host reading the map alone built each
  feature as a window calling the substrate SDK directly, and reached parity with another host by copying its windows
  rather than by answering the same verbs (`GUIDE-SHELL-FRAMING` §3.9).
- **§7: a scenario is done through the shells' verbs.** Two hosts running a scenario against each other through
  windows show that two windows agree. Through verbs, any host, a command line or a program can check it.
- **Nothing in §3–§6 moves.** Each operation those sections name is a verb's realization, unchanged.

## §12d Amendment 5 — 2026-12-14

*Amendment 4 wrote the rule as **"a host's windows call the shell's verbs, never the SDK around them"**, and the packet
that carried it asked a host that **"its window calls the verb"**. Read as written, that sends a window through the
shell, one line of text at a time, or through a port that mirrors each typed operation as a function returning
formatted text and a string error. That is what an implementation has: a 20-method port with one production
implementation, four edits per feature where two would do, and a refusal's `status` and `code` flattened into prose
before any face sees them. `GUIDE-SHELL-FRAMING` §8.1 already said the opposite, normatively: verb-ops are typed and take
no `Shell`, and a panel or palette **drives the verb-op directly**. This draft restated the guide's §1 picture, where
every render context sits over the shell, and missed §8.1, the section that says where the seam is.*

- **§0's rule is restated:** every operation is one typed function below every face. The shell verb is its name and
  its proof that it runs with no window. A window calls the operation directly, and *shell first* is the **order of
  work**, not the call path.
- **§2 gains *the operations* as a part**, between the substrate SDK and the shell. The shell's row says it holds no
  logic an operation lacks, and the host's row says it has faces over the operations.
- **The check that makes it real is a headless one**: each verb a shell lists runs, as a line of text, against a real
  host with no window and no stub. §7's *done through the shells' verbs* is that check, applied to a scenario. A host
  that builds a verb with no such check has a rule with no enforcement point.
- **For the fold, `GUIDE-SHELL-FRAMING`**: after §1's table, add *"Each render context reaches an operation through its
  verb-op (§8.1): a command line through the verb's parser, a window, palette or panel directly, with typed
  arguments. The verb vocabulary is what keeps the faces meaning one thing. It is not a path every face must call
  through."* §2's table row for a window reads *a window adapter over the verb-ops*. This is no change to what the guide
  requires: §8.1 required it. It is a change to the picture a reader of §1 alone takes away, which is the picture that
  misled this draft.
- **Nothing in §3–§7 moves.**
