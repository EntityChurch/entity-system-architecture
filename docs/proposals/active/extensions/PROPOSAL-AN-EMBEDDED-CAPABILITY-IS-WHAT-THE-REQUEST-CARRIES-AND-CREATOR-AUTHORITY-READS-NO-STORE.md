# PROPOSAL — an embedded capability is what the request carries, and creator authority reads no store

**Status:** DRAFT 2 — 2026-11-30. For build. **DRAFT 2** corrects E3, which said `subscribe`'s chain goes only through the helper: the deliver token's provenance step reads the chain first, and an implementation read it from the store there. That site is placed by the deliver-token proposal's Amendment 4, and `subscribe`'s G7-c answer is its code. E3 also records INBOX's `deliver_to` accept, a fourth caller of the helper. **A security fix (a disclosure the current text has).** It folds with
`PROPOSAL-POST-0.8.3.41-B-THE-ROWS-FOLLOW-THEIR-HOMES-AND-SIX-INPUTS-GET-ONE-ANSWER` G7 (DRAFT 6), the core change it
follows, and not before.

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever implements an extension operation that accepts a capability inside written data.
**Tier:** extensions, with one guide.

**Requirement:** the core's P-13 (*knowing an entity's hash grants nothing*: a principal learns whether a peer holds an
entity only as far as it supplied that entity or may already read it), and `ENTITY-CORE-PROTOCOL` §6.5 and §6.8: a
capability that is not carried and is named only by hash is not presented, and that the content store holds it admits
it for no one.

**Proposes:** E1–E3, three places where extension text, or the guide that teaches it, reads an embedded capability or
its chain from the local content store.

**Rests on:** `check_creator_authority` and `collect_authority_chain` (`ENTITY-CORE-PROTOCOL` §5.5), the request's
`included` (§3.1), and `-41-B` G7, which removes the helper's store arms. Nothing new is coined: no operation, field,
code or grant.

---

## §1 The disclosure

`check_creator_authority` resolves an embedded capability's chain with `ctx.included[hash] ?? ctx.content_store.get(hash)`,
and §5.5's precedence note makes an unreachable chain the first answer. A writer embeds a capability whose `parent` is
any hash P and carries nothing under it. If the peer holds a chain under P, the writer test runs and fails:
`403 embedded_cap_unauthorized`. If it does not: `404 chain_unreachable`. The writer learns whether the peer holds P
and everything above it, by naming it. The store read is not gated by anything the writer may read.

`EXTENSION-CONTINUATION`'s `install` has a second, shorter form of the same thing: it resolves the embedded
`dispatch_capability` itself through the store before the helper runs, and a miss is
`404 dispatch_capability_not_found`. That code against any later one says whether the peer holds an entity under a
hash the writer chose.

`-41-B` G7 (DRAFT 6) removes the helper's store arms in the core. This proposal brings the extension text that restates
them into line.

## §2 The verdict

| id | change | home |
|---|---|---|
| **E1** | §3.2 step 4 resolves `dispatch_capability` from the request's `included` (`lookup(continuation.data.dispatch_capability, ctx.included)`), as `EXTENSION-SUBSCRIPTION`'s `subscribe` already reads `deliver_token`. A miss stays `404 dispatch_capability_not_found`; its message reads *"Referenced capability entity not carried in the request"*. The conformance item *"missing from envelope `included` and local content store"* reads *"missing from the request's `included`"* | `EXTENSION-CONTINUATION` §3.2, §8.1 |
| **E2** | §3.1's outcome list: `error(ChainUnreachable)` is *"some link in the chain is missing from the request's `included`"*. The accepting outcome's sentence *"so future operations can resolve them without re-walking the envelope"* reads *"so that the handler can verify and bundle the authority it stored (`ENTITY-CORE-PROTOCOL` §6.5, *a handler that stores authority for later*)"*. §8.5: a link missing from the request's `included` fails; **the persisted chain serves the handler's own later dispatch, and a new install or subscribe carries its chain again** | `GUIDE-CAPABILITIES` §3.1, §8.5 |
| **E3** | **No text change here, recorded as read.** `EXTENSION-SUBSCRIPTION` `subscribe` reads its leaf from `included` already. **Its chain is read twice (DRAFT 2):** by the deliver token's provenance step, which runs first, and then by the helper. The provenance step's read is placed by `PROPOSAL-THE-PUBLISHER-CHECKS-THAT-THE-INBOX-S-PEER-MINTED-THE-DELIVER-TOKEN-AND-THE-INBOX-DECIDES-WHAT-IT-COVERS` Amendment 4 (what the request carries), and a chain not carried is refused there, `403 deliver_token_insufficient`, before the helper runs. `EXTENSION-INBOX`'s `deliver_to` accept (that proposal's Amendment 3, not yet folded) calls the helper and restates no store read. `EXTENSION-COMPUTE`'s install audit resolves its static-literal capability through its own `resolve`, which reads the store only where the installer's evaluation capability covers a tree path or grants `content_store_access`: what it reveals, the installer may already read. Its chain goes through the helper. `SDK-EXTENSION-OPERATIONS` GR1 does not name the store | `EXTENSION-SUBSCRIPTION` §3.1, `EXTENSION-INBOX` §2.3, `EXTENSION-COMPUTE` §3.3, `SDK-EXTENSION-OPERATIONS` §15.1 GR1 |

**Unchanged on purpose:** everything that reads authority a handler persisted. `EXTENSION-CONTINUATION`'s step 5 and its
advance-time bundling, `EXTENSION-SUBSCRIPTION`'s delivery-time reads, and `EXTENSION-COMPUTE` §7.2's re-check of a
stored capability are a handler acting on its own behalf (`ENTITY-CORE-PROTOCOL` §6.8, row 2), reading what it stored.
No request is answered from them.

## §3 Why

The writer is the party that means the embedded authority to be used, so it holds the chain. The rule costs it one
thing: **a writer that installs twice carries the chain twice.** `GUIDE-CAPABILITIES` §8.5 currently promises the
opposite (*"subsequent operations work without re-shipping it"*), and that promise is the store arm. Content addressing
dedups the second copy at the receiver, and `EXTENSION-CONTINUATION` already calls over-inclusion free. The codes stay as
they are: once nothing is read from the store, `404 chain_unreachable` and `403 embedded_cap_unauthorized` depend only
on what the writer sent.

## §4 The checks this moves

| id | drive | expected |
|---|---|---|
| E1-a | `install` with a `dispatch_capability` hash the request does not carry, once naming an entity the peer holds and once naming one it does not | `404 dispatch_capability_not_found` both |
| E2-a | is `-41-B` G7-c, at each of the three extensions the peer hosts | as G7-c: the same refusal whether or not the peer holds P; at `subscribe`, `403 deliver_token_insufficient` (DRAFT 2) |

## §5 Consumers

Every implementation of `EXTENSION-CONTINUATION`, `EXTENSION-SUBSCRIPTION` or `EXTENSION-COMPUTE`, every check set that
drives their install or subscribe operations, and readers of `GUIDE-CAPABILITIES`.

## §6 Fold conditions

E1 and E2 fold with `-41-B` G7, when two ground-up peers that host `EXTENSION-CONTINUATION` pass E1-a and G7-c. Each
extension's version moves by one at the fold.
