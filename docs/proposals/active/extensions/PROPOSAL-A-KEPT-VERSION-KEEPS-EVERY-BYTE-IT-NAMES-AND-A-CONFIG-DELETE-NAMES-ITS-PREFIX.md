# PROPOSAL — a kept version keeps every byte it names, and a config delete names its prefix

**Proposes:** (H-1) a version history's transitive hash closure is live, stated once in `EXTENSION-REVISION` §8.6, and
the undeclared `version_retention_window` removed from every document that cites it; (H-2) `system/revision/config-params`
gains `prefix`, the address a `delete` names; (H-3) `fetch-entities` serves the bytes delivered into a prefix, so a share
has a road to the bytes and not only to the records; (H-4) ⛔ **a security ruling** — a version binds only content
delivered into the prefix, so a hash a reference names is never satisfied from bytes held for another reason.
**Status:** DRAFT 1 — 2026-11-06. **H-1 and H-2 are ready to build. H-3 and H-4 are NOT**: their delivery rule (§2.2)
did not survive an independent review, which found that the binding primitives it rests on can bind a hash nobody
supplied (§2.3). Build H-1 and H-2. Do not build §2.2 as written.
**Target:** `EXTENSION-REVISION` §4.4.4, §4.4.5, §4.4.7, §4.4.8, §4.4.9, §4.4.12, §4.4.15, §4.4.16, §4.4.17, §6.6, §7.3,
§8.6, new §8.6a, §11.2 (3.16 → 3.17) · `EXTENSION-CONTENT` §6.6 items 2–3 · `GUIDE-GC` header, §1, §2.1 categories 5 and
7, §2.2, §3.2, §3.4, §4.2, §6.4, §7a, §9 items 2–3, §10 · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a (who can read a
person's files).
**Depends:** none.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of `EXTENSION-REVISION`, and of any local collector that runs beside it.
**Terms:** history bound — the ancestry depth past which a peer ceases to retain versions (§8.6); a retention floor, never a truncation.
**Terms:** closure, version closure — a version entry, its trie, and every entity named from them through a `system/hash` field, `parents` excepted (§8.6)
**Terms:** merge base — the common ancestor §3.3 finds between a head and a remote pointer
**Terms:** remote pointer — `system/revision/{H}/remotes/{peer_id}`, the last version known from a counterpart (§3.1)
**Terms:** delivered, delivered into a prefix — held by this peer for that prefix, by one of §8.6a's five roads (H-3, H-4)
**Terms:** shallow boundary — `EXTENSION-REVISION` §4.4.6's existing name for the oldest locally held version whose parents may be absent; reused, not coined.
**Configuration space:** one choice named, one removed. **Named:** the history bound (H-1), which the text already left to
the implementation (*"implementation-specific retention policies"*, §8.6). It is not reach-cutting: a bound may not cut
a merge base with any remote pointer the peer holds, so a counterpart it merges with computes the same
merge, and a new counterpart meets the shallow boundary §4.4.6 already defines. **Removed:** H-2's three addressing
conventions become one.

**Intake:** found by an application host building a passive version history over a person's files, and checked against
the source of three independent implementations. **H-1 blocks that feature**: a history whose bytes may be
collected reconstructs to nothing. H-2 blocks nothing and is the smaller item.

---

## §0 The items

| id | change | the principle it follows from | who changes code |
|---|---|---|---|
| **H-1** | A retained version is retained whole; a history bound cuts by ancestry only; no `version_retention_window` | A version is a claim about bytes. Keeping the claim and dropping the bytes keeps nothing | none expected to change behaviour; any collector that follows only bindings must follow hashes |
| **H-2** | `config-params.prefix`, required on `delete` | An operation cannot be specified in terms of a value the caller has no way to send | two of three measured implementations add a field; the third already reads it |
| **H-3** | `fetch-entities` serves what is **delivered into the prefix**, blobs and chunks included | The authority to read a version is the authority to read what was delivered to reconstruct it | every implementation that serves `fetch-entities` |
| **H-4** ⛔ | Every operation that binds from another party's version binds only content delivered into the prefix; what is not delivered is fetched from that party, or not bound | A hash names bytes; it does not deliver them | every implementation that skips a fetch for a hash it already holds, on any of the seven binding roads |

## §1 H-1 — a retained version is retained whole

### 1.1 The defect — four documents, four states of one knob

- `EXTENSION-CONTENT` §6.6 item 3 makes a blob live when it is referenced *"from any revision-history entry … **within the
  configured `version_retention_window`**"*, and item 2 offers that window as a deployment's way to bound storage.
- `EXTENSION-REVISION` declares no such field. A full-text search of the document returns zero. §8.6 says detailed
  retention is *"implementation-specific and outside the scope of this extension."*
- `EXTENSION-REVISION` §6.6 prunes deletion markers *"when their containing versions fall out of standard revision
  retention (per `system/revision/config` …)"*, and `system/revision/config` (§2.4) has no retention field.
- `GUIDE-GC` §4.2: *"`version_retention_window` (to be added; see proposal)"*, and six more sentences that rely on it.

**And §8.6 contradicts itself.** Its MUST says versions *"reachable from any head, branch, tag, or remote head pointer"*
are not collected. Every ancestor is reachable from the head through `parents`, so under that sentence nothing in a
history is ever collectable. The next paragraph then offers *"implementation-specific retention policies"* as relief,
and §6.6 relies on versions *falling out* of retention. A reader cannot follow both.

**The rule a collector is left with is wrong for histories.** `GUIDE-GC` §2.1 category 7 extends the live set through
*"any live entity's `refs` map"*. **The core has no `refs` map.** It is refless: an entity names another by a bare
`system/hash` field (`EXTENSION-DISCOVERY` §2.1 states it for a grant; `EXTENSION-ROUTE` and `EXTENSION-RELAY` both say
*"No refs: block"*). A collector reading category 7 literally follows nothing. Falling back to *"bind a name for
whatever must be held"* fails too, because a history names nothing: a version entry is unbound and content-addressed
(§3.1). The file entity, its blob and its chunks are reachable only through hashes inside the trie a version pins.

### 1.2 From first principles

A version entry is two hashes, `root` and `parents` (§2.1). **Its meaning is the tree it reconstructs.** Keeping the
entry and losing a chunk under it yields a version that names bytes no peer can produce. That is worse than losing the
version, because it still looks present: `log` lists it and `checkout` fails partway through.

So two questions have to be kept apart:

1. **Which versions does a peer keep?** That is a storage choice. It is local, and it is already visible across a
   peer boundary in one well-defined way: a follower meets a **shallow boundary** (§4.4.6 — *"its parents may not be
   locally available"*). A peer that bounds its history produces exactly that state, and the text already handles it.
2. **What does keeping a version mean?** This is not a choice. A kept version that cannot be reconstructed is a false
   claim to every reader, local or remote, so the answer is pinned: all of it.

`EXTENSION-HISTORY` §3.3 already rules the same shape for a hash-linked chain: a bound is a retention floor, the chain
is never rewritten and the head is never moved. A DAG is a hash-linked chain with more than one parent, and the same
three properties hold for the same reason.

### 1.3 The change — `EXTENSION-REVISION` §8.6, replacing the section body

> ### 8.6 Version Retention
>
> **A retained version is retained whole `[MUST]`.** The *closure* of a version is the version entry, the trie root it
> names, every trie node reachable from that root, every entity a trie bucket names, and every entity reached from any
> of those through a value its type declares as `system/hash`, at any depth of the type: a field, an element of an
> `array_of`, a value of a `map_of`, or a field of a nested structure. This applies recursively. It includes a file's
> blob and a blob's chunks. **The version entry's own `parents` are not followed**: ancestry decides which versions are
> retained, and closure decides what retaining one means. A peer MUST NOT collect any member of the closure of a version
> it retains that is delivered into the prefix (§8.6a). A member that was never delivered is not held, and a host
> reports a version naming one as **not recoverable**, never as kept.
>
> **A member whose type the peer cannot resolve is not a member that names nothing.** A peer that cannot read a closure
> member's type cannot compute what it references. It MUST NOT collect on that basis what the member might name. In
> practice this suspends collection under that version until the type resolves. That is the safe direction, and a
> host that collects says so when it is suspended.
>
> **Which versions are retained.** Every version named by a head, branch, tag or remote pointer (§3.1) is retained.
> Its ancestors, reached through `parents`, are retained unless the peer **bounds its history**. A peer MAY cease
> retaining ancestors beyond a bound it chooses. The oldest version it keeps is then a **shallow boundary**, exactly as
> after a `fetch` with `depth` (§4.4.6), and find-ancestor and merge see a truncated DAG past it. A bound:
>
> - **cuts by ancestry only.** It never removes a member of a retained version's closure, and a member shared with a
>   retained version is retained however old the version that introduced it (structural sharing, `GUIDE-GC` §4.2);
> - **never rewrites a version and never moves a pointer.** Changing an entry's `parents` changes its hash and every
>   descendant's (§2.1). A bound is a retention floor, not a truncation instruction (cf. `EXTENSION-HISTORY` §3.3);
> - **never cuts a merge base.** For every remote pointer this prefix holds, the merge base (§3.3) of the head with that
>   pointer, and every version from it to the head, is retained. A counterpart this peer merges with therefore finds the
>   same common ancestor and computes the same merge. §4.4.4's deletion-marker test reads the target version's own trie,
>   where markers carry forward (§6.1), so it needs nothing older than the merge base;
> - **defaults to none.** With no bound, every ancestor of every pointer is retained.
>
> Versions reachable from no pointer, such as a deleted branch's tip or a superseded merge attempt, MAY be collected
> together with every closure member no retained version shares. Storage pressure is otherwise addressed by shallow sync
> (§4.4.6) and by the bound above. How a peer chooses and configures a bound is outside this extension.

### 1.4 The same rule, in every other place it is stated — enumerated by subject, not by the field's name

| site | today | becomes |
|---|---|---|
| `EXTENSION-REVISION` §6.6 ¶1 | *"fall out of standard revision retention (per `system/revision/config` and EXTENSION-HISTORY's `max_depth`)"* | *"fall out of retention under §8.6 — a version beyond the peer's history bound"* |
| `EXTENSION-REVISION` §11.2 row | *"Validate `fetch-entities` hashes against version trie"* | *"Validate `fetch-entities` hashes against delivery into the prefix (§8.6a)"* (H-3) |
| `EXTENSION-REVISION` §11.2 row | *"Version entities reachable from any ref MUST NOT be garbage collected"* | two rows: *"The closure of every retained version (§8.6) is not collected"* MUST · *"A history bound cuts by ancestry only — never a retained version's closure, never a version, never a pointer"* MUST |
| `EXTENSION-CONTENT` §6.6 item 2 (c) | *"configure per-extension retention windows (REVISION's `version_retention_window`, HISTORY's `max_depth`, etc.)"* | *"bound per-extension retention where the extension provides one (a REVISION history bound, `EXTENSION-REVISION` §8.6; HISTORY's `max_depth`)"* |
| `EXTENSION-CONTENT` §6.6 item 3 | *"referenced from any revision-history entry per EXTENSION-REVISION within the configured `version_retention_window`"* | *"it is a member of the closure of a version `EXTENSION-REVISION` §8.6 retains"* |
| `GUIDE-GC` header | *"Companion proposals: REVISION amendment defining `version_retention_window` (TBD); …"* | the REVISION clause dropped; the CONTENT clause kept |
| `GUIDE-GC` §1 | *"REVISION's `version_retention_window`"* among protocol-mandatory knobs | *"REVISION's retained-version closure and history bound"* |
| `GUIDE-GC` §2.1 cat. 5 | *"AND within the configured `version_retention_window`"* | *"AND not beyond the peer's history bound (`EXTENSION-REVISION` §8.6); with the version, its whole closure"* |
| `GUIDE-GC` §2.1 cat. 7 | *"Referenced via any live entity's `refs` map"* | *"Named by any live entity through a field its type declares as `system/hash`"*. The core is refless, and this category is the transitive closure for **every** root, not only versions |
| `GUIDE-GC` §2.2 | *"Version-history entries past `version_retention_window`"* | *"Versions beyond the peer's history bound, with closure members no retained version shares"* |
| `GUIDE-GC` §4.2 | *"`version_retention_window` (to be added; see proposal). Default: unlimited."* | *"A history bound, chosen by the peer (`EXTENSION-REVISION` §8.6). Default: none."* The reachability-shape paragraph says *"respecting the history bound"* |
| `GUIDE-GC` §7a item 2 | *"until `version_retention_window` prunes it"* | *"until the containing version falls beyond the history bound"* |
| `GUIDE-GC` §3.2 | *"Version V_n refs V_{n-1} via `parents` … `walk_history()` traverses into a void"* | the discipline holds **within the history bound**: past it, a missing parent is a shallow boundary (`EXTENSION-REVISION` §8.6), which a walker treats as the end of local history, never as corruption |
| `GUIDE-GC` §3.4 | *"REVISION says "keep N versions" — GC respects N."* | *"REVISION keeps every retained version whole and lets the peer bound ancestry (`EXTENSION-REVISION` §8.6) — GC follows the closure and respects the bound."* |
| `GUIDE-GC` §6.4, §9 item 2 | *"transitively reachable via refs"* · *"reachable only via refs"* | *"via `system/hash` references"*, as category 7 |
| `GUIDE-GC` §10 items 1, 3 | *"transitively reachable via refs"* · *"Each extension declares its own retention window"* | *"… via `system/hash` references"* · *"Each extension declares what it retains"*. REVISION's is a retained version's whole closure, and an optional history bound |
| `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a | *"a person's files are readable by exactly the parties granted a namespace their blobs are bound in"* | *"… bound in, **or granted `fetch-entities` on a version-controlled prefix they are delivered into** (`EXTENSION-REVISION` §8.6a)"*. The same grant table decides, and no second index stands for it |
| `GUIDE-GC` §9 item 3 | *"(e.g., `version_retention_window`, `max_depth`, …)"* | `version_retention_window` replaced by HISTORY's `max_depth` alone, since a knob that is not declared is not an example of one |

### 1.5 Deliberately not done

**A declared, portable retention knob on `system/revision/config`.** An earlier design intended one, a
`version_retention_window`, default unlimited, together with a retire mode, and it was never written. **The deciding question:** *does any party other than the retaining peer need to read the bound?* A
follower does not, because it meets the shallow boundary on fetch, which already says what is missing. One person's
devices might: a host that syncs one person's revision config across their devices would carry a bound in a field and
lose it in a convention. **Not established.** H-1 does not need the knob, and adding a field nobody reads is cheaper to
add later than to remove.

## §2 H-3 and H-4 — a prefix serves the bytes delivered into it, and nothing a reference merely names

### 2.1 Two defects with one cause

**H-3: a share has no road to a file's bytes.** `fetch-entities` (§4.4.7) step 3 *"validates each requested hash
appears in the trie (at any depth)"*. A trie holds nodes and the entities bound at paths. **A file entity's blob and that
blob's chunks are not in the trie**: they are named by the file entity's `content` field and the blob's `chunks`. So a
peer syncing a folder through `pull` gets every file record and none of the bytes, and the section's own walk (*"step 5 …
gets actual content"*) ends at the record.

**H-4 ⛔ security: a version can bring in bytes nobody delivered.** `pull` (§4.4.8) fetches entities *"until all needed
entities are **local**"*, and "local" includes bytes the peer holds for every other reason: another prefix, another
person on a shared peer, a cache. A counterpart can commit a version that binds a record naming hash `H` of a file it has
never held. The pulling peer finds `H` local, transcribes the version, and from then on the prefix presents `H` as its
own. That breaks the rule that a peer *"must have both the hash AND a valid capability"* to read content
(`EXTENSION-CONTENT` §6.5), and it is a confirmation oracle: the transcription succeeds without the counterpart sending
`H` if and only if the puller holds it.

**Widening H-3 alone would make H-4 worse**, which is why they are one item. If `fetch-entities` served the closure of
any version in the DAG, it would serve versions the peer never checked:
- an ancestor brought in by a fast-forward, whose closure nothing fetched;
- a remote pointer's version;
- an intermediate a counterpart committed in order to name `H` and then dropped.

**The common cause is that a reference names bytes and does not deliver them.** `DOMAIN-LOCAL-FILES` (the v1.6
proposal, §3.2 item 6) already rules one instance for a reverse write: *"a chunk already held locally stands in for a
fetch only when a handler record **in the same root** references it."* The `EXTENSION-CONTENT` v3.9 proposal (R2) rules
another for a handler's `get-request`: a blob is served only if a record *"the handler itself wrote or validated"*
references it. This is the same rule, stated once, for a prefix under version control.

### 2.2 The rule — new §8.6a, *Delivery* `[MUST]`

> **A hash is delivered into a prefix when this peer holds its bytes for that prefix**, which means one of the
> following:
>
> 1. **this peer computed or bound it under the prefix.** That covers a trie node, and an entity bound at a path. A
>    binding delivers the **entity bound**, never the content that entity names.
> 2. **its bytes arrived with the write that named it**: in the `included` of the request, or through an operation that
>    carries the bytes;
> 3. **a bridge indexed it from a foreign system under the prefix** (`DOMAIN-LOCAL-FILES` §4.1);
> 4. **it was fetched, hash-verified, from the party whose version named it**: from that party's `fetch-entities`, or in
>    the `included` of that party's `push`;
> 5. **it is delivered into another prefix that the party performing the operation may read.** A person copying a file
>    between two of their own folders delivers it into the second.
>
> **Nothing else delivers.** In particular, bytes held for any other reason do not, and neither does a hash appearing
> in a version's closure.

**Two obligations follow, and they are the whole of H-3 and H-4:**

- **H-3 — what `fetch-entities` serves.** §4.4.7 step 3 becomes: *validate that each requested hash is **delivered into
  the prefix** (§8.6a).* Blobs and chunks are then served under the same grant as the records that name them, and only
  where they were delivered. Where §9.3 scopes a caller to a view, delivery is checked against the view's prefix. The
  check is a membership test in a per-prefix index, so it stays bounded at 1,000 hashes a request. How the index is kept is
  implementation-defined; what it admits is not.
- **H-4 — what a version may bind.** **Every operation that writes bindings from a version this peer did not compute
  from its own tree** writes only content delivered into the prefix. That covers `merge` and its fast-forward arm (§4.4.4),
  `checkout`, `cherry-pick`, `revert`, the integration a `push` recipient performs, a cross-prefix import (§7.3), and the
  `resolved` entity `resolve` binds (§4.4.5). The rule is keyed on the **incoming version**, never on which side
  `normalize_merge_sides` makes it. Before it binds, the operation fetches every member of the incoming version's closure
  that is not delivered into the prefix, from the party that supplied the version. **A member that party cannot deliver
  is not bound.** The operation answers `409 entities_not_delivered` with the hashes, which keeps a partial delivery
  distinguishable from a conflict.
- **`push` carries the closure.** A pushing peer sends the members of its version's closure that the recipient lacks,
  blobs and chunks included, in the request's `included` (§4.4.9 `collect_missing_entities` widens to the closure). The
  recipient's integration is bound by H-4 like any other.

**Cost, stated:** transfer deduplication across prefixes is given up where the operating party cannot read the other
prefix. A file in two of one person's folders is still fetched once (item 5). Storage deduplication is unchanged.

### 2.3 ⛔ Open — why §2.2 is not ready, and the defect under it

An independent review of §2.2 found two roads that defeat it, and both run below REVISION:

1. **A binding primitive can bind a hash nobody supplied.** `EXTENSION-TREE` §5.4's `execute_merge` checks only that the
   caller may `put` at each target path, then binds every hash in the source trie (*"no entity resolution needed, only
   hash bindings"*). Under `source_envelope` the caller writes that trie itself. So **a caller with merge rights on any
   prefix can bind, at a path it holds, the hash of an entity this peer holds for someone else, and then read it with
   `tree:get`.** It can do the same with a blob's chunks. **This is a defect in landed text**, independent of this
   proposal. `resolve` (§4.4.5, checked only by `content_store.has`), a merge strategy's `additional_bindings`, the
   `fetch-diff → tree:merge` follow chain (§4.4.19) and a `tree:merge` into an `EXTENSION-CONTENT` §6.4.2 namespace are
   the same shape. §2.2's road 1, *"a binding delivers the entity bound"*, is true only once every binding primitive
   requires the entity to be supplied, or to be readable by the caller already.
2. **Road 5 was judged against the wrong party.** *"the party performing the operation may read"* lets a pull run by the
   person, or by a scheduled task, launder bytes from the person's private prefix into a shared one. It must be judged
   against **the party that supplied the version**, under this peer's grants to that party.

Three more findings shape the rewrite:
- The H-4 trigger must be keyed on the **target prefix**, not on whether this peer computed the version. A version of
  another prefix on the same peer is the same attack.
- H-3 must keep the `snapshot`-closure check and scope delivery to the caller's view.
- The delivery provenance has no place it can be recorded today. It needs a hook at binding admission, which is core
  `tree:put` and `EXTENSION-TREE`'s merge, not a REVISION emit consumer.

Several existence oracles also answer whether this peer holds a hash: `fetch-diff`'s `base_not_found` against
`base_not_a_version`, `resolve`'s `resolved_not_found`, and extract/merge.

**The direction, ruled; the mechanism, owed.** The principle stands: **a reference admits bytes only as far as the
party who supplied it could already read them, or supplied them.** It is enforced at the **binding primitive**
first, and every serving road then inherits it. That is a change to `EXTENSION-TREE` and to the core's binding
admission, and it gets its own proposal, written and reviewed before H-3 and H-4 are rewritten on top of it.

**What it does not need:** any rule about who may `put` into a prefix. A binding by any writer delivers the entity it
binds, and never the content that entity names (item 1). So a bare-hash binding produces a record whose bytes this
prefix does not serve, whoever wrote it.

## §3 H-2 — a config delete names its prefix

### 3.1 The defect

`system/revision/config-params` (§4.4.17) has `name` (*"used as a human-readable identifier"*), `action`, `config`
(*"Omit for `delete`"*) and `expected_hash`. *Delete* is specified as deleting *"the config at
`system/revision/{H}/config"*, where `{H}` is `prefix_hash(prefix)` (§3.1). **On a delete the prefix is in no field.**
Three implementations each invented an address. Two read `name` as the prefix, and the third reads an undeclared
`prefix` param with `name` as a fallback. The section's own example (`name: "my-project"`,
`config.data.prefix: "project/"`) cannot round-trip: set it, delete it by that `name`, and all three answer 404.

### 3.2 From first principles

Storage is `prefix_hash`-addressed (§3.1), and `set` already addresses by `config.data.prefix`. **The address is the
prefix, and the only open question is which field carries it on `delete`.** Making `name` that field would give one
param two roles in sibling operations, since `merge-config` (§4.4.18) uses `name` as an address of a different kind.
That double role is the most likely origin of all three workarounds. The field the type is missing is `prefix`.

**One request, one address.** If a `set` request may carry both `prefix` and `config.data.prefix`, two conformant peers
could each key on a different one. So when both are present they MUST agree.

### 3.3 The change — `EXTENSION-REVISION` §4.4.17

`config-params` gains one field:

```
    prefix:         {type_ref: "system/tree/path", optional: true}
                     ; The prefix whose config this addresses, resolved to absolute
                     ; per the Prefix convention. Required when action is "delete".
                     ; On "set", optional; if present it MUST resolve to the same
                     ; absolute path as config.data.prefix.
```

and `name`'s comment becomes *"A label for this config. It addresses nothing; the address is the prefix."*

**Validation rules (delete action)** — a new table beside the set-action one:

| ID | Rule | Error code | Status |
|----|------|------------|--------|
| D1 | `prefix` is present and is a valid path | `config/invalid-prefix` | 400 |
| D2 | a config exists at `system/revision/{prefix_hash(prefix)}/config` | `config/not-found` | 404 |
| CAS | `expected_hash` matches current binding | `config/concurrent-modification` | 409 |

V1 is amended, because it read *"`prefix` is a valid absolute path"* while the Prefix convention resolves a peer-relative
prefix: **V1** becomes *`prefix` is a valid path; it is resolved to absolute before hashing*. And the set-action table
gains **V7**: *`prefix`, if present, resolves to the same absolute path as
`config.data.prefix` → `400 config/invalid-prefix`.* The *Delete action* paragraph says that `{H}` is
`prefix_hash` of the request's `prefix` after resolution. The worked example gains a delete:

```
EXECUTE system/revision  operation: "config"
  params: {type: "system/revision/config-params",
           data: {name: "my-project", action: "delete", prefix: "project/"}}
```

`config/not-found` is the spelling every measured implementation already emits for D2. It is adopted, not coined.

### 3.4 Conformance requirements — declared with the change

We declare the requirement; the check set that meets it belongs to whoever authors it (`GUIDE-EXTENSION-DEVELOPMENT`
§7).

| id | requirement | satisfaction mode |
|---|---|---|
| `REV-CONFIG-ROUNDTRIP` | `config` `set` then `delete` of one prefix, through the handler, by `prefix`: the delete answers 200, `system/revision/{H}/config` is unbound, a second delete answers `404 config/not-found`, and the tracking config is removed when auto-version was on | wire-observable, one peer |
| `REV-PREFIX-FORM` | one config written with a peer-relative prefix and one with the equivalent absolute prefix produce the same `{H}`, and an in-prefix write produces a version under each | wire-observable, one peer; it is the falsifier for *"stored and hashed prefixes are always absolute"* |
| `REV-FETCH-DELIVERED` | `fetch-entities` for a file's blob hash and one of its chunk hashes, delivered into the prefix, answers both in `found`. A blob named by a record bound with a bare hash, held by the peer under another prefix, answers `missing` | wire-observable, two peers |
| `REV-MERGE-UNDELIVERED` ⛔ | the pulling peer holds `H` under prefix B. The remote commits V1 binding a record naming `H`, then V2 dropping it, and its `fetch-entities` answers `H` `missing`. (a) A `pull` that would bind V1 answers `409 entities_not_delivered` naming `H`. (b) After a fast-forward to V2, the pulling peer's `fetch-entities` with `snapshot` = V1's root answers `H` `missing`. (c) A V3 re-adding the record is refused as (a) | wire-observable, two peers. **The falsifier for H-4, intermediate included** |
| `REV-PUSH-CLOSURE` | a `push` of a version naming a new file delivers its blob and chunks, and the recipient's integration binds it; the same push without them answers `409 entities_not_delivered` | wire-observable, two peers |
| `REV-RETAIN-CLOSURE` | after an auto-versioned file is overwritten and the peer's local collection runs, `checkout` of the earlier version reconstructs the earlier bytes | local-observable. A collector is not a wire surface, so each implementation runs this check itself; it is stated once so that all of them assert the same thing |

## §4 What builds against this draft

**H-3** replaces one validation with a delivery index. **H-4** is the item expected to change behaviour in every
implementation, because skipping a fetch for a held hash is the natural optimisation. It adds one refusal and widens
`push`. **H-1** needs no wire change. An implementation that runs a collector makes it follow hash references, as §1.3
states, and one with no collector already conforms. **H-2** adds one optional field to one params type and a delete-side validation table.
Implementations SHOULD build from this draft (proposal → build → validated → fold). The fold lands all four items as
`EXTENSION-REVISION` 3.17 and carries the `EXTENSION-CONTENT` and `GUIDE-GC` sentences in the same commit.
