# PROPOSAL — a tracked root leaves out what its own writes move, and both roads leave out the same set

**Status:** DRAFT 1 — 2026-12-15, **for build.** Built as stated at two implementations. **It folds as `EXTENSION-TREE`
4.21 when a cross-implementation check shows two implementations publishing one root for one tree that holds the
set (§4).**
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extensions.
**Target:** `EXTENSION-TREE` 4.21.
**Proposes:** §3.4.1a's *Self-guard* becomes a set of paths, and the incremental road and the full build read the same
set.
**Rests on:** `EXTENSION-TREE` §3.3a (the published root), §3.4 (*History tracking*, *Invalidation*), §3.4.1a
(*Self-guard*, *Startup discovery*, *Rebuild-wins on divergence*) · `EXTENSION-HISTORY` (every recorded write moves a
head) · `ENTITY-CORE-PROTOCOL` §3.5 (a signature names its target).
**Configuration space:** no change.

## §1 Why

A tracked root summarizes the bindings under its prefix. **Three kinds of binding change because the summary itself
was written, and a root that summarizes any of them has no fixed point:**

- **The tracked roots themselves**, at `system/tree/root` and under. §3.4.1a already skips them.
- **History's bookkeeping**, at `system/history/` and under. §3.4 records root-tracking paths in history (*"Implementations
  SHOULD NOT exclude them by default"*), so a root move writes a history head. A root that summarized that head would
  move again, which writes history again.
- **The published root and what signs it.** `system/peer/published-root` names a root hash, and a signature over it
  names the published-root entity. A root cannot contain what names it.

§3.4.1a names only the first. Implementations that track `system/` filled the gap differently:

- Two skipped history's and the publisher's writes **by handler tag** on the incremental road. Their full build cannot
  see a tag, so after any rebuild (start-up, a new config) the trie held history heads at the value they had then. The
  next move of such a head was skipped, so the root did not move. A tree face scoped to the published closure then
  answered `404` for a path whose live hash the closure no longer held. That was a validator's `404`, and the check was
  right.
- A third summarizes history and its published root on both roads. That is consistent, and it is what §3.4.1a as
  written asks for. But for one tree under `system/`, it publishes a different root from the other two.

**One tree, one root** is the property a published root exists to give a reader who compares roots across peers. So the
set is pinned, not left to each implementation.

## §2 The edit — §3.4.1a *Self-guard*

The sentence *"The structural summary consumer MUST skip events at `system/tree/root` and every path under it, to
prevent recursive trie updates when a root hash itself is written to the tree"* becomes:

> **What a tracked root leaves out `[MUST]`.** A tracked root summarizes every binding under its prefix except, in the
> prefix's own namespace and in every namespace it holds: `system/tree/root` and every path under it; `system/history/`
> and every path under it; `system/peer/published-root`; and a `system/signature/` binding whose entity signs a
> published-root entity (a signature over anything else is content). A removal is judged by the hash it removes.
> **The incremental road and the full build leave out the same set**, decided by path, never by which handler wrote
> the binding: a rebuild at start-up or on a new config gives the root the incremental road kept, write by write. A
> tracking-config write is summarized like any other binding, after the tracked set reloads.

The second sentence of the paragraph (*"A prefix that does not end with `/` is refused…"*) stands.

## §3 What moves

| who | what |
|---|---|
| an implementation that skips by handler tag | skips by path, on both roads |
| an implementation that summarizes history or its published root | leaves them out, on both roads. Its published root for a tree under `system/` changes |
| a reader comparing roots across implementations | sees one root for one tree |

## §4 Checks

- **`TREE-ROOT-SET-1`** (one implementation) track `/`. Write, in turn: an ordinary binding; a history-recorded write;
  an untagged write under `system/history/config/`; the published root, tagged and untagged; a signature over it; a
  signature over other content; a tracking-config write. After each, the root moves or not as §2's set says, and a full
  rebuild equals the root kept write by write. *Mutations:* the full build without the set, or the incremental road
  without it, red at the first excluded write.
- **`TREE-ROOT-SET-2`** (two implementations, the fold condition) two peers of different implementations, each
  holding one fixture tree under `system/` that includes history heads, a published root and its signature, publish
  **one root hash**. Before and after a restart of each.

## §5 Not in this proposal

Whether `system/history/` is the only bookkeeping an extension writes on every write. An extension that adds another
such path names it here by amendment, with the row that fails without it.
