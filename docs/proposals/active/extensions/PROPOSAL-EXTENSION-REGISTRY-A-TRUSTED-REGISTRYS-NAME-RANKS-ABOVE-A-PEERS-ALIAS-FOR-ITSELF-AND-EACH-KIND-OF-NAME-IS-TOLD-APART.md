# PROPOSAL — `EXTENSION-REGISTRY`: a trusted registry's name ranks above a peer's alias for itself, and each kind of name is told apart

**Status:** DRAFT 1 — 2026-12-22. **For build now**, beside core's post-0.8.5 `-A`
(`PROPOSAL-POST-0.8.5-A-A-PEER-PUBLISHES-ITS-ALIAS-FOR-ITSELF-AT-SYSTEM-PEER-SELF-ALIAS-AND-A-READER-LOOKS-THERE-BEFORE-IT-SHOWS-A-KEY`,
in `entity-core-protocol`), which places a peer's alias for itself. This draft is what REGISTRY adds above it. It
supersedes `PROPOSAL-EXTENSION-REGISTRY-A-PEER-PUBLISHES-ITS-ALIAS-FOR-ITSELF-AT-ONE-PATH-AND-A-READER-LOOKS-THERE-BEFORE-IT-SHOWS-A-KEY`.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extensions, an amendment to `EXTENSION-REGISTRY`. **One display order, one rule. No new type, no new
operation, no new path.**
**Proposes:** REGISTRY §6 gains §6.8, the order in which a reader shows the names it holds for a peer.
**Rests on:** core post-0.8.5 `-A` (a peer's alias for itself at `system/peer/self/alias`; its reader rules) · REGISTRY
§6 (the local-name backend: the reader's own name for a peer), §6.5 (`local-name:bind`), §6a (a registry's signed name
for a peer, trusted by the reader's resolver-config) · `GUIDE-RESOLUTION` §6.0 (key, nickname, petname).
**Configuration space:**
- **Added:** a reader chooses how it marks each kind of name, within §6.8.
- **Unchanged:** a reader's local-names; which registries it trusts; what a peer calls itself.

---

## §0 Why

**A reader can hold four names for one peer:** its own local-name for it, one or more registries' names for it, the
peer's alias for itself, and the key. `GUIDE-RESOLUTION` §6.0 explains why there are several: no one name is global,
secure and memorable at once. Core `-A` gives the peer's alias for itself an address and its reader rules. Core cannot
rank it against a registry's name, because registries are above core. That ranking, and the rule that keeps the kinds
apart, is this draft.

## §1 The amendment

### §6.8 Which name a reader shows `[SHOULD]`, and telling them apart `[MUST]`

**A reader that labels peer X SHOULD show, in this order, the first it holds:**

1. its own local-name for X (§6);
2. a name for X from a registry its resolver-config trusts (§6a), shown with the registry that issued it;
3. X's alias for itself (core `-A`), shown as X's own claim;
4. X's peer-id, short form.

The peer-id stays available behind every label. **A reader MAY offer X's alias for itself, or a registry's name, as the
default `name` of a `local-name:bind` the person confirms** (§6.5). Once bound, it is the reader's own and ranks first.

**[MUST]** A view that labels a peer is able to tell a local-name, a trusted registry's name and a peer's alias for
itself apart, and **MUST NOT** show a peer's alias for itself as though it were either of the others.
*The failure it prevents:* any peer may call itself anything, including a name a trusted registry vouches for on
another peer. Shown alike, the self-claim borrows the registry's credit.

## §2 Rows

| row | drives | a reader passes when |
|---|---|---|
| **REG-N1** | §6.8 order | holding a local-name, a trusted registry's name and X's alias for itself, it shows the local-name; without the local-name, the registry's name with its issuer; without both, X's alias for itself; without all three, the short key |
| **REG-N2** | §6.8 MUST | the view reports which kind each label is, and a peer whose alias for itself equals a trusted registry's name for another peer is not shown with that registry's mark |

## §3 Realization

| rule | rests on |
|---|---|
| the reader's own name ranks first | REGISTRY §6's local-name store, read locally |
| a registry's name ranks next | §6a's resolve over the reader's resolver-config |
| the peer's own name ranks after it | core `-A`'s `system/tree` `get` of `/{X}/system/peer/self/alias` |
| the person adopts a name | §6.5 `local-name:bind`, called by the person |

## §4 The fold

**REGISTRY, next version**, together with core `-A`'s fold, when two hosts run `REG-N1` and `REG-N2` with core's
`ALIAS-S1` to `ALIAS-S5`.

## §5 Amendments

None yet.
