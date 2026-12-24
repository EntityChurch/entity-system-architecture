# Revision Extension: Auto-Version User Guide (Exploratory)

**Version**: 2.1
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

> **Read EXTENSION-REVISION §6.3 first.** Since EXTENSION-REVISION 3.18, following is `fetch` in client mode and going in is `merge`; `pull` does both. The content-mirror recipe below (`revision:fetch-diff` applied with `tree:merge`) carries no delete and moves no version, so it is not a follow. This section is due a rewrite.

The revision extension doesn't manage cross-peer sync. It provides the primitives; **subscription + continuation** orchestrate when they fire. If you want Peer B to follow Peer A's `/project/` versions, the model is: B subscribes to A's revision head, and on each head advance B pulls the **content delta** from A and applies it locally.

The content-transfer primitive is **`revision:fetch-diff`** (EXTENSION-REVISION §4.4.19): given a `base` version that B already has, A returns the closure of everything that changed between `base` and A's current head — O(diff) bandwidth, one round trip. The follower applies it with `tree:merge`.

**Two distinct things you might mean by "follow" — keep them separate:**

- **Content mirror** (this section): B wants A's *files/content* mirrored locally. `revision:fetch-diff → tree:merge`. B's local tree under `/{B}/project/...` ends up matching A's content. B does **not** necessarily grow a version DAG. This is the common case.
- **DAG mirror**: B also wants A's *version history* (the commit DAG) integrated into B's own revision DAG. That is `revision:merge` (or the `RevisionConverge` composition), a separate, heavier concern. Don't reach for it unless B genuinely needs to branch/merge/log A's history locally.

This section is about the content mirror. The two are independent on purpose — entangling them is what made an earlier `tree:extract`-based design go wrong.

### 4.1 The one correctness rule: `base` is the *follower's* current head

`revision:fetch-diff(prefix, base)` computes the diff from **`base`** to A's current head and bundles only that closure. For B to converge correctly, **`base` MUST be the version whose content B actually has right now** — i.e., B's current local head for the prefix. The diff fills the gap between what B has and what A has; if `base` is *ahead* of what B actually has, the diff is **incomplete** and the merge leaves B in a corrupt mixed state (some paths at A's latest, others stale at B's real position). This is a silent data-correctness bug, not a performance one — get `base` right.

This rule drives everything below. The two ways to supply `base`:

1. **Notification `previous_hash` — the reliable-delivery shortcut.** A head-advance notification carries `previous_hash` (A's head *before* this change). **When B has missed no notifications, A's prior head equals B's current head**, so `base = $notification.previous_hash` is correct — and it is a single dynamic field, so the whole thing is expressible as a pure continuation chain (no custom handler). This is the recipe the cross-impl POC validated.
2. **B's own local head — the robust form.** When notifications can be dropped, reordered, or rate-limited (the general case across an unreliable link), `previous_hash` may be *ahead* of B's real position, so it is **not** a safe `base`. The robust `base` is B's actual local revision head, read at fire time. The continuation transform vocab cannot read B's local mutable state mid-chain, so the robust form uses a **thin custom handler** on B's inbox that reads B's head and dispatches `fetch-diff(base = that)`. (This is the same "read receiver-local state" gap that deferred `revision:diff-since-local-head`; for a standing follow it is the legitimate handler off-ramp.)

Pick form 1 when delivery is reliable and ordered (LAN, single writer, B keeps up). Pick form 2 when drops are possible and silent corruption is unacceptable.

### 4.2 The canonical chain (reliable delivery)

The two-step standing chain, form 1:

```
; B subscribes to A's revision head
system/subscription @ Peer A:
  pattern:    "system/revision/head/project"
  deliver_to: {uri: "system/inbox/follow-a"}        ; on B

; Step 1 — continuation on B's inbox: fetch the content delta from A.
;          base = previous_hash (single dynamic field → inject mode); prefix static.
system/continuation @ system/inbox/follow-a:
  target:           "system/revision"               ; dispatched cross-peer to A
  operation:        "fetch-diff"
  params:           {prefix: "project/"}            ; static scaffold
  result_transform: {extract: "previous_hash"}      ; navigate to the notification's prior head
  result_field:     "base"                          ; inject it as fetch-diff's `base`
  deliver_to:       {uri: "system/inbox/follow-a-merge"}   ; chain to step 2

; Step 2 — continuation on B's merge inbox: apply the returned envelope locally.
;          fetch-diff returns a system/envelope; inject it as tree:merge's source_envelope.
system/continuation @ system/inbox/follow-a-merge:
  target:       "system/tree"
  operation:    "merge"
  params:       {}                                  ; no static fields needed
  result_field: "source_envelope"                   ; inject the fetch-diff envelope (pass-through-ish inject)
```

One cross-peer round trip per advance (step 1), O(diff) bytes; step 2 is local. `tree:merge` writes the mirrored content under B's own namespace (`/{B}/project/...`) — this is content mirroring, not DAG advancement. (Note: step 1 uses **inject** mode — a single dynamic field. An op needing *two* dynamic fields, e.g. an explicit `(base, target)`, would use **merge** mode, `result_merge: true` — EXTENSION-CONTINUATION §2.1.)

### 4.3 Initial sync / bootstrap (first subscribe, no prior state)

Subscription fires on *changes*, not current state, and a fresh follower has no `base`. Bootstrap with a full closure: call `revision:fetch-diff(prefix, base = <zero hash>)` — `base = zero` means "diff against the empty trie," i.e. the entire current closure (EXTENSION-REVISION §4.4.19). Then install the standing chain.

```
1. B writes the subscription entity (no notifications yet).
2. B calls revision:fetch-diff(prefix, base=ZERO) on A → full closure → tree:merge. B now mirrors A's current state.
3. The standing chain (§4.2) keeps B current from here.
```

Skip step 2 and B mirrors nothing until A's next commit. Easy to forget; do it in setup.

### 4.4 Bursts, drops, and reconnect

**Bursts** (A commits V2→V3→V4→V5 faster than B processes): content addressing debounces naturally. If B is on form 1 and processes notifications in order, each fetch-diff is the small per-commit delta. If several notifications queue, processing them in order still converges; an already-applied delta re-applies as a content-addressed no-op. No timers needed.

**Drops / reordering** are where the §4.1 rule bites. If B misses the V3 and V4 notifications and only sees V5's (`previous_hash = V4`), form 1 would diff `V4 → V5` and **miss the V2→V4 deltas B never got** — corrupt merge. Form 2 (base = B's actual head = V2) diffs `V2 → V5`, transferring the full gap: bigger envelope, **correct** convergence. So: **if your transport can drop or reorder notifications, use form 2.** Bandwidth degrades gracefully toward a full closure as the gap grows; correctness holds.

**Reconnect after offline** (EXTENSION-NETWORK replays buffered notifications): same distinction. Form 2 catches up correctly on the first post-reconnect fire (one `fetch-diff` from B's real head to A's current). Form 1 is only safe if every buffered notification is delivered and processed in order — which post-outage replay does not guarantee. Another reason form 2 is the safer default across real networks.

**GC interaction:** if A has garbage-collected the version B passes as `base`, `fetch-diff` returns `404 base_not_found`. B's recovery is to re-bootstrap (§4.3, `base=ZERO`) — a full closure — or pass a more recent `base` it shares with A. Handle the 404 in the follow handler; don't let it silently stall the chain.

### 4.5 What NOT to build

- Don't push versions on commit, don't maintain a "remotes" list, don't invent an auto-sync flag — subscription already does the "who's watching" fan-out with better guarantees.
- Don't use `base = $notification.previous_hash` on an unreliable link (§4.1 / §4.4) — it silently corrupts under drops.
- Don't reach for `revision:merge` / DAG mirroring when you only need content (§4). It's heavier and couples two concerns the system deliberately separates.
- Don't build a follow into a reactive cycle (B follows A while A follows B *on the same prefix* with no convergence guard). Content addressing makes re-merge a no-op, so simple bidirectional content mirroring is fine; but see EXPLORATION-PEER-COMPOSITIONS on no-reactive-cycle topology discipline before wiring anything more intricate.

### 4.6 Capability note

Cross-peer follow requires A to have granted B: the right to subscribe to `system/revision/head/{prefix}`, and the right to call `revision:fetch-diff` on the prefix (revision-read scope). The `tree:merge` step is local to B and uses B's own authority. None of this is follow-specific — it's the standard capability model (EXTENSION-ROLE). Implementations that skip the grants pass single-user testing and fail the first time a real unauthorized peer is involved.

---

> **Historical note.** Earlier drafts of this section described a `revision/fetch` + `revision/merge` recipe. That recipe transferred DAG metadata (depth-1 trie nodes), not content, and silently left content unmaterialized for trees deeper than one level — it conflated content mirroring with DAG fetching. A brief `tree:extract.since` design (EXTENSION-TREE v3.14) then placed the content-diff in the tree layer and was withdrawn (v3.15) for the layering violation. The current recipe — `revision:fetch-diff → tree:merge`, with `base` = the follower's head — is the corrected, layer-clean form. See `proposals/implemented/PROPOSAL-TREE-EXTRACT-SINCE.md` (Amendment 1) for the full history.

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

Every keystroke (assuming your editor debounces to tree writes) produces a version. Each collaborator subscribes to the others' `system/revision/head/docs/{doc_id}` paths; a continuation on the subscription inbox dispatches **`revision:pull`** (`fetch` + incremental `fetch-entities` content walk + `merge` in one op — EXTENSION-REVISION §4.4.8) — this is the **DAG-mirror** case, since collaborators want each other's version history integrated, not just content. Collaborators converge. DAG is fine-grained; your UI collapses adjacent intermediates. (If a collaborator only needs the latest *content* and not the others' DAGs, the lighter content-mirror recipe — `revision:fetch-diff → tree:merge`, §4 — applies instead. It carries no delete and moves no version: it is not a follow, EXTENSION-REVISION §4.4.19.)

> **Implementation status.** `revision:pull` is a **convenience** op (§4.2): spec'd at §4.4.8 but not guaranteed implemented on every peer — it MAY be exposed through an alternative interface or not yet built. core-go currently uses a custom `RevisionConvergeHandler` in its place. Before relying on `revision:pull` as a chain step, confirm your target peer implements it; otherwise use the handler-based DAG-convergence path. This is an implementation gap (build the spec'd op), **not** a missing-spec gap — no ratification is needed.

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
- **Cross-peer follow recipe (`revision:fetch-diff`).** §4's content-mirror recipe is new (EXTENSION-REVISION v3.4 / EXTENSION-CONTINUATION v1.16) and validated by one cross-impl POC (no-drop tight-leader-follower). Two areas want field experience: (a) the **drop-tolerant form** (§4.1 form 2 — `base` = follower's own head via a custom handler), which the chain-expressible form does not cover and which is the correctness-critical path under unreliable delivery; (b) **GC/`base_not_found` re-bootstrap** behavior under long divergence. Expect refinements as application teams report back, especially on the form-1-vs-form-2 boundary.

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
