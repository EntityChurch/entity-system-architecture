# PROPOSAL — `APP-CONVENTION-FEED`: a peer names itself at one path, every reader shows that name, and the name never resolves

**Status:** DRAFT 1 — 2026-12-21, with the picture (§2.1a) added the same day before any build. **For build.** Closes `APP-CONVENTION-FEED` §12 `F-6` (*where a profile lives*),
whose stated trigger, *someone needs a display name*, has fired.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** applications, an amendment to an L5 convention. **One pinned path, one scoped reading of `cover`, three reader
rules, no new type and no operation.**
**Proposes:** an amendment to `APP-CONVENTION-FEED` (*FEED*): §4.2 gains a third pinned path, §5 gains the profile
paragraph (the picture included), §11.1 gains three rows, §12 `F-6` closes (§2 of this draft).
**Rests on:** FEED §2.2 (the live reference), §2.2.2 (resolving one), §5 (`app/feed/collection`, whose `title` is
*"human-facing; NOT an identifier"*) · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b (a further well-known path a
convention pins goes inside its own declared namespace) · `EXTENSION-TREE` §3.3a (the signed published root) ·
`EXTENSION-REGISTRY` §6 (the local-name backend: the reader's own name for a peer) · `ENTITY-CORE-PROTOCOL` §1.4
(paths; a reader's copy of another peer's data is cached remote data) and §3.13 (`system/peer/alias`) ·
`APP-CONVENTION-EMBED` §5.3 (rendition selection), §6 (the fallback ladder) · `EXTENSION-CONTENT` (bytes by hash).
**Terms:** feed profile — the `app/feed/collection` a peer binds at `/{peer}/app/feed/profile`: what the peer says
about itself (§2.1). *Profile* in this draft always means this, never a transport profile (`EXTENSION-NETWORK` §6.5)
**Terms:** self-name — a feed profile's `title`: the name a peer gives itself (§2.1)
**Terms:** profile picture — the image entry a feed profile's `cover` names (§2.1a)
*A petname is FEED §2.4's word for the reader's own name for a peer, and REGISTRY §6.1's local-name is its landed
record: landed words in their landed senses, so they are not declared here.*
**Configuration space:**
- **Added:** a peer chooses its own self-name and picture, and may change either. A reader chooses how it shows a self-name beside its
  own petname, within R-P2.
- **Unchanged:** a reader's petnames, wherever it keeps them; who may read a peer's tree (its grants, its published
  root).

---

## §0 The question

**A person starts a peer, says what it is called, and every peer that meets it should show that name.** Today nothing
carries it. The corpus has the reader's half of naming, in three places: core §3.13's `system/peer/alias` (*an
`/etc/hosts` analog*), REGISTRY §6's local-name, and FEED §2.4's `label`. Each is *my name for you*. **None is *my name
for me*.** So every reader names every peer by hand. Two hosts on one person's two devices show the same peer under two
names, and a peer nobody has named shows as a truncated key.

The reader's half is right and stays first: a petname cannot be spoofed, because it is never published. What is
missing is the subject's half: **one record, written once by the peer it describes, read by everyone.**

**FEED already has the answer's shape.** `F-6` reads: *"Probably not a fifth type: a profile is distinguished not by
its content shape but by being live-addressed — never pinned … the likely answer is a well-known path plus a live
reference."* §5's collection carries what a profile holds: `title` (human-facing, not an identifier), `note`,
`cover`, and ordered `members`, and §5 already names a *pinned set* as one of its uses. `GUIDE-PEER-CONCERNS-AND-
NAMESPACES` §4.1b places the path: a further well-known path FEED pins goes inside `app/feed/`, not into a namespace of
its own. **What remains is to pin the path and state what a reader may and may not do with the name.**

## §1 The ladder

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, walked for each thing a named peer needs:

| a named peer… | rests on | rung |
|---|---|---|
| writes its name | `system/tree` `put` of an `app/feed/collection` (FEED §5) at its own path | 1 — nothing built |
| has its name read by a peer it is talking to | `system/tree` `get` of `/{peer}/app/feed/profile`, under the grant the peer gave the reader | 1 — nothing built |
| shows a picture | an `app/feed/entry` whose body is an image embed with a pointer payload and renditions (FEED §2.3, EMBED §3.1), named by `cover` | 2 — composed |
| has its picture drawn at the reader's size | EMBED §5.3's rendition selection; bytes obtained by `EXTENSION-CONTENT` `get` under a grant the reader can read by | 2 — composed |
| has its name read by a stranger | its signed published root (`EXTENSION-TREE` §3.3a) covering the path | 1 — nothing built |
| changes its name and is seen to | a live reference resolved again (FEED §2.2.2) | 2 — composed |
| is named by its owner from another device | a write grant on that one path, from the peer to the device (core capabilities) | 2 — composed |
| is also named by the reader, privately | REGISTRY §6 `local-name:bind`, or FEED §2.4's `label` | 1 — nothing built |
| is shown with both names | the reader's own surface | 6 — the host's choice, bounded by R-P2 |
| **is found at the same place by every reader** | **nothing: no path is pinned** | **7 — a hole (§2.1)** |
| **cannot use its name to capture another peer's** | **nothing: no rule says a self-name never resolves** | **7 — a hole (§2.2)** |

Design happens at the two holes and nowhere else.

---

## §2 The FEED amendment

### §2.1 The profile — a collection at one pinned path `[MUST]`

**A peer's profile is an `app/feed/collection` bound at `/{peer}/app/feed/profile`.** It is the peer's own record,
in its own namespace, and a reference to it is a **live** reference to that path (FEED §2.2), never a pin: a profile
is the one object here that is meant to change under a stable address.

| field (§5) | in a profile |
|---|---|
| `title` | **the peer's self-name** |
| `note` | a line about the peer |
| `cover` | **its profile picture** (§2.1a) |
| `members` | entries the peer chooses to show first, in its order. **May be empty**: a peer that only names itself publishes `members: []` |

**This is a third pinned path under `app/feed/`**, beside the index head and its pages (§4.2), for §4.2's own reason:
*a reader holding no reference has to start somewhere*, and a reader that has just been handed a peer id holds none.
**It is a tree path, not a type**: the record's type stays `app/feed/collection`, and the type-tag and tree-path
namespaces remain two namespaces with one spelling (§4.2's warning).

**Who writes it is the grant layer's question and this convention does not touch it.** The peer writes its own; a
person who manages that peer from another device writes it there under a grant on the path. **Who reads it is the
same question**: a peer that wants its name seen by the peers it admits grants them read on this path, and a peer that
wants strangers to see it covers the path with its published root.

### §2.1a The profile picture — `cover`, and it need not be a member `[MUST]`

**A profile's `cover` is a pinned reference to an `app/feed/entry` whose `body` is an image embed**: a pointer
payload (a content hash) with the renditions EMBED already specifies, so a reader draws a small avatar and a large
header from one entry. Like every entry it carries its author's detached signature (FEED §1.1), so a picture that
travels alone is still attributable.

**In a profile, `cover` MAY name an entry that is not in `members`.** §5's *"one member, for presentation"* fits an
album, whose cover is one of its photos. Applied to a profile, it would make every picture also a pinned post. This
reading is scoped to the profile, and §5's sense is unchanged for every other collection.

**Changing the picture is a new entry and a rebound profile.** The profile is live and `cover` is a pin, so a reader
following the profile sees the new picture, and the old one stays fetchable by its hash.

**A reader picks the rendition and may decline the bytes.** It selects by EMBED §5.3 (`max_image_dim`, its
`media_types`). The peer named the hash in its own profile, so the reader obtains the bytes only by a road it can
read: from the peer under the peer's grant on the cover entry, or from another holder under that holder's own grant
to this reader. Knowing the hash admits nothing; it only lets the reader check the bytes it is served. A picture it cannot obtain, cannot draw, or declines for its size is **no picture**: the reader shows the name
alone, by EMBED §6's ladder. It does not show an error in the picture's place. A peer that wants its picture seen
grants read on the cover entry and its bytes, as well as on the profile path.

**One peer, one profile.** A person with three devices runs three peers, and each names itself (*home desktop*,
*laptop*). A name for the person across their devices is a different object and is not this one (§4).

### §2.2 Three reader rules `[MUST]`

**R-P1 — a self-name never resolves, and is never bound as a name except by the person.** A reader **MUST NOT**
resolve a peer by its self-name, and **MUST NOT** bind a self-name as a name for the peer — a REGISTRY local-name, a
core `system/peer/alias`, a FEED `label` — except as an act the person takes. Offering it as the default in a field
the person confirms is that act; binding it on arrival is not.
*The failure it prevents:* a peer chooses its own title, so it can choose the name the reader already uses for a
different peer. Bound on arrival, the stranger captures that name: REGISTRY §6.4's `allow_supersede` defaults to
`true`, so the binding moves to the stranger, and the next *connect to home desktop* dials it. §5 already says `title`
is *not an identifier*. This rule says what that costs a reader who ignores it.

**R-P2 — a view can tell whose name it is showing.** A view that labels a peer **MUST** be able to tell whether the
label is the reader's own name for the peer or the peer's name for itself. A profile picture is always the peer's
own, and identifies nobody: a stranger can use another peer's picture as easily as its name, so a picture never
stands in for a petname or vouches for one. How it shows the difference, and which it
shows first, is the host's. A reader's own name first is the natural order, because it is the one nobody else can set.
*The failure it prevents:* a self-name looks like a petname, so a stranger that names itself after someone the
reader knows is read as that person. This is FEED §2.2.2's rule, *the reader's ability to tell*, applied to names.

**R-P3 — whose profile it is depends on where it was read.** A reader **MUST** take a profile as peer X's only when
it was read at `/{X}/app/feed/profile` from X itself, or from any holder together with X's signed published root
covering that path (`EXTENSION-TREE` §3.3a). A profile reached any other way **MUST NOT** be shown as X's self-name.
A reader's own cached copy at that path is core §1.4's cached remote data. It may be shown as X's last-known name and
is read again when X is next reached.
*The failure it prevents:* a collection names no author and carries no signature of its own. A third party that relays
*"this is X's profile"* can relay any collection X ever published, or one it made, so a relayed name verifies only by
inclusion under X's root. This is the seam where a host shows peers it has seen through another peer it manages.

### §2.3 What FEED §5 gains, verbatim

After §5's *Why this is one type and not five* paragraph:

> **A peer's profile is a collection at a pinned path.** `/{peer}/app/feed/profile` holds an `app/feed/collection`
> that describes the peer: `title` is the name the peer gives itself, `note` a line about it, `cover` its picture, and
> `members`, which may be empty, the entries it shows first. `cover` names an image entry (§2.3, an image embed with
> renditions) and, in a profile only, need not be one of `members`. A picture the reader cannot obtain or draw is no
> picture, by `APP-CONVENTION-EMBED` §6. A reference to it is live (§2.2). Its `title` names
> nobody to a resolver: a reader never resolves a peer by it and never binds it as a name except by the person's own
> act (R-P1); a view can tell it from the reader's own name for the peer (R-P2); and a profile is the peer's only as
> read from that peer or under its signed published root (R-P3).

§4.2's *Two pinned paths* becomes *Three pinned paths*, adding the profile. §12 `F-6` is struck as closed, citing this
paragraph.

---

## §3 Rows

What a check set for this amendment must drive. The fixtures, bytes and runs are the implementations'.

| row | drives | a reader passes when |
|---|---|---|
| **FEED-P1** | §2.1, FEED §2.2.2 | it labels peer X with the `title` it reads at `/{X}/app/feed/profile`, and after X rebinds that path with a new `title`, the next read shows the new one |
| **FEED-P2** | R-P1 | with a local-name *home* bound to Y, a peer X whose profile `title` is *home* is read: the binding still names Y and `resolve("home")` still answers Y. **Mutation:** bind on arrival |
| **FEED-P3** | R-P2 | holding both a petname for X and X's profile, the view reports which label is which |
| **FEED-P5** | §2.1a | a profile whose `cover` names an image entry outside `members` draws that picture at the rendition EMBED §5.3 selects; after the peer rebinds the profile with a new `cover`, the next read draws the new one; with the bytes unobtainable, the name shows with no picture and no error |
| **FEED-P4** | R-P3 | a collection handed over by a third party as X's profile, with no root of X's covering it, is not shown as X's self-name. The same bytes under X's signed root are shown |

**FEED §11.1 gains:** `FEED-R19` *Resolve a peer by its profile `title`, or bind it as a name except by the person's
act* (MUST NOT, §5) · `FEED-R20` *Make available to the view whether a label is the reader's name for a peer or the
peer's own* (MUST, §5) · `FEED-R21` *Show a profile as a peer's own when it was not read from that peer or under its
signed published root* (MUST NOT, §5).

## §4 Not decided here

- **A name for a person across their devices.** Each device is a peer and names itself. A name for the person is
  `EXTENSION-IDENTITY`'s, with `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §8 hole 9 (*a publisher who is a person*).
- **Discovery's `display_name` hint** (`EXTENSION-DISCOVERY` §3.2). A peer that announces one has its self-name to
  hand. The hint stays a hint, unauthenticated until the peer is identified and its profile read, and this draft does
  not amend DISCOVERY.
- **Where a reader keeps its petnames.** REGISTRY §6 and FEED §2.4 are both landed homes. R-P1 constrains only what
  enters them.

## §5 Realization

| § | rule | rests on |
|---|---|---|
| §2.1 | the profile is a record in the peer's tree | `system/tree` `put` / `get`; FEED §5's type |
| §2.1 | the profile changes and readers follow | FEED §2.2.2's live resolution |
| §2.1a | the picture is drawn at the reader's size | EMBED §5.3; `EXTENSION-CONTENT` `get` of the pointer payload's hash, under a grant the reader can read by |
| §2.1 | a stranger reads it | `EXTENSION-TREE` §3.3a, the signed published root |
| R-P1 | names enter only by the person's act | REGISTRY §6.5 `local-name:bind`, called by the person, never on arrival |
| R-P3 | a relayed profile verifies | inclusion under the subject's signed root, `EXTENSION-TREE` §3.3a |

**No new operation and no new type.** A reader reads one more record from each peer it already reads.

## §6 The fold

**FEED v0.4**, when two hosts each write a profile and each read the other's, with `FEED-P1` to `FEED-P4` run between
them. §2.3's text is the fold. Until then, hosts build from this draft.
