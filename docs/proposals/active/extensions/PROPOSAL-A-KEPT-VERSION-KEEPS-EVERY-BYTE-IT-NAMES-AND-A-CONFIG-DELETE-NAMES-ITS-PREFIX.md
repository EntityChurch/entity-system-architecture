# PROPOSAL — a kept version keeps every byte it names, and a config delete names its prefix

**Proposes:** (H-1) a version history's transitive hash closure is live, stated once in `EXTENSION-REVISION` §8.6, and
the undeclared `version_retention_window` removed from every document that cites it; (H-2) `system/revision/config-params`
gains `prefix`, the address a `delete` names; (H-3) `fetch-entities` serves the bytes delivered into a prefix, so a share
has a road to the bytes and not only to the records; (H-4) ⛔ **a security ruling** — a version binds only content
delivered into the prefix, so a hash a reference names is never satisfied from bytes held for another reason; (H-5) a
configured prefix auto-versions in whatever namespace it names, and a tracked root is stored by its absolute prefix; (H-6)
§6.1's required excludes are paths in the local namespace, and a config covers them only as the runtime's own matcher reads
its patterns, in the prefix's frame; (H-7) `pull` declares its params, and `pull` and `merge` take a per-call
`deletion_resolution` beside the per-call `strategy`, so a caller that holds a prefix's rule can apply it to one merge
without writing a peer-wide config.
**Retargeted 2026-11-25: this draft now folds as `EXTENSION-REVISION` 3.18.** Landed 3.17 is a different revision (§9.2, the history gate). Wherever the corpus says *REVISION 3.17* and an H-item, it means this draft.
**Status:** DRAFT 4 — 2026-11-11 (DRAFT 1 — 2026-11-06; DRAFT 2 adds H-5; DRAFT 3 adds H-6; DRAFT 4 adds H-7; amended 2026-11-19 with H-8; amended 2026-11-20 with H-9 to H-12, from an application host's three findings and one gap of ours; **amended 2026-11-21 (§3f): H-10 withdrawn and replaced, H-11 and H-12 sharpened, H-13 added**). **Amended 2026-11-25 (§3h): H-3 and H-4 rewritten on core §6.8 and the binding-admission proposal, partial holding, and a `keep` selector on `pull`; DRAFT for review.** **Amended 2026-11-26 (§3i): §3h.2–§3h.5 withdrawn and replaced. A byte is reached by a named hop, each prefix keeps a record of the bytes it holds, records bind before bytes, and the selector is evaluated against the head; DRAFT for review, not for build.** **§3i withdrawn 2026-11-26 (`APP-CONVENTION-FILES` Amendment 10): a folder's bytes travel by `app/files` `get-request`, which the hosts built. §3h.2–§3h.5 stay withdrawn. H-3 and H-4 stay not ready, and both they and §3i are inputs to a later design round, not build.** **H-5 to H-13 are ready to build.** **H-1 and H-2 are ready to build. H-3 and H-4 are NOT**: their delivery rule (§2.2)
did not survive an independent review, which found that the binding primitives it rests on can bind a hash nobody
supplied (§2.3); that floor is now its own proposal, `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`. Build H-1 and H-2. Do not build §2.2 as written.
**Target:** `EXTENSION-REVISION` §4.4.4, §4.4.5, §4.4.7, §4.4.8, §4.4.9, §4.4.12, §4.4.15, §4.4.16, §4.4.17, §6.6, §7.3,
§6.1, §8.6, new §8.6a, §11.2 (3.17 → 3.18) · `EXTENSION-REVISION` §4.4.4 `merge-params`, §4.4.8 (new `pull-params`), §5.1, §11.2 *Cascade degradation* (H-7) · `EXTENSION-REVISION` §2.4, §4.4.17 V2 and its worked example, §6.1 *Reentrancy*, §11 (H-6) · `GUIDE-REVISION` §2 (config examples) · `GUIDE-REVISION-AUTO-VERSION` §2 and its per-app examples (H-6) · `EXTENSION-TREE` §3.4.1, §3.4.1a (H-5) · `EXTENSION-TRANSACTION` §3 (`normalize_prefix_key`, H-5) · `EXTENSION-CONTENT` §6.6 items 2–3 · `GUIDE-GC` header, §1, §2.1 categories 5 and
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
**Terms:** prefix frame — paths written relative to a configured prefix, as `exclude` patterns and `glob_match`'s subject are (§2.4, H-6)
**Terms:** foreign prefix — a configured prefix in another peer's namespace (H-5)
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
| **H-5** | auto-version matches a configured prefix in any namespace, sync-delivered writes included; a tracked root's storage key is derived from the **absolute** prefix; `normalize_prefix_key` is defined | A replica's versions are its local view; a path is absolute at every layer | implementations that skip a foreign prefix, and every implementation's storage key for a peer-relative prefix |
| **H-6** | §6.1's required excludes name subtrees of the local namespace; a config covers one only when `glob_match` on the prefix-relative subject excludes every path under it; the shorthand and every example are restated in the prefix's frame | A validator that reads a pattern in a different frame from the runtime validates a config the runtime does not run | every implementation's validator under `/`; any whose version-root builder and validator disagree |
| **H-7** | `pull` declares `system/revision/pull-params` (the fetch fields plus `strategy` and `deletion_resolution`, both optional) and forwards both to its `merge`; `merge-params` gains `deletion_resolution`; a per-call value outranks the whole §5.1 cascade for that one merge, and is validated by §2.3's rejection contract at call time | A rule a caller holds for one prefix must be applicable to that prefix's merge alone; a peer-wide config is the wrong scope for it | every implementation: no kernel measured forwards a per-call `strategy` from `pull` today |
| **H-8** | `keep-both` merges field by field first, keeps both only where a field the caller names conflicts, gives the path to the side ranked first by a per-call **order field**, and keeps the file's extension in the kept copy's name | Two devices that resolve one collision must compute one result (§7.2), and a person's newer change should keep the name | every seat that implements `keep-both` |
| **H-9** | The conflict entity names which of its two sides is the caller's (`caller_side`), and §2.2 stops saying the caller's document stays at the path | A record a person reads must say which side is theirs; the merge's sides are ordered for convergence, not for the reader | every seat that writes `system/revision/conflict` |
| **H-10** | ~~A merge version names its open paths (`unsettled`)~~ **withdrawn 2026-11-21 (§3f.1)**: it broke §7.2 convergence and contradicted H-11. **Replaced (§3f.2):** a peer that fast-forwards over a merge of its own head records its own conflict, with `caller_side`, and mints nothing | The follower must be told its edit lost; a version claims root and parents, nothing about settledness | every seat that fast-forwards; **ready to build** |
| **H-11** ⛔ | A transcription (`merge`, `pull`, `cherry-pick`, `revert`, push-integrate) is one act and records one version: it applies with auto-version suppressed for its own prefix, and head advances once, after the apply | Intermediate versions assert deletions nobody made, and two-way sync carries them to the other peer (data loss). They also cost Θ(N²) | every seat that implements auto-version |
| **H-12** | `pull` continues `fetch` while `has_more`, passing a **`frontier`** set (§3f.4) | An operation that reads one page of a paginated answer reads a truncated history as the whole | every seat that implements `pull` |
| **H-13** | An operation that serves no principal and is not the peer's own act binds nothing and refuses before its first write (§3f.5) | No ambient authority: a trigger that lost its principal is not a writer | every seat with an in-process road into `merge` |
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

## §3a H-5 — a prefix versions where it points, and a tracked root is keyed by its absolute prefix

### 3a.1 The defect

Two implementations read one configured prefix two ways. Given `/{other}/data/`, one auto-versions writes that sync
delivers into its copy of `other`'s namespace; the other stores the prefix and never fires. And `EXTENSION-TREE` §3.4.1
derives a tracked root's storage path by stripping slashes from the prefix **as written**, so a peer-relative
`{X}/data/` (which means `/{self}/{X}/data/`) and an absolute `/{X}/data/` land at the same `system/tree/root/{X}/data`.
`normalize_prefix_key`, which `EXTENSION-REVISION` §4.4.17 and `EXTENSION-TRANSACTION` §3 call, is defined nowhere.

### 3a.2 What the text already says

Searched: this corpus (`specs/`, `guides/`, proposals, the design register), the pre-split archive, the paper notes.
- `EXTENSION-REVISION` §8.7.2 lists **"Single foreign namespace `/{peerD}/` — tracks local view of one peer's data"** as a
  recommended scope, with its head in the tracking peer's own namespace; §6.1 has *every tree write to a matching path*
  produce a version; `GUIDE-REVISION-AUTO-VERSION` §7 includes *writes from other peers arriving via sync*.
- §8.7.3 states what two independent lineages for one namespace cost: one graft merge.
- The archive review that produced §8.7 says it directly: *peers can independently version their local copies of another
  peer's data — that's a local decision.*

So firing is the text; not firing has none.

### 3a.3 The rule

1. **A configured prefix matches writes to its absolute paths, in whatever namespace it names, by any road — a local
   write and a sync-delivered write alike `[MUST]`** (§6.1). An implementation that accepts a foreign prefix and never
   versions under it is non-conformant; one that will not version a foreign prefix refuses the config.
2. **A replica's versions are its own view.** Its head is in its own namespace (§8.7.2), so it never writes the owner's
   head. A version entry carries only `root` and `parents`, so **equal hashes still mean the same state and lineage**,
   and §7.2's *same hash ⇒ converged* stands. A replica whose lineage differs from the owner's merges once (§8.7.3);
   following the owner's DAG instead is §6.3's fetch and merge.
3. **A tracked root is keyed by its absolute prefix `[MUST]`.** `EXTENSION-TREE` §3.4.1 step 1 becomes: *resolve `prefix` to
   absolute (`ENTITY-CORE-PROTOCOL` §5.4), then strip the leading and trailing `/`*. The table's peer-relative rows become
   `"project/"` → `"{self}/project"` → `system/tree/root/{self}/project`. **`normalize_prefix_key(prefix)` is defined as
   this canonical form `P`**, in §3.4.1, and the other documents cite it.
4. **A prefix that does not end with `/` is refused where it is configured** (`400 invalid_params`), as §3.4.1a already
   requires, so `/{p}` and `/{p}/` never both name a tracked root.
5. **The self-guard covers `system/tree/root` itself**: §3.4.1a's *"skip events at paths matching `system/tree/root/*`"*
   becomes *"at `system/tree/root` and every path under it"*, so `/`'s own root write does not re-trigger it.

**Not ruled here:** whether a prefix may be auto-versioned and DAG-followed (§6.3) at once — `revision:merge`'s own tree
writes would then be versioned on top of the owner's — is an open question for the next draft.

### 3a.4 Conformance requirements

| id | requirement | satisfaction mode |
|---|---|---|
| `REV-FOREIGN-PREFIX-FIRES` | a config on `/{other}/data/`; a write that sync delivers under it produces a version whose head is at the tracking peer's own `system/revision/{H}/head` | wire-observable, two peers |
| `TREE-ROOT-KEY-ABSOLUTE` | tracking `project/` stores its root at `system/tree/root/{self}/project`; tracking `/{X}/data/` and `{X}/data/` store two roots | wire-observable, one peer |
| `TREE-PREFIX-SLASH` | a tracking or revision config whose prefix does not end with `/` answers `400 invalid_params` | wire-observable, one peer |

## §3b H-6 — the required excludes are local paths, checked in the prefix's frame

### 3b.1 The defect

§2.4 defines `exclude` patterns as **relative to `prefix`**, and `glob_match`'s subject is the prefix-relative path. §6.1
then lists the required excludes as literal patterns (`system/revision/*`, `system/tree/root/*`,
`system/tree/tracking-config/*`, `system/history/*`, `system/clock/*`) and gives `"/"` as its example of a prefix that needs
them. They cannot be read in both frames at once. Under `/`, a local history write at `/{local}/system/history/x` has the
subject `{local}/system/history/x`, so `system/history/*` matches nothing, and neither does §6.1's RECOMMENDED shorthand
`system/*`. Every address is absolute and begins with a peer id, so nothing is ever bound at `/system/…`.

Found in three independent implementations, in three shapes:
- a validator that demands the literal list for a prefix of `system/` accepts a config whose runtime excludes nothing,
  and refuses the correctly framed `history/*`;
- a prefix inside a required subtree (`system/history/sub/`) encompasses no listed pattern, so it is never checked;
- under `/`, a validator accepts `system/*` and a write under `/{local}/system/history/` is versioned (measured); in
  another implementation the validator and the version-root builder read the patterns in different frames (read from source).

The guides repeat the shorthand where it does nothing. `prefix: "your-app/"` with `exclude: ["system/*"]  # covers all engine-owned paths`
excludes `your-app/system/…`, and an application prefix never encompasses engine paths, as §6.1 itself says.

### 3b.2 The rule

1. **The required set is five subtrees of the local namespace `[MUST]`:** `/{local}/system/revision/`,
   `/{local}/system/tree/root/`, `/{local}/system/tree/tracking-config/`, `/{local}/system/history/`,
   `/{local}/system/clock/`. They are the paths the auto-versioning peer's own engine writes. A prefix in another namespace
   encompasses none of them and needs no required exclude (H-5's foreign prefix included).
2. **A config covers a required subtree `r` when every path under both `r` and the prefix is excluded, by §2.4's
   `glob_match` on the prefix-relative subject `[MUST]`.** That is the matcher and subject the runtime uses. The
   validator does not compare strings with a list. Under the closed grammar this reduces to:
   - **the prefix is at or above `r`:** let `rel` be `r` relative to the prefix. `r` is covered by `*`, or by
     `<literal>/*` where `rel` starts with `<literal>/`. When the prefix *is* `r`, `rel` is empty and only `*` covers it.
   - **the prefix is inside `r`:** only `*` covers it.
   - Forms 3 and 4 never cover a subtree.
   A config with `auto_version: true` that leaves an encompassed `r` uncovered is refused, **§4.4.17 V2,
   `400 config/missing-required-exclude`**, unchanged.
3. **One reading, both engines `[MUST]`.** Every computation that emits or validates a version — the config
   validator, `compute_versioned_bindings` and the auto-version dispatch — applies `exclude` with the same subject.
   A config the validator accepted is the config the runtime runs.
4. **The shorthand is restated in the prefix's frame.** §6.1's RECOMMENDED shorthand becomes *the local `system/`
   subtree, in the prefix's frame*: `system/*` for a prefix of `/{local}/`, and `{local}/system/*` for `/`.
   §6.1's list keeps its five entries, written as the absolute subtrees of item 1, followed by one worked row per frame:

   | prefix | covering exclude for `/{local}/system/history/` |
   |---|---|
   | `/` | `{local}/system/history/*`, `{local}/system/*` or `{local}/*` |
   | `/{local}/` | `system/history/*` or `system/*` |
   | `/{local}/system/` | `history/*` |
   | `/{local}/system/history/sub/` | `*` |

   The grammar has no segment wildcard, so the engine state of *other* namespaces under `/` is not one pattern. Excluding
   it stays a SHOULD, written as one `{peer}/system/*` per namespace.
5. **Every example states its frame.** The §4.4.17 worked example and the guide configs on application prefixes
   (`project/`, `your-app/`, `docs/{doc_id}/`, `projects/{name}/`, `audit/`) drop `system/*` and its comment, since §6.1
   already calls such a prefix *self-excluding by construction*. `GUIDE-REVISION-AUTO-VERSION`'s starter config says it
   in one line. A universal-tree example, where one is given, uses `{local}/system/*`.

### 3b.3 Conformance requirements

| id | requirement | satisfaction mode |
|---|---|---|
| `REV-REQEXCL-UNIVERSAL` | prefix `/` with `exclude: ["system/*"]` and `auto_version: true` answers `400 config/missing-required-exclude`; with `["{local}/system/*"]` it is accepted, and a `put` at `/{local}/system/history/x` does not advance the head | wire-observable, one peer |
| `REV-REQEXCL-PREFIX-FRAME` | prefix `system/` with the five excludes in its frame (`revision/*`, `tree/root/*`, `tree/tracking-config/*`, `history/*`, `clock/*`) is accepted; the same five written root-framed (`system/history/*` …) are refused | wire-observable, one peer |
| `REV-REQEXCL-INSIDE` | prefix `system/history/sub/` without `*` is refused; with `["*"]` it is accepted | wire-observable, one peer |
| `REV-REQEXCL-FOREIGN` | prefix `/{other}/` with no exclude is accepted | wire-observable, one peer |

`REV-REQEXCL-*` is hash-determining for the same reason §2.4's matcher is: the excluded set decides the version `root`.

## §3c H-7 — a merge rule for one call: `pull` declares its params, and the delete half is per-call too

### 3c.1 The defect

**`pull` reads a field its params type does not declare.** §4.4.8's pseudocode passes `strategy: params.data.strategy`
to its `merge`, but `pull` takes `system/revision/fetch-params` (§4.4.6), which has no `strategy`. Read at source in two independent
implementations, neither forwards one: each builds its `merge` params from the prefix and the fetched head only. A caller
can override the strategy of a `merge` and cannot override the strategy of a `pull`.

**And the override has only half a rule.** §2.3 makes a merge rule two values: `strategy` for edit against edit, and
`deletion_resolution` for delete against edit. `merge-params` carries the first only. §11.2 says the per-call `strategy`
*"takes precedence over the cascade"*; there is no per-call form of the second at all.

**Why it matters.** An application convention that carries a rule on the subject itself (`APP-CONVENTION-FILES` F-13: a
folder's rule is on its folder record) has to apply that rule to that subject's merge. The only road today is a
`merge-config` (§4.4.18), and §4.4.18 is GLOBAL: its `pattern` matches trie-relative paths under every prefix. Measured by
a host building F-13: it writes a match-all config, pulls, and deletes it. While the config exists it governs every merge
on the peer, and any more specific config outranks it under §5.1, so the subject's rule loses to a pattern
that names a file type.

### 3c.2 From first principles

A rule that belongs to a subject has one home, the subject. A peer-wide config is a second, persistent home that has to
be kept equal to the first and is the wrong scope while it exists. **A per-call value has no state and no scope beyond
the call**, which is exactly the scope of the rule. So the substrate offers the per-call form for both halves, and
declares the params that carry it. Prefix-scoped merge configs are not added: they would be the second home.

### 3c.3 The change `[MUST]`

1. **§4.4.8 declares `pull-params`:**

   ```
   system/revision/pull-params := {
     fields: {
       ; every field of system/revision/fetch-params (§4.4.6), with the same meaning
       strategy:            {type_ref: "primitive/string", optional: true}
       deletion_resolution: {type_ref: "primitive/string", optional: true}
     }
   }
   ```

   `handle_pull` passes both to its `merge`, unchanged. A value absent on `pull` is absent on the `merge`.
2. **`merge-params` gains `deletion_resolution`** (`primitive/string`, optional).
3. **Precedence.** A per-call `strategy` decides every edit-against-edit path of that merge, and a per-call
   `deletion_resolution` every delete-against-edit path, above every step of §5.1's cascade. A half absent on the call
   is resolved by the cascade as today. The values are read for that merge only and are never written.
4. **Validation at call time.** A per-call `deletion_resolution` of `keep-both` or `lww`, or any value outside §2.3's
   tables, answers `400 invalid_strategy` before anything is fetched or merged — the rejection §2.3 pins at
   config-write time, at the moment a per-call value is written. A per-call `strategy` outside §2.3's table answers the
   same.
5. **§11.2's *Cascade degradation* paragraph** names both per-call fields, and the requirements table adds *Accept
   per-call `strategy` and `deletion_resolution` on `pull` and `merge`* (MUST).

### 3c.4 Conformance requirements

| id | requirement | satisfaction mode |
|---|---|---|
| `REV-PULL-PER-CALL-RULE` | with a match-all `merge-config` of `deletion_resolution: preserve-on-conflict`, a `pull` carrying `deletion_resolution: deletion-wins` resolves a delete-against-edit as a delete; the next `pull` without it keeps the edit | wire-observable, two peers |
| `REV-PER-CALL-OUTRANKS-PATH` | a `path` config on `*.md` with `strategy: manual`; a `merge` carrying `strategy: three-way` merges a non-conflicting `.md` change cleanly | wire-observable, one peer |
| `REV-PER-CALL-REJECTS` | `pull` or `merge` with `deletion_resolution: keep-both` answers `400 invalid_strategy` and moves no head | wire-observable, one peer |
| `REV-COMMIT-MARKS-DELETE` | *(an existing MUST, §6.1 Amendment 2; the cell is declared here because two kernels each missed one half)* unbind a tracked path and call `commit`: the new version binds it to the deletion marker. Unbind under `auto_version`: the same | wire-observable, one peer, both roads |

`REV-COMMIT-MARKS-DELETE` changes no text. Each half was missing in one kernel: the explicit `commit` road in one, the
auto-version road in the other. A peer pulling from either sees a successful merge that keeps a file the other side
deleted, and nothing fails.

## §3d H-8 — `keep-both`: three-way first, a declared order, and a name that keeps the extension

### 3d.1 The defect

Three things in REVISION §2.3's `keep-both` go wrong when a host builds a convention on it. All three were found
building `APP-CONVENTION-FILES` DRAFT 6, whose default is `keep-both`.
- **Which side keeps the path is a coin flip.** Under the `deterministic` merge order, *local* and *remote* are
  assigned by comparing the heads' hashes (§2.3, *KeepBoth path naming*). So the change that keeps the path is chosen by
  byte order. On a one-way share, one ordering converges after one round. The other leaves the reader's stale edit at
  the path, and each later owner version arrives as a new kept copy. Binding by *the merging peer's own* side instead
  would give each device a different winner, and two devices merging each other's heads would not converge.
- **A collision that changed no bytes yields two copies of one file.** `keep-both` keeps both sides without trying a
  merge. Two records that differ only in a declared field, such as a corrected media type, become two bindings naming
  the same content.
- **The kept copy loses its extension.** `{path}.keep-both-{hex8}` turns `notes.txt` into a name no file manager opens
  as text.

### 3d.2 From first principles

§7.2's promise (the same inputs give the same version) needs an order that every device computes alike. **The hash
order is one such order, but not the only one.** A field that the entity's writer declared, and that every replica carries
unchanged, is another, and it can rank the newer change first. Which field that is depends on the type, so the caller
names it, as H-7's per-call road already lets a caller name the strategy.

**Trying three-way first takes nothing away from `keep-both`.** Where three-way merges cleanly, there were not two
versions to keep.

### 3d.3 The change `[MUST]`

1. **§2.3, `keep-both`'s row**, replaced: *"Merge the two entities field by field as `three-way` does. Where that
   leaves a conflict on a field named in `keep_both_fields` (default: every field), bind one side at the path and
   the other beside it. Which side keeps the path is decided by `keep_both_order` when given, and otherwise by the
   deterministic order (§2.4)."*
2. **`merge-params` and `pull-params` gain** `keep_both_fields` (`array_of: primitive/string`, optional) and
   `keep_both_order` (`primitive/string`, optional, a field name). Both are per-call, like H-7's, and are never
   written.
3. **`keep_both_order`.** The entity whose `data` carries the greater unsigned value in that field keeps the path. When
   either side lacks the field, or the values are equal, the deterministic order decides. A value that is not a
   `primitive/uint` is treated as absent.
4. **The kept copy's name** is `{stem}.keep-both-{hex8}{ext}`, where `{ext}` is the last segment's final `.`-suffix,
   if it has one, and `{stem}` is the rest of the segment. `hex8` is as today, from the entity that does not keep the
   path. A segment with no `.`, or one whose only `.` is its first character, keeps today's form.
5. **§11.2's requirements table** names the two fields (MUST accept them).

`APP-CONVENTION-FILES` (Amendment 1 to DRAFT 6) passes `keep_both_fields: ["content"]` and
`keep_both_order: "modified_at"`.

### 3d.4 Conformance requirements

| id | requirement | satisfaction mode |
|---|---|---|
| `REV-KEEP-BOTH-ORDER` | two records colliding on `content`, the later `modified_at` on the side the hash order ranks second; `merge` with `keep_both_order: "modified_at"` binds the later one at the path; without it, the hash order's | wire-observable, one peer, both orders |
| `REV-KEEP-BOTH-THREE-WAY-FIRST` | two records with equal `content` differing in different fields; `keep-both` with `keep_both_fields: ["content"]` binds one merged record and no kept copy | wire-observable, one peer |
| `REV-KEEP-BOTH-NAME` | `notes.txt` kept as `notes.keep-both-{hex8}.txt`; `.profile` kept as `.profile.keep-both-{hex8}`; `Makefile` as `Makefile.keep-both-{hex8}` | wire-observable, one peer |
| `REV-KEEP-BOTH-CONVERGES` | two peers each merging the other's pre-merge head under the same per-call fields produce one version hash | wire-observable, two peers |

## §3e H-9 to H-12 — whose side a conflict is, an open conflict travels as open, one act is one version, and `pull` reads every page

**Intake:** four findings from an application host building two-way folder sync (`APP-CONVENTION-FILES` F-11) on a
kernel that follows this text, measured with two peers. H-12 is a gap of our own found while answering them.

### 3e.1 H-9 — the conflict entity names the caller's side `[MUST]`

- *The defect.* §2.2 says `local` is *"what's currently visible at the path"* and that *"the entity at the original
  path remains the local version — the document never disappears."* But §4.4.4 orders the two sides before it records
  the conflict, and under the `deterministic` order (§2.4) the side at the path is the one whose version hash sorts
  first. Measured: in 4 of 8 rounds the merging peer's own edit was replaced at the path by the other peer's. A host
  that reads `local` as *mine* shows the sides swapped, and its *keep mine* keeps the other person's version.
- *Why the order stays.* Two peers that merge the same heads must reach one version (§7.2), so the sides are ordered
  by something both compute alike. The conflict entity is peer-local: §2.2 says it is *"NOT included in version snapshots and
  … NOT synced to other peers."* So naming the caller's side on it changes no version hash.
- *The change.* `system/revision/conflict` gains `caller_side: {type_ref: "primitive/string"}`, one of `local` or
  `remote`: which of the two ordered sides is the head of the peer that ran the merge. **`local` is restated as *the
  side bound at the path*.** §2.2's two sentences become: *"The entity at the path is the `local` side, which is the
  caller's side only when `caller_side` is `local`. Both sides stay reachable: the other through `remote` and through
  history."*
- *Check* `REV-CONFLICT-CALLER-SIDE`: both orders of one two-sided edit. In each, `caller_side` names the merging
  peer's own entity. Wire-observable, one peer.

### 3e.2 H-10 — an open conflict travels as open (for review)

- *The defect.* A follower that fast-forwards onto a merge version with an open conflict takes the entity at the path
  as settled. The conflict entity is peer-local, so the follower is never told. Measured: the follower's own edit was
  gone from its tip within 18 s, and history was the only place it survived.
- *The change.* A merge version that leaves conflicts open carries `unsettled: [* tree-path]`, the prefix-relative
  paths with an open conflict, sorted bytewise. It is part of the version, so every peer that takes it knows. **A peer
  that takes a version carrying `unsettled`:**
  - binds every other path as usual;
  - at each unsettled path it holds a different entity of its own, keeps that entity and records a conflict of its
    own (§2.2), with `remote` naming the version's entity;
  - never presents an unsettled path as settled.

  Resolving the conflict produces a new version without the path in `unsettled`.
- *Scope.* Under `APP-CONVENTION-FILES` DRAFT 6's default (`keep-both`), a folder never holds an open conflict. H-10
  reaches folders a person set to another rule, and every non-file prefix.
- *Why for review and not for build.* It adds a field to the version entity and a rule to fast-forward. Both are
  cross-peer, so they want a second seat's read before they are built. The application host's provisional
  share-record field (`unsettled: true`) is what this replaces, and it retires at the fold.

### 3e.3 H-11 ⛔ — one act is one version `[MUST]`

- *The defect, in the text as written.* §4.4.4 advances head to `V_merge` and then applies the N merged paths one write
  at a time. Under auto-version each write mints a version, and §6.1's deletion-marker emission compares it with its
  parent, which already binds all N paths. So **intermediate `V_i` binds the N−i paths not yet applied to the deletion
  marker.** Since v3.1 a marker is an explicit delete, not an absence, so *Nested-prefix coordination*'s *"NOT
  data-corrupting"* does not cover it. If an apply stops at `V_k` on a store that persists each write, the next
  three-way merge reads those markers as the person's deletions, and two-way sync carries them to the other peer. The
  cost is Θ(N) per write and Θ(N²) per merge: 1000 files took 16 s natively and froze a browser tab for about 20 s.
- *From first principles.* A version is a claim about the tree that a writer made. The intermediates are artifacts of
  the order of apply, and no writer made them. A transcription moves the tree from one version to another, and the
  only versions it produces are the ones it names.
- *The change.*
  1. **`merge`, the `pull` that wraps it, `cherry-pick`, `revert` and push-integrate apply their bindings with
     auto-version suppressed for their own prefix**, inside the per-prefix serialization §6.1 already requires. §6.1's
     *"each matching tree write MUST produce a version entry"* gains the carve-out: *"…except a write made by a
     transcription of this prefix, which the transcription's own version records."*
  2. **Head, and the active branch, advance once, after the last binding lands.** §4.4.4's *"advance head BEFORE
     applying bindings"* and its orphan rationale are removed: without intermediates there is nothing to orphan. The
     *Transient head-vs-tree inconsistency* paragraph and the *"disable auto-version during the merge"* workaround are
     removed with it.
  3. **A transcription that does not finish is completed or rolled back before the peer serves the prefix**
     (`SYSTEM-COMPOSITION` §6.7.4.1). It is never captured as a version. Where the store offers an atomic batch, the
     apply SHOULD be one batch. Otherwise the transcription records the version it is applying before it starts, at
     `system/revision/{H}/applying`, and removes it when head advances. A peer that finds it at start completes the
     apply: re-applying a version's bindings is idempotent.
  4. **Other writers during the apply** are serialized behind it (§6.1). Their writes are captured by the next
     auto-version emit, as the version-transcription invariant already says.
- *Not in H-11:* `checkout`. §4.4.12's *"a new descendant of `target_version`"* is auto-version's doing too, and
  whether `checkout` moves head to the target itself changes its meaning. Carried, to be ruled on its own.
- *Checks.* `REV-ONE-ACT-ONE-VERSION`: a `pull` of N new paths into an empty copy under auto-version. Head advances
  once, to a version whose root equals the tracked root, and no version between the old head and it binds a deletion
  marker. `REV-APPLY-RECOVERS`: a kill partway through the apply on a persisting store. After restart and before the
  first answer, head equals the version applied, or the old head with the tree restored. Two peers, wire-observable.

### 3e.4 H-12 — `pull` reads every page `[MUST]`

`fetch-result` carries `has_more` (§4.4.6), but `pull`'s pseudocode (§4.4.8) calls `fetch` once. A pull whose history
spans more than one page then merges against a truncated history. **The change:** `pull` repeats `fetch`, passing the
last version received, while `has_more` is true, and merges only after the last page. *Check* `REV-PULL-PAGES`: a
history longer than one page pulls to the same head as a short one. Wire-observable, two peers.

## §3f Amendment 2026-11-21 — H-10 withdrawn and replaced, H-11 and H-12 sharpened from two builds, and H-13

From two reference kernels' builds of H-9 to H-12, an application host's provisional field, and one implementer's
question about an operation that serves nobody. **Every item below is one a seat raised after building**, and each
answer is checked against the landed text first.

### 3f.1 ⛔ H-10's `unsettled` field is withdrawn

**It breaks the convergence §7.2 rests on.** A version has two fields, root and parents, both deterministic, and
*"same merge inputs produce the same version hash."* `unsettled` depends on the merge rule, and since H-7 the rule is
chosen per call. Peer A merges two versions under `three-way` and leaves path *p* open, so *p* carries the side the
deterministic order picks. Peer B merges the same pair under a rule that settles *p* to that same side. **The two
peers then hold the same root and the same parents, but different version hashes**: the second round §7.2 says no
longer happens, in exactly the case where the trees agree.

**It puts one peer's working state into a content-addressed object**, which §2.2 keeps out on purpose: *"Conflicts are
peer-local … NOT included in version snapshots."* Every writer (commit, auto-version, cherry-pick) would then have to
carry the field forward from local state, and a writer that forgets settles the path silently.

**It contradicts H-11.** `REV-ONE-ACT-ONE-VERSION` requires the head's root to equal the tracked root after a
transcription. H-10's *"keeps that entity"* leaves them different on purpose, so the next auto-version emit mints a
version asserting the follower's side, and the two peers pass it back and forth.

**And its premise was wrong.** A version makes no claim about whether a path is settled. It says root and parents.
The measured defect is narrower: **the follower is never told that its own edit lost.**

### 3f.2 H-10, replaced — the follower records its own conflict `[MUST]`

> **A peer that fast-forwards over a merge version naming the peer's own previous head as a parent classifies that
> merge's paths three-way under its own merge configuration, and records a conflict (§2.2) at each path it classifies
> as conflicted, with `caller_side` naming its own previous head's side (H-9). It changes no binding and mints no
> version.** When a later fast-forward rebinds a path holding such a conflict, by a version that is not a merge
> leaving that path conflicted, the conflict is settled by that version and removed.

§2.2's *"it gets the merged snapshot … but not the conflict entities"* gains *"…and records its own, per §4.4.4's
fast-forward rule."* **No wire change**, so H-10 moves from *for review* to **ready to build**. The application host's
provisional share-record field retires with it. **Left to the builds, and not over-specified here:** the trigger when
the merge lies deeper in the fast-forward span than its tip.

*Check* `REV-FF-RECORDS-OWN-CONFLICT`, two peers. The follower's edit is reachable through its conflict entity. Its
tip equals the merge version, and no version is minted.

### 3f.3 H-11, sharpened — what the `applying` record carries, and what a replay may bind

Item 3 already says an unfinished transcription is completed **before the peer serves the prefix**. **Completing it
at the next REVISION operation or emit is later than that**: a `system/tree` `get` under the prefix in between reads
a half-applied tree. Item 3 gains:

- **The `applying` record carries the absolute `prefix`, the version being applied, and `from`, the head it replaces
  `[MUST]`.** `{H}` is a hash, so the prefix cannot be recovered from the record's path.
- **Completing an unfinished apply is the peer's own act.** It re-applies bindings that were authorized before the
  apply's first write. It records the peer as their author, and it is never done under a later caller's authority.

Item 4 gains the race it did not name, which exists without a crash:

- **Each binding is conditional, on first apply and on replay `[MUST]`.** Bind path *p* only if *p* still holds the
  value the transcription read from `from`'s trie. Skip it if it already holds the target's value. Otherwise leave the
  live write alone. This is §4.4.4's invariant (1), *"in-flight writes … MUST be preserved,"* extended to every path
  the two versions share. Serializing every `put` behind REVISION instead would make the core tree handler depend on
  an extension.
- **`stale_local_head_retry` is required, not a choice.** §4.4.4's invariant (2) lists cherry-pick and revert and
  requires *"a retry status"*. The spelling is pinned: **`200` with `stale_local_head_retry`**, for every writer it
  lists.

### 3f.4 H-12, sharpened — the cursor is a frontier, not one version

H-12 said `pull` passes *"the last version received."* **`since` is a stop watermark and the walk starts at head, so
that request returns page one again.** A single version is not enough either: a page boundary in a history with
merges cuts several branches. So:

- **`fetch-params` gains `frontier`** (an array of `system/hash`, optional). **The walk begins AT each listed version,
  inclusive, instead of the head, and still stops at `since`.** Each must be a version of the prefix's history, or the
  answer is `404 version_not_found`, as not held. `start_at` is not reused, because `log`'s `start_at` already means
  something else (§4.4.2's 0.8.2 note removed exactly that collision).
- **`has_more` is true exactly when a version reachable from the walk's start, and not at or behind `since`, was not
  returned.**
- **`pull` repeats `fetch` with `frontier` set to the parents named by received versions that are neither received
  nor in the local history, while `has_more` holds.** §0's row (*"until the merge base is reachable"*) and §3e.4
  (*"while `has_more`"*) now say one thing: this.
- **A page cap is not a code.** A bounded number of pages answered with an invented error is a limit two peers set
  differently, so it is a divergence. Once the cursor lands, the doubling and the cap go.

### 3f.5 H-13 — an operation that serves nobody binds nothing `[MUST]`

> **A revision operation that serves no principal and is not the peer's own act has no authority for its binding
> writes. It refuses `403 capability_denied` before its first write, and binds nothing. The handler's own grant
> never authorizes a binding write.**

§9.5's table makes every binding write *"Caller capability"*. Core §6.8 gives three authorities and none fits:
- there is no principal for row 1 (core §6.3: *"an absent authority has no grants — fail closed"*);
- row 2 is the handler's own grant, which §9.5 keeps to `system/revision/*`;
- row 3 is the peer's own act, and the operation is not one.

**The security property is that there is no ambient authority.** A trigger that lost its principal (a timer, a
notification, a continuation) must not become a writer. **The one legitimate road, completing an unfinished apply, is
the peer's own act**, under 3f.3. What marks an act as the peer's own is the core's to state, and it goes to the
core proposal that defines own acts.


## §3g Amendment 2026-11-22 — what building §3f found: the walk's lower bound, pull's own cursor, and which conflict a fast-forward settles

From one reference kernel's build of §3f (G-21b-3, -4, -7, -8). **Each answer is read off text already here.** Two
are corrections to this proposal, and none adds a road.

### 3g.1 *Behind `since`* is every ancestor of `since`, by any parent `[MUST]`

§3f.4's *"not at or behind `since`"* means **`since` and every version reachable from it through any parent**. A walk
that skips only `since` itself returns the ancestors of `since` that a merge reaches through its other branch, and
those are versions the caller said it holds. The returned set is *reachable from the walk's start, and not reachable
from `since`*, which is the one reading under which `has_more` (§3f.4) is exact. *Check* `REV-FETCH-SINCE-MERGE`: a
history with a merge whose second parent descends from `since`'s ancestor returns none of `since`'s ancestors.

### 3g.2 `pull-params` carries every `fetch-params` field except `frontier`

H-7's *"every field of `system/revision/fetch-params`"* was written before §3f.4 added `frontier`. **`frontier` is the
cursor `pull` drives itself** (§3f.4, third bullet), recomputed from the versions it has received, so a caller has
nothing to put in it. `pull-params`' comment reads *"every field of `system/revision/fetch-params` (§4.4.6) except
`frontier`, with the same meaning."* An interrupted `pull` does not resume from a caller's cursor: it starts again,
because an incomplete transfer keeps nothing it received (`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`
§15.1).

**A page count is not this proposal's to bound.** How many pages a puller asks for is the puller's own act and its
own resource policy, the same as how much it stores. A remote can lengthen a `pull` only by serving versions the
puller does not hold, which is what a long history is. A puller that stops has refused nothing. It has stopped, and
a stopped `pull` writes no reference.

### 3g.3 A fast-forward that rebinds a path settles any conflict recorded there

§3f.2's second sentence says *"such a conflict"*, meaning one a follower recorded. **The rule is about the path, so it
reads *"a conflict"*.** A fast-forward descends from the head that recorded the conflict, so its version was made
by someone who held that conflict's head and chose a value. That is a settlement whoever recorded the conflict. The
trigger stays at the fast-forward's **tip**. The deeper-in-span case is still left to the builds, as §3f.2 says.

### 3g.4 Names the text owes

- **The `applying` record's type is `system/revision/applying`** `[MUST]`. It is bound in the tree and readable under
  a grant, so two peers naming it differently is a cross-peer difference.
- **A liveness end's `{reason}` is the code the failed delivery-time check answers.** No new names. Where the
  issuance record is not held, that is core `-K` K2's `capability_denied`; where a read fails, `storage_error`.
- **`revert`'s unheld parent answers `404 version_not_found`.** A parent is a version, and the one-answer-per-object
  table (A-67 §14.1) names one code for a version. `parent_not_found` retires at the fold.


**H-3** replaces one validation with a delivery index. **H-4** is the item expected to change behaviour in every
implementation, because skipping a fetch for a held hash is the natural optimisation. It adds one refusal and widens
`push`. **H-1** needs no wire change. An implementation that runs a collector makes it follow hash references, as §1.3
states, and one with no collector already conforms. **H-2** adds one optional field to one params type and a delete-side validation table. **H-6** changes a validator and, in an implementation whose engines disagree, a version-root builder. It moves version hashes only for a config under `/` or inside a required subtree. **H-7** declares one params type, adds one
field to another, and forwards two values from `pull` to `merge`; it moves no hash and no stored record.
Implementations SHOULD build from this draft (proposal → build → validated → fold). The fold lands every item as
`EXTENSION-REVISION` 3.17 and carries the `EXTENSION-CONTENT` and `GUIDE-GC` sentences in the same commit.

## §3h Amendment 2026-11-25 — H-3 and H-4 rewritten on the core's admission rule, and a `pull` chooses which closure members it keeps

⚠ **§3h.2 to §3h.5 are withdrawn and replaced by §3i (2026-11-26).** §3h.1 stands. The text below is kept as the record.

**Why now.** A folder's records travel by `pull`, and its bytes have no REVISION road: §4.4.7 step 3 admits trie
members only, so a blob a record names is refused. Every host therefore builds its own byte leg, and each builds it
differently. This amendment closes that here, beside H-1, H-3 and H-4, rather than in a second proposal. **H-1 is
unchanged**, and it is the version-retention half of the same need.

### 3h.1 What §2.3 waited for has landed, in part

§2.3 held H-3 and H-4 until binding admission had its own rule. The core half has landed: `ENTITY-CORE-PROTOCOL`
§6.8 (0.8.3.35) says *"a hash the request names is authority to nothing"*, and *"any other hash inside an entity
admits nothing by itself"*. Structure admits only the hops whose admission was guaranteed when they were written,
*"as the history's extension states."* The extension rows of
`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` are for build: `EXTENSION-TREE` §5.4,
`resolve`, and the CONTENT chunk hop. **So H-3 and H-4 rest on that proposal, which is a dependency, and are rewritten
here on its rule. §2.2's own list of roads is withdrawn.**

### 3h.2 H-3, rewritten — `fetch-entities` serves a version's closure, as far as it was delivered `[MUST]`

- **Delivered into the prefix** means the binding-admission rule held when the member entered this prefix. Its bytes
  were **supplied** with the write or the fetch that brought it, or the party that **supplied the version** could
  already read them under this peer's grants to that party. The second road is judged against the supplier, never
  against whoever runs the operation (§2.3 item 2). A record bound without its bytes delivers the record and never the
  content it names.
- **§4.4.7 step 3 becomes:** each requested hash MUST be a member of the closure (§8.6) of the `snapshot` named, and
  MUST be delivered into the prefix. Where §9.3 scopes the caller to a view, the check is against the view's prefix.
  **This is H-1's closure stated by the history's extension, which is what core §6.8 asks for.** REVISION finds blobs
  and chunks through declared `system/hash` fields, and never through an application type.
- **`fetch-entities` stays REVISION's own road.** It serves the closure under the versions grant, so the §7.1 sentence
  *"no content handler dependency"* stays true and is not amended. It takes CONTENT's transfer **discipline** by
  reference and not its handler: `EXTENSION-CONTENT` §4.2's frame-budget MUST (*"as many as fit"*, the rest
  reported), and its chunk rules. A chunk larger than the frame budget is refused under the chunk-size proposal's domain
  rule (C1), never answered as *retry later*.
- **The result splits `missing` in two.** `not_held` means this peer does not hold the member delivered into this
  prefix, so do not retry here. `deferred` means held but not sent within this response's frame budget, so ask again.
  One word with two meanings at two layers (REVISION *"GC'd"*, CONTENT *"retry later"*) cannot be retried correctly.

### 3h.3 H-4, amended — partial holding: what a `pull` binds, and what it keeps `[MUST]`

H-4 as written makes every closure member mandatory before a version binds. **That contradicts a device's choice of
which bytes it keeps** (FILES F-14), and the rule does not need it. The security property H-4 protects is that
**nothing undelivered is served or treated as held**. That property holds as long as a member nobody fetched is simply
not held.

- **Always fetched before binding:** the trie, and every entity a trie bucket names: the records.
- **Fetched as `keep` admits:** every other closure member, meaning blobs and then their chunks. A blob is **kept**
  only when every chunk it names is delivered; a blob with a missing chunk is not kept, and nothing of it is served
  (the CONTENT chunk-hop row of the binding-admission proposal).
- **A member `keep` excludes is not fetched, not held, and not served.** The record naming it binds anyway. Bytes this
  peer holds for another prefix do **not** become delivered here because a record names them. That is H-4's original
  rule, and it is unchanged.
- **H-1 retains what is held.** A partial holder retains the members it keeps. A member it never kept is reported
  **not kept here**. The phrase *not recoverable* is reserved for a member the selector admitted that could not be
  delivered.
- `409 entities_not_delivered` remains for a record, trie node or admitted member that the supplier cannot deliver.

### 3h.4 `keep` — a closed, stable selector on `pull-params`

`pull-params` (H-7) gains one optional field. **Absent means `all`**, which is the behaviour of a single-device
history:

```
system/revision/keep-selector := {
  fields: {
    mode:     {type_ref: "primitive/string"}                  ; "all" | "none" | "match"
    include:  {type_ref: "array_of", element: "primitive/string", optional: true}  ; §2.4 glob_match, relative to prefix
    exclude:  {type_ref: "array_of", element: "primitive/string", optional: true}  ; §2.4 glob_match, relative to prefix
    max_size: {type_ref: "primitive/uint", optional: true}     ; a blob's declared total_size (EXTENSION-CONTENT §2.1)
  }
}
```

- **The selector is evaluated against the incoming version's records, never against local state.** A member reached
  from the record at path `p` is admitted when `mode` is `all`; or when `mode` is `match`, `p` matches some `include`
  (none given means every path), `p` matches no `exclude`, and the blob's `total_size` ≤ `max_size` when it is given.
  **`none` is *records only*.** No term reads what this peer holds. *A selector over its own holdings flip-flops*:
  a file kept because it is absent is then present, and dropped because it is present. Known systems refuse such
  terms for this reason.
- **The selector is a per-call value and is never stored by REVISION.** Whoever calls `pull` owns the choice (F-14).
  A standing caller is the follow, in DATA-EXCHANGE revision 6, so the rule that REVISION manages no
  synchronization (§6.3) still holds.
- **Bounds.** The number of `include` plus `exclude` patterns is a finite declared bound (core §4.10's contract;
  recommended default 64). Above it, `400 invalid_params`, before anything is fetched. An unknown `mode` is the same.
- **§2.4's `glob_match` scoping clause (item 3) widens** from three fields to five: `include` and `exclude` of
  `keep-selector` are added. *The clause enumerates its fields, so the enumeration is where the rule lives, and it has to name every field.*

### 3h.5 Conformance requirements

| id | requirement |
|---|---|
| KS-1 | a `pull` with no `keep` fetches every closure member, and `fetch-entities` serves a blob and its chunks to a caller holding the versions grant |
| KS-2 | `keep: none` binds the records; no blob is fetched; `fetch-entities` at this peer answers each blob `not_held` |
| KS-3 | `match` with `exclude: ["*.iso"]` keeps everything except the `.iso` blobs; changing local holdings between two pulls does not change what the selector admits |
| KS-4 | a record naming a hash this peer holds for another prefix, `keep` admitting it, and the supplier unable to deliver it → the member is not served from this prefix (H-4's original row) |
| KS-5 | a blob with one chunk undelivered is not kept: `fetch-entities` answers the blob `not_held` |
| KS-6 | a `fetch-entities` request whose members exceed the frame budget is answered with `deferred` for the rest, and the frame limit is respected |
| KS-7 | a selector over the declared pattern bound is `400 invalid_params`, and nothing is fetched |

**Status of this amendment:** DRAFT, for review by implementers before it is for build. **Version:** H-3, H-4 and
§3h fold with this proposal as `EXTENSION-REVISION` 3.18.

## §3i Amendment 2026-11-26 — §3h's byte road withdrawn and replaced: a byte is reached by a named hop, a prefix records what it holds, and records bind before bytes

⚠ **Withdrawn 2026-11-26 by `APP-CONVENTION-FILES` Amendment 10.** Kept as the record and as input to a later design round.

**Why.** Implementers reviewed §3h and found four defects. Each one by itself stops the road from being built:

- **A closure found through declared `system/hash` fields is too blunt to serve from.** It cannot tell a byte reference
  from an identifier: a granter or a prior record version is also a `system/hash`. It needs the responder to hold every
  application's schema, so two peers holding different type sets compute two closures for one version. The sentence
  also contradicts itself, because a field's declaration lives in the application type it says is never read.
- **"Delivered into the prefix" has no record behind it.** It describes a condition at the moment a member entered the
  prefix, and no implementation records that condition. Serving by reachability instead fails KS-2 and KS-4.
- **Mixed holding deadlocks.** §3h.3's last bullet answers `409` for an admitted member the supplier cannot deliver. A
  device that keeps everything, pulling from one that keeps some, then cannot bind the version at all.
- **The selector does not work as written.** `max_size` reads a size declared inside the very blob the selector decides
  whether to fetch, and that size is the sender's claim. A selector evaluated against the *incoming* records fetches
  nothing on widening, because an up-to-date pull has no incoming records. Narrowing is not specified.

**H-1 is unchanged.** Retention through declared `system/hash` fields errs toward retaining more, which is the safe
direction, and H-1 already suspends collection when a type cannot be resolved. **This amendment replaces §3h.2, §3h.3,
§3h.4 and §3h.5. §3h.1 stands.**

**Why bytes may ride REVISION.** The pre-split design kept content bytes off the version handler and gave them to the
domain handler that owns the data, *with its own capability model*. Its reason was that the content handler serves any
hash it holds, so authority attached to a hash and not to the data naming it. §3i.1 meets that reason directly. The
authority checked is the caller's read on a **path**; the record at that path has to name the hash; and the hash has to
be held for this prefix. A hash that the caller cannot reach through a record it may read is not served. The one input
specific to a domain, which fields carry bytes, is a parameter. The domain handler's own road stays where a convention
defines one, and serves a reader that browses without keeping a copy.

### 3i.1 A byte is requested by a named hop `[MUST]`

`fetch-entities` accepts, beside a bare trie or record hash (§4.4.7 as it stands), two **hop** forms:

```
system/revision/byte-hop := {
  fields: {
    snapshot: {type_ref: "system/hash"}                    ; a version this prefix serves
    path:     {type_ref: "system/tree/path"}               ; the record that names the bytes
    field:    {type_ref: "primitive/string"}               ; a top-level key of that record
    blob:     {type_ref: "system/hash", optional: true}    ; present when `hash` is a chunk of this blob
    hash:     {type_ref: "system/hash"}                    ; the member requested
  }
}
```

The responder serves `hash` only if all four of these hold:

1. **the caller reads `path`** under §9.3. Where the caller is scoped to a view, the check is against the view;
2. **the record bound at `path` in `snapshot` has the key `field`**, and its value equals the blob hash: `hash` itself,
   or `blob` when `blob` is present. This is a lookup in a CBOR map. **No schema is read and no application type is
   resolved**;
3. when `blob` is present: **`blob` is a `system/content/blob` whose `chunks[]` names `hash`**;
4. **`hash` is in this prefix's kept set** (§3i.2).

A hop that fails any check is answered `not_held`. **The chunk hop names the path, not only the blob.** A request
naming only a blob would let a caller whose view is scoped below the prefix reach the chunks of any blob the prefix
holds.

`pull-params` gains **`content_fields`**, the list of top-level record keys whose values are blob hashes. A convention
supplies it (for a folder, `["content"]`). **Absent means none**, and the pull then brings records only. REVISION reads
no application type. The §7.1 sentence *"no content handler dependency"* stays true.

### 3i.2 Each versioned prefix keeps a record of the bytes it holds `[MUST]`

A peer keeps, per versioned prefix, a **kept set**: the hashes of blobs and chunks it holds **for that prefix**. It is
local, durable, and never on the wire.

- **Only an act that supplies bytes writes an entry:** a local write into the prefix, a `pull` that received the bytes
  and verified them by hash, or a `push` whose `included` carried them. A record naming a hash is never such an act.
- **A blob enters only when every chunk it names is held for the prefix.** A blob with a missing chunk is not kept,
  and nothing of it is served.
- **Nothing in this version removes an entry.** Eviction, and the copy-count floor that must arrive with it, are not
  specified here (§3i.6).
- **This is the record that H-4's "delivered" describes.** Bytes held for another prefix are not in this prefix's
  kept set, so they are not served from it, and KS-4 holds by construction.

### 3i.3 Records bind first; bytes follow, from any source that holds them `[MUST]`

- **A `pull` binds the trie and the records exactly as before**, and nothing about a byte member changes whether a
  version binds. `409 entities_not_delivered` remains for a trie node or a record only.
- **Then the byte phase.** The pull computes the members its selector admits (§3i.4) minus the kept set, and requests
  each one by hop. A member it does not obtain is **absent**, with a reason. That is never an error of the pull.
- **A byte may come from any peer holding it under the same checks.** Every responder applies §3i.1 against its own
  grants and kept set, and the bytes verify by hash. So a caller may ask any source it reads for the prefix, not only
  the one that supplied the version.

### 3i.4 `keep` — a closed selector, evaluated against the head on every pull `[MUST]`

```
system/revision/keep-selector := {
  fields: {
    mode:    {type_ref: "primitive/string"}                                       ; "all" | "none" | "match"
    include: {type_ref: "array_of", element: "primitive/string", optional: true}  ; §2.4 glob_match, relative to prefix
    exclude: {type_ref: "array_of", element: "primitive/string", optional: true}  ; §2.4 glob_match, relative to prefix
  }
}
```

- **Absent means `all`.** `none` is *records only*. Under `match`, the bytes named by the record at path `p` are
  admitted when `p` matches some `include` (none given means every path) and matches no `exclude`.
- **Admission reads paths, never holdings.** A selector over its own holdings flip-flops: a file kept because it is
  absent is then present, and dropped because it is present. **The work of a pull reads holdings:** it is the
  admitted set minus the kept set.
- **The selector is evaluated against the records of the head the pull ends on, every time**, and not against the
  records the pull happened to receive. So **widening takes effect on the next pull** with no change at the source.
- **Narrowing stops further fetches and evicts nothing.**
- **The selector is a per-call value, and REVISION never stores it.** Whoever calls `pull` owns the choice. REVISION
  manages no synchronization (§6.3).
- **Bounds.** The number of `include` plus `exclude` patterns is a finite declared bound (core §4.10; recommended
  default 64). Above it, or with an unknown `mode`, the answer is `400 invalid_params`, before anything is fetched.
  **There is no size term in this version.** The size a blob declares is its sender's claim. A receiver that bounds
  what it accepts counts the bytes it **received**.
- **§2.4's `glob_match` scoping clause (item 3) widens** from three fields to five: `include` and `exclude` of
  `keep-selector`.

### 3i.5 A response is bounded, and says why a member is not in it `[MUST]`

A `fetch-entities` response fits the frame budget (`EXTENSION-CONTENT` §4.2's *"as many as fit"*), and it carries
**at least one member or a refusal**, never only deferrals. Each member it does not carry gets exactly one answer:

| answer | means | the caller |
|---|---|---|
| `not_held` | not in this prefix's kept set, or a hop check failed | does not ask this peer again in this pull |
| `deferred` | held, and did not fit this response | asks again in this pull |
| `pending` | admitted at this peer and not yet fetched by it | may ask another source, or this one later |

An entity larger than the frame budget is refused under the chunk-size proposal's domain rule (C1), and is never
answered `deferred`.

### 3i.6 Not in this version, named so nobody assumes it was considered

- **Eviction, and the last copy.** Nothing here drops held bytes, and the device that wrote a file holds it. A file is
  lost only when its writing device is lost while every other device's selector excludes it. A copy-count floor
  arrives with eviction, as a count that is a property of the data and not of one peer.
- **A size term** in the selector.

### 3i.7 Conformance requirements

| id | requirement |
|---|---|
| KS-1 | a `pull` with no `keep` and `content_fields: ["content"]` fetches every blob and chunk; `fetch-entities` serves them by hop to a caller holding the versions grant |
| KS-2 | `keep: none`: the records bind and no blob is fetched. A hop to this peer for any blob answers `not_held` |
| KS-3 | `match` with `exclude: ["*.iso"]` keeps everything except the `.iso` blobs; changing local holdings between two pulls does not change what is admitted |
| KS-4 | a record naming a hash this peer holds for another prefix → a hop for it from this prefix answers `not_held` |
| KS-5 | a blob with one chunk undelivered is not kept: a hop for it answers `not_held`, and so does a hop for any of its chunks |
| KS-6 | members exceeding the frame budget: the response respects the frame, carries at least one member, and marks the rest `deferred` |
| KS-7 | a selector over the declared pattern bound is `400 invalid_params`, and nothing is fetched |
| KS-8 | **widening:** `keep: none` to convergence, then `keep: all` with no change at the source → the next pull fetches every blob |
| KS-9 | **mixed holding:** A keeps all, B keeps `match` excluding one path, C keeps all. C pulls from B, then from A → the version binds at once, and the excluded path's blob arrives from A |
| KS-10 | **the hop check:** a hop whose `path` the caller cannot read, whose record does not carry `field` equal to the blob, or whose chunk is not in the named blob's `chunks[]` → `not_held` in each case |
| KS-11 | **a view below the prefix:** a caller scoped to `docs/` requests a chunk of a blob named only under `private/` → `not_held` |

**Status of this amendment:** DRAFT, **for review, not for build.** It is an input to moving folder sync into the peer, which waits for review against the byte road that implementations have built and measured (`app/files` `get-request`).
**Version:** H-3, H-4 and §3i fold with this proposal as `EXTENSION-REVISION` 3.18.
