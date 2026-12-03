# PROPOSAL — the view tree is `check_caller_path`, and its compiled form had drifted from it in three places

**Status:** **FOLDED 2026-10-05** as `EXTENSION-TREE` 4.14, with two signature-only corrections in the same sweep:
`EXTENSION-QUERY` 1.10 and `APP-CONVENTION-SHARE` 0.2.2.
**Kind**: proposal · **Authority**: rationale for the fold; the specs are the authority · **Governed-by**:
`SPECIFICATION-FORMAT.md`
**Depends:** `ENTITY-CORE-PROTOCOL.md` §3.6, §5.2 (`grant_readable`, `matches_scope`), §6.3 (`check_path_permission`,
`check_caller_path`, *"The handler frame"*), §6.8 row 1.

## §1 What was wrong

`ENTITY-CORE-PROTOCOL.md` §6.3 already permits a peer to reach row 1's verdict *"by another mechanism, such as a view
tree scoped to the intersection (`EXTENSION-TREE.md` §8), **provided the verdict equals `check_caller_path`'s for
every input**."* `EXTENSION-TREE` §8.5's pseudocode compiled per-grant entries and checked paths against them. Read
against `check_caller_path`, it differed in three places, and two of them made it **wider**:

1. **No readability precondition.** `compile_grant_entries` read `grant.handlers`, `grant.resources` and
   `grant.operations` with no `grant_readable` test, so an unreadable grant (core §3.6, `0.8.3.24`) still contributed
   whatever fields it could read. Core: *"satisfies nothing."* **Wider.**
2. **An unmatchable exclude carved out nothing.** Each exclude was canonicalized into the entry and tested with
   `matches_pattern`. A `NEVER_MATCH` exclude matches nothing, so it excluded nothing. Core's `matches_scope` reads an
   unmatchable path-scope exclude as excluding everything (`0.8.2.21`), precisely because the other reading is
   *"silently wider than its author wrote."* **Wider.**
3. **The wrong frame.** Grants were filtered by `handler.data.pattern`, the handler the view is built for. The view
   serves tree `get` and `put`, so core §6.3's frame rule (`0.8.2.23`) puts the frame at the tree handler. Filtering by
   the running handler discards a conformant caller's `system/tree` grant unread, which §6.3 records as measured in
   shipped implementations. **Narrower**: it refuses a conformant caller. §8.1's own worked example grants
   `handlers: system/tree`.

Separately, every `matches_scope` call took three arguments. Core has required the call site to supply
`dimension_type` since `0.8.2.22`. The same stale call appeared in `EXTENSION-QUERY` steps 3 and 6a (on
`type_scope`, which §5.5.1 declares `system/capability/id-scope`) and in `APP-CONVENTION-SHARE` §1.1's quotation of
`check_permission`.

Found at the `0.8.3.24` fold's sweep of every home of the readability rule (items 1 and 4). Items 2 and 3
surfaced when the pseudocode was read against `check_caller_path` line by line, not only for the precondition that
was being swept for.

## §2 The change

**`EXTENSION-TREE` §8.5.** `compile_scope` returns a scope whose `can_get` and `can_put` **are** calls to
`check_caller_path(op, path, capability, serve_bound(handler, handler_grant), "system/tree", local_peer_id)`.
`compile_grant_entries` and `check_scope` are removed. A new `[MUST]` keeps precompilation permitted under verdict
equality and names the three properties a compiled form has to keep. §8.1 states that the effective-grant
intersection is of verdicts, not a constructed grant set.

**`EXTENSION-QUERY` 1.10, `APP-CONVENTION-SHARE` 0.2.2.** Pass `"system/capability/id-scope"`. Neither changes what
a reader who already matched type names and peer-ids literally computes.

## §3 Why it folds without a build round

**It creates no obligation.** Core §6.3's verdict-equality sentence already bound every view tree to
`check_caller_path`, so the old pseudocode was a non-conformant illustration of an existing rule and not an
alternative reading of it. **No core seat implements view trees**, measured 2026-10-05 by searching each tree's
sources for the view-tree and scope-compilation names: go (`core/tree/handler.go`) and py
(`entity_handlers/tree.py`) each record in a comment that they implement none, under §12.2's SHOULD, and rust has no
match. So there is nothing for a seat to build. A copy of the old pseudocode in an implementation not searched here
would be fail-open, and the fold is how that reader finds out.

## Cell disclosure

**No cell.** Core's scope evaluation is unchanged. This is an extension restating it, and the census enumerates
core's four layers, not view trees.
