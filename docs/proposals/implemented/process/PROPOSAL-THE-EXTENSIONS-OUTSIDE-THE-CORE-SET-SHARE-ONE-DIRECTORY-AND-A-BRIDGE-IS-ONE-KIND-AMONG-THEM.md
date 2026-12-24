# PROPOSAL — the extensions outside the core set share one directory, and a bridge is one kind among them

**Status:** **IMPLEMENTED — 2026-12-05**, written and folded the same day. It moves no wire behaviour and no
implementation obligation; what it changes is where a reader finds a specification and what a directory's name tells
them.
**Proposes:** `specs/bridge-extensions/` becomes **`specs/extra-extensions/`**, defined as the extensions outside the
core set; a naming rule for its members; and the reserved-prefix pointer in `SDK-OPERATIONS` re-spelled to the tree
convention it points at.
**Depends:** `SYSTEM-ARCHITECTURE.md` §2, §7.1, §13.1 · `GUIDE-PEER-CONCERNS-AND-NAMESPACES.md` §4.0, §4.1a ·
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT.md` §6 · `SDK-OPERATIONS.md` §2
**Kind**: proposal · **Authority**: non-binding; records the rationale for text that is now binding ·
**Governed-by**: `SPECIFICATION-FORMAT.md`

---

## §1 The defect

**The directory was named for one kind of member, and its only member is not that kind.**

1. `specs/bridge-extensions/` holds one document, `DOMAIN-LOCAL-FILES`.
2. The namespace guide draws the line between what a peer **stands on** — the host it executes on, whose filesystem
   and processes it runs on — and what it **reaches across** a boundary to — version control, a package store, mail
   (`GUIDE-PEER-CONCERNS-AND-NAMESPACES.md` §4.1a). A *bridge*, in that guide's sense, is the second. **The filesystem
   is the first.** By the corpus's own test, the directory's only member is not a bridge.
3. The drafts that would join it are mostly stood-on too: a host's processes and terminals, the filesystem's general
   successor, programs a peer keeps running, and facts about the machine.
4. **And an extension that is neither** — one that is part of no tier of the core set, but is not a reach outside the
   system either — has no home short of the core directory, where it reads as part of what a peer is.

A directory named for one kind tells a reader every member is that kind. Here the reader would be told wrong about
the member that is there and most of the members that are coming.

## §2 The rule

**`specs/extensions/` holds the core set; `specs/extra-extensions/` holds every other extension.** The core set is
what `SYSTEM-ARCHITECTURE.md` §13.1's tiers classify. That classification says its own boundaries are not strict and
will move as the team learns, and membership of the core set is a judgment made there; this directory follows it and
adds no test of its own.

**A bridge is one kind among the extra extensions, and the bridge discipline still applies to every member that
reaches outside the system** (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT.md`). Finer grouping inside the directory is
deferred until there are enough members to show what it should be. Premature taxonomy encodes a wrong model as
structure, which is the failure this proposal corrects.

**The directory never decides a tree path.** Where an extension keeps state in a peer's tree follows its domain
(`ENTITY-CORE-PROTOCOL.md` §1.9, *Domain over category*; the questions in `GUIDE-PEER-CONCERNS-AND-NAMESPACES.md`
§4.0), not the directory its specification is filed in. An extra extension that is the entity system's own machinery
keeps its state under `system/`; one that reaches this peer's host keeps it under `host/`; one that reaches across to
a foreign system keeps its bookkeeping under `ext/`.

**Naming.** A member's name follows the path its state lives at (the prefix-alignment principle: handler pattern,
domain name and tree prefix agree):

| the member | its name | its namespace |
|---|---|---|
| reaches this peer's host | `EXTENSION-HOST-<THING>` | `host/<thing>/` |
| reaches across to a foreign technology | `EXTENSION-BRIDGE-<TECHNOLOGY>` | `ext/<technology>/` |
| anything else | `EXTENSION-<NAME>` | by its domain |

`DOMAIN-LOCAL-FILES` keeps its name and its `local/files` namespace, recorded as a holdover; its general successor is
additive (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT.md` §6.3).

## §3 The edits, as folded

| document | edit | version |
|---|---|---|
| `specs/bridge-extensions/DOMAIN-LOCAL-FILES.md` | moved to `specs/extra-extensions/`; its placement note says *an extension outside the core set* | 1.5, unchanged (no rule moved) |
| `SYSTEM-ARCHITECTURE.md` | §7.1's tree and the paragraph under it; §13.1's *Bridge extensions* subsection becomes *Extra extensions*, with §2 above as its text | 0.13 → **0.14** |
| `SDK-OPERATIONS.md` | the reserved-prefix pointer names `ext/` where it named `bridge/`, matching the convention it points at | 1.17 → **1.18** |
| `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT.md` | §6's home row, naming row and directory paragraph; §6.1's prefix | — |
| `ROADMAP-EXTENSIONS.md` | Stage BX becomes the extra-extensions roster | — |

## §4 What this does not do

- **It moves no tiered extension.** Whether a member of §13.1's tiers belongs in the core set is decided there, one
  extension at a time.
- **It renames no shipped namespace.** `local/files` stays where it is.
- **It changes no obligation.** No `MUST` is added or removed anywhere; an implementation conformant before is
  conformant after.

## §5 Review — the seven questions

1. **Rules added and removed.** None normative. One placement rule (§2) and one naming rule for a directory's members.
2. **Remove-one.** Without the rule, the next extension that is neither core nor a bridge is filed in the core
   directory, and a reader concludes it is part of what a peer is.
3. **Derivation.** Not a protocol rule; nothing to derive.
4. **Defect first.** §1: the directory's only member fails the directory's own definition.
5. **The ledger.** Zero normative sentences either way.
6. **A reduction verdict.** *Merge*: two definitions (*bridge* as a directory, *bridge* as a kind) become one: a
   kind.
7. **The band.** Corpus organization; the regime is the reader's, and the argument is about what a name tells them.
