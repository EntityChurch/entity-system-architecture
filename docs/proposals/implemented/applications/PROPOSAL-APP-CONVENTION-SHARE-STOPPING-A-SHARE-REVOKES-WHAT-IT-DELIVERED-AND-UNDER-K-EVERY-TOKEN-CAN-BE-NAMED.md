# PROPOSAL — `APP-CONVENTION-SHARE`: stopping a share revokes what it delivered, and under -K every token can be named

**Status:** IMPLEMENTED — folded at `APP-CONVENTION-SHARE` 0.3.0 with core -K at `ENTITY-CORE-PROTOCOL` 0.8.3.34 (2026-11-25), as DRAFT 1 with Amendments 1 and 2. Amendment 3 (2026-11-25) corrects the latency note it carried, whose reason was false; the note's rule stands and no version moves. Was: DRAFT 1 — 2026-11-20. **Lands with core -K** (`PROPOSAL-POST-0.8.3.33-K-LOSING-STATE-NEVER-WIDENS-AUTHORITY-A-ROOT-IS-HONORED-ONLY-WHILE-ITS-ISSUER-HOLDS-ITS-RECORD`, in `entity-core-protocol`): its §3.1 table rests on -K's issuance record, and the text it replaces is made false by -K's fold. Build against it now. One host has built the withdrawal half already, on -K's record. It folds when a second host withdraws the same way and the two agree on `SHARE-6` and `SHARE-11`.
**Tier:** application convention.
**Proposes:** `APP-CONVENTION-SHARE` §3.1 rewritten (the withdrawal), §1's withdrawal row restated, §8 `SHARE-6` rewritten and `SHARE-11` added. Version 0.2.x → the next minor (a MUST is added).
**Configuration space:** adds none.
**Rests on:** core §6.2 `configure` (the policy write) and its CAP-3/CAP-4 paragraphs · core §6.2 `revoke` and §5.1 markers (the only revocation authority) · -K §3.2 / §7 §5.1, the issuance record at `system/capability/issued/{hex(h)}` for **every** root the peer signs, `request` tokens included · core §4.4 `renew` and §6.2 `request`, which mint from policy as it stands · core tree `list` / `get` to read the records · `EXTENSION-NETWORK` `system/peer/session/{remote}`.`minted_capability`, an index beside the record (-K §9).

## 1. The problem

**Two hosts give one control two meanings.** Asked to stop sharing a folder with a person, one host writes the policy entry and then revokes every token it issued to that person that carries the withdrawn grant. The other writes the policy entry only, and prints a caveat: *a connection that already holds the grant keeps it until it is re-established.* Both hosts are honest about what they did. **But the person on the other side keeps reading in one product and not in the other**, and the two products implement one convention.

**The convention allows both, for a reason that -K removes.** §3.1's table says a `request`-minted token is *"not recallable: returned inline with no tree write, so the granter never holds the token hash and `revoke` cannot name it."* The second host built `unshare` on that sentence: a verb that cannot revoke what it is named after should not pretend to. **That reasoning was correct when it was written.** -K's proposed §5.1 text says *"A token `request` mints is recorded (§5.1) and returned inline. `revoke` ends it."* Every root the peer signs gets a record, keyed by its hash, holding the token, and the token names its grantee. Once -K folds, nothing outstanding is unnameable.

**And -K's companion-edit list (§9) does not name this convention.** The fold would have left §3.1's table false in a published convention. That gap is closed by this proposal and by one line added to -K §9.

## 2. The ladder

| step | what | rests on |
|---|---|---|
| 1 | stop granting new tokens | core §6.2 `configure`: remove or empty the member's policy entry (CAP-2, CAP-3) |
| 1 | name the tokens already delivered to that member | -K §3.2: `list` `system/capability/issued/`, `get` each bound token, read its `grantee` and grants. **Composition, step 2: nothing new** |
| 1 | end them | core §6.2 `revoke`: one marker per token (§5.1) |
| 1 | give the member back what was not withdrawn | core §4.4 `renew` and §6.2 `request`, which mint from policy as it now stands |
| 6 | what the screen says | the host's choice, bounded by §3.1's MAY / MUST NOT |

**No step is a hole.** Nothing is built.

## 3. The change

### 3.1 §1, the withdrawal row

*"For an `app/share/record`: the policy write plus a `revoke` of every token the sharer issued to the member that carries the withdrawn grant (§3.1). For an `app/share/publication` there is no grant to revoke, so withdrawal is UNLISTING and nothing else (§2.5)."*

### 3.2 §3.1, the table and the paragraph under it, replaced

> **Removing a member is a complete withdrawal `[MUST]`, and it takes two operations.**
>
> 1. **The policy write.** Remove or empty the member's policy entry (`ENTITY-CORE-PROTOCOL` §6.2). Every later `request` then fails subset-validation with `403 scope_exceeds_authority`, and every later handshake delivers no grant from it.
> 2. **The revoke.** `revoke` every root the sharer's peer issued to the member, and has not revoked, whose grants carry any grant the write removed. The issuance records (`ENTITY-CORE-PROTOCOL` §5.1) are where they are found: each record holds its token, and the token names its grantee. This covers the §4.4 handshake token and every `request`-minted token alike.
>
> **A root is revoked whole.** If it also carried a grant the member keeps, the member gets it back through `renew` (§4.4) or `request`, which mint from policy as it now stands. That is the cost of the withdrawal, and it is intended: policy is the authority and a token is one instance of it.
>
> **Run the policy write first.** A revoke that runs before the write can be undone by a renew that mints from the old policy.
>
> **What a UI may say.** *"Access ended"* only once every revoke in step 2 has been answered. Until then, or if any of them was refused or failed, it MAY say only *"no new access"*, and it MUST NOT present the withdrawal as complete. A host SHOULD return the outcome of both steps to the surface that asked, as a typed value. The sentence is part of the conformance contract, not wording.
>
> **Dropping an issuance record is not a withdrawal.** It ends the token too (§5.1), but it is not durable intent: nothing records that it was meant. Revoke.

**The latency note stays as it is:** nothing here quotes a withdrawal latency.

### 3.3 §8

| # | Vector | Asserts |
|---|---|---|
| SHARE-6 (rewritten) | the member holds a handshake token and a `request`-minted token, both carrying the shared grant. The sharer withdraws. Then: a later `request` → **403 `scope_exceeds_authority`**, and **each** prior token presented → **403 `capability_revoked`** | §3.1, both operations and both mint paths |
| SHARE-11 (new) | the member's token carries the withdrawn grant and a kept one. After the withdrawal that token → **403 `capability_revoked`**, and after `renew` the kept grant reads **200** while the withdrawn one reads **403** | §3.1, *revoked whole* and the road back |

**`SHARE-6` is the one that fails quietly at the sharer.** A host that skips step 2 sees its own later `request` refused and reports success. Only the member's prior token, presented, shows the difference.

## 3a. Realization — what each rule rests on

- *The withdrawal MUST* → `configure` (core §6.2) then `revoke` (core §6.2, §5.1), both existing operations.
- *Naming the tokens* → `list` and `get` over `system/capability/issued/` (-K §3.2, core tree §6.3). The sharing host needs a read grant over its own peer's `system/capability/issued/`. Reading it confers nothing, because a record is not authority (-K §3.2) and a token answers only to its grantee (core §5.2 step 3). What it does disclose is who holds what, so it is granted to the host and never to an app.
- *The road back* → `renew` (§4.4), `request` (§6.2).
- *The sentences* → none. They describe the two operations' answers.

## 4. Security — why the revoke is a MUST and not a host's option

- **The property.** A person who stops sharing expects the other person to stop reading. With only the policy write, a connected member keeps reading until its token expires or its connection is re-established. A token with no `expires_at` is never forced to end. **The caveat makes the claim honest, but the exposure is still there.**
- **The lever exists for every token** under -K, at the issuer, under authority the sharer already holds. Leaving a lever that exists unpulled is the defect. A sentence explaining it does not fix it.
- **What it costs.** One `list` over the issuer's own records per withdrawal, scaling with tokens issued and not expired. -K §3.2 already tells a peer to drop records after `expires_at + S`, which bounds the scan. The member re-establishes kept grants once.
- **What it does not reach.** Bytes the member has already read. Removal is unpublication, never erasure (`APP-CONVENTION-FEED` §7.5), and §3.1 already says so.

## 5. Not in this proposal

- **Publication withdrawal** (§2.5): unchanged. There is no grant.
- **The group join-side gap** (§3.2): unchanged.
- **Where a host keeps its own share records.** §2 and §4 already settle it: the type tag is the contract and the path is free. A host that lists even its own records by `type_filter` rather than by its own prefix can read records another host wrote into the same tree. That is advice, not a rule.

## 6. Review — the seven questions

1. **Rules added and removed.** +1 MUST (the complete withdrawal), +1 ordering rule (the write first), +1 MAY tightened. Removes the false *"not recallable"* row.
2. **Remove-one.** Without the MUST, two conforming hosts give *stop sharing* different effects on the same member. Without the ordering rule, a renew between the two operations re-mints the withdrawn grant.
3. **Derivation.** Entirely existing operations (§2). Nothing new in any lower tier.
4. **Defect first.** Shown in text: §3.1's row is falsified by -K's §5.1 sentence. Shown at two hosts: the same command has two effects.
5. **The ledger.** +3 normative sentences, −1 false table row, +1 check, 1 check rewritten.
6. **Reduction verdict.** *Already covered by core §6.2 CAP-4 for whoever administers a peer*: a complete withdrawal is the policy write plus a `revoke` of outstanding tokens. This proposal carries that sentence to the L5 control that performs it and makes it binding there. It does not restate the core's rule.
7. **Band and regime.** Band A: an authority question. The sentences are Band C, one host's typed value adopted.

## Amendment 1 to DRAFT 1 (2026-11-20)

From the first host's build of step 2: *"the grants the write removed"* names a set that `configure` overwrites.

| change | why |
|---|---|
| **Step 2's removed set is read from the tree, before the write.** Add to step 2: *"The grants the write removed are the member's policy entry as read immediately before the write, less the grants the write leaves. The sharer **[MUST]** record that set durably before it writes, and a withdrawal resumed after a crash reads it from that record. A sharer that cannot read the entry does not narrow it until it can."* | the previous grants are in the tree until `configure` replaces them, so no lower tier needs to keep them. Computing the set from the host's own earlier record alone misses an entry written before that record existed, or by another host, and revokes nothing: the withdrawal fails open |
| **No history of policy is added, and policy is not put under `EXTENSION-REVISION`.** | a checkout or merge of `system/capability/policy/` would write authority by a road that is not `configure`, and could widen it |
| **A token is still found by its grants, not by assembling them.** Step 2 revokes roots that carry a grant in the recorded set. It never recomputes what a handshake would deliver now | the handshake's grant assembly is the core's. A host that re-derived it would be a second authority beside the kernel's |
| **`SHARE-12` (new):** the member's entry carries a grant the sharer has no record of writing (written before the sharer's record, or by another host), and the member holds a root carrying it. The sharer withdraws. That root → **403 `capability_revoked`** | the only check that tells a set read from the tree from a set read from the host's own memory |

**§6 item 5 becomes:** +4 normative sentences, −1 false table row, +2 checks, 1 check rewritten.

## Amendment 2 to DRAFT 1 (2026-11-20)

From the first host's build of Amendment 1, which found a second fail-open case and stated one bound.

| change | why |
|---|---|
| **A key gets a step whenever its entry as read differs from the write.** Add to step 2: *"Withdrawing the audience's last share is a write of the empty set, and it is a step like any other."* | planning from the write alone gives the last share no step. The entry then stands, and the withdrawal never reports done |
| **An entry that cannot be read gets no step at all**, not only no narrowing step. Amendment 1's last sentence becomes: *"A sharer that cannot read a member's entry **[MUST NOT]** write it until it can."* | `configure` overwrites. A write over grants the sharer cannot see removes them without revoking them, even when the step only adds |
| **The withdrawal's scope is the keys a live share or the sharer's own record names.** Add to §3.1: *"An entry that neither names is not the sharer's to withdraw."* | the policy tree has other authors. A sharer that visited every entry would become the author of all of them. A grant standing in an entry nothing names is a real exposure, and its remedy is the person's view of every grant they hold, which lists and revokes by entry whoever wrote it. That view is not this convention (§5) |

**§5 gains:** *the person's view of every grant they hold, by entry, whoever wrote it.*

**§6 item 5 becomes:** +6 normative sentences, −1 false table row, +2 checks, 1 check rewritten.

## Amendment 3 (2026-11-25): the latency note's reason was false, and its rule stands

**A correction to text this proposal carried, not introduced.** §3.1's note said that nothing in core §6.2 bounds a
`request`-minted token's lifetime by the policy entry's `ttl_ms` or the caller's own expiry. Core §6.2 `request` step 4
does both: the token's `expires_at` is the minimum of the caller's capability's `expires_at`, `created_at` plus the
entry's `ttl_ms`, and `created_at` plus the request's `ttl_ms`, and the same step says that the entry's `ttl_ms` *"is the
withdrawal latency for tokens already issued that nobody revokes."* A handshake or `renew` token carries the entry's
`ttl_ms` too (core §4.4, *A handshake mint's lifetime is its policy entry's*).

**The rule the note states is still right, for a different reason.** The latency is each entry's `ttl_ms`. The sharer
chooses it per entry, and an entry that sets none bounds nothing, so the convention has no single latency to quote.
**Nothing an implementation does changes**, and the note's `MUST NOT` stays.

**§3.1's note becomes:**

> **This document MUST NOT quote a withdrawal latency.** Step 2 is what makes a withdrawal immediate. A token nobody
> revokes lives until its `expires_at`, and core bounds that by the policy entry's `ttl_ms` (`ENTITY-CORE-PROTOCOL`
> §4.4 for a handshake or `renew` token, §6.2 `request` step 4 for a `request`-minted one). The sharer sets `ttl_ms`
> per entry, and an entry without one bounds nothing, so there is no one latency for this convention to state.

**Version:** none. The note's rule and every obligation are unchanged, and the change corrects what the text said core
requires to what core requires (`SPECIFICATION-FORMAT` §9.1, *editorial*: a citation corrected to an authority whose
rule is unchanged). **Rests on:** core §4.4 and §6.2 `request` step 4, as landed at `ENTITY-CORE-PROTOCOL` 0.8.3.35.
