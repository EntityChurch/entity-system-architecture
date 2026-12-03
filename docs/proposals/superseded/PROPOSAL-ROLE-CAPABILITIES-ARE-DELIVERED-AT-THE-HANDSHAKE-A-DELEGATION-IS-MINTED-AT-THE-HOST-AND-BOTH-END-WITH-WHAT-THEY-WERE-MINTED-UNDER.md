# PROPOSAL — role capabilities are delivered at the handshake, a delegation is minted at the host, and both end with what they were minted under

**Status:** DRAFT 2 — 2026-11-11. **SUPERSEDED 2026-11-12** by `PROPOSAL-ROLE-IS-A-SOURCE-IT-KEEPS-BUNDLES-ASSIGNMENTS-AND-EXCLUSIONS-COMPILES-THEM-INTO-CONTRIBUTIONS-AND-MINTS-NOTHING`. ROLE no longer mints, so nothing here applies. Do not build. It was offered for build, from this draft and its core companion. It folds once, when
validated (§8). DRAFT 2 carries what the first build found (§9): no role-derived token is minted for the host itself, the
request may narrow a delegation's `expires_at`, and RD-DEL-4 is restated as what the wire can observe.
**Proposes:** a revision of `EXTENSION-ROLE` — role-derived tokens record `minted_under` and are delivered at the
handshake; `:delegate` mints at the host; the initial-grant policy names its context.
**Tier:** extension (`EXTENSION-ROLE`), with a core companion:
`PROPOSAL-POST-0.8.3.33-A-A-GRANT-MINTED-FOR-A-THIRD-PARTY-IS-PRESENTED-AT-ITS-GRANTER-ENDS-WITH-WHAT-IT-WAS-MINTED-UNDER-AND-IS-DELIVERED-AT-THE-HANDSHAKE`
(`entity-core-protocol` `docs/proposals/active/`).
**Target:** `EXTENSION-ROLE` §3.2 (reserved names: unchanged), §4.2 (`delegate-request`), §4.4a, §4.7, §5.1, §5.5
*Delivery*, §5.6 (whole), §7.1, §10.3, and the notice · `GUIDE-ROLE` §5.3, §6, §9.4, §14.3.
**Byte format:** `system/capability/token` is unchanged, and role-derived tokens and delegations now set its existing
`minted_under`. `system/role/delegate-request` loses `context` and `role`, which the resource path carries.
`system/role/initial-grant-policy` gains `default_context`. Two ROLE refusals are added: **403 `role_not_held`** and
**403 `delegator_excluded`**. One is withdrawn: **400 `delegator_must_be_local_peer`**. A `:delegate` naming the host is refused with the core's **400 `invalid_params`**.
**Rests on:** core §5.1 (markers, read at every link) · §5.5 *Root trust* · §6.2 *Mints at a caller's request*,
rules 1–3 · §4.4 and `connect:renew` · §5.5a surface 4 · and the core companion's two items: a third-party mint is
judged at its granter through its `minted_under`, and `held` delivers it. **Nothing here is designed that an
existing operation already does.** Revocation is the core's marker, delivery is the core's handshake, the bound on a
delegation is rule 1 against the presented token, and the cascade from a delegator to its delegations is rule 3.
**Configuration space:** `default_context` is a deployment value beside `default_role`. No choice that cuts reach.
**Term:** delegation — a role-derived token the host mints for C at B's request, under the role-derived token B presents
**Term:** core companion — the core proposal this one rests on, named under *Tier*
**Term:** host — the peer that holds a context's role definitions and mints its role-derived tokens
**Provenance:** an implementation review of `EXTENSION-ROLE` against three independent implementations, its code
claims re-checked at source: parts (b) and (c) and findings N4–N7. Its wording findings, parts (a), (d) and (e) and
the N2 and N7 sentences, landed as `EXTENSION-ROLE` 2.9. N1–N3 are implementation defects against a correct text,
and nothing here changes for them.

---

## §0 What is broken, and the one cause under three of the four items

**(c) Delivery delivers nothing.** §5.5's default mechanism subscribes to `assignment/{peer}/…`, and no lifecycle
operation changes that subtree. `:assign` names no delivery path at all. The assignee needs the token's bytes, since a
capability named only by hash is not presented (core §6.5). Every read needs a covering capability, though. On a
first `assign` the assignee holds none, and on a grace-0 re-derive the one it holds is revoked at the moment the read
is needed. **The review's proposed fix, a pull from `derived-tokens/{self}/` under a grant the role cap carries,
fails in exactly those two cases.** Only the session's own operations need no capability.

**(b) Excluding a delegate does not reach the delegation.** Today the delegation is minted and stored at B's peer and
chains to B's role token. It verifies only at the host O, where B's token is a root, and O holds neither it nor any
marker for it. **The fix is to mint where the token is verified.** But a token the host mints at B's request is
*"a token an extension mints on the caller's behalf"*. Core rule 3 then requires `minted_under`, and a presented
token carrying `minted_under` is refused. **N4 is the same rule seen from `assign`:** a role-derived token is an
extension mint for a third party. It records no `minted_under`, so revoking the assigner's capability reaches nothing.
**One core gap, and the companion closes it:** a third-party mint is presentable at its granter, and its
`minted_under` is checked there.

**N5** (the delegation's scope is framed at B and its parent at O) dissolves once O mints. **N6** (the policy names no
context) and **N7** (no check on the delegator) are local.

## §1 Item 1 — every role-derived token records what it was minted under (N4)

**§5.1 `derive_grants` step 5** gains `minted_under: hash(ctx.caller_capability)`, the capability the caller
presented to `assign`, `re-derive` or `define` (the cascade), and to `delegate` (§3). The startup-time L0 path (§4.5)
is the peer's own act and carries none (core §6.2).

**No role-derived token is minted for the host itself.** When the assignee is the host, the assignment is recorded and
no token is minted, at `assign`, at `re-derive` and in the cascade. The host already holds every authority in its
own context (core §5.5 *Root trust*). A token it minted for itself at a caller's request would be stored authority
(core §6.2 rule 3), which is never presented and is not a held grant, so it would grant nothing.

**Consequence, stated plainly.** When the capability an assigner presented is revoked, every role-derived token minted
under it ends, **403 `capability_revoked`**, at every use. A deployment re-derives under a live capability to
re-issue the tokens. This is rule 3's purpose: a compromised administrator's capability is revoked once, and that
reaches everything it caused. It is the same trade `configure` already makes. §5.1's paragraph *"Role-derived caps
survive controller revocation"* is untouched here. It is the identity seam, and it waits for the redesign.

## §2 Item 2 — role-derived tokens are delivered at the handshake and at `renew` (c)

**Replace §5.5's *Delivery* bullet** with:

> **Delivery (MUST).** A role-derived token, a delegation included, is a third-party mint (core §6.2). The host lists
> it in `held` on every `authenticate` response and every `connect:renew` for its grantee while it is unexpired and
> unrevoked (core §4.4), with the token, the host's identity and the host's signature in `included`. **That is the
> delivery: it needs no capability, so it reaches an assignee that holds none.** A grantee refused **403
> `capability_revoked`** under a role-derived token calls `renew` and receives the current set; this is §5.5's in-flight
> retry. A host MAY also signal a change through `EXTENSION-INBOX` (opt-in). The signal carries no token, and the
> grantee still obtains the token by `renew`.

**§4.4a** *"the assignee picks up whichever delivers first"* and **§5.5's multi-operational paragraph** *"the assignee
receives whichever delivers first"* become *"`held` lists every live token, and the assignee presents whichever covers
the request (§2.2)"*. **§7.1 step 1a–b:** a peer with an assignment in the context receives its role-derived tokens
in `held`. §7.1's derivation applies only to a peer with no assignment there (§7.3).

## §3 Item 3 — `:delegate` is minted at the host, under the token the delegator presents (b, N5, N7)

**§5.6 is replaced by:**

> **Mechanics.** B invokes `system/role:delegate` **at the host O**. The resource is B's own assignment,
> `system/role/{context}/assignment/{B_peer_id_hex}/{role}`, and the capability presented is B's role-derived token
> `T_B` for that role. That is what §5.6's opt-in grant names: `delegate` on `system/role/{context}/assignment/*`.
> The request carries `delegate` (C's identity hash), a literal `scope`, and an optional `expires_at`. The handler:
>
> 1. **B holds the role, under this token.** The assignment exists, and the linkage at
>    `derived-tokens/{B_peer_id_hex}/{role}` names `hash(T_B)`. Otherwise **403 `role_not_held`**.
> 2. **Neither party is excluded (layer 2).** If B is excluded in `context`: **403 `delegator_excluded`**. If C is:
>    **403 `assignee_excluded`**.
> 3. **`scope` is literal** (SI-20, unchanged): **400 `scope_must_be_literal`**.
> 4. **The mint is bounded by `T_B`** (core §6.2 rules 1–2). `scope` must be covered by `T_B`, judged in each side's
>    frame (§5.5a surface 4). Both are O's, since O mints the delegation and granted `T_B`. Otherwise **403
>    `scope_exceeds_authority`**. Its `expires_at` is no later than `T_B`'s and no later than the request's
>    `expires_at` if one is given. The role's TTL is not applied again, because `T_B` already carries it.
> 5. **O mints a root:** `granter: O`, `grantee: C`, `parent: null`, `minted_under: hash(T_B)`, `grants: scope`. It is
>    signed by O and kept at O's invariant pointer (§5.1), and stored at
>    `system/capability/grants/role-derived/{context}/{C_peer_id_hex}/{token_hash}`.
> 6. **§6.6's post-issue re-check** covers both B and C.
>
> If `delegate` names the host itself, the request is refused **400 `invalid_params`** before step 1 (§1).
>
> **Lifecycle — every case is a marker O already writes.**
> - **Exclusion of C:** layer 1 at O sweeps `role-derived/{context}/{C}/` and finds the delegation, because O is
>   where it lives.
> - **Exclusion of B, `unassign(B)`, re-derive of the role:** each writes `T_B`'s marker at O, and the delegation's
>   `minted_under` ends it (core §6.2 rule 3). B re-delegates under the new token if coverage must continue.
> - **Revocation of what `T_B` was minted under:** the recursion ends `T_B`, and with it the delegation.
> - **`expires_at`:** the core's validity predicate.
>
> **Delivery** is §5.5's: the delegation appears in C's `held` at O.

**Removed:** SI-19's locality invariant and **400 `delegator_must_be_local_peer`**, the B-rooted chain, and SI-22's
parent selection, because the parent is gone and the presented token is checked against the linkage instead. Also
removed: `delegate-request`'s `context` and `role`, which the resource carries (the selector-consistency rule, §4.2,
no longer has anything to compare). **§5.1's *"Scope of the claim"* paragraph** loses its `:delegate` interior-link
case. Every role-derived token is now a root wherever it is used.

**A delegation is not re-delegable through `:delegate`.** C's delegation is not a linkage-named token for an
assignment of C's, so step 1 refuses it. Raw core re-attenuation of it stays as the header says. It is not a
delegation-policy bypass, and it is bounded and revoked like any chain.

## §4 Item 4 — the initial-grant policy names its context (N6)

§4.7's shape gains **`default_context`**:

```
system/role/initial-grant-policy: {
  unknown_peer:      "anonymous-allow" | "anonymous-deny" | "recognize-on-attestation"
  default_context:   "<context>"     ; the context default_role is defined in, and the one layer 2 consults
  default_role:      "<role_name>"   ; a role at system/role/{default_context}/{default_role}
  identity_required: bool
}
```

The default role's grants are resolved by §5.2 with `{context: default_context, peer_id: <the connecting peer's
peer_id_hex>}`, exactly as an assignment's are (§4.6 determinism). Layer 2 consults
`system/role/{default_context}/excluded/{peer_id_hex}`. **`default_role` without `default_context` grants nothing.**
§10.3 becomes `default_context: "public"`, `default_role: "reader"`. All three implementations already carry
`default_context`. None resolves templates, and that half is new.

## §5 What is not here

N1–N3 are implementation defects, and §6.5, §5.5 and §2.2 already say the right thing. The identity seam (§1.5
RI1–RI3, §4.7 `recognize-on-attestation`, §5.1's controller paragraph, the *fleet* vocabulary) waits for the
principal redesign. §4.4's SHOULD on `unassign` is not raised.

## §6 Required checks — what an implementation must discriminate

Properties only. The fixtures, bytes and harness are the implementations'. **Every revocation check reads
`is_revoked`, never whether a path is bound.**

| id | setup | must observe |
|---|---|---|
| **RD-DLV-1** | O assigns B a role; B `renew`s | `held` lists T_B; B's request under T_B is accepted |
| **RD-DLV-2** | O re-derives at grace 0; B's next request is under T_old | **403 `capability_revoked`**; B `renew`s; `held` lists T_new, not T_old |
| **RD-DLV-3** | O unassigns B; B `renew`s | `held` omits T_B |
| **RD-MU-1** | A assigns B under C_A; O revokes C_A | T_B refused **403 `capability_revoked`** |
| **RD-DEL-1** | three peers O, B, C; B delegates to C at O | C's request at O under the delegation is accepted |
| **RD-DEL-2** | as RD-DEL-1; O excludes C | the delegation is refused at O, **403 `capability_revoked`** |
| **RD-DEL-3** | as RD-DEL-1; O excludes B / unassigns B / re-derives the role (three runs) | the delegation is refused at O in each |
| **RD-DEL-4** | B excluded; B invokes `:delegate` under T_B | no delegation is minted. Once layer 1 has run, the refusal is **403 `capability_revoked`** at dispatch. Where the exclusion is bound and T_B is not yet marked, it is **403 `delegator_excluded`** |
| **RD-DEL-7** | `delegate` names the host | **400 `invalid_params`**; no delegation is minted |
| **RD-SELF** | the host is assigned a role in its own context | the assignment is recorded; no role-derived token is minted for the host |
| **RD-DEL-5** | B presents a token other than its linked role token | **403 `role_not_held`** |
| **RD-DEL-6** | `scope` wider than T_B | **403 `scope_exceeds_authority`** |
| **RD-POL-1** | a templated default role, `default_context` set | the connecting peer's grant has `{context}` and `{peer_id}` resolved |
| **RD-POL-2** | `default_role` set, `default_context` absent | no role-derived grant |
| **RD-IA8** | an exclusion arrives by sync at a non-issuing peer holding a swept cap | `is_revoked` is true for it |
| **RD-MULTI** | B holds roles R1 and R2; re-derive R1 | R2's token is not revoked |
| **RD-SEC2** | the assign / exclude race | no token for which `is_revoked` is false while the exclusion is bound |

## §7 Open questions

- **Q1 — does an assignment carry `minted_under` at all? (reopened; core companion Q3).** Item 1 has two halves, and
  they are separable. **A delegation** (§3) is B's act under B's token, and it ends with that token; that half is not in
  question. **An assignment** is the context administrator writing a record at the host, from which the host mints a
  root token. Item 1 as drafted makes that token end with the administrator's presented capability. Three consequences
  are not yet weighed: (a) retiring or rotating an administrator's operational key writes markers on its controller
  capability (`EXTENSION-IDENTITY` §6.4), so every assignment that key made ends in routine operation, not only on
  compromise; (b) §5.1's normative paragraph *"Role-derived caps survive controller revocation"* becomes false under
  item 1, and this draft does not yet replace it; (c) the handover that exists, re-derive under a successor and then
  retire, also ends every delegation in each role it re-derives. The alternative is an assignment judged as a record:
  its authority checked at write time (RL2), its token re-minted from the record, and a compromised administrator's
  assignments ended by an explicit sweep. That would set it apart from `configure`, whose policy entries already carry
  `minted_under`. **Nothing here is ruled.** The draft keeps item 1 as written until it is.
- **Q2 — short-lived assigner capabilities.** Rule 2 already bounds a role token by the assigner's `expires_at` (§5.3
  item 4). An assigner acting under a short handshake token mints short role tokens. Does a deployment need a
  standing role-manager capability, and is that a guide matter?
- **Q3 — a change signal.** Is the opt-in inbox signal enough for a live session, or should `held` changes be
  signalled on the session itself? The latter is a core question, and the draft does not ask it.

## §8 Delivery and fold

Built by the reference implementations; the core companion is also read by the conformance anchor. **Fold** when two
implementations have built it and the checks above have run between them
(`GUIDE-CONFORMANCE` §5.3a disclosure at the fold).

## §9 What the first build changed (DRAFT 1 → DRAFT 2)

One implementation built DRAFT 1 and its core companion, and reported five points that did not build as written. They
are resolved here.

- **RD-DEL-4 could not be observed as stated.** Excluding B runs layer 1, which marks `T_B`, so B's `:delegate` is
  refused at dispatch before the handler's step 2 runs. Step 2 stays: it covers the interval in which an exclusion
  is bound and its sweep has not run, for example an exclusion that arrived by sync. The check now pins the property
  that matters, that no delegation is minted, and names the refusal each interval draws.
- **A host assigned a role in its own context got a token it could not present.** Core rule 3, split by grantee,
  makes such a token stored authority. That is correct, and the token is inert. §1 now says none is minted, and
  §3 refuses a delegation to the host, so no implementation mints an inert token and reports success.
- **A delegation's `expires_at`.** The request may narrow it, because attenuation always may. The role's TTL is not
  applied again, because `T_B` carries it.
- **Two readings of the core companion, answered there without a text change.** First, *validity* for a
  `minted_under` link is core §5.5's *Validity* predicate, the time interval, plus §5.1's markers. A signature is not
  verified again: the retained capability was verified when it was presented, and it is addressed by its hash.
  Second, a grantee is compared with `hash_equals` against the local identity hash. Core §4.5a item 1a pins the
  `system/peer` identity entity to the floor format, so the identity hash is one value on every connection. Core
  §1.5 keeps cross-format identity out of core verification. No multi-format comparison is needed, and none is added.

