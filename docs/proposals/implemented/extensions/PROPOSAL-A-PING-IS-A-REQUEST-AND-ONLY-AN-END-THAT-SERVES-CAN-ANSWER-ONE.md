# PROPOSAL — a ping is a request, and only an end that serves can answer one

**Proposes:** three corrections to `EXTENSION-NETWORK` §5, each closing a case the keepalive design did
not reach. ① **The accepting end does not ping a client-style initiator** — core already forbids an
unsolicited request to one — and starts its loop toward the initiator once the initiator has shown it
serves inbound requests. ② **Pings are bounded**: legal only on an established connection, at most one
outstanding per loop, every ping answered by a pong or a coded refusal, and an end MAY refuse excess
pings `429 rate_limited`. ③ **The detection bound is restated correctly**: it was understated by half.

**Status:** **FOLDED 2026-10-02 as `EXTENSION-NETWORK` 1.15** · revision 1.
**Depends:** `EXTENSION-NETWORK.md` §5.0, §5.4, §5.4.1, §12.1, §12.1.1 · `ENTITY-CORE-PROTOCOL.md` §4.1,
§4.2, §4.7, §4.9.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: every seat that implements `EXTENSION-NETWORK`.

**Answers:** an audit of the keepalive surface requested after four revisions of
`PROPOSAL-EVERY-END-OF-A-CONNECTION-WATCHES-IT` in two days — *is ping in the right layer, is the design
coherent end to end, and are the edge cases (ping storms, clients, half-open connections) covered.*
That proposal's revisions stand; this one does not reopen them.

---

## §0 Summary

The layering is right: `ping` is this extension's operation, and core names it only as an example of
a connect operation a core-only peer answers `501`. The loop, the miss criterion (any correlated
response is an answer) and the escalation hold together. Three things did not:

| # | Defect | Effect |
|---|---|---|
| 1 | §5.0 obliges a peer to run the loop on every connection it holds, **including toward an initiator that does not read inbound requests** | Core §4.1 says such a client is a fully conformant participant, and that an unsolicited inbound request *"corrupts a client-style initiator's next read"*. The accepting end's first ping does exactly that; the client never answers; it is demoted and the connection closed after the detection bound |
| 2 | Nothing bounds inbound pings | §5.0's *"MUST serve each"* reads as forbidding the load-shedding core §4.9 permits, and no rule limits how many pings a loop has in flight |
| 3 | The detection bound is stated as `interval_ms × max_missed + timeout_ms` (≈ 100 s) | §5.4's pseudocode takes up to `(max_missed + 1) × interval_ms + max_missed × timeout_ms` to reach `suspect` (150 s at defaults), and the grace period follows. A consumer relying on the stated envelope (§12.1.1) waits half again as long as it was told |

## §1 First principles

**A ping is an `EXECUTE`.** Answering one requires an end that reads inbound requests on the
connection. Core already distinguishes the end that does not: the **client-style initiator** —
browser, CLI, conformance harness — which issues requests and reads only their responses
(`ENTITY-CORE-PROTOCOL.md` §4.1). Core protects it by rule: a responder MUST NOT send it a leg-3
`authenticate` until it has indicated it accepts inbound dispatch. A ping is the same act with a
different operation name. An extension cannot oblige an end it does not bind, and a core-only client
is not bound by this extension. Revision 4 of the earlier proposal handled the end that reads and
answers `501`; it did not handle the end that does not read at all.

**How the accepting end learns the initiator serves.** Every end that implements this extension
serves pings (§5.0). So an initiator that sends a `connect:ping` of its own has shown it reads inbound
requests on that connection. That evidence costs nothing, arrives within one idle interval on any
connection between two NETWORK peers (the dialer's loop runs from establishment), and needs no new
field. Core's own signal for inbound dispatch, deferred at §4.1, is the other route once it is pinned.

**What is given up.** A core-only client that never pings is never probed, so a silent one is
detected by its accepting end only when the transport fails. That is the client's cost — it serves
nothing and so cannot be asked anything — and it is the same loss revision 4 assigned to a core-only
end on its own side.

**Bounds.** A ping is cheap to answer, but "answer each" without a refusal arm makes an end's own
load-shedding non-conformant. Because 1.14 counts any correlated response as an answer, a coded
refusal costs the counterpart nothing: rate-limiting cannot demote a live peer. What must not happen
is a silent drop, which is indistinguishable from death. A loop with more than one ping in flight
gains nothing and doubles the load, so one is the bound.

**The bound arithmetic.** Let the last answered exchange be at `t₀`. Suppression skips any tick within
`interval_ms` of activity, and a tick sleeps at most `interval_ms`, so the first ping is sent no later
than `t₀ + 2 × interval_ms`. Each miss then costs at most `timeout_ms` of waiting plus `interval_ms` of
sleep before the next ping. The `max_missed`-th miss is therefore recorded by
`t₀ + (max_missed + 1) × interval_ms + max_missed × timeout_ms`, and `disconnected` follows one
`timeout_ms` grace later.

## §2 Searched before ruling

`EXTENSION-NETWORK` in full; `ENTITY-CORE-PROTOCOL` §4.1–§4.11 and §9; `specs/` and `guides/` of both
corpora for *ping flood*, *storm*, *inbound ping*, *rate*, *outstanding*, *429*. The only rate limits in
`EXTENSION-NETWORK` are §6.7.4's; core §4.10(c) puts per-source rate limiting out of scope. `429
rate_limited` exists in core §3.3 and in `EXTENSION-RELAY` and `EXTENSION-SIGNALING`.

## §3 The deltas (`EXTENSION-NETWORK`)

1. §5.0 — the loop obligation is subject to a new paragraph, **"The accepting end does not ping a
   client-style initiator `[MUST]`"**: the accepting end runs its loop toward the initiator only once the
   initiator has shown it serves inbound requests on the connection — core's inbound-dispatch signal,
   or a `connect:ping` received from it.
2. §5.0 — new paragraph **"Pings are bounded `[MUST]`"**: legal only on an established connection; at
   most one outstanding per loop; every ping answered with a pong or a coded refusal, never dropped; an
   end MAY bound pings served per connection and refuse the excess `429 rate_limited`, which is an
   answer.
3. §5.0, §5.4.1, §12.1.1 — the detection bound restated as `(max_missed + 1) × interval_ms +
   max_missed × timeout_ms` to `suspect` (150 s at defaults), `disconnected` one `timeout_ms` later.
4. §12.1 — the keepalive row gains both rules.

## §4 Conformance — what a check must discriminate

1. **A client that reads nothing is not probed.** A client-style initiator that completes legs 1–2 and
   then neither reads nor sends for longer than the detection bound → the accepting end does **not**
   close the connection and does **not** write `suspect`. Fails on an implementation that pings every
   accepted connection.
2. **An initiator that pings is probed.** The initiator sends one ping, then freezes (stops reading,
   holds the transport open) → the accepting end writes `suspect` within the bound. Fails on an
   implementation that never probes accepted connections — the 1.11 defect — so 1 and 2 together are
   required.
3. **A refusal is an answer.** A counterpart answers every ping `429 rate_limited` → never demoted.
4. **Before establishment.** A `ping` on a half-open connection → `409 connection_sequence_error` from
   an end implementing this extension; `501 unsupported_operation` from a core-only end.
5. **One in flight.** A counterpart that never answers observes at most one outstanding ping per
   connection from the probing end.

These are requirements on the check set, created by this fold. None has a vector.

## §5 Impact

- **Every seat with an accepting-side loop** (all three core seats ran one from 1.12) gates it on the
  initiator having pinged. **A seat that already counts any correlated response as an answer** needs
  no change for ③ beyond its documented bound.
- **Seats with no inbound limit** remain conformant: the bound is a MAY. A seat that drops excess pings
  silently is not.
- **Consumers** that sized a timeout from the old envelope are told the true one.
