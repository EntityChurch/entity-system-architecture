# EXPLORATION — what the inbox, the relay and the continuation are for, after the session

**Kind:** exploration. It maps a design space and commits to nothing.
**Status:** open.
**Reads:** `ENTITY-CORE-PROTOCOL` 0.8.3.26 · `EXTENSION-INBOX` 5.10 · `EXTENSION-RELAY` 1.6 ·
`EXTENSION-CONTINUATION` 1.27 · `EXTENSION-ENCRYPTION` 1.2 · `EXTENSION-NETWORK` 1.17.
**Feeds:** the core proposal that a request carried by another is verified on its own, and the extension companion
that will follow it.

**The question.** When the core made every connection an authenticated, encrypted session, it also ruled that a
session carries only requests written by the peer at its other end. Three extensions changed to make relaying still
work, and one of them, the inbox, began executing requests. This exploration asks what each extension is *for*:

- what the core's rule forced into each of them;
- which end-to-end flows work today, and which do not;
- what each extension becomes if the core instead verifies a carried request on its own.

---

## §1 One job each

| | its job | what it must never do |
|---|---|---|
| **core `deliver_to`** | name where a result goes, inside the signed request | — |
| **INBOX** | receive what is delivered to a peer when no live exchange is waiting for it, and keep it; hand a delivery to a waiting continuation | decide what runs, or under whose authority |
| **RELAY** | move opaque, signed things between two peers that cannot reach each other: forward them live (Mode F), or hold them for collection (Mode S) | decode what it carries, or execute it |
| **CONTINUATION** | decide what runs when a result arrives, under authority fixed when the continuation was installed | carry or store traffic |
| **ENCRYPTION, peer mode** | seal one statement to one recipient, so carriers cannot read it | judge freshness or execution |

Each extension's own overview already says this:

- INBOX §1: *"This extension defines transport logic only."*
- CONTINUATION §1: *"defines execution logic only."*
- RELAY §1: *"the intermediary is transport."*

**The table is the test the rest of this document applies.**

## §2 What the core's rule forced, and how

The rule at 0.8.3.26 §4.2a is *"A session carries only frames its authenticated peer authored."* A request authored
by anyone else is refused, `401 not_session_author`, so the chain of consequences runs like this:

1. **The relay's last hop breaks.** It used to write the origin's request onto its own session to the destination.
   Now that is refused.
2. **The relay therefore writes a request of its own:** an inbox `receive`, carrying the origin's request as content
   (RELAY 1.6 §3.1.1).
3. **The inbox therefore must execute what it receives.** It verifies the origin's signatures, checks an
   author-signed deadline, records the request so it runs once, and dispatches it as the origin's (INBOX 5.10
   §3.2a). The core names this operation as the only road for such a request.
4. **So a peer that does not implement the inbox receives no relayed request at all** (RELAY 1.6 §3.1.1).

**At step 3 the inbox took a job its own table row forbids.** Nothing about delivery changed. The inbox became an
executor because the core removed the only other road.

## §3 The flows today

**(a) An asynchronous call.** A asks B for something and names A's inbox in `deliver_to`; later, B delivers the
result there. **Works directly. Breaks if A is offline.**

- **Directly:** B authors a `receive` to A on B's own session. The inbox stores it and advances a waiting
  continuation.
- **If A is offline:** the delivery falls back to the relay, reaches A's inbox as a carried request, and **is
  refused.** Carried admission requires the carried request to name a `deliver_to`, and a delivery never does
  (INBOX §3.2a step 1). So the reply to an offline caller, which RELAY §6.2.2 promises, cannot arrive.

**(b) A request relayed A → R → B.** **Works, with three conditions.**

- B must implement carried admission.
- B must have published an inbox declaration.
- B must have granted R `receive` on that path. This is a third permission relationship, where RELAY §5.1 still
  says there are two.

**If A sealed the request, it does not work.** B's inbox receives a sealed entity, and no text says how its
plaintext reaches admission (ENCRYPTION §13.3 *"re-inject"*).

**(c) A continuation suspended, then resumed.** **Works, but the texts describe it inconsistently.**

- A delivery *advances* a continuation waiting at an inbox path.
- A chain suspended on `bounds_exceeded` comes back only by an explicit `resume` (CONTINUATION §3.7), and no
  delivery resumes it. Yet CONTINUATION's header says *"delivery is how a suspended chain resumes."*
- Separately, the inbox dispatches `advance` without marking it a reactive trigger. Read literally under
  CONTINUATION §3.1b, that is an administrative advance and is refused.

**(d) A request stored, or carried by hand.** **Expressible only through the inbox, with four preconditions.**

- The author pre-signed the carried wrapper.
- The request names a `deliver_to`.
- The receiver published a horizon in a relay declaration.
- The receiver implements carried admission.

A receiver with no declaration can admit nothing, even though RELAY §6.2.1 still lets a relay store entries for it.

## §4 The flows if the core verifies a carried request on its own

The alternative under study: a session may carry a request another peer authored. It is verified on its own
signature, its `audience`, its capability, and an expiry its author signed. Replay within that expiry is
not prevented by the core. At-most-once is the handler's, or an optional admission service's.

| flow | becomes |
|---|---|
| (a) | **Works offline.** The relay forwards B's delivery to A as it is, and it is verified on B's signature. No wrapper, no `deliver_to` requirement |
| (b) | **Works.** The terminal hop forwards the inner request (the RELAY ≤ 1.5 shape), and the destination verifies it like any request. The destination needs neither an inbox nor a grant to the relay |
| (c) | Unchanged. The continuation's text inconsistencies remain to fix on their own (§5.4) |
| (d) | **Works without an inbox.** A stored or hand-carried request is presented to the peer's dispatch and verified as carried. A peer still needs one local entry point that says *"verify and dispatch this signed request"*. That is the core's to name, since no session carries it |

**What becomes unnecessary:**

- **INBOX 5.10:**
  - the carried type (§2.4) and carried admission (§3.2a), with its record namespace, manifest entry, status rows
    and conformance row;
  - the horizon, except as an optional cap a receiver declares.
- **RELAY 1.6:**
  - the relay-authored terminal `receive` and its rationale;
  - the declaration's `inbox` grant obligation and `carried_horizon_ms`;
  - the MUST that a polled entry runs only through carried admission;
  - INBOX in the "consumed" header.
- **CONTINUATION and ENCRYPTION:** nothing.

## §5 The design that follows, as candidates

### §5.1 The inbox is a mailbox again

`receive` stores a delivery and advances a continuation waiting at that path, as before.

**A request someone leaves in a peer's inbox is content.** It runs only when the peer presents it to its own dispatch,
and then it is verified as a carried request (§4 (d)). That can happen by an installed continuation, by whoever administers the peer,
or by an application. **The inbox never chooses to run anything.**

### §5.2 At-most-once is a service a peer may run

**Some deployments need it:** a payment, a one-time grant. Three candidate homes:

| home | for | against |
|---|---|---|
| (i) an option inside INBOX | it exists there today | it is the job §1 forbids the inbox |
| **(ii) its own small extension** ("admit once") | one job, separately implementable and testable, and it applies to carried requests however they arrived | one more extension |
| (iii) an operation property: a handler declares *"admit this operation once per request within its expiry"*, and the dispatcher enforces it | it puts the guarantee where the meaning is (the end-to-end argument) | it is a dispatch-layer hook, closer to the core |

Leaning: **(ii), designed so that (iii) is how a handler asks for it.**

**Whatever its home, it MUST state four things** that INBOX 5.10 does not:

1. a bound on its record count;
2. *refuse, never evict* at that bound, because evicting reopens replay;
3. what it does across a restart;
4. a conformance check that drives it.

### §5.3 The relay is transport

- **Mode F forwards the inner request unaltered at its last hop.**
- **Mode S holds entries for collection.**
- **Mode C, the circuit, carries an end-to-end session through the relay.** A peer that needs a live relayed request
  to run at most once gets it from the channel, because the request is then on its author's own session. This is
  the "strong end" of non-interactive freshness, which waited on a session that now exists.
- **The declaration says where a peer's mail is held** (the MX analogue), and nothing about execution.

### §5.4 The continuation's text, made consistent

- The header line about delivery resuming a suspended chain is corrected: **delivery advances; `resume` resumes.**
- The inbox marks its `advance` as a reactive trigger.
- §6.1's description of the handler's grant is reconciled with §3.7's.

These are independent of everything else here.

### §5.5 The sealed round trip

These are the steps no single specification composes today.

1. **The author seals the request** to the recipient's encryption key (ENCRYPTION peer mode). The request inside
   carries `audience` and `expires_at`.
2. **Any medium carries it:** a relay, a mailbox, a file.
3. **The recipient unseals it and presents the plaintext request to its dispatch**, which verifies it as a carried
   request.
4. **The response is signed by the recipient and sealed to the author's encryption key.** It is delivered by
   `deliver_to`, live if the author is reachable, or into the author's mail holder (Mode S) if not.

**Open:**

- which encryption key a peer publishes for this, and how it rotates (the ENCRYPTION key publication rules are the
  starting point);
- whether the response's seal needs a request-bound key, so a response cannot be replayed into a different
  exchange;
- the test vectors for each step.

## §6 Open questions

- **Q-1.** Is the local entry point of §4 (d) a core operation, or a statement that *"a request presented by any
  means is verified as carried"*? The second needs no new operation.
- **Q-2.** Does the admit-once service also record requests sent on their author's own session? The channel already
  prevents those from repeating, so recording them would only cost.
- **Q-3.** Should RELAY Mode C be specified before or with the extension companion? Without it, relayed live traffic
  has only the expiry bound.
- **Q-4.** Does any deployed flow depend on the inbox executing requests? None is specified outside INBOX and RELAY
  themselves.

## §7 Not decided here

- Whether the core adopts the carried-request rule. That is the core proposal's question.
- The extension text. That is the companion's, written from this exploration once the core question is ruled.
