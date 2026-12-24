# PROPOSAL — `EXTENSION-NETWORK` §10: the dispatcher has no `open_connection_only` mode; when a host dials is the host's

**Status:** FOLDED at `EXTENSION-NETWORK` 1.26 — 2026-12-09 (§4). DRAFT 1 — 2026-12-09. Folded on landing: it removes a rule and asks no peer to build anything.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-NETWORK` `1.25`: §10 `dispatch_remote` step 1a and *Precedence*, §10.4, §8.2
`on_outbound_dispatch`, §5.4a *Scope pin*, §12.1, the header's `Depends`.
**Requirement:** none. `EXTENSION-NETWORK` states nothing about which of a peer's own dispatches may dial.
**Rests on:** core `PROPOSAL-POST-0.8.4-O-WHEN-A-HOST-DIALS-IS-THE-HOST-S-AND-OPEN-CONNECTION-ONLY-LEAVES-THE-CORE`
(`ENTITY-CORE-PROTOCOL` 0.8.4.15 removes the mark and `no_open_connection`) · §10 steps 1–4t · §8.2 · §5.4a.
**State:** no type, field, operation or wire shape changes. Three `[MUST]`s and rows `NET-OPEN-ONLY-1`…`7` removed.
**Supersedes:** `PROPOSAL-EXTENSION-NETWORK-A-DISPATCH-MARKED-OPEN-CONNECTION-ONLY-TAKES-RUNG-ONE-AND-NEVER-DIALS`.

---

## §0 The verdict

| id | change | home | what moves at a peer | kind |
|---|---|---|---|---|
| **R1** | **§10.4 is removed**, with step 1a, the `ctx` parameter `dispatch_remote` gained for it, and its rows | §10, §10.4 | nothing required; a peer may keep the mode as its own | behaviour removed |
| **R2** | **§8.2's guard is removed** | §8.2 | — | behaviour removed |
| **R3** | §5.4a *Scope pin*, *Precedence* and §12.1 return to their 1.24 text; `Depends` returns to core `0.8.4.10+` | §5.4a, §10, §12.1, header | — | text |

---

## §1 Why

The mark is gone from the core (`ENTITY-CORE-PROTOCOL` 0.8.4.15), so §10.4 applies a field that no longer exists. The
reason the core gives is this document's reason too: **which of a peer's own dispatches may open a connection is a
choice about how that peer schedules its own work.** The mark was never on the wire. A remote peer cannot see it,
cannot rely on it, and could not tell whether it was honoured. A host that does not want a background pass to dial
does not start one that dials. Its dispatcher may offer such a mode, under any name. This document does not define it.

---

## §2 Proposed text

The text of §10 step 1a, §10.4, §8.2's guard, the 1.25 sentence of §5.4a's *Scope pin*, the 1.25 clause of
*Precedence* and §12.1's bullet is deleted, and each site returns to its `1.24` text. `dispatch_remote` and
`on_outbound_dispatch` lose the `ctx` parameter they gained for it.

## §3 Conformance cells

None. Rows `NET-OPEN-ONLY-1`…`7` leave §12.1 with the rule they drove.

---

## §4 Folded — 2026-12-09

**R1–R3 fold at `EXTENSION-NETWORK` 1.26**, with core `0.8.4.15`. Every site named in §2 returns to its `1.24` text;
the header gains `1.26` and a Document History entry.

**The fold condition:** none to meet. A removal asks no peer to build anything.

## Cell disclosure

**Read from:** `entity-core-keystone` (2026-12-09) `2026-12-09` — `tools/scope-cell-table.py` (last changed (2026-12-08)).

**No cell:** the scope cells are relations of `check_permission` / `check_grant_covers`, `check_path_permission` and
`scope_subset`. The removed mode called none of them.
