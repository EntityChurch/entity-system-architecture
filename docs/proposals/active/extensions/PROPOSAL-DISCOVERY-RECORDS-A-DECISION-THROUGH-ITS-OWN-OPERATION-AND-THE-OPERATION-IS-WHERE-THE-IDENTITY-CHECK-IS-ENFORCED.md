# PROPOSAL — Discovery records a decision through its own operation, and the operation is where the identity check is enforced

**Status:** DRAFT 1 (2026-11-10). Amendment 1 (2026-11-25, `own_device`) is **WITHDRAWN** by Amendment 2 (2026-11-25): a decision carries an outcome and a grant, and nothing else
**Proposes:** the `system/discovery:decide` operation, its `decision-request` / `decision-result` types, where a decision is written, and the `discovery-decide` capability.
**Target:** `specs/extensions/EXTENSION-DISCOVERY.md` 1.2 → 1.3 — header *Owned handler ops*; §2.1 (where a decision is written);
§2.2 (sequencing); new §2.3 (`decide`); §4 (its capability); §7 (path); §8.1, §8.4 (the conformance rows move onto the
operation). Companion: `guides/GUIDE-EXTENSION-DEVELOPMENT.md` §3.3, one sentence on what **(closed)** does not mean.
`SDK-EXTENSION-OPERATIONS` §14.1 gains the row at the fold. No core change. No wire renumber.
**Rests on:** `EXTENSION-DISCOVERY` §2, §2.1, §2.2, §2.2.1, §4, §7, §8 · `ENTITY-CORE-PROTOCOL` §3.6 (capability
`granter`/`grantee`), §6.2 (the capability handler mints; `request`, `delegate`), §6.8 (a sub-request is authorized on
the executing handler's grant, never on a propagated caller capability) · `SDK-EXTENSION-OPERATIONS` §15.1
(load-bearing types are created through the owning handler — restating `ENTITY-CORE-PROTOCOL` §6.3, *Tree-handler access is kernel-level*, which is the rule's home) · `EXTENSION-ATTESTATION` §7 (closed-namespace ownership).
**Terms:** grant outcome — `grant-limited` or `grant-more`, the two outcomes that carry a grant.
**Configuration space:** none. No new choice for a peer; the operation removes one (where a decision is written).

---

## 0. The hole

`EXTENSION-DISCOVERY` makes the decision the whole of admission: §8.1 *"require explicit `decision` before
admission"*, §8.4 *"MUST NOT silently admit a candidate without an explicit `decision` outcome"*, and §8.4 *"MUST NOT
issue a `grant-limited` / `grant-more` cap when the post-IDENTIFY identity-claim hash doesn't match the candidate's
non-null `identity_hint`"*. The extension's own operations are `announce`, `announce-stop` and `scan`. **Nothing writes
a decision, §7 retains decisions durably without naming where they live, and the identity check has no site.**

Three consequences, each from the text alone:

1. **Two hosts write two different records.** With no path and no operation, each host chooses where a decision goes
   and what it validates. A person's own devices sync their admission history (§7 calls it *"auditable history of who
   was admitted"*), and one device's history is unreadable at the other.
2. **The fail-closed identity check is a property nobody can test.** §8.4's second row is a security property: a
   person agreed to admit *the peer the candidate claimed to be*. A check that lives in each host's orchestration
   code cannot be driven by a conformance case, and a host that omits it is indistinguishable from one that has it.
3. **The type carries a capability reference and is written by a put.** `decision.grant` names a
   `system/capability/grant`. Core §6.3 (and `SDK-EXTENSION-OPERATIONS` §15.1, restating it) names capability references first among
   the load-bearing contents that are created through the owning handler's operation. Writing this one type by a direct
   `tree:put` would make §15.1 advisory for the type whose purpose is to name a capability.

**Prior art.** One implementation already exposes a fourth operation, `decide`, which validates the
outcome/grant pairing and writes the decision at `system/discovery/decision/{hash_hex}`, and carries its identity check
in a separate host-invoked hook at IDENTIFY completion. A second implementation defines the same path and has not wired
an admission path. This proposal takes the path and the operation's name from that prior art, and moves the identity
check onto the operation.

## 1. Ruling — discovery owns a `decide` operation

**Of the two readings the hole admits — a host writes the decision by `tree:put`, or discovery is missing an
operation — the second is the one the corpus already requires.** §15.1 settles it for any type carrying a capability
reference, and the identity check needs a site that a conformance case can reach. **No host satisfies §8.1 as the
extension stands; that is a defect in the extension, not in the hosts.**

### 1.1 What **(closed)** means, and what it does not

`(closed)` on an *Owned namespaces* line is defined by `GUIDE-EXTENSION-DEVELOPMENT` §3.3, pointing at
`EXTENSION-ATTESTATION` §7: **no other extension binds paths inside the owner's subtree.** It governs *what may
occupy* the namespace — only the owner's types, at the owner's paths — and says nothing about *who may write an
instance there*. Who may write is the capability system's answer, and *how* a load-bearing type is written is
§15.1's. So `(closed)` alone neither forbids a host's put nor permits it; §15.1 forbids it for this type. The guide
gains that sentence (§4 below), because a reader who meets `(closed)` in a header looks for a writer rule in it.

## 2. The operation

```
system/discovery:decide(candidate, outcome, grant?) → system/discovery/decision-result

system/discovery/decision-request := {
  candidate: <system/hash, BARE>,          ; the candidate this decision is about
  outcome:   "ignore" | "track" | "grant-limited" | "grant-more",
  grant:     <system/hash, BARE>?          ; present iff outcome is grant-limited or grant-more
}
system/discovery/decision-result := {
  decision:  <system/hash, BARE>           ; content hash of the written decision
}
```

The handler, in order, and refusing at the first failure:

1. **The candidate resolves** to a `system/discovery/candidate` this peer holds — else `400 unknown_candidate`. **Not 404**: `candidate` is a parameter value, not an addressed resource — the reasoning Appendix A already gives for `unknown_backend`.
2. **The pairing holds** — `grant` present for the two grant outcomes, absent for `ignore` and `track` — else
   `400 grant_required` / `400 unexpected_grant`. (§2.1's schema already says `null for ignore/track`; this makes
   the converse a refusal.)
3. **For a grant outcome, the candidate is an identified chain head**: its `peer_id` is present and no successor this
   peer holds supersedes it — else `409 candidate_not_identified` / `409 candidate_superseded`. *A grant needs a
   grantee, and before IDENTIFY there is none* (§2.2).
4. **For a grant outcome, every non-null `identity_hint` on the chain from this head back to its root equals the
   content hash of the `system/discovery/identity-claim` built from the head's `peer_id`** (§2.2.1) — else
   `403 identity_hint_mismatch`. **This is §8.4's second row, now at a site.** The root's hint is the one the person
   saw; checking only the head would accept a successor that restated the hint for whoever answered.
5. **For a grant outcome, the grant is the admission it claims to be**: `grant` resolves to a
   `system/capability/grant` whose chain root `granter` is this peer and whose leaf `grantee` is the content hash of
   the `system/peer` for the head's `peer_id` (core §3.6) — else `400 grant_mismatch`.
6. **Write** the decision, `decided_at` set by the handler, at `system/discovery/decision/{content_hash_hex}`, and
   return its hash.

**Why `decide` does not mint the grant.** Discovery is the *initiator* of a grant, never its *authority* (§2). Minting
inside `decide` would be a sub-request to the capability handler, and core §6.8 authorizes a sub-request on the
executing handler's grant, never on the caller's — so discovery's own grant would have to hold minting authority over
every peer it ever admits, which is the authority §4 says discovery does not have. **So the grant is minted by the
caller through `system/capability:request` or `delegate`, and `decide` verifies that the grant is the one the
candidate warrants.**

**The order that follows, and the rule that keeps it safe.** Because minting and recording are two operations, a
grant exists for a moment before its decision does. **A peer MUST NOT treat a grant minted for a discovery admission as
an admission until `decide` naming it has succeeded, and on a refusal at step 4 or 5 MUST revoke it**
(`system/capability:revoke`). Steps 1–4 depend only on the candidate chain, so a caller can know before minting
whether step 4 will pass — §2.3 says so, so a host checks first and the revoke path is the exception.

**Decisions are immutable and successive.** A later decision about the same chain (*grant more*; a narrowing; a
withdrawal recorded as `ignore`) is a new decision; the latest by `decided_at` for a chain is the standing one. A
decision never revokes a grant; a revocation is the capability handler's, and the decision records the person's act
beside it.

## 3. Sequencing, restated (§2.2)

§2.2 step 2 today lets a grant outcome be decided on `candidate_0`, before IDENTIFY — a decision that would need a
`grant` and cannot have one. Restated:

1. A backend surfaces `candidate_0` (`peer_id` absent).
2. The person chooses. **`ignore` and `track` are decided here.** For a grant choice, the host connects against
   `endpoint_hint`; **connecting is not admitting** — dialing to IDENTIFY requires nothing of the candidate and grants
   it nothing.
3. IDENTIFY completes; the successor `candidate_1` (`peer_id` present, `supersedes: candidate_0`) is written.
4. The grant is minted to `candidate_1`'s peer and `decide(candidate_1, grant-limited | grant-more, grant)` records it.

## 4. Text changes at the fold

| where | change |
|---|---|
| header *Owned handler ops* | add `system/discovery:decide` (§2.3) |
| §2.1 | a decision is written at `system/discovery/decision/{content_hash_hex}`; the request and result types |
| §2.2 | §3 above replaces steps 2–5 |
| new §2.3 | §2 above |
| §4 | `system/capability/discovery-decide` — who may record admissions on this peer; §4.1's seed grants it to the local peer. **It grants no access**: it records a decision about a grant the caller already holds the authority to mint. §4's *no "discovery grants access" cap* stands |
| §7 | retention names `system/discovery/decision/{content_hash_hex}` |
| §8.1 | *"require explicit `decision`"* → *"`decide` per §2.3, including steps 3–5's refusals"* |
| §8.4 | the identity row cites §2.3 step 4; add *MUST NOT treat a grant as an admission before `decide` succeeds* |
| Appendix A | `unknown_candidate` 400 · `grant_required` / `unexpected_grant` / `grant_mismatch` 400 · `candidate_not_identified` / `candidate_superseded` 409 · `identity_hint_mismatch` 403 |
| `GUIDE-EXTENSION-DEVELOPMENT` §3.3 | after the `(closed)` sentence: *"It governs what binds inside the subtree, not who may write an instance there; who writes is capabilities, and how a load-bearing type is written is `SDK-EXTENSION-OPERATIONS` §15.1."* |

## 5. Conformance requirements (for the check set, not the set)

Each refusal in §2 steps 1–5 is driven, and a passing `decide` is driven for each outcome. **Step 4 is driven with a
two-link chain whose root carries a hint and whose head carries a different one**, since a check that reads only the
head passes every single-link case. A decision written on one peer is read on a second, and both agree on path and
bytes.

## 6. Open questions

- **Q1. Who writes the successor candidate (§2.2 step 5)?** It is written at IDENTIFY completion, which happens in the
  network layer, and today the host invokes it. An operation that takes a `peer_id` from its caller would let the
  caller name any peer; one that reads the authenticated peer from a session needs a session-to-candidate handle that
  NETWORK does not define. `decide`'s step 4 does not depend on the answer — it checks the chain whoever wrote it, and
  a local writer able to forge a successor already holds the authority to mint a grant directly. **Left to the first
  host that builds a dialled admission to report what fits.**
- **Q2. Is a pure check worth its own operation?** §2's ordering asks a host to know before minting whether step 4
  will pass. If hosts find that they reimplement step 4 to do so, `decide` gains a `verify_only` mode rather than each
  host carrying the check.
- **Q3. Does a peer serving the same person go through `decide`?** Yes, by this text: it is a grant outcome like any
  other (restated in Amendment 2). Whether its grant is filled from a standing per-person profile
  is the host's choice, inside step 5's constraint.

## Amendment 2 (2026-11-25): Amendment 1 is withdrawn. A decision carries an outcome and a grant, and nothing else

**Amendment 1 is withdrawn in full**: the `own_device` field, its `400 unexpected_own_device` refusal, its answer to
Q3 and its two §5 rows. Nothing of it is built at any reference kernel or host, and no seat is to build it.

**Why it is wrong.**

1. **It put a device into discovery, which has nothing to do with devices.** A device is the person's unit, real and
   above peers, agents and grants. Its layer, the administration of a person's peers, is not designed yet
   (`DESIGN-REGISTER` TU-18). Until it is, nothing below it can rest on it. Amendment 1 made it a field because `APP-CONVENTION-FILES` F-1 named *"a DISCOVERY decision … admitting that peer as their device"*,
   and it did not check the register before answering that F-1 needed one.
2. **It was a second authority.** The field decided whether a sender's history could graft onto a folder, beside the
   grant and outside it. It had no resource, no operations, and no delegation or revocation. Its own text said ending
   it *"changes no grant"*. In this model authority is a capability: a grant over a resource, carried as a token,
   checked by the handler (`ENTITY-CORE-PROTOCOL` §3.6, §6.2). Anything that decides authority and is not one of those
   is outside the model.
3. **The hole it closed is not a hole.** F-1's concern is answered by `EXTENSION-REVISION` `pull` and its parameters,
   under the caller's grant. That is `APP-CONVENTION-FILES` Amendment 7. Nothing in discovery has to say who a peer
   is to the person.

**Q3, restated in this model's terms.** Q3 asked whether a peer that serves the same person as the decider goes
through `decide`. **Yes, as a grant outcome like any other**, and that is DRAFT 1's answer. A decision carries the
`outcome` and the `grant` it minted. What the peer may then do is what that grant says. Whether the host fills the
grant from a standing profile is the host's choice, inside step 5's constraint.

## Amendment 1 (2026-11-25) — ⛔ WITHDRAWN by Amendment 2: a decision says whether the peer is one of the person's own devices

> **Withdrawn. Kept as the record of what was proposed. Do not build it.**

**The hole.** `APP-CONVENTION-FILES` F-1 names this operation's decision as one of the two means by which a host knows a
peer is *the person's own*: *"a DISCOVERY decision the person made admitting that peer as their device"*. Nothing in
this draft can record that. The outcome vocabulary is `ignore` · `track` · `grant-limited` · `grant-more`, and Q3 says a
device of the same person is *"a grant outcome like any other"*. So a host reading the standing decision about a peer
cannot tell *my laptop* from *a friend I granted more to*. Searched: this draft, `EXTENSION-DISCOVERY` 1.2 §2–§2.2.1, for
*device*, *own*, *mine*. The only device sentence is §0's note that a person's devices sync their admission history.

**Measured where it bites.** A host that follows F-1 and has no such means gives every kept folder a new id, which is
F-1's safe error. Then a folder kept on three of one person's peers is three folders, each following the one it came
from, and two followers can never converge with each other. The cause is this record, not the folder convention.

**The change.**

```
system/discovery/decision-request := {
  candidate:  <system/hash, BARE>,
  outcome:    "ignore" | "track" | "grant-limited" | "grant-more",
  grant:      <system/hash, BARE>?,
  own_device: <primitive/bool>?           ; Amendment 1: true iff the person admits this peer as one of
                                          ; their own devices. Only with a grant outcome.
}
```

The written `system/discovery/decision` carries `own_device` as the request did. Step 2 gains one refusal: **`own_device:
true` with `ignore` or `track` is `400 unexpected_own_device`**. A peer the person admits as their device is admitted;
a device that is only tracked is not one of the person's peers for anything that reads this field.

- **The person's act, and nobody else's.** `own_device` is set only through `decide`, which only a holder of
  `discovery-decide` dispatches (§4), at the receiving host, on the person's act in front of it. **The admitted peer
  never asserts it**: no field the sender writes, at IDENTIFY or after, sets or implies it. That is the property F-1
  needs, *a discriminator the sender does not choose and the receiver can verify*.
- **It is standing like the decision.** The latest decision by `decided_at` for a chain is the standing one (§2). A
  later decision without `own_device: true` ends it. Ending it changes no grant: a revocation stays the capability
  handler's, and a host that ends a device's standing revokes its grant beside it.
- **Absent is false.** A decision written before this amendment, or with the field absent, does not admit a peer as the
  person's device.
- **What it does not say.** It says the person admitted the peer as their device. It does not say the peer serves only
  that person: F-1's named residual (a peer may serve more than one identity) stands, and a host SHOULD say so in the
  admission dialogue when it knows.

**Q3 is answered by it.** A device of the same person goes through `decide` as a grant outcome, with `own_device:
true`. Whether its grant is filled from a standing per-person profile stays the host's choice, inside step 5.

**§5 gains two rows.** `own_device: true` with `track` is refused `400 unexpected_own_device`. A decision with
`own_device: true` written on one peer is read on a second with the same bytes, and a later decision without it is
the standing one.

## Document history

| draft | date | change |
|---|---|---|
| 1 | 2026-11-10 | first draft |
| 1, Am. 1 | 2026-11-25 | a decision says whether the peer is one of the person's own devices (`own_device`); Q3 answered |
| 1, Am. 2 | 2026-11-25 | Am. 1 withdrawn: a device belongs to a layer not yet designed, never to discovery, and the field was an authority outside the grant. Q3 is DRAFT 1's answer again |
