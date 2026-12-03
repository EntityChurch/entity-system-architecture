# PROPOSAL — every end of a connection watches it

**Proposes:** `EXTENSION-NETWORK` §5's keepalive loop runs on **every pooled connection, at both
ends, whichever side dialed** — started when the connection is established, not when `maintain-peer`
runs. An answered inbound ping is activity under §5.4's adaptive suppression, so the end that did not
dial sends nothing while the other end is alive.

**Status:** **FOLDED 2026-09-30 as `EXTENSION-NETWORK` 1.11; revision 2 FOLDED 2026-10-01 as 1.12; revision 3 FOLDED 2026-10-01 as 1.13; revision 4 FOLDED 2026-10-01 as 1.14** · revision 4 (§9).
**Depends:** `EXTENSION-NETWORK.md` §4.1, §5, §5.4, §5.4a, §6.5.1b, §6.5.2c, §6.5.3, §9.2, §10.3, §12.1, §12.1.1, §14.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: every seat that implements `EXTENSION-NETWORK`.

**Answers:** arch board `N-2` — *one side of every WebRTC link runs no §5 keepalive, and which side
flips run to run*, filed with the question *which reading do we intend* rather than as a violation.

---

## §1 The gap

`EXTENSION-NETWORK` starts the keepalive in exactly one place: `maintain-peer` step 5 (§4.1). That is
the side that **dialed**. Nothing starts it on the side that **accepted**. Yet §9.2 says *"The responder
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
3. ~~**No idle chatter from the accepting end**~~ — **withdrawn in revision 2 (§7, defect C)**: under
   §5.4's pseudocode both loops start together, so this case asserted a behavior the specification did
   not produce. Replaced by cases 3–5 of §7.4.

## §6 Impact

- **Wire:** none new. The accepting end may now send a ping it did not before, only when the other end
  has gone quiet.
- **Implementations:** any seat that starts the loop only from `maintain-peer` starts it from
  connection establishment instead. The filing seat's accept path is the known instance.
- **Breaking:** ~~no~~ **yes — corrected in revision 2 (§7, defect G).** The implementations change: all three
  ground-up reference implementations run the loop only on connections they dialed.

---

## §7 Revision 2 — the review of the 1.11 fold

A review of the 1.11 fold found seven defects. Each is stated, then what changed. Folded as
`EXTENSION-NETWORK` 1.12; `SDK-EXTENSION-OPERATIONS` 0.10 and `GUIDE-OPERATIONAL-STATE` follow.

### §7.1 The defects

| | defect | change |
|---|---|---|
| **A** | §5.0, the 1.11 history entry, §1 and the Depends line cited *"§7.4 (the responder detects connection loss via keepalive failure)"*. `EXTENSION-NETWORK` has no §7.4; the sentence is in §9.2 (Close Flow) | every occurrence now cites §9.2 |
| **B** | §5.0 scoped the MUST to connections *"in its pool"*, but §6.5.1b makes reusing an accepted inbound connection an implementation-detail MAY, so an implementation that does not pool accepted connections defined itself out of the rule. The common rationale for dialer-only — *the remote's keepalive owns the inbound socket, and our serving loop sees its death as a read error* — is false for exactly the case this proposal answers: a counterpart that dies silently produces no read error on an idle connection | the obligation is on every **established** connection held open on a **full-duplex** transport, inbound or outbound, for as long as it is held; reuse is stated to be irrelevant |
| **C** | *"This costs nothing on a healthy link"* was false under §5.4's pseudocode: both loops start at establishment with the same `interval_ms` and ping in lockstep. No jitter was specified, and whether a peer's own successful ping counts as activity was unstated | duplicate pings are conformant; each sleep SHOULD be jittered; activity is defined; the cost is stated as a bound |
| **D** | `http` is half-duplex (§6.5.1b, §6.5.2c): the accepting end cannot originate a ping on the accepted connection. `http-poll` has no session. The MUST could not hold on every transport | the half-duplex rule below |
| **E** | §14 still described native peers only as tolerating delayed pongs from browser initiators; under 1.11 a native acceptor pings a throttled browser tab | one sentence: the native acceptor runs the loop, and the delayed-pong tolerance applies to it |
| **F** | `SDK-EXTENSION-OPERATIONS` §9 listed keepalive as a step of `maintain-peer`'s continuation graph — the dialer-only model | the loop is described as per established connection; `maintain_peer` only ensures it runs |
| **G** | §6 said *Breaking: no*. All three ground-up implementations change. §3 recorded that the paper corpus was not searched | §6 corrected; the search is completed in §7.3 |

A second, smaller wording defect was found in the same sweep: `GUIDE-OPERATIONAL-STATE` said
`system/peer/status.last_seen` *"is updated as activity arrives"*, which contradicts §5.4.1
(transition-written only). It now says what §5.4.1 says.

### §7.2 The decisions, and why

1. **Scope — every established full-duplex connection, whichever side dialed, for as long as it is held.**
   Pool membership is an implementation choice (§6.5.1b) and cannot carry a MUST. **An end that relies on
   transport errors cannot see a silent counterpart** — a dropped NAT mapping, a frozen host or a stalled
   event loop produces no read error on an idle connection — so the obligation attaches to holding the
   connection, not to using it. Full-duplex is §6.5.1b's own classification (`tcp`, `websocket`,
   `webrtc`), plus `quic`, whose profile declares itself full duplex (§6.5.2).
2. **Half-duplex — the end that can originate runs the loop.** On `http` the accepting end cannot send a
   request on the connection it accepted (§6.5.1b, §6.5.2c), so it runs no loop on it; the end that
   POSTs does. Two peers each running a listener hold two connections and each watches the one it
   originates. `http-poll` carries no EXECUTE and has no session (§6.5.1b, §6.5.3), so there is nothing
   for either end to ping — neither runs the loop. *(The decision as given said the originating end runs
   the loop on `http-poll` too; the profile's `supported_ops` admits no EXECUTE, so the text says neither
   end does, which is the same answer for the accepting end.)*
3. **Duplicates are conformant; jitter is a SHOULD; activity is defined.** Neither end treats a ping
   from the other as an error and both answer. Each sleep SHOULD be drawn uniformly from
   `[0.75 × interval_ms, interval_ms]` so the loops desynchronize. `recent_activity` counts any
   successful exchange in the last `interval_ms`, **including an inbound ping it answered — but not
   the loop's own pings.** A ping proves liveness only at the instant it is answered; counting it would
   let the pinging end skip every other tick and stretch the detection bound by up to an interval. So
   the end that pings keeps its cadence, and the other end, observing those pings, stays silent. Idle cost: at most about one ping per interval per direction, typically
   one once desynchronized. Jitter only shortens a sleep, so the detection bound
   (`interval_ms × max_missed + timeout_ms`) is unchanged. *Why not "the accepting end stays silent"*:
   nothing in §5.4 produced it, and a rule that needs the two ends to coordinate who pings is a
   coordination protocol this extension does not have; tolerating the duplicate is cheaper than
   preventing it.
4. **§14** — one sentence; the existing tolerance is the right mechanism, applied to the new loop.
5. **`SDK-EXTENSION-OPERATIONS` §9** — the SDK surface must not restate the model this proposal retired.

### §7.3 Searched before ruling — completed

**Regions searched:** this corpus (`specs/`, `guides/`, `docs/proposals/`, `docs/research/`, the design
register), the core specification's corpus, the pre-split design archive (full text), and the paper
corpus (every paper and its notes). Terms: keepalive, keep-alive, heartbeat, liveness, ping, pong,
`last_seen`, dead peer, connection loss, idle.

- **Paper corpus — silent.** Only heartbeat/liveness/idle match, and each in another sense (consensus,
  attestation validity windows, a component stalling a peer). Nothing on connection keepalive or which
  end runs it.
- **Pre-split archive — two signals that disagree, and nothing that rules.** Its network extension
  starts keepalive in `maintain-peer` (step 5, `start_keepalive`) — the dialer — and never in an accept
  path; its close section nonetheless says *"The responder detects connection loss via keepalive
  failure"*, the same sentence §9.2 carries today. **The contradiction this proposal resolves is
  inherited from the archive, not introduced after it.** Its network exploration puts ping duty on the
  subscriber (*"If the subscriber pings the server and gets no response, the connection is dead"*) and
  separately considers a server→client heartbeat, choosing neither as a rule. Its NAT-traversal proposal
  requires keepalive on a punched connection (*"a punched connection that goes idle without keepalive
  silently dies"*) without saying which end. Its transport-family material calls `http` connector-driven
  (*"Connector always initiates; server is a passive listener"*) but says nothing about liveness over
  it. **Nothing in the archive addresses duplicate pings, jitter or desynchronization.**
- **Core specification** — `ping` on the connect path is pre-authorized and *"a responder MUST NOT
  refuse it"*; nothing assigns the loop to an end.

### §7.4 Conformance — what a check must discriminate (replaces §5 case 3)

1. **Both ends detect a silent counterpart** within the detection bound — the peer under test as
   acceptor and as dialer; the counterpart keeps the transport open and stops answering.
2. **An inbound ping is answered and counts as activity** — while the counterpart pings at its interval,
   the peer under test does not demote it.
3. **Duplicate pings are not errors** — both ends pinging in the same interval produces two answered
   pings and no error, demotion or close.
4. **On `http` the accepting end sends nothing** on the accepted connection.

### §7.5 Impact (supersedes §6)

- **Wire:** none new. Idle traffic rises from one ping per interval to at most one per direction.
- **Implementations:** **breaking.** All three ground-up reference implementations run the loop only on
  connections they dialed, and each now runs it on accepted full-duplex connections too.

---

## §8 Revision 3 — the answer is owed by every end, not by a peer

Folded as `EXTENSION-NETWORK` 1.13. Filed by one reference implementation while building 1.12; the
other two concurred, each having met the same gap.

### §8.1 The defect

Revision 2 made both ends of every full-duplex connection run the loop, and stated the obligation on *a
peer*. One implementation's SDK client — every connection not owned by a peer — logged and dropped
inbound EXECUTEs, so it answered no ping. Under 1.11 that was invisible: only the dialer probed, and the client was the
dialer. Under 1.12 the accepting peer probes too, so a conformant peer demotes the client to `suspect`
and closes a connection that was never broken. The client sees an unexplained disconnect after
`interval_ms × max_missed` with a clean socket. **1.12 added an obligation to a role the document does
not name**, and its failure produces no error on either side.

### §8.2 The decision

**The answer is owed by the end, whatever it is.** Reasoned from the loop's side: a ping that goes
unanswered is evidence of silence and nothing else. The prober cannot ask the counterpart what kind of
end it is, so any end it may probe must answer, or the detection signal is wrong. Running the loop stays
a peer's obligation. No case has been filed for obliging a client to probe, and nothing here
depends on it.

**Nothing else is needed.** `connect` is pre-authorized in every connection state (`ENTITY-CORE-PROTOCOL`
§4.2, as of `0.8.2.6` and `0.8.3.14`), so a client answers without a capability, a handler stack or the
§6.5 (b) reciprocal grant.

| # | site | change |
|---|---|---|
| **N1** | §5.0, new paragraph | every end of an established full-duplex connection answers each `connect:ping` `[MUST]`, including one that serves no handlers and runs no loop |
| **N2** | §12.1, keepalive row | names the answer obligation for every end |

### §8.3 Conformance — added to §7.4

5. **A dialing end that serves nothing answers.** A conformance client that dials the peer under test
   and serves no handlers answers each ping the peer sends, and the peer does not demote it. The
   converse is the check with teeth: a client that answers nothing is demoted after the detection
   bound. That is the peer's behaviour being measured, not a defect in it.

### §8.4 Impact

- **Wire:** none.
- **Implementations:** the three ground-up reference implementations each report that their client side
  answers as of the filing (one fixed it in finding this). Not measured by arch. A seat whose client
  type drops inbound EXECUTEs changes.

---

## §9 Revision 4 — a core-only end's `501` is an answer

Folded as `EXTENSION-NETWORK` 1.14. Filed by the conformance anchor, against 1.13, the same day:
`ROUTING-2026-10-01-b-entity-system-architecture-0-8-3-19-costs-m1-nothing-and-two-findings-both-driven-a-core-only-dialer-is-demoted-and-a-peers-exclude-misses-a-sha256-target`
§2 (`N-1`).

### §9.1 The defect

Revision 3 obliged *every end* to answer a ping. Its stated reason, *"answering needs nothing a dialing end
does not already hold"*, is true of the authority and false of the implementation. `ENTITY-CORE-PROTOCOL`
§4.2 does not define `ping`, and says a core-only end that does not implement it is conformant and answers
`501 unsupported_operation`. §5.4's loop counted `result is error` as a miss. So a conformant NETWORK end
demoted every conformant core-only dialer after the detection bound, about 100 s at defaults, and closed a
healthy connection. That is the harm revision 3 was written to prevent, landing on an end this extension has
no standing over.

### §9.2 The decision

**Liveness is an answer arriving, not a pong arriving.** A correlated `EXECUTE_RESPONSE` of any status
proves that the counterpart is reading the connection and that its dispatch is running. That covers the
handler deadlock and event-loop stall that §5.1 names as the reason for an application-level keepalive. A
`501` proves exactly that. So:

| # | site | change |
|---|---|---|
| **N3** | §5.0 | the serve obligation is stated for an end that implements this extension; a new paragraph says a core-only end answers `501`, and that the `501` is an answer |
| **N4** | §5.4 pseudocode | a miss is `timeout` or `connection_failure`; any correlated response is an answer |
| **N5** | §12.1 keepalive row | names both |

**Rejected: make answering `ping` a core MUST.** That reverses `ENTITY-CORE-PROTOCOL` `0.8.2.30`, which
ruled `ping` an example in core and NETWORK its only owner. It also moves an extension's surface into the
core to repair the extension's own loop, which can be repaired where it is.

### §9.3 Conformance — added to §7.4

6. **A core-only dialer is not demoted.** A conformance client that dials the peer under test and answers
   every `connect:ping` with `501 unsupported_operation` stays `connected` past the detection bound. The
   converse stays §8.3 case 5: a client that answers nothing is demoted.

### §9.4 Impact

- **Wire:** none.
- **Implementations:** any NETWORK loop that counts an error response as a miss changes. Arch has not
  measured which of the three ground-up reference implementations does. One of them reported observing the
  demotion from the acceptor side. The filing seat's 46 generated peers are all core-only and need no
  change.

