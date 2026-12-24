# PROPOSAL — `EXTENSION-ROLE`: a role mints only under a caller's capability, refuses at issue what its holder could not use, and declares its grant

**Status:** **IMPLEMENTED — folded 2026-12-21 as `EXTENSION-ROLE` 2.11, with Amendments 1–3**, and `GUIDE-ROLE` 1.1. **Fold evidence:** R1–R3 built at two implementations, and the rows of §5 and §10.4 agree on the wire at both (`behavioral_role` `sha256:78ed7bd1ea40cbf223dbbf107bd1d98725034ab889c977508800277be14cace3`, 32 P at each; `capability` `sha256:b392bdcb7905a4382f67f612db35b28d8132a8fd7c37efd008794fb34bd921e0`, 36 P at each), with `CAVEAT-MINT-11` satisfied in process at three (§8.4's satisfaction mode). DRAFT 1 — 2026-12-10. ⛔ **R1 is a security fix to landed text.** For build. **Amendment 1 — 2026-12-10 (§8): R1's second rule scoped to what landed §1.3 says role data is, §4.7's policy named administration, R4's signature keep stated, and three readings confirmed.** **Amendment 2 — 2026-12-11 (§9): R3's refusal is `403 capability_expired`.** **Amendment 3 — 2026-12-20 (§10): `peers` takes no template, and `define` judges a grant readable before RL2 measures it (`400`, as the core's mint does).** R1 and R4 are behaviour at a
peer that installs ROLE, and R2 and R3 move the code a caller receives. It folds when two implementations have built
R1–R3 and the rows of §5 agree at them. R2 and R3 rest on `PROPOSAL-POST-0.8.4-N-A-MINT-AT-A-CALLER-S-REQUEST-PASSES-ON-NO-MORE-THAN-THE-CAPABILITY-COULD`
(`entity-core-protocol`) and fold with it or after it.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-ROLE` 2.10 → 2.11: §4 (its observer paragraph), §4.1 (the manifest), §5.5, §5.6, §8.2, §9.6 (with Am. 3's readability step); `GUIDE-ROLE` (the two
paragraphs that offer the observer route).
**Requirement:** every token ROLE mints stands under a capability a caller presented to a ROLE operation; a caller is
told at the operation what the chain walk would refuse to the token's holder; and ROLE's own code declares the grant
its writes need.
**Rests on:** `ENTITY-CORE-PROTOCOL` §6.2 *Mints at a caller's request* (rules 1–3, and rule 4 as `-N` proposes it) ·
§6.2 *Authorization on `revoke`* (*"`revoke`'s resource is the marker it writes"*) · §5.5 (the chain walk) · §5.7
(`delegation_caveats`) · §6.8 rows 1 and 2, *Autonomous writes* and *Peer-level writes* (as `-C` Am. 8 rules them) ·
`EXTENSION-ROLE` §4.3 (RL2), §5.5, §5.6, §6.1.
**State:** no new type, field or operation. One code use is new to ROLE (`403 capability_expired` at `delegate`), and
it is the core's code.
**Configuration space:** none. R1 removes a choice (§8.2's observer route), and no other choice moves.

---

## §0 The four items

| | what | verdict | where it came from |
|---|---|---|---|
| **R1** ⛔ | §8.2 and §9.6 let an implementation observe a role definition written by tree `put`, or arriving by sync, and run the `re-derive` cascade for it | **Removed.** That cascade mints with no caller, so nothing bounds it | arch B-515 (§8.2's observer route *"runs `re-derive` with no caller at all"*); read in one implementation's source, §1.4 |
| **R2** | §5.6 `delegate` issues B's child to C, and never reads the delegation caveats B's role capability carries | **`delegate` refuses at issue what the chain walk would refuse at C's every use** | arch B-517 (b), B-516 (f); an implementation's reading from building `-N` |
| **R3** | `define`'s cascade and `re-derive` under a presented chain whose caveats deny the mint | **The whole operation is refused before its first write.** §5.5's skip-and-continue covers a failure that belongs to one assignee, never a denial read from the caller's chain | arch B-516 (b), (c) |
| **R4** | ROLE's own code writes revocation markers (layer 1, §6.1; `unassign`, §6.4.1; the cascade, §5.5) and declares no grant | **ROLE declares the least grant its own writes need**, and writes a marker through `system/capability:revoke` | arch B-515 ① |

**Homes of R1's route** (enumerated by subject, not by its words): `EXTENSION-ROLE` §4 (*"role-extension paths"*), §8.2, §9.6;
`GUIDE-ROLE` (two paragraphs). Searched across `specs/` and `guides/` for an observer, a mutation trigger and
*on observation*. No other extension has the shape.

**Landed:** core §6.2 *Mints at a caller's request*, read whole, rules 1–3. A mint at a caller's request is bounded by
the capability the caller presented, and a handler that mints on its own behalf is bounded by its own grant. It names
no third road, so a mint with neither is outside what core describes. §6.8 *Peer-level writes* and *Autonomous writes*:
a handler's own code runs under its grant. §6.2 *Authorization on `revoke`* gives the resource a marker write is
authorized on. §5.5 already refuses at use everything R2 refuses at issue. Core decides every item, so none of them
goes to core. Each is ROLE's own text, saying how ROLE uses what core states.

## §1 R1 ⛔ — a definition ROLE did not admit mints nothing

### 1.1 The defect

§8.2: *"Implementations that prefer the looser write surface MAY observe role-definition tree mutations via tree-sync
subscription … and trigger `re-derive` on observation."* §9.6 repeats it as *"defense-in-depth for misconfigured
deployments"*.

A `re-derive` mints a token for every assignee of the role, with the definition's grants, signed by this peer. `define`
and `re-derive` are each judged by RL2 against the caller's capability (§4.3 step 5, §9.6), so whoever asked can
already pass on what is minted. **The observer route has no caller.** What it reads is a definition, a tree entity that
any holder of `put` on `system/role/{context}/{role}` can write, and that sync can deliver from another peer. Nothing in
the definition says who wrote it, so there is no capability for RL2 to read. The cascade therefore has nothing to be
bounded by. Core §6.2 gives a mint two bounds, the presented capability and the minting handler's own grant, and this
route has neither. *"Defense-in-depth"* has it backwards: the route turns tree `put` on one path into tokens this peer
signs, carrying grants the writer chose.

### 1.2 Why it is security

Write access to `system/role/{context}/{role}` becomes, for every assignee of that role, authority the writer never
held. Through sync, an assignee can be any peer that holds the definition. §9.6 already says *"a peer that can mutate
`system/role/{context}/{role_name}` can silently change downstream grants for every assignee"*. It then hands that
power to a road that checks nothing. The same shape is ruled for three other extension sites in arch B-526: standing
authority armed from a record any holder of tree `put` on its path can write. This is a fourth site.

### 1.3 The rule

- **ROLE mints only at `assign`, at `define`'s cascade, at `re-derive` and at `delegate`, each under the capability its
  caller presented `[MUST]`.** No other road mints a role-derived token, and no road runs a cascade with no caller.
- **A definition or an assignment written other than by ROLE's own operations changes nothing ROLE has issued, and
  confers nothing `[MUST]`.** It
  binds where any tree `put` binds. Assignments made after it read it at `assign`, under that caller's RL2. A deployment
  that wants existing assignees re-derived against it calls `re-derive`, under a capability that covers it.
- §9.6's warning stands. Granting tree `put` on `system/role/...` still opts the writer out of the cascade, and now it
  opts out of nothing more.

### 1.4 Proposed text

- **§4**, the paragraph *"Implementations MAY observe direct tree-mutation arrivals on role-extension paths and trigger
  the equivalent cascade as a defense-in-depth fallback …"* becomes: *"A role entity written other than through this
  handler, whether by a direct `tree:put` or by sync, mints nothing and triggers no cascade `[MUST]` (§8.2). An exclusion
  that arrives so still propagates as §6.5 says: it removes authority and confers none."* That paragraph is the
  broadest home of the route: *"role-extension paths"* covers an assignment as well as a definition, and a cascade
  on a planted assignment would mint a role token directly.
- **§8.2**, the second paragraph (*"Implementations that prefer the looser write surface MAY observe …"*) becomes:
  *"A definition written other than by `define` — a direct `tree:put`, or one that arrives by sync — triggers nothing
  `[MUST]`. A cascade mints for every assignee, and with no caller nothing bounds it (`ENTITY-CORE-PROTOCOL.md` §6.2
  *Mints at a caller's request*). A deployment that wants assignees re-derived against such a definition calls
  `re-derive`, which RL2 judges against its caller."*
- **§9.6**, *"Implementations MAY observe direct tree-mutation arrivals on role-definition paths and trigger the
  equivalent `re-derive` cascade as a defense-in-depth fallback for misconfigured deployments — but this is OPTIONAL,
  not a conformance MUST."* becomes *"An implementation MUST NOT run a cascade for a definition it observes being
  written: the cascade would mint with no caller (§8.2)."*
- **`GUIDE-ROLE`**: the paragraph offering *"a tree-mutation observer"* as an alternative, and the sentence after
  *"automatically triggers `re-derive` cascade on definition mutation"* that names the observer, are removed. Each is
  replaced by a pointer to §8.2.

### 1.5 What moves

- **Py moves.** `_RoleDefinitionWatcher` (`entity_handlers/role.py`, read at py (2026-12-10) on 2026-12-10) fires on any
  `system/role` entity written other than by the role handler, a sync arrival included. It runs
  `_re_derive_role_internal` with `caller_grants` set to a wildcard (`handlers`, `resources` and `operations` each
  `include: ["*"]`). Its comment calls the cascade *"wildcard-authorized within the role extension"*. The watcher is
  removed. Py's exclusion watcher, which only removes authority, does not move.
- **Go and rust:** no observer route was found. The search was `ext/role` at go (2026-12-10) (for a watcher, an
  observer, or a hook on a definition) and `extensions/role` at rust (2026-12-10) (its hooks are the exclusion sweep).

## §2 R2 — `delegate` refuses at issue what C could never use

### 2.1 The reading

§5.6 step 6 issues C's delegation capability with `parent` set to B's role-derived capability. Under `-N` rule 4, that
role capability carries the delegation restrictions that remain on the chain that minted it: `max_delegation_depth`,
and `max_delegation_ttl` where one is in force. `delegate` never reads them. Where they deny the child, `delegate`
answers B `200`, and the chain walk refuses C at every use (core §5.5, §5.7). B is the only party who could act on that
refusal, and B was told the delegation worked.

### 2.2 The rule

- **`delegate` reads the delegation caveats of the chain the child joins, the child standing where it will stand, and
  refuses before its first write what the chain walk would refuse at use `[MUST]`:** a caveat that denies the child,
  **`403 capability_denied`**. The child's `expires_at` is set within the chain's least `max_delegation_ttl` (core
  §6.2 rule 4's clamp, applied to the child). A child left with no lifetime by that clamp is refused **`403
  capability_expired`** (core §6.2 rule 2).
- Why at issue: core `delegate` gives its child to its own caller, who is the party a refusal at use reaches. ROLE
  `delegate` gives B's child to C. A refusal that can reach only a party who cannot act on it is given at the
  operation that can still refuse. `EXTENSION-CONTINUATION`'s INSTALL-CAVEAT-1 refuses at install for the same reason.
  This is ROLE's own contract with its caller and adds nothing to the chain walk, which already refuses.

### 2.3 Proposed text

§5.6 *Mechanics*, a step **5a** after step 5:

> 5a. **The child is judged where it will stand `[MUST]`.** Before anything is written, the handler applies
> `ENTITY-CORE-PROTOCOL.md` §5.7's delegation caveats to the chain the child joins: the selected parent and every link
> above it, with the child as the leaf. A caveat that denies the child is **403 `capability_denied`**. The child's
> `expires_at` is no later than its `created_at` plus the chain's least `max_delegation_ttl`, and a child that limit
> leaves with no lifetime is **403 `capability_expired`** (`ENTITY-CORE-PROTOCOL.md` §6.2 *Mints at a caller's
> request*, rule 2). C could never use such a child, and only B can act on the refusal, so B gets it at issue.

## §3 R3 — a denial from the caller's chain refuses the whole operation

### 3.1 The reading

§5.5's *RL2 failure mid-cascade (MUST, skip-and-continue)* is about a failure that belongs to **one assignee**: a
peer-specific template that makes that assignee's grants exceed the caller's authority. A delegation caveat on the
caller's own chain (for example `max_delegation_depth: 0`) denies every mint the cascade would make. Read as
skip-and-continue, it answers `200` with every assignee in `skipped_grantees` and nothing done. The text does not say
which reading applies, and the two answers differ on the wire.

### 3.2 The rule

- **A denial read from the presented chain belongs to the caller, so `define` and `re-derive` refuse the whole
  operation with it before their first write `[MUST]`**: **`403 capability_denied`**, as `-N` §11 rules for a cascade.
  `define` writes no definition.
- **The refusal depends on the request alone, whether or not the role has assignees `[MUST]`.** A chain that would
  deny a mint of the definition's grants refuses `define` even for a role with no assignee yet, and `re-derive` the
  same. Read the other way, the answer would turn on whether assignments exist. That is a store read placed ahead of
  the request's own refusal, and it tells a caller who cannot read the assignments whether there are any. A definition
  whose grants are empty passes nothing on and is not refused by this.
- **Skip-and-continue covers only a failure that belongs to one assignee**: RL2 against that assignee's resolved
  grants, or that assignee's exclusion.

### 3.3 Proposed text

§5.5, the *RL2 failure mid-cascade* bullet gains a first sentence: *"A delegation caveat on the caller's presented chain
that denies the mint is not one assignee's failure. It refuses the whole operation, **403 `capability_denied`**, before
its first write, and at `define` no definition is written, whether or not the role has assignees (`ENTITY-CORE-PROTOCOL.md` §5.7)."* The bullet's *"If RL2
fails for an assignee"* becomes *"If RL2 fails for one assignee"*.

## §4 R4 — ROLE declares the grant its own code needs

Under `-C` Am. 8, a write ROLE's own code makes is ROLE's and runs under ROLE's grant. That covers the layer-1 sweep,
`unassign`'s revocations, the cascade's revoke-after-issue and the bookkeeping. A grant that does not cover such a write
is a finding about the grant. ROLE declares none today.

- **ROLE only ever adds revocation markers.** It writes each one through `system/capability:revoke`, which is
  authorized on the marker it writes and unbinds nothing. It never writes one with tree `put` over
  `system/capability/revocations/*`, since core §6.2 makes `put` there administration. `revoke` is keyed by hash, so the
  grant cannot say *only the tokens ROLE minted*. That residual is availability, bounded by ROLE's own text, and never
  an escalation.
- A mint writes its own issuance record as part of the mint, as core `request` does, so no `put` on
  `system/capability/issued/*` is declared.

**Proposed text.** §4.1's manifest gains:

```
  internal_scope: [
    {handlers: {include: ["system/tree"]},
     resources: {include: ["system/role/*", "system/capability/grants/role-derived/*"]},
     operations: {include: ["get", "put"]}},
    {handlers: {include: ["system/capability"]},
     resources: {include: ["system/capability/revocations/*"]},
     operations: {include: ["revoke"]}}
  ]
```

It is followed by: *"ROLE's own writes (its records, the tokens it stores, and the markers of §5.5, §6.1 and §6.4.1)
run under this grant (`ENTITY-CORE-PROTOCOL.md` §6.8 row 2). A marker is written through `revoke`, never by `put`."* In
§6.1, *"by writing a revocation marker for each at `system/capability/revocations/{hex(token_hash)}`"* becomes *"by
revoking each through `system/capability:revoke`, which writes its marker at
`system/capability/revocations/{hex(token_hash)}`"*.

**Open, not ruled here.** ROLE stores the tokens it mints under `system/capability/grants/role-derived/`, inside the
subtree where core keeps handler grants (§6.8 item 1), and `put` under `grants/` is administration (§6.2). The held
redesign (`PROPOSAL-ROLE-IS-A-SOURCE-IT-KEEPS-BUNDLES-ASSIGNMENTS-AND-EXCLUSIONS-COMPILES-THEM-INTO-CONTRIBUTIONS-AND-MINTS-NOTHING`)
removes the path. Until then, the grant above names the narrowest sub-prefix that covers it.

## §5 Rows

| row | input | expected | control |
|---|---|---|---|
| **ROLE-OBSERVE-1** (R1) | a role with one assignee B; a principal whose capability covers `put` on `system/role/{ctx}/{role}` and nothing in ROLE writes a definition there, granting `system/tree: put` on `/*` | **nothing is minted for B**: B's role-derived tokens are unchanged, and no new token exists under `grants/role-derived/{ctx}/{B}/` | `system/role:define` of the same definition by a caller whose capability covers it → `200`, and B's token is re-issued with the new grants |
| **ROLE-OBSERVE-2** (R1, §4) | a principal whose capability covers `put` on `system/role/{ctx}/assignment/*` and nothing in ROLE writes an assignment of an existing role to C | **nothing is minted for C**; no token exists under `grants/role-derived/{ctx}/{C}/` | `system/role:assign` of the same role to C by a caller whose capability covers it → `200`, and C holds a role-derived token |
| **CAVEAT-MINT-11** (R2) | a delegatable role (§5.6) assigned to B, presenting a leaf carrying `{max_delegation_depth: 1}`, so B's role capability carries `max_delegation_depth: 0`; then B's `system/role:delegate` of that role to C | **`403 capability_denied`**; nothing is written at C's role-derived path | the assignment presenting a leaf with no caveats; B's `delegate` → `200` |
| **ROLE-CHAIN-DENY-1** (R3) | `system/role:re-derive` of a role with two assignees, presenting a leaf that covers the role's grants and carries `{max_delegation_depth: 0}` | **`403 capability_denied`**; neither assignee's token changes | the same `re-derive` presenting a leaf with no caveats → `200`, `re_derived_count: 2` |

**Satisfaction mode:** each on the wire at a peer that installs `EXTENSION-ROLE`, and not applicable elsewhere, with
the extension named. ROLE-OBSERVE-1 reads the outcome through `system/tree: get` under a capability covering
`system/capability/grants/role-derived/*`. R4 has no row of its own. Each row above runs under the declared grant, and
a peer whose grant does not cover a marker write fails ROLE-CHAIN-DENY-1's control, where the cascade revokes the old
tokens.

## §6 What moves, per implementation

| | R1 | R2 | R3 | R4 |
|---|---|---|---|---|
| go (2026-12-10) | none found (§1.5) | unmeasured | unmeasured | IDENTITY's and ROLE's hooks run under each handler's grant (`-C` Am. 8, built). Whether ROLE's markers go through `revoke` is unmeasured |
| rust (2026-12-10) | none found (§1.5) | unmeasured | unmeasured | unmeasured |
| py (2026-12-10) | **moves**: `_RoleDefinitionWatcher` is removed | `delegate` never reads the role capability's caveats (its own reading, which raised R2): moves | unmeasured | the exclusion sweep ran with no capability (`-C` Am. 8's table): moves |

## §7 Review — the seven questions

1. **Rules added and removed.** Added: R1's MUST NOTs (§4, §8.2, §9.6), R2's refusal at issue, R3's whole-operation refusal and R4's
   declared grant. Removed: §8.2's MAY observer route and §9.6's fallback.
2. **Remove-one.** Without R1, tree `put` on one path mints signed authority for every assignee. Without R2, B is told
   `200` for a delegation C can never use. Without R3, a chain that denies everything answers `200` with nothing done.
   Without R4, a peer must guess the grant ROLE's sweep needs, and a guess of `put` on `revocations/*` is
   administration.
3. **Derivation.** Core §6.2's two bounds on a mint; §5.5 and §5.7's walk; §6.8's rows; who can act on a refusal.
4. **Defect first.** R1 was read in source, and R2 and R3 are an implementation's readings from building `-N`.
5. **The ledger.** `[MUST]`s: +6 (R1 ×3, R2, R3 ×2). `MAY` −2 (§4, §8.2). Rows +4. Fields 0.
6. **Reduction verdict.** Removal: one mint road and one optional mechanism go. R2 and R3 restate nothing; each points
   at the core rule it applies.
7. **Band and regime.** Band A, authority. R1 is a security fix. R2–R4 change when and to whom a refusal is given, and
   which grant bounds a write.

## §8 Amendment 1 — 2026-12-10: R1 scoped, §4.7 named administration, R4's signature keep, three readings

**Origin.** Two kernels building this draft. One found two landed roads that read role data a tree `put` could have
written, and asked how far R1's second rule reaches. The other found that R4's grant names nothing for the signature
ROLE keeps, and asked whether three of its readings are right.

**Landed:** `EXTENSION-ROLE` §1.3 and §1.3a.2: role data is load-bearing (*"creating an assignment derives capability
tokens"*), raw `tree:put` on role paths is *"permitted by the capability system if a deployment grants such
authority"*, and capabilities are the only enforcement. `ENTITY-CORE-PROTOCOL` §6.2 *Writing policy entries* rules the
same shape for core's own records and cites ROLE §1.3 as the pattern: write authority there *"is authority over
everything an entry there can grant … Grant it as you would grant administration"*. §6.2 *The signature handler*: *"A
kept signature lasts as long as the peer holds its target"*, *"No operation removes a kept signature at a keeper's
request"*, and a peer SHOULD NOT grant tree write under any `system/signature/` path, *"to its own handlers
included"*; a handler in the peer's own process reaches `keep` through its execution context, under `keep`'s contract.
§6.5 *Who keeps a signature*. Landed text decides every item here.

### 8.1 R1's second rule, scoped

§1.3's second bullet, *"A definition or an assignment written other than by ROLE's own operations changes nothing ROLE
has issued, and confers nothing `[MUST]`"*, said more than R1's defect. The defect is a mint with no caller. Role data
that a deployment let someone write by `put` is still role data, as landed §1.3 says, and the roads that read it each
have a bound of their own. **The bullet becomes:**

- **A definition or an assignment written other than by ROLE's own operations triggers nothing and changes nothing ROLE
  has issued `[MUST]`.** No road mints because it was written.
- **It is role data, and the roads that read role data read it** (§1.3), each under its own bound: `assign` and
  `re-derive` under RL2 against their caller's capability, `delegate` under the delegating holder's chain, and §4.7's
  resolver under the deployment's policy (§8.2 below).
- Who may write role data by `put` is the deployment's grant, and §1.3 and §9.6 already say what granting it gives up.

So for a kernel's two roads: §4.7's resolver reading `default_role`'s definition is not R1's, and `re-derive` minting
for every assignment under the role's prefix, a planted one included, is not R1's either. Each mint is bounded by
`re-derive`'s caller, and whoever wrote the assignment held what §8.2 below calls administration of that role. Neither
road moves. The observer route alone is removed. ROLE-OBSERVE-1 and ROLE-OBSERVE-2 stand as written: they check that
the **write** mints nothing, and they read the outcome before any caller acts.

### 8.2 §4.7's policy and the role it names are administration `[MUST]`

§4.7's initial grant policy decides what every unknown peer receives, and `default_role` names the role whose grants
they get. Neither names a stored capability: each **is** the authority it confers, as core's policy entries are. **§4.7
gains, after *"Implementations MUST use this path."*:** *"Write authority over `system/role/initial-grant-policy`, and
over the definition its `default_role` names, is authority over what every peer the policy admits is granted. Grant it
as you would grant administration (`ENTITY-CORE-PROTOCOL.md` §6.2 *Writing policy entries*)."* No mechanism is added.

### 8.3 R4: the signature ROLE keeps

ROLE keeps the local peer's signature over each role-derived token (§5.1, v2.5). That is the peer's own `keep`, reached
through the execution context under `keep`'s contract (core §6.2, §6.5 *Who keeps a signature*). **It needs no entry in
ROLE's grant, and ROLE writes nothing under `system/signature/` `[MUST NOT]`.** R4's grant stands as written. A kept
signature is never removed by its keeper. When ROLE stops holding a token, the signature becomes collectable, and when
it is collected is the store's. **§5.1's comment** *"The signature lasts while the token is held; unassign, re-derive
and exclusion end it."* **becomes** *"The signature lasts while the token is held. Unassign, re-derive and exclusion end
the holding, and the signature is then collectable (`ENTITY-CORE-PROTOCOL.md` §6.2, *A kept signature lasts as long as
the peer holds its target*). ROLE never unbinds it."* A kernel whose sweep unbinds `system/signature/*` moves, and drops
that path from ROLE's grant.

### 8.4 Three readings, confirmed

- **R3 with `PROPOSAL-POST-0.8.4-N-A-MINT-AT-A-CALLER-S-REQUEST-PASSES-ON-NO-MORE-THAN-THE-CAPABILITY-COULD` Am. 3.** A
  presented chain whose least `max_delegation_ttl` is zero leaves every mint an empty interval, so it is a denial read
  from the caller's chain: `define`'s cascade and `re-derive` refuse it before their first write. Confirmed.
- **CAVEAT-MINT-11's satisfaction mode.** On the wire where the peer under test receives B's `delegate` authored by B.
  Where B's `delegate` cannot be authored on the wire at that peer, the row is satisfied in process and says so (the
  same refusal, the same nothing written at C's path).
- **IDENTITY's `configure` under a chain that can mint nothing.** The principle R3 applies is one rule, not ROLE's: an
  operation whose effect is a mint at its caller's request, under a presented chain that denies every such mint, is
  refused before its first write, because nothing it stores could ever be used. IDENTITY's text is reworked with the
  identity cluster, and it states this there; the code is the one R3 answers.

### 8.5 What moves

| | §8.1 | §8.3 |
|---|---|---|
| a kernel that treated R1 as covering the resolver and `re-derive` | builds nothing for them | — |
| a kernel whose sweep unbinds `system/signature/*` | — | stops, and drops the path from ROLE's grant |

## §9 Amendment 2 — 2026-12-11: the code R3 answers

**Origin.** Two kernels built §8.4's first and third readings and each answered `403 capability_expired`. §8.4 named no
code, and its words *"a denial read from the caller's chain"* could be read as `capability_denied`.

**Ruled: `403 capability_expired`.** It is landed `ENTITY-CORE-PROTOCOL` §6.2 *Mints at a caller's request* rule 2 (a
mint whose `expires_at` would not be later than its `created_at`), applied before the first write as
`PROPOSAL-POST-0.8.4-N-A-MINT-AT-A-CALLER-S-REQUEST-PASSES-ON-NO-MORE-THAN-THE-CAPABILITY-COULD` Amendment 3 rules. A
caveat in the chain that forbids the mint is a different condition, and it answers `403 capability_denied`. Where both hold,
the caveat comes first, as `-N` §2 item 8 orders them. The same code holds at `EXTENSION-IDENTITY`'s `configure`, whatever its
`controller_grants` holds (`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §23.4).

**Proposed text.** §8.4's first bullet, *"so it is a denial read from the caller's chain"*, becomes *"so it is refused
from the caller's chain, `403 capability_expired` (core §6.2 rule 2)"*. Nothing else moves. Both kernels that built it
already answer so.

## §10 Amendment 3 — 2026-12-20: `peers` takes no template, and `define` reads a grant before it measures it

**Origin.** Two questions. Can a role scope its grant to a named peer, or a list of peers (*this peer may only
call that one*)? And a kernel's question (G-18i-1): a definition naming
`peers: ["{peer_id}"]` derives a capability that authorizes nothing, because §5.2 does not substitute into `peers` and
core §3.6 makes the grant unreadable. The kernel offered three answers. (a) Substitute. (b) `define` refuses it. (c)
Withdraw the arm. Three kernels answer (b) today, with `403 scope_exceeds_authority`.

### 10.1 A literal peer-id, or a list of them, is admitted, and nothing changes for it

`peers` names the peer under test, the peer whose handler the request reaches (core §3.6, `extract_peer`). A role
grant whose `peers` is `["{P}"]` or `["{P}", "{Q}"]` for peer-ids `P` and `Q` scopes each assignee's token to those
peers, as written. That answers the first question, and it is landed text.

### 10.2 `peers` takes no template `[MUST]` (G-18i-1 (a), declined)

From what `peers` means, not from what is convenient to build:

1. **A template there scopes each assignee to its own peer, and the assignee already holds that.** A peer is the root
   of its own namespace (core §5.5). Whatever a role's grant authorizes at the assignee's own peer, the assignee can
   mint for itself. A delegated copy reaches nothing the assignee could not grant directly. The template would add no
   authority, so it has no use to design for.
2. **The variable has no peer-id to give.** §5.2 substitutes `{peer_id}` as the lowercase hex of the assignee's
   identity-entity hash (§1.3a.1), not a Base58 peer-id. An assignee may be an identity with several agent peers
   (`EXTENSION-IDENTITY`), so no single peer-id is its value.

§5.2's *"not `peers`"* stands. A `peers` value is `*` or a peer-id (core §3.6), and a role definition is held to that
when it is written (10.3).

### 10.3 `define` reads each grant before RL2 measures it `[MUST]` (G-18i-1 (b), with the core's order)

**Proposed text**, in §9.6's first bullet, before *"performs RL2"*: *"first judges each proposed grant readable as
`ENTITY-CORE-PROTOCOL` §3.6 *A grant the verifier cannot read grants nothing* states it, else **`400
invalid_request`**, or **`400 unsupported_key_type`** where the only defect is a `peers` value that decodes as a
peer-id in a form §1.5 does not admit. Nothing is written. Then it"*.

**Why the code moves.** The core runs the readability test *before the subset bound, so `403
scope_exceeds_authority` is reserved for real excess* (§3.6, at mint). A definer whose capability is `*` has the
authority, and a `403` tells them they lack it. A role definition is where a mint's grants are written down, and
everything derived from it is minted under core §3.6. So the bytes are judged at the same point in both places.
**Three kernels move from `403` to `400` at `define`.** One wire row asserted the `403`: the template arm of `ROLE-TEMPLATE-DIMENSIONS` (`peers: ["{peer_id}"]`). It restates to `400 invalid_request`, as do the in-process rows that assert it (one kernel's `define_refuses_a_peers_template_from_every_definer`), with their controls unchanged. *(Corrected the same day: the first text said no wire row drove it.)*

### 10.4 Row

| row | input | expected | control |
|---|---|---|---|
| **ROLE-DEFINE-READABLE-1** (10.3) | `system/role:define` of a definition with one grant whose `peers` is `["{peer_id}"]`, by a caller whose capability covers `*` on every dimension | **`400 invalid_request`**. No definition is written, and no assignee's token changes | the same definition with `peers: ["{P}"]` for a literal peer-id `P` → `200`. The assignee's re-derived token's grant carries `peers: ["{P}"]` as written |

**Satisfaction mode:** on the wire at a peer that installs `EXTENSION-ROLE`, as §5's rows.

**Rests on:** core §3.6 (`peers`; *A grant the verifier cannot read grants nothing*, at mint), §5.5 (a peer roots its
own chain) · ROLE §1.3a.1, §5.2, §9.6 (RL2). Adds no type, field, operation or code: both codes are the core's.
**Configuration space:** none. **Folds** with this proposal (two implementations, the rows agreeing).

**Built at two kernels, 2026-12-20:** `ROLE-DEFINE-READABLE-1` and the restated `ROLE-TEMPLATE-DIMENSIONS` arm agree
on the wire at both, each red when RL2 runs first. Amendment 3's part of the fold condition is met. The proposal still
folds with core `PROPOSAL-POST-0.8.4-N-A-MINT-AT-A-CALLER-S-REQUEST-PASSES-ON-NO-MORE-THAN-THE-CAPABILITY-COULD`,
which waits on formalization's model of its open item.
