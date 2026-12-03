# PROPOSAL — ROLE is a source: it keeps bundles, assignments and exclusions, compiles them into contributions, and mints nothing

**Status:** DRAFT 1 — 2026-11-12. **HELD — do not build, do not route. It rests on a DECLINED core proposal** (`-B`, core `declined/`). Its deletions stand; its compile target does not. ROLE compiles to the landed policy table through `configure`, with no core change, as set out in `REVIEW-2026-11-12-WHY-THE-CORE-WORKS-HOW-ROLE-GOT-INTO-IT-AND-ROLE-ON-THE-KERNEL-WITH-NO-CORE-CHANGE` §3 (open items O-1 to O-4). DRAFT 2 is written on that design.
`PROPOSAL-ROLE-CAPABILITIES-ARE-DELIVERED-AT-THE-HANDSHAKE-A-DELEGATION-IS-MINTED-AT-THE-HOST-AND-BOTH-END-WITH-WHAT-THEY-WERE-MINTED-UNDER`.
**Proposes:** `EXTENSION-ROLE` 3.0. ROLE returns to what it was designed as, a management layer over capabilities:
named bundles, assignments and context exclusion. The capability handler issues, delivers and revokes.
**Tier:** extension (`EXTENSION-ROLE`), resting on the core proposal
`PROPOSAL-POST-0.8.3.33-B-ONE-MINT-MANY-SOURCES-A-PEER-S-GRANTS-ARE-THE-UNION-OF-DECLARED-SOURCES-AND-EVERY-RECORD-NAMES-ITS-WRITER`
(`entity-core-protocol` `docs/proposals/active/`).
**Target:** `EXTENSION-ROLE` whole; `GUIDE-ROLE` whole; `EXTENSION-GROUP` §6.3 (`remove_member` step 2).
**Byte format:** `system/role/assignment`: `assigned_by` and `assigned_at` become `written_by` and `written_at`, and it
gains optional `expires_at`. `system/role` (the definition) gains `written_by`, `written_at` and optional `expires_at`.
`system/role/exclusion` gains `written_by` and `written_at`. **Removed:** `system/role/derived-token-link`,
`re-derive` and its types, `delegate` and its types, and every role-derived token path. ROLE writes
`system/capability/contribution` entities (core) at `system/capability/sources/role/{peer_pattern}`.
**Rests on:** the core proposal's sources, contributions, issuance set, loss marking, withdrawal and record rules ·
core §6.2 rules 1 and 2 · core §5.7 `delegation_caveats` · core `delegate`.
**Configuration space:** the role source's ceiling and `delegation_caveats` (the owner's, in the source record), and
the default role. No other choice.
**Term:** compile — derive the role source's contributions from the admitted role records, deterministically
**Term:** admitted record — a role record this peer accepts as conferring authority (§3)
**Provenance:** a review of ROLE's growth from its first version, and of how a peer is associated with its grants;
the attacks are in §6.

---

## §0 What ROLE is for

ROLE's first version said it plainly: *"Roles are a management abstraction over the capability system … They do not
replace capabilities — grants remain the enforcement mechanism."* It defined no handler and minted nothing. Later
versions added a handler that minted role-derived tokens itself, and every mechanism a mint needs followed:
linkage entities, a re-derive cycle with grace windows, two delivery mechanisms (neither of which delivers to an
assignee with no capability), a startup derivation path, its own delegation. The core proposal gives an extension a
road through the capability handler. **ROLE takes it, and keeps only what is ROLE's.**

## §1 What ROLE keeps

- **Role definitions** at `system/role/{context}/{role_name}`: a named set of grant entries, with templates
  (`{context}`, `{peer_id}`) resolved at compile.
- **Assignments** at `system/role/{context}/assignment/{peer_id_hex}/{role_name}`, several roles per peer.
- **Exclusions** at `system/role/{context}/excluded/{peer_id_hex}`.
- **The default role** for unknown peers (§4.7's initial-grant policy, with its context named).
- **Operations:** `define`, `assign`, `unassign`, `exclude`, `unexclude`. Each writes or removes a record. None mints.

## §2 Compile

ROLE is the source `role`. The owner declares it at `system/capability/sources/role` with `writer: "system/role"`, a
ceiling, and any `delegation_caveats`. **The contribution for peer P** at `system/capability/sources/role/{P}` holds
one entry per admitted assignment of P, in every context where P is not excluded:

- `grants`: the role definition's grants, templates resolved for that context and P;
- `written_by`: the assignment's writer and the definition's writer;
- `written_at`: the later of the two;
- `expires_at`: the earlier of the two records' `expires_at`, if either has one.

The default role compiles to `system/capability/sources/role/default` the same way, with the policy record's writer. **The default role carries no `{peer_id}` template.** Its grantee is unknown when it is compiled, and resolving a
template at issuance would put ROLE's templating into the core. An initial-grant policy naming a role whose grants use
`{peer_id}` is refused **400 `invalid_params`**. A per-peer grant for a peer is an assignment.
**Compile is a function of the admitted records.** Running it twice gives the same bytes. It runs **after any change
to `system/role/`, by any write path**: a write that bypassed it would leave a contribution wider than the records.

The capability handler does the rest (core): the handshake and `renew` deliver the union, and a loss marks the
grantee's tokens, so an `unassign`, an `exclude` or a narrowed definition takes effect at the grantee's next request.

## §3 Admission: what a record must satisfy to confer authority

- **Rule 1 (scope).** `define` and `assign` keep RL2: the caller's presented capability covers the role's grants,
  each side in its own frame (core §5.5a surface 4), else **403 `scope_exceeds_authority`**. `exclude` and
  `unexclude` are bounded the same way: the caller covers the grants the exclusion withdraws. **A caller cannot take
  away what it could not give.**
- **Rule 2 (time).** A record's `expires_at` is no later than its writer's presented capability. **An assignment
  made under a one-hour token lasts at most an hour**, whoever it names, the writer included. Durable assignments are
  written under durable authority.
- **Attribution.** `written_by` is the request's authenticated `author`, set by the handler, never by the caller.
- **Replication.** A record meant to replicate (ROLE §3.3: members syncing a group's role context) is **authored and
  signed by its writer**: `assign` and `define` accept the writer's signed record and keep the signature. A record
  that arrives by sync is admitted only if its writers' signatures verify and each writer's authority **at this
  peer** covers it under rules 1 and 2. A record not yet covered waits, and is judged again when its writer's
  authority here changes (core §4).
- **The startup path.** The owner writes records directly before any handler runs. They are the peer's own acts,
  attributed to the local peer, and admitted.

**ROLE's records are written only through ROLE's operations or the startup path.** A raw `tree:put` there is a
grant of administration over the context, and a bad grant is a bad grant. `EXTENSION-GROUP`'s `remove_member` calls
`unassign`, never deletes an assignment directly.

## §4 What leaves ROLE, and what replaces it

| leaves | replaced by |
|---|---|
| the role-derived token and its mint (§5.1 step 5) | the capability handler's one mint (core §1) |
| the linkage entity (§2.4) and the token storage paths | the capability handler's issued-token record (core §2) |
| `re-derive`, its ordered writes, grace window, skip-and-continue | compile, plus core's loss marking |
| both delivery mechanisms (§5.5) | the handshake and `renew` (core §4.4) |
| the startup derivation path (§4.5) | the owner writes records; the handshake mints |
| `:delegate` (§5.6), SI-19 to SI-22 | core `delegate`, bounded by the source's `delegation_caveats` |
| §5.1's *"role-derived caps survive controller revocation"* and *"local-peer-keypair rotation invalidates outstanding role-derived caps"* | gone with the token. A record stands within its own `expires_at`; a compromised writer is undone by the owner (core §3) |
| §5.3 token lifetime | core: the token's `expires_at` is the least among its entries |
| §6.4, §6.4.1, the exclusion sweep (layer 1) | compile drops the contribution; core marks |
| §6.6 assign/exclude atomicity | compile is one function of the records; there is no check-then-mint to race |

**Kept from §6:** layer 2 becomes compile's rule (no contribution for an excluded peer), and layer 3, a context
handler's own check, stays optional.

## §5 Required checks

| id | setup | must observe |
|---|---|---|
| **R-1** | assign P role R | P's next handshake or `renew` grants R's resolved grants |
| **R-2** | unassign | P's next request **403 `capability_revoked`**; `renew` delivers without R |
| **R-3** | exclude P in context X | as R-2, for every role in X; roles in other contexts unaffected |
| **R-4** | `define` narrows R | every assignee as R-2 |
| **R-5** | `define` widens R | assignees' tokens stay valid; `renew` delivers the wider set |
| **R-6** | a caller with a token expiring at T assigns itself R | the assignment's `expires_at` ≤ T |
| **R-7** | a caller assigns or defines beyond its capability | **403 `scope_exceeds_authority`** |
| **R-8** | a narrow caller excludes a peer holding a broad role | **403 `scope_exceeds_authority`** |
| **R-9** | a synced assignment whose writer has no authority at this peer | P gains nothing here; once the writer is granted it here, P gains it |
| **R-10** | a raw `tree:put` deletes an assignment | as R-2 |
| **R-11** | the owner undoes the assignment's writer | as R-2; the response lists P |
| **R-12** | an unknown peer | receives the default role's grants |

## §6 The attacks that shaped it

- **Laundering a temporary token** into a permanent self-assignment. Closed by rule 2 on records.
- **`define` then `assign` to give anything.** Both under RL2: a caller can give only what it holds.
- **A narrow caller excluding a broad role.** Exclusion is bounded by rule 1.
- **Replication as escalation.** A peer that compiled every synced record would give anyone able to write a
  replicated context authority on every peer replicating it. Admission is local.
- **A definition's writer undone, the assignments not.** Entries name both writers.
- **Stale contributions after a bypassing write.** Compile runs on any change to `system/role/`.
- **A templated default role.** Its grantee is unknown at compile. Refused, rather than moving templating into
  the core.
- **A role widened after assignment.** Who holds a role and what a role grants are separate records, each bounded
  by its own writer. That composition is the intent.

## §7 Open questions

- **Q1 — attribution under sub-dispatch.** When `EXTENSION-GROUP`'s handler calls `assign` on a member's behalf, is
  `written_by` the group handler's caller or the handler? Attribution is only useful if it names the key that would
  be compromised, which argues for the original caller. The core's sub-dispatch rules decide what is available.
- **Q2 — identity principals.** *Answered by the core's aliases:* an assignment's target is a peer hash or a principal
  id, and ROLE compiles it to a contribution keyed by that id. The principal extension aliases the principal's
  current keys (`PROPOSAL-A-PRINCIPAL-IS-A-HASH-CHAINED-LOG-AND-ITS-KEY-STATE-IS-THE-FOLD-OF-THE-EVENTS-HELD` DRAFT 2
  §9). ROLE fans out nothing, and rotation never touches ROLE's records.
