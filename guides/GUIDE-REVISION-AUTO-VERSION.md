# Revision Extension: Auto-Version User Guide (Exploratory)

**Version**: 2.2
**Status**: Draft

**Audience:** Application developers integrating the revision extension. Not a spec. The spec (EXTENSION-REVISION.md + SYSTEM-COMPOSITION.md + EXTENSION-TREE.md) is normative; this guide is descriptive.

**Scope:** Auto-versioning plus the subscription + continuation composition for cross-peer sync (§4). Manual commits, branches/tags, cherry-pick/revert are covered in EXTENSION-REVISION itself. Capability/authorization is out of scope — see EXTENSION-ROLE and the capability model for how peers authorize each other to subscribe, fetch, and push.

---

## 1. The one-paragraph mental model

The revision extension turns a tree subtree into a content-addressed version DAG — a git-like history of structural states. `auto_version: true` makes that history update automatically on every write. Multiple peers editing the same subtree converge to a shared DAG under sync. You get collaborative editing (think Figma, Google Docs) at the tree layer, not per-document.

If you just want git-style history where you commit manually, leave `auto_version: false` and use `revision/commit`. If you want live collaborative editing with auto-convergence, turn `auto_version: true` and accept that every write produces a DAG entry.

---

## 2. The starter config (copy this)

```yaml
# system/revision/config/prefixes/your-app
type: system/revision/config
data:
  prefix: "your-app/"                  # whatever subtree your app owns
  auto_version: true
  exclude:                             # patterns are relative to the prefix
    - "*.tmp"
    - "*.cache"
  exclude_types:
    - "your-app/ephemeral/*"          # transient entities you don't want in history
```

An application prefix like `your-app/` encompasses none of the engine's own paths, so it needs no `system/*` exclude: that pattern would exclude `your-app/system/…` and nothing else. This config is safe to deploy on any number of peers. They will converge.

**Do NOT deploy this config:**

```yaml
data:
  prefix: "/"
  auto_version: true
  # exclude omitted → cascade explosion
```

This is the footgun configuration. The spec rejects it at config-write time (proposal §6D.4), but you should also recognize it on sight.

**Note on cross-peer sync.** The revision extension does not decide when peers sync. There is no `auto_sync` flag, no `remotes` list on the config. What following and going in **are** is the extension's: following is `fetch` with `remote`, going in is `merge`, and `pull` is both (EXTENSION-REVISION §6.3). When to run them is your peer's own loop.

---

## 3. Why peers converge: going in decides nothing

Each file is decided by its own writes (EXTENSION-REVISION §3.5). When a peer goes in to another's versions, it computes each path from the writes to it that nothing later replaced, and mints `{root, parents: sorted(cover), derived: true}`: a version that **decided nothing** (§3.6). Two peers holding the same writes therefore mint the same version hash, in any order, through any pairs of heads, in a star, a ring or a mesh. No write is lost, and going in stops once the writes stop: a derived version adds no write.

There is no ordering knob to get wrong. `merge_order` is gone (EXTENSION-REVISION 4.0): nothing in going in reads which side is "local", a version hash, or a merge base.

Concurrent edits to one file are decided by the prefix's rule record at `.merge-rule`, which travels with the prefix so every peer reads the same rule, or they stay an **open conflict** that every peer shows, because the conflict is recorded in the version at `.conflicts/{path}`. A person closes it by writing (GUIDE-REVISION §4.5).

Your peer's own merge configuration and handlers never enter going in. If you want your peer to settle conflicts automatically, it does so as its own write on top (EXTENSION-REVISION §5.1); it never overrides a resolution someone already made.

---

## 4. Following another peer's versions

> **The normative text is EXTENSION-REVISION §6.3.** This section shows one way to wire it, and changes nothing in it.

Following and going in are two acts (EXTENSION-REVISION §6.3):

- **Following** a prefix of another peer is `revision:fetch` with `remote` (client mode, §4.4.6), then `fetch-entities`
  until every entity the fetched versions name is held. It writes the content store and one remote pointer,
  `system/revision/{H}/remotes/{peer_id}`, and **nothing else**. The live tree and `head` do not move.
- **Going in** is `revision:merge` of that remote pointer's version into your prefix, when you choose (§4.4.4).
- **`revision:pull` is both in one call** (§4.4.8). This is what most followers want.

Nothing on the remote's side can make you go in. No field of its history, grant or notification causes a merge on the
follower. Whether a follower goes in automatically is its own choice.

### 4.1 What to do next: the four answers

A follower decides its next act from the relationship between its head and the remote pointer. **That table is
§6.3's, and a keep-current loop cites it rather than restating it.** In short: `in_sync` and `ahead` mean nothing to
do; `behind` and `diverged` mean go in when you choose. At a shallow boundary the relationship may have no answer.
Then you deepen first (4.4).

### 4.2 The standing chain

B wants to follow A's `/project/` versions and go in automatically:

```
; B subscribes to A's revision head for the prefix ({H} = the prefix hash of A's project prefix)
system/subscription @ Peer A:
  pattern:    "system/revision/{H}/head"
  deliver_to: {uri: "system/inbox/follow-a-project"}     ; on B

; One continuation on B's inbox, in trigger mode (static params, the notification ignored;
; EXTENSION-CONTINUATION §2.1's dispatch modes). pull runs on B and names A as its remote.
system/continuation @ system/inbox/follow-a-project:
  target:    "system/revision"                            ; B's own revision handler
  operation: "pull"
  params:    {prefix: "project/", remote: "{A}"}
```

The notification only wakes B. It carries nothing the pull reads. **`pull` works out what B is missing from B's own
history:** with no `since` given, it passes its remote pointer's cover for A as `since` (§4.4.8, *Where to start*),
so it asks A only for versions B does not have. To follow without going in, dispatch `fetch` with the same `remote`
instead, and `merge` later, when you choose.

### 4.3 The first pull

A subscription fires on changes, not on current state. A fresh follower has nothing yet, so its first `pull` holds no
remote pointer for A and passes no `since`. It fetches A's history from the head (or `depth` versions of it). Run that
first `pull` when you install the chain, or B follows nothing until A's next commit.

### 4.4 Bursts, drops, reconnect and shallow history

- **Bursts.** Several notifications queued is several `pull`s. The first fetches the whole gap, and the rest answer
  `in_sync`, with nothing to do. No timers are needed.
- **Drops, reordering and reconnect.** These cost nothing. A dropped notification is a `pull` that did not happen,
  and the next one starts from B's remote pointer, not from anything the notification said. There is no `base` to get
  wrong.
- **Shallow history.** A `pull` with `depth` makes its oldest version a shallow boundary. Where B's merge needs history
  below it, the merge answers `409 shallow_history`. `pull` then deepens past that boundary by itself, once per
  boundary (§4.4.8, *Deepening*). A shallow peer's result is a deep peer's, or none, and never a different one.
- **A failed `pull`** says whose leg failed: no answer, the remote's refusal (`502 remote_refused`), or a remote that
  did not serve its own history (`502 incomplete_walk`) (§4.4.8's table). A refused merge half leaves the remote
  pointer standing, so the next `pull` does not fetch again.

### 4.5 What not to build

- Do not push versions on commit, keep a remotes list, or add an auto-sync flag. The subscription already does the
  fan-out to whoever is watching.
- Do not use `revision:fetch-diff` applied with `tree:merge` as a follow. It mirrors content, but it carries no delete
  and moves no version, so the follower has no history to merge from. It is a content transfer and not a follow.
- **Bidirectional follow is fine.** Two peers that go in over the same writes compute the same version, and a derived
  version writes nothing, so the loop ends (§6.3, *Bidirectional sync*).

### 4.6 Capability note

A must have granted B what `fetch` and `fetch-entities` read on A's prefix, and the right to subscribe to
`system/revision/{H}/head`. Going in is local to B and uses B's own authority. None of this is specific to following.
It is the standard capability model (EXTENSION-ROLE). Code that skips the grants passes single-user testing and fails
the first time a real peer is involved.

---

> **Historical note.** Before EXTENSION-REVISION 3.18 this section taught a content mirror: `revision:fetch-diff`
> from the follower's head, applied with `tree:merge`. That recipe moved content without moving any version, and it
> put a correctness burden on the follower (a `base` ahead of what it held left a mixed tree). Since 3.18, following
> is `fetch` with `remote` and the remote pointer is the cursor, so the burden is gone.

---

## 5. What gets versioned vs what doesn't

The version entry captures the tracked subtree's full structural state as a Merkle trie root. When you do `revision/log`, you're walking DAG entries whose `root` fields point at snapshots of your subtree.

**What's in the snapshot:** every binding under `prefix` not matched by `exclude` or `exclude_types`.

**What's NOT in the snapshot:**
- Content-store entities that aren't bound in the tree. If you write an entity to the content store and never reference it from a tracked tree path, it's not versioned.
- The revision extension's own metadata (`system/revision/*`). Always excluded.
- Engine state paths (`system/clock/*`, `system/history/*`, etc.). Required excludes.
- Anything under `exclude` or `exclude_types` per your config.

**Common mistake:** setting `exclude_types: ["system/revision/entry"]` thinking it'll exclude your version entries from versioning. It won't — version entries live in the content store, not at tracked paths. `exclude_types` only filters entities bound *at tracked paths*.

---

## 6. What a merge looks like under auto-version

Two peers have diverged:
- Peer A's head: `V_A`
- Peer B's head: `V_B`

When A goes in to B's head (`revision/merge` with no per-call option, or `revision/pull`):

1. A computes the cover `{V_A, V_B}` and each path's state from its own writes, with open conflicts recorded under `.conflicts/` (EXTENSION-REVISION §3.6).
2. A mints `D = {root, parents: [V_A, V_B], derived: true}` (parents sorted). B, going in to A, mints the same `D`.
3. A applies the bindings as one act, with auto-version suppressed for the prefix, and advances head once, to `D` (§4.4.4, *One act, one version*). No intermediate versions.

**Conflict records under auto-version.** Every save is versioned at once. When you edit a file that has an open conflict, the version that captures it closes the conflict: it writes the conflict's unit, and binds a marker at the record. Auto-version does **not** touch the live `.conflicts/` folder, since a write there would be a write you never made. The live record therefore stays until the next `commit` or `checkout`, which brings the live tree in step with the version, also when the `commit` finds nothing new to version, or until a `merge` that brings something in (EXTENSION-REVISION §2.2). A `merge` that answers `already_in_sync` or `already_ahead` changes nothing, in the history or in your folder. A leftover live record decides nothing either way.

**Displaying history in a UI:** a version marked `derived: true` is a sync and decided nothing; collapse it. A multi-parent version without the mark is a merge someone asked for, and its decisions are writes.

---

## 7. When auto-version fires (and when it doesn't)

**Fires:** every tree write to a path matching the tracked prefix and not matching exclude patterns, in whatever namespace the prefix names. Including writes from `checkout`. Including writes from other peers arriving via sync. **Not** the writes a `merge`, `pull`, `cherry-pick` or `revert` makes to its own prefix: each is one act and records one version (EXTENSION-REVISION §4.4.4).

**Does NOT fire:**
- On pure content-store writes that don't bind to a tree path.
- On writes that produce no change to the tracked root (deduplication — e.g., writing the same hash to the same path).
- On writes to paths in the exclude list.
- Before structural summaries have settled (fires at emit position 7, after position 6).

**Fires once per matching config.** If two of your configs overlap (e.g., `/project/` and `/project/src/` both tracked), a write to `/project/src/foo` produces two version entries — one per DAG. This is intentional; use non-overlapping prefixes if you want single-DAG coverage.

---

## 8. Common patterns

Each pattern below shows the revision config. Cross-peer sync (where applicable) is set up separately via subscription + continuation — see §4.

### 8.1 Collaborative document editing (Google Docs style)

```yaml
prefix: "docs/{doc_id}/"
auto_version: true
exclude: ["cursors/*"]   # exclude cursor positions, etc. (relative to the prefix)
```

Every keystroke (assuming your editor debounces to tree writes) produces a version. Each collaborator follows the others as §4.2 wires it: a subscription to each other's `system/revision/{H}/head`, and a continuation on the inbox that dispatches **`revision:pull`** (EXTENSION-REVISION §4.4.8). Collaborators who go in over the same writes compute the same version, so they converge. The DAG is fine-grained, and your UI collapses adjacent intermediates.

> **`revision:pull` is a convenience operation** (EXTENSION-REVISION §4.2): an implementation SHOULD support it and MAY expose it through another interface. Before you use it as a chain step, confirm the target peer serves it. Otherwise dispatch `fetch` with `remote`, and `merge` the remote pointer's version, which is what `pull` composes.

### 8.2 Project workspace with CI

```yaml
prefix: "projects/{name}/"
auto_version: true
exclude: ["build/*", "*.o", "*.tmp"]
```

Local workspace is continuously versioned. CI or the user does `revision/push` at known-good points. Local DAG stays detailed; remote DAG gets coarse tags via manual commits or selective pushes. No standing subscription — sync is one-shot, caller-invoked.

### 8.3 Append-only audit log

```yaml
prefix: "audit/"
auto_version: true
```

Writes are expected to be append-only (new paths, no mutations). Auto-version produces one entry per log write. For remote peers to stream the log, each remote sets up a subscription on `system/revision/head/audit` with a fetch continuation. Merges are rare (would indicate concurrent writes to the same path — check your usage).

### 8.4 Milestone-only (no auto-version)

```yaml
prefix: "releases/"
auto_version: false                 # manual only
```

Classic git model. Use `revision/commit` at milestones, `revision/tag` for release markers, `revision/push` to publish. No auto-anything.

---

## 9. Debugging divergence

If two peers report different heads for the same prefix and aren't converging under sync:

1. **Check for `409 derived_mismatch`.** Two peers that compute a sync merge differently refuse each other's derived versions and name the first path where the roots differ (EXTENSION-REVISION §3.7). That is a defect in one implementation, never a setting: report it with the path.

2. **Check `exclude` lists.** Two peers with different excludes compute different tracked roots for the same writes. One peer's version entry has `root: R_1`, the other's has `root: R_2`, both describe the same underlying tree state but look different. Harmonize excludes across peers.

3. **Check for writes still arriving.** Going in mints a new version only when new writes arrive. Heads that keep moving after the edits stop mean some peer is still writing, which may be a peer's own resolution: it writes at most once per set of concurrent edits and never answers a resolution (§5.1).

4. **Check for overlapping prefix configs.** If you meant one DAG but got multiple, you may be looking at different DAGs on each peer.

5. **Check connectivity.** Peers that hold different writes hold different versions. Convergence is a claim about peers that hold the same writes.

---

## 10. Performance notes

- **DAG growth rate** = tree-write rate. Under active editing, expect version entries to accumulate at the same rate as writes.
- **Content store growth** is bounded by unique `{root, parents}` tuples. Structural sharing of trie nodes means most of the content-store growth is new trie nodes, not new version entries or duplicated data.
- **Merge cost** scales with the number of differing paths between branches. A Merkle trie diff skips matching subtrees with one hash comparison; deep trees with localized changes are fast.
- **Subscription cost** under auto-version: every version head advance fires subscribers on `system/revision/head/{prefix}`. If you don't need live notification, don't subscribe.

---

## 11. What's still in flux (read before committing to a design)

This guide is exploratory because the following are still in motion:

- **Per-version metadata sidecar.** Today, version entries are structural-only (`{root, parents}`). Timing/author/capability live in history. A future amendment may add a structured sidecar entity; if you're planning UI that shows "who committed this when," know that the data source may shift.
- **Version-scoped tree reads.** There's no `tree.get(@version)` or `tree.snapshot(@version)` operation today. To inspect an old version, use `revision/fetch` + manual trie walk. A future EXTENSION-TREE amendment may add a read-at-version convenience.
- **Multi-head data model.** The current spec uses a single-head pointer per prefix. Multi-head (set-of-concurrent-heads) is possible but not yet spec'd. If you hit contention on head advance, you're using the single-head model with CAS+retry or single-writer serialization.
- **Checkout under auto-version policy.** The `checkout_under_auto_version: "allow" | "warn" | "deny"` config field exists but isn't required for implementations. Don't rely on `"deny"` for safety; treat checkout as always mutating under auto-version.
- **Following at scale.** §4's chain is one subscription and one `pull` per followed peer. How a follower pages a long history (`depth`, then deepening) and how many pages it asks for are its own resource policy (EXTENSION-REVISION §4.4.8). Expect guidance here as application teams report back.

---

## 12. FAQ

**Q: Do I need to turn on auto-version to use the revision extension?**
No. `revision/commit`, `revision/merge`, `revision/branch`, etc. all work with `auto_version: false`. Manual mode is the full git model.

**Q: Can I mix auto-version and manual commits on the same prefix?**
Yes. A `revision/commit` under `auto_version: true` usually finds every save already versioned, so it makes no new entry and answers the current head (EXTENSION-REVISION §6.2). It still brings the live `.conflicts/` folder in step with that version. Don't rely on `commit` to create a meaningful "checkpoint" under auto-version — use separate tooling (a named-checkpoint entity at a different path, tags, etc.).

**Q: What happens if two peers turn on auto-version for the same prefix independently?**
Fine, as long as both use compatible excludes. Each peer builds its local DAG; when they sync, going in joins them, and every file the two bind differently is decided by the rule record or recorded as an open conflict (EXTENSION-REVISION §3.6, §8.7.3).

**Q: How do I delete a version I don't want?**
You don't. Content-addressed DAG entries are immutable. You can abandon them by moving the head elsewhere (`revision/reset` or equivalent), but the entries remain in the content store until GC'd. The deletion story is an open question (memory-note: deferred to a future GC proposal).

**Q: Does auto-version work across subtrees written by different peers?**
Yes. A tracked prefix like `/` (with excludes) captures writes from all peers' namespaces (`/{peer_A}/...`, `/{peer_B}/...`). The resulting version entries describe the universal-tree state from your peer's perspective. Other peers' authoritative views may differ (their version entries describe their perspective). Cross-peer convergence on the universal-tree DAG requires all peers to track the same prefix with compatible configs.

**Q: Can I change the exclude list on a live config?**
Yes, but the next write will produce a version entry whose root differs significantly from the previous head's root (because bindings that were excluded are now included, or vice versa). The DAG stays valid; the diff looks like a large bulk change. Plan config changes at quiescent moments if you care about DAG readability.

---

## 13. Status and TODO

This guide covers auto-version plus basic cross-peer sync composition, under the v2.5 proposal. Still to write (if application teams need them):

- Manual commit / branch / merge walkthrough
- Conflict resolution UI patterns
- Custom merge handler tutorial (a peer's own resolution)
- Performance tuning guide for high-write-rate deployments
- Interaction with history extension (full capture of author/capability/clock per change)
- Capability setup walkthrough for cross-peer subscribe + fetch + push

Feedback from application teams welcome — this guide will be replaced by properly-scoped operator docs once the team knows what questions come up in practice.
