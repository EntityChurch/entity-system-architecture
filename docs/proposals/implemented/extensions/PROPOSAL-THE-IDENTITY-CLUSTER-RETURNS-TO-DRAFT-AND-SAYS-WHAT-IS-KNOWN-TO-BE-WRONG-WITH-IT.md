# PROPOSAL — the identity cluster returns to Draft, and says what is known to be wrong with it

**Proposes:** revisions of `EXTENSION-IDENTITY` (3.14), `EXTENSION-QUORUM` (1.6), `EXTENSION-ATTESTATION` (1.9),
`EXTENSION-GROUP` (1.6), `EXTENSION-ROLE` (2.8), `SYSTEM-IDENTITY-COMPOSITION` (1.1),
`ARCHITECTURE-IDENTITY-INFRASTRUCTURE` (1.1) and `SDK-IDENTITY-INFRASTRUCTURE` (0.7), and of `GUIDE-IDENTITY`,
`GUIDE-IDENTITY-SDK`, `GUIDE-QUORUM`, `GUIDE-ATTESTATION`, `GUIDE-GROUP` and `GUIDE-ROLE`.
**Status:** **FOLDED 2026-11-11.** Nothing in it is built: it changes what the documents claim about themselves, and
removes statements that are false about the core protocol. It adds no mechanism and changes no wire behavior.

---

## 1. The problem

The identity cluster is IDENTITY, QUORUM, ATTESTATION and GROUP, together with ROLE where ROLE consumes IDENTITY. Its
documents are marked `Status: Active`, which tells an implementer the text is fit to build. **It is not.** A review of
the cluster against the core protocol's capability model found defects that a remote party can exploit. They have one
structural source, so correcting them one at a time does not converge.

1. **A statement's authority is found by search, not followed by hash.** ATTESTATION's default parent lookup returns
   every statement whose `attested` names a key, of any kind. So the path from a statement to its root is not unique.
   The verdict can depend on which candidate is tried first, the walk can loop or grow exponentially, and any
   statement shaped like a grant can serve as one. A retirement is shaped like a controller grant, so it can serve as
   a chain root.
2. **There is no single function for "who holds authority now".** Each consumer re-derives it, and the derivations
   disagree. IDENTITY copies that authority into core capabilities by side effect, so every way authority can end
   needs its own propagation rule. Only some of them have one.
3. **Removal is a separate record that each reader must find.** That covers revocation, retirement, recovery,
   supersession, revival, and in two places unbinding a path or deleting an entry. A removal a reader does not look
   for is a removal that did not happen.
4. **How a root's own statements, and their signatures, reach a reader is not specified**, including the order a
   merge binds them in.

**The core protocol is not affected.** A capability verdict is a function of the chain and its Layer 1 inputs only
(`ENTITY-CORE-PROTOCOL` §5.10), and no extension may change it. An implementation of the core protocol alone, or of
any extension outside the cluster, is unaffected. A peer without the cluster can grant to a key and interoperate with
a peer that has it; such a grant ends when its key does.

## 2. What changes

### 2.1 Status

`EXTENSION-IDENTITY`, `EXTENSION-QUORUM`, `EXTENSION-ATTESTATION`, `EXTENSION-GROUP`, `SYSTEM-IDENTITY-COMPOSITION`,
`ARCHITECTURE-IDENTITY-INFRASTRUCTURE`, `SDK-IDENTITY-INFRASTRUCTURE` and the six guides go to **`Status: Draft`**.
`EXTENSION-ROLE` is already Draft.

### 2.2 A known-defects notice

Each document gets a notice directly under its header, before its first section, so no section is renumbered. It
says the document is under redesign, that it must not be relied on for authority decisions, which defects are known
in that document, and that the core protocol is unaffected. ROLE's notice covers the paths that consume IDENTITY and
ROLE's own delegation defect. The guides point to the specification notices.

The defects named in the notices:

| document | defect |
|---|---|
| IDENTITY | a retirement serves as a chain root (§3.6) |
| IDENTITY | the single-signature arm of `identity_check_signature` compares `att.attesting` with a value derived from itself, so any key that holds a cert can issue certs that verify; §4.1's issuer column is enforced nowhere |
| IDENTITY | a handoff is signed only by the old and new keys, so a holder of a stolen key can move its function to a key they control (§4.3) |
| IDENTITY | recovery, a revocation that arrives by sync, cert expiry and a handoff each leave the local controller capability presentable (§6.0a, §6.3, §6.4) |
| IDENTITY | a contact cannot seed the anchor that §9.4 recovery needs, because §3.6 rejects `quorum-publish` at phase 1 |
| QUORUM | the entity bound at `system/quorum/{hex(q)}` is never compared with `q` (§4.2, §4.3) |
| QUORUM | the threshold range is checked only by `:update`; `verify_k_of_n_signatures` accepts `threshold: 0` (§4.1) |
| QUORUM | under `identity-resolved`, a member's key rotation changes the set that judged an earlier update (§4.2) |
| ATTESTATION | `default_find_authorizing` is kind-agnostic, so any statement attested to a key is a candidate grant (§5.1) |
| ATTESTATION | liveness depends on which edges a reader holds, with no propagation bound (§4.3, §5) |
| GROUP | `remove_member` deletes role assignments rather than calling `system/role:unassign`, so the removed member's role capabilities stay valid (§6.3) |
| GROUP | the text is written against an earlier IDENTITY revision: it uses retired types and section numbers that now name other subjects |
| GROUP | its statements are verifiable only by a reader that has installed GROUP, IDENTITY and QUORUM |
| ROLE | a capability assigned to an IDENTITY handle cannot be exercised by that identity's agents, because the core requires the grantee to be the author (§1.5 RI2) |
| ROLE | revoking an IDENTITY controller does not reach role-derived capabilities (§5.1) |
| ROLE | excluding a delegate does not revoke a delegation stored at the delegate's peer (§5.6, §6.5) |

### 2.3 False statements about the core protocol, removed

Several sentences say that retiring or revoking an agent, or dissolving a group, makes **another peer's** capability
chain fail. Under `ENTITY-CORE-PROTOCOL` §5.10 that cannot happen. A capability chain verifies on the chain and its
markers alone, and nothing in the cluster writes a marker at the peers that hold those chains. An implementer who
believed these sentences would rely on a revocation that never occurs. They are replaced with what does happen. The
issuing peer ends its capabilities by revocation marker, by expiry, or by no longer being the key they are rooted at.

| document | where |
|---|---|
| `EXTENSION-IDENTITY` | §9.5 opening and first two bullets · §13.4 step 5 |
| `EXTENSION-GROUP` | §6.5 *Dissolve* step 2 and *Sync-latency-bounded propagation* · §7.5 *Compromise scenario* · §12.5 |
| `EXTENSION-ATTESTATION` | the header's description of the binding hook, which places it *during* capability-chain verification (it is a Layer 2 post-gate, `ENTITY-CORE-PROTOCOL` §5.10) · §9.1's `as_of` rationale |
| `GUIDE-IDENTITY` | §14.3, the agent-retirement walkthrough · §14.5, the dissolve walkthrough |

### 2.4 What does not change

- No algorithm, type, path, operation or error code.
- No defect is corrected in place. Each is held for the redesign, which has to answer all of them.

## 3. Why not correct the defects

Each defect has a local correction. An earlier sequence of revisions applied such corrections, and each review found
more of the same classes. The classes come from §1's causes, and a correction to one instance leaves the cause in
place. The direction the redesign takes is in §4. Until it lands, the honest state is that the cluster is a draft with
known defects.

## 4. The redesign, in one paragraph (informative)

A principal (an identity, a quorum, a group) becomes a hash-chained log of events. Its key state is computed by one
function that folds the log. Establishment events (rotation, recovery, retirement, membership change) are signed by
keys committed to in the previous event. Agents and anchored statements are entries in the log, so a removal is a
change of state, not a record to be found. A statement names the event whose key state signed it. A peer that grants
to a principal mints ordinary local capabilities to the principal's current keys, and revokes by marker what leaves
the fold. This follows the key event logs of systems that already rotate and recover keys without a central server.
It is a hypothesis under review, not a decision.

## Amendment log

- **At the fold:** status, notices and the corrections of §2.3 applied as written. Version numbers as in the header.
