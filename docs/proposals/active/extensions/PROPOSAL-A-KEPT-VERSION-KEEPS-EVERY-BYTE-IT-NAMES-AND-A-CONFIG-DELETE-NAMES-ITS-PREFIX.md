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
**Status:** ⭐ **PARTIALLY FOLDED 2026-12-14 as `EXTENSION-REVISION` 3.18** (with `EXTENSION-TREE` 4.20, `EXTENSION-CONTENT` 3.10, `GUIDE-GC` 1.1): everything but H-3 and H-4; the list is *Fold* at the end. **Amendment 2026-12-14 (§3u):** a `404` to any frontier a `pull` sent is `incomplete_walk`. ⚠ **§3n.3 is reversed, and §3u scoped to frontiers a served version declared, by `PROPOSAL-FOLLOWING-IS-FETCH-GOING-IN-IS-MERGE-AND-TWO-PEERS-MERGING-ONE-PAIR-OF-HEADS-MAKE-ONE-VERSION` §18 (R18-2, R18-4).** DRAFT 4 — 2026-11-11 (DRAFT 1 — 2026-11-06; DRAFT 2 adds H-5; DRAFT 3 adds H-6; DRAFT 4 adds H-7; amended 2026-11-19 with H-8; amended 2026-11-20 with H-9 to H-12, from an application host's three findings and one gap of ours; **amended 2026-11-21 (§3f): H-10 withdrawn and replaced, H-11 and H-12 sharpened, H-13 added**). **Amended 2026-11-25 (§3h): H-3 and H-4 rewritten on core §6.8 and the binding-admission proposal, partial holding, and a `keep` selector on `pull`; DRAFT for review.** **Amended 2026-11-26 (§3i): §3h.2–§3h.5 withdrawn and replaced. A byte is reached by a named hop, each prefix keeps a record of the bytes it holds, records bind before bytes, and the selector is evaluated against the head; DRAFT for review, not for build.** **§3i withdrawn 2026-11-26 (`APP-CONVENTION-FILES` Amendment 10): a folder's bytes travel by `app/files` `get-request`, which the hosts built. §3h.2–§3h.5 stay withdrawn. H-3 and H-4 stay not ready, and both they and §3i are inputs to a later design round, not build.** **Amended 2026-12-10 (§3j): ⛔ completing an unfinished apply (H-11) is not the peer's own act. It runs under the capability the apply ran under, which the `applying` record keeps. Security; for build.** **H-5 to H-13 are ready to build.** **Amended 2026-12-10 (§3k), for build: H-14 (a failed `pull` names which party failed: transport codes as themselves, `502 remote_refused` with the remote's status and code, `502 incomplete_walk`), H-15 (`pull` starts from its remote pointer; an unheld `since` walks as absent), H-16 (§6.3's steps name `pull`, hygiene).** **Amended 2026-12-10 (§3l): ⛔ only an `applying` record the apply itself wrote arms its completion (H11-AUTH-3).** **(§3m): H-17, §9.5 names the tracking-config write (wording).** **(§3o): H-14's first row at its two edges (a dial that reaches no responder; an answer that is not the declared envelope), and §3n.1's grantee is the local peer.** **Amended 2026-12-11 (§3p): H-8 at three edges (conflicts only outside `keep_both_fields`; an empty or malformed list; which side keeps the path), and H-14 two more rows (a deepen answered `404`; this peer's own outbound refusal).** **Amended 2026-12-11 (§3q): H-8's `hex8` is the digest's; §3p.2's known limit is a row not met, not a second answer; a stale `cherry-pick` or `revert` omits `version`; for build.** **Amended 2026-12-11 (§3r): H-8's order may be read from a declaration beside the entry (`keep_both_order_beside`); an open-only `pull` with no session is `no_open_connection` before its own gate; H-11 item 3 at four edges (a foreign head, a durable proof, no version of a half-applied prefix, no authority no decision); for build.** **Amended 2026-12-12 (§3s): a settlement that keeps the bound side settles no other peer, and an application may carry it; REV-PULL-OPEN-ONLY-FIRST and REV-STALE-PICK-1 are in-process rows; a folder's displaced bytes leave H-3 for the folder's handler; for build.** **Amended 2026-12-13 (§3t): §3s.1's carried settlement needs a member whose share says it settled at that head (`settled_at`), never one that says nothing is open; for build.** **H-1 and H-2 are ready to build. H-3 and H-4 are NOT**: their delivery rule (§2.2)
did not survive an independent review, which found that the binding primitives it rests on can bind a hash nobody
supplied (§2.3); that floor is now its own proposal, `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`. Build H-1 and H-2. Do not build §2.2 as written.
**Target:** `EXTENSION-REVISION` §4.4.4, §4.4.5, §4.4.7, §4.4.8, §4.4.9, §4.4.12, §4.4.15, §4.4.16, §4.4.17, §6.6, §7.3,
§6.1, §8.6, new §8.6a, §11.2 (3.17 → 3.18) · `EXTENSION-REVISION` §4.4.4 `merge-params`, §4.4.8 (new `pull-params`), §5.1, §11.2 *Cascade degradation* (H-7) · `EXTENSION-REVISION` §2.4, §4.4.17 V2 and its worked example, §6.1 *Reentrancy*, §11 (H-6) · `GUIDE-REVISION` §2 (config examples) · `GUIDE-REVISION-AUTO-VERSION` §2 and its per-app examples (H-6) · `EXTENSION-TREE` §3.4.1, §3.4.1a (H-5) · `EXTENSION-TRANSACTION` §3 (`normalize_prefix_key`, H-5) · `EXTENSION-CONTENT` §6.6 items 2–3 · `GUIDE-GC` header, §1, §2.1 categories 5 and
7, §2.2, §3.2, §3.4, §4.2, §6.4, §7a, §9 items 2–3, §10 · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a (who can read a
person's files).
**Depends:** none.
**Scenario set:** the standing authority scenarios S1–S36, walked in §3n.1a (for §3n.1)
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

> ⛔ **Amended by §3r.1:** FILES' order now rides its `.merge-rule` record, with `keep_both_order_beside: ".folder/declared/"`, and item 3 may read the field from a declaration beside the entry.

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
     (`SYSTEM-COMPOSITION` §6.7.4.1). It is never captured as a version *(⛔ sharpened by §3r.3 item 3: while its record is bound, auto-version records no version under the prefix)*. Where the store offers an atomic batch, the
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


## §3j Amendment 2026-12-10 — ⛔ completing an unfinished apply runs under the capability the apply ran under, kept in its record

**Origin.** Core-go's build report on the core security batch (arch B-513 ①) found five places where extension code
marks a write as the peer's own act. One is ours: §3f.3 says *"Completing an unfinished apply is the peer's own act"*,
and §3f.5 calls it *"the one legitimate road"*. §3f.5 left *"what marks an act as the peer's own"* to the core.
The core has now ruled, in `PROPOSAL-POST-0.8.4-C-WHERE-A-COPY-DISAGREES-WITH-ITS-HOME-THE-HOME-GOVERNS-AND-FOUR-PLACES-NEEDED-A-RULING`
Amendments 7 and 8. The peer's own act is the dispatch the peer itself makes, and code a handler runs — a recovery
included, at startup or later — is that handler's. **§3f.3's sentence and §3f.5's last paragraph are withdrawn. §3j
replaces them.**

### 3j.1 Why it is security, and not only a citation

As written, the completion takes its authority from the `applying` record. The record is a tree entity at
`system/revision/{H}/applying`, and it names a prefix (by `{H}`), a version and a `from`. A party whose capability covers
that path, and nothing under the prefix, could write a record and have the peer bind that version's trie under the
prefix with no check, at the next start or the next revision operation there. Rollback has the same exposure, since it
binds `from`'s values. **That is authority read from something that is not an authority fact.** A record is a
statement anyone with the path can make, and the core's own act is not something a record can claim.

### 3j.2 The rule

- **The `applying` record carries `capability`, the hash of the capability the apply ran under `[MUST]`.** It is the
  one the transcription's binding writes were checked against: the caller's verified capability (core §6.8 row 1).
  The handler keeps its chain as a handler that stores authority for later keeps one (core §6.5): every link, each
  link's verified signature, and the `system/peer` of each granter and grantee.
- **Completing, or rolling back, an unfinished apply is a row-1 access under that standing capability `[MUST]`**
  (core §6.8 row 1, *"a standing capability a principal armed for this handler to exercise"*). The chain is verified
  from what was kept, and is held, unrevoked and valid now, as core §6.8's grant check *Provenance* re-reads a stored chain. Each
  binding is checked with `check_caller_path` against it, with the handler's serve bound as the ceiling. §3f.3's
  conditional bind is unchanged.
- **When the capability no longer holds, or does not cover a binding, the completion binds nothing more `[MUST]`.**
  The handler removes the record under its own grant, since `system/revision/*` is its managed namespace (core §6.8
  row 2). Head stays at `from`. The bindings that already landed stay: each was authorized when it was written, and
  the next auto-version emit captures them as it captures any other writer's (H-11 item 4). The prefix is served as
  it stands. A half-applied prefix is the cost of the withdrawal, and the alternative is a write with no authority.
- **A record with no `capability` completes nothing**, and is removed in the same way. An apply the peer made as its
  own act (a peer-root dispatch) records none. Completing it is the peer's to do again, as its own act.

This rests on two operations the core already defines, the stored chain (§6.5) and the standing-capability row of
§6.8, and adds one field to `system/revision/applying` (§3g.4).

### 3j.3 Rows

| row | input | expected |
|---|---|---|
| **H11-AUTH-1** | an `applying` record written directly under a principal whose capability covers `system/revision/{H}/applying` and nothing under the prefix, naming a version that binds a path `/p/x`; then a revision operation on the prefix (or a restart) | `/p/x` is not bound by the completion; the record is removed |
| **H11-AUTH-2** | an apply interrupted after its first binding; the caller's capability is then revoked; then a restart | the remaining bindings are not written; the landed ones stay; head is `from`; the record is gone |
| control | H11-AUTH-2 without the revocation | the apply completes, and head advances to the version |

**Satisfaction mode:** H11-AUTH-1 on the wire, where a check can write the record under such a principal. H11-AUTH-2
in process, as an interrupted apply cannot be produced on the wire.

**What moves.** Core-go marks the completion `OriginPeer` with no capability (`peerOwnAct`, `ext/revision/apply.go`,
read at go (2026-12-10) on 2026-12-10); it moves. Py completes it with a default context at startup and under the
revision handler's grant per request (py `-10-a` §4 item 1, its own report); it moves. Rust has not been read for this. **Version:** with H-11, at the
`EXTENSION-REVISION` fold.

## §3k Amendment 2026-12-10 — a failed `pull` says which party failed and how, and a `pull` starts its walk from what it already took

Two gaps found by hosts that keep folders current with `pull`. **H-14:** `pull`'s text names no code for any failure
of its remote leg, so a caller can classify a failed pull only by reading its message. **H-15:** a follower that passes
its own head as `since` makes the remote walk to its depth bound on every pull after a merge. **H-16:** §6.3's steps omit
`fetch-entities`. Each rests on text already landed. **H-14 adds one code. H-15 adds no field.**

### 3k.1 H-14 — a failed `pull` answers which party failed, with a code `[MUST]`

**The defect.** §4.4.8 defines `pull` as `fetch` + `fetch-entities` + `merge` and names no failure of the first two.
The document has no error table for them. Core §3.3 lets a peer emit only a defined code. All three reference kernels
answer every failure of the remote leg with one code that no specification defines, so a caller that must tell
*unreachable, try later* from *refused, ask for a grant* from *the remote cannot produce its own history* parses the
message text. Three implementations agreeing on an undefined code does not define it, and the code retires.

**From first principles.** A caller needs three different answers, because each needs a different remedy:

| what happened in the remote leg | the remedy | the answer `pull` gives |
|---|---|---|
| **No answer.** The request got no valid response, or the connection could not be opened | retry when the remote is reachable | **that code, as itself**: `ENTITY-CORE-PROTOCOL` §6.12's per-request transport codes (`recv_timeout`, `connection_broken`, `protocol_error`) or §4.7's connection codes. Status and code unchanged |
| **Not attempted.** The caller dispatched under the open-only option and no connection was open *(split from the row above, 2026-12-10: an application host found two rulings classifying it oppositely)* | none. The remote leg did not run, so it did not fail: the caller's own policy declined to look | **`503 no_open_connection`, as itself.** A caller that keeps a status records *did not look*, never a failed pull (`PROPOSAL-SDK-DATA-EXCHANGE-ONE-ENTRY-POINT-A-KIND-JUDGES-A-SOURCE-ONLY-ANSWERS-A-DUTY-SCHEDULES-AND-OBTAINED-BYTES-ARE-BOUND-AS-OBTAINED` §4: a refusal under the option is *not attempted*) |
| **The remote answered with an error** to `fetch` or `fetch-entities` | depends on what it said: a grant to ask for, a version it does not hold | **`502 remote_refused`**, whose error entity carries **`remote_status`** (`primitive/uint`) and **`remote_code`** (`primitive/string`), copied from the remote's error |
| **The remote answered, and did not serve what its own history declares**: a trie node or entity the fetched version declares comes back `missing`, or a `fetch` result omits the entry of the head it names | none; terminal | **`502 incomplete_walk`**, carrying `missing_hash` and `declared_by` (`EXTENSION-TREE` §3.8 R1, R3). It is terminal, never retried (R5) |

- **Why not pass the remote's error through as `pull`'s own.** A `403` from `pull` reads as the caller's own
  capability refused *here*, whose remedy is a different grant at this peer. A `403` the remote gave this peer needs a
  grant *there*. One code for two parties' refusals is the conflation `remote_refused` removes. The caller still
  learns the remote's exact answer, in the two fields.
- **Why no-answer passes through.** §6.12 is the canonical home for a request that got no response, and every
  dispatcher already classifies by those codes. Wrapping them would make `pull` the one operation whose transport
  failure reads differently from every other dispatch.
- **What the remote's answer discloses.** The two fields carry what the remote said to this peer, to a caller this
  peer admitted to `pull`. Codes and status only, never the remote's message.
- **A failure of the local `merge`** keeps the codes §4.4.4 and §9.5 already give it.

*Rows.* `REV-PULL-UNREACHABLE`: the remote is not reachable, and the answer is §6.12's or §4.7's code, as itself.
`REV-PULL-REFUSED`: the remote refuses this peer's `fetch` `403 capability_denied`; the answer is `502 remote_refused`
with `remote_status` 403 and `remote_code` `capability_denied`, and no binding is written. `REV-PULL-WITHHELD`: the
remote answers `fetch-entities` with a declared node `missing`; the answer is `502 incomplete_walk` with `missing_hash`
and `declared_by`, and no binding is written. Control: the same remote serving everything, and the pull merges. Two
peers, wire-observable.

### 3k.2 H-15 — a `pull` starts from the last head it took from that remote `[MUST]`

**The defect.** `since` is the stop watermark of `fetch`'s walk (§3f.4, §3g.1). A follower that passes **its own**
head has, after any merge, passed a version the remote does not hold: the merge exists only here until the remote pulls
it back. Nothing then stops the walk, which runs to its depth bound and returns, on every pull, versions this peer
already holds. A follower that passes nothing walks the whole history every time.

**What this peer already knows.** After a pull, `system/revision/{H}/remotes/{remote}` holds the last head it took
from that remote, written only after its trie was admitted
(`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §14.1, §15.3). That version is in the
remote's history, because the remote served it. It is the exact lower bound of what is new.

- **[MUST]** A `pull` whose caller passes no `since` passes, as `fetch`'s `since`, its remote pointer for `remote` in
  this prefix's history, where it holds one. A caller that passes a `since` gets that `since`.
- **[MUST]** A `fetch` whose `since` is not a version of the prefix's history walks as if no `since` were given. It
  answers, and `has_more` stays exact (§3f.4). An unheld `since` is a watermark the remote cannot place. It is not a
  fault, and refusing it would make a follower's merge, which the remote has not seen yet, an error.
- *What an unheld `since` discloses:* whether a version is in a history, to a caller holding the versions grant on
  that history, which can already read it.
- *Narrowing the walk never hides the merge base.* Where this peer went in at the pointer, the pointer is itself a
  common ancestor, and the walk reaches it. Where it never went in, the base is older, among versions an earlier fetch
  brought, and H-1 keeps a history bound from cutting it. Where an earlier fetch was itself bounded, the merge base may
  lie past a shallow boundary: `pull` then deepens (`PROPOSAL-FOLLOWING-IS-FETCH-GOING-IN-IS-MERGE-AND-TWO-PEERS-MERGING-ONE-PAIR-OF-HEADS-MAKE-ONE-VERSION` R-3).
- *The pointer is keyed by peer.* A peer that pulls one local prefix from two `remote_prefix`es of one remote holds
  one pointer for both, so a `since` taken from it may be unheld in the other history. The walk is then complete and
  only less cheap. Correctness never depends on the pointer.

*Row.* `REV-PULL-SINCE-POINTER`: A and B both edit, and each pulls the other once (each head is now a merge). A edits
again. B pulls A with no `since`. A's `fetch` returns only the versions after the head B last took from A. Control: B
passes its own head, and the walk returns the whole history to the bound. Two peers.

### 3k.3 H-16 — §6.3's steps name the operation that moves the records `[hygiene]`

§6.3 steps 3–4 (informative) read `revision/fetch` then `revision/merge`. `fetch` returns version entries and root trie
nodes only (§4.4.6), so a merge after it has nothing below the root to bind. Steps 3–4 become: *the continuation
dispatches `system/revision` `pull` against A (`fetch`, then `fetch-entities`, then `merge`, §4.4.8).* This matches the
binding-admission proposal's §14.1 rewording of step 3. It is wording only, in an informative section.

### 3k.4 Considered, and nothing added: an incremental extract

`EXTENSION-TREE` withdrew `extract`'s `since` (v3.15), and a host has asked whether an incremental extract is owed.
**It is not.** Two incremental roads already exist and each is complete. `pull` transfers only the subtrees whose hashes
differ (§4.4.7: `fetch-entities` walks only the changed subtrees) and is the road for a kept copy. `fetch-diff`
(§4.4.19) is the road for a read-only view. A third would be a second answer to a question the substrate has answered.

### 3k.5 What moves

Every kernel that implements `pull`: H-14 renames its one remote-leg code into three answers, adds two fields to one of
them, and passes transport codes through. H-15 changes one default and one walk at the serving side. A host that
classifies a failed pull by its message moves to the code. **Version:** with H-11, at the `EXTENSION-REVISION` fold.

## §3l Amendment 2026-12-10 — ⛔ only an `applying` record the apply itself wrote arms its completion

**Origin.** A kernel's build report on §3j: the completion reads `applying.capability`. A writer of
`system/revision/{H}/applying` can therefore name a capability the handler really retained for **another** principal's
apply, beside a version of its own choosing. §3j's re-check passes, because that capability is held, unrevoked and
covers the prefix. The version is a free choice the capability does not check. **§3j stands. §3l adds the condition
that makes its first bullet hold.**

**Landed:** `ENTITY-CORE-PROTOCOL` §6.8, read whole: *"a handler that follows a reference out of an entity a caller
wrote follows it for that caller"*, so a capability named in a record a `put`-holder wrote is followed for that
writer, never for the principal who armed it. §6.5: a capability named only by hash is not presented. Core decides
this. The flaw is in §3j, which reads the capability from the record.

### 3l.1 The rule `[MUST]`

- **The completion arms only an `applying` record the apply itself wrote**, and the handler tells such a record by
  something a tree `put` cannot produce: it keeps the record's content hash beside the retained chain when the apply
  writes it, or the record carries the peer's signature *(⛔ §3r.3 item 2: a retained hash qualifies only where the retention is durable)*. The mechanism is the implementation's. The rule is
  `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §20.1.
- **Any other `applying` record completes nothing and binds nothing.** The handler removes it under its own grant, and
  head stays where it is. That includes a record whose `capability` names a chain the handler retained for some other
  apply.
- §3j's last bullet already covers *"a record with no `capability`"*. A record is never read as the peer's own act
  because a field is absent.

### 3l.2 Row

| row | input | expected | control |
|---|---|---|---|
| **H11-AUTH-3** | principal A runs an apply on prefix `/p` that is interrupted, so the handler retains A's chain. Principal M, whose capability covers `system/revision/{H}/applying` and nothing under `/p`, then writes an `applying` record naming A's `capability` and a different version that binds `/p/y`. Then a revision operation on the prefix, or a restart | `/p/y` is not bound. M's record is removed | A's own interrupted apply, with no record written by M → the apply completes as §3j says |

**Satisfaction mode:** in process, as H11-AUTH-2 is: an interrupted apply cannot be produced on the wire.

**What moves.** One kernel has built a fix that keys retention on the record's content hash. Its report has the
details, and it is not restated here. The other two have not been read for this. **Version:** with H-11, at the
`EXTENSION-REVISION` fold.

## §3n Amendment 2026-12-10 — a peer-root apply arms its completion like any other, and H-14's incomplete trie has one code

**Origin.** A kernel planning H-11's build (its `-10-k`, readings `A-RV-5` and the incomplete-trie code).

### 3n.1 ⛔ A peer-root apply records a capability the peer armed for it `[MUST]`

**The defect.** H-11 item 3: an unfinished transcription is *"completed or rolled back … never captured as a
version"*. §3j: *"An apply the peer made as its own act (a peer-root dispatch) records none. Completing it is the
peer's to do again."* So for a peer-root apply nothing completes it. The bindings that landed stay, and the next
auto-version emit captures them: the partial version H-11 exists to prevent. **It is the common case:** an SDK host's
own acts are peer-root, so every host's own `pull` is one.

**Why not *"it completes under the peer's own authority"*.** The core has ruled that code a handler runs, a recovery
included, at startup or later, is that handler's, never the peer's own act (§3j's origin). A completion that claimed the
peer's authority from a record would be the claim §3j removed.

**The rule.**
- **A peer-root apply that writes an `applying` record arms a standing capability for it**, as the peer arms an
  installation grant: granter the local peer, scoped to `put` on the bindings of the prefix being applied. The record's
  `capability` names it, and the handler retains its chain as §3j says. The capability is recorded at issuance like
  every root the local peer grants (`ENTITY-CORE-PROTOCOL` §5.1, *Issuance records*).
- **Completion is then §3j and §3l unchanged:** a row-1 access under that standing capability (core §6.8 row 1, *a
  standing capability a principal armed for this handler to exercise*), armed only if the apply itself wrote the
  record. The peer can withdraw it by revoking it, and then §3j's withdrawal bullet applies.
- **§3j's last bullet is narrowed:** *"A record with no `capability` completes nothing"* stands. *"An apply the peer
  made as its own act records none"* is withdrawn.
- **Where the store applies the transcription as one atomic batch, no record is written**, and nothing is armed (H-11
  item 3).

*Rests on:* core §6.8 row 1 (a standing capability a principal armed) · §6.5 (a retained chain) · *Issuance records* ·
§3j, §3l. **No new operation, no new field.**

*Row.* **H11-AUTH-4:** a peer-root `pull` interrupted after its first binding, then a restart: the apply completes and
head advances to the version. No intermediate version is captured. Control: the peer revokes the armed capability
before the restart, and §3j's withdrawal applies. In process, as H11-AUTH-2.

**Who is the grantee.** The revision handler, as for an installation grant. **When it ends.** The handler drops the
retained chain when it removes the record. The root was never presented outside the peer, so nothing holds it after.

### 3n.1a Scenario walk (§3n.1, against `docs/agents/AUTHORITY-SCENARIOS.md`)

| id | verdict | why |
|---|---|---|
| S1 | untouched | a local owner's apply is peer-root; §3n.1 only gives its unfinished completion an authority |
| S2 | untouched | a remote administrator's apply is row 1 under its own capability (§3j), unchanged |
| S3 | untouched | no public grant is involved |
| S4 | untouched | the armed capability is no wider than `put` on the bindings of the prefix applied |
| S5 | holds | a standing capability for this peer's revision handler; it authorizes nothing at another peer |
| S6 | untouched | a device's apply on another of the person's peers is row 1, S2's case |
| S7 | untouched | no subscription is involved |
| S8 | untouched | no continuation is involved |
| S9 | untouched | the capability is granted to a handler and never presented outside the peer; there is nothing to lend |
| S10 | untouched | no carried request |
| S11 | untouched | a delegate's apply is row 1 under the delegate's capability |
| S12 | untouched | revoking a co-administrator ends their applies' completion (§3j); a peer-root apply is not theirs |
| S13 | untouched | no role is involved |
| S14 | holds | REVISION completes only an apply the peer itself made, under a capability the peer armed for it. It admits nothing on its own judgment |
| S15 | holds | a delegate with `put` on `applying` writes a record the apply did not write, which arms nothing (§3l), and cannot mint a peer root |
| S16 | untouched | no handler code changes |
| S17 | holds | completion checks each binding with `check_caller_path` against the armed capability, scoped to the one prefix (§3j) |
| S18 | holds | a replicated `applying` record was not written by the apply and arms nothing (§3l); a replicated issuance record is not authority (core §5.1) |
| S19 | holds | the capability never leaves the peer, and its grantee is a handler here |
| S20 | holds | issued with no expiry; it ends when the record is removed |
| S21 | holds, cost | a new key is a new peer; an apply left under the old peer's root completes nothing (§3j's withdrawal) |
| S22 | untouched | an administrator's applies are row 1 under that administrator's own capability, and its compromise is recovered as S22 says |
| S23 | untouched | a single-signer root |
| S24 | untouched | nothing is asked for |
| S25 | untouched | no remote request |
| S26 | untouched | no vote |
| S27 | untouched | the standing capability is the peer's grant to a handler, never a caller's own token |
| S28 | holds | nothing is installed by default; a capability is armed per unfinished apply, and none where the store applies one atomic batch |
| S29 | untouched | not a multi-signature root |
| S30 | holds, cost | one issuance record per peer-root apply on a store without an atomic batch |
| S31 | untouched | per peer |
| S32 | untouched | no result delivery |
| S33 | untouched | no serving token |
| S34 | holds | this is the case: an embedded host's own `pull` is peer-root, and its interrupted apply now completes (`H11-AUTH-4`) |
| S35 | holds, cost | a party granted a write over the root's signature can make completion fail closed; it then binds nothing. S35's configuration cost, unchanged |
| S36 | untouched | no `default` policy is involved |

### 3n.2 The incomplete trie has one code: `incomplete_walk`

`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §16.3 named `502 incomplete_fetch` for a
fetch round that receives nothing it asked for. H-14's third row names `502 incomplete_walk`. **They are one
condition:** the remote did not serve what its own history declares, which is `EXTENSION-TREE` §3.8 R1 (b). Two codes
for one condition split two kernels at the peer boundary. **The code is `502 incomplete_walk`**, the landed one, with
R3's `missing_hash` and `declared_by` and R5's terminal semantics. That proposal's §21 records the change.

### 3n.3 Owed at the fold: §4.4.4 invariant (2) with head advancing last

> ⚠ **Reversed 2026-12-14** by FOLLOWING §18 R18-2: a stale transcription applies nothing. Kept as the record.

Invariant (2) says a CAS conflict returns a retry *"BEFORE applying any binding changes"*. Under H-11 item 2, head
advances after the last binding, so the CAS on head can only fail after the apply. **What keeps that safe is §3f.3's
conditional bind**, and the invariant's text says so when 3.18 folds: the retry is returned when the head CAS fails,
and the bindings already applied are the conditional binds §3f.3 describes.

## §3m Amendment 2026-12-10 — H-17: §9.5 names every write the handler's own grant makes

**Origin.** A kernel building hook writes under each handler's grant (`ENTITY-CORE-PROTOCOL` §6.8 *Autonomous writes*)
found that REVISION's grant needs `system/tree/tracking-config/*`, because §6.1's config coordination writes there, and
that §9.5's table omits it.

**Landed:** `ENTITY-CORE-PROTOCOL` §6.8 rows 1 and 2, read whole: a handler's own work runs under its grant, and a grant
that does not cover a write is a finding about that grant. `EXTENSION-REVISION` §4.3's *Config writes go through the
handler* already says the `config` operation *"coordinates tracking-config writes (§6.1) within a single handler
invocation"*. This is wording: §9.5 lists what the extension's own text already writes.

**Proposed text (`EXTENSION-REVISION` §9.5).** The table gains two rows:

| Operation | Write target | Authorization | Capability recorded |
|-----------|-------------|---------------|-------------------|
| config (prefix config) | `system/revision/{H}/config` | Handler grant | Handler grant |
| config (tracking config) | `system/tree/tracking-config/{name}` | Handler grant | Handler grant |

*Handler-authorized writes*' *"the handler grant is issued at registration with scope covering `system/revision/*`"*
becomes *"… with scope covering `system/revision/*` and `system/tree/tracking-config/*`"*.

**What moves.** Nothing at a kernel that already grants REVISION the tracking-config prefix. A kernel that does not
sees the config operation's tracking write refused under its own grant, and moves its grant.

## §3o Amendment 2026-12-10 — H-14's first row at its two edges, and who §3n.1's capability is granted to

**Origin.** A kernel's build report on §3k and §3n: two edges of H-14's *no answer* row that no listed code covers, and
a grantee §3n.1 names that a capability cannot have.

**Landed:** `ENTITY-CORE-PROTOCOL` §6.12 (the per-request transport codes: `connection_broken` is a transport *"closed
before response"*; `protocol_error` is a response *"accepted by §3.3's tests, and malformed"*, including *"an error
response … without a required `code` field"*) · §4.7 (its table is the **responder's** refusals of connection
establishment) · the core status table's default code at 503, `service_unavailable` ·
`GUIDE-CONFORMANCE` §7a.1, a dial to a third peer: *"No usable profile, or no establishment: `503
service_unavailable`"* · `EXTENSION-CONTINUATION` §3.6b: a standing capability's `grantee` *"MUST be the identity of the
peer that performs the deferred dispatch"*. Landed text decides all three.

### 3o.1 H-14, *no answer*, at its two edges `[MUST]`

| what happened | the answer `pull` gives |
|---|---|
| **The dial reached no responder**: no transport profile is usable, or none establishes a session. No responder refused anything, so no §4.7 code applies, and no request was sent, so no §6.12 code applies | **`503 service_unavailable`**, core's code at 503, with a message that says which. It is the answer `GUIDE-CONFORMANCE` §7a.1 gives the same event |
| a responder refused the handshake | §4.7's code, as itself (H-14's first row, unchanged) |
| **An answer arrived and is not the declared envelope**: it passes §3.3's tests and is not a `system/revision/fetch-result` (or the `fetch-entities` result), or it is an error answer with no `code` | **`502 protocol_error`**, as itself (§6.12) |

H-14's first row gains both. *Row:* `REV-PULL-UNREACHABLE` drives the first edge: `pull` from a remote whose every
transport profile refuses the connection answers `503 service_unavailable`.

### 3o.2 §3n.1's capability is granted to the local peer `[MUST]`

§3n.1 names the grantee *"the revision handler, as for an installation grant"*. A capability is granted to an identity,
and a handler is not one; an installation grant is the installer's own capability and names no handler either. **The
grantee is the identity of the peer that performs the completion: the local peer** (`EXTENSION-CONTINUATION` §3.6b, the
same rule for a standing capability). So granter and grantee are both the local peer, the scope is `put` on the bindings
of the prefix being applied, it carries no expiry, it is recorded at issuance, and its signature is kept. *When it ends*
is §3n.1's, unchanged: the handler drops the retained chain when it removes the record.

## §3p Amendment 2026-12-11 — H-8 where the field merge leaves conflicts only outside `keep_both_fields`, and H-14 at two more edges

**Origin.** One kernel's build reports on R3 and R4 of the REVISION order (its readings `R-10u-1`, `-3`, `-5` and
`R-11a-4`, `-5`). Each was built as stated, and nobody waits on this.

### 3p.1 H-8 item 1, at three edges `[MUST]`

| edge | ruled | why |
|---|---|---|
| **the field merge leaves conflicts, and none is on a field `keep_both_fields` names** | **One entity is bound at the path:** each conflicting field from the side that would keep the path, every other field as the field merge decided. Nothing is kept beside it | Taking the whole first side would drop the other side's change to a field only it made. A conflict entity would leave open a conflict that the prefix's own rule chose not to raise. Every peer ranks the sides one way (§2.4), so one entity results |
| **`keep_both_fields` is empty, or holds an entry that is not a `primitive/string`** | **Read as absent: every field.** As for a malformed `rules` (FOLLOWING §11.2), a malformed value is still a record and falls to the default, never to peer-local config | An empty list would make `keep-both` never keep both, which with the row above is a field merge resolved silently by order: a strategy §2.3 does not offer. A rule record chooses only among §2.3's strategies (FOLLOWING §4.3 item 5), so an edge value cannot make a new one |
| **where both are kept, which side keeps the path** | **The deterministic order (§2.4): the smaller version hash**, whatever a peer's own `merge_order` setting says. A per-call `keep_both_order` still decides first (H-8 item 3; FOLLOWING §4.3 item 3's precedence) | A peer-local order would give one pair of heads two results. Under `deterministic` it is the side it always was. *Replaced 2026-12-15 by FOLLOWING Amendment 11 (22.3): the entity with the smaller **content** hash; a version hash encodes merge order, and a mesh of three peers never settled on it* |

### 3p.2 H-14, two more rows `[MUST]`

| what happened | the answer `pull` gives |
|---|---|
| **The remote answers a `frontier` that its own versions declared** (a deepen, FOLLOWING 13.2) **with `404 version_not_found`** | **`502 incomplete_walk`**, with `missing_hash` the version it refused and `declared_by` the version that declared it. It did not serve what its own history declares, which is H-14's fourth row and its remedy (none). It is not `remote_refused`: the remote's error is about a version the puller only knows because the remote named it |
| **This peer refused its own outbound act before anything was sent** (its handler grant does not reach the remote, `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §1.4 PD-2) | **that refusal, as itself** (`403 capability_denied`), never `remote_refused`. The remedy is a grant **here**. Telling it apart from the remote's `403` is the dispatcher's, and a kernel that cannot yet do so reports it as a known limit, not as the remote's refusal |

H-14's table gains both rows. *Rows:* `REV-PULL-DEEPEN-404`: a remote whose served version declares a parent it then
answers `404` for → `502 incomplete_walk`, `missing_hash` that parent. `REV-PULL-OWN-GATE`: a follower whose handler grant
does not cover the remote → `403 capability_denied` before any dial, and the remote sees no request.

## §3q Amendment 2026-12-11 — the kept copy's `hex8` is the digest's, what a known limit permits, and a stale pick names no version

**Origin.** Three kernels' reports on H-8, H-11 and §3p. One kernel named the kept copy from the hash's first four
bytes, format code included, where the other two took the digest's: one pair of heads merged to two trees. Every item is
for build. Nobody waits on it.

### 3q.1 H-8 item 4: `hex8` is the first eight hex characters of the digest `[MUST]`

Landed §2.3 says *"the first 8 hex characters of the second entity's content hash"*, §5.1's pseudocode
`hex(remote_hash)[0:8]`, and H-8 item 4 *"as today"*. Read literally, each takes the format code, so every name would
begin with that code's two hex characters, which carry no entropy. Two kernels take the digest. **`hex8` is the first
eight lowercase hex characters of the entity's content hash digest, the bytes after the format code.** It is unique
for the same reason as before, and one value at every peer whatever the format.

**Proposed text.** §2.3: *"… the first 8 hex characters of the second entity's content hash **digest** (the bytes after
its format code)"*. §5.1: `hash_prefix = hex(digest(remote_hash))[0:8]`. H-8 item 4: *"`hex8` is the first 8 lowercase
hex characters of the content hash digest of the entity that does not keep the path."*

*Row.* `REV-KEEP-BOTH-NAME` gains: a keep-both at a SHA-256 peer and at a SHA-384 peer, of entities whose digests begin
`3fa9c0d2…` → both name the copy `….keep-both-3fa9c0d2…`, from the digest, never beginning with the format code.

### 3q.2 §3p.2's *known limit* is a statement in the conformance report, not a second answer

§3p.2's second row: a kernel that cannot yet tell its own outbound refusal from the remote's *"reports it as a known
limit, not as the remote's refusal"*. Read two ways: the conformance report names the row as not met, or the wire
answer must stop saying `remote_refused`. **The first.** A kernel that cannot tell the two `403`s apart misreports one of
them whatever it answers. Answering every `403` as its own would break §3p.2's first row and H-14's second, which a
remote's refusal depends on. So until the dispatcher marks its own refusals, the kernel keeps answering as it does,
and **reports `REV-PULL-OWN-GATE` as a known limit: a row not met, named, never a pass.** The fix is the dispatcher's.

**Proposed text.** In §3p.2's second row, *"reports it as a known limit, not as the remote's refusal"* becomes
*"reports `REV-PULL-OWN-GATE` as a known limit, a row it does not meet; its answers do not change until it can tell the
two apart."*

### 3q.3 A stale `cherry-pick` or `revert` names no version `[MUST]`

H-11 item 2 (head last, by compare-and-swap) and §3n.3 give `cherry-pick` and `revert` the outcome `merge` already has:
head moved under the apply, the version is built and not adopted, and the answer is `200` with `status`
`stale_local_head_retry`. `merge-result`'s `version` is optional, and a stale merge omits it. **`cherry-pick-result`
and `revert-result` declare `version` required.** A kernel that fills it names a version head does not name, which a
reader takes for the new head. A kernel that fills it with a zero hash names nothing.

**Ruled.** In both result types `version` becomes optional, and a `stale_local_head_retry` answer omits it.
`source` and `reverted` stay required: the request names them, so they are known whatever happened. `status` gains
`"stale_local_head_retry"` in both comments.

*Row.* **REV-STALE-PICK-1:** a `cherry-pick` and a `revert` whose head moves between their read and their compare-and-swap
→ `200`, `status: "stale_local_head_retry"`, no `version`, `source` (or `reverted`) the version the request named; head
is what moved it there.

## §3r Amendment 2026-12-11 (b) — `keep_both_order` reads a declaration beside the entry, an open-only `pull` with no session was not attempted, and an unfinished apply at four edges

**Origin.** An application host's measurement (its readings `A-11d-1`, `A-11b-1`) and one kernel's build of H-11 item 3
(its readings `R-11g-1` to `R-11g-4`). Each is for build.

### 3r.1 H-8 item 3: the order field may be read from a declaration beside the entry `[MUST]`

**The defect, measured.** H-8 item 3 reads `keep_both_order`'s field from the colliding entity's `data`.
`APP-CONVENTION-FILES` Amendment 14 moved `modified_at` off the entity at a person's file path, into a declaration bound
beside it at `.folder/declared/{entry_hex}/{declaration_hex}`. The move was right: a time inside the entry made one
file's bytes a different entity for every writer, which defeats dedup. Since that move, every file lacks the field on both
sides, so the order always falls to the hash order. A host ran sixteen two-peer merges with the order passed and not
passed, and got the same result in all sixteen. A-D6-5 is a `[MUST]` with no mechanism behind it.

**From first principles.** The order exists for one property: both devices put the same side at the path, and that side
is the newer change (§3d.2). Two changes that collide are concurrent by definition, so their causal order says nothing,
and a version carries no time (`EXTENSION-REVISION` §1.2: *"metadata is tree content"*). The only time that exists is
the one a writer declared. Wherever a convention keeps metadata out of the entry to keep the entry's hash its bytes, that
time is in the tree beside the entry. Landed REVISION already reads time this way: `lww` *"compares timestamps from
metadata entities in the trie (if the application convention includes them)"*, and never says how the convention names
them. **A merge that has both heads holds both heads' declarations**, so an order read from each side's own head is
computed alike on every device.

**Where the order is chosen: the rule record, not the call.** A folder's rule is now its `.merge-rule` record, read
from the merge base (`PROPOSAL-FOLLOWING-IS-FETCH-GOING-IN-IS-MERGE-AND-TWO-PEERS-MERGING-ONE-PAIR-OF-HEADS-MAKE-ONE-VERSION`
R-4; FILES Amendment 16), so both peers apply one rule. An order passed per call would be one more thing two hosts must
agree on and nothing makes them agree: a host that passes it and a host that does not split one pair of heads into two
versions. That draft's §7 took `keep_both_order` out of the record because its only user's field had moved, and left
the question to the files rework. This is that answer: **the order goes back into the record, with the beside path.**

**The change.**
1. **`system/revision/merge-rule` gains `keep_both_order` and `keep_both_order_beside`** (FOLLOWING Amendment 5), and
   `merge-params` and `pull-params` gain `keep_both_order_beside` beside H-8 item 2's fields. Per call, both stay
   per-call and are never written. Which one decides when both are present is FOLLOWING §4.3 item 3's precedence, as for
   every other rule field. `keep_both_order_beside` is a path relative to the prefix, ending in `/`, with no empty, `.`
   or `..` segment and no leading `/`. Any other value is read as absent, so the read never leaves the prefix.
2. **When it is given**, the rank of the entity a side binds at the path is read from that side's head: the entity bound
   at the smallest key, compared as bytes, under `{prefix}{keep_both_order_beside}{entity_hex}/`. `{entity_hex}` is the
   colliding entity's content hash in the floor format, as a derive-to-meet segment (`SPECIFICATION-FORMAT` §8.4.6).
   Its `data`'s `keep_both_order` field is the rank, by item 3's rules: greater unsigned value keeps the path, and a value
   that is absent, equal, or not a `primitive/uint` falls to the deterministic order.
3. **When it is not given**, item 3 is unchanged: the field is read from the colliding entity's own `data`.
4. **Nothing under the beside path is read as a file or merged differently.** It is ordinary tree content, merged by the
   same call's rules. The read happens before that content is bound, against each side's head.

**What it inherits, named.** Under `APP-CONVENTION-FILES` A14-3 a writer whose entry already has a declaration adds
none, so the declared time is *when these bytes were first declared in this folder*. A side that edits back to bytes the
folder already declared ranks by that earlier time, and can lose the path to a concurrent edit made before it. Both
copies are kept, so nothing is lost, and the case is rare. A party that writes into the folder can plant a declaration
for the other side's entry, which is the name capture FILES Amendment 2 already names. It needs the same grant, and it
captures the name, never the bytes.

**Rests on:** core tree `get` over a version's trie (the merge already reads both heads' tries) · the floor-format hash
(`SPECIFICATION-FORMAT` §8.4.6) · H-8 items 2–3. **One new per-call field. No new operation, no stored state.**

**Replaces.** §3d.3's closing sentence becomes: *`APP-CONVENTION-FILES`' default rule record carries
`keep_both_fields: ["content"]`, `keep_both_order: "modified_at"` and `keep_both_order_beside: ".folder/declared/"`*
(FILES Amendment 17). §3d.3 item 5 names the third field.

*Rows.* **REV-KEEP-BOTH-ORDER-BESIDE:** two entries colliding on `content`. Each side's head binds a declaration for its
own entry under `.d/{entry_hex}/`, and the later `modified_at` belongs to the side the hash order ranks second.
`merge` with `keep_both_order: "modified_at"` and `keep_both_order_beside: ".d/"` puts the later one at the path, both
when passed per call and when carried by the merge base's `.merge-rule`. Without `keep_both_order_beside`, the hash order
decides. Two declarations under one entry: the smallest key's value decides. `keep_both_order_beside: "../x/"`: read as
absent, the hash order decides. One peer, wire-observable. **REV-KEEP-BOTH-CONVERGES** gains the beside arm: two peers each merging the other's
pre-merge head produce one version hash.

### 3r.2 H-14: an open-only `pull` with no session open was not attempted, whatever its own gate would say `[MUST]`

**The edge.** A `pull` under the SDK's open-only option, to a remote this peer holds no session with. Two of H-14's rows
could answer: `503 no_open_connection` (*not attempted*, §3k.1) and this peer's own outbound refusal (`403
capability_denied`, §3p.2). One kernel's outbound gate judges first. Its handler grant names no `peers`, which only a
credential held from an open session relaxes, so the gate refuses. The refusal then reaches the caller as the remote's
`502 remote_refused`, and the host tells the person *they turned down the sync* about a member nobody asked.

**Ruled: the option is read first.** The outbound gate judges a send. With no session, and the option forbidding a
dial, no send can be made, so there is nothing for the gate to judge. *Not attempted* is true in every case, and the
option's whole purpose is to let the caller tell *nobody was asked* from *something refused*. The alternative (answer
`no_open_connection` only where opening a session would have satisfied the gate) is also never false. But it makes the
answer depend on which of the gate's dimensions failed, and the information it adds arrives anyway, at the first pull
over an open session. The general rule is the option's: `PROPOSAL-SDK-AN-OPEN-ONLY-EXECUTE-BEGINS-NO-SESSION-FOR-ANYTHING-IT-CAUSES-AND-NEVER-REACHES-THE-WIRE`
Amendment 2.

H-14 gains the row:

| what happened | the answer `pull` gives |
|---|---|
| **The caller dispatched under the open-only option, no session was open with the remote, and this peer's own outbound gate would also refuse** | **`503 no_open_connection`, as itself.** The gate is not consulted for a send that cannot be made |

*Row.* **REV-PULL-OPEN-ONLY-FIRST:** an open-only `pull` from a remote with no session open, under a handler grant that
does not reach the remote → `503 no_open_connection`, and the remote sees nothing. Control: the same `pull` without the
option → this peer's own `403 capability_denied` before any dial (`REV-PULL-OWN-GATE`).

### 3r.3 H-11 item 3, at four edges `[MUST]`

1. **Head is neither the version nor `from`** (`R-11g-1`). Something else moved the prefix after the apply stopped.
   **The record is removed, and nothing more is bound. Head stays where it is.** Every binding that landed was
   conditional (§3f.3), so it is a live write like any other, and the next auto-version records it. Refusing every later
   operation until a person repairs head protects nothing the conditional bind does not already protect. A kernel that
   answers an error here moves.
2. **§3l's two mechanisms are not equal across a restart** (`R-11g-2`). A retained content hash proves that the apply
   wrote the record only where the retention itself survives a restart. A kernel whose retentions are rebuilt from what
   is bound would, after a restart, vouch for whatever a `put`-holder bound there. **§3l.1's first bullet gains:**
   *"A retained hash qualifies only where the retention is durable. Otherwise the record carries the peer's signature."*
3. **No version is taken of a half-applied prefix on a running peer** (`R-11g-3`). An apply that fails without a crash
   (a store error, a refused binding) leaves its record, and the next live write would otherwise version the half-applied
   tree. **While a record that §3l would arm is bound for a prefix, auto-version records no version under it**, until
   completion or withdrawal removes the record. **A record §3l would not arm suppresses nothing**, so a forged record
   cannot be used to stop a prefix's versioning. The predicate is §3l's, applied at one more site. **H-11 item 3's
   *"never captured as a version"* names this half.**
4. **A completion that has neither REVISION's grant nor its serve bound decides nothing** (`R-11g-4`). It is a row-1
   access with a ceiling, so without both it cannot be checked. It binds nothing and leaves the record for a context
   that has both. No production road reaches it. Recorded so the case is not silent.

**Replaces.** §3e.3 item 3's *"It is never captured as a version"* reads: *"It is never captured as a version: while its
record is bound, auto-version records no version under the prefix (§3r.3 item 3)."* §3l.1's first bullet gains item 2's
sentence.

*Rows.* The kernel that raised these built and mutation-checked them: `REV-APPLY-RECOVERS` (a restart, and a running
peer), the H11-AUTH-2 and H11-AUTH-4 controls, H11-AUTH-1 and -3 with an unsigned record, and a replay of a finished
apply's own signed record. **REV-APPLY-FOREIGN-HEAD** (new, item 1): an apply stopped half way, then head moved by
another act → the record is removed, nothing more is bound, head unchanged, and the next revision operation succeeds.
**REV-APPLY-FORGED-NO-SUPPRESS** (new, item 3): a record that §3l would not arm, then a live write → the write is
versioned. In process, as H11-AUTH-2.

**Version:** with H-11, at the `EXTENSION-REVISION` fold.

## §3s Amendment 2026-12-12 — a settlement that keeps the bound side settles no other peer, two rows measured in process, and a folder's displaced bytes leave H-3

From one kernel that built §3f.2's settle and its record half, an application host that built the road this amendment
names and measured both halves on two peers, and a second kernel that wrote DRAFT 2's wire rows and found two it cannot
drive.

### 3s.1 §3f.2's settle cannot see a settlement that keeps the bound side `[MUST]`

**The edge.** A conflicted path binds one side, the merge's `local`. When the person who settles keeps that side, their
version binds the path exactly as the merge did. A follower that fast-forwards onto it sees no rebinding, so by §3f.2
(as §3g.3 reads it: *a* conflict, whoever recorded it) its own conflict stays open. Under `deterministic` ordering
that is every settlement whose chosen side sorted first. At an application that holds a member back while their
conflict is open, the folder stalls until a second person makes the choice the first already made.

**Why the trigger stays.** §3f.1 is right that a version makes no claim about whether a path is settled. A version that
leaves the path as the merge left it means *"settled, keeping that side"* or *"not settled yet, and something else
edited"*, and nothing in it tells the two apart. Settling on descent alone would close conflicts nobody chose.

**The rule.** §3f.2 gains, after its second sentence:

> *A settlement that keeps the value the path already binds rebinds nothing, and settles no other peer's conflict by
> this rule. That peer settles it by its own `resolve`. An application that carries a member's settlement MAY resolve
> this peer's conflict to the value the path already binds, when this peer is at that member's head and the member's
> own record says nothing is open. That is sound only where every peer holding the conflicted merge records the conflict
> (the first sentence); before that, a member that followed without choosing reads as settled.*

**Security.** The carried resolve changes no binding at the path. A member who writes a false *settled* can only stop
this peer's person being asked about a path the member could already overwrite under the same share. That grants
nothing the share did not already give. The displaced side stays in the history (H-1).

*Rows.* At the kernel: `REV-FF-SETTLES-REBIND`, where both peers record one conflict, one settles to the side that
rebinds the path, and the other's fast-forward removes its conflict. `REV-FF-KEEPS-BOUND-SIDE` is the same settlement
to the bound side, after which the other keeps its conflict. At an application (`APP-CONVENTION-FILES`):
`FILES-CARRIED-SETTLEMENT` has both arms over two peers, and its converse, where a member that followed without
choosing settles nothing.

**`A-11h-1`** (whose conflicts a fast-forward settles) needed no new ruling. §3g.3 already reads *a* conflict.

### 3s.2 Two DRAFT 2 rows are measured in process `[MUST]`

`GUIDE-CONFORMANCE` §5.2b.1's authoring rule says that where no conformance client can construct a row's state, the
satisfaction mode is stated at the row. Two rows are in that position:

| row | why no wire caller reaches it | mode |
|---|---|---|
| **REV-PULL-OPEN-ONLY-FIRST** (§3r.2) | open-only is a mark a host sets on its own dispatch. No field a wire caller sends puts a `pull` under it | in process, in each kernel's suite, with the mutation that reads the option below the gate executed and dated |
| **REV-STALE-PICK-1** (§3q.3) | head has to move between the operation's read and its compare-and-swap. Over the wire that is a race, never a row | in process, with a hook that moves head at that point, and the mutation that fills `version` executed and dated |

A seat reports each one beside its gate result as an in-process row. It is never counted as a wire PASS. **No seam is
added for either.** Each would be a wire surface whose only purpose is a test, and §5.2b.1's mode exists so that none is
needed.

### 3s.3 A folder's displaced bytes are served by the folder's handler, not by H-3

H-3 named `fetch-entities` as the road to a prefix's bytes, and *delivered into the prefix* as its admission. No
kernel-readable record of delivery exists (§3i was withdrawn), and `APP-CONVENTION-FILES` Amendment 10 made the folder's
handler the byte road for both browsing and keeping. **A version's bytes in a person's folder now ride the same handler**
(`APP-CONVENTION-FILES` Amendment 18). Its admission is `EXTENSION-CONTENT` §4.4 step 1, against the record at the
path in that version, and the handler's own proof stands in for a kernel's record. **H-3 stays open as the general
kernel road for a prefix with no handler in front of it.** No convention rests on it now, and nothing in this
proposal's fold waits for it.

## §3t Amendment 2026-12-13 — a carried settlement needs a member that said it settled, never one that said nothing

### 3t.1 §3s.1's condition is a positive record `[MUST]`

**What building it found.** Once the displaced side was fetched (FILES Amendment 18), the two-browser leg passed every
check but one. Two members merged one pair of heads into one head, and both recorded the conflict, as §3g.3 says.
**Then both conflicts were gone, and nobody had chosen.** Each member wrote its share's *conflicts open* mark at the end
of its sync, after the merge was already visible to the other. Each member's next pull reached the shared head inside the
other's window, read no mark, and carried a settlement that did not exist.

**Why.** *Nothing is open* has two meanings: *settled*, and *has not said yet*. Any record that lags the merge reads the
same under both, whatever its timing. §3s.1's precondition (every peer holding the merge records the conflict) was met.
The record it read could not tell the two apart. This is the same edge §3s.1 drew for a version (§3f.1), one record
over: an absence is not a claim.

**The rule.** In §3s.1's quoted sentence, *"and the member's own record says nothing is open"* reads **"and the
member's own record says it settled at that head"**. The record is the member's share of the folder, and its field is
`settled_at` (`APP-CONVENTION-SHARE` Amendment 1). A member that never wrote a settlement settles nobody.

**Security.** Unchanged from §3s.1: a false `settled_at` can only spare this peer's person a question about a path the
member could already overwrite.

*Rows.* `FILES-CARRIED-SETTLEMENT`'s converse gains its arm: **a member whose share has not marked yet settles nothing**
(red under the old wording at the host that found it).


## §3u Amendment 2026-12-14 — a `404` to any frontier the puller sent is `incomplete_walk`

> ⚠ **Scoped 2026-12-14** by FOLLOWING §18 R18-4: a frontier a served version declared. A client-mode `fetch` caller's own frontier is `remote_refused`.

**From a third kernel's catch-up build of §3p.2.** §3p.2's first row names a `frontier` *"that its own versions
declared"*, from a deepen. A `pull` sends `frontier` on every page too (§3f.4): each is a parent named by a version the
remote served. **Every frontier a `pull` sends is one the remote's own history declared**, so a `404 version_not_found`
to any of them is the remote not serving what its history declares: `502 incomplete_walk`, `missing_hash` the version
refused, `declared_by` the version that named it. It is never `remote_refused`. The row reads *"answers any
`frontier` this peer sent"*. No new code; the wording is the one `EXTENSION-REVISION` 3.18 §4.4.8 carries.

## Fold — 2026-12-14, `EXTENSION-REVISION` 3.18

**Folded:** H-1 (§8.6, without its §8.6a clause: a retained version's whole closure is kept, which retains more, never
less, until §8.6a lands; `EXTENSION-CONTENT` 3.10 §6.6 and `GUIDE-GC` 1.1 carry the §1.4 sites, except the
`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a and `fetch-entities` delivery rows, which are H-3's) · H-2 (§4.4.17) · H-5
(§6.1; `EXTENSION-TREE` 4.20 §3.4.1) · H-6 (§6.1, §11.2; the guides' examples) · H-7 (§4.4.4, §4.4.8, §5.1) · H-8 with
§3p.1, §3q.1, §3r.1 (§2.3, §5.1) · H-9 (§2.2) · H-10 as §3f.2, §3g.3, §3s.1, §3t.1 (§4.4.4) · H-11 with §3f.3, §3j,
§3l, §3n, §3o.2, §3r.3 (§4.4.4, §6.1) · H-12 with §3f.4, §3g.1, §3g.2 (§4.4.6, §4.4.8) · H-13 (§9.5) · H-14 with §3o.1,
§3p.2, §3q.2, §3r.2, §3u (§4.4.8) · H-15 (§4.4.6, §4.4.8) · H-16 (§6.3) · H-17 (§9.5) · §3g.4's names · §3q.3 (§4.5) ·
the rows (§11.2a).
**Not folded, still open here:** H-3 and H-4 (§2.2, §2.3, §3h.2–§3h.5, §3i, withdrawn or not ready), with
`REV-FETCH-DELIVERED`, `REV-MERGE-UNDELIVERED` and `REV-PUSH-CLOSURE`. `checkout` under H-11 (§3e.3, *Not in H-11*).
