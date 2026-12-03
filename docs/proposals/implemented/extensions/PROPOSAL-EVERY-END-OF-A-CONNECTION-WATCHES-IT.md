# PROPOSAL — every end of a connection watches it

**Proposes:** `EXTENSION-NETWORK` §5's keepalive loop runs on **every pooled connection, at both
ends, whichever side dialed** — started when the connection is established, not when `maintain-peer`
runs. An answered inbound ping is activity under §5.4's adaptive suppression, so the end that did not
dial sends nothing while the other end is alive.

**Status:** **FOLDED 2026-09-30 as `EXTENSION-NETWORK` 1.11** · revision 1.
**Depends:** `EXTENSION-NETWORK.md` §4.1, §5, §5.4, §5.4a, §7.4, §10.3, §12.1, §12.1.1.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: every seat that implements `EXTENSION-NETWORK`.

**Answers:** arch board `N-2` — *one side of every WebRTC link runs no §5 keepalive, and which side
flips run to run*, filed with the question *which reading do we intend* rather than as a violation.

---

## §1 The gap

`EXTENSION-NETWORK` starts the keepalive in exactly one place: `maintain-peer` step 5 (§4.1). That is
the side that **dialed**. Nothing starts it on the side that **accepted**. Yet §7.4 says *"The responder
detects connection loss via keepalive failure (§5)"* — the specification assumes both ends watch and
requires it of one.

On a WebRTC link the dialer is whichever side took the signaling initiator role, with fresh session
identities per link, so **which end is blind is a coin flip per connection**, not a property of a
device. Measured at four successive tips of the implementation that filed it, unchanged across 18+
commits: the accept path returns into its serving loop above the only keepalive spawn it has.

## §2 First principles

1. **`system/peer/status/{peer}` is each peer's own view** (local-view authority). A peer's view of a
   connection is maintained by that peer or by no one. The other end's keepalive tells the other end;
   it writes nothing here.
2. **The two failure signals are not interchangeable.** A transport error reaches a peer when the
   substrate notices a dead path (Amendment 12 §A1). An application keepalive notices what the substrate
   cannot — a peer that is transport-alive and protocol-unresponsive (§5.1: *"handler deadlock, event loop
   stall"*), and a silently dead path at idle. A peer running no loop has the first signal only.
3. **So an end with no loop cannot satisfy §5.4a or §12.1.1 at idle.** Its view stays `connected` for a
   peer that has stopped answering, the `suspect → disconnected` escalation is never opened, and the §4.1
   reconnect and the §A3 consumer latency contract never fire — for half the links, chosen at random.
4. **The cost is nil while the link is healthy.** §5.4 suppresses the ping whenever the connection
   exchanged messages within the interval, and resets the missed count. An inbound ping answered is such
   an exchange. While the dialer pings every 30 s, the other end's loop observes activity and sends
   nothing; it pings only once the other end falls silent — exactly the case it exists for.

**Why not *dialer-only*, written down.** It would make §7.4's sentence false and leave the accepting end
dependent on the transport noticing every failure, which §5.1 already rules out (*"Implementations MUST
NOT disable application-level keepalive because WebSocket transport pings are active"*). It would also
make the liveness slice (§12.1.1) conditional on a role the peer does not choose.

**Not the §10.3 obligation 2 question.** §10.3 asks whether a punched **mapping** stays open, and a
substrate that refreshes it (WebRTC consent freshness) discharges that. This is the **liveness view**, a
different property; no substrate writes `system/peer/status`.

## §3 Searched before ruling

The extension specifications and guides, the proposal corpus (active and implemented), the research
explorations and the design register, and the pre-split design archive full-text. None rules on which
end keeps a connection alive; the nearest is the substrate-discharge ruling, a different question, and
the archive lists protocol-level ping/pong keepalive as *"considering"*. The paper corpus was not
searched.

## §4 The deltas (`EXTENSION-NETWORK`)

| # | site | change |
|---|---|---|
| **D1** | §5, new §5.0 | *Both ends run the loop `[MUST]`* — every pooled connection, from establishment, whichever side dialed; an answered inbound ping is activity |
| **D2** | §5.4 *Adaptive pinging* | an inbound keepalive answered counts as a successful exchange |
| **D3** | §4.1 step 5 | *"Starts keepalive (§5)"* → ensures the §5.0 loop is running (it already is, if the connection is pooled) |
| **D4** | §12.1 | the keepalive bullet names both ends |

## §5 Conformance — what a check must discriminate

1. **Accepting end detects silence** — the peer under test **accepts** a connection; the counterpart
   stops answering application messages while keeping the transport open; within the keepalive envelope
   (`interval_ms × max_missed + timeout_ms`) the peer under test writes `suspect` with `reason:
   keepalive-miss`, then `disconnected`.
2. **Dialing end, same check** — the control: the same peer as dialer passes it today.
3. **No idle chatter from the accepting end** — while the counterpart pings at its interval, the peer
   under test sends no ping (the suppression arm). Without this, a peer that pings at both ends on a
   healthy link passes case 1 and doubles idle traffic.

## §6 Impact

- **Wire:** none new. The accepting end may now send a ping it did not before, only when the other end
  has gone quiet.
- **Implementations:** any seat that starts the loop only from `maintain-peer` starts it from
  connection establishment instead. The filing seat's accept path is the known instance.
- **Breaking:** no; a peer conformant before is conformant after on every healthy link.
