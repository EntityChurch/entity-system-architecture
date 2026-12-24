# PROPOSAL — a relayed request is delivered to an inbox, and admitted once

**Proposes:** the `EXTENSION-RELAY` and `EXTENSION-INBOX` changes the core session requires, and nothing else.
**Status:** **FOLDED 2026-10-13 as `EXTENSION-RELAY` 1.6 and `EXTENSION-INBOX` 5.10**, with the core session fold (`ENTITY-CORE-PROTOCOL` 0.8.3.26).
**Supersedes:** `PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED` (its C-1, C-8 and G-4/G-5,
rebased; the rest is not needed for the fold and is not carried forward).
**Target:** `EXTENSION-RELAY` §3.1, §3.1.1, §3.2, §3.5, §4.2, §9, §10 · `EXTENSION-INBOX` §2, §3.1, §3.2, §6.2, §7.1, §9.
**Depends:** core `PROPOSAL-POST-0.8.3.25-A-CONNECTION-IS-ONE-MUTUALLY-AUTHENTICATED-ENCRYPTED-SESSION-AND-EVERY-STATUS-IS-DECLARED`
revision 15 — S-5 (`audience`), S-8 (the validity predicate and `S`), S-12 (a session carries only frames its peer
authored). **Folds with it:** without this, S-12 refuses every Mode F delivery.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of `EXTENSION-RELAY` and `EXTENSION-INBOX`; the core tier, which folds with it.
**Term:** carried request — a signed request delivered as content by a party other than its author
**Term:** carried admission — `EXTENSION-INBOX`'s procedure for executing a carried request (R-2)

---

## §0 What breaks, and the test

**What breaks.** Landed `EXTENSION-RELAY` §3.1.1, terminal hop: *"The relay writes the inner envelope's raw bytes
verbatim into the destination's inbound frame"*, so the destination verifies it *"exactly as on a direct connection"*.
Under core S-12 that EXECUTE carries a third party's `author` on the relay's session and is **401
`not_session_author`**. The core no longer records requests, because a direct request arrives only on its author's
session and cannot be replayed; a relayed one does not, so whatever executes it must admit it once. **Nothing does
today:** `EXTENSION-INBOX` stores what it receives and never executes it (§3.2), and the deadline `EXTENSION-RELAY`
§3.1 cites, *"`bounds.ttl_absolute`, which travels inside the inner envelope"*, is not a field: core `system/bounds`
has `ttl`, `budget`, `chain_id`, `parent_chain_id` and `cascade_depth`, and no deadline.

**The test** is the core's §0.2: every rule names its threat, the token or key that authorizes each write it causes,
what breaks without it, and its precedent.

| id | change |
|---|---|
| **R-1** | The terminal hop is a `system/inbox:receive` the relay authors, under a capability the destination granted it |
| **R-2** | `EXTENSION-INBOX` executes a carried request only by carried admission: signed deadline, its audience, once |
| **R-3** | A Mode S entry is executed only by carried admission |

**Not in this proposal:** confidentiality of a relayed request (it is signed, not sealed, unless
`EXTENSION-ENCRYPTION` seals it — the core says so where it states P-2); Mode C, the circuit, which stays deferred to
`PROPOSAL-RELAY-COMPLETE-THE-MODE-SET`; every other item of the superseded proposal.

## §1 R-1 — the terminal hop is an inbox delivery the relay authors `[MUST]`

**Threat** core A4: a relay writing a third party's bytes into its own session makes the session vouch for them ·
**Authority** the delivery is authorized by `system/inbox:receive` on the destination's declared inbox path, granted
to the relay by the destination · **Without it** S-12 refuses every Mode F delivery · **Precedent** SMTP: the last MTA
hands the message to the recipient's mailbox and is not its author; libp2p relayed streams.

**Edit, §3.1.1 *Terminal hop*:** *"The terminal relay delivers the inner envelope as the content of a
`system/inbox:receive` request it authors, to the inbox path in the destination's inbox-relay declaration (§3.5),
under the capability the destination granted it. The inner envelope's bytes travel unaltered in that request's
`included` map, keyed by `envelope_inner`; the relay never decodes them. The destination verifies the inner on its own
signature (core §5.2) by carried admission (`EXTENSION-INBOX` §3.2a), never on the relay's session."* The paragraph
requiring that a destination *"MUST NOT need the RELAY extension installed merely to receive"* becomes: *"A destination
that accepts relayed requests implements `EXTENSION-INBOX`'s carried admission. One that implements none receives no
relayed requests and is reachable directly."* Byte-identity of the inner envelope is unchanged: it is a property of
the inner bytes, which travel unopened.

**Edit, §3.5 — who grants the relay.** A peer that lists a relay in its inbox-relay declaration grants that relay, by
its own policy entry, `system/inbox:receive` on exactly the declared inbox path; the relay holds it in its session's
grant (core S-4). There is no open default.

**Edit, §9 and §10:** the terminal-hop raw-frame rows are replaced by R-1's.

## §2 R-2 — carried admission: a signed deadline, its audience, once `[MUST]`

**Threat** core A4: a holder or relay that presents one signed request twice, or after its author stopped wanting it
· **Authority** the deposit, and the admission record it causes, are authorized by the depositor's `receive`
capability; the carried request's execution by its own capability, verified as on a direct request · **Without it** a
relayed request replays for as long as its capability is valid · **Precedent** the Kerberos replay cache — a record per
authenticator, kept for the window the authenticator is valid in.

**New type, `EXTENSION-INBOX` §2:**

```
system/inbox/carried := {
  fields: {
    audience:   {type_ref: "system/peer-id"}       ; the peer the request is for (core S-5)
    expires_at: {type_ref: "primitive/uint"}       ; ms since epoch; required
    request:    {type_ref: "system/hash"}          ; the carried EXECUTE, in `included`
  }
}
; SIGNED by the carried EXECUTE's `author` (core §5.2). The author decides how long a
; relayed request may be executed; no carrier sets or extends it.
```

**New §3.2a, carried admission.** `receive` given a `system/inbox/carried` entity:

1. Verify its signature by the carried EXECUTE's `author`, and the EXECUTE's own signature. A carried EXECUTE with
   no `deliver_to` → **400 `invalid_request`**: its result has nowhere to go. Either `audience` or the
   EXECUTE's `audience` ≠ `local_peer_id` → **400 `invalid_request`**.
2. `now ≥ expires_at + S` (core S-8's `now` and `S`) → **403 `capability_expired`**.
   `expires_at` later than now plus the inbox's declared `carried_horizon_ms` → **400 `invalid_request`**.
3. The carried entity's content hash already in the admission record → **409 `duplicate_request_id`**.
4. Write the record, `system/inbox/admitted/{hex(hash)}`, kept until `expires_at + S`. The inbox handler's
   manifest declares `put` on `system/inbox/admitted/*`.
5. Dispatch the EXECUTE as its author's: core §5.2 `verify_request` from the address gate on, skipping only the
   session-authorship step (it does not apply — this is the admission that replaces it). Its result is delivered by the EXECUTE's
   `deliver_to`, never on the depositor's session.

**`carried_horizon_ms`** is declared in the inbox-relay declaration (`EXTENSION-RELAY` §3.5). It bounds how long a
record is kept, and with the depositor's grant, how many exist.

**A clock set back** past a discarded record's `expires_at + S` re-opens that request's window, as it does for every
deadline-bounded replay record; a receiver that cannot rule it out keeps records longer.

**Edit, `EXTENSION-RELAY` §3.1** — the `expires_at` paragraph's *"`bounds.ttl_absolute`"* becomes the carried
entity's `expires_at`: the outer `forward-request.expires_at` is the author's value copied where a relay may read it,
a storage hint with no authority. **Edit, `EXTENSION-INBOX` §6.2:** *"TTL bounds the replay window"* cites §3.2a.

## §3 R-3 — a Mode S entry is executed only by carried admission `[MUST]`

**Threat** core A4, through a store instead of a forward · **Authority** the poller's own `receive` on its local
inbox · **Without it** a store hands back one entry to any number of polls, and each executes · **Precedent** R-2's.

**Edit, `EXTENSION-RELAY` §3.2 and §4.2:** *"A receiver that executes a polled entry passes its inner envelope to its
own inbox's carried admission (`EXTENSION-INBOX` §3.2a). An entry is otherwise content."*

## §4 What the check set must drive

| id | requirement | item |
|---|---|---|
| RI-1 | A Mode F forward with a valid `system/inbox/carried` inner → executed once at the destination; the relay's session carries no third-party `author` | R-1 |
| RI-2 | A relay with no `receive` grant from the destination → `403 capability_denied` | R-1 |
| RI-3 | The same carried entity delivered twice, by one relay or two → the second `409 duplicate_request_id` | R-2 |
| RI-4 | `audience` another peer → `400 invalid_request`; past `expires_at` → `403 capability_expired`; beyond the horizon → `400 invalid_request`; a carried entity signed by anyone but the author → refused | R-2 |
| RI-5 | One Mode S entry polled twice and passed to admission twice → executed once | R-3 |

## Cell disclosure

**Read from:** the conformance anchor's scope-cell table at (2026-10-12) `2026-10-12`.

**No cell:** R-1 changes RELAY's terminal hop, R-2 adds INBOX's carried admission, and R-3 the stored-message path.
None is scope evaluation: no dimension's matching changes, and the admission record is written under the inbox
handler's declared grant.
