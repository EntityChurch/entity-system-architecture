# Revision Extension: User Guide

**Version**: 2.0
**Status**: Draft
**Audience:** Application developers who know git and want version control over entity tree subtrees. No assumption that they've read the spec.
**Prerequisite for:** GUIDE-REVISION-AUTO-VERSION (auto-versioning, cross-peer sync composition)
**Spec reference:** EXTENSION-REVISION.md v4.0

---

## 1. What revision is (and isn't)

The revision extension turns a subtree of the entity tree into a content-addressed version DAG. Each version entry records a trie root (structural snapshot of all bindings under a prefix) and parent pointers. It is git's object model applied to the entity tree.

**What it IS:**

- A version history for tree bindings (path to hash mappings) under a configured prefix
- Content-addressed and immutable once shared — version hashes include their ancestry
- Prefix-scoped — you version what matters, not the entire tree
- Merge-only — no rebase, no history rewrite (content addressing makes rewrite structurally impossible)

**What it is NOT:**

- Not a file-level VCS — it versions tree bindings, not file contents. The entities at those bindings can be anything.
- Not a sync protocol — cross-peer sync is a composition of subscription + continuation + fetch + merge (see GUIDE-REVISION-AUTO-VERSION)
- Not automatic by default — auto-version is opt-in via config. This guide covers the manual workflow.

**Relationship to history.** The history extension (EXTENSION-HISTORY) records every individual write as a per-path linked list of transitions. Revision records named snapshots you share with collaborators. History is your undo log. Revision is your commit graph. They are independent — you can use either without the other, or both together. When both are active, history captures the fine-grained per-path journal; revision captures the coarse-grained DAG of complete-subtree snapshots.

---

## 2. The basics: commit, log, status, diff

The manual workflow with `auto_version: false` (the default):

### 2.1 Write entities to the tree

Write entities to tree paths under your prefix using `system/tree` put operations. These writes are not versioned until you commit.

### 2.2 Check current state — `status`

```
EXECUTE system/revision  operation: "status"
  params: {prefix: "project/"}
```

Returns:
- `head` — current version hash (null if no versions exist yet)
- `conflicts` — number of open conflicts recorded under the prefix's `.conflicts/`
- `pending` — number of path changes since last version
- `remotes` — map of remote peer IDs to their last known version hash

**Git equivalent:** `git status`

### 2.3 Create a version — `commit`

```
EXECUTE system/revision  operation: "commit"
  params: {prefix: "project/", message: "Add login feature"}
```

Builds a Merkle trie from the current tree state under the prefix, creates a version entry (`{root, parents}`), and advances the head pointer.

Returns the version hash and the trie root hash.

**Git equivalent:** `git commit` — but there is no staging area. Commit captures everything under the prefix (minus excludes). There is no `git add`. If you want to exclude paths, configure them in the revision config's `exclude` list (see [Configuration](#9-configuration)).

**Messages.** The `message` field is optional. The version entry itself is purely structural — `{root, parents}` — and does not store the message. The handler MAY store messages as metadata entities in the tree by application convention. The version system is agnostic to what is in the trie.

### 2.4 Walk version history — `log`

```
EXECUTE system/revision  operation: "log"
  params: {prefix: "project/", limit: 20}
```

BFS walk from HEAD through the parent chain. Returns version hashes in reverse chronological order, with version entities included in the result envelope.

The `since` parameter stops the walk at a known version — useful for incremental history display.

**Git equivalent:** `git log`

### 2.5 Compare two versions — `diff`

```
EXECUTE system/revision  operation: "diff"
  params: {prefix: "project/", base: <hash_a>, target: <hash_b>}
```

Computes the Merkle trie diff between two versions' snapshots. Returns added, changed, removed, and unchanged paths.

The diff is efficient — it recursively descends the trie, skipping entire subtrees where hashes match. Deep trees with localized changes are fast.

**Git equivalent:** `git diff <commit1> <commit2>`

---

## 3. Branching and switching context

Branches are hash pointers stored at `system/revision/branches/{prefix}{name}`. Creating a branch is a single tree write — there is no copy.

### 3.1 Create a branch

```
EXECUTE system/revision  operation: "branch"
  params: {prefix: "project/", action: "create", name: "feature-login"}
```

Creates a named pointer to the current head (or to a specific version via the optional `from` parameter).

### 3.2 List branches

```
EXECUTE system/revision  operation: "branch"
  params: {prefix: "project/", action: "list"}
```

Returns all branch names with their version hashes, plus the active branch name.

### 3.3 Switch branches — `checkout`

```
EXECUTE system/revision  operation: "checkout"
  params: {prefix: "project/", branch: "feature-login"}
```

Resolves the branch's version, computes the diff between the current tree state and the target version's trie, and applies the changes. Also advances head and sets the active branch.

You can also checkout by version hash instead of branch name:

```
EXECUTE system/revision  operation: "checkout"
  params: {prefix: "project/", version: <hash>}
```

This puts you in **detached HEAD** mode — the active branch is cleared. Commits still work but no branch pointer advances.

### 3.4 Active branch

The system tracks which branch you are "on" via `system/revision/active-branch/{prefix}`. Commits advance both the head pointer and the active branch pointer. Checkout-by-branch sets it; checkout-by-version clears it.

### 3.5 Stash

Just create a branch. Branching is a pointer write, not a copy. There is no separate stash mechanism and none is needed.

### 3.6 Uncommitted changes

Checkout leaves an uncommitted change where it is. A path whose live value is not the committed head's is a live write: checkout does not bind over it, and your next version records it. Every other path moves to the target. The handler MAY warn that uncommitted changes exist, and never refuses the checkout for them (spec §4.4.12).

---

## 4. Merging

Each file is decided by its own writes. A merge never combines two whole trees against a common ancestor.

### 4.1 How merge works

```
EXECUTE system/revision  operation: "merge"
  params: {prefix: "project/", remote_version: <hash>}
```

Think of every version as a set of **writes**: the paths where it binds something different from what its parents gave it. For each path, the writes that no later write to that path descends from are its **frontier** (EXTENSION-REVISION §3.5):

- One write in the frontier: that is the file.
- Several writes that bound the same bytes, or that all deleted it: that, with no conflict.
- Several different writes: concurrent edits. The prefix's rule decides them (§4.2), or they stay an **open conflict** (§4.4).

A merge with no per-call option is **going in** (§3.6): the *sync merge*. It looks at the two heads, finds the writing versions under them (their **cover**), and computes each path's state from its frontier. Where every relevant side already binds one thing, that is kept without a walk. The result is one version:

```
{root: <the computed tree>, parents: sorted(cover), derived: true}
```

The `derived: true` mark says "this version decided nothing". So two peers that hold the same writes compute the same version hash, whatever order they met the writes in, and whichever pairs of heads they merged. Nothing reads which merge happened first, a version hash, or a merge base, and no write is lost: a write leaves a file's frontier only when a later write to that file descends from it.

Before going in, a peer recomputes every derived version it receives and refuses one that does not match, with `409 derived_mismatch`. It never fetches a derived version's tree: it computes it from its parents.

Returns one of: `merged`, `merged_with_conflicts` (naming the paths this merge leaves open), `fast_forward` (head advanced without a merge version), `already_in_sync`, `already_ahead`, or `stale_local_head_retry` (another writer moved head first; nothing was applied, so ask again).

### 4.2 Merge strategies

The prefix carries its rule for concurrent edits inside itself, as a record at `.merge-rule` (EXTENSION-REVISION §2.3a), so every peer reads the same rule. Without one, the default is `three-way` for edits and `preserve-on-conflict` for a delete against an edit.

| Strategy | What it does with concurrent edits |
|----------|---------|
| `three-way` | The default. Merges the edits field by field against their common write: a key changed by one edit takes that change; a key changed differently by two is a conflict. No conflicting key: one merged entity, no conflict |
| `keep-both` | The field merge first. Where edits still conflict, one is shown at the path (by `keep_both_order`, else the smallest content hash) and each other one beside it at `{stem}.keep-both-{hex8}{ext}` |
| `manual` | Always leaves the conflict open, even where the field merge would resolve it |
| `source-wins`, `target-wins` | Only in a merge you ask for (below). Going in has no source and no target, so the conflict stays open |
| `lww` | No comparison basis is specified: the conflict stays open |

For a delete against an edit, `deletion_resolution` decides: `preserve-on-conflict` (the edit stays, no conflict), `deletion-wins`, `three-way-fallthrough` (an open conflict, the edit shown) or `deterministic` (lowest hash wins).

**Your peer's own merge configuration** (per-type and per-path entries written with `merge-config`, including `strategy: "handler"` for custom code) does not enter going in, because other peers cannot see it. After going in, your peer may resolve a conflict the sync merge left open by its own configuration, and binds the result as **a separate version on top**: your peer's write, like any edit. It never overrides a resolution someone already made (EXTENSION-REVISION §5.1).

### 4.3 A merge you ask for

`merge` or `pull` with a per-call `strategy`, `deletion_resolution` or `keep_both_*` value is **a merge you ask for**: the sync merge, then your decisions at the conflicts it leaves open. `source-wins` takes the writes only the incoming head has; `target-wins` takes the writes only yours has. Each decision is a write, so the resulting version is an ordinary writing version that syncs like any edit. A per-call value never changes a path the sync merge already decided, and when you are already in sync or ahead nothing is decided.

There is no `merge_order` setting any more: sides are read from the history, never from a configured order.

### 4.4 Conflicts travel in the version

An open conflict is recorded **inside the prefix**, at `.conflicts/{path}`, beside the file:

```
project/config.toml                     -> the entity shown (stays readable)
project/.conflicts/config.toml          -> the conflict record
project/config.keep-both-3fa9c0d2.toml  -> the other edit (under keep-both only)
```

The record names every concurrent write (its version and entity) and the entity shown. It is in the version, so **every peer that holds the version shows the same conflict**, whichever peer merged. A record is computed, never written by hand: a version you commit keeps the records its parent had, less the ones for files you touched.

**You can commit with open conflicts** (unlike git). A commit that writes elsewhere leaves the conflict open.

### 4.5 Resolving conflicts

You close a conflict by writing. Any of these works, and the version that records it closes the conflict at every peer it reaches:

- **Accept what is shown:** delete the kept copy, or delete the record.
- **Take the other one:** put it at the path, or delete the path and keep the copy under its own name.
- **Edit the shown file:** the conflict closes, and a copy you leave is from then on an ordinary file.

`resolve` does the first two in one act:

```
EXECUTE system/revision  operation: "resolve"
  params: {prefix: "project/", path: "config.toml", resolved: <hash>}
```

`resolved` must be an entity the conflict shows, at the path or at a kept copy; pass none to delete the path. `resolve` binds it, unbinds the record and the unedited copies (a copy you edited stays: it is your file), and returns `remaining_conflicts`. It does not create a version: commit, or let auto-version capture it.

Two people resolving one conflict differently make a new conflict between their two resolutions. That is the honest answer, and a person settles it.

### 4.6 Dry-run merge

```
EXECUTE system/revision  operation: "merge"
  params: {prefix: "project/", remote_version: <hash>, dry_run: true}
```

Returns `would_merge` or `would_conflict` with the paths it would leave open, without modifying any state.

### 4.7 Fast-forward

When your head is at or behind the remote version, merge is a fast-forward: head advances to the remote version without a merge version, and its conflict records come with it. Returned status: `fast_forward`.

When the remote version is at or behind your head, there is nothing to merge. Returned status: `already_ahead`.

### 4.8 Two heads with one root

Two peers that follow each other often reach the same files by different histories. Their heads then have one trie root and different parents. Going in handles this like any other case: every file agrees, so the state is that root, and head moves to `{root, sorted(cover), derived: true}`, or to the cover's one member. The answer is `merged`. Two peers holding the same writes compute the same head, so their next exchange is `already_in_sync`, and a head moves only when new writes arrive.

---

## 5. Cherry-pick and revert

### 5.1 Cherry-pick

```
EXECUTE system/revision  operation: "cherry-pick"
  params: {prefix: "project/", version: <hash>}
```

Applies a specific version's changes onto the current head: "what the version changed relative to its parent", as **your own write**. A new version is created with a single parent (current head) — the cherry-picked version is NOT added as a parent.

A pick makes no conflict. Where it would write a path that your head has changed since, or that holds an open conflict, it needs your decision:

```
EXECUTE system/revision  operation: "cherry-pick"
  params: {prefix: "project/", version: <hash>, strategy: "source-wins"}   ; or "target-wins"
```

`source-wins` applies the change there (and closes a conflict at that path); `target-wins` keeps what you have. With no `strategy`, a pick that meets such a path writes nothing and answers `undecided`, naming the paths. A pick that changes nothing mints no version.

**Merge versions.** When cherry-picking a merge version (2+ parents), you MUST specify which parent to use as the ancestor via the `parent` parameter:

```
EXECUTE system/revision  operation: "cherry-pick"
  params: {prefix: "project/", version: <merge_hash>, parent: <parent_hash>}
```

The handler rejects merge versions without an explicit `parent` — unlike git's `-m 1` default, the entity system does not assign semantic ordering to hash-sorted parents.

### 5.2 Revert

```
EXECUTE system/revision  operation: "revert"
  params: {prefix: "project/", version: <hash>}
```

Undoes a specific version's changes: the inverse of cherry-pick, putting back what the version's parent bound, as your own write. It takes the same `strategy` and answers `undecided` the same way.

A new version is created — history is never rewritten. The original version stays in the DAG.

**Merge versions.** When reverting a merge version (2+ parents), you MUST specify which parent to use as the ancestor via the `parent` parameter — same requirement as cherry-pick:

```
EXECUTE system/revision  operation: "revert"
  params: {prefix: "project/", version: <merge_hash>, parent: <parent_hash>}
```

**Revert vs rollback.** Revert (revision extension) undoes a version's changes across all paths it touched, creating a new version in the DAG. Rollback (history extension) restores a single path to a previous state. Revert is version-level undo; rollback is path-level undo.

---

## 6. Tags

Immutable named pointers to versions. Once created, a tag cannot be moved to a different version (unlike branches, which advance on commit). Tags can be deleted.

```
EXECUTE system/revision  operation: "tag"
  params: {prefix: "project/", action: "create", name: "v1.0"}
```

Tags are stored at `system/revision/tags/{prefix}{tag_name}`.

Use for release markers, milestones, known-good states.

```
; List all tags
EXECUTE system/revision  operation: "tag"
  params: {prefix: "project/", action: "list"}

; Delete a tag
EXECUTE system/revision  operation: "tag"
  params: {prefix: "project/", action: "delete", name: "v1.0"}
```

---

## 7. What a version entry actually is

The version entry is minimal:

```
system/revision/entry {
  root:    <hash of trie root node>
  parents: [<hash of parent version>, ...]   ; sorted by hash value
  derived: true                              ; only on a sync merge
}
```

The trie root is a Merkle tree of the prefix's bindings at commit time. Parents are sorted lexicographically so that any peer computing the same merge produces the same version hash. `derived: true` marks a sync merge, which decided nothing; every other version is a **writing** version.

**Content-addressed.** The version's hash = SHA-256("system/revision/entry" + CBOR(data)). Because parents are in the data, the hash includes ancestry — the DAG has cryptographic integrity.

**Location-independent.** The version entry contains no prefix, author, timestamp, or message. The same content at different mount points shares version entries and version history. The prefix lives externally in the head pointer path: `system/revision/head/{prefix}`.

**Structural sharing.** Two versions with identical tree state produce identical trie roots. Comparing two versions starts with one hash comparison (are the roots equal?). If not, recursive descent into the trie visits only subtrees where hashes differ. Unchanged subtrees are skipped entirely. This is why merge is efficient even over large trees.

---

## 8. History extension interaction

If the history extension is configured for paths under your revision prefix, every tree write — including those from commit, checkout, merge, cherry-pick, and revert — produces history transition entries. This gives you:

- **Per-path undo** via `history/rollback`, independent of revision
- **Audit trail** with author, capability, and operation context per transition
- **Between-commit visibility** — what happened between snapshots, not just the snapshots themselves

History and revision are complementary. History is the fine-grained journal (every write, per-path, local). Revision is the coarse-grained DAG (named snapshots, shared between peers). History tells you "what happened between commits." Revision tells you "what the meaningful checkpoints are."

The `pending` field in `revision/status` leverages history when available — it reports how many path changes have occurred since the last version.

---

## 9. Configuration

The revision config entity at `system/revision/config/prefixes/{name}`:

```yaml
type: system/revision/config
data:
  prefix: "project/"               # subtree to version
  auto_version: false              # manual commits (true = auto, see advanced guide)
  exclude:                         # path patterns to skip (glob)
    - "system/*"
    - "*.tmp"
    - "*.cache"
  exclude_types:                   # entity types to skip
    - "your-app/ephemeral"
```

### 9.1 Writing config

Config writes MUST go through the `revision/config` handler operation, not direct tree.put:

```
EXECUTE system/revision  operation: "config"
  params: {
    name: "my-project",
    action: "set",
    config: {
      type: "system/revision/config",
      data: {
        prefix: "project/",
        auto_version: true
      }
    }
  }
```

The handler validates before writing:

| Rule | What it checks |
|------|---------------|
| V1 | `prefix` is a valid absolute path |
| V2 | Auto-version excludes include all required system patterns (see §9.2) |
| V3 | Auto-version excludes include `system/tree/root/*` when prefix encompasses it |
| V4 | *retired in 4.0*: `merge_order` is no longer read |
| V5 | *retired in 3.19*: `oscillation_depth` is no longer read |

The config operation also coordinates tracking-config writes. When enabling auto-version, tracking-config is written FIRST (so reads during the window find a populated root). When disabling, the revision config is written FIRST (so auto-version stops before tracking is removed).

To delete a config: `action: "delete"`. For optimistic concurrency, pass `expected_hash` (CAS guard on the existing config binding).

### 9.2 Required excludes

When `auto_version: true`, certain system paths MUST be excluded to prevent reentrancy:
- `system/revision/*` — version metadata
- `system/tree/root/*` — trie root hashes (circular dependency)
- `system/tree/tracking-config/*` — auto-version tracking state
- `system/history/*` — history transitions
- `system/clock/*` — clock state

The config handler rejects invalid configs at write time.

### 9.3 Exclude patterns

`exclude` filters by path pattern (glob). `exclude_types` filters by entity type. Both apply when building the trie for a commit. Excluded paths and types are not included in version snapshots and not transferred during sync.

### 9.4 Overlapping prefixes

If two configs overlap (e.g., `project/` and `project/src/`), a write to `project/src/foo` produces two version entries — one per DAG. Use non-overlapping prefixes if you want single-DAG coverage.

---

## 10. Storage layout

All paths are peer-qualified at rest (`/{peer_id}/...`). This guide uses peer-relative notation.

```
system/revision/
  {H}/head                               -> hash of current version entry
  {H}/active-branch                      -> branch name string
  {H}/branches/{name}                    -> hash (branch tip pointer)
  {H}/tags/{name}                        -> hash (immutable version pointer)
  {H}/config                             -> revision config entity
  {H}/remotes/{peer_id}                  -> hash (the last version taken from that peer)
  {H}/applying                           -> present only while a merge is being applied
  config/merge/type/{type_name}          -> merge config for type
  config/merge/path/{name}               -> merge config for path pattern
```

`{H}` is `prefix_hash` of the absolute prefix (EXTENSION-REVISION §3.1). A prefix's shared merge rule and its conflict records are not here: they travel inside the prefix, at `.merge-rule` and `.conflicts/` (EXTENSION-REVISION §2.2, §2.3a).

Version entries live in the content store (content-addressed, immutable). The tree paths above are pointers into the content store.

---

## 11. Cross-peer operations

The revision extension provides the primitives for cross-peer sync. The orchestration is a separate composition (see GUIDE-REVISION-AUTO-VERSION §4).

### 11.1 Fetch

```
EXECUTE system/revision  operation: "fetch"
  params: {prefix: "/{peerD}/", since: [<hashes you hold>], depth: 50}
```

Gets version DAG metadata and root trie nodes. After fetch, you have the version structure but not the full data entities. Use `fetch-entities` to incrementally retrieve missing content by walking the trie.

With `remote`, your peer runs the fetch against that remote itself: that is **following**. It fetches the versions and their entities and records the remote's head at `{H}/remotes/{peer_id}`, and changes nothing in your live tree. **Going in** is a later `merge` of that pointer's version, when you choose (EXTENSION-REVISION §6.3).

### 11.2 Push

```
EXECUTE system/revision  operation: "push"
  params: {remote: "peer-uri", prefix: "project/"}
```

Sends local versions to a remote peer. The handler:
1. Gets the remote's current head
2. Determines the relationship (ahead/behind/diverged/in_sync)
3. If ahead: computes the trie diff and sends missing entities
4. If behind or diverged: returns status telling you to pull first

Push is a one-shot operation — for standing sync, use subscription + continuation.

### 11.3 Pull

Fetch + incremental fetch-entities (trie walk) + merge in one operation: following and going in at once. It reads every page, starts from the cover of the head it last took from that remote (a list, so the remote can always place it), computes derived versions instead of fetching their trees, and when your history is shallow it fetches the missing ancestors rather than guessing. A failed pull tells you which party failed: `remote_refused` (the remote said no, with its status and code), `incomplete_walk` (the remote did not serve what its own history names), or the transport's own code (EXTENSION-REVISION §4.4.8).

### 11.4 Remote head tracking

After a client-mode fetch, a pull, or a push the remote confirmed, the handler updates `system/revision/{H}/remotes/{peer_id}` with the remote's head. It is written only when the remote is known to hold that version, so a follower reading it is never told it is in sync with a remote that received nothing. `status` reports it; `pull` starts from it.

---

## 12. Comparison to git

| Concept | Git | Entity Revision |
|---------|-----|----------------|
| Staging area | `git add` | None — commit captures the full prefix (minus excludes) |
| Commit | `git commit` | `revision/commit` |
| Log | `git log` | `revision/log` |
| Status | `git status` | `revision/status` |
| Diff | `git diff` | `revision/diff` (between versions) |
| Branch | `git branch` | `revision/branch` |
| Checkout | `git checkout` / `git switch` | `revision/checkout` |
| Merge | `git merge` | `revision/merge` (each file decided by its own writes, per-prefix) |
| Rebase | `git rebase` | Not possible (content-addressed DAG, and that is fine) |
| Cherry-pick | `git cherry-pick` | `revision/cherry-pick` |
| Revert | `git revert` | `revision/revert` |
| Tag | `git tag` | `revision/tag` (immutable pointers) |
| Stash | `git stash` | Just create a branch (single pointer write) |
| Remote | `git remote` | Peer identity in URI |
| Fetch | `git fetch` | `revision/fetch` (per-prefix, not all-refs) |
| Push | `git push` | `revision/push` |
| `.gitignore` | Text file | `exclude` / `exclude_types` in config |
| History rewrite | `filter-branch`, `rebase -i` | Not possible (content addressing prevents it) |
| GC | `git gc` | Not yet specified |

**Key differences:**

1. **No staging area.** Commit is all-or-nothing for the prefix. Exclude patterns are the filtering mechanism.
2. **No rebase.** Content-addressed version entries cannot be rewritten without changing every descendant's hash. Merge is the only integration strategy. The "cascading rebase conflict" problem does not exist.
3. **Per-prefix scoping.** Git fetch pulls all refs. Entity revision is per-prefix — you only sync what you care about.
4. **Conflicts travel in the version.** Git blocks the working tree on conflict and keeps the conflict on the machine that merged. Entity revision records the conflict in the version, so every peer shows it; documents stay visible, and you can commit with open conflicts.
5. **Going in decides nothing.** Git's merge is a decision someone made. Keeping a folder in step across peers is a sync: it decides nothing, so peers holding the same writes hold the same version in any order. A merge you ask for, with a strategy, is the git-like decision, recorded as your write.
6. **Structural metadata only.** Version entries are `{root, parents}` (and `derived` on a sync merge) — no author, timestamp, or message in the version hash. Metadata lives in the tree as regular entities, managed by application convention.

---

## 13. Where to go next

- **Auto-versioning, cross-peer sync, burst handling** -> GUIDE-REVISION-AUTO-VERSION
- **Spec details** -> EXTENSION-REVISION.md
- **Merge strategy framework** -> EXTENSION-REVISION.md §5
- **Capability setup for cross-peer operations** -> EXTENSION-ROLE
- **Per-path undo and audit** -> EXTENSION-HISTORY
