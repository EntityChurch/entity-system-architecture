# PROPOSAL — `EXTENSION-NETWORK` §10: a dispatch marked `open_connection_only` takes rung 1 and never dials

**Status:** ⛔ **REMOVED at `EXTENSION-NETWORK` 1.26 (2026-12-09) by `PROPOSAL-EXTENSION-NETWORK-THE-DISPATCHER-HAS-NO-OPEN-CONNECTION-ONLY-MODE-WHEN-A-HOST-DIALS-IS-THE-HOST-S`, with core `-O`.** Was: IMPLEMENTED — folded at `EXTENSION-NETWORK` 1.25 (2026-12-08; §11), with Amendments 1 and 2. Was: DRAFT 1 — 2026-12-08; **Amendment 2 (2026-12-08, §10): no redispatch — a failed send answers the transport's code; a marked `maintain-peer` with no open session changes nothing.** **Amendment 1 (2026-12-08, §9): N2's *open* is the dispatcher's own session, not the §3.13 record**, which a responder cannot write conformantly and which core populates at SHOULD. **For build, with the core proposal it follows.** Behaviour. It folds with
`entity-core-protocol` `PROPOSAL-POST-0.8.4-I-A-DISPATCH-THAT-MAY-NOT-DIAL-PASSES-THE-MARK-TO-EVERY-SUB-DISPATCH-AND-NEVER-TO-THE-WIRE`,
and not before it, when two implementations have built both and §6's rows are driven at them.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-NETWORK` `1.23`: §10 `dispatch_remote` (pseudocode, the *Precedence* paragraph), a new §10.4,
§8.2 `on_outbound_dispatch`, §5.4a *Scope pin*, §12.1, the header's `Depends`.
**Requirement:** a dispatch whose local context carries `open_connection_only` is carried by a session already
established to its target, or it fails `503 no_open_connection`. It begins no session, consults neither seam, queues
nothing, and its refusal writes no peer status.
**Rests on:** core `-I` (the mark, its inheritance by every sub-dispatch on this peer, its absence from the wire, and
the code `no_open_connection`, `ENTITY-CORE-PROTOCOL` §6.8, §6.12, §3.3) · §10 steps 1–4t · §6.5.1b (an accepted
full-duplex session reused for outbound) · §8.2 · §10.2 (consulted once, at step 4) · §10.3 obligations 5 and 6
(single-flight establishment; consultation charged when started) · §5.4a *Scope pin* (a demotion is owed only where a
failure episode is open) · the transport-error seam (Amendment 12 §A1, as §2.11 and §5.4a cite it) · core §3.13 (a
session record lives exactly as long as its session; `active`, `draining`).
**State:** no new type, field, operation, capability or wire shape. One error code, which is core's (`-I`). Three
`[MUST]`s added (§0).
**Term:** `open_connection_only`, `no_open_connection` (both defined in core `-I`). *Open session* is defined in §4
below; it is this section's word, not a new type.

---

## §0 The verdict

| id | change | home | what moves at a peer | kind |
|---|---|---|---|---|
| **N1** | **A marked dispatch takes rung 1 only.** After step 1, a dispatch whose context carries `open_connection_only` sends over an accepted full-duplex session the target opened to us if one is open, and otherwise returns `503 no_open_connection`. It never reaches step 2, 3, 3b, 4 or 4t | §10 pseudocode, new step 1a; *Precedence* | one branch in `dispatch_remote` | **behaviour** |
| **N2** | **What *open* means, stated once** — a session established with the target in either direction, as this peer's dispatcher holds it, and neither draining, closed nor failed; the §3.13 record, where written, mirrors it and is not read; the peer's status does not enter. A marked dispatch does not await an establishment another dispatch started | new §10.4 | the test step 1a uses | behaviour |
| **N3** | **The refusal is not a failure observation.** It writes no peer status, evicts nothing and opens no failure episode. A transport error on a rung-1 send under the mark is still the transport-error seam's demotion; the seam's redispatch carries the mark and ends at step 1a | §10.4; §5.4a *Scope pin* gains the site | no status write on the refusal | behaviour |
| **N4** | **§8.2 queues nothing for a marked dispatch** | §8.2 pseudocode | one guard | behaviour |
| **N5** | §12.1 gains the rule and its rows | §12.1 | — | conformance |

---

## §1 Why

**A pass that a timer starts must not be able to establish a connection** (`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`
§19-4, building on its §6.0: *a pass that establishes outbound connections MUST NOT be timer-driven by default*;
`PROPOSAL-APP-CONVENTION-FILES` A13-1: a later run started by a timer runs *only over a connection already open*).
The failure it prevents is concrete: a background pass that redials every source it reads each time it wakes turns an
idle application into a connection storm against every peer it keeps a copy from, and turns a link the person let drop
into one the device quietly re-opens.

**A host cannot meet that requirement today, and the reason is structural, not an implementation gap.**

1. **A check before dispatching is a race.** *Is the link open? then dispatch* through a dispatcher that dials on a
   miss fails exactly when the link drops between the check and the send. §10 step 1 misses, and steps 3–4t dial,
   consult traversal, or queue.
2. **A pass is many dispatches, and most of them are not the host's.** Keeping a copy current calls into extensions
   that make their own remote sub-dispatches: `EXTENSION-REVISION`'s pull reaches the remote for the objects it lacks
   from inside its handler. A host checks before *its* dispatch; it cannot reach a child dispatch an extension makes,
   and §10 holds no per-dispatch way to refuse a dial.

So the restriction has to travel with the dispatch to the one place every remote dispatch on this peer passes through —
§10 — and it has to reach every sub-dispatch the pass causes on this peer. The first half is this proposal. The second
is core's: the execution context is core's (§6.8 *Context propagation*), and core `-I` adds the mark and makes its
inheritance a `[MUST]`.

**Why it is not carried on the wire.** The restriction is about which connections *this* peer opens. A remote peer that
receives a request from a marked pass serves it under its own context, and the connections it opens to do so are its
own: its own policy, its own budget. Carrying the mark would let any caller forbid a peer it reaches from
dialing, which is control over another peer's network behaviour that no capability grants, and that peer could not
verify the mark anyway.

### §1.1 From first principles — what *rung 1* has to mean

- **Dialing is the act being forbidden, so every rung that can dial is out.** Step 3 dials a listener profile. Step 3b
  runs a traversal, which reaches third parties and ends in a new connection. Step 4's fallback deposits at a relay,
  which is a connection to a third party and a delivery the pass did not ask for. Step 4t queues for a later drain,
  which delivers on the next connection whoever opens it: a deferred send the pass cannot observe or withdraw. None of
  these is *a connection already open*.
- **What is left is use of an established session**: the active session §10 step 1 finds, and a full-duplex session
  the target opened to us (§6.5.1b; the *held-connection client* row of §10's table). Both carry the request without
  beginning a session.
- **Step 2 is not a dial.** It signs with the held capability and does no I/O. It is unreached under the mark because
  step 1a returns first, not because it is forbidden.
- **Open is a property of the session, not of the peer.** §5.4's grace period passes with the session still
  established and its record still `active`: a link within its keepalive grace is open. A peer that is reconnecting
  (§4.1) has no session. So the test reads the dispatcher's own session state (Amendment 1, §9), never
  `system/peer/status`.
- **The refusal says nothing about the peer.** No send was attempted, so nothing about the target was observed. A
  status write would assert a failure that did not happen, and a `suspect` write fires the disconnect subscription
  (§5.4a), so a refusal that demoted would start the very reconnect the mark exists to keep out of a timer's reach.
  §10.2 and the RELAY terminal hop are excluded from demoting for the same reason (§5.4a *Scope pin*: *not a connection
  believed active*); this refusal joins them.
- **But a transport error on a rung-1 send is an observation, and the mark does not change what it means.** The
  session was believed active and it failed. The transport-error seam demotes it, exactly as for an unmarked dispatch.
  Were the mark to suppress that write, a peer's status would depend on which pass happened to touch a dead link: the
  same event, two answers. What the mark changes is only where the seam's redispatch may go: it carries the context, so
  it reaches step 1a and fails `no_open_connection`. **This is a refinement of the direction recorded at DX §19-4a**,
  which said the failure *demotes nothing*; read against §5.4a and the transport-error seam, that holds for the
  refusal and cannot hold for a send that failed (§8 item 1).
- **A demotion that leads to a reconnect is not the pass dialing.** Where the link is kept by `maintain-peer`, the
  `suspect` write leads to §4.1's reconnect. That reconnect is the kept link's own declared policy, withdrawn by
  `release-peer`, not a dispatch the pass caused (`PROPOSAL-APP-CONVENTION-FILES` A13-1, second bullet). It does not
  inherit the mark, because it is not a sub-dispatch of the pass (core `-I`).

### §1.2 Alternatives

| | reading | verdict |
|---|---|---|
| **a** | a context mark, honoured at §10 step 1a | **adopted** |
| **b** | a host checks *connected?* before each dispatch | **rejected.** Races the drop (§1 item 1), and cannot reach an extension's child dispatch (§1 item 2) |
| **c** | an EXECUTE or `bounds` field | **rejected.** It is on the wire, so it reaches the remote, which is wrong (§1, *not carried on the wire*); and it is a wire change for a local policy |
| **d** | a per-peer *do not dial* switch in `system/network` state | **rejected.** It is per peer, not per dispatch: it would stop the person's own foreground action from dialing too, and the pass and the foreground action run at the same time |
| **e** | refuse with `502 peer_unreachable` | **rejected.** `peer_unreachable` says the ladder ran out: the peer could not be reached by any rung. A caller that reads it as *peer down* is wrong here, and a reconnect policy keyed on it would dial. The two facts need two codes |

---

## §2 Proposed text

### N1 — §10 `dispatch_remote`

**Signature.** `dispatch_remote(peer_id, execute)` becomes `dispatch_remote(ctx, peer_id, execute)`. Step 3b already
reads `ctx`; this names where it comes from.

**After step 1, insert step 1a:**

```
  ; 1a. A dispatch whose local context carries open_connection_only
  ;     (ENTITY-CORE-PROTOCOL.md §6.8) is carried by an open session
  ;     (§10.4) or not at all. It never reaches steps 2-4t: no profile
  ;     dial, no establish_live, no dispatch_fallback, no §8 queue.
  ;     Step 1 above already sent over an active session if one exists.
  if ctx.open_connection_only:
    inbound = accepted_session(peer_id)   ; a full-duplex session the target
                                          ; opened to us, record "active"
    if inbound is not null:
      return send(inbound, execute)       ; MUST, not §6.5.1b's MAY (§10.4)
    return error(503, "no_open_connection")
                                          ; writes no peer status, evicts
                                          ; nothing, opens no episode (§10.4)
```

**The *Precedence* paragraph.** After *"The pseudocode encodes this; the table is the per-class action once a class is
selected."* add:

> A dispatch whose context carries `open_connection_only` stops after the first two: an active session, or a
> full-duplex session the target opened to us. Otherwise it fails `503 no_open_connection` (§10.4).

### N2, N3 — new §10.4

> ### 10.4 A dispatch that may not dial
>
> **A dispatch whose local execution context carries `open_connection_only` (`ENTITY-CORE-PROTOCOL.md` §6.8) is
> carried by an open session, or it fails `503 no_open_connection` (`ENTITY-CORE-PROTOCOL.md` §6.12) `[MUST]`.** It
> MUST NOT dial a profile (step 3), consult `establish_live` (§10.3) or `dispatch_fallback` (§10.2), or queue (§8),
> because each of those either opens a connection or delivers later over one the dispatch did not find open, and the
> mark exists so that a pass started without a person's action cannot cause either. Every sub-dispatch the dispatch
> causes on this peer carries the mark (`ENTITY-CORE-PROTOCOL.md` §6.8); a remote peer serving it does not.
>
> **An open session** is one established with the target, in either direction, that this peer's dispatcher holds and
> that is neither draining, closed nor failed. Its record (`ENTITY-CORE-PROTOCOL.md` §3.13), where one is written,
> mirrors it; the test does not read the record. The peer's `system/peer/status` does not enter the test either: a session
> within §5.4's grace period is open, a peer that is reconnecting (§4.1) has none, and a `draining` session admits no
> new request. **A full-duplex session the target opened to us MUST be used for a marked dispatch when no active
> session this peer dialed exists** — §6.5.1b leaves reusing it to the implementation, but under the mark the only
> alternative is a refusal, and two peers that chose differently would answer the same marked dispatch differently.
>
> **A marked dispatch does not await an establishment another dispatch has started** (§10.3 obligation 5), and is not
> charged as a consultation (§10.3 obligation 6). A session that completes later is a connection event, and the caller
> that set the mark is the one that decides to run again on it.
>
> **The refusal is not a failure observation `[MUST]`.** `no_open_connection` writes no `system/peer/status`
> transition, evicts no session and opens no failure episode (§5.4a), because no send was attempted and nothing about
> the target was observed. A refusal that demoted would fire the disconnect subscription and start the reconnect the
> mark keeps out of the pass's reach.
>
> **A transport error on a rung-1 send is still the transport-error seam's (§2.11, §5.4a).** The session was believed
> active and it failed: the seam demotes it and closes the session exactly as it does for an unmarked dispatch, so a
> peer's status never depends on which dispatch touched a dead session. The seam's redispatch is the same dispatch and
> carries the mark: it reaches step 1a and fails `no_open_connection`. Where the link is kept by `maintain-peer`, the
> reconnect that the demotion leads to is §4.1's, which is the kept link's own policy and not a sub-dispatch of the
> marked one.
>
> **The mark constrains only this peer's dispatcher.** It is never placed on the wire, so the connections a remote
> peer opens while serving a marked request are its own.

### N3 — §5.4a *Scope pin*

After *"…so a teardown on those paths MUST NOT manufacture a demotion."* add:

> A `no_open_connection` refusal (§10.4) is not a teardown and not an observation: it writes no status at all.

### N4 — §8.2 `on_outbound_dispatch`

Signature `on_outbound_dispatch(ctx, peer_id, execute)`. Before the queue branch, insert:

```
  if ctx.open_connection_only and open_session(peer_id) is null:
                                              ; the dispatcher's own session,
                                              ; either direction (§10.4)
    return error(503, "no_open_connection")   ; never queued (§10.4)
```

### N5 — §12.1

After the *Reachability-class outbound dispatch* bullet, add:

> - **A dispatch marked `open_connection_only` never dials (§10.4)** — it is carried by an open session, including a
>   full-duplex session the target opened to us, or fails `503 no_open_connection`; it dials no profile, consults
>   neither seam and queues nothing; the refusal writes no peer status; a transport error on its rung-1 send is still
>   the transport-error seam's demotion, and the redispatch fails `no_open_connection`. The mark reaches every
>   sub-dispatch on this peer and no remote peer. Rows: `NET-OPEN-ONLY-1` to `-6`.

### Header

`Depends`: `ENTITY-CORE-PROTOCOL.md` moves to the revision that folds core `-I`. A *Document History* entry at fold
names the version, the sections, and the core floor.

---

## §3 Read, and unchanged

| home | what it says | here |
|---|---|---|
| §10 step 1 | an active session wins | unchanged; it runs before step 1a, marked or not |
| §10 step 2 | sign with the held capability | unchanged; does no I/O; unreached under the mark |
| §10.2, §10.3 | each seam consulted once, at its step; ordering; obligations 1–6 | unchanged; a marked dispatch never consults either |
| §5.4, §5.4a | the escalation is owed by a failure episode; demotion sites | unchanged except the one clause N3 adds to the scope pin |
| §4.1 | a kept link reconnects by its own continuation | unchanged; not a sub-dispatch of a marked pass |
| §6.5.1b | reusing an accepted session for outbound is an implementation choice | unchanged for an unmarked dispatch; a MUST under the mark (N2) |

**Regions searched** for an existing per-dispatch no-dial mode: this repository's `specs/` and `guides/` (no
`no_dial`, *dial policy*, *must not dial* or *held-only* rule; the one *never dials* is §6.5.1b's `http-poll` row,
about a publisher), `entity-core-protocol`'s `specs/` (§6.11's *Dial-per-dispatch* factoring, §4.10(i)'s bounded
establishment, §6.13(b)'s outbound-dispatch hook: none carries a mode), and the design register by the family
the rule would join (dispatch and reachability: P-8, CN-13, CN-17). The pre-split archive and the paper corpus were not
searched.

---

## §4 Conformance — requirements a check set must meet

**Satisfaction mode.** The mark is local and never on the wire, so a conformance client cannot set it on a request it
sends. Each row is driven **at the marking peer A, by a local entry point the harness controls** (an SDK call, a
host-local driver, or an in-process test), and **observed at the target B over the wire.** A row that only inspects A
in process is not a substitute for B's count. **"Zero dials" is evidence only where a dial from A would have been
accepted and counted at B**: every row's setup keeps B's listener reachable from A, and every row's control shows B's
counter recording a dial from A. A dial is counted as a `system/protocol/connect` handshake begun at B by A, plus, on a
full-duplex transport, an inbound transport connection accepted from A.

| row | input | expected | control |
|---|---|---|---|
| **NET-OPEN-ONLY-1** a drop A has observed | A and B establish a session (no `maintain-peer`); B ends it; A has observed the close; A runs a marked dispatch to B | `503 no_open_connection`; **zero** dials at B within a window longer than A's dial would take; A's `system/peer/status/{B}` read immediately before and after the dispatch is the same entity; no `system/outbound/{B}/*` entry | the same dispatch unmarked: B counts a dial from A |
| **NET-OPEN-ONLY-2** a drop A has not observed | the session's stream is severed between A and B without a close reaching A, while B's listener stays reachable; A runs a marked dispatch to B | `503 no_open_connection`; **zero** dials at B; A writes `suspect` with `reason: transport-error`, **the same write the unmarked control makes** | unmarked: the same `suspect` write, and B counts a dial from A (the seam's redispatch) |
| **NET-OPEN-ONLY-3** a child dispatch inherits the mark | at A, a marked dispatch to a **local** handler whose operation makes a remote sub-dispatch to B (an extension's remote leg — `revision:pull`'s, where installed — or a test handler); no session to B | the sub-dispatch fails `no_open_connection` and the handler's own answer reflects it; **zero** dials at B | the root dispatch unmarked: B counts a dial from A. **The falsifier for a host that checks before its own dispatch and nowhere else** |
| **NET-OPEN-ONLY-4** an open session carries it | a session A–B open: (a) A dialed B; (b) B dialed A and A dialed nothing (full-duplex) | the marked dispatch is answered by B; **zero** new dials at B in (a); in (b), zero dials at B and the request arrives on B's own session | — (positive rows; (b) is the one an implementation that reuses no accepted session fails) |
| **NET-OPEN-ONLY-5** the mark never reaches the wire | A's marked dispatch reaches B; B's operation makes a remote sub-dispatch to C, with no B–C session and C reachable from B | C counts a dial from B; B's answer to A is the operation's ordinary answer | — (a B that refuses `no_open_connection` has received the mark) |
| **NET-OPEN-ONLY-6** neither seam, and no queue | as row 1, at a peer where §10.2 or §10.3 is registered (RELAY or a traversal extension installed) | no deposit at a relay; no traversal exchange at the carrier; no `system/outbound/{B}/*` entry | unmarked: the seam is consulted |

Where a peer installs neither seam, row 6's seam half is **not applicable**, recorded as such, not a skip; its queue
half applies to any peer that implements §8.

**What each row discriminates.** Row 1 against an implementation that queues or dials on a miss. Row 2 against one that
suppresses the transport-error seam under the mark (it fails the status assertion) and one whose redispatch drops the
mark (B counts a dial). Row 3 against one that honours the mark only at the root. Row 4(b) against one that refuses when
only the target's session is open. Row 5 against one that carries the mark to the remote.

---

## §5 What moves, per peer

| | N1, N2 | N3 | N4 |
|---|---|---|---|
| a peer's dispatcher | read the context at step 1a; use an accepted full-duplex session under the mark | write nothing on the refusal; carry the mark into the transport-error redispatch | the §8.2 guard |
| a check set | rows 1, 4, 5, 6 | row 2 | row 1's queue assertion, row 6 |
| an SDK or host | — | — | — (setting the mark on a timer's pass is the caller's, through core `-I`) |

---

## §6 Rests on

**Operations and rules it uses, none new:** §10's ladder and its two seams; §6.5.1b's accepted-session reuse; §8.2's
queue; §5.4a's failure-episode scope; the transport-error seam's demotion and redispatch (Amendment 12 §A1); core §3.13's
session-record lifetime and statuses; core §6.12's per-request transport codes. **From core `-I`:** the mark, its
inheritance, and the code. **No new operation; no wire form.**

---

## §7 Review — the seven questions

1. **Rules added and removed.** Added: N1/N2 (*a marked dispatch takes rung 1, including an accepted full-duplex
   session*), N3 (*the refusal writes no status*), N4 (*never queued*). None removed.
2. **Remove-one.** Without N1 the mark has no effect at the one place every remote dispatch passes. Without N2's
   accepted-session MUST, row 4(b) answers two ways across two peers. Without N3 the refusal starts a reconnect. Without
   N4 §8.2 delivers a marked request on whichever connection opens next.
3. **Derivation.** Nothing new: a branch over existing rungs, and an existing code family (§6.12).
4. **Defect first.** §1: the requirement of DX §19-4 cannot be met at any host under the landed §10.
5. **The ledger.** `[MUST]`s: +3 (§10.4's rule, its accepted-session clause, the refusal's no-write).
6. **Reduction verdict.** §3 names the regions searched.
7. **Band and regime.** The network family is Band C, but this rule is forced: the act forbidden is dialing, and the
   rungs that dial are named by the ladder. Two careful reductions should agree.

---

## §8 Open questions

1. **The refinement of DX §19-4a.** That text says the failure *demotes nothing*. This proposal holds that for the
   refusal and keeps the transport-error seam's demotion for a rung-1 send that failed (§1.1). If the ruling meant the
   seam to be suppressed under the mark too, row 2's expected status changes, and the cost is a peer status that
   depends on which pass touched the link. **Lean: as written here.**
2. **Half-duplex `http` sessions.** A request over an established `http` session may open a TCP connection below the
   protocol. This proposal states the rule at the session level, and a check counts handshakes begun, not sockets. Is
   that the reading an `http` consumer expects?
3. **A standing continuation the pass's write fires.** It is not a sub-dispatch of the pass (core `-I`), so a dial it
   makes is the continuation's. That is right for a declaration with a withdrawal act (DX §6.6); whether DX should say
   so at §19-4 is DX's question.
4. **Found while reading, not changed here.** §10 step 1 and §8.2 read `system/connection/{peer_id}`; core §3.13 keys
   the record `system/connection/{peer_id}/{session}`. And `peer_unreachable` is defined only in §10's pseudocode,
   while core §3.3's 502 row names no spec code set beyond §6.12's `protocol_error`. Neither is folded through this
   proposal; each wants its own row. Step 1a's `accepted_session` and N4's `open_session` test the dispatcher's own
   session (Amendment 1); §10 step 1's own record read is its existing spelling and moves when that drift is corrected.
5. **Found by a host building against N2 (Amendment 1), filed, not changed here.** A responder cannot write a
   conformant §3.13 record: `address` is required, and `EXTENSION-NETWORK` §6.7.1 MUST #2 forbids persisting the only
   address a responder has for the remote (`observed_address`) to `system/connection.address`. One implementation writes
   the record on the dialer side only, for that reason. Backlog `B-472`.

---

## §9 Amendment 1 (2026-12-08) — *open* is the dispatcher's session, not its record

**N2 read the session's §3.13 record.** A host building against it found that a responder cannot write a conformant
record (§8 item 5), so under N2 as written an inbound session is open only to a peer that does not read the record,
and N2's own MUST, that a full-duplex session the target opened to us be used, could not be met at a responder that
followed §3.13 and §6.7.1 together.

**Ruled from what the test is for.** The mark is a decision the dispatcher makes, at the moment it sends; the
dispatcher holds its own sessions, and a send goes over a session, not over a record of one. The record is a
self-description core asks peers to populate at SHOULD (`ENTITY-CORE-PROTOCOL.md` §3.13, §9.2). A definition of *open*
that read it would make a peer that does not populate it have no open sessions, and would make a host's tree reader a
second definition of *open*. So N2 reads the dispatcher's own session state, and the record, where written, mirrors it.
Nothing else in this proposal moves: rows 1 to 6 keep their expectations, and row 1's setup now says *A has observed the
close* instead of *A has removed the record*.

**What it does not settle:** what a responder's record holds. That is core §3.13's, and it is `B-472`.

---

## §10 Amendment 2 (2026-12-08) — no redispatch, and a kept link is not declared under the mark

Both found by building it at three kernels (go `-08-c` §6 item 3 and `-08-f` §4; rust `-08-b` §2, §5; py `-08-b` §3,
§4 item 2).

### §10.1 There is no redispatch, and a failed send answers the transport's code

**N3 and §1.1 rested on a redispatch that is not in the landed text.** §10 step 1 is a bare `send`. The
`redispatch(peer_id, execute)` this proposal cited as *"Amendment 12 §A1"* is in
`PROPOSAL-NETWORK-LIVENESS-REACTIVE-BUILDOUT`'s pseudocode only, and `EXTENSION-NETWORK`'s own history records that
Amendment 12's remaining scope is not in the document. So no kernel was missing it: none of the three redispatches an
unmarked send, each conformant to the landed text, and the unmarked control of row 2 (*"B counts a dial from A (the
seam's redispatch)"*) asserted something the text never required.

**It is declined, not owed.** A redispatch after a transport error resends a request whose outcome is unknown, and
core forbids that resend to anyone but the caller: *"After `connection_broken` the outcome is unknown … a caller …
resends only as a new request"* (`ENTITY-CORE-PROTOCOL.md` §6.11(c)). A dispatcher that resends on its own can execute
one request twice.

**Under the mark, the failed send answers the transport's code.** The three kernels answer `503 no_open_connection`
after a failed marked send (go by a marked-only redispatch, py by one more pass through step 1a, rust directly). That
code says *"No frame was sent"* (core §6.12, `-I` I2), which is false after a send that failed under a request: the
frame may have been admitted. The answer is `connection_broken` or `recv_timeout`, as for an unmarked send. The seam's
demotion is unchanged and the mark changes nothing about it. A caller's resend made under the mark is a new dispatch
and reaches step 1a. Core `-I` Amendment 1 §9.2 states the same in I1.

**Moves:** N3 loses *"the seam's redispatch carries the mark and ends at step 1a"*; §10.4's transport-error paragraph
says the send answers the transport's code and nothing resends it; row 2 expects that code and its control asserts the
same code and no dial. §8 item 1's lean (the seam still demotes under the mark) stands. **This moves code at three
kernels.**

### §10.2 A marked `maintain-peer` with no open session changes nothing (py `SA-PY-152`)

§10.4 placed a kept link's later reconnects outside the mark and said nothing of declaring the link under it. Two
readings fit: refused, because its step 1 begins a session; or declared without dialing. **The first holds, from what
a kept link is:** `maintain-peer` with `reconnect` on and no session is a relationship its own retry starts dialing at
once (§4.1, §4.1.1), so declaring it under the mark *is* beginning a session, one step removed. With an open session
nothing is begun, and the later reconnects are the kept link's declared policy, withdrawn by `release-peer`: outside
the mark, as §10.4 already says. An existing relationship keeps its own retry: the marked call changes nothing about
it.

py's proposed wording grounded the refusal in *"declaring a kept link is a person's act"*. That is wider than the rule:
it would refuse a marked `maintain-peer` with an open session too, which begins nothing. The rule is stated on the act
the mark forbids. **Built at three kernels:** py (`_handle_maintain_peer`, `entity_handlers/network.py`: `503`, installs
nothing, arms nothing), rust (`PeerLink::open_session` guards `maintain-peer` and `reconnect`: `503`, no dial, no status),
go (its `Connect` floor answers the same, go `-08-f` §4 item 1). New row `NET-OPEN-ONLY-7`.

---

## §11 Folded — 2026-12-08

**N1–N5 with Amendments 1 and 2 fold at `EXTENSION-NETWORK` 1.25**, with `entity-core-protocol`'s
`PROPOSAL-POST-0.8.4-I-A-DISPATCH-THAT-MAY-NOT-DIAL-PASSES-THE-MARK-TO-EVERY-SUB-DISPATCH-AND-NEVER-TO-THE-WIRE`
(with its Amendment 1) at `ENTITY-CORE-PROTOCOL` 0.8.4.12. `Depends` moves to 0.8.4.12.

| item | site |
|---|---|
| N1 | §10 `dispatch_remote(ctx, …)` and step 1a; the *Precedence* paragraph |
| N2, N3, Am. 1, Am. 2 | new §10.4, with the row table (`NET-OPEN-ONLY-1` to `-7`) |
| N3 | §5.4a *Scope pin*, one sentence |
| N4 | §8.2 `on_outbound_dispatch(ctx, …)` and its guard |
| N5 | §12.1, one bullet |

**The fold condition, as met: built at three kernels** (rust (2026-12-08), py (2026-12-08), go (2026-12-08)). Rows 1, 3,
4(a), 4(b) and 5 are driven at each, in process or live, as each reports (rust and py `-08-b`; go `-08-c`, `-08-f`);
the oracle's two wire rows pass at all three. The `maintain-peer` refusal is a row at rust and py; at go it is the
`Connect` floor's answer, stated, not driven by a row. Neither seam is installed in production at any of the three and none implements §8's queue, so N4 has no
site at any kernel and row 6 is not exercised anywhere.

**What the fold carries that no kernel has built:** Amendment 2 §10.1's code after a failed marked send. Authored; not
yet exercised. Where a kernel drives row 2 in process (py's unit row does), it asserts `no_open_connection` today and moves with the code.

## Cell disclosure

**Read from:** `entity-core-keystone` (2026-12-08) `2026-12-08` — `tools/scope-cell-table.py` (last changed (2026-12-08)).

**No cell:** the table's 138 cells are relations of `check_permission` (42), `check_path_permission` (32) and
`scope_subset` (64). The rule decides whether an outbound dispatch may begin a session and what a refusal or a failed send
answers. It calls none of the three and moves no code a cell names.
