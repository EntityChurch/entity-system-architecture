# PROPOSAL — `APP-CONVENTION-FEED`: a peer names itself at one path, every reader shows that name, and the name never resolves

**Status:** ⚠ **The self-name half moved, 2026-12-22, to core**: `PROPOSAL-POST-0.8.5-A-A-PEER-PUBLISHES-ITS-ALIAS-FOR-ITSELF-AT-SYSTEM-PEER-SELF-ALIAS-AND-A-READER-LOOKS-THERE-BEFORE-IT-SHOWS-A-KEY` (in `entity-core-protocol`), a peer's alias for itself at `system/peer/self/alias`, with the reader rules; its ranking against a registry's name is `PROPOSAL-EXTENSION-REGISTRY-A-TRUSTED-REGISTRYS-NAME-RANKS-ABOVE-A-PEERS-ALIAS-FOR-ITSELF-AND-EACH-KIND-OF-NAME-IS-TOLD-APART`. What stays here is the author profile (picture, note, pinned entries), to be redrafted on that basis. DRAFT 3 — 2026-12-22: §2.1b names a second road, a publication of the same subtree, for a peer whose name any peer that reaches it may read; either way the disclosure is a record (Am. 2, §7). DRAFT 2 — 2026-12-22: the profile moves to `/{peer}/app/feed/profile/self`, under a subtree a share can grant alone, and the read is a share (§2.1, §2.1b; Am. 1, §7). DRAFT 1 — 2026-12-21, with the picture (§2.1a) added the same day before any build. **For build.** Closes `APP-CONVENTION-FEED` §12 `F-6` (*where a profile lives*),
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
`APP-CONVENTION-EMBED` §5.3 (rendition selection), §6 (the fallback ladder) · `EXTENSION-CONTENT` (bytes by hash) ·
`APP-CONVENTION-SHARE` §2.2 (`prefix-target`, a subtree), §2.5 (`app/share/publication`) · `ENTITY-CORE-PROTOCOL`
§6.2 (`configure` writes one policy entry per key, whole; exact-match-or-`default`-fallback).
**Terms:** feed profile — the `app/feed/collection` a peer binds at `/{peer}/app/feed/profile/self`: what the peer says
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
| has its name read by a peer it is talking to | `system/tree` `get` of `/{peer}/app/feed/profile/self`, under the grant the peer gave the reader | 1 — nothing built |
| grants that read and nothing else in its feed | an `app/share/record` whose `target` is the `prefix-target` `/{peer}/app/feed/profile/` (SHARE §2.2) | 2 — composed (§2.1b) |
| has its name read by any peer that reaches it | an `app/share/publication` of the same `prefix-target` (SHARE §2.5), whose read the `default` entry authorizes | 2 — composed (§2.1b) |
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

**A peer's profile is an `app/feed/collection` bound at `/{peer}/app/feed/profile/self`.** It is the peer's own record,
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

**The profile is the one record at `self`, and `/{peer}/app/feed/profile/` is a subtree.** The subtree is what a peer
discloses when it shows itself. The record sits one level below the subtree's own path because a share grants a
subtree as `{p}/*` (SHARE §2.2), and `{p}/*` does not reach `{p}`. So a record at `/{peer}/app/feed/profile` could be
read only through a share of the whole feed. That share discloses every post just to show one name, and a peer whose
feed is not shared would show no name to anyone. A share of `/{peer}/app/feed/` still reaches the profile, which is
under it.

**Who writes it is the grant layer's question and this convention does not touch it.** The peer writes its own; a
person who manages that peer from another device writes it there under a grant on the path. **Who reads it is the
same question**, and §2.1b names the roads: a peer that wants its name seen by the peers it admits shares the profile
subtree with them, and one that wants it seen by any peer that reaches it publishes the subtree. A peer that wants it
verifiable when someone else relays it covers the path with its published root (R-P3).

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
grants read on the cover entry and its bytes, as well as on the profile path. **A peer MAY bind the cover entry under
`/{peer}/app/feed/profile/`**, and the profile share then reaches the entry too. The bytes are still `EXTENSION-CONTENT`'s
read, granted by that extension's namespace rule (§6.4).

**One peer, one profile.** A person with three devices runs three peers, and each names itself (*home desktop*,
*laptop*). A name for the person across their devices is a different object and is not this one (§4).

### §2.1b The read grant — a share or a publication of the profile subtree

**Who may read the profile is the peer's choice, and this convention does not make it.** What it pins is the form the
choice takes once made: **a record in the peer's own tree whose `target` is the `prefix-target`
`/{peer}/app/feed/profile/`.** There are two:

- **To the peers it admits:** an `app/share/record` whose `audience` is those peers. When the set of admitted peers
  changes, the peer authors the share again. This is the road CHAT §6a.4 takes for the lobby room's read, with a
  different subtree.
- **To any peer that reaches it:** an `app/share/publication` (SHARE §2.5). Its read is authorized as §2.5 says, by
  the `default` entry, and a peer that holds an exact entry of its own gets the same read in that entry, since an
  exact entry suppresses `default` (core §6.2).

**A grant of the profile with no record behind it does not satisfy this section**, however it is composed. Writing
the grant in code, as a constant every entry carries, makes the disclosure the software's decision and not the
person's, and leaves it in the one host that wrote it.

*Why a record and not a grant written beside one:* core §6.2's `configure` writes the policy entry for one grantee whole,
and a `configure` at the same key replaces it. A sharer's entry for a peer is therefore made from every share naming
that peer, and a grant written outside the share set is lost at the next share's write. The share record is also what
a surface reads to tell the person what is shared (SHARE §3.1), so a profile granted any other way is a disclosure the
person is never shown. And a second host that composes the same peer's entries, one managing it from another device,
composes them from the records it can read. A grant held only in the first host's code is dropped at the second
host's next write.

**Which peers count as admitted is the host's choice** (`EXTENSION-DISCOVERY` §2: the decision and the grant). This
convention does not pin it.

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
it was read at `/{X}/app/feed/profile/self` from X itself, or from any holder together with X's signed published root
covering that path (`EXTENSION-TREE` §3.3a). A profile reached any other way **MUST NOT** be shown as X's self-name.
A reader's own cached copy at that path is core §1.4's cached remote data. It may be shown as X's last-known name and
is read again when X is next reached.
*The failure it prevents:* a collection names no author and carries no signature of its own. A third party that relays
*"this is X's profile"* can relay any collection X ever published, or one it made, so a relayed name verifies only by
inclusion under X's root. This is the seam where a host shows peers it has seen through another peer it manages.

### §2.3 What FEED §5 gains, verbatim

After §5's *Why this is one type and not five* paragraph:

> **A peer's profile is a collection at a pinned path.** `/{peer}/app/feed/profile/self` holds an `app/feed/collection`
> that describes the peer: `title` is the name the peer gives itself, `note` a line about it, `cover` its picture, and
> `members`, which may be empty, the entries it shows first. `cover` names an image entry (§2.3, an image embed with
> renditions) and, in a profile only, need not be one of `members`. A picture the reader cannot obtain or draw is no
> picture, by `APP-CONVENTION-EMBED` §6. A reference to it is live (§2.2). Its `title` names
> nobody to a resolver: a reader never resolves a peer by it and never binds it as a name except by the person's own
> act (R-P1); a view can tell it from the reader's own name for the peer (R-P2); and a profile is the peer's only as
> read from that peer or under its signed published root (R-P3). The record sits under the subtree
> `/{peer}/app/feed/profile/` so that a peer can share its profile without its feed. Who reads it is the peer's
> choice, and the choice is a record whose `target` is the `prefix-target` of that subtree: an `app/share/record` to
> the peers it admits, or an `app/share/publication` to any peer that reaches it (`APP-CONVENTION-SHARE` §2.2, §2.5).

§4.2's *Two pinned paths* becomes *Three pinned paths*, adding the profile. §12 `F-6` is struck as closed, citing this
paragraph.

---

## §3 Rows

What a check set for this amendment must drive. The fixtures, bytes and runs are the implementations'.

| row | drives | a reader passes when |
|---|---|---|
| **FEED-P1** | §2.1, FEED §2.2.2 | it labels peer X with the `title` it reads at `/{X}/app/feed/profile/self`, and after X rebinds that path with a new `title`, the next read shows the new one |
| **FEED-P6** | §2.1, §2.1b | X shares or publishes `/{X}/app/feed/profile/` and does not share `/{X}/app/feed/`, and X's tree holds the `app/share/record` or `app/share/publication` naming that subtree: the reader's `get` of `/{X}/app/feed/profile/self` answers the profile, and its `get` of `/{X}/app/feed/index` is refused `403`. Run twice, once with the reader holding an exact entry of X's and once without. **Mutations:** the profile at `/{X}/app/feed/profile`, which the same share does not reach; the read granted with no record in X's tree |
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
| §2.1b | the peers it admits read it, and nothing else in its feed | `APP-CONVENTION-SHARE` §2.2's `prefix-target`; core §6.2 `configure` |
| §2.1b | any peer that reaches it reads it | `APP-CONVENTION-SHARE` §2.5's publication; core §6.2's `default` entry, and each exact entry |
| R-P1 | names enter only by the person's act | REGISTRY §6.5 `local-name:bind`, called by the person, never on arrival |
| R-P3 | a relayed profile verifies | inclusion under the subject's signed root, `EXTENSION-TREE` §3.3a |

**No new operation and no new type.** A reader reads one more record from each peer it already reads.

## §6 The fold

**FEED v0.4**, when two hosts each write a profile and each read the other's, with `FEED-P1` to `FEED-P6` run between
them. §2.3's text is the fold. Until then, hosts build from this draft.

## §7 Amendments

**Am. 1 — DRAFT 2, 2026-12-22. The profile moves under a subtree, and the read is a share.** Found by building
DRAFT 1: the write, the read and the view were built, and the grant could not be. DRAFT 1's *"grants them read on this path"* named no road a sharer
has: SHARE's targets are a blob or a subtree, and a subtree grant is `{p}/*`. Two answers were offered. One was a third
SHARE target for one exact path; the other was this one. **This one is taken because it is composed from what exists.**
The ladder (§1) has no hole here, and a new SHARE target would be design without one. It also makes the subtree the
unit a peer discloses when it shows itself, so a picture entry bound there travels with the same share.
**What moves:** §2.1's path (`profile` → `profile/self`) and its subtree paragraph; §2.1b, new; §2.1a's MAY; R-P3's
path; §2.3's verbatim text; `FEED-P1`'s path and `FEED-P6`, new; the fold condition counts `FEED-P6`. Nothing else moves.
The general rule this rests on, one composer per grantee's policy entry, is not stated in SHARE yet; it is filed
separately and this draft does not wait for it.


**Am. 2 — DRAFT 3, 2026-12-22. Who reads the profile is the peer's choice, and the choice is a record.** Found by
building DRAFT 2: a host chose to let every peer that reaches it read its name, and wrote that as a constant read
grant in every policy entry its share reconcile composes, with no record behind it. The choice is the host's to make,
and DRAFT 2 already left it to the peer. What it got wrong was the form. The grant was invisible to every surface
that reads the share set, and another host composing the same peer's entries drops it. It also kept the profile at
`profile`, which only a grant written outside SHARE can reach. **`profile/self` is reachable by every road, `profile`
by one, so the path stands.** The road for *any peer that reaches it* was already landed, as SHARE §2.5's
publication, and DRAFT 2's §2.1b did not name it. **What moves:** §2.1b names both records and says a grant with
no record does not satisfy it; §1 gains the publication's row; §2.1's *who reads it* paragraph; §2.3's verbatim
text; §5 gains a row; `FEED-P6` covers either record, runs with and without an exact entry, and gains the no-record
mutation. The path, the reader rules and the fold condition do not move.
