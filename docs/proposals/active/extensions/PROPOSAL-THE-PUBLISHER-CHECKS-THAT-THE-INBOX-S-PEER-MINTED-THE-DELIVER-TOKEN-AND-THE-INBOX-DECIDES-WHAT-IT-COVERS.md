# PROPOSAL — the publisher checks that the inbox's peer minted the deliver token, and the inbox decides what it covers

**Status:** DRAFT 2 — 2026-11-24, **Amendments 1–2** (2026-11-24; three kernels built it in full) · **Amendment 3** (2026-11-25; one MUST, the remote form of §2.4, not yet built) · **Amendment 4** (2026-11-30; step 2 verifies the token's chain from what the request carries). For build. It folds when two kernels have built it, a cross-peer delivery row agrees
in both directions between two kernels, and a same-peer row (§2.4) is refused at both.
**Draft 2:** DRAFT 1 moved coverage to *"the inbox's peer, on each arrival"* and left the same-peer shortcut standing,
under which a local delivery presents no deliver token and so never arrives anywhere that checks one. **That is a hole
in the landed text, and every kernel built it** (§2.4). DRAFT 2 withdraws the shortcut, in SUBSCRIPTION §4.2 and in
INBOX §4.3, where it is stated for every delivery into a local inbox.
**Tier:** extension.
**Proposes:** edits to `specs/extensions/EXTENSION-SUBSCRIPTION.md` §1.2 (the table's *Validated by* cell), §3.1 (step 2
of `handle_subscribe` and the prose after it), §4.2 (the same-peer branch and the paragraph after it), §4.7 (one
sentence), and the summary list near the end that restates §3.1; and to `specs/extensions/EXTENSION-INBOX.md` §4.3 and
§9.3–§9.4.
**Configuration space:** adds none.
**Rests on:** core §1.4 PD-2 as amended by
`PROPOSAL-POST-0.8.3.33-I-THE-SENDER-CHECKS-THAT-THE-TARGET-MINTED-A-PRESENTED-CREDENTIAL-AND-THE-TARGET-DECIDES-WHAT-IT-COVERS`
(the sender checks provenance; the target decides coverage) · core §5.4 (`canonicalize`, `matches_pattern`) · core §5.5a
(a capability's resource patterns canonicalize in the granter's frame) · core §6.5 and §6.6 (the target resolves the
handler and checks the four dimensions against it) · SUBSCRIPTION §1.1 (the in-chain check), §4.7 (the `lost` marker),
§5.5 (delivery is best-effort; the subscriber reconciles by reading). **It adds no mechanism.** It removes a check that
reads an input the checking peer cannot have.

## 1. The problem

`handle_subscribe` step 2 refuses a subscription unless
`grants_access(deliver_token, params.deliver_to.uri, operation)` holds. **`grants_access` is defined nowhere in the
corpus.** Each kernel wrote its own, and they disagree:

| | handler dimension | resource dimension |
|---|---|---|
| one reference kernel's subscribe handler (read in its source) | the literal `system/inbox` | any of three spellings of the delivery uri: the handler path, the uri as written, `/{peer}/path` |
| another reference kernel's (as reported by the host that found it) | — | the uri as written, only |

A host whose SDK names both spellings is accepted by both, and one that names either alone is refused by the other.
The SDK that found it also found that the first kernel's subscribe-time check and its own
arrival check want
different handler strings. Only `system/inbox/*` satisfies both, and only through a *base-match* arm in a local
helper (`system/inbox/*` also matches `system/inbox`) that core §5.4's `matches_pattern` does not have.

**The disagreement is the symptom. The cause is the one `-I` found in core §1.4.** At subscribe time the publisher
checks a credential the inbox's peer minted against what that peer will resolve. It cannot know:
- **which handler the inbox's peer resolves the delivery uri to.** That depends on that peer's handler table (core
  §6.6). An SDK that registers a handler per subscription (`system/inbox/sdk-sub-{id}`) resolves differently from one
  that does not, and both are conformant;
- **whether the token is unexpired or unrevoked at delivery time.** That is the inbox peer's clock and markers.

The inbox's peer checks all of that again on every arrival, through its own dispatch chain (§1.2's last paragraph says
so). So the subscribe-time check protects nobody, and it refuses tokens the inbox would accept.

## 2. The change

**At subscribe, the publisher checks that the inbox's peer minted the deliver token for the publisher. Whether it
covers a delivery is decided where the delivery arrives.** This is core §1.4 PD-2 as `-I` amends it, applied to the
one handler in the corpus that judges a credential now on behalf of a dispatch it will make later.

The publisher's check, all three deciding from the bytes alone:
- the token's chain verifies (core §5.5's signature and attenuation walk, under `-I` §7's line: every check comparing
  signed values with each other, none reading the publisher's clock);
- its root is a single-signature root whose `granter` is the peer the delivery uri names (the subscriber for
  self-delivery; the third party for §6.1);
- its leaf `grantee` is the publisher.

**What stays:**
- the in-chain check (§1.1, step 2a);
- storing the chain with its signatures (§3.1, *Stored authority keeps its chain's signatures*);
- the publisher's own handler grant confining what its engine may send and to whom (core §6.8, §1.4);
- every check at arrival.

### 2.1 A-DT-1: which spelling the `resources` scope carries

**Any spelling core §5.5a canonicalizes to the inbox path.** `entity://{A}/system/inbox`, `/{A}/system/inbox`, and, in
a token whose granter is `A`, the peer-relative `system/inbox` are one pattern. The landed rule already decides this:
a capability's resource patterns are canonicalized in the granter's frame before they are matched, at every surface
§5.5a lists. **A verifier that compares a resource pattern as written, without canonicalizing it, is non-conformant to
§5.5a.** No new sentence is needed for the spelling. After this change the publisher compares no resources at all.

### 2.2 A-DT-2: which handler string the token carries

**The one the inbox's own peer resolves the delivery uri to.** Only that peer knows, and it is the subscriber's own
peer (or the third party's, which issued the token). At arrival, core §6.5 matches the token's `handlers` dimension
against the resolved handler's pattern with §5.4's `matches_pattern`. There, `system/inbox/*` matches
`system/inbox/x` and **does not match `system/inbox`**: a subtree pattern matches by the prefix `system/inbox/`.

*Informative, for the kernels:* the base-match arm reported in both kernels' subscription-local matchers (a subtree
pattern also matching its own base) is not §5.4's. Under this change its only caller is gone. A kernel keeping the
helper for another caller makes it §5.4's.

### 2.3 A-DT-3: a refused delivery is silent to the subscriber

**Two cases, and the corpus already decides one of them.**
- **Refused at the inbox's own peer** (the arrival check). The refusing peer is the subscriber's own, or the third
  party's. Telling its application is host-local, and the core's refusal codes give the host everything it needs.
- **Refused at the publisher**, at its outbound gate or by transport. §4.7 binds a `lost` marker in the publisher's
  tree, naming the subscription and the reason. **The publisher cannot push that to the subscriber.** The only
  authority it holds to reach the subscriber's inbox is the token that was just refused, or a delivery that cannot
  arrive. A report would need a second credential the subscription does not carry.

**What this proposal adds:** one sentence in §4.7 saying that the marker is the only record of an outbound refusal,
that a subscriber reads it at the publisher under a grant the publisher issues, and that a subscriber which needs
assurance reconciles as §5.5 says. **What it does not add, deliberately:** a default grant letting every subscriber
read its own markers. That changes what the publisher discloses, and it is §7.4's privacy question, with degrees of
freedom this proposal does not settle (§5, open).

### 2.4 A same-peer delivery is checked like any other (DRAFT 2)

**The invariant, once.** A delivery into an inbox is authorized by a credential **the inbox's peer** verifies when the
delivery arrives: chain, root trust, coverage of the resolved handler, path and operation, expiry and revocation (core
§5.2, §5.5, §6.5). **When the inbox is on the delivering peer, that peer is the inbox's peer**, and nothing about the
delivery being local changes who must check or what.

**What the landed text says instead.** SUBSCRIPTION §4.2's same-peer branch dispatches *"using its own handler grant for
system/inbox … The deliver token is not used at dispatch time — it served its authorization purpose during subscription
creation"*, and INBOX §4.3 lets every same-peer delivery present *"the server's own handler grant for the inbox handler
rather than the caller's deliver token"*. **The subscribe-time check never established what the shortcut assumes.** It
establishes that the *subscriber* authorized the delivery (§1.1's in-chain check), which is the inbox owner's
authorization only when the subscriber owns the inbox. **For a remote subscriber naming a path on the publisher's own
peer, the two come apart:** the subscriber mints a token itself, rooted at itself, covering that path. It passes
`grants_access` (which reads only the token's own scopes) and the in-chain check, and every notification is then written
into the named inbox under the publisher's authority. An inbox advances a continuation bound at its path, so the
subscriber drives another principal's continuation, with its own notification as the result.

**Its preconditions:** `subscribe` on any pattern that changes. **It is built that way in every kernel**: each checks
scope and the in-chain property at subscribe, and each delivers locally under an authority of its own (a handler grant,
or the peer's own), never the token. **The same shape exists wherever a request names a local `deliver_to`**, because
INBOX §4.3 is the general statement of the shortcut.

**The change:**
- **A delivery into a local inbox presents the deliver token through the local dispatch chain `[MUST]`**, exactly as
  a remote one is presented at its inbox's peer. The deliverer's own handler grant confines what it may *send* (core
  §6.8); it never authorizes the arrival.
- **The provenance check of §2 then has its intended reach:** for a local delivery uri, *the peer the delivery uri names*
  is this peer, so a token rooted anywhere else is refused at subscribe, `403 deliver_token_insufficient`.
- **Nothing legitimate is lost.** A local principal's own deliver token roots at this peer (it was granted its inbox
  under this peer's authority), and passes both checks.

## 3. Proposed text

**§1.2, the table, *Subscription deliver_token* row, *Validated by*.** Replace *"Subscribe handler (`grants_access` +
**in-chain** check, §3.1 / §1.1)"* with *"Subscribe handler: provenance and the in-chain check (§3.1 / §1.1).
Coverage: the inbox's peer, on each arrival"*.

**§3.1, `handle_subscribe`, step 2.** Replace:

```
  ; 2. Validate deliver token grants delivery to the inbox URI
  if !grants_access(deliver_token, params.deliver_to.uri, params.deliver_to.operation or "receive"):
    return error(403, "deliver_token_insufficient")
```

with:

```
  ; 2. The inbox's peer minted the deliver token for this peer (core §1.4 PD-2).
  ;    Coverage, validity and revocation are that peer's, on each arrival.
  inbox_peer = peer_of(canonicalize(params.deliver_to.uri, ctx.local_peer_id))
  if not verify_capability_chain_structure(deliver_token, ctx)      ; §5.5, no clock read
     or root_granter_peer(deliver_token) != inbox_peer
     or root_is_multi_granter(deliver_token)
     or leaf_grantee_peer(deliver_token) != ctx.local_peer_id:
    return error(403, "deliver_token_insufficient")
```

**§3.1, after the pseudocode block that contains step 2.** Add:

> **The subscribe handler does not judge what the deliver token covers `[MUST]` (v3.22).** It checks the token's
> provenance (step 2) and the subscriber's place in its chain (step 2a). It MUST NOT refuse a token that passes them on
> its `handlers`, `resources` or `operations`, its expiry, or its revocation. The inbox's peer resolves the delivery
> uri against its own handler table and checks the token against that handler on every arrival (core §6.5, §6.6).
> The publisher cannot see that table. A token's `resources` may name the inbox in any spelling core §5.5a
> canonicalizes to the inbox path.

**§4.7, after the paragraph beginning *"The marker is informational"*.** Add:

> The marker is the only record of a delivery refused before it reached the inbox's peer. The publisher does not
> report it to the subscriber: the authority it holds to reach the subscriber's inbox is the delivery that failed. A
> subscriber reads its markers at the publisher under a grant the publisher issues, and otherwise detects the gap as
> §5.5 says.

**The summary list restating §3.1** (*"Subscribe handler MUST verify the EXECUTE author's identity appears as a
granter anywhere in…"*). Add a line before it: *"Subscribe handler MUST check the deliver token's provenance (§3.1
step 2) and MUST NOT refuse it on what it covers."*

**§4.2, the pseudocode's capability choice (DRAFT 2).** Replace the comment block's *Same-peer* paragraph and the
`if is_local(deliver_uri)` branch with one path:

```
  ; The deliver token authorizes the delivery wherever the inbox is. Its
  ; peer checks it on arrival (§2.4); for a local deliver_uri that peer is
  ; this one, through its own dispatch chain.
  delivery_capability = content_store.get(subscription.data.deliver_token)
  capability_chain = resolve_delegation_chain(delivery_capability)
```

**§4.2, the paragraph *"Same-peer delivery shortcut"*.** Replace it with:

> **A same-peer delivery presents the deliver token `[MUST]` (v3.23).** When the delivery uri is on this peer, the
> delivery is dispatched locally and presents the stored deliver token, and the local dispatch chain checks it as it
> checks any arriving request (`ENTITY-CORE-PROTOCOL.md` §5.2, §6.5). The engine's own handler grant confines what it
> may send (§6.8) and never authorizes the arrival. A subscriber's authorization of a delivery is the inbox owner's
> only when the subscriber owns the inbox; the token's root is what says who does.

**§4.2, *"Capability scoping for notification delivery uses the `deliver_token` … The resource target's authorization role
is defense-in-depth"*.** Replace with: *"Notification delivery is authorized by the `deliver_token`, checked at the inbox's
peer against the resolved handler and `deliver_uri` on every arrival, local or remote."*

**INBOX §4.3, the sentence *"For same-peer dispatch, the capability used MAY be the server's own handler grant for the
inbox handler rather than the caller's deliver token."*** Replace with: *"A delivery into a local inbox presents the
deliver token and is checked by the local dispatch chain, as a remote one is at its inbox's peer `[MUST]` (v5.16). A
deliverer's own grant never authorizes an arrival."* **§9.3:** strike *"Local dispatch optimization for same-peer
deliveries (§4.3)"*. **§9.4:** strike *"Internal deliver token generation for same-peer chain dispatch"*.

**Version.** EXTENSION-SUBSCRIPTION 3.22 → 3.23; EXTENSION-INBOX 5.15 → 5.16.

## 4. The checks this moves

| row | today | under this proposal |
|---|---|---|
| deliver token naming the inbox only by `/{A}/system/inbox`, publisher on the kernel that compares as written | `403 deliver_token_insufficient` at subscribe | **accepted; delivered** |
| deliver token naming the inbox only by `entity://{A}/system/inbox`, both ends on the kernel that accepts three spellings | accepted at subscribe | **accepted; delivered** (arrival canonicalizes, §5.5a) |
| deliver token whose `handlers` names the handler the inbox's peer resolves (`system/inbox/sdk-sub-{id}`) | refused at subscribe by one kernel (it wants `system/inbox`) | **accepted; delivered** |
| deliver token whose `handlers` names a handler the inbox's peer does not resolve | accepted or refused at subscribe, by kernel | **accepted at subscribe; refused on arrival**, and a `lost` marker at the publisher |
| deliver token rooted at a peer other than the one the delivery uri names | refused | **unchanged**, now by provenance |
| deliver token whose leaf `grantee` is not the publisher | refused at arrival | **refused at subscribe** |
| subscriber not a granter in the token's chain | `403` (step 2a) | **unchanged** |
| **a remote subscriber names a path on the publisher's own peer, with a token rooted at itself** (DRAFT 2) | **accepted; every notification written into that inbox under the publisher's authority** | **`403 deliver_token_insufficient` at subscribe** (provenance: the uri names this peer) |
| **a token rooted at this peer, covering inbox X, with the delivery uri naming local inbox Y** (DRAFT 2) | accepted; delivered to Y | accepted at subscribe; **refused on local arrival**, and a `lost` marker |
| **a request's `deliver_to` naming a local inbox, with a token that does not cover it** (DRAFT 2, INBOX §4.3) | delivered under the deliverer's grant | **refused on local arrival** |

**Write the delivery row both ways between two kernels**: publisher on one kernel and inbox on the other, then
reversed. A row with both ends in one kernel passes either reading, which is how this stayed hidden (every two-peer
test at the host that found it ran one kernel at both ends).

## 5. Open, for the attack

1. **A subscriber's read of its own `lost` markers.** Is a default worth what it discloses (§7.4)? Today nothing grants
   it, so the marker is visible only at the publisher. The host that raised it found five distinct refusals that all
   reached the subscriber as silence.
2. **The leaf-grantee check at subscribe** is new. Today a token whose grantee is not the publisher is refused only on
   arrival. Moving it to subscribe refuses a subscription that cannot deliver, decided from bytes alone. Attack it if
   a road exists where the publisher legitimately presents a token granted to another peer.

## 6. Review — the seven questions (arch, 2026-11-19, before any seat reads it)

**1. Rules added and removed.**

| rule | landed sentence it replaces | kind |
|---|---|---|
| the publisher checks provenance at subscribe | step 2's `grants_access(...)` coverage check | **reversal** of a coverage check to a provenance check (§1 argues it) |
| the subscribe handler MUST NOT refuse on coverage, validity or revocation | none | addition; it is `-I`'s rule restated at the one handler that applies it later |
| the `lost` marker is the only record; no report to the subscriber | none | addition, informative in force (it states what the authority model already prevents) |
| **a local delivery presents the deliver token and is checked on arrival** (DRAFT 2) | SUBSCRIPTION §4.2's same-peer branch; INBOX §4.3's MAY | **reversal**: a shortcut that let a deliverer's own grant authorize an arrival (§2.4) |

**2. Remove-one.** Without the provenance check, the publisher stores any well-formed token and relaxes its handler
grant's Dimension 4 toward any peer (the property core §1.4 keeps). Without the MUST NOT, kernels keep their own
coverage readings and the cross-kernel delivery stays broken (§1's table). The §4.7 sentence loses nothing normative
if dropped. It is kept because a host spent a day looking for a channel the model cannot have.

**3. Derivation.** No new mechanism: core §1.4's provenance test, §5.5a, §6.5–§6.6, and SUBSCRIPTION §4.7's marker.

**4. Defect first.** Shown at two kernels: an undefined `grants_access`, read three ways by one and one way by the
other (§1). A token correct at the inbox is refused by the publisher.

**5. The ledger.** MUSTs: +1 (§3.1's MUST NOT), and −1 effective (the undefined coverage check). One informative
sentence (§4.7).

**6. Reduction verdict.** **Already covered** for A-DT-1: core §5.5a decides spelling, and no sentence is added for it.
**Dissolved** for A-DT-2: the publisher no longer reads `handlers`. Searched: `specs/` and `guides/` for
`grants_access` (one site, undefined) and for any other handler that judges a stored delivery token's coverage (none:
INBOX §4.1's accepting handler stores the token and makes no coverage check).

**7. Band and regime.** Band A: the authority model decides which peer can evaluate which input. No convention or
preference is negotiated here except §5.1, which is left open for that reason.

## Amendment 1 to DRAFT 2 (2026-11-24)

**No rule changes.** One kernel built DRAFT 2 in full and measured it against a check set. Two things it found belong in
§4, because each is a row a check set must get right.

**1. A same-peer row that passes today can be asserting the shortcut.** A deliver token minted by the subscriber, whose
resource is written peer-relative (`system/inbox/x`), names **the subscriber's own inbox**: core §5.5a canonicalizes a
capability's patterns in its granter's frame. Delivered into the *publisher's* `system/inbox/x`, it arrives only because
the shortcut never presents it. Under §2.4 it is refused on arrival, as it should be. **A check set that expects such a
delivery to succeed is measuring the hole.** The token that ought to deliver names the inbox in the inbox's peer's frame
(`/{inbox peer}/system/inbox/x`, or `entity://` form) and is rooted at that peer. A subscribe-time check that compares
such a token's resources as written refuses it, and is non-conformant to §5.5a (§2.1). §3.1's MUST NOT removes that check.

**2. A leaf in its granter's frame cannot carry a root's authority elsewhere.** The inbox's peer grants S `receive` on
`/S/system/inbox/*`. S delegates a leaf naming bare `system/inbox/*`, which in S's frame is the same set, so the leaf
attenuates. S then names the inbox's peer's own `system/inbox/y` as `deliver_to`. Any check that matches the leaf's
spelling against the delivery uri without canonicalizing passes it. The arrival check of §2.4 does not: it canonicalizes
every link in its granter's frame (§5.5a), and the root covers nothing under the inbox's peer's own `system/inbox/`.

| row | today | under this proposal |
|---|---|---|
| a subscriber's own token, resource peer-relative, delivery naming the publisher's same-named inbox | delivered (the shortcut) | **refused on arrival**; a `lost` marker |
| a token rooted at the inbox's peer, resource in that peer's frame, delivery local to it | refused at subscribe by a kernel that compares as written | **accepted; delivered** |
| a root covering `/S/system/inbox/*`, a leaf in S's frame, delivery naming the inbox peer's own `system/inbox/y` | delivered | **refused on arrival** |

## Amendment 2 to DRAFT 2 (2026-11-24)

**No rule is added.** Three kernels built DRAFT 2 in full and passed one check set. Their builds found one unreachable
arm, one sentence of §2.3 that one kernel read as narrowing a landed MUST, one misleading row label, and one refusal no
row drove.

**1. Step 2 subsumes step 2a's `404 chain_unreachable`.** Step 2 verifies the chain's structure first. A chain that does
not resolve cannot verify, so step 2 refuses it `403 deliver_token_insufficient` and step 2a's `ChainUnreachable` arm
has no input left. **§3 gains one edit:** in §3.1 step 2a, strike the `if err == ChainUnreachable` arm and its
`return`. A peer that keeps the arm keeps dead code; it changes no answer. One state has one refusal, and the
subscriber's correction is the same either way: present the chain.

**2. The publisher binds §4.7's marker for every terminal failure it observes, wherever the refusal was made.** §4.7
as landed already says so: a *capability rejection* binds a `lost` marker, with `{reason}` = the `code` from the
responding handler's error appendix. For a remote delivery, the responding handler is at the inbox's peer. §2.3's
first bullet is about **telling the subscriber's application**, which is the inbox peer's business. It does not
exempt the publisher from recording its own failed act, and a kernel that read it that way records a remote refusal
nowhere: the silent burn §4.7 exists to make observable. **§3's §4.7 sentence is replaced** by:

> The publisher binds the marker for every terminal failure it observes, whether its own gate, the transport, or the
> inbox's peer refused the delivery. For a delivery refused before it reached the inbox's peer, the marker is the only
> record. The publisher does not report it to the subscriber: the authority it holds to reach the subscriber's inbox
> is the delivery that failed. A subscriber reads its markers at the publisher under a grant the publisher issues, and
> otherwise detects the gap as §5.5 says.

**3. Amendment 1's first row is relabelled.** *"A subscriber's own token"* reads as a token rooted at the subscriber,
which provenance refuses at subscribe. The row means **a leaf the subscriber signs under a root the inbox's peer
issued, with its resource written peer-relative**. Provenance holds for it, so its refusal belongs on arrival. The row
reads: *"a leaf the subscriber signs under the inbox peer's root, resource peer-relative, delivery naming the
publisher's same-named inbox"*.

**4. Two rows §4 lacked.**

| row | today | under this proposal |
|---|---|---|
| a token the inbox's peer issued to a **different** principal, leafed to the publisher and presented by a subscriber outside its chain | `403 embedded_cap_unauthorized` (step 2a) | **unchanged**, and it must be driven **past** provenance: with provenance first, a row that fails provenance never reaches step 2a. Its control is the chain's own principal subscribing with the same token, accepted |
| a remote inbox's peer refuses an arrival | refused; recorded by some kernels | refused; **a `lost` marker at the publisher**, `{reason}` = the refusal's `code` |

The first row restores coverage that ordering provenance first removed: step 2a's refusal is the spam case §1.1 closes.
The second is item 2's requirement.

## Amendment 3 to DRAFT 2 (2026-11-25): a `deliver_to` request is bound to its author the way a subscription is

**One rule is added, at one site, by an operation the core already has.** Found while deciding which authority a
result delivery spends (core proposal `PROPOSAL-POST-0.8.3.38-A-A-RESULT-DELIVERY-IS-THE-ANSWER-TO-A-REQUEST-NOT-AN-ORIGINATION`).
§2.4 closed the same-peer form of this hole. This closes the remote form.

**The defect.** A request carrying `deliver_to` names a token that authorizes a later delivery, which is the same thing
a subscription's `deliver_token` and a continuation's `dispatch_capability` do. Both of those are checked at the moment
they are accepted: the author must appear as a granter in the token's chain (`check_creator_authority`, core §5.5;
SUBSCRIPTION §3.1 step 2a; CONTINUATION §3.2 step 4). **INBOX checks nothing of the kind.** It requires the token's
root to be the inbox owner and its leaf grantee to be the delivering peer (§5.2), and its receiver advances whatever
continuation sits at the inbox path (§3.2), without matching `original_request_id`.

**The shape.** C's continuation dispatches to P with a token rooted at C, granted to P, for one path in C's inbox
(CONTINUATION §3.6a). B obtains a copy: it rides `included`, so a relay on the path sees it, and P stores it at accept
(INBOX §4.1). B sends P a request of B's choosing, with `deliver_to` naming C's path and that token. At C the token
verifies: root C, grantee P, one path, `receive`. **C's continuation advances on a result B chose, authored by P, as
P's answer to C.** B never needed authority at C. That is the spam case SUBSCRIPTION §1.1's in-chain check closes,
carried by `deliver_to` instead of by `subscribe`. **No sender-side grant check closes it:** any handler that may
deliver results at all passes, and an attacker picks one that may.

**The change.**
- **INBOX §2.3, after *"When `deliver_to` is present without `deliver_token`, the handler MUST reject with status 400
  (`missing_deliver_token`)."*** Add:
  > **The request's author MUST appear as a granter in the `deliver_token`'s chain `[MUST]` (v5.16)**, checked by
  > `check_creator_authority` (`ENTITY-CORE-PROTOCOL.md` §5.5) when the request is accepted, before its handler runs.
  > Otherwise the request is refused **403 `embedded_cap_unauthorized`** to its sender, and nothing is delivered, the refusal included. The author is the
  > token's root when the inbox is its own, or an in-chain granter when the inbox's owner delegated toward it. A
  > token that names someone else's inbox, held by a party outside its chain, authorizes no delivery that party asks
  > for. This is the check `EXTENSION-SUBSCRIPTION.md` §3.1 step 2a makes on a subscription's `deliver_token`.
- **INBOX §9.1**, add: *"Refusal of an EXECUTE with `deliver_to` whose author is not a granter in the `deliver_token`'s
  chain, 403 `embedded_cap_unauthorized` (§2.3)."*
- **Core §5.5's list of extensions using `check_creator_authority`** gains *inbox `deliver_to` accept
  (EXTENSION-INBOX §2.3)*. That list is informative, so the edit is hygiene, made in `entity-core-protocol` when this
  folds.

**What it reaches, by class:** every site that accepts a request carrying `deliver_to`. That is a direct request; a
carried request at its audience (INBOX §3.2a, where the author is the carried EXECUTE's author). **There the check runs with steps 1–4, which answer the depositor and deliver nothing.** §3.2a's *a refusal is a response* cannot apply to it: the refusal would travel on the same token, and C's continuation would advance on a 403 instead of on B's result; and a handler's own
sub-dispatch with `deliver_to` (§4.3), where the forwarding peer is in-chain because forwarding is by delegation
(§5.2). **CONTINUATION §3.6a's mint passes by construction**: the host is the token's root and the dispatch's author.

**What it does not change.** The receiver's checks on arrival (§3.2 step 1) are unchanged. A result delivery stays
authorized by the token at the recipient and spends no handler grant at the deliverer (the core proposal above).

| row | today | under this amendment |
|---|---|---|
| B's request, `deliver_to` naming C's inbox, token rooted at C granted to P, B not in its chain | **delivered; C's continuation advances on B's result** | **`403 embedded_cap_unauthorized` at P**; nothing delivered |
| control: C's own request, same token | delivered | **delivered** |
| C delegates toward B (C → B → P), B's request | delivered | **delivered** (B is in-chain) |
| a carried request whose author is not in its token's chain | delivered | **`403 embedded_cap_unauthorized` to the depositor; nothing delivered** |

**Drive it across two kernels, both directions**, as §4 says. A row with both ends in one kernel passes either reading.
**Version:** EXTENSION-INBOX 5.15 → 5.16, the same bump DRAFT 2 already makes.

**The seven questions.** (1) Added: one MUST with no landed sentence it replaces; it extends SUBSCRIPTION §3.1 step 2a's
rule to a sibling site. (2) Remove it, and the binding of a delivery to the party that asked for it is lost. (3) Derived
entirely from `check_creator_authority`; no new mechanism, field or code. (4) The defect is shown in text (§2.3, §3.2,
§5.2) and is open at all three kernels. (5) Ledger: +1 normative sentence, +1 conformance line. (6) Reduction: *already
covered by SUBSCRIPTION §3.1 step 2a* in substance, so this extends it and adds no second rule. Searched: the extension
specifications and guides, the design register, the glossary, and the core's implemented proposals. (7) Band A: an authorization
invariant. (8) Rests on `check_creator_authority` (core §5.5), the EXECUTE's `author` (core §3.2), and the
`deliver_token` (INBOX §2.3). Every term belongs to core or INBOX.

## Amendment 4 to DRAFT 2 (2026-11-30): step 2 verifies the chain from what the request carries

**No rule is added; one is placed.** `PROPOSAL-POST-0.8.3.41-B-THE-ROWS-FOLLOW-THEIR-HOMES-AND-SIX-INPUTS-GET-ONE-ANSWER`
G7 rules that a request's chain is verified from what the request carries, and that the store admits nothing for
anyone (core §6.5, §6.8). Step 2's `verify_capability_chain_structure(deliver_token, ctx)` does not say what it reads.
One implementation read the token's chain from its store there, and so answered a deliver token whose chain the
request did not carry one way when it held that chain and another way when it did not: the disclosure G7 closes, one
step earlier than the creator-authority check.

**§3's step 2 reads:** `verify_capability_chain_structure(deliver_token, ctx.included)`, with the comment *"; the chain
is what the request carries (core §6.5); a link not carried is not presented"*. A chain the request does not carry
fails step 2: `403 deliver_token_insufficient`, whether or not the peer holds it. Amendment 2 item 1 already makes
that the answer for an unresolvable chain; this amendment makes it independent of the store.

**Its check** is `-41-B` G7-c's `subscribe` arm: `403 deliver_token_insufficient` whether or not the peer holds P.
