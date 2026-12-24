# PROPOSAL — `EXTENSION-REGISTRY`: a peer publishes its alias for itself at one path, and a reader looks there before it shows a key

**Status:** SUPERSEDED 2026-12-22. The self alias is core's: `PROPOSAL-POST-0.8.5-A-A-PEER-PUBLISHES-ITS-ALIAS-FOR-ITSELF-AT-SYSTEM-PEER-SELF-ALIAS-AND-A-READER-LOOKS-THERE-BEFORE-IT-SHOWS-A-KEY` (in `entity-core-protocol`), the core `system/peer/alias` at `system/peer/self/alias`. What REGISTRY adds above it, the ranking, is `PROPOSAL-EXTENSION-REGISTRY-A-TRUSTED-REGISTRYS-NAME-RANKS-ABOVE-A-PEERS-ALIAS-FOR-ITSELF-AND-EACH-KIND-OF-NAME-IS-TOLD-APART`. DRAFT 1 — 2026-12-22. Implementations build from this draft ahead of the fold. It
supersedes `PROPOSAL-EXTENSION-DISCOVERY-A-PEER-NAMES-ITSELF-THE-NAME-IS-SELF-DESCRIPTION-AND-NEVER-RESOLVES` and the
self-name half of `PROPOSAL-APP-CONVENTION-FEED-A-PEER-NAMES-ITSELF-AT-ONE-PATH-EVERY-READER-SHOWS-IT-AND-THE-NAME-NEVER-RESOLVES`.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extensions, an amendment to `EXTENSION-REGISTRY`. **One path, one display order, three reader rules. No new
type, no new operation, no core change.**
**Proposes:** an amendment to `EXTENSION-REGISTRY` (*REGISTRY*): the `system/registry/` namespace gains `self`; §6 gains
§6.8, the self alias; §8 gains its rows.
**Rests on:** REGISTRY §6 (the local-name backend: a user's own alias for a peer, and its binding, §6.3), §6.5
(`local-name:bind`), §6a (peer-issued bindings: a registry's signed name for a peer) · `GUIDE-RESOLUTION` §6.0 (the
petname system: key, nickname, petname) · `ENTITY-CORE-PROTOCOL` §3.5 (`system/peer` is the key alone), §3.6 (a grant's
`resources` scope names one path) · `EXTENSION-TREE` §3.3a (the signed published root).
**Terms:** self alias — the local-name binding a peer publishes about itself at `/{peer}/system/registry/self` (§6.8)
**Configuration space:**
- **Added:** a peer chooses its own self alias, and may change or remove it. A reader chooses how it marks each kind
  of name, within R-S2.
- **Unchanged:** a reader's local-names; which registries a reader trusts (its resolver-config); who may read a peer's
  tree (its grants, its published root).

---

## §0 The question, and why it is REGISTRY's

**A peer has several names, on purpose.** `GUIDE-RESOLUTION` §6.0 adopts the petname system: a name cannot be global,
secure and memorable at once, so each kind does two of the three.

| name | kind | set by | home |
|---|---|---|---|
| the peer-id | key | nobody; it is the identity | core §1.5 |
| the reader's own name for the peer | petname | the reader | REGISTRY §6 local-name; core §3.13 alias |
| a registry's name for the peer | nickname | each registry, trusted or not by the reader | REGISTRY §6a |
| **the peer's name for itself** | nickname | the peer | **nowhere** |

**The missing one is the peer's own alias for itself.** A peer can already bind a local-name to its own peer-id. What it
cannot do is let another peer find it: the local-name table is keyed by name (`system/registry/binding/local-name/{name}`),
a reader holding only the peer-id does not know the name, and listing the table to find it would disclose every name
the peer holds for everyone else. **So the self alias needs one fixed path, and that is the whole of the design.**

## §1 The amendment

### §6.8 The self alias `[MUST]`

**A peer's alias for itself is a §6.3 local-name binding whose `target_peer_id` is the peer, bound at
`/{peer}/system/registry/self`.** The entity is bound at that path directly, so one `system/tree` `get` reads it. A peer
that has no alias for itself has nothing at the path. It changes the alias by binding a new one there and removes it
by removing the binding. `name` obeys §6.3's name-path safety rules. `ttl` is `null` and the binding carries no
signature, as for every local-name (§6.3).

**Who reads it is the peer's grant, and this extension does not pin it.** A peer lets another peer read its self alias
by granting it `system/tree` `get` on that one path, which reaches nothing else. To whom is the peer's choice: the
peers it admits, every peer that connects, or none. A peer that wants it readable by peers it has never met, or
verifiable when someone else relays it, covers the path with its published root.

**A reader looks there before it shows a key.** A reader that labels peer X, and holds no local-name of its own for X,
**SHOULD** read `/{X}/system/registry/self` and show the name it finds there.

**The display order, `[SHOULD]`:**

1. the reader's own local-name for X;
2. a name for X from a registry the reader trusts (§6a), shown with the registry that issued it;
3. X's self alias, shown as X's own claim;
4. X's peer-id, short form.

The peer-id stays available behind every label.

**Adopting it is one bind.** A reader MAY offer the self alias as the default `name` of a `local-name:bind` (§6.5) the
person confirms. Once bound, it is the reader's own local-name and ranks first.

### §6.8.1 Three reader rules `[MUST]`

**R-S1 — a self alias never resolves, and is never bound except by the person.** A reader **MUST NOT** resolve a peer
by another peer's self alias, and **MUST NOT** bind it as a name for the peer — a local-name, a core
`system/peer/alias` — except as an act the person takes. Offering it as the default in a field the person confirms is
that act; binding it on arrival is not.
*The failure it prevents:* a peer chooses its own name, so it can choose a name the reader already uses for a
different peer. Bound on arrival, the stranger captures it: §6.4's `allow_supersede` defaults to `true`, so the binding
moves to the stranger, and the next *connect to home desktop* dials it.

**R-S2 — a view can tell which kind of name it shows.** A view that labels a peer **MUST** be able to tell a reader's
own local-name, a trusted registry's name and a self alias apart, and **MUST NOT** show a self alias as though it were
either of the others.
*The failure it prevents:* any peer may call itself anything, including a name a trusted registry vouches for on
another peer. Shown alike, the self-claim borrows the registry's credit.

**R-S3 — whose alias it is depends on where it was read.** A reader **MUST** take a self alias as X's only when it was
read at `/{X}/system/registry/self` from X itself, or from any holder together with X's signed published root
covering that path (`EXTENSION-TREE` §3.3a), **and** its `target_peer_id` is X. Any other binding found there is
ignored. A reader's own cached copy is core §1.4's cached remote data: it may be shown as X's last-known name and is
read again when X is next reached.
*The failure it prevents:* an unsigned binding relayed by a third party proves nothing, so a relayed alias verifies
only by inclusion under X's root.

### Header

**Owned namespaces** becomes `binding` (§3) and `binding-manifest` · `peer-issued` (§6a) · `self` (§6.8) · and the
rest of the line as it stands.

---

## §2 Rows

What a check set for this amendment must drive. The fixtures, bytes and runs are the implementations'.

| row | drives | a reader passes when |
|---|---|---|
| **REG-S1** | §6.8 | holding no local-name for X, it labels X with the `name` read at `/{X}/system/registry/self`; after X binds a new alias there the next read shows the new one; after X removes it, the label falls to the next rung |
| **REG-S2** | §6.8 | X grants the reader `get` on its self-alias path alone: the read answers the binding, and a `get` of `/{X}/system/registry/binding/local-name/` is refused `403` |
| **REG-S3** | §6.8 order | holding a local-name, a trusted registry's name and X's self alias for X, it shows the local-name; without the local-name, the registry's name with its issuer; without both, the self alias |
| **REG-S4** | R-S1 | with a local-name *home* bound to Y, a peer X whose self alias is *home* is read: the binding still names Y and `resolve("home")` still answers Y. **Mutation:** bind on arrival |
| **REG-S5** | R-S2 | the view reports which kind each label is |
| **REG-S6** | R-S3 | a binding at X's path whose `target_peer_id` is not X is not shown; a binding handed over by a third party with no root of X's covering it is not shown; the same bytes under X's signed root are shown |

## §3 Not decided here

- **A name for a person across their devices.** Each device is a peer and has its own self alias. A name for the person
  is `EXTENSION-IDENTITY`'s.
- **A picture, a line about the peer, pinned posts.** That is an author's profile and stays with the FEED profile draft.
- **A signed self alias.** A local-name carries no signature (§6.3); the published root is what signs it when it is
  relayed. A self alias carried as a §6a peer-issued binding, with its `ttl` and `transports`, is a later question.

## §4 Realization

| § | rule | rests on |
|---|---|---|
| §6.8 | the self alias is a binding in the peer's tree | `system/tree` `put` / `get` / `remove`; §6.3's binding type |
| §6.8 | the peers it chooses read it, and nothing else | a `system/tree` `get` grant on one path (core §3.6), written by `configure` (§6.2) |
| §6.8 | the reader adopts it | §6.5 `local-name:bind`, called by the person |
| §6.8 | a trusted registry's name outranks it | §6a's resolve over the reader's resolver-config |
| R-S3 | a relayed alias verifies | inclusion under the subject's signed root, `EXTENSION-TREE` §3.3a |

**No new operation and no new type.** A reader reads one more path from each peer it already reads.

## §5 The fold

**REGISTRY, next version**, when two hosts each publish a self alias and each read the other's, with `REG-S1` to `REG-S6`
run between them. §1's text is the fold.

## §6 Amendments

None yet.
