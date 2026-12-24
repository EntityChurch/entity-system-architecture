# PROPOSAL — `EXTENSION-DISCOVERY`: a peer names itself, the name is self-description, and it never resolves

**Status:** SUPERSEDED 2026-12-22 by `PROPOSAL-EXTENSION-REGISTRY-A-PEER-PUBLISHES-ITS-ALIAS-FOR-ITSELF-AT-ONE-PATH-AND-A-READER-LOOKS-THERE-BEFORE-IT-SHOWS-A-KEY`. A peer's name for itself is its own alias, so its home is REGISTRY's local-name backend, not DISCOVERY. Nothing was built on this draft. DRAFT 1 — 2026-12-22. Takes the self-name out of the FEED profile draft and places it at the
extension tier, where every surface that shows a peer can rest on it.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extensions, an amendment to `EXTENSION-DISCOVERY`. **One record type, one path, three reader rules, no new
operation.**
**Proposes:** an amendment to `EXTENSION-DISCOVERY` (*DISCOVERY*): a new §2.3 (the self-name), the `system/discovery/`
namespace gains `self-name`, §3.2's `display_name` TXT key is tied to it, §8 gains its rows.
**Rests on:** `ENTITY-CORE-PROTOCOL` §3.5 (`system/peer` is the key alone, so a name cannot be part of it), §3.13
(`system/peer/alias`: the reader's own name for a peer; operational self-description under the peer's own tree),
§3.6 (a grant's `resources` scope names one path), §6.2 (`configure`) · `EXTENSION-DISCOVERY` §2 (the human decision a
label serves), §3.2 (`display_name`, a label hint) · `EXTENSION-REGISTRY` §6 (the local-name backend; §6.4
`allow_supersede`) · `EXTENSION-NETWORK` §6.5.1a (a peer publishes facts about itself in its own tree, read under an
ordinary grant) · `EXTENSION-TREE` §3.3a (the signed published root).
**Terms:** self-name — the name a peer gives itself, the `name` of the `system/discovery/self-name` record in its own
tree (§2.3)
*A petname is the reader's own name for a peer: core §3.13's alias and REGISTRY §6's local-name are its landed
homes, in their landed senses.*
**Configuration space:**
- **Added:** a peer chooses its own self-name, and may change or remove it. A reader chooses how it shows a self-name
  beside its own petname, within R-S2.
- **Unchanged:** a reader's petnames; who may read a peer's tree (its grants, its published root).

---

## §0 The question

**A person starts a peer, says what it is called, and every peer that meets it should show that name.** The corpus
has the reader's half of naming: core §3.13's `system/peer/alias` (*an `/etc/hosts` analog*) and REGISTRY §6's
local-name. Each is *my name for you*. **None is *my name for me*.** DISCOVERY §3.2 carries a `display_name` TXT key,
*"a user-facing label hint"*, but only on the mDNS wire, unauthenticated, and with nothing behind it once the peer is
admitted.

**Why here and not elsewhere:**

- **Not core.** `system/peer` is `{public_key, key_type}` and its hash is the peer's identity (§3.5). A name there
  would change who the peer is every time it was renamed.
- **Not an application convention.** Every surface that shows a peer needs the name: a connections list, a chat
  roster, a file-sync partner, a terminal's host list, DISCOVERY's own admission prompt. An application convention
  cannot be depended on by an extension, so a name pinned in one would be out of reach of the extension that
  already carries a label hint. A host that implements no application convention still names itself.
- **DISCOVERY, of the extensions.** Its job is to surface peers and mediate the person's decision about them (§1),
  and that decision is made over a label. It already owns the hint. REGISTRY is lookup, name to peer, and a self-name
  must never be a lookup key (R-S1), so REGISTRY is the wrong owner. IDENTITY establishes who a peer is, and a
  self-name is not evidence of that.

## §1 The ladder

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, walked for what a named peer needs:

| a named peer… | rests on | rung |
|---|---|---|
| writes its name | `system/tree` `put` at its own path | 1 — nothing built |
| has its name read by a peer it chose | `system/tree` `get` of that path, under a grant on that one path (core §3.6) | 1 — nothing built |
| has its name read by a stranger, or verified when relayed | its signed published root covering the path (`EXTENSION-TREE` §3.3a) | 1 — nothing built |
| changes its name and is seen to | the reader reads the path again | 1 — nothing built |
| is named by its owner from another device | a write grant on that one path (core capabilities) | 2 — composed |
| is also named by the reader, privately | core §3.13 alias, REGISTRY §6 `local-name:bind` | 1 — nothing built |
| **is found at the same path by every reader, in the same shape** | **nothing: no path or type is pinned** | **7 — a hole (§2.3)** |
| **cannot use its name to capture another peer's** | **nothing: no rule says a self-name never resolves** | **7 — a hole (§2.4)** |

Design happens at the two holes and nowhere else.

---

## §2 The DISCOVERY amendment

### §2.3 The self-name — one record at one path `[MUST]`

**A peer's self-name is a `system/discovery/self-name` record bound at `/{peer}/system/discovery/self-name`.**

```cddl
self-name = {
  type: "system/discovery/self-name",
  data: {
    name: tstr        ; the name the peer gives itself; human-facing, NOT an identifier
  }
}
```

**`name` is what is left after control characters are removed and the ends trimmed, and it is not empty.** A peer
that names itself nothing has no record at the path. A peer changes its name by binding a new record there, and
removes it by removing the binding.

**Who reads it is the peer's grant, and this extension does not pin it.** A peer lets another peer read its name by
granting it `system/tree` `get` on that one path, and that grant reaches nothing else. Which peers it grants it to is
the peer's choice: the peers it admits, every peer that connects, or none. A peer that wants its name readable by
peers it has never met, or verifiable when someone else relays it, covers the path with its published root.

**`display_name` (§3.2) is a preview of it.** A peer that announces `display_name` SHOULD announce its self-name. The
hint stays unauthenticated: it is shown only as a candidate's label before admission, and once the peer is admitted
and its record read, the record replaces it.

### §2.4 Three reader rules `[MUST]`

**R-S1 — a self-name never resolves, and is never bound as a name except by the person.** A reader **MUST NOT**
resolve a peer by its self-name or by a `display_name` hint, and **MUST NOT** bind either as a name for the peer — a
REGISTRY local-name, a core `system/peer/alias` — except as an act the person takes. Offering it as the default in a
field the person confirms is that act; binding it on arrival is not.
*The failure it prevents:* a peer chooses its own name, so it can choose the name the reader already uses for a
different peer. Bound on arrival, the stranger captures that name: REGISTRY §6.4's `allow_supersede` defaults to
`true`, so the binding moves to the stranger, and the next *connect to home desktop* dials it.

**R-S2 — a view can tell whose name it is showing.** A view that labels a peer **MUST** be able to tell whether the
label is the reader's own name for the peer or the peer's name for itself. How it shows the difference, and which it
shows first, is the host's. A reader's own name first is the natural order, because it is the one nobody else can set.
*The failure it prevents:* a self-name looks like a petname, so a stranger that names itself after someone the
reader knows is read as that person.

**R-S3 — whose name it is depends on where it was read.** A reader **MUST** take a self-name as peer X's only when it
was read at `/{X}/system/discovery/self-name` from X itself, or from any holder together with X's signed published root
covering that path (`EXTENSION-TREE` §3.3a). A self-name reached any other way **MUST NOT** be shown as X's. A
reader's own cached copy at that path is core §1.4's cached remote data: it may be shown as X's last-known name and
is read again when X is next reached.
*The failure it prevents:* the record carries no signature of its own. A third party that relays *"this is X's
name"* can relay anything, so a relayed name verifies only by inclusion under X's root.

### §2.5 What DISCOVERY gains, verbatim

The header's **Owned namespaces** line becomes `candidate` · `decision` · `identity-claim` · `self-name`. A new §2.3
carries §2.3 and §2.4 of this draft as written. §3.2's `display_name` line becomes: *"`display_name=<UTF-8>` — the
announcing peer's self-name (§2.3), as a hint: unauthenticated, shown only before admission."* §8.1 gains R-S1 to
R-S3; §8.4 gains *resolving a peer by its self-name or `display_name`*.

---

## §3 Rows

What a check set for this amendment must drive. The fixtures, bytes and runs are the implementations'.

| row | drives | a reader passes when |
|---|---|---|
| **DISC-N1** | §2.3 | it labels peer X with the `name` it reads at `/{X}/system/discovery/self-name`, and after X binds a new record there, the next read shows the new one; after X removes it, no self-name is shown |
| **DISC-N2** | §2.3 | X grants the reader `get` on its self-name path alone: the read answers the record, and a `get` of any other path in X's tree that X has not granted is refused `403` |
| **DISC-N3** | R-S1 | with a local-name *home* bound to Y, a peer X whose self-name is *home* is read: the binding still names Y and `resolve("home")` still answers Y. **Mutation:** bind on arrival |
| **DISC-N4** | R-S2 | holding both a petname for X and X's self-name, the view reports which label is which |
| **DISC-N5** | R-S3 | a record handed over by a third party as X's self-name, with no root of X's covering it, is not shown as X's. The same bytes under X's signed root are shown |
| **DISC-N6** | §2.3, R-S1 | a candidate announcing `display_name` is shown by it before admission and by the record after; neither is ever offered to `resolve` |

## §4 Not decided here

- **A name for a person across their devices.** Each device is a peer and names itself. A name for the person is
  `EXTENSION-IDENTITY`'s.
- **A picture, a line about the peer, pinned posts.** That is an author's profile and stays with the FEED profile draft,
  which shows the self-name and no longer defines it.
- **Where a reader keeps its petnames.** Core §3.13 and REGISTRY §6 are both landed homes. R-S1 constrains only what
  enters them.

## §5 Realization

| § | rule | rests on |
|---|---|---|
| §2.3 | the self-name is a record in the peer's tree | `system/tree` `put` / `get` / `remove` |
| §2.3 | the peers it chooses read it, and nothing else | a `system/tree` `get` grant on one path (core §3.6), written by `configure` (§6.2) |
| §2.3 | a stranger reads it, or a relayed copy verifies | `EXTENSION-TREE` §3.3a, the signed published root |
| §2.3 | the mDNS hint previews it | DISCOVERY §3.2's TXT key |
| R-S1 | names enter only by the person's act | core §3.13 alias, REGISTRY §6.5 `local-name:bind`, called by the person, never on arrival |
| R-S3 | a relayed name verifies | inclusion under the subject's signed root, `EXTENSION-TREE` §3.3a |

**No new operation.** One new record type, under a namespace DISCOVERY already owns.

## §6 The fold

**DISCOVERY 1.3**, when two hosts each write a self-name and each read the other's, with `DISC-N1` to `DISC-N6` run
between them. §2.5's text is the fold. Until then, hosts build from this draft.

## §7 Amendments

None yet.
