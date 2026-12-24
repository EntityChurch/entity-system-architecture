# PROPOSAL — the accepting end waits for a ping, because the other signal has no sender

**Proposes:** `EXTENSION-NETWORK` §5.0's accepting-end gate names one evidence that the initiator serves inbound
requests: the initiator's own `connect:ping`. The second disjunct (*"core's inbound-dispatch signal"*) is struck,
because core defines no such signal. The section also states that a local registration is not that evidence.

**Status:** **FOLDED 2026-10-03 as `EXTENSION-NETWORK` 1.16**, with the post-`0.8.3.23` core fold (`0.8.3.24`), at
revision 1. By the fold, all three ground-up implementations gated on the inbound ping.
**Depends:** `EXTENSION-NETWORK.md` §5.0, §5.4 · `ENTITY-CORE-PROTOCOL.md` §4.1, §6.11(b).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: every implementation of `EXTENSION-NETWORK`'s keepalive loop.

---

## §1 The gap

§5.0 (1.15) `[MUST]`: the accepting end runs its loop toward the initiator *"only once the initiator has shown it
serves inbound requests on that connection — by core's inbound-dispatch signal, or by sending a `connect:ping` of
its own."* Core §4.1 says the mechanism by which a serving initiator signals this is **deferred**. It names no
field, and no implementation sends one. **One arm of the disjunction has no sender.**

An implementer who takes that arm seriously looks in their own tree for something meaning *"this counterpart
accepts inbound dispatch"*. They find the nearest local proxy instead. Three independent implementations did
this, and the proxy each found, a registration made so that the outbound-reentry seam of core §6.11(b) is
findable by peer-id, **is made for every accepted connection**. The gate was therefore always open, and each
acceptor pinged client-style initiators, which is the input the MUST exists to forbid. Core §4.1 states the harm:
an unsolicited request corrupts a client-style initiator's next read.

**A gate built on a proxy that is always true passes every test written about the thing it gates.** One seat
caught it with an end-to-end socket test. The second caught it by reading its own code after the first seat
asked. The third had claimed its proxy was a conformant different mechanism, and found the same unconditional
registration when it read its connection setup.

## §2 First principles

- **A gate is only as good as the evidence it reads.** The evidence §5.0 relies on, *"every end that implements
  this extension serves pings"*, is the initiator's ping, and it is observable on the connection itself. The other
  disjunct names evidence that does not exist on the wire.
- **The options.**
  - (1) Strike the arm. This is the smallest change, and it describes what a conformant implementation can
    actually do today.
  - (2) Specify core's signal now, a `hello` `accepts_inbound` member. That is a core change that also settles
    §4.1's leg 3, which core deferred for its own reasons. It belongs in a core proposal when someone needs leg 3,
    not here.
  - (3) Allow each seat a local proxy. That lets two conformant peers reach different answers about the same
    counterpart with nothing observable to disagree over, and it is the state that produced three vacuous gates.
    **Rejected.** All three filing seats argue against it.
- **Option 1 changes no conformant behaviour.** No implementation can receive the struck signal, so a seat gating
  on the ping alone is already conformant under 1.15. That is why a seat may adopt it now, before the fold.

## §3 Proposed text — `EXTENSION-NETWORK` §5.0

Replace *"— by core's inbound-dispatch signal, or by sending a `connect:ping` of its own, since every end that
implements this extension serves pings (below)."* with:

> — by sending a `connect:ping` of its own, since every end that implements this extension serves pings (below).
> **No other evidence opens the gate:** in particular, state the accepting end holds about the connection for its
> own purposes — a registration that makes the connection findable for outbound reentry (`ENTITY-CORE-PROTOCOL.md`
> §6.11(b)), or any record made for every accepted connection — says nothing about whether the initiator serves,
> and gating on it is gating on nothing.

The rest of the paragraph is unchanged (*"Until then the accepting end detects the loss of that connection by
transport failure alone…"*). If core later specifies an inbound-dispatch signal, a further revision of this
section adds it as a second arm.

## §4 Conformance requirement

A client-style initiator — one that completes the handshake and never sends a request — held idle for longer than
`2 × interval_ms` MUST receive **no** frame from the accepting end. A second arm has the initiator send one
`connect:ping`, after which the accepting end's pings arrive within one interval. The check reads the socket of an
initiator that does not serve, so a vacuous gate fails it. **Status: authored; not yet exercised.**

## Cell disclosure

**Read from:** the conformance anchor's scope-cell table (146 cells) at (2026-10-03) `2026-10-03`.

**No cell:** the table enumerates capability-scope evaluation; the keepalive loop's gate is not one of its
layers. The conformance requirement in §4 is the vector for this change, and none exists today.

## §5 Who moves

Two of the three ground-up implementations already gate on the inbound ping and do not change. The third starts
its loop for every accepted connection, and it moves to the ping gate **now**. That is conformant today, and it
removes a live interop hazard: unsolicited frames to an initiator that does not read them, the same class of
failure as a refused `hello`.
