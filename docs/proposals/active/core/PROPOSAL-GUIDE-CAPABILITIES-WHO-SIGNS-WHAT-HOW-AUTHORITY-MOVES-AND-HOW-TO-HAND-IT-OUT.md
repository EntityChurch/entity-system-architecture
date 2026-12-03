# PROPOSAL — `GUIDE-CAPABILITIES`: who signs what, how authority moves between peers, and how to hand it out

**Status:** DRAFT 2 — 2026-11-14. Companion to core `PROPOSAL-POST-0.8.3.33-H-A-PEER-SIGNS-A-ROOT-ONLY-ON-A-ROOT-S-AUTHORITY-AND-WHAT-A-DELEGATE-CAUSES-IS-A-CHAIN`
(DRAFT 6). DRAFT 2 follows `-H` DRAFT 6, which adds no guard on the capability paths (B3, B4), and scopes pitfall 2 (go `ROUTING-2026-11-14-a-entity-system-architecture-h-draft-4-holds-but-an-owner-decided-child-has-no-wire-road-and-h3-s-attribution-points-at-a-token-nothing-keeps` §1). **Part A is true of the 0.8.3.33 text and may land on its own; Part B lands in the same change as `-H`'s
fold.**
**Proposes:** edits to `guides/GUIDE-CAPABILITIES.md` — a new §1a, a new §7a, a rewritten §7 *Level 3*, additions to §8,
and the removal of `request` from the guide.
**Why:** the guide explains scope dimensions and coherent capability well, and never says **whose key signs a token,
what a "client" is, or how authority gets from one peer to another**. Those are the first questions a reader of `-H`
asks, and the answers are scattered across §5.5, §6.2, §6.8 and §6.9a of the core. A guide change moves what every
implementation teaches its users, so it is a proposal.
**Term:** signs a child — the grantee of a token signs a new token whose `parent` is it (core §5.5 linkage)
**Term:** peer core — the part of a peer that holds its key and verifies and signs; handlers ask it to dispatch
**Rests on:** core §4.4 (policy issuance), §5.2 (verification, three slots), §5.5 (linkage), §6.8 (rows 1 and 2), and
`-H` H7, H8 for Part B. Every walkthrough is a scenario of the standing set (`docs/agents/AUTHORITY-SCENARIOS.md`) and
names its id, so the guide and the set cannot drift apart unnoticed.

---

## Part A — true at 0.8.3.33; may land now

### A1. New §1a *Who signs what*

> **Every request is signed by its author's key, and every token names one key as its grantee.** A peer verifies that
> the token's grantee is the request's author (§5.2), so a token is useless to anyone without its grantee's key. **The
> thing to protect is the key.**
>
> A **client** is not a special kind of party. It is whoever signs a request: a person's app with its own key, an
> administrator's laptop, or another peer — a peer's core signs its own outgoing requests with the peer's key.
>
> | key | held by | signs |
> |---|---|---|
> | the peer's key | that peer's core | its owner capability and seed policy at setup; the token it issues when a peer it has a policy entry for connects or renews; its handlers' grants; its own outgoing requests |
> | an administrator's key | the person, on their device | their requests; children of tokens granted to them |
> | another peer's key | that peer's core | that peer's requests; children of tokens granted to that peer |
> | a member's key | their app | their requests; children of their tokens |
>
> **A handler holds no key.** It asks its peer's core to dispatch, and the core signs.
>
> **Delegating needs no call.** A holder of token P builds a child — `parent` = P's hash, `granter` = itself, any
> grantee, a scope within P's, an optional expiry — signs it with its own key, and hands it over. The new holder
> presents the child with P. The verifier walks the chain to a root it signed, checking each link's signature, that
> each link's granter is its parent's grantee, that each link is within its parent, and that nothing is expired or
> revoked. Your SDK should offer this as a local function.

### A2. New §7a *How authority moves — worked cases*

> **Two peers, and a service on one of them using the other** *(scenario S5)*. B's owner writes a policy entry for
> A's key. When A connects, B issues A a token (granter B, grantee A). A handler H on A that calls B gets A's core to
> attach that token and sign the request with A's key. **Two tokens are involved, and neither is derived from the
> other:** H's grant (A's, "H may act here and call out") and B's token ("A may do X here"). B's token lifts only the
> *which peer* limit on H's grant; everything else H may do is still bounded by H's grant at A. To end it: B empties
> A's entry **and** revokes the delivered token.
>
> **Lending part of it onward** *(S9)*. A signs a child of B's token for C. C presents the child with B's token at B.
> Revoking B's token ends A's access and C's.
>
> **A co-administrator** *(S2, S12)*. An entry whose grants cover writes under `system/capability/` makes its holder an
> administrator. What it writes stands after it is removed. To remove one: empty its entry **and** revoke its delivered
> token — a revocation alone is undone at its next connection, which issues again from the same entry.
>
> **Asking for more** *(S24)*. No protocol operation widens a token. A peer that needs more asks the owner by whatever
> channel the application provides; the owner writes the entry or signs a child; the peer renews.

### A3. §8 additions — granting pitfalls (true today)

> 1. **Choose a root or a chain on purpose.** A child dies with whoever signed it. An entry the owner writes stands.
> 2. **Give a delegate an operation behind a handler, scoped to what it manages** — for resources outside
>    `system/capability/*`. Write access there, directly or through a handler that writes there for its callers, makes
>    the holder an administrator (pitfall 3).
> 3. **A grant over `system/capability/*` is administration**, whether its holder is a person's client or a handler.
>    What its holder writes stays after it is revoked, and a grant over the marker or signature paths can lock you out.
> 4. **Write access to a handler's code or manifest, `max_scope` included, is control of what runs under its grant.**
> 5. **Set expiry** on delegated tokens, and `ttl_ms` on policy entries. A token with no expiry ends only by revocation.
>    But do not anchor a long-lived chain on a token issued with `ttl_ms`: its children die when it renews.
> 6. **A handler serving a caller checks the caller's token on the resource (§6.8 row 1).** A handler acting on its own
>    grant inside a caller's request is a deputy, and its author owns that decision.
> 7. **A compromised administrator key is a compromised administrator.** Remove it, then review the policy, grant and
>    revocation records — `minted_under` on a `configure`-written entry names the capability that wrote it.
> 8. **Deliveries are accepted by a handler that checks them against its own records**, not by a token per delivery.

## Part B — lands with `-H`

### B1. Remove `request` from the guide
Every mention, and from the floor's description. `-H` H1.

### B2. §7 *Level 3*, rewritten
> **Level 3 — Runtime delegation.** A holder signs children of what it holds, for anyone (§5.5), and revokes any of them
> by presenting the token it signed them from (§6.2). A peer's own lending — a child of a token another peer gave it —
> is its owner's decision. An extension never signs for a caller: what a caller causes, the caller signs.

### B3. §7a, two more cases
> **A delegated administrator** *(S11)*. The owner signs a child of a **durable** root — a detached-signature owner
> capability, the token issued from the `self` entry, or an administrator key's root issued without `ttl_ms` — for the
> administrator, with an expiry. The administrator signs a child for each member and removes any one by presenting its
> own token. Revoking the administrator removes everyone it admitted. It cannot admit a key it has not seen.
>
> **An extension as administrator** *(S14, S26, S28)*. An extension's handler writes policy if its grant covers
> policy; then it is an administrator, exactly as a person given that write is, and you grant it as one. Otherwise
> admission flows — a group's, discovery's, install-time defaults — end in the owner's own software calling
> `configure`. A group handler can apply a vote by signing a child of its own grant, bounded by that grant. **Whatever
> anyone writes into policy stays after they are revoked** — so if you want authority that dies with the person who gave
> it, use a child (S11), not a policy entry.

### B4. §8 additions
> 9. **To remove members one at a time, sign each a child and revoke it by presenting your own token.** Never grant
>    revocation over `system/capability/revocations/*` for this: it can revoke anything, your own capability included.
> 10. **Never let a sync engine replicate `system/capability/*` or `system/signature/`.** A replica there is a grant of
>    administration to whoever writes the other side, lockout included. Tools should refuse it by default.

## What this does not do

- It does not describe a new mechanism. Each sentence restates core text or `-H`'s edits, with its section.
- It does not cover the identity cluster (principals, quorum owners): those are open (`-H` §8).

## Delivery

Part A can be delivered on its own. Part B is delivered with `-H`'s fold.
