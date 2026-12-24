# PROPOSAL — four extension sites point at the core's `peers` match, its authorizing entry, and its withdrawal

**Status:** **IMPLEMENTED — folded 2026-12-08 (§6).** Was: DRAFT 1 — 2026-12-08. **Correction.** No peer moves (§5). It folds with `entity-core-protocol`
`PROPOSAL-POST-0.8.4-F-A-MINT-REVOKES-NOTHING-AND-A-WITHDRAWAL-REVOKES-EVERY-ROOT-ISSUED-TO-THE-IDENTITY` and
`PROPOSAL-POST-0.8.4-G-A-GRANT-SCOPED-AWAY-FROM-THIS-PEER-AUTHORIZES-NONE-OF-ITS-PATHS`, and not before them.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension; one application convention.
**Target:** `EXTENSION-TREE` `4.16` §8.5 item 3 · `EXTENSION-QUERY` `1.11` *Constraint and allowance access* ·
`EXTENSION-SUBSTITUTE` `1.4` §8 *The consult-cap* · `APP-CONVENTION-SHARE` `0.3.0` §3.1 step 2.
**Rests on:** core `-G` G1 (`check_path_permission` matches `peers` against the local peer, same grant) and G4 as its
Amendment 2 restates it (*a handler applies the terms of the grant entry that authorized the access* `[MUST]`, §5.2) ·
core `-F` F3 as its Amendments 1, 5 and 6 widen it (a withdrawal names every unrevoked root of the identity from the
issuance records and from the chains stored authority rests on, and is complete after a naming that reports itself
complete, §6.2 *Withdrawal reaches live connections*).
**State:** no new type, field, code or wire shape. No `[MUST]` added or removed: each edit points at a core rule that
already binds the site.
**Term:** none new.

---

## §1 The four sites

Each restates, narrower, a rule the core now states once.

| site | what it says | after `-F` / `-G` |
|---|---|---|
| `EXTENSION-TREE` §8.5 item 3 | a precompiled view keeps `handlers` framed at `system/tree`, `operations` as id-scope, `resources` as path-scope | `check_path_permission` also matches `peers` against the local peer (G1); a form built from the list alone omits it, though its verdict must already equal `check_caller_path`'s |
| `EXTENSION-QUERY` *Constraint and allowance access* | the handler *"MAY re-evaluate grant matching internally — the result is the same since the same grant must match"* | the outcome is stated without the selection. Two checks over one token, each free to pick an entry, assembled `query`'s `allowances` from a grant scoped to another peer (G4's own finding). G4 names the entry |
| `EXTENSION-SUBSTITUTE` §8 *The consult-cap* | the consult is `check_permission`, and the consult-cap *"MAY narrow via `constraints`"* | which entry's `constraints`: the one that check matched (G4) |
| `APP-CONVENTION-SHARE` §3.1 step 2 | a member's roots *"are where they are found"* in the issuance records | narrower than F3: a root whose record was dropped, on which a stored `minted_under` entry rests, is missed (F3 as `-F` §10.2 widens it), and the step says nothing of a naming that reports itself incomplete (F18) |

## §2 The edits

**`EXTENSION-TREE` §8.5, item 3.** It reads:

> 3. **The `handlers` filter is framed at `system/tree`** (above), and `operations` is matched as id-scope, `peers` as
>    id-scope against the local peer, `resources` as path-scope (`matches_scope`'s `dimension_type`, supplied by the
>    call site; `peers` per ENTITY-CORE-PROTOCOL.md §6.3 `check_path_permission`), all from one grant entry.

**`EXTENSION-QUERY`, *Constraint and allowance access (step 1)*.** Replace *"Alternatively, the handler MAY re-evaluate
grant matching internally — the result is the same since the same grant must match."* with:

> The entry is the one ENTITY-CORE-PROTOCOL.md §5.2 names: the first entry of the presented capability's `grants`, in
> order, that passes every test of `check_permission`'s loop. A handler applies that entry's terms and no other's
> `[MUST]` (§5.2, *a handler applies the terms of the grant entry that authorized the access*). A handler that
> re-derives it runs that same loop over the same request; it never selects an entry by matching grant fields itself.
> Each result's read (step 6b) is a separate access with its own entry.

**`EXTENSION-SUBSTITUTE` §8, *The consult-cap*.** After *"checked by V7 §5.2 `check_permission`."* add:

> The `constraints` it narrows by are those of the entry that check matched (ENTITY-CORE-PROTOCOL.md §5.2: a handler
> applies the terms of the grant entry that authorized the access), never another entry's.

**`APP-CONVENTION-SHARE` §3.1, step 2.** Replace *"The issuance records (`ENTITY-CORE-PROTOCOL` §5.1) are where they are
found: each record holds its token, and the token names its grantee. This covers the §4.4 handshake token and every
`request`-minted token alike."* with:

> They are found as `ENTITY-CORE-PROTOCOL` §6.2 *Withdrawal reaches live connections* names them: every unrevoked root
> whose grantee is the member, through its issuance record or as a link of a chain stored authority rests on, the §4.4
> handshake tokens and every `request`-minted token alike. A naming that reports itself incomplete leaves the
> withdrawal incomplete; the sharer names again once the entry it could not judge is repaired or removed (§6.2).

**Versions and changelogs.** `EXTENSION-TREE` 4.17, `EXTENSION-QUERY` 1.12, `EXTENSION-SUBSTITUTE` 1.5,
`APP-CONVENTION-SHARE` 0.3.1, each a correction; each changelog names the core version that folds `-F` and `-G` as its
floor, and each `Depends` moves to it.

## §3 Realization (the application convention)

`APP-CONVENTION-SHARE` §3.1's withdrawal rests on: the policy write (`system/capability:configure`, core §6.2), the
naming (core §6.2 *Withdrawal reaches live connections*, exposed in process), and `system/capability:revoke` (core §6.2,
§5.1). This edit changes which roots the naming returns, by pointing at its home; no operation, parameter or grant is
added.

## §4 Read, and unchanged

| home | why it stands |
|---|---|
| `EXTENSION-COMPUTE` §5.2, §7.4 | its own proposal moves the budget and the content-store allowance to the authorizing entry |
| `EXTENSION-SUBSCRIPTION` §2.3, `EXTENSION-HISTORY` §4.2, `EXTENSION-COMPUTE` §4.1 | each calls `check_path_permission` or `check_caller_path`, and inherits G1 through the call |
| `APP-CONVENTION-SHARE` §1.1 | a share of one's own content omits `peers`; G1 makes it true on every route, and nothing in it changes |
| `APP-CONVENTION-SHARE` §3.1 step 1, the durable removed set | unchanged; step 2 selects among the roots named by the removed set, as before |

Searched by subject (*same grant*, *matching grant*, *re-evaluate grant matching*, *issuance records … found*, the
three dimension names together) over `specs/` and `guides/`.

## §5 What moves, per peer

Nothing beyond what core `-F` and `-G` already move. The query and compute handlers that read a dispatch entry were
read on disk at the three reference kernels on 2026-12-07 (`-G` §11.2), and G1's rows passed at all three in the pass
that closed `-G`. The share convention's consumers read the naming the core exposes, which returns what F3 names.

---

## §6 Folded — 2026-12-08

**§2 folds** at `EXTENSION-TREE` 4.17, `EXTENSION-QUERY` 1.12, `EXTENSION-SUBSTITUTE` 1.5 and `APP-CONVENTION-SHARE`
0.3.1, with core 0.8.4.10, which folds `-F` and `-G`. Each `Depends` that names a core version moves to 0.8.4.10;
`EXTENSION-QUERY`'s read `v7.9+`, a number from before the core's current series. No row: each edit points at a core
rule whose rows are core `-F`'s and `-G`'s.
