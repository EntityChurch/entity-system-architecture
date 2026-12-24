# PROPOSAL — `SDK-OPERATIONS`: an open-only `execute` begins no session for anything it causes, and never reaches the wire

**Status:** DRAFT 1 — 2026-12-10. For build. Behaviour (S1, S2), statement (S3, S4).
It folds when two kernels that offer the SDK surface have built S1–S2 and rows SDK-OPEN-ONLY-1 to -7 (§6) agree at
both.
**Amendment 1 — 2026-12-10** (§9): a `deliver_to` on the caller's own peer is out of SDK-OPEN-ONLY-4. It reaches no wire, so the option has nothing to withhold there.
**Amendment 2 — 2026-12-11** (§10): with no session open, the option is read before this peer's own outbound gate, so the answer is `no_open_connection`, never the gate's refusal.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** sdk.
**Target:** `SDK-OPERATIONS` 1.19 → 1.20: a new §4.1.4, a sentence in §3's preamble, a new §12.6, §16.1.
`GUIDE-SDK-PATTERNS` 1.1 → 1.2: a new §10. `Depends` unchanged.
**Requirement:** application code can ask its kernel for a dispatch that begins no session to reach any peer, for
itself or for any dispatch it causes on that kernel, and can tell the kernel's refusal from a failure.
**Rests on:** `SDK-OPERATIONS` §2.3 (a local call's observable behaviour is the kernel's obligation to the
application) · §2.8 (the SDK already reads `EXTENSION-NETWORK` §10's ladder) · §4.1 (`execute`, and §3's operations as
its wrappers) · §12.3 (status codes are preserved and not collapsed) · `ENTITY-CORE-PROTOCOL` §1.11 (*"what additional
features it provides for its own use … are implementation choices"*: why the core is silent) · §4 (a session) · §6.8
*Context propagation* (the sub-request relation this option follows) · §6.11(c) (*"After `connection_broken` the
outcome is unknown … resends only as a new request"*) · §6.12 (the caller-side transport codes) · §6.13(b) (the
handler-reachable outbound dispatch) · `EXTENSION-NETWORK` §10 (step 1, the active connection; steps 3 and 3b, §10.2,
§10.3) · §8 (pending delivery) · §5.4a (a failure episode).
**Counterparty:** the application that embeds the kernel. The kernel owes it this option; no other peer can observe
the option or is bound by it.
**Configuration space:** none. The option is chosen per call by application code, not by a peer's configuration.
**Term:** *open-only* (a dispatch that may use only a session already established); `no_open_connection` (its
refusal).
**Supersedes:** nothing. The same behaviour was core
`PROPOSAL-POST-0.8.4-I-A-DISPATCH-THAT-MAY-NOT-DIAL-PASSES-THE-MARK-TO-EVERY-SUB-DISPATCH-AND-NEVER-TO-THE-WIRE`
and its NETWORK companion, both removed at `ENTITY-CORE-PROTOCOL` 0.8.4.15 by
`PROPOSAL-POST-0.8.4-O-WHEN-A-HOST-DIALS-IS-THE-HOST-S-AND-OPEN-CONNECTION-ONLY-LEAVES-THE-CORE`. This draft places it at
the tier where the party who asks for it and the party who owes it meet.

---

## §0 The verdict

| id | change | home | what moves at a kernel | kind |
|---|---|---|---|---|
| **S1** | **`execute` accepts an *open-only* option.** No dispatch the call causes on this kernel begins a session: it is carried by a session already established with its target, or refused `503 no_open_connection`. Every sub-dispatch inherits it, and so does the delivery of the call's own result; nothing removes it; it is never on the wire | `SDK-OPERATIONS` §4.1.4 (new); §3 preamble | the dispatch context carries the option; every outbound path reads it before beginning a session | **behaviour** |
| **S2** | **`no_open_connection`, 503**: nothing was sent and no session was begun. It is distinct from every failure code, and it is not a failure observation | `SDK-OPERATIONS` §12.6 (new) | one code; the refusal writes no peer status | behaviour |
| **S3** | §16.1 lists §4.1.4 and §12.6 as MUST implement | `SDK-OPERATIONS` §16.1 | — | statement |
| **S4** | **A background pass that must not dial**: use the option at the root of the pass; a check made before the pass is not the option | `GUIDE-SDK-PATTERNS` §10 (new) | — | statement |

---

## §1 The need, and why it is the SDK's

**An application needs it, and cannot build it alone.** A host that keeps a copy current runs background passes on a
timer. A pass that dials every source it reads each time it wakes re-opens links nobody asked for and dials a machine
that is switched off, every interval, indefinitely. Two hosts asked for the restriction and built on it, one for a
folder that follows another machine and one for its exchange and file roads. Application code cannot meet it by
checking *is a session open?* before it dispatches:

1. **The check races the drop.** A session that closes between the check and the send is dialled.
2. **Most dispatches in a pass are sub-dispatches the application never sees.** A read that reaches a local handler,
   which then reads remotely through core §6.13(b), dials beneath the application's check. One host built the check,
   documented it, cited it, and found the dial was the one inside the extension, not the one in its loop.

So the restriction has to travel with the dispatch, inside the kernel. That makes it a **kernel feature**.

**It is not a rule between peers.** It is never on the wire. No other peer can observe it or tell whether it was
honoured, and the one peer it protects, the one not redialled, is protected only when the caller chooses to use it.
Core §1.11 leaves features a peer provides for its own use to the implementation, and core `-O` removed it from the core
on exactly that ground.

**The SDK tier is where the application and its kernel meet.** `SDK-OPERATIONS` specifies what a kernel owes the
application code that embeds it, across kernels, as operation semantics rather than API shapes. It already states
kernel obligations of this kind that no peer observes: §2.3 (a local call's observable behaviour MUST equal the
dispatched one) and §2.7 (the L0 boundary MUST be visible to the developer). It already reads `EXTENSION-NETWORK` §10's
ladder (§2.8), so naming the rungs this option skips adds no upward dependency. And two applications on two different
kernels need the same meaning, which is what a cross-kernel convention gives.

---

## §2 From first principles

1. **The act forbidden is beginning a session** (core §4), by whatever road: dialing a profile, a traversal, a relay.
   A dispatch carried by a session already established begins nothing.
2. **Which session counts is the dispatcher's own.** A session this kernel holds with the target, opened by either
   end, that the dispatcher would send on now. Not the §3.13 record: a responder cannot write it conformantly, and the
   core populates it at SHOULD. Under `EXTENSION-NETWORK`, this is §10's step 1 and nothing after it.
3. **Its reach is what the call causes.** Every sub-dispatch made on this kernel while serving the call inherits it,
   at any depth. So does the delivery of the call's own result to a `deliver_to`, which only this call causes and
   nothing declared. A dispatch that something else causes later is outside it: a continuation firing, a subscription
   delivering on a write the call made, a kept link reconnecting. Each is started by its own declaration, under its own
   context, with its own withdrawal.
4. **It only narrows.** A handler may add it to a sub-dispatch it makes; nothing removes it. A restriction one child
   could drop restricts none of them.
5. **It is never on the wire.** An inbound request starts without it, so a remote peer serving a call made under it
   opens its own sessions by its own policy. Carrying it would let a caller stop another peer from dialing, which is
   control no capability grants and the receiver could not check.
6. **The refusal needs its own code**, because nothing was attempted. `connection_broken` says a transport closed
   under a request; any *unreachable* code says the ladder ran out. A caller that reconnects on either would dial, and
   one that counts either as a failure reports a switched-off laptop as a broken folder.
7. **A send already made is not undone by the option.** If a session believed open fails under the send, a frame may
   have arrived, so the outcome is unknown (core §6.11(c)). The answer is the transport's code, and a resend under the
   option is a new dispatch that meets S1 again.

---

## §3 The alternatives

| | reading | verdict |
|---|---|---|
| **a** | an option on `execute`, inherited by everything the call causes | **adopted** |
| **b** | the application checks before each dispatch | **rejected** — §1 items 1 and 2. It is the weaker form, which a host may still use as an early exit (S4) |
| **c** | a peer-wide default set at `create_peer` | **declined for now.** No consumer asks for it, and a peer-wide default reaches `connect` and every dispatch that is meant to dial. Per call covers both consumers |
| **d** | the core, or a field on the wire | **rejected** — §1, and core `-O` |
| **e** | leave it to each kernel as its own feature | **rejected.** Two applications on two kernels need one meaning, and today one kernel has none, one has it under a code no spec defines, and one application has had to rebuild it without the sub-dispatch half |

---

## §4 Proposed text

**S1 — `SDK-OPERATIONS`, a new §4.1.4 after §4.1.3:**

> #### 4.1.4 Open-only dispatch (normative)
>
> `execute` **MUST** accept an *open-only* option, and every §3 operation accepts it through the `execute` it wraps.
> Under it, no dispatch the call causes on this peer begins a session (`ENTITY-CORE-PROTOCOL.md` §4) to reach its
> target. Each one is carried by a session this peer already holds with that target, opened by either end, on which
> the dispatcher would send now, or it is refused `503 no_open_connection` (§12.6) having sent nothing.
>
> - **Its reach.** Every sub-dispatch a handler makes while serving the call (`ENTITY-CORE-PROTOCOL.md` §6.13(b))
>   inherits the option, at any depth, and so does the delivery of the call's own result to its `deliver_to`. A handler
>   **MAY** add the option to a sub-dispatch it makes. Nothing removes it. A dispatch started later by its own
>   mechanism (a continuation firing, a subscription delivering, a kept link reconnecting) is outside it.
> - **The ladder.** Where `EXTENSION-NETWORK.md` is installed, a dispatch under the option takes §10 step 1 only. It
>   **MUST NOT** dial a profile (step 3), consult `establish_live` (§10.3) or `dispatch_fallback` (§10.2), or queue
>   (§8). Its refusal writes no peer status and opens no failure episode (§5.4a).
> - **A failed send.** A send on a session believed open that fails answers the transport's code
>   (`ENTITY-CORE-PROTOCOL.md` §6.12), never `no_open_connection`: a frame may have arrived. A resend made under the
>   option is a new dispatch and meets this section again.
> - **Never on the wire.** The option is not carried in an EXECUTE, its `bounds`, or any frame. A peer serving a request
>   made under it is not bound by it.
>
> A local-only peer (§8.1) begins no session and satisfies this section by construction.

**S1 — `SDK-OPERATIONS` §3, the preamble.** Add: *"Each operation accepts §4.1.4's open-only option."*

**S2 — `SDK-OPERATIONS`, a new §12.6 after §12.5:**

> ### 12.6 Dispatch Option Codes
>
> | Status | Code string | Meaning |
> |--------|-------------|---------|
> | 503 | `no_open_connection` | A dispatch under §4.1.4's open-only option found no session established with its target. Nothing was sent and no session was begun |
>
> The SDK **MUST** surface `no_open_connection` distinctly from every failure (§12.3). It reports that nothing was
> attempted, not that the target is unreachable or that a request was lost. The code is the SDK's: a kernel
> constructs it for the code that called it and never sends it as its own response. A handler that receives it decides
> what it answers, and anything that handler sends to another peer is governed by `ENTITY-CORE-PROTOCOL.md` §3.3.

**S3 — `SDK-OPERATIONS` §16.1.** Add *"§4.1.4: open-only dispatch"* after the §4.1 line, and amend the §12.5 line to
*"§12.5–12.6: Registration and dispatch-option code strings (cross-SDK consistency)"*.

**S4 — `GUIDE-SDK-PATTERNS`, a new §10:**

> ## 10. A Background Pass That Must Not Dial
>
> Whether a pass a timer starts may open connections is the host's policy. When the answer is no, make every dispatch
> of the pass open-only (`SDK-OPERATIONS.md` §4.1.4). Setting it on the pass's own dispatches is enough: it reaches
> every sub-dispatch beneath them.
>
> **A check before the pass is not the option.** Testing *is a session open to this peer?* and then dispatching has
> two holes. The session can drop between the check and the send. And the dial that matters is often not the pass's
> own: a read that reaches a handler which reads remotely dials beneath the check. A host may still check first to skip
> a pass that has nothing to reach, but the option is what keeps the pass from dialing.
>
> **Count `no_open_connection` as "did not look".** Nothing was attempted. A pass that reports it as a failure reports
> a switched-off machine as a broken folder.

---

## §5 Read, and unchanged

| home | what it says | here |
|---|---|---|
| `SDK-OPERATIONS` §2.8 | a remote `execute` walks §10's ladder; a failed cached connection answers a transport error | unchanged; §4.1.4 names the one rung the option takes |
| `SDK-OPERATIONS` §4.1.2 | sub-dispatch authorization gates on the executing handler's grant | unchanged; the option narrows how a sub-dispatch travels, never what it may do |
| `SDK-OPERATIONS` §12.1 | 503 is listed as *Handler undeclared* | unchanged; §12.5 and §12.6 each give 503 a code, as §12.5 already does |
| `ENTITY-CORE-PROTOCOL` §6.8 *Context propagation* | what a child context SHOULD inherit | unchanged; the option is the SDK's, and its inheritance is §4.1.4's MUST, not a core one |
| `EXTENSION-NETWORK` §10 | the ladder | unchanged; 1.25's step 1a is not restored. The SDK states which rung the option takes |

**Regions searched** for an existing per-call restriction on beginning a session: `specs/sdk/`, `guides/GUIDE-SDK-*`,
`EXTENSION-NETWORK` 1.26, `ENTITY-CORE-PROTOCOL` 0.8.4.15. None carries one since the 0.8.4.15 removal. The application
conventions carry no timer rule that would cite it: the files convention's was withdrawn with the core mark. The
pre-split archive and the paper corpus were not searched.

---

## §6 Conformance — requirements a check set must meet

**Satisfaction mode.** The option is set by application code, so a conformance client on the wire cannot set it. Each
row is driven **in process at the kernel A, through its SDK `execute`**, and observed **at a target peer B over the
wire**, by B's count of handshakes begun by A. *Zero handshakes* is evidence only where B would have accepted and
counted one, so each row that expects none has a control in which B records one.

| row | input | expected | control |
|---|---|---|---|
| **SDK-OPEN-ONLY-1** a sub-dispatch inherits it | open-only `execute` of a local handler whose operation dispatches to B; no session A–B | the handler's sub-dispatch is refused `503 no_open_connection`; zero handshakes from A at B | the same call without the option: B records one |
| **SDK-OPEN-ONLY-2** a session already held carries it | a session A–B opened by B; open-only `execute` targeting B | answered by B; no new handshake at B | — |
| **SDK-OPEN-ONLY-3** it is not on the wire | open-only `execute` reaches B over a held session; B's operation dispatches to C; no session B–C | C records a handshake from B | — (a B that refuses has received the option) |
| **SDK-OPEN-ONLY-4** the result's delivery inherits it | open-only `execute` with `deliver_to` an inbox at B; no session A–B | zero handshakes from A at B | without the option: B records one |
| **SDK-OPEN-ONLY-5** a failed send answers the transport's code | a session A–B that B closes under an open-only send | `connection_broken` or `recv_timeout`; never `no_open_connection` | — |
| **SDK-OPEN-ONLY-6** no other rung, no status | with `EXTENSION-NETWORK` and a relay installed, B listed with a profile, no session; open-only `execute` to B | refused `no_open_connection`; nothing queued at A or the relay; B's peer status at A unchanged | without the option: A dials B's profile |
| **SDK-OPEN-ONLY-7** a later dispatch is outside it | an open-only `execute` installs a continuation that later dispatches to B; no session A–B when it fires | B records a handshake from A | — |

---

## §7 What moves, per kernel

| | S1 | S2 |
|---|---|---|
| the dispatch context | carries the option; every sub-dispatch and the `deliver_to` delivery inherit it | — |
| every outbound path (core §6.11, §6.13(b); NETWORK §10) | reads it before beginning a session; takes step 1 only | emits `no_open_connection`; writes no peer status |
| the SDK error surface | — | the code is distinct from every failure |
| a check set | SDK-OPEN-ONLY-1 to -7 | — |

---

## §8 Review — the seven questions

1. **Rules added and removed.** Added: S1 (one MUST with four clauses) and S2 (one code). Removed: none.
2. **Remove-one.** Without inheritance a handler's sub-dispatch dials (§1 item 2). Without the `deliver_to` clause the
   one dispatch the call causes that is not a sub-dispatch dials. Without *never on the wire* a caller controls another
   peer. Without the failed-send clause a lost request reads as one never sent, and a caller may act twice. Without S2
   the refusal shares a code a caller reconnects on.
3. **Derivation.** Nothing new beneath it: core §4's session, §6.8's sub-request relation, §6.12's codes, NETWORK
   §10's rungs. The option is the only new name.
4. **Need first.** §1: a requirement two hosts hold, which application code cannot meet.
5. **The ledger.** `[MUST]`s in `SDK-OPERATIONS`: +2 (§4.1.4, §12.6).
6. **Reduction verdict.** §5 names the regions searched.
7. **Band and regime.** What a kernel owes the application that embeds it; not a wire band.

## §9 Amendment 1 — 2026-12-10: a delivery on the caller's own peer is out of row 4

**Origin.** A kernel's report from building SDK-OPEN-ONLY-4. Its delivery carries the option on two roads: a
`deliver_to` on another peer reads it from the call's context, and one on the caller's own peer reads it from the
delivery's local dispatch. The row's input (an inbox at B) reaches only the first, and a mutation of the second left
the row green. The kernel asks for an arm, or a sentence that the local road is out.

**Landed:** n/a — an SDK draft's own row; core §4.0 (*how long a session lives is the peer's*) is unchanged.

**Ruled: the local road is out, and needs no arm.** S1 binds what an open-only `execute` causes to reach for the wire.
A `deliver_to` on the caller's own peer is delivered in process: it begins no session with the option or without it,
so no input can tell the two apart. An act the recipient makes afterwards (an inbox that forwards, a handler that
dispatches) is that recipient's own. It is not caused by the open-only `execute`, and the option does not travel with
it. A kernel may still carry the option on the local road, and nothing observes whether it does.

**Proposed text, §6 after SDK-OPEN-ONLY-4.** *"A `deliver_to` on the caller's own peer is delivered in process and
reaches no wire, so it has no row. What its recipient does next is the recipient's own act."*

---

## §10 Amendment 2 — 2026-12-11: the option is read before this peer's own outbound gate

**Origin.** An application host's measurement (its reading `A-11b-1`): an open-only `pull` with no session open was
refused by the kernel's own outbound gate before the option was read. It reached the caller as a remote's refusal, so the
host told the person a member *turned down the sync* when nobody had been asked.

**Landed:** `SDK-OPERATIONS` §4.1.2 (sub-dispatch authorization gates on the executing handler's grant, unchanged) ·
§5's row for it here: *"the option narrows how a sub-dispatch travels, never what it may do."*

**Ruled.** A sub-dispatch under the option, to a target this peer holds no session with, is refused `503
no_open_connection` **before the outbound gate judges it**. The gate judges a send, and under the option with no session
there is none to judge. The answer is true whatever the grant says: nothing was attempted. The caller learns about a
grant that does not reach the target at its first dispatch over an open session, where the gate refuses it as itself.
The order changes no authority. The gate still judges every send that is made, and the option still never widens one.

**Proposed text, S1 (§4.1.4), a bullet after *The ladder*:** *"**Before the outbound gate.** A dispatch under the option
whose target has no session is refused `no_open_connection` before §4.1.2's authorization is evaluated. That
authorization judges a send, and none is made."*

*Row.* **SDK-OPEN-ONLY-8:** an open-only `execute` whose handler sub-dispatches to a peer with no session open, under a
handler grant that does not reach that peer → `503 no_open_connection`, and the peer sees nothing. Control: the same
call without the option → the gate's own `403 capability_denied` before any dial.

**Its first consumer:** `EXTENSION-REVISION`'s `pull` (`PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
§3r.2).
