# PROPOSAL — the identity / attestation / quorum repair set: 27 findings, and the one place the extension stack composes is the one place it is unspecified

**Status:** ⛔ **HELD 2026-11-11 — no further fold or cut. IDENTITY's next step is a foundation review of the design itself; this document is the index of what it must answer.** DRAFT (2026-09-09) — **the vehicle for IDENTITY's next revision (§8, 2026-11-06)**; **§1.3 and four arrival-path readings reopened and ruled 2026-11-05 (§7.1–§7.5); §7.6 ruled
2026-11-07; §7.6 item 4, §7.7 and §7.8 ruled 2026-11-09; §7.7 amended and §7.9 ruled 2026-11-09 (cut D's report); §7.7 and §7.9 amended and §7.10 ruled 2026-11-09 (cut E's report); §7.11 written 2026-11-09; §7.10 and §7.11 amended and §7.12, §7.13 ruled 2026-11-10 (cut F's report); §7.12 amended and §7.14 ruled 2026-11-10 (cut G's report); §7.15 ruled 2026-11-10 (cut H's build at one implementation); §7.16 ruled 2026-11-11 (the gate cut H passed at all three implementations). **PARTIALLY FOLDED into `EXTENSION-IDENTITY` 3.13 (2026-11-09): §7.1–§7.9 (§9).** §7.4's *until*, §7.10–§7.16, §8.2 and §8.4 are not folded; the rest HELD.** The extension tier was deferred behind core convergence; this document exists so the repair
set is enumerated, sized and sequenced rather than re-derived when the tier reopens. **Nothing here is
folded.** §7 is a draft to build from.
**Target:** `EXTENSION-IDENTITY.md` (v3.12) · `EXTENSION-ATTESTATION.md` (v1.6) ·
`EXTENSION-QUORUM.md` (v1.3), the versions the signature companion folded into; and `EXTENSION-ROLE.md` (v2.6) §4.7, for §7.14 item 5 and §7.15 rule 3 alone.
**Raised by:** a formal-methods track running machine-checked models against pinned copies of the
three specifications, plus a source census of three independent implementations. **27 distinct
decisions**, graded by the filing track into severity bands.
**Term:** signature companion — `PROPOSAL-A-READER-THAT-DOES-NOT-FIND-A-SIGNATURE-ASKS-FOR-IT-AND-THE-VERIFIER-IS-THE-SIGNER-S-KEY-TYPE`, by its subject; not a term of the spec.
**Term:** bound revocation — a `revocation` that is bound at this reader, whether or not it verifies; plain words, not a term of the spec.
**Term:** filing track, three specifications, arrival path, arrival-path, companion item — plain words: the track
that filed the set; IDENTITY, ATTESTATION and QUORUM; the route by which a binding another peer causes reaches
IDENTITY §6.3 phase 1; an item of the signature companion §7 names. Not terms of the spec.
**Term:** current record, record link, record minted, tier path, next revision — plain words (§7.7, §7.9, §7.10): the
`peer_config` bound now; a record's `minted_under`; what a record mints; the path §5.3 gives a statement in its tier;
IDENTITY's revision after the one this document folds into. Not terms of the spec.
**Term:** root, road, graceful roll, arrival effects, landed text, against landed, lockout — not new terms (§7.10–§7.13):
a statement whose `attesting` is the quorum and that confers the function; the statements from a root forward to a
holder; a key moved by a handoff; §6.3 phase 2's effects on an arrival; the published specification text; a defect
against that text; a controller left with no capability that is still valid. Not terms of the spec.
**Term:** counted next step, holds a function, presentable, the anchor's controller, this peer's anchor, cut's report —
not new terms (§7.12–§7.14): a next step that counts under §7.12 rule 1; is a holder; still admitted where presented;
a controller of `trusts_quorum`; `trusts_quorum`; the build report a cut's implementations filed. Not terms of the spec.
**Term:** ended test, judge, recoveries, roads — not new terms (§7.14, §7.15): asking `identity_is_ended`; a procedure
whose verdict decides a statement; more than one `identity-rotation-recovery`; more than one road. Not terms of the spec.
**Term:** parent, child, signer's function, follow-on, three-implementation gate — words used plainly (§7.16): a candidate
step 5's walk takes for the `attesting` key of the statement it extends; that statement; the function §4.1 names for
whoever signs a kind; the revision after IDENTITY 3.14; one check set run against all three implementations. Not terms of
the spec.

---

## 0. What this is, and what has been re-verified here

**The findings are a peer's measurement; the ones this document asserts have been re-checked
against our own text.** A true sentence about someone else's artifact carries none of its
verification onto ours — the party that moves it owns re-checking it. So §1 states what was
re-derived here, with our citations; §3 carries the rest as filed, cited, and explicitly **not yet
re-verified**.

**What the filing track's evidence is.** Each finding rests on three separable things, and they are
not interchangeable: a **census** of pinned spec text (machine-checked); a **field state** read from
three implementations' source (source reads, explicitly not behaviour — no peer was run); and a
**grade**, which is judgement and is ours to overturn. They separate the three themselves and say
so.

**One property of this set makes it different from every other cross-implementation finding we
carry.** On other tracks, the three implementations independently derived the same missing rule and
that unanimity was the argument for writing it down. **Here they disagree with each other.** All
three added a kind branch ahead of `IDENTITY §6.3` phase 1 that no document contains, and **no two
did the same thing.** So *"the implementations work around it"* is not available as a mitigation —
they work around it differently, and the differences are observable across a peer boundary.

## 1. Re-verified here — three findings, and one of them is a live authority-denial

### 1.1 An unsigned revocation can strip authority from any cert — no key compromise required

**This is the finding to act on first, and it is confirmed in our own text.**

Four statements, three of them in one document:

| Site | Says |
|---|---|
| `ATTESTATION` §3.3 | *"The attestation primitive validates the signature on the revocation."* |
| `ATTESTATION` §4.3 | *"Signature validation is not part of liveness… consumer-supplied per topology"* |
| `ATTESTATION` §6 (`:create` handler) | *"The handler does NOT validate the signature"* |
| `ATTESTATION` **TV-A8** | resolves the conflict by naming the rejection point: *"identity's `identity_verify_cert` rejects A at topology-dispatch step"* |

**§3.3's sentence is the outlier** — it contradicts §4.3 and §6 in the same specification, and the
v1.1 history entry records the ratified intent as *"substrate stays signature-agnostic."*

**TV-A8's justification does not hold for the kind it is about.** `IDENTITY`'s
`identity_verify_cert` step 1 reads:

```
if att.properties.kind != "identity-cert" and \
   att.properties.kind not in identity_lifecycle_kinds():
  return error("not_identity_attestation")
```

and `identity_lifecycle_kinds()` returns exactly `{identity-rotation-handoff,
identity-rotation-recovery, identity-retirement}`. **`"revocation"` is a universal kind and is in
neither set**, so it is rejected at step 1 — *for the wrong reason, and before topology dispatch,
which is reached later in the same function.* **The rejection point TV-A8 delegates to does not
exist for revocations.**

**What that leaves standing.** `IDENTITY` §3.6 step 3 honours a revocation on
`is_attestation_live(rev)` — structural state only, by §4.3's own definition — plus
`identity_is_authorized_revoker(rev.attesting, …)`, whose body is `return revoker == quorum_id`.
**Both are field comparisons. Neither is a signature check, and no identity-layer path ever
verifies one for this kind.** `ATTESTATION` §8 permits a raw `tree:put` to attestation paths.

> **⇒ An unsigned revocation naming the quorum as `attesting` marks any cert whose chain roots
> there `authority_revoked`. Denial of authority, no signature, no key compromise.**

**Compounding it in the useful direction:** a *legitimate* revocation arriving over sync is
unbound by §6.3 phase 2a before it can take effect (§1.2 below). **The mechanism is unusable in the
direction it is meant to work and usable in the direction it is not.**

### 1.2 A declared dispatch row is unreachable, and compromise recovery is satisfied vacuously

`IDENTITY` §6.3 phase 2 declares seven handler rows, one of them
`(quorum-publish, *) → seed_contacts_cache`. Phase 1 runs `identity_verify_cert` unconditionally,
and by the step-1 gate quoted above `quorum-publish` is rejected — §4.4 confirms the kind is
**owned by `EXTENSION-QUORUM`**, with identity as a consumer that *"does not duplicate the kind
definitions."* **So the row that fills the cache never runs**, and on the cross-peer arrival path
phase 2a unbinds the entity on the way past.

**§9.4 keys compromise recovery on exactly that cache**: an arriving `identity-rotation-recovery`
MUST validate K-of-N against the cached `quorum-publish` at
`contacts/{old_handle_hex}/quorum-publish`, and MUST reject fail-closed when none is cached.

> **⇒ A compromise-recovery signed K-of-N by the identity's *real* quorum, delivered to a contact
> that has already received that identity's genuine `quorum-publish`, is rejected.** §9.6 names
> compromise recovery as the only remedy for a stolen controller key; §11.3 calls the
> configuration that provides it the recommended default.

**And the prohibition beside it passes vacuously.** *"Recovery rotations cannot be accepted on the
strength of arbitrary signatures"* holds trivially on a peer that can never accept one. **A check
that exercises only the fail-closed rejection passes on a peer where recovery is impossible** —
which is why the positive witness has to be part of what any check set discriminates.

### 1.3 Two normative statements that cannot both be satisfied in the recommended shape

`IDENTITY` §9.2 is a MUST — reject attestations under `system/identity/public/` carrying signatures
from any currently-live controller — while §4.2's valid-modes table gives `agent` **any of the four
modes**, §4.2a and §5.1 place `identity-cert (function=agent, mode=public)` under `public/cert/`,
and §2.3 makes an agent cert's `attesting` the issuing controller in the three-key shape.

**In the three-key default — §11.3, the recommended shape — those produce exactly what §9.2
forbids.** The four-key shape is unaffected, and that asymmetry is the tell: §9.2 reads as written
with only the four-key shape in view. **This is a choice between two landed normative statements
and is a design decision, not an editorial one.**

## 2. The decision that gates most of the rest — who owns the arrival path

**`IDENTITY` §6.3 phase 1 is identity's; quorum's kinds arrive through it; no document says what
happens when they do.** All three implementations invented an answer:

| | An arriving `quorum-publish` | `quorum-update` | `revocation` |
|---|---|---|---|
| implementation A | survives, **not cached** | survives, no effect | **survives and validates** |
| implementation B | **cached, unvalidated** | unbound | unbound |
| implementation C | **validated, then cached** | validated | unbound |

**§9.4 keys its fail-closed rule on the first column, so the peers do not interoperate on
compromise recovery.** Every cell there is a different answer to a question no document asks.

**Deciding this is upstream of at least nine of the 27**, and it is one ruling rather than nine. It
is also the general lesson the set carries: *the one place the extension stack composes is the one
place it is unspecified.*

## 3. The full set, as filed — carried, not yet re-verified here

**Band S — structural (the design does not do what the document says).** The trust anchor cannot be
stored through the path that stores it (§1.2 above) · nothing states what may *become* that anchor,
so there is no validation step to omit · a revocation's signature is checked nowhere (§1.1 above) ·
`QUORUM` §4.2 may trust unvalidated tree state, and the closure it needs is **write-side**, not the
read-side one first proposed — the filing track corrected its own remedy here and says so.

**Band A — high (a wrong answer on ordinary input, on a path that decides authorization).**
`QUORUM` §4.2 returns the creation-time roster while an update is in force, on a plain chain of
three · `ATTESTATION` §5.3 `find_live_head` filters successors by the full liveness predicate and
so cannot traverse a chain of three · identity may unbind an arriving `quorum-update`, a second
independent route to the same end state · `ATTESTATION` §4.3's `is_self_revoked` and `not_expired`
are used in normative pseudocode and defined in no section, and their two readings disagree about
liveness · §4.3's liveness equation needs a **joint** order over the supersedes and revocation
relations, since the recursion alternates and `visited` guards one hop — per-relation acyclicity is
not sufficient.

**Four more arriving after the triage, and they are not editorial:** a routine privacy rotation may
disable compromise recovery, because §5.1 writes the anchor under `published_handle` and §9.4 reads
it under `old_handle` · `IDENTITY` §6.3's `update_handle_cache_to` is undefined, **and the census is
the finding: all seven handler names in §6.3's dispatch table occur exactly once in the document,
in the table, and none is defined anywhere** · §3.6 step 3 may look revocations up in the tree that
§6.3 phase 2a deleted them from · an `identity-retirement` may be undone by the retired cert
arriving again, since phase 2 dispatches on `(kind, function)` and consults no state.

**Band B — moderate (interop divergence, availability, or a two-way-readable conflict).** §9.2 vs
§4.2 (§1.3 above) · `QUORUM` §4.2's tie-break is unstated and the three implementations break it
three ways · which of §4.2's two texts is normative, its sentence or its pseudocode, since they do
not compute the same thing · `as_of` is rested on and never defined · `QUORUM` §6.2 may validate a
threshold against the pre-resolution array length, permitting a quorum that passed every check to
be permanently unable to reach its own threshold · §5.1's retention floor expires *at* accept, so a
duplicate delivery of one recovery gets a second, different verdict · nothing enforces §3.6's
`att.attesting = target.attested`, asserted in a parenthetical · §4.2's `supersedes` graph is
assumed acyclic in prose, validated nowhere — **not constructible under content addressing, and the
unstated argument is the finding.**

**Band C — editorial.** Two word-level fixes: `ATTESTATION` §5.2 passes a hash to §4.0's path-keyed
accessor, and §3.6's handoff arm dereferences an unresolved lookup its own sibling caller guards.

**The validation surface — not about any spec's design.** A validation matrix with 136 vector IDs
and a migration-fixes proposal are stranded outside the corpus a reader gets, while **20 citations
across 13 documents point at them — seven normative specs and one inside `EXTENSION-ATTESTATION`
§9's conformance clause** *(re-measured here: exact)* · `EXTENSION-IDENTITY` carries **zero** inline
test vectors against 16 in attestation and 13 in quorum *(re-measured here: exact — identity's only
two vector references sit in its document history and cite attestation's)* · and a granularity
ruling is owed, because a vector over a composite asserts nothing about a named helper it consumes.

## 4. The rule the set proposes, and it is the ratchet aimed at authoring

**For each normative MUST, name the operation that enforces it and the check that exercises that
operation.** Nine of these findings share one shape — an obligation stated in one place whose
enforcement is assumed to happen somewhere that does not do it — and **three of the nine could not
have been written under this rule, because there is no operation to name.**

**Adopt it.** It is `SPECIFICATION-FORMAT` §8.5a's addressable-inventory work pointed one level
deeper, it is mechanically checkable once a requirement row has an id, and §1.1 and §1.2 above are
both exactly what it catches: a MUST whose named enforcement point rejects the kind it was supposed
to enforce, and a MUST satisfied vacuously because its positive witness is unreachable.

## 5. Why this is held, and what reopens it

**Sequencing, not doubt.** The core protocol tier converges first; these three specifications sit
above it and the seat that generates implementations from them is building a different extension
next. Folding twenty-seven decisions into three specifications while the tier below them is moving
would put every one of them at risk of a second pass.

**What reopens it, in order:** ① the arrival-path ruling (§2), because it is one decision that
resolves nine findings and none of the others should be written before it · ② §1.1's
signature-check repair, which is a security fix and is the one item that has a claim on being taken
out of order · ③ Band S and Band A as one fold per specification · ④ Band B and C as a hygiene
pass with the rest.

**§1.1 is the one to argue about.** It is a live authority-denial reachable without key compromise,
and the case for pulling it forward is that it does not depend on the arrival-path ruling: §3.3's
outlier sentence and TV-A8's false justification can be corrected against `ATTESTATION`'s own
ratified intent, and identity's step-1 gate can admit `revocation` into topology dispatch, without
deciding who owns the arrival path.

## 6. What is not claimed

- **No remedy is proposed for most of these**, deliberately. The filing track declined to write
  remedies on its own record of having a sound census and a corrected remedy twice, and that
  restraint is right. §1.3 in particular is a choice between two normative statements.
- **No behaviour was measured.** Every finding is structural, derived from spec text and source
  reads. **No peer was run and no exploit was built**, including for §1.1 — its reachability is a
  reading of our own pseudocode, and a peer that happens to reject unsigned revocations for some
  other reason would not exhibit it.
- **No signature is verified in any of the underlying models.** The filing track states outright
  that none of this is an assurance statement about the three specifications; it is a defect
  report, and every extension result there assumes signatures work.
- **The identity findings assume `QUORUM` §4.2 works**, which the same track separately measured as
  defective. They did not re-file those findings wearing identity section numbers, which is the
  correct call and is worth preserving when this is folded.

## 7. Reopened 2026-11-05: §1.3 and the arrival path

**Why now.** The hold was sequencing (§5). Since it was written, the signature companion
(`PROPOSAL-A-READER-THAT-DOES-NOT-FIND-A-SIGNATURE-ASKS-FOR-IT-AND-THE-VERIFIER-IS-THE-SIGNER-S-KEY-TYPE`) has
ruled the model these three specifications read signatures by, and three implementations built §6.3's arrival
path while building it. §5's first step, the arrival-path ruling, can now be answered from built behaviour
rather than from text. §1.3 was found a second time, independently, by an implementation that set out to build
§9.2 and could not. **The rest of §3 stays held, in §5's order.**

### 7.1 §1.3: §9.2 confines the controllers that are not the handle `[MUST]`

**The rule.** §9.2's set is the keys `attested` by a live `identity-cert` with `function=controller` that is
**not handle-bearing** (companion item 60): a four-key controller, a sub-controller, and any top-level
controller bound under `internal/cert/`. A reader **MUST** refuse an attestation under
`system/identity/public/` whose entitled signers (companion §0) include a key in the set. A three-key
controller is handle-bearing and is not in the set.

**Why §9.2 yields and not the three-key forms.** §9.2's own text gives its purpose: defense in depth against
a management key's signature reaching the surface contacts read. That matters where contacts must never depend
on the management key, which is the four-key shape: the controller there rotates without contacts re-validating
(§7.2). In the three-key shape the controller **is** what contacts depend on (§4.2's worked example, §7.1), and
there is nothing to confine it away from. Read literally, §9.2 refuses every `public` agent cert the controller
signs (§4.1, §4.2a) and every handoff of the handle (§4.3: dual-signed by the old key, stored at the target's
tier). The other resolution, removing those forms, takes routine handle rotation away from the recommended
deployment. `GUIDE-IDENTITY` §8.3 already teaches the scope ruled here.

**Whose certs count.** Only controller certs that verify to the reader's own anchor for the identity (companion
item 55). Otherwise any quorum could certify a victim's handle key as its own internal controller and have the
victim's public statements refused. That is item 54's premise turned into denial.

**An ended controller's key stays in the set.** A key stays in the set after its cert is retired, recovered
(companion item 57) or revoked. Confinement only refuses, and an ended controller's key has nothing legitimate
to sign under `public/`, because its signature confers nothing once its cert is ended. A set that only grows
also gives the same verdict at two readers on either side of a retirement's arrival. A set that shrinks makes a
`public/` statement's verdict depend on sync timing. §9.2's implementation note, which drops a retired
controller from the set, is withdrawn. **The cost:** a key once used as an internal controller cannot later sign
under `public/` for that identity. Its holder re-keys instead.

**Where it binds.** The set is computed from certs the reader holds. Internal certs reach the identity's own
agents and no one else (§5.2), so §9.2 is enforced there, and at any other reader only for the certs it holds.
A contact holds none, so its set is empty and §9.2 refuses nothing at a contact. What protects a contact is
that a chain through an internal controller cannot be walked by a reader that cannot read the cert. This is a
statement of where the rule acts, not a guarantee at contacts.

**Sites:** §9.2's first sentence, its MUST sentence and its implementation note; §10.1's *Operational-key
confinement* line.

### 7.2 One write is judged once, after its last binding `[MUST]`

**The rule** (§6.3, beside the companion's item 42): *"Where one write binds several identity-context
attestations, phase 1 runs for them after the write's last binding, and the order in which the write binds
them MUST NOT change any verdict or any side effect."* A write that binds one entity is the degenerate case.

**Why.** A `tree:merge` binds in an order neither peer chooses. A verdict read part-way through it is read
against a tree missing what the same write binds next, such as a cert's quorum or the publish that seeds a
recovery's anchor. Fail-closed, the correct statement is unbound, and nothing revisits it. Two readers of the
same write then disagree. Item 42 made what is **kept** independent of bind order; this makes what is
**judged** independent of it.

**What it asks beyond deferring.** Re-judging only what was refused reaches one answer only while accepting a
statement never changes what another statement's verdict reads. An entry move under companion item 54 changes
exactly that. Two statements in one write whose verdicts read the same contacts entry, one of which moves it,
must reach the same verdicts in either order.

### 7.3 A binding another peer causes is an arrival, by whatever operation `[MUST]`

§6.3 already says *"regardless of source"*. This makes explicit that a `system/tree:put` by another peer is an
arrival exactly as a merge is: the keeper (companion items 34 and 42), phase 1, and phase 2a's unbind on refusal.
**Why:** an operation that is not judged bypasses the one that is.

**The keeper runs on a `put` too** (ruled 2026-11-06, on a measured split between builds). Core C §2 item 3's
*"carrying persists nothing without exception"* governs what the **core** persists; its item 3a says *"the core
decides nothing about an extension's signatures"*. The keeper is an extension's effect, bounded as companion §1
bounds it: **who** is the statement's entitled signers, which the caller does not choose, and **what** is signatures
over the statement the write binds, under the capability that admits the write. Both bounds hold for a `put` exactly
as for a merge. Without the keeper, the same bytes with the same carriage are kept when they arrive by merge and
refused when they arrive by `put`, so a correct K-of-N cert is unbound on one road and bound on the other. That is
the gap this section exists to close, reopened in the other direction. An unverifiable cert written by `put` rather than `merge` would stay bound, and
§6.3's own rationale for phase 2a is that `enumerate_live_*` walks read the attestation index, not a verdict.

### 7.4 Phase 2a does not unbind a revocation `[MUST]`

**The rule.** An arriving `revocation` that does not verify stays bound. It counts toward nothing until it
verifies (companion items 15, 18 and 56). Readers judge it when they read, so it is not re-judged on arrival.

**Why.** Unbinding fails closed only for a statement that grants. A revocation removes, so unbinding it fails
open: a revocation that arrives before its revoker's chain is gone by the time the chain arrives, and its target
stays live. This is §1.1's compounding paragraph. **Keeping it bound is safe only because a bound revocation
now counts only when it verifies.** Before the companion, §1.1 made exactly that bound, unverified revocation
the attack. That is why this is ruled now and was not in September. **The cost:** an unverifiable revocation
stays stored, bounded by the grant of the write that bound it.

**Open: how the *until* comes about** (found by building §7.5's row, 2026-11-05; ruled in direction 2026-11-06,
text owed to IDENTITY's revision). A revocation that arrives ahead of its revoker's chain is kept bound, but the
keeper keeps none of its carried signatures: item 42 selects from bound state and what the write binds, and the
revoker resolves to neither. A re-sync of the bound revocation is not an arrival, so the keeper never runs again,
and §7.5's own row (*the chain arrives in a later sync → the cert is not live*) cannot pass from this text.
- **Not by keeping signatures for an unresolved party.** With no entitled set, the keeper would keep any signature
  over the revocation, at any signer's pointer: the every-namespace write core C §2 item 3 rules out.
- **Not by relying on the pointer arriving by sync.** Whether a merge carries `/{S}/system/signature/…` depends on its
  scope, which is a deployment property and not a guarantee.
- **The direction: companion §0's third road.** For a revocation, *not found* is never final: a reader judging a bound
  revocation whose signature it does not find asks the signer or a holder. Refusing a removal fails open, so this is
  the one statement kind where the reader's own operation must choose the fetch. **Owed with it:** that the reader,
  the actor this assigns the fetch to, can reach a holder; the peer that synced the revocation held it, and nothing yet records who that was.

### 7.5 What a check set must drive

- **§9.2, three-key** (7.1). A `public` agent cert signed by the controller, and a handoff of the handle →
  both bound, and both verify. **Four-key:** at the identity's agent, a `public` agent cert whose `attesting` is
  the internal controller → refused. **Control:** the same cert signed by the identifier → accepted. A retired
  internal controller's key signing under `public/` → refused.
- **Bind order** (7.2). One merge carrying Q, Q's controller cert and Q's publish, and one carrying Q's publish
  and Q's recovery of h, each in both orders → every statement bound. One merge carrying two statements that read
  the same contacts entry, one of which moves it, in both orders → the same verdicts.
- **A remote `put`** (7.3). A cert that does not verify, written to a contact by another peer's
  `system/tree:put` → unbound. **Control:** one that verifies → bound.
- **A revocation ahead of its chain** (7.4). Q's revocation of an agent cert reaches a contact by sync before
  the chain that verifies it; the chain arrives in a later sync → the cert is not live. **Control:** a
  revocation that never verifies → the cert is live, and the revocation is still bound.

### 7.6 A configure at a caller's request is a stored record, and the controller cap is minted from it `[MUST]`

*Added 2026-11-07.* **The defect.** §6.0a phase 3 bounds a caller-requested `configure` and then says each controller cap
*"records [the presented capability's] content hash as `parent`"*. That sentence predates core §6.2 rule 3, which
records the hash as `minted_under` and says what that rule creates is *"the minting peer's stored authority, never a
bearer credential"*. The controller cap is a bearer credential: the controller presents it. Written as `parent`, it
fails §5.5 linkage, since its granter is this peer and the parent's grantee is the caller. Written as
`minted_under`, it is refused at every presentation (§5.2 step 3). Neither can be built. A second road leaves the bound
unenforced: §6.3's arrival effects mint controller caps again from the persisted `controller_grants`, as the peer's own
act, after the caller's authority has ended.

**The rule.** It is the shape the core already gives a policy entry and the tokens minted under it.
1. **`peer_config` is the stored authority.** A `configure` at a caller's request records on it `minted_under` = the
   presented capability's content hash and `expires_at` no later than that capability's (core §6.2 rules 2 and 3).
   A `configure` the peer runs as its own act (§6.0f) records neither.
2. **The controller cap is this peer's grant to the controller:** granter = the local peer, **no `parent` and no
   `minted_under`**, and `expires_at` no later than `peer_config`'s.
3. **Every mint that reads `peer_config` checks its `minted_under`** for validity and revocation (core §5.1, §5.5):
   phase 3, and every controller-cap mint §6.3 performs at an arrival. A record whose link is expired or revoked
   mints nothing. Like a dead policy entry, it still matches and grants nothing.
4. **Stated, not silent:** a cap already issued lasts to its own `expires_at` after the caller's token is revoked.
   That is the bound the core accepts for a token minted under a policy entry. Revocation stops every later mint, and
   time bounds what is outstanding. A caller whose presented capability has no `expires_at` imposes none, so this
   revision states the controller cap's lifetime for that case.

**Item 4's lifetime, ruled 2026-11-09.** A caller whose presented capability has no `expires_at` gives `peer_config` none,
and the controller caps minted from it carry none, as core §6.2 rule 2 says of every mint. Time cannot bound them, so
revocation does: **when `peer_config`'s `minted_under` is revoked, the controller caps minted from that record are
revoked with it `[MUST]`**, by §6.4's cascade. The marker is this peer's: the presented chain is rooted here, so this
peer holds every revocation that ends it. The same holds when the link expires. A cap carries `expires_at` no later than
the record's, so it expires with the link. Item 4's residual is therefore only the window between the revocation and
the cascade.

**A record that would be born dead, ruled 2026-11-09.** A caller-requested `configure` whose `peer_config.expires_at`
would not be later than its creation is refused **`403 capability_expired`** (core §6.2 rule 2), and nothing is written.
§6.5 gains the row. Without it the code would be the 403 default, which says an authorization check denied the caller.

**What a check set must drive:** a caller-requested configure, then the caller's token revoked, then an arriving
controller cert; no cap is minted for it. A presented controller cap carrying `parent` or `minted_under` fails.
A controller cap's `expires_at` is never later than the caller's. **A caller with no `expires_at` configures, then its
token is revoked: the controller caps minted from the record are revoked** (they fail at their next presentation).
A configure whose record would be born dead answers `403 capability_expired` and leaves `peer_config` unchanged.
`parent` and `minted_under` on a presented controller cap cannot be forged over the wire, because only this peer signs a
cap it grants. A wire row measures the minted side instead: the cap the peer mints carries neither field, and its
controller's presentation is admitted.

### 7.7 A chain is verified once, link by link, and no link is walked again `[MUST]`

*Added 2026-11-09.* **The defect — a remote CPU denial of service, written into the pseudocode.** §3.6 step 5 walks
the chain and then calls `identity_verify_cert` on every link, and each of those calls walks that link's chain and
verifies every link again. The work doubles with each link. Measured at one implementation before its fix: 18 links
took 35 s. Every local create of a cert runs it (§6.3 phase 1), so a caller who can create attestations under its own
quorum can pin a peer's CPU with a few dozen certs. `EXTENSION-ATTESTATION`'s depth bound limits the walk, not this.

**Three implementations built it three ways, and the cheapest one is wrong.** Two followed the text and were
exponential. The third was linear because each link skipped step 3, so a link its anchor had revoked still let the
chain below it verify. Every row that does not revoke a *link* stays green against that shortcut. **A text that only
warns about cost invites the cheap escape**, so the rule says how.

**The recursion is also ill-founded.** The walk is depth-first and takes the first chain it finds (`EXTENSION-ATTESTATION`
§5.1), so link *i*'s own walk need not be the suffix of the outer chain. Where two certs each authorize the other's
`attesting` and each has its own road to the quorum, verifying A walks through B, B's own walk goes back through A,
and the verdict depends on how an implementation stops the loop. A is well-founded either way: the outer chain
`A → B → C` reaches the quorum.
**Measured after the ruling, before each fix (cut D):** all three implementations gave a wrong answer to that pair, each
a different one. One refused A with a cycle error. One raised its interpreter's recursion limit. One recursed until
its process died: about 6 minutes and 1.9 GB from one remote `create_attestation`. **So the ill-founded recursion was
also a remote crash at one implementation**, not only a wrong verdict.

**The rule.** It is what the recursion meant, without the re-walk.
1. **Step 5 walks once.** `chain = walk_attesting_chain(att, …)` as written. **The walked chain is every link's road to
   the quorum.** Its suffix from link *i* is a chain from link *i* to a quorum link, and every link of it is admissible
   and not ended, because the walk passes identity's `admissible` and `find_authorizing`. Walking again from a link adds
   no check.
2. **Every link `chain[1:]` gets every check `identity_verify_cert` makes except the walk `[MUST]`**: structure,
   liveness, authority revocation, the topology's signature, **step 3 included**, and §9.2's refusal (step 4a, below). A
   link that fails any of them fails the chain, `chain_link_invalid`. Step 5 runs once, for `att` itself, and is not run
   per link. *(Amended after cut D: this rule first read "steps 1–4 … and nothing else", and §9.2 then sat outside
   `identity_verify_cert`, so the list silently dropped it.)*
3. **One statement, one verdict, per top-level verification `[MUST]`.** Steps 1–4 still reach `identity_verify_cert`
   through `identity_is_ended`, which verifies an ending event. One top-level verification reads one state, so a
   statement verified twice within it gets the same verdict. **A completed verdict is kept and reused for the length of
   that verification**, and nothing is kept past it. **A verification reached from inside another one joins it and
   does not begin one `[MUST]`:** it reads the outer verification's kept verdicts and its in-progress set. A re-entry
   that began a fresh verification would empty the in-progress set rule 4 reads, and the loop rule 4 ends would run
   again from depth 0. *(Added after cut D: two implementations had a re-entry that began afresh. At one it ran until
   the process died; at the other it was bounded only because a removal is quorum-attested.)*
4. **A statement reached again while its own verification is in progress does not verify there `[MUST]`.** Its
   authority would rest on itself. Failing it at the inner call is the only answer that does not depend on how deep an
   implementation lets the loop run. One implementation ended such a loop at the chain-depth bound and another failed it
   at once. Both give that verdict, and only the second is cheap.

**Cost.** One walk, at most `max_depth` links, steps 1–4 per link, each statement verified at most once: linear in the
chain, times the per-link cost.

**§3.6's pseudocode, step 5, becomes:**

```
  ; 5. Chain walk back to quorum (for non-top-level certs). The walk passes
  ;    identity's admissible and find_authorizing, so every link it returns is
  ;    admissible and not ended, and the chain's suffix from each link is that
  ;    link's road to the quorum. Each link is checked by steps 1-4; no link is
  ;    walked again (normative: §3.6 *Verified once*).
  if not identity_is_quorum_link(att, ctx):
    chain = ATTESTATION.walk_attesting_chain(
      att,
      terminate_predicate=identity_is_quorum_link,
      ctx=ctx,
      find_authorizing_fn=identity_find_authorizing,
      admissible=identity_admissible
    )
    if chain is null:
      return error("chain_to_quorum_not_found")
    for link in chain[1:]:  ; chain[0] is `att` itself, already checked
      if identity_verify_link(link, ctx) is error:
        return error("chain_link_invalid")
```

`identity_verify_link(link, ctx)` is a new helper in §3.6: `identity_verify_cert` applied to `link` **without step 5**,
so steps 1–4 and 4a. It is defined by what it omits, never by a list of what it keeps, so a check added to
`identity_verify_cert` later reaches every link without a second edit. The prose after the block gains ***Verified once
`[MUST]`.***, carrying rules 3 and 4.

**Step 4a — §9.2 is part of the verdict `[MUST]`** (ruled after cut D, on py `A-PY-09a-2`). `identity_verify_cert` gains,
after step 4, the §7.1 refusal: a statement under `system/identity/public/` whose entitled signers include a key in
§7.1's set does not verify (a revocation is exempt, §8.1 row 2). §9.2's MUST sentence then points at the step. At an
operation the step's error is `400 attestation_not_verified`, as every `identity_verify_cert` error is.

**Where a statement is `[MUST]`** (ruled after cut E, on rust `A-R09b-1`). A statement is under
`system/identity/public/` when it is bound at its tier path there (§5.3), and under `internal/` when it is bound at its
tier path there. A binding at any other path does not place it. A lifecycle event is placed by its target cert. A
statement bound at neither tier path, a link held but not bound included, is placed by its identity cert's `mode`.
*Why the tier path and not any binding:* a reading that takes the first binding it finds answers by iteration order
for a statement bound twice, and it reads a `public` cert bound only at another path as not under `public/`. That
lets a confined key's `public` cert through at that reader and nowhere else. The tier path and `mode` are fields
every reader has.

*Why in the verdict, and so at every link.* §9.2 exists so that a management key's signature does not reach the surface
contacts read. A refused statement that still authorizes the cert below it carries that signature's authority onto
`public/` one hop removed, and that hop is the whole of what §9.2 forbids. A local create of a confined statement answers
400 and keeps the binding (§6.3), so such a statement can sit in a chain. One verdict per statement (rule 3) then decides
the rest: a reader that refuses the statement on its own and accepts it as a link gives it two verdicts. **The cost is
none at a contact.** A contact's §7.1 set is empty (§7.1, *Where it binds*), so step 4a refuses nothing there. It acts
only at readers that hold internal controller certs.

Two implementations kept §9.2 outside `identity_verify_cert` and asked no link, and the third asked every link. **The
third is the text.** Both readings were conformant to the draft as written, because the draft enumerated steps.

**What a check set must drive:** a 32-attestation chain verifies within the per-create deadline (X-10′'s row already
does). A chain whose middle link its anchor has revoked fails, and the same chain with the revocation removed verifies:
this is the arm that catches the shortcut. Two certs authorizing each other's `attesting`, each with its own road to the
quorum: the outer cert verifies. **Step 4a at a link** (at the identity's agent, four-key): a `public` cert signed by the
internal controller, locally created and so still bound, authorizes an agent cert below it → the agent cert does not
verify. **Control:** the same middle cert signed by the identifier → it verifies. **Placement:** a `mode: public` cert
signed by the internal controller and bound only at a path outside both tiers → it does not verify. **Rule 4** is reached by no natural
fixture once the walk is single. It is driven by injection where a seat can, and disclosed as such.

### 7.8 `create_quorum` writes no `peer_config` `[MUST]`

*Added 2026-11-09.* **The defect.** §6 says `create_quorum` *"additionally writes `system/identity/peer-config.trusts_quorum`
… Bootstrap-scope"*. Three implementations do three things: one seeds the record under a check of the caller's access to
it, one seeds it with no check, and one writes no record. *Bootstrap-scope* says when the write happens, not whether
it must, or under whose authority.

**From first principles.** `trusts_quorum` is the anchor every identity judgement at this peer reads (§3.6
`identity_anchor_for`, `resolve_controller_for_grants`, §9.4). Setting it is configuring the peer. `configure` is the
operation that does that: §6.0a's phases check the quorum exists, register the resolver, and, at a caller's request,
store the link §7.6 rule 1 requires. A seed written by `create_quorum` goes around all of it.
- **Seeded under no check**, a caller who may create a quorum chooses a fresh peer's trust anchor.
- **Seeded under a check of the caller's access**, the record still carries no `minted_under`, so it outlives the
  caller's authority. That is the road §7.6 closes for `configure`.
- **Seeded with every one of `configure`'s phases**, the seed *is* a `configure` and adds nothing.

The startup ceremony runs `configure` after `create_quorum` in every shape (§6.0f; `GUIDE-IDENTITY` §3.2), and that
`configure` sets `trusts_quorum`. The seed is redundant where it is harmless, and an escalation where it is not.

**The rule.** `create_quorum` delegates to `EXTENSION-QUORUM`'s `system/quorum:create` and writes nothing else. **The
peer's trust anchor has one writer, `configure`.** §6's table row reads *"Create a new quorum entity (delegates to
`EXTENSION-QUORUM`)"*. The internal-implementations bullet drops *"additionally writes … Bootstrap-scope;"* and keeps
*"an existing trusted quorum mutates only via `QUORUM.system/quorum:update`"*. `create_quorum` derives no
`system/identity` path, so the only path it checks is `system/quorum/{hex(q)}` under `system/quorum` `create`, as §6
already says.

**What a check set must drive:** `create_quorum` on a peer with no `peer_config` binds the quorum and leaves
`system/identity/peer-config` unbound, whatever the caller holds. On a peer with a `peer_config`, the record is
unchanged.

### 7.9 A controller cap is ended by what it was minted under, and the peer can name every one it granted `[MUST]`

*Added 2026-11-09, after cut D.* **The defect: a cascade that reads the slots reaches only the last cap in each.**
Phase 3 binds each controller cap at `peer-to-controller/{controller_hex}` (§6.0e), and §6.3's arrival effects bind there
too, so a later mint for the same controller binds over the earlier cap. Binding over a cap does not revoke it: markers
are the only revocation authority (core §5.1), so the earlier cap stays presentable. Both cascades find caps by walking
the slots:
- **§7.6 item 4's**, built against the current record, misses a cap a replaced record minted. Measured in-process at one
  implementation: caller 1, whose token has no `expires_at`, configures, and K1 is minted. Caller 2 configures, and K1′
  is bound at K1's slot. Caller 1's token is revoked: the current record's link is live, so K1 is never revoked, and
  nothing else bounds it. **It fails open.**
- **Landed §6.4's**, which marks the caps whose `grantee` is a revoked controller, has the same hole. Two configures that
  each mint for controller C leave K1 unbound and unmarked, and revoking C's cert marks K1′ only. Reasoned from the text;
  not driven.

Three implementations reached the edge from three sides. One recomputes the cap from the current record and compares
hashes. That finds the current record's caps only, and because it mints with `created_at` 0, a cap once revoked can never
be minted again, which locks the controller out. The other two match by field (granter, grantee, grants, `expires_at`).
At one of them that marks an earlier record's cap that happens to match. **None of them ties a cap to what it was minted
under, and all three find caps through the slots.**

**The rule.** The core already has it. *"An implementation MUST be able to name the capability delivered to a given
remote identity"* (core §6.2, CAP-4) is the obligation a peer has for the tokens it issues, and a controller cap is one.
1. **This peer can name every controller cap it has granted and not marked, with its grantee and the link it was minted
   under, if it was minted under one `[MUST]`.** The link is the `minted_under` of the record the cap was minted from
   (§7.6 rule 1). A cap minted from a record the peer wrote as its own act has none. The storage is the implementation's.
   **A slot is where a controller's cap is bound, not the index of what this peer granted.** The peer keeps each link it
   names resolvable while a cap under it is named, **from the moment the cap is named** `[MUST]`: a link that cannot be
   read is revoked (§7.6 rule 3), so a marker written between naming a cap and keeping its link's chain would end the cap
   just minted. A cap past its `expires_at` is dead (core §5.5) and need not be named.
2. **Both cascades read what rule 1 names, never the slots alone `[MUST]`.** §6.4 marks every named cap whose grantee is
   the revoked controller. §7.6 item 4 marks every named cap minted under a link that no longer holds: expired, revoked, or
   below a revoked link (core §5.1, §5.5). It does so **whichever record is bound now**. A marker this cascade writes is a
   revocation bound in this namespace, so it re-enters the cascade: a record minted under a controller cap ends when that
   cap does.
3. **Replacing `peer_config` revokes nothing by itself.** Like a policy write (core §6.2, CAP-4), a configure governs later
   mints. A cap the replaced record minted ends with its own link, its controller, or its `expires_at`, as a token minted
   under a replaced policy entry does. Item 4's guarantee therefore holds for every cap this peer granted, bound or not.
   **A configure withdraws nothing already granted**, whether it narrows `controller_grants` or moves `trusts_quorum`, and
   whether a caller requested it or the peer wrote it as its own act. A complete withdrawal is the configure plus
   `system/capability:revoke` of the caps rule 1 names for that grantee: core §6.2, CAP-4, *"A complete withdrawal is the
   policy write plus `revoke` of outstanding tokens"*. Rule 1 is CAP-4's *"name the capability delivered"* for these
   caps, so the peer SHOULD expose them by grantee, as CAP-4 asks.
4. **A cap this peer binds carries no marker `[MUST]`.** A controller cap's `created_at` is its mint time: core §6.2's
   *Cross-cutting timestamp convention* (*"set by the handler from server wall-clock at the moment the entity is
   constructed"*), §5.5 *Validity*, and *Mints at a caller's request* rule 2 (*"`created_at` (the mint time)"*). So a
   re-mint with the same grants is new bytes. A mint that would reproduce a cap this peer has marked, **or a cap it names
   under another link** (same millisecond, same terms), takes a later `created_at`. A cap it names under the same link is
   the same grant and is reused. **A controller cap minted with a fixed `created_at` is non-conformant to
   landed core text.** That one defect is the whole of the re-mint lockout.

**Two alternatives, declined.**
- **The cap names its record** (a member, covered by the hash, carrying the record's content hash or its link). A cascade
  starts from the link that ended and needs the caps under it. A member on the cap points the other way, so the peer would
  still need rule 1's index to find them. The member adds a field to a core type that no verifier reads (core §2.10,
  MUST-ignore), and it still needs rule 4. It buys nothing rule 1 does not give.
- **Replacing the record revokes the caps the replaced record minted.** This closes the measured escape, but it departs
  from the core's model, where an authority write governs later mints and outstanding tokens end by `revoke` or expiry
  (CAP-4). It also revokes the authority of its own configure in one reachable shape. A controller whose
  `controller_grants` cover `configure` configures under its own controller cap K1. The new record's link is K1, the
  rule marks K1, the new record's link is then revoked, and the record mints nothing: the controller locks itself out.
  Reasoned, not driven. Rules 1–3 give the bound this rule was proposed for, with neither cost.

**What a check set must drive:** the measured escape, over the wire. Caller 1 (no `expires_at`) configures, caller 2
configures, caller 1's token is revoked → K1 is refused at its next presentation, and K1′ is admitted. **§6.4's arm:** two
configures that both mint for C, then C's cert is revoked → K1 and K1′ are both refused. **The lockout control:** a record's
link is revoked, a second caller with the same grants configures → the new controller cap is admitted. **Over-revocation
control:** a cap from an earlier record whose link still holds is not marked when a later record's link is revoked.
**Self-rooted control:** a controller configures under its own controller cap → its new cap is admitted. **Rule 4's
one-millisecond edge is driven in-process**, with the clock held: two same-terms configures under two links in one
millisecond mint two caps, and a re-mint in the millisecond of a revocation is not the marked cap. A row over the wire
reaches the edge only at a peer that completes two configures in one millisecond, so it passes by timing elsewhere, and a
harness that mints tokens from the clock can make two callers' tokens identical.

**Amended after cut E (2026-11-09).** Cut E built rules 1–4 at three implementations, and the three-seat gate passed.
Four sentences come from that build: rule 1's *from the moment the cap is named*, rule 4's *another link*, step 4a's
placement (§7.7), and the in-process edge above. Two questions were ruled from CAP-4 without new text beyond rule 3's:
- **A configure that revokes caps is not conformant.** One implementation's configure marked the slot cap of every
  controller not live under the new anchor. Rule 3 says a configure revokes nothing by itself, and that build revoked the
  slot's cap only, so what an old controller kept depended on how many configures it had seen. It comes out.
- **The anchor move and an own-act narrowing are one shape, and CAP-4 answers both.** Each is a configure that stops
  granting what an outstanding cap grants. The rule held for the anchor move (end a cap whose grantee is no longer a
  live controller) is declined: it is replace-revokes for one shape, and it needs the self-rooted lockout ruled. An
  own-act cap has no link and no `expires_at`, so nothing ends it by itself, which is CAP-4's position for a token the
  peer issued under policy. Withdrawal is `revoke`, and rule 1 is what makes the cap nameable.
- **A store that predates the index is not a case.** There is no installed base. Rule 1 binds every cap a peer grants.

### 7.10 A local cap ends no later than the cert it was issued for `[MUST]`

*Added 2026-11-09, after cut E. Ruled, not built: it is the first item of IDENTITY's next revision and does not fold
with §7.1–§7.9.* **The defect.** A controller's local cap is ended by a revocation of its cert (§6.4) or a retirement
(§6.3), and not by the cert's expiry. Phase 2 stops enumerating an expired controller, so nothing new is minted for it.
But a cap minted earlier as the peer's own act has no `expires_at` (§7.6 rule 2), so it stays presentable after the
identity's own statement of when that key's authority ends. Two of a controller's three ends reach the cap, and the
third does not. Read from source at three implementations: each takes the cap's `expires_at` from the record only. Found
by one implementation while reporting cut E, in passing. Not driven.

**The rule.** A local cap this peer issues for a cert, under §6.0a phase 3 or §6.3's arrival effects, carries
`expires_at` no later than that cert's `expires_at`, when the cert has one, as well as no later than §6.0a's bound from
the caller. Where one cap stands for several live certs of one controller (phase 3's de-duplication), the latest of their
`expires_at` bounds it, and a cert with none imposes none.

*Why a mint-time bound and not a cascade.* It needs no marker, no index read and no clock event: the cap's own validity
check (core §5.5) ends it. It is CAP-4's position for an unstored token, *"nothing but its `expires_at` ends it"*,
applied at mint. A renewal is a new cert, its arrival issues a new cap (§6.3), so the bound locks nobody out.

**Reach.** Persistence past a deliberate end, not new authority: the key was a trusted controller until the cert
expired. **Not measured:** whether agent caps (§6.3's `maybe_issue_local_cap`) carry their cert's expiry at any
implementation. The rule covers them.

**What a check set must drive:** a controller cert with `expires_at` T, configured as the peer's own act → the cap is
admitted before T and refused after T. **Control:** the cert renewed before T → the new cap is admitted after T.

**Amended 2026-11-10, after cut F (built at three implementations).**
- **The bound is the holder's road, not one statement.** The cap ends no later than the earliest `expires_at` on the
  road from the statement it is minted for back to its root (§7.12): a link that expires fails the chain (§3.6 step
  5), so the key stops holding the function then. For a top-level cert and for a recovery, the road is the statement
  itself, so **a recovery's cap is bounded by the recovery's own `expires_at`**, never its ended target's. That
  reading was built at three implementations, and this sentence confirms it. For a handoff, the road includes the
  cert it rotates.
- **A controller cap only.** §6.3's `(identity-cert, agent) → maybe_issue_local_cap` row comes out (§7.13 item 2), so
  *"a local cap"* is a controller cap. The agent half had nothing to bound: no implementation issues one, and no text
  says what one grants.
- **The check-set line is replaced.** A cap stays valid until the verifier's clock passes its end plus the allowed skew
  (`ENTITY-CORE-PROTOCOL.md` §5.5, up to 300 s), so a row that waits past T measures the skew, not this rule. **What a
  check set must drive:** the cap minted for a controller cert with `expires_at` T carries `expires_at` ≤ T.
  **Control:** the cert renewed before T to T2 → a new cap, whose `expires_at` falls in (T, T2], is admitted. Refusal
  at a cap's `expires_at` is §5.5's and has its own rows.

### 7.11 A controller cap exists for exactly the keys `configure` would mint for, and an ending marks it `[MUST]`

*Added 2026-11-09. Ruled 2026-11-06 (backlog E-9, E-10), routed then as carried into this index, and missing from it
until now. Ruled, not built at every seat: it folds with §7.10 in the next revision.* **The defect.** §6.3's dispatch
table runs `maybe_issue_local_controller_cap` on a controller cert's arrival and never says when the *maybe* holds. A
recovery's row only moves the handle cache, so the compromised key keeps its local cap. Read from source, three
implementations mint for three sets:
- one mints for a controller cert, or a recovery of one, that §6.0a phase 2 enumerates under this peer's
  `trusts_quorum`;
- one mints for a controller cert whose `attesting` is this peer's anchor, and not for a recovery;
- ⛔ one mints for a top-level controller cert whose `attesting` is **any** quorum the reader holds. Phase 1 verifies a
  cert over its own quorum, so a contact's public three-key controller cert, arriving by sync, is minted this peer's
  `controller_grants`. That is against landed §3.2 (`resolve_controller_for_grants`: *"attesting == trusted_quorum_id"*),
  so it is a build defect and is fixed against the landed text. Reasoned from source, not driven.

**The rule.** A controller cap is this peer's grant to a key **because** that key is a live controller of this peer's
anchor. So:
1. **The mint set is phase 2's set, on every road.** `configure` and an arrival mint for a key exactly when §6.0a phase
   2 enumerates a statement conferring `controller` on it under `trusts_quorum`: a top-level controller cert, **or a
   recovery of one** (`identity_confers_function`), admissible, live and not ended. Phase 2's walk enumerates
   controller-conferring statements, not only identity certs. Without the recovery the recovered key never gets the cap
   the recovery exists to restore.
2. **Every ending of the key marks its caps**, by grantee through §7.9 rule 1: revocation of its cert (§6.4),
   retirement (§6.3), and **a recovery that supersedes it**. A recovery is the claim that the old key is compromised,
   so its row gains `revoke_local_caps_for_attested` for the superseded key.
3. With §7.10, a cap's lifetime is then the controller's: it is minted when the key becomes a live controller of the
   anchor and ends when that stops, by an event or by time.

**What a check set must drive:** a contact's controller cert under another quorum arrives by sync → no cap is minted.
**Control:** the anchor's controller cert arrives → a cap is minted. A recovery of the anchor's controller arrives →
the old key's caps are refused and the new key's cap is admitted.

**Amended 2026-11-10, after cut F (built at three implementations).**
- **Rule 1's list was incomplete.** *"A top-level controller cert, or a recovery of one"* leaves out the third
  statement that confers `controller` under the anchor: a handoff (§4.3: *"the chain entry for `new_key`'s function is
  the handoff itself"*). The rule's subject is the key that is a live controller of the anchor, and **§7.12 defines that
  set once.** Rule 1 now reads: *the mint set is the keys §7.12 makes holders of `controller` under `trusts_quorum`.*
- **Rule 2 reaches every holder an ending ends.** A recovery, retirement or revocation that ends a statement also ends
  every handoff descending from it (§3.6 `identity_is_ended`), and the caps of each such key are marked. **A handoff
  that §7.12 counts ends its target's key as a holder**, and that key's caps are marked too. The one exception is a key
  that still holds `controller` by another holder statement under the same anchor: its cap stands, since the cap is per
  key (§6.0a phase 3's de-duplication).
- **Both effects are judged under this peer's anchor.** The cascade runs only for an ending whose root's `attesting`
  is `trusts_quorum`, the mint's own condition. A contact's recovery moves a contacts entry (§9.4) and ends no
  capability here. Without that condition a contact's quorum could end a cap this peer granted under its own anchor,
  wherever the two identities share a key. That reading was built at three implementations, and this sentence
  confirms it.

### 7.12 A handoff moves the function: the holders of a function under a quorum are the heads of its rotation roads `[MUST]`

*Ruled 2026-11-10, after cut F. Not built: it is a design change to every reader that asks who holds a function under
a quorum now.* **The defect.** §4.3 makes a handoff's new key a holder of its target's function: *"the chain entry for
`new_key`'s function is the handoff itself … No fresh `identity-cert` issuance is required."* The new key's certs verify
at every reader. But every reader that asks **who holds the function under a quorum now** looks up statements whose
`attesting` is the quorum, and a handoff's `attesting` is the old key (§4.3). So no such reader ever sees a handoff:
- §6.0a phase 2 (`enumerate_live_controller_certs`), so `configure` mints nothing for the new key;
- §6.3's arrival effects, which share phase 2's set (§7.11 rule 1), so the arrival mints nothing either;
- §3.6 `walk_cert_chain_to_current_controller`, so the `identity-resolved` resolver (§6.1) keeps returning the old key;
- §3.2 `resolve_controller_for_grants`;
- §3.6 `identity_anchor_for`'s *certified* check, which is §8.4 item 58's handoff half.

After a graceful roll, then, the new key signs certs that verify and holds no capability at the identity's own agents.
The old key keeps its capability, stays the resolved controller, and keeps anchoring, with no end but time (§7.10). At
the same moment a contact moves its entry to the new key (§9.4), so the identity's agents and its contacts disagree about
who its controller is. `EXTENSION-QUORUM` already assumes the contacts' answer: it describes the snapshot after *"a
member's controller rotates under `identity-resolved`"* (§4.2) and resolves a member at `as_of` so that a statement
*"signed by an identity's prior controller"* still verifies (§5). Read from source at three implementations: none
follows a handoff on any of these roads, as one of them reported it after reading all three. Not driven, and not
re-read here.

**Why the function moves, from the properties.** A handoff is signed by the key it rotates out, and that key is a live
holder (§4.3: `attesting` equals the target's `attested`). **It moves that key's own authority, so nothing is
created:** one key stops holding the function and one starts. Leaving the old key a holder makes a handoff *add* a
key, and a roll whose old key still holds everything is not a roll. Refusing the new key makes the peer disagree with
its own verifier. **What a handoff does not do is end the old key's past signatures:** certs it signed keep verifying
through the cert it rotated, which stays a link (§4.3). That is the boundary between the two rotation kinds as §4.3 and
§4.4 already draw it. **A handoff is for a key that is still trusted. A key that may be compromised is recovered**, and
a recovery ends its target and every road descending from it (§3.6 `identity_is_ended`).

**The rule.**
1. **The holders are defined once.** For a quorum Q and a function F, a **root** is a statement whose `attesting` is Q
   and that confers F (`identity_confers_function`): an `identity-cert` or an `identity-rotation-recovery`. From a
   statement S, a **next step** is a handoff whose `properties.target_cert` is S, found through the `attesting` index
   (its `attesting` equals S's `attested`, §4.3). A statement **counts** when `identity_admissible` holds for it, it is
   live under that admissible, and it is not ended. **The holders are the counted statements reached from a counted root
   by counted next steps that have no counted next step themselves.** A statement with a counted next step is a link,
   not a holder. The walk is bounded by `EXTENSION-ATTESTATION` §9.1's `max_depth`, and it reads at the caller's
   `as_of`, so `EXTENSION-QUORUM` §5's historical resolution falls out.
2. **Every reader whose subject is "who holds F under Q now" reads that set, and no other.** That means §6.0a phase 2,
   §6.3's arrival effects through §7.11 rule 1, `walk_cert_chain_to_current_controller` (the lowest `content_hash` among
   the holders, as now), `resolve_controller_for_grants` (under `trusts_quorum`), and `identity_anchor_for`'s
   *certified* check for `controller` and `identifier`. Two of these lookups also name the wrong index today. Phase 2
   says `find_attestations_targeting`, which matches on `attested`, and no controller cert's `attested` is the quorum.
   §10.1's *Index reliance* note says chain walks *"call `find_attestations_targeting` with predicates filtering by
   `attesting`"*. A root is found with `find_attestations_by` (`EXTENSION-ATTESTATION` §5.5), and both sentences go.
3. **A handoff's arrival, and its local create, have the effects of a controller statement.** §6.3's
   `(identity-rotation-handoff, *)` row runs, for a handoff conferring `controller`, `maybe_issue_local_controller_cap`
   for its `attested` key when that key is now a holder under `trusts_quorum`. It also runs
   `revoke_local_caps_for_attested` for its `attesting` key when that key no longer holds `controller` by any holder
   statement there (§7.11 rule 2). Both run at the write's fixed point, like every capability effect (§6.3). The cap
   carries §7.10's bound over the handoff's road.
4. **Two handoffs of one statement are two holders.** A key that signs two counted handoffs of one statement has
   rotated into two keys. Both hold the function, as two concurrent controllers do (§11.6), and the resolver's
   tie-break is unchanged. This is the shape a multi-controller identity already has, not a new one.

**Reach.** Today a graceful roll leaves the old key holding authority it was meant to give up. This rule ends that
authority and moves it to the new key, and it creates none. With today's handoff topology a key signs its own handoff,
so a stolen controller key can move the controller cap to the thief's key. The thief already held that cap through the
stolen key, so nothing is gained. The legitimate holder then loses the cap at once, where before both keys held it
until a recovery. The remedy is the same in both cases: a recovery ends the handoff's road and marks every cap on it.
**The handoff authority-parity proposal (`PROPOSAL-IDENTITY-ROTATION-AUTHORITY-PARITY`) is the fix for a stolen key
signing a handoff at all.** This rule raises its value and does not depend on it.

**What a check set must drive:**
- the anchor's controller cert C for key k1, then a handoff H (k1 → k2, target C) arrives by sync → k2's cap is
  admitted, and k1's cap is refused as revoked;
- the same H created locally → the same result (§7.13 item 1);
- `configure` after H → it mints for k2 and not for k1;
- `walk_cert_chain_to_current_controller` (the `identity-resolved` resolver) after H → k2;
- **Control:** a handoff of a contact's controller cert, under another quorum, arrives → no cap is minted and none is
  marked.
- **Control:** a recovery of C after H → k2's cap is refused, and the recovery's key's cap is admitted.
- **Control:** k1 holds `controller` by a second live cert under the anchor, and H arrives → k1's cap stands.

**Amended 2026-11-10, after cut G (built at three implementations).**
- **Rule 1: an ended next step still makes its target a link.** Rule 1's last two sentences now read: *a statement is
  a link when it has a next step that is admissible and live, whether or not that step is ended. The holders are the
  counted statements reached from a counted root by counted next steps that have no such next step themselves.* As
  first written, a recovery or a retirement of a handoff stopped the handoff counting, so the cert it rotated had no
  counted next step and became a holder again. The key that handed the function off then held it once more, beside the
  recovery's key. Three implementations built that reading as written, and each found that nothing mints a cap for the
  revived key before the next `configure`.
  - **Why not.** An ending is the quorum's statement about the road's current key: a recovery moves the function to
    its own key, and a retirement ends it. Neither undoes the handoff, and neither names the key that handed off.
    Reviving that key makes a recovery *add* a key, which is the defect this section removes. It also makes a
    retirement of the current controller hand the function back to the key that gave it up.
  - **And it defeats the recovery it rides on.** A quorum that does not know which key leaked recovers the road's
    head. If the leak was the handed-off key, stolen and then used to sign the handoff, reviving it returns the
    function to the thief through the statement meant to remove them.
  - **A revocation of the handoff is a different statement.** It says the handoff does not count at all: the handoff
    is not live, the road reads as though it was never made, and the cert it rotated is the head again. §3.6 already
    separates *not live* from *ended*, and this keeps that line.
  - The re-mint question for a revived key goes away, because nothing revives.
- **Rule 2: `identity_anchor_for`'s certified check comes off the list.** Its subject is *whose* a handle is, not who
  holds a function now (§7.14 item 2).
- **What a check set must drive, added:** C for k1, H (k1 → k2), then the quorum's recovery of H to k3 → k3's cap is
  admitted, k2's is refused, `configure` mints for k3 alone, and the resolver answers k3. **Control:** a retirement of
  H in its place → `configure` mints for no key on that road. **Control:** k1's revocation of H in its place → C is the
  head again: k2's cap is refused (§7.14 item 3), and `configure` mints for k1.

### 7.13 Three text items for the same revision

*Ruled 2026-11-10, after cut F.*
1. **Phases 2 and 3 run on a local create, supersede and revoke `[MUST]`.** §6.3's first paragraph names those
   operations among its sources, and its effects include issuing a capability. But the algorithm mentions the local
   path only in phase 1's failure arm, so an implementation built from §6.3 alone reads a local create as phase 1
   only, and two of three did. Under §7.10 that is a lockout: a renewal created locally leaves the controller with a cap
   that ends at the first cert's expiry. **One sentence in §6.3:** a local `create_attestation`,
   `supersede_attestation` or `revoke_attestation` that passes phase 1 runs phases 2 and 3 as an arrival does, at the
   write's fixed point. Against landed text, so it is wording. The check-set row is §7.10's renewal control, created
   locally.
2. **§6.3's `(identity-cert, agent) → maybe_issue_local_cap` row comes out.** The text never says what such a capability
   grants, to whom, or when the *maybe* holds, and no consumer reads one: the dispatch row is its only site in
   `specs/` and `guides/`. A capability with no declared grant, grantee or condition is not a mechanism. No
   implementation issues one, and no row has driven one. The minimal handler set becomes six. An agent capability that
   a use case needs is a proposal of its own.
3. **Phase 2's lookup and the *Index reliance* note** are corrected as §7.12 rule 2 says. That is wording, and every
   implementation already uses `find_attestations_by`.

### 7.14 Cut G's readings: five answers, and one cut to build them `[MUST]`

*Ruled 2026-11-10, after cut G. Cut G built §7.12 at three implementations; its report carried five readings, each read
from source and none driven.* Each ruling below is traced from the text and the properties, never from a count of
implementations. Item 1 is §7.12's amendment above.

1. **A recovery or retirement of a handoff does not revive the key that handed off.** §7.12 rule 1, amended.

2. **`identity_anchor_for`'s certified check asks whose a handle is, and Q's recoveries are among its roots.** The
   check decides whether the reader's own quorum judges an event about a handle, or a contacts entry does. That is a
   question about authority over a handle, not about who holds a function now, so §7.12 rule 2 was wrong to list it.
   The check reads **every key on Q's roads, heads and links alike**: from a root, a statement whose `attesting` is Q
   and that confers `controller` or `identifier`, forward through next steps. Each statement on the road is admissible
   and live. **No ended test is asked.**
   - **No ended test.** A recovery is judged against this check, so asking `identity_is_ended` here loops through the
     recovery's own verdict. An ended statement also leaves the question unchanged: Q certified that handle, and an
     ending does not hand the handle's events to anyone else.
   - **Links count.** After a handoff the old key's past signatures still verify (§4.3). If an event naming that key
     fell to a contacts entry, an entry seeded by whoever stole the key would judge Q's own recovery at Q's own agents.
     That is the case §8.4 item 58 closed.
   - **Recoveries are roots.** A recovery is Q's own K-of-N statement conferring the function, as strong as a cert.
     Leave it out, and at Q's own agents the recovered key is not Q's. Every later event naming that key then falls to
     a contacts entry: a second recovery after a second compromise, a retirement, or a revocation of the recovery.
     With no entry it finds no anchor, and the identity cannot recover its own controller at its own agents. With an
     entry seeded by whoever holds the recovered key (seeding needs only the handle's own signature, §9.4), another
     quorum judges it.
   - **No circularity arises.** The predicate is the reader's own `trusts_quorum`, which configuration sets, never an
     arriving recovery's `attesting`. One implementation kept recoveries out because it once shared this function with
     contacts seeding. Seeding no longer reads it: under landed §9.4 (*How an entry is seeded*), an empty entry is seeded
     only by a publish the handle itself signed.
   - **What a check set must drive:** at an agent of Q, Q's recovery R of C to k3, then Q's recovery of R (`old_handle`
     k3) to k4, with a contacts entry for k3 seeded by another quorum present → the second recovery is applied, and
     k4's cap is admitted.

3. **A revocation that arrives by sync ends a controller cap, as a local one does.** §6.4's convergence sentence is
   right (*"a peer that has not yet observed it will cascade when the revocation arrives via sync"*), and §6.3's table
   is incomplete. Three implementations run the cascade only inside `revoke_attestation`, so Q's revocation of the
   anchor's controller cert, created at another of its agents, ends the cert and leaves the cap presentable. That is
   the gap §7.11 rule 3 closes for the other endings. **§6.3 gains `(revocation, *) → revoke_local_caps_for_attested`**,
   with §7.11 rule 2's reach:
   - it marks every key that the revocation makes stop holding `controller` under `trusts_quorum`, which is the target's
     key and the key of every handoff descending from it;
   - it spares a key that still holds there;
   - it runs only under this peer's anchor.

   **It runs only for a revocation that counts** (§3.6 step 3: admissible, live, and by an authorized revoker or the
   statement's own issuer). A revocation that does not count stays bound and counts toward nothing (§6.3, phase 2a), so
   it marks nothing. Marking on one would make an unverifiable statement end a capability, and a marker is never
   undone.
   - **The obligation is on the outcome.** A controller cap stops being presentable no later than the fixed point of
     the write at which a revocation of its road first counts. That write is usually the revocation's own arrival. It
     can be a later one, such as the quorum update that lets the revocation verify. How a peer finds that moment is its
     own.
   - **What a check set must drive:** Q's revocation of C arrives by sync → k1's cap is refused. **Control:** after H, the
     same revocation → k2's cap is refused too. **Control:** a revocation of C that does not verify arrives → k1's cap
     is admitted.

4. **`IdentityBindingChecker` (§12.3) is a different question, and its word is widened.** The hook asks whether a
   local grantee's own binding is live, per key. It does not ask who holds a function under a quorum, so it is not a
   §7.12 reader. As written it reads an *"identity-cert binding"*, so a key that holds by handoff or recovery has none.
   The hook then reads it as a remote grantee and passes it silently.
   - **That grants nothing.** The hook is a Layer 2 post-gate that MAY refuse and MUST NOT modulate Layer 1, and a
     controller cap's end is carried by markers (§7.11 rule 2, §7.12 rule 3).
   - **The wording still names the wrong kinds.** §12.3's binding becomes *a statement that confers a function on the
     grantee (`identity_confers_function`: a cert, a handoff or a recovery), verified as its issuer's statement*.
   - No row: the hook is a MAY.

5. **ROLE's `recognize-on-attestation` (§4.7) is `identity_verify_cert`, and is not a §7.12 reader.** §4.7 says an agent
   cert is recognized when it is *"signed by an identity the local peer recognizes"*, and it names no procedure. Three
   implementations each wrote a walk that looks for a controller `identity-cert` whose `attested` is the agent cert's
   signer. That walk misses a handoff's key, a recovery's key and a sub-controller, all of which `identity_verify_cert`
   step 5 already follows (§4.3: *"the chain entry for `new_key`'s function is the handoff itself"*). Two conformant
   peers that recognize different agents of one identity are a divergence across a peer boundary, so the rule is a MUST.
   - **ROLE §4.7 gains one sentence:** an agent cert is recognized when `identity_verify_cert` passes for it and the
     quorum link its chain walk ends at is the reader's own `trusts_quorum`, or is the quorum of a contacts entry the
     reader holds for the identity (`EXTENSION-IDENTITY` §9.4).
   - **The reach is the verifier's:** an agent cert the old key signed is still recognized after a handoff, as it still
     verifies (§7.12, *"what a handoff does not do"*). An identity whose old key is not trusted recovers it.
   - **What a check set must drive:** under `identity_required`, after H, an agent cert signed by k2 → recognized.
     **Control:** an agent cert whose chain ends at a quorum the reader neither trusts nor holds an entry for → not
     recognized.

**Cut H** builds items 1, 2, 3 and 5 at every implementation, with item 4 as wording, and each check-set line above
becomes a row. **The fold of `EXTENSION-IDENTITY` 3.14 and `EXTENSION-ROLE` 2.7 waits on cut H's three-implementation
gate**, because item 1 changes §7.12 rule 1, and a fold before its build would be refolded.

### 7.15 One statement, one verdict: a walk counts only what the verifier accepts, and no verdict depends on which chain is tried first `[MUST]`

*Ruled 2026-11-10, from cut H's build at one implementation, before the other two build it.* Three readings came out of
that build. **They are one defect, so they get one rule.** IDENTITY has two procedures that judge a statement on a road:
`identity_verify_cert` and the walks that find a road. Each walk asks a subset of the verifier's checks, picked by
listing what it keeps. §7.7 already ruled that a link is checked by **what the verifier omits, never by a list of what it
keeps**, so that a check added later reaches every link. The walks were left out of that ruling, and each reading is a
place where the list falls short.

**The three cases.**
1. **§7.12 rule 1's walk counts a statement the verifier refuses.** C is Q's controller cert for k1, H hands it off to
   k2, and **Q**, the anchor, revokes H. `identity_verify_cert(H)` refuses it at step 3 (`authority_revoked`). Rule 1's
   *counts* is admissible (steps 1 and 4), live (step 2) and not ended, so it never asks step 3. The walk still counts
   H, so k2 holds `controller` and its cap is admitted, while every cert k2 signs fails as `chain_link_invalid`. **The
   anchor's own revocation is weaker than the key it revokes.** That is an authority defect, not only a mismatch. The
   same list also leaves out step 4a: a `public` handoff whose new key is one §9.2 confines is refused by the verifier
   and counted by the walk.
2. **§3.6 step 5 takes the first chain, then checks its links.** The walk is existential over links that are
   admissible, live and not ended. It returns the first chain in `content_hash` order, and then every link of that one
   chain gets steps 1–4a. A first chain whose link fails step 3 or 4a refuses the cert, even when another chain would
   verify. **`EXTENSION-ATTESTATION` §5.1 says the opposite:** *"a chain is valid if one exists"*, and the walk *"does
   not get to pick a candidate that cannot terminate."* So whether a cert with a good road verifies depends on how its
   statements' hashes sort. One way it happens with no attacker at all: an identity revokes a stale sub-controller cert
   for key s and issues a fresh one. If the revoked cert's hash sorts first, nothing s signs verifies.
3. **§7.14 item 5 says *"the quorum link its chain walk ends at"*.** That reads as the one chain the walk returns. A
   controller certified under two quorums then ends at whichever is tried first, so an agent of the trusted identity goes
   unrecognized. One implementation built that reading and its own gate caught it.

**The rule.**
1. **A walk counts a statement only where `identity_verify_link` passes for it `[MUST]`.** `identity_find_authorizing`
   returns a candidate only where `identity_verify_link` passes for it and it is not ended. **The loop after step 5's
   walk goes.** Every link the walk returns has then passed steps 1–4a, so the walk is existential over verified links:
   **a cert verifies when some chain of verified links reaches a quorum link.** No verdict depends on the order in which
   chains are tried. `chain_link_invalid` folds into `chain_to_quorum_not_found`. Error names are diagnostic (§3.6), so
   no wire code moves.
2. **§7.12 rule 1's predicates are restated in the same terms `[MUST]`.** A statement **counts** where
   `identity_verify_link` passes for it and it is not ended. A statement is **a link** where it has a next step for which
   `identity_verify_link` passes, whether or not that step is ended. This replaces *"admissible and live"* in both
   sentences, and it leaves alone the cut G amendment's line between *not live* and *ended*. A revocation that counts,
   whoever signed it (H's own issuer, or the anchor under step 3), says the handoff does not count. The road then reads
   as though H was never made, and C is the head again. An ending still ends without reviving anyone.
3. **ROLE §4.7's sentence is the existential one `[MUST]`.** *An agent cert is recognized when `identity_verify_cert`
   passes for it by a chain whose quorum link is the reader's own `trusts_quorum`, or is the quorum of a contacts entry the
   reader holds for the identity (`EXTENSION-IDENTITY` §9.4).* That is the walk run with the recognizing quorums as its
   terminate predicate. It changes nothing §7.14 item 5 ruled, and it drops the singular *"its chain"*.
4. **One road is deliberately not restated: `identity_anchor_for`'s certified check (§7.14 item 2).** It stays at
   admissible and live, with no step 3 and no ended test. Step 3 calls `identity_is_authorized_revoker`, which calls
   `identity_anchor_for`. If that check asked step 3, a revocation's authority would be decided by the revocation's own
   verdict. This is the reason item 2 already gives for leaving out the ended test, and it is the one reader that is
   *judged against*, never a judge.

**Why this and not a narrower patch.** Adding step 3 to rule 1's list would close case 1 and leave step 4a out, and the
next check added to the verifier would open the gap again. Defining the walks by `identity_verify_link` makes the walks
and the verifier one judgement, which is the property §7.7 rule 3 (*one statement, one verdict*) already requires within
a verification.

**Cost and termination.** `identity_verify_link` never walks: it is steps 1–4a. Its nested calls
(`identity_is_ended`, `identity_anchor_for`, `identity_confined_keys`) reach `identity_verify_cert` only for top-level
recoveries and retirements, which have no step 5. Under §7.7 rule 3, each statement gets one verdict per top-level
verification, kept and reused. **A holders walk (§7.12 rule 1) is one top-level verification for that purpose.** The cost
is one `identity_verify_link` per statement reached, and the walk stays within `EXTENSION-ATTESTATION` §9.1's bound.

**What does not change.** §7.14 item 3's `(revocation, *)` arm is unchanged. It marks every key a counting revocation
makes stop holding, and under rule 2 an anchor's revocation of a handoff now does that for its new key. The re-mint for a
head that comes back is unchanged too: `configure` mints for it, exactly as when a handoff's own issuer revokes it
(§7.12, amended).

**What a check set must drive:**
- C for k1, H (k1 → k2), then **Q's revocation of H** arrives by sync → k2's cap is refused, `configure` mints for k1
  and not for k2, and the resolver answers k1. **Control:** a revocation of H by k2, which is neither H's issuer nor the
  anchor, is bound and counts toward nothing, so k2 still holds.
- **Step 4a on a road:** a `public` handoff of C whose new key is a sub-controller's key (in §9.2's set) → that key
  holds nothing, and k1 still holds.
- **Order:** an agent cert A whose signer s has two authorizing certs, X and Y, each with its own road to Q, where
  **the anchor has revoked a link on X's road** → A verifies. Drive it twice, so that X's road is tried first in one run
  and second in the other (X and Y swap roles). **Control:** both roads' links revoked → A does not verify.
- ROLE: the recognizing-quorum row is the multi-quorum controller row cut H already carries. Item 3 adds no row.

**Cut H carries these as H-6 (rules 1 and 2) and H-7 (rule 3, wording).** H-6 is one change to `identity_find_authorizing`
and to rule 1's two predicates. The two implementations that have not yet built cut H build it in the same pass. **The
fold of `EXTENSION-IDENTITY` 3.14 and `EXTENSION-ROLE` 2.7 waits on cut H's three-implementation gate, with H-6
included.**

### 7.16 A link confers on its key the function the statement it authorizes needs, so a retirement is never a root `[MUST]`

*Ruled 2026-11-11, from the gate cut H passed at all three implementations.* One implementation raised a reading while building cut H.
The other two drove it on the wire, and it is a hole under the text at both of them. Reading the mechanism finds a wider
defect behind it, so this section rules both. **Only the part that needs no new interface rides the 3.14 fold.**

**The case.** Q retires C, the controller cert for k1, and k1 then signs an agent cert A. Step 5 asks
`identity_find_authorizing` for k1. C is ended, so it drops out. The retirement R has `attested` k1, and
`identity_verify_link` passes for it as Q's K-of-N statement. R is not itself ended, and its `attesting` is a quorum, so
`identity_is_quorum_link(R)` holds. The walk therefore returns `[A, R]`, and A verifies. Under §7.14 item 5 a reader that
trusts Q then gives A's agent the default role. §4.3 says a retirement *"terminates the chain dead"*, but step 5 treats
it as the chain's root. **What a quorum does to a key it no longer trusts becomes that key's authority.** No
check set drove this case, so the gate stayed green.

**The defect behind it.** §4.1 names, for each kind, who signs it:

| kind | signer must hold |
|---|---|
| sub-controller cert | `controller` |
| identifier cert | `controller` |
| agent cert | `controller` (three-key) or `identifier` (four-key) |
| app-defined cert | §4.1: *per app rules; default single-sig* |
| `identity-rotation-handoff` | the function its target confers (4b already checks `attesting == target.attested`) |

Nothing checks that the signer holds that function. `identity_topology_for` gives these kinds
`expected_signer: att.attesting`, so `att.attesting != topology.expected_signer` can never hold. That makes the check a
signature check only. Step 5 then takes as a link **any** statement whose `attested` is the signer. A retirement is
the link that confers **no** function. The other case is a link that confers the **wrong** function: an agent key, whose
own agent cert is a verified link, signs an agent cert or a sub-controller cert, and that cert verifies through the
agent's road. §14.1 gives an agent cross-peer capabilities, not certs. §9.6 places the power to sign new agent certs with the
identifier's or the controller's key. Under the text as written, that power belongs to every agent key, which is the hot
key on every device. *(Derived from the text. Read in the source of two implementations, where the
topology is the same tautology. Not driven on the wire anywhere.)*

**The rule — the invariant, stated once.**
1. **A parent is a link only where it confers on the child's `attesting` key the function §4.1 names for the child's
   signer `[MUST]`**, as `identity_confers_function` reads it. That function is `controller` for a sub-controller,
   identifier or app-defined cert, `controller` or `identifier` for an agent cert, and for a handoff the function its
   target confers. An app that needs another issuer for its function wraps `identity_verify_cert`, which §4.1 already
   provides for. A retirement confers no function, so it is never a link, and so never a quorum link.
2. **The walk's `find_authorizing_fn` sees the statement it extends `[MUST]`.** `EXTENSION-ATTESTATION` §5.1 calls it
   with `current.attesting` only, and rule 1 depends on `current`. ATTESTATION gains `current` as an argument, and the
   default ignores it. The bound is unchanged. Whether a parent's own road terminates does not depend on which child
   reached it, so §9.1's *"a node that failed with more steps remaining cannot succeed with fewer"* still holds.

**What rides IDENTITY 3.14 — cut H-8.** One consequence of rule 1 needs neither rule 2 nor a table. **A statement that
confers no function on its `attested` is never a link, and never a root, in any IDENTITY walk `[MUST]`.** A statement
confers a function when it is a cert, or a handoff or recovery whose target confers one (`identity_confers_function`'s
inheritance). This is a property of the candidate alone, so `identity_find_authorizing` can apply it with the interface it
has. It is strictly implied by rule 1, because a statement that confers no function cannot confer the one a signer needs.
So building it now is not undone when rule 1 lands. **It is stated over every walk, not over step 5**, because the same
gap stays open in any walk that takes a quorum-attesting statement by listing what it excludes. The term *root* above
already requires a root to confer the function, and H-8 makes every walk read it that way.

**Why H-8 rides, and rules 1–2 do not.**
- **H-8 is validated in the sense this set uses.** One predicate, built at one implementation, prototyped at a second
  with its suite green, and a wire row that fails before it and passes after.
- **H-8 is also the precondition for the remedy to the wider defect.** Today the remedy for a compromised agent key is
  to retire its cert, so that every cert below it loses its road. Without H-8, the retirement is itself that road.
- **Rules 1–2 change ATTESTATION's interface for every consumer of the walk.** They also make a choice for app-defined
  functions, have been built nowhere and driven nowhere. The defect is already in the landed 3.13 text, and the fold
  neither introduces it nor widens it. **Rules 1–2 are the follow-on's first item**, with `EXTENSION-ATTESTATION` 1.9.
  The 3.14 fold's disclosure names rule 1 as ruled and not enforced.

**Two results from building cut H-6, adopted.**
- **The resolver's predicate.** Inside a quorum resolution, §7.15 rule 2's *passes* is the set the resolver already
  evaluates under the resolution's bound (structure; liveness under the default policy; a root's K-of-N by Q at
  `as_of`), plus step 3 (a revocation verified and live under the bound, by a revoker judged through the same bounded
  read) and step 4a. That is §7.15 rule 2 under `EXTENSION-QUORUM` §5.2's bound, which §3.6 already requires of every nested call.
  It folds as written.
- **A reader with no anchor for Q** resolves a handoff that Q has revoked to its new key. This is the stated cost of the
  reader's-own-anchor rule: the same reader does not apply Q's recovery either. The proposed fix goes to the follow-on:
  when resolving Q, Q is the anchor for statements on Q's own rotation roads.

**What a check set must drive (H-8):**
- **IDENTITY:** C for k1, a retirement of C by Q, and then an agent cert signed by k1 → the create answers
  `400 attestation_not_verified`. **Control first:** the same agent cert before the retirement is created.
- **ROLE:** the same sequence on the recognition rig → the agent is not recognized; the control is recognized.
- **Every walk:** each implementation names the walks in which it takes a quorum-attesting statement, and drives a
  retirement through each one that was open.

**The fold of `EXTENSION-IDENTITY` 3.14 and `EXTENSION-ROLE` 2.7 waits on H-8's three-implementation gate.** Cut H
without H-8 passed that gate at all three implementations, so §7.14 and §7.15 are validated.

## 8. Carried here when the signature companion folded (2026-11-06)

The signature companion folded with core `0.8.3.31` and closed its scope at its DRAFT 16: anything that is not a
defect in one of its own items comes here. **This section is the index for IDENTITY's next revision**, so that
nothing raised during the companion's eighteen drafts has to be found again in a packet. Each entry says what is
decided and what is not. §7's four rulings are built at three implementations and measured across two peers. They
are not folded, and they fold with the rest of this revision. *(2026-11-09: they folded into 3.13; §9 says what did and did not.)*

### 8.1 Ruled, text owed

| | subject | state |
|---|---|---|
| 1 | §7.3: a `put` arrival runs the keeper | **ruled 2026-11-06** (§7.3). Two builds kept carried signatures and one kept none. |
| 2 | §9.2 and a revocation | **ruled: a revocation is exempt from §7.1's refusal.** Refusing a removal fails open (§7.4), and a quorum's revocation counts only K-of-N under the reader's anchor, so a confined key cannot revoke on its own. Every build already exempts it. §7.1 says so in one clause. |
| 3 | §7.4: how a bound revocation comes to verify | **direction ruled** (§7.4, *Open*): the read recipe's third road. The rule text and the holder's reachability are owed. |
| 4 | §7.6: a caller-requested `configure`'s record and the cap minted from it | **ruled 2026-11-07** (§7.6), built at three implementations. **Item 4 ruled 2026-11-09:** no `expires_at` from a caller with none, and revoking the record's link revokes the caps minted from it. A record born dead answers `403 capability_expired`. |
| 5 | §7.7: §3.6 step 5 is exponential, and the cheap fix drops step 3 | **ruled 2026-11-09** (§7.7), built at three implementations (cut D). **Amended after cut D:** a link gets every check but the walk, §9.2 included as step 4a, and a nested verification joins the outer one. |
| 6 | §7.8: `create_quorum`'s `peer_config` seed | **ruled 2026-11-09** (§7.8). Removed: the trust anchor has one writer, `configure`. Built at three implementations (cut D). |
| 7 | §7.9: a controller cap is tied to what it was minted under | **ruled 2026-11-09** (§7.9). The peer names every controller cap it granted, with its link. Both cascades read that, never the slots alone. Replacing the record revokes nothing by itself. `created_at` is the mint time. **Built at three implementations (cut E); amended after it** with four sentences, and a configure that narrows or moves the anchor withdraws nothing (rule 3, CAP-4). |
| 8 | §7.10: a local cap ends no later than its cert | **ruled 2026-11-09, built at three implementations (cut F).** **Amended 2026-11-10:** the bound is the holder's road, a controller cap only, and the check-set line drives `expires_at` plus the renewal control. Folds with §7.11–§7.13. |
| 9 | §7.11: the controller-cap mint set, and a recovery marks the old key's caps | **ruled 2026-11-06** (backlog E-9, E-10), **written here 2026-11-09, built at three implementations (cut F).** **Amended 2026-11-10:** rule 1's set is §7.12's holders, and rule 2 reaches every holder an ending ends. Folds with §7.10, §7.12, §7.13. |
| 10 | §7.12: a handoff moves the function | **ruled 2026-11-10, not built.** One definition of the holders, read by every reader whose subject it is. It holds the fold of §7.10 and §7.11, because §7.11's rule 1 now names it. |
| 11 | §7.13: phases 2–3 on a local create; the agent row out; phase 2's lookup | **ruled 2026-11-10.** Item 1 is against landed text and is built at three implementations. Item 2 removes a row nothing built. Item 3 is wording. |

### 8.2 Open: IDENTITY, ATTESTATION and QUORUM text

- **§7.2's *"or any side effect"* has no conforming build for two movers onto one key.** Two rotations in one write
  that both move the entry for one key, both accepted in both orders, leave it last-writer-wins. Also, a statement
  accepted and then refused within the iteration keeps an entry move it already made. Either a tie-break, or the MUST
  binds verdicts plus effects computed from the fixed-point state. **What is settled:** effects no verdict reads (the
  local capability issue and revoke of §6.3 phase 2) run once, at the fixed point, for statements still accepted. A
  build that ran them on first acceptance revoked a capability permanently in one bind order and not the other.
- ~~**A configure that moves `trusts_quorum` leaves the old quorum's controller caps live.**~~ **Closed 2026-11-09 by
  §7.9 rule 3:** a configure withdraws nothing already granted, and withdrawal is `revoke` (CAP-4). The rule held here,
  ending a cap whose grantee is no longer a live controller, is declined (§7.9, *Amended after cut E*).
- **One key that is both an identity's handle and its internal controller.** Is it confined under §7.1? Two builds
  read it literally (confined), and none argues otherwise.
- **`EXTENSION-ENCRYPTION` §4.2.c lets a sub-controller sign a `public` Tier-C encryption cert, and §7.1 refuses it.**
  So a sub-controller can never publish a key contacts can encrypt to, and neither can a four-key controller.
  Either that is intended and ENCRYPTION says so, or §7.1 gains a carve-out. Nobody has built either.
- **§7.1 defines the set over a *live* `identity-cert`, then keeps an ended controller's key in it.** One of the two
  sentences is wrong. The second is the ruling.
- **IDENTITY §4.2's four-key example and §7.2 disagree about who signs what.** §4.2 has the founder quorum issue the
  controller cert with `attesting = identifier_hash`, while §7.2 has the controller sign the identifier cert. The
  rules are mechanical and builds given the same bytes agree. They disagree only about which fixture is the four-key
  shape.
- **How a contact attributes a verified agent cert to an identity** (companion §3). Step 5 of `identity_verify_cert`
  ends at any quorum. The likely answer has the shape of the reader's-anchor rule for lifecycle events.
- **`create_attestation` and `supersede_attestation` name a path the caller cannot compute** (companion §3). Which
  subject a tier-scoped creation names.
- **`revoke_attestation`'s request and revoker** (companion §3). Which revoker the operation authors, how the caller
  names it, and a row comparing the authored hash with the one the caller signed.
- **An h signature that arrives after its publish** (companion §3). Whether seeding is evaluated again when it is kept.
- **A quorum's statements across its own membership change, and recovering a forked quorum** (companion §3). Both
  are about the quorum lifecycle, and they share one input the text lacks: a pre-committed next set, a witness, or an
  authority outside the chain.
- **Rows across two peers for the companion's revocation, retirement-at-a-dead-entry and handle-bearing rules.** They
  are driven in-process until this revision.
- **A quorum's revocation of one of its own events has no stated home or sync road.** QUORUM §4.4 case 1 says how such a
  revocation counts, and nothing says where it is stored or how a reader that did not see it written comes to hold it.
  *(Carried 2026-11-10: it was homed to this index and was not in it.)*

### 8.3 Not this revision's, and where they went

- **Core §9.0's core-profile category list omits the category that measures `CORE-RESOURCE-EFFECTIVE-1`**, which §11
  lists as core. So no core-profile run measures §6.2's `register` cardinality, a MUST since `0.8.2.20`. The vector's
  arms a, c, d and e are fixtured on an extension operation, so the category cannot simply be added. In the interim,
  the oracle moves the two `register` rows into `handlers`. The text fix belongs to the next core revision: re-fixture
  those arms on a core operation, then add the category to §9.0.
- **Core §5.5 `check_creator_authority`'s single-signature branch verifies no signature** (companion §3). A core
  proposal.
- **An implementation that runs none of §6.3's phase-2 capability effects on arrival** is a build defect against
  landed text, not a text question. That implementation tracks it.

### 8.4 Found while folding (2026-11-06)

- **Item 58's *"a live cert by Q"*.** *(2026-11-10: the handoff half is closed by §7.12, and its roots by §7.14 item 2. A handle reached through a
  handoff is a holder under Q. The sub-controller half stays open.)* As folded, it is an attestation whose `attesting` is Q, that confers controller
  or identifier, and that verifies and is live. A handle reached only through a handoff, whose `attesting` is the old
  key, or through a sub-controller's cert matches no Q cert, so the event falls back to a contacts entry and may not
  apply at the identity's own agents. Whether *"whatever the named handle is"* means more needs a ruling.
- **`EXTENSION-ATTESTATION`'s generic `:create` cannot learn a non-peer party's entitled signers.** Its verifier
  hook carries `claims` and `verify` and no signer selection. QUORUM's own operations keep their own signatures, so
  nothing is lost through them; an `attestation:create` whose `attesting` is a quorum keeps nothing.
- **`EXTENSION-GROUP` §5.6 still resolves members *"at signature-verification time"***, which QUORUM 1.3 §4.1 and
  §5.2 replace with a set resolved once. Its `signer_resolution` citation also names IDENTITY §3.1.
- **`EXTENSION-ENCRYPTION` §7.4's `signer` comment** still names an identity-cert hash for Tier C, while the pointer
  is the sender's and verification dispatches from the sender's `key_type`.
- **IDENTITY §13.5** stores a recovery of an internal identifier cert under `public/`, which contradicts
  `same_tier_path` unless the identifier cert was published.
- **IDENTITY §5.4 and §6.4, and `GUIDE-IDENTITY` throughout**: sentences that name an implementation's fixtures, and
  version pointers (`v3.0`, `v3.3 §…`) that predate several revisions. Hygiene, for the same revision.
- **`VALIDATION-MATRIX-IDENTITY-FOUNDATIONS.md` is cited from ten published documents and a public reader can reach none of
  it.** It survives only in the pre-split design archive, and it consolidates vectors for ATTESTATION 1.0, QUORUM 1.0 and
  IDENTITY 3.2, so it would be stale if it were reachable. Each site cites the current spec's own conformance section or
  loses the citation. Hygiene, for the same revision. *(Carried 2026-11-10, as above.)*

## 9. Folded into `EXTENSION-IDENTITY` 3.13 (2026-11-09) — partial

**This is a partial fold.** What landed, and where:

| ruling | landed at |
|---|---|
| §7.1 and §8.1 row 2: §9.2's set, a revocation exempt, an ended key kept | §9.2 (rewritten; the implementation note's removal is withdrawn), §3.6 `identity_confined_keys`, §10.1 |
| §7.2: one write is judged once; the settled half of §8.2's first bullet (local capability effects once, at the fixed point) | §6.3 |
| §7.3: a remote `put` is an arrival, the keeper included | §6.3 |
| §7.4: phase 2a does not unbind a revocation | §6.3 |
| §7.6: `peer_config` is stored authority; the controller cap's fields; a record born dead | §3.2 (schema and rule), §6.0a phases 3–4, §6.3's dispatch table, §6.4, §6.5 |
| §7.7: verified once, `identity_verify_link`, step 4a and its placement | §3.6 (pseudocode and *Verified once*) |
| §7.8: `create_quorum` writes no `peer_config` | §6 (both tables and the bullet), `GUIDE-IDENTITY`'s operation table |
| §7.9: the index, both cascades, re-mint, a configure withdraws nothing | §6.0e, §6.0a phase 3, §6.4 |

**Not folded, and why:**
- **§7.2's *"or any side effect"*.** §8.2's first bullet shows it has no conforming build for two movers onto one key.
  The fold carries the verdict rule and the settled effect rule. The tie-break stays in §8.2.
- **§7.4's *until*** (§8.1 row 3): the direction is ruled, the rule text and the holder's reachability are not.
- **§7.10 and §7.11**: ruled and not built at every implementation. They are the next revision's first items.
- **§8.2 and §8.4**: open, except the anchor move, which §7.9 rule 3 closed and which folded as §6.0e's last
  paragraph. §8.4's hygiene items are not swept here, except §6.4's fixture sentence and §6.3's citation of a
  validation matrix that does not exist, both removed.

**Disclosure — the conformance cells this fold crosses, and their drive state.** The checks are one check set,
run against three implementations. Agreement on one check set is not independent convergence.
- §7.1–§7.5: rows passed at three implementations, before the arrival path was ruled here.
- §7.6–§7.9: every row §7.6–§7.9 name passed at three implementations on the last three-seat gate.
- **Not driven anywhere:** §7.7's placement row (added after the gate); rule 4 of §7.7 (by injection at one
  implementation only); §7.9's one-millisecond edge driven in-process at each implementation and passing over the wire
  only by timing.
- **The conformance anchor has run none of the rows for §7.6–§7.9, and has no cells for them.** *(Corrected
  2026-11-10. This bullet said the anchor's scope table lists the IDENTITY cells and that they are the anchor's to
  drive. Both were false: the anchor's table is the core algebra, the rows that sentence rested on are the core fold's
  cell disclosure, and the anchor hosts no extension.)* §7.6–§7.9's rows are driven by **one check set, at three
  implementations, and by no second one.** That is one oracle, and one oracle cannot tell its own error from a peer's.
  The disclosure is that, not coverage on its way.

