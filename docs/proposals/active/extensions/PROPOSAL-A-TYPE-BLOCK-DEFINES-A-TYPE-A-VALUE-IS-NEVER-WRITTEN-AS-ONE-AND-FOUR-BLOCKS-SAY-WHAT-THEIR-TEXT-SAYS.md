# PROPOSAL — a type block defines a type, a value is never written as one, and four blocks say what their text says

**Status:** DRAFT 1 — 2026-11-27. For build. It folds when a check set that reads every type block in the extension
corpus parses every block it meets, finds no name defined twice, and two implementations' published descriptors match
the blocks this proposal corrects.

**Proposes:** a notation rule in `SPECIFICATION-FORMAT` (`:=` defines a type; `+=` adds optional fields to another's
type), and corrected type blocks in five extensions.

**Target:** `SPECIFICATION-FORMAT` §2.1 and §8.4 · `EXTENSION-COMPUTE` §2.5, §3.3 · `EXTENSION-TREE` §3.1, §3.3a ·
`EXTENSION-NETWORK` §3.2, §6.5.1c · `EXTENSION-REGISTRY` §2.1, §3b · `EXTENSION-ENCRYPTION` §5.1, §6.1, §7.2, §8.2, §9.2 ·
`EXTENSION-INBOX` §2.3 · `EXTENSION-SUBSCRIPTION` §2.7 · the handler manifest in each of `EXTENSION-CLOCK`, `-TREE`,
`-HISTORY`, `-TRANSACTION`, `-REVISION`, `-GROUP`, `-CONTENT`, `-INBOX`, `-CONTINUATION`, `-COMPUTE`, `-NETWORK`, `-ROLE`,
`-SIGNALING`, `-SUBSCRIPTION`, and `DOMAIN-LOCAL-FILES` §3.1, §7.1–§7.3. Each takes its next revision at the fold.

**Tier:** `extensions/`, with the authoring standard.

**Configuration space:** no change.

**Term:** none new.

---

## §1 The defect

`SPECIFICATION-FORMAT` §2.1 says a type is written `name := { fields: … }`. The corpus also writes **values** in that
notation, under the name of the type they are a value of. Fifteen extensions write their handler manifest as
`system/handler := { pattern: …, name: …, operations: … }`. That is a value of `system/handler/manifest`, written under
the name of a different type (`system/handler`, whose one required field is `interface`). `EXTENSION-NETWORK` and
`DOMAIN-LOCAL-FILES` write grants as `system/capability/grant-entry := { … }`, and `EXTENSION-SUBSCRIPTION` §2.7 writes
its configuration as `system/config := { … }`.

A reader that takes the notation at its word, which is what the notation is for, finds three core types defined
sixteen, six and two times with different bodies. A reader that knows better has to know which blocks to skip, and the
text does not tell it.

Beside that, four blocks disagree with the text around them:

| block | the block | the text |
|---|---|---|
| `system/compute/subgraph` (COMPUTE §2.5) | no `authorized_data_hashes` | §3.1 seals the set *into the subgraph*, §3.3's install writes it into the entity's data, §3.3's retention rule makes GC treat it as reachable, and the resolver reads it at eval time |
| `system/peer/published-root` (TREE §3.3a), `system/peer/transport-set` (NETWORK §6.5.1c) | `seq`, `published_at`, `expires_at` as `primitive/int` | a monotonic counter and milliseconds since the epoch. Every other counter and timestamp in the corpus is `primitive/uint` (77 fields against these 5), and `ENTITY-CBOR-ENCODING` names `timestamp = uint` |
| REGISTRY §2.1 | timestamps are *"signed int64"* | the core's `expires_at`, which that sentence claims to align with, is `primitive/uint` |
| `system/encrypted` (ENCRYPTION §5.1) | six common fields; the per-mode fields in `[mode = …] additional fields:` blocks | one registered type. Nothing says how one type carries fields present only in one mode |

Three real types are written in notation the format does not have: `system/encryption/key-backup` (§9.2) nests an
anonymous struct as a field, `system/registry/service-advertisement` (REGISTRY §3b) is written in CDDL, and
`system/tree/snapshot/node` (TREE §3.1) types an array element as the string `"Entry"`.

## §2 The rule

### T-1 — `:=` defines a type, and nothing else `[MUST]`

`SPECIFICATION-FORMAT` §2.1 gains:

> **A block written `name := { … }` defines the type `name`, and its body is a field-spec.** A value of a type, such as a
> handler manifest, a grant or a configuration entry, is written as an entity, `{type: "<type>", data: { … }}`, and
> never under `:=`. A type is defined in one block, in the specification that owns its namespace (§8.4.2). Another
> specification names it and does not restate it.

### T-2 — fields one specification adds to another's type `[MUST]`

`SPECIFICATION-FORMAT` §8.4 gains a notation for what it already permits:

```
system/protocol/execute += {
  fields: {
    deliver_token: {type_ref: "system/hash", optional: true}
  }
}
```

> `+=` lists the optional fields this specification adds to a type another owns. Every field it lists is
> `optional: true`. The owner's block plus every `+=` block is the type.

`EXTENSION-INBOX` §2.3 writes `deliver_token` this way. It is today a bare field line under a sentence saying
*Extends*.

### T-3 — a field present in only some cases is optional, and its section says when `[MUST]`

`EXTENSION-ENCRYPTION` §5.1's one block lists every mode's fields, each `optional: true`. §6.1, §7.2 and §8.2 stop being
blocks. Each becomes the sentence *"in mode X these fields are present, and the others are absent"* `[MUST]`, which a
validator checks by the mode and not by the schema. That is the reading every implementation already publishes, and
the corpus's one way of saying conditional presence (the core's `system/connection` `parameters` is the precedent).

### T-4 — the four blocks say what their text says

- **`system/compute/subgraph` gains** `authorized_data_hashes: {array_of: {type_ref: "system/hash"}, optional: true}
  ; absent when empty, never written empty` `[MUST]`. §3.3's install pseudocode writes the member only when the set is
  non-empty. *Absent* and *empty* are different bytes and so different content hashes, and a subgraph is content
  addressed, so the choice is pinned rather than left to each implementation.
- **`published-root` and `transport-set`:** `seq`, `published_at` and `expires_at` are `primitive/uint`.
- **REGISTRY §2.1:** *"signed int64"* becomes *"unsigned, as the core's `expires_at`"*.

### T-5 — the three real types in foreign notation are written as field-specs

- `system/encryption/key-backup`'s `kdf_params` takes `{type_ref: "system/encryption/kdf-params"}`, the type self
  mode already uses, if its fields are that type's. If they are not, the nested struct becomes a named type.
- `system/registry/service-advertisement` is rewritten as a field-spec, with each CDDL choice a named type or a closed
  string set.
- `system/tree/snapshot/node`'s entries take a named entry type, with its fields from TREE §3.1's prose.

**For each, the rewrite carries the prose's field set, not a guess at it.** A field the prose does not settle is listed
in §5, never filled in.

## §3 From first principles

- **A notation is a contract with its reader.** The type blocks exist so that a machine can read them: a validator
  checks a peer's published type against them. A block a machine must not read, with nothing marking it, is a defect
  in the notation and not in the machine.
- **One name, one definition** is the same rule as `SPECIFICATION-FORMAT` §8.4.2, which forbids restating a type. A
  value written as a type is that restatement, with a different body.
- **A block that omits a field its own pseudocode writes is wrong.** The pseudocode and the retention MUST are what
  peers build, and the block is what they validate against. When they disagree, the block fails every conforming
  entity.

## §4 Realization

No operation is added. Every rule is a rule about how a specification is written. The checks rest on a peer's
published type definitions (core `system/type`), read by `system/type` `get`.

## §5 Open, for the build

1. Whether `key-backup`'s nested `kdf_params` is `system/encryption/kdf-params` (T-5). The authoring pass reads both
   and says.
2. `EXTENSION-INBOX` §4.1 says *"the operation is always `receive`"*. `system/delivery-spec`'s `operation` is optional
   and defaults to `receive`, and a guide shows it overridden. Which one holds at INBOX is not settled here.

## §6 What a check set must drive

| id | requirement | mode |
|---|---|---|
| `TYPE-BLOCK-PARSE` | every `:=` and `+=` block in the extension corpus parses as a field-spec | corpus, no peer |
| `TYPE-BLOCK-ONE-NAME` | no type name is defined by more than one `:=` block | corpus, no peer |
| `TYPE-DESCRIPTOR-MATCH` | a peer's published `system/compute/subgraph`, `published-root`, `transport-set` and `system/encrypted` match the blocks after T-3 and T-4 | one peer |
| `COMPUTE-SUBGRAPH-EMPTY` | a subgraph installed with no sealed data hashes has no `authorized_data_hashes` member | one peer |
