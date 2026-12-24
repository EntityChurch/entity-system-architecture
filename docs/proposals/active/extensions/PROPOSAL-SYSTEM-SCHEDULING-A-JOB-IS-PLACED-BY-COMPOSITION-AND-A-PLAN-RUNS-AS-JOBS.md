# PROPOSAL — scheduling with no scheduler extension: a job is a `host/workload` `apply` placed by composition, and a plan runs as jobs

**Status:** DRAFT 1 — 2026-12-08. **Amendment 2 — 2026-12-13:** §3.1 item 2 reads the grant as WORKLOAD Amendment 6 does; *"a wildcard admits no kind"* and the consent reading are withdrawn. **Amendment 1 — 2026-12-09 (§10): S8 and SJ-8 are withdrawn; when a timed placement may dial is the requester host's.** **A prototype: build against it; refined by amendment.** It folds as text into the
homes under *Target* once two hosts have placed steps of one plan on each other's peers and §7 is driven at them.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension (a composition over extensions), with the plan executor's records at the applications tier.
**Proposes:** no new extension. ① the **job request** and **placement**, a composition with the requester's
obligations, as a section of the `host/workload` specification; ② the **plan executor** and what a plan run records, in
`APP-CONVENTION-BUILDS`; ③ the answer to `PROPOSAL-EXTENSION-PACKAGE` §11's *how a build is requested of a builder*.
**Target:** the specification
`PROPOSAL-SYSTEM-WORKLOAD-WHAT-A-PEER-HOSTS-A-DESCRIPTION-BY-HASH-AN-INSTANCE-UNDER-A-SUPERVISOR-AND-DEPLOYING-IS-REPLACING-IT`
folds into (owner `host/workload/`) · `APP-CONVENTION-BUILDS` (filed as `PROPOSAL-EXTENSION-PACKAGE`).
**Rests on:** `ENTITY-CORE-PROTOCOL` §3.2, §4.2a, §5–§6 · `EXTENSION-INBOX` §2.3, §3.3, §4.4, §4.5, §5 ·
`EXTENSION-CONTINUATION` §2.3, §3.5a · `EXTENSION-SUBSCRIPTION` §3.1 · `EXTENSION-REVISION` §4.4.4 · `EXTENSION-CLOCK`
§3.4 · `EXTENSION-ONCE` §4.3 · `PROPOSAL-SYSTEM-DEVICE` §4, §5, §7, §7a, §8 · `PROPOSAL-EXTENSION-PACKAGE` §2.4, §11,
§13-A3, §13-A4 · `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` §3, §4a · register `AD-7`, `AD-17`, `RT-23`, `XM-3`, `XM-4`.
**Depends on (each authoritative for its own rules):** **WORKLOAD** below is the `host/workload` draft above, DRAFT 1 ·
**VM** is `PROPOSAL-HOST-VM-A-VM-SPEC-IS-RUNNER-AGNOSTIC-A-RUNNER-TRANSLATES-IT-AND-A-VM-STACK-IS-A-SPEC-PLUS-A-COMMAND`
· **K-7** is in `PROPOSAL-A-PERSON-S-DEVICE-TELLS-ANOTHER-OF-THEIR-PEERS-WHAT-TO-KEEP-AND-READS-HOW-IT-IS-GOING` ·
**DX** is `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`.
**Configuration space:** adds none. The placement policy (§3.3) is the requester's own choice and has no wire form.
**State:** no new type, field, operation, capability, error code or wire shape. What a host must newly do is owed by
WORKLOAD and VM (§8).
**Term:** job request — an `apply` of a job description at a chosen peer, carrying where its result is delivered
**Term:** placement — choosing the peer a job request is sent to, by the requester, from facts that peer publishes
**Term:** plan executor — the requester that walks a plan's steps, turns each ready step into a job request, and
writes the plan run

---

## §0 The verdict

| id | rule | kind |
|---|---|---|
| **S1** | A job request is an EXECUTE of `host/workload` `apply` at the chosen peer, with `deliver_to` and `deliver_token`. Nothing new on the wire | composition |
| **S2** | A build request (`PROPOSAL-EXTENSION-PACKAGE` §11) **is** a job request whose description runs one plan step | composition |
| **S3** | A resend reuses the job's idempotency key under a new envelope; a retry is a new key, and so a new run `[MUST]` | requirement |
| **S4** | Placement is read `offered` → read capacity → choose by local policy → `apply` under a grant held there. **The reservation ledger has one writer, the hosting peer's admission** | composition + ruling |
| **S5** | A plan executor records every run it caused, and which run's output fed each dependent step `[MUST]` | requirement |
| **S6** | Which steps are ready, with which inputs, is pure: a compute program anyone can recompute. Placement is not, and is recorded | composition |
| **S7** | A failed run, a retry and a second placement for evidence are one act: another run, and none is discarded `[MUST NOT]`. No separate verify machinery | requirement |
| **S8** | A placement a timer starts establishes no connection, by default `[MUST]` | requirement |

**Named holes, not designed here:** a wake-at-a-time (§5) · a shared queue that workers claim from (§9 O4).

## §1 The ladder, walked before anything was designed

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0: every step rests on a part the substrate has, or it is a named hole.

| what scheduling needs | the operation it rests on | state |
|---|---|---|
| make another peer do work | an EXECUTE (core §3.2) of `host/workload` `apply` | drafted |
| what the work is | a description by hash with a **job** lifecycle: runs to completion, inputs by bundle name, a result | drafted |
| hear back later | `deliver_to` + `deliver_token`; `system/inbox` `receive` (INBOX §2.3, §4.5) | landed |
| which peers can run it | `offered` (DEVICE §7) naming the runner identity (VM §5; WORKLOAD §3.2) | drafted, for VMs |
| is there room | the capacity triple, exact fidelity (DEVICE §4, §5); the host's admission (WORKLOAD §4.1) | drafted |
| may I · will it | a grant admitting `apply` for the runner kind (WORKLOAD §4.2) · K-7 | drafted · not designed |
| wait for dependencies | `system/continuation/join` (CONTINUATION §2.3, §3.5a) | landed |
| not run twice | the job instance as its key's record (§2.3); `system/once` `execute` | drafted · landed |
| the logic · its record | a compute program (COMPUTE-PROGRAM §3, §4a) · the plan run (PACKAGE §13-A3) | drafted |
| start on a change | `system/subscription` `subscribe` on a revision head | landed |
| start at a time | — | ⛔ **hole** (§5) |
| workers pull from a queue | — | ⛔ **hole**, not needed to push (§9 O4) |

**Design happens at two holes, and neither is designed here.** The rest is composition (register `AD-7`), and
`RT-23`'s load-bearing difference from a control plane holds: `apply` is an operation **on** a peer **under a grant**,
and nothing pushes.

## §2 The job request (S1–S3)

### 2.1 S1 — an `apply` with a delivery address

```
EXECUTE host/workload  operation: "apply"           ; at the chosen peer, under the requester's grant there
  params:        { name, description: <hash>, lifecycle: "job",
                   bind: { inputs: { <input>: <bundle name> } }, timeout_ms, idempotency_key }   ; WORKLOAD §4.1
  deliver_to:    { uri: <a result path the requester owns> }                              ; core §3.11
  deliver_token: <hash>                                                                    ; INBOX §2.3
```

- **The acknowledgement and the result are two messages.** `apply` answers `202`; the supervisor delivers when the job
  ends, naming every run of that apply (WORKLOAD §4.2; INBOX §4.5). Without `deliver_to` the requester reads the
  instance (`get`), and must stay to do so.
- **Inputs travel by name, never by push.** The supervisor fetches each bound tree under the caller's authority
  (WORKLOAD §4.2), from any source that holds it. Outputs come back as bundle names, held by the host (WORKLOAD §3.3), and
  the requester fetches them the same way.
- **The `deliver_token` bounds how late a result can be.** It grants delivery to the result path only (INBOX §5); a
  delivery still queued when it expires is discarded (INBOX §4.4). Its lifetime covers the job plus delivery retry, and
  the requester revokes it when it abandons the run.

### 2.2 S2 — a build request is a job request

`PROPOSAL-EXTENSION-PACKAGE` §11 leaves *how a build is requested of a builder* unspecified. It is S1, with:

| job request part | for one plan step |
|---|---|
| `apply`'s `runner` | a VM runner by its record's hash (VM §5), or another runner `offered` names. Chosen per placement, so one step on N runners is one description and N runs (WORKLOAD §3.2) |
| the payload and its kind | a `virtual-machine-stack` whose command runs the step's request; the request's bytes and format (PACKAGE §2.2; WORKLOAD §4.6) arrive on one of its `in` mounts (VM §4, §6) |
| `bind.inputs` | every input the step names (PACKAGE §3), each by bundle name |
| the delivered result | the runs, each naming its outputs by bundle name. The host, which ran it, mints the `build-provenance` records, found from the outputs (WORKLOAD §4.6) |

**No operation is added to the build convention.** §11's second bullet (who signs a run inside a guest that holds no
key) stays PACKAGE's; VM §9 item 2 leans that the host signs.

### 2.3 S3 — a resend is not a retry `[MUST]`

Core §4.2a makes every resend a **new request**, under a new envelope `request_id`, so the envelope cannot say "the same
job". `apply`'s `idempotency_key` does: a repeated key starts nothing and answers what it caused, and a new key is a new
run, never answered from an old one (WORKLOAD §4.1).

- **A resend** (after a lost connection, a `503` before admission, no answer) sends the **same key** in a new envelope.
- **A retry** sends a **new key**: another run, recorded as one (S7). A retry on the same host may instead be the
  supervisor's own `restart: on-failure`, whose attempts are runs too.
- **[MUST]** A requester never reuses a key for a different description or different bindings.

**The instance, not `system/once`, is the job's record**: ONCE records admission, never outcome (ONCE §4.3), and the
instance holds the outcome. `system/once` `execute` around `apply` stays available (WORKLOAD §2).

## §3 Placement — a composition (S4)

### 3.1 Candidates

A peer **P** is a candidate for a job when all three hold:

1. **P can run it.** P's `offered` lists the runner identity the request names: for a VM, a runner accepting
   the spec's architecture, with the spec listed or `"any"` (VM §3, §5). P refuses a kind word with a different identity
   anyway (WORKLOAD §3.2), so this filter only saves a refused round trip. For a runner kind whose identity no document
   defines yet, a match is a match of names (register `AD-17`), and a requester that pins a runner **MUST NOT** place
   on it: it reads the downgrade rather than inheriting it (DEVICE §7a).
2. **The requester may ask.** It holds a grant on P admitting `apply` for that runner kind (WORKLOAD §4.2). The grant
   admits the kind as WORKLOAD 14.1 reads `allowances`: `payload_kinds` names it or holds `"*"`.
3. **P will carry it.** For one of a person's own peers, P has not withdrawn its declaration that it carries background
   work for the person (K-7). That declaration is not a platform fact and is not designed here.

### 3.2 Room, and who keeps the ledger

The requester reads P's capacity triple (DEVICE §4) under an exact-fidelity grant, since packing on a coarse value is
refused (DEVICE §5), and compares `available` less `reserved` with the description's `resources.reserve` (WORKLOAD §3.1). **That read is a
snapshot, and a hint** (DEVICE §8).

**Ruling — the reservation ledger has one writer, and it is the hosting peer's admission.** With no control plane,
several requesters place on one peer: a ledger per requester books the same memory twice, and a third party's ledger is
the control plane this design refuses. The one point every requester passes is P's supervisor admitting the `apply`, so
**that is where a reservation is made** (WORKLOAD §4.1), and `reserved` is P reporting its own ledger (DEVICE §4: *"this peer's
own scheduler"*). This refines `AD-7`'s *"the reservation ledger is the scheduler's state"*: the choice is the
requester's, the ledger is the host's.

**A capacity refusal (`insufficient_capacity`) is not a run.** Nothing ran, so it is evidence about nothing; the requester places elsewhere.

### 3.3 Choose — local policy `[MUST NOT be a protocol rule]`

Which candidate wins is the requester's policy: the fastest runner, the cheapest peer, an open session, spreading
across parties for evidence (§4.4). **Two requesters that choose differently disagree at no seam.** One input is not
optional to think about: **the host can read what it runs** (WORKLOAD §4.2), so a job placed on another party's
peer discloses its inputs to that party.

### 3.4 What is absent, on purpose

No quorum, no leader, no global queue, no overlay network, no configuration language as the interface
(`EXPLORATION-WORKLOADS-AND-THEIR-DISKS-AN-IMAGE-IS-CONTENT-AN-INSTANCE-OWNS-ITS-STATE-A-VOLUME-IS-A-FOLDER-AND-PLACEMENT-IS-A-COMPOSITION`
§4.2). **No placement record convention**: for a lone job the placement is the requester's own state, and for a plan it
is a field of the plan run (S5), which is the second reader `AD-7` waits for. A host MAY package the composition as its
own handler, as the pre-split design did (*the scheduler is just a handler*); it stays a host's surface, never a
protocol operation, and that design's one trusted run becomes N runs read as evidence (§4.4).

## §4 The plan executor (S5–S7)

### 4.1 The walk

1. **Start.** The executor declares the run: the plan by hash (PACKAGE §13-A3). This is a durable declaration with a
   withdrawal act, ending the run (DX §6.6).
2. **Ready.** A step is ready when every step it depends on has a run whose output the executor has chosen to feed it.
3. **Place.** Each ready step becomes a job request (§2.2), placed by §3.
4. **Receive.** Each result is delivered to a path under the run that names its job key, and stays there as a mailbox
   (INBOX §3.3). **Every delivery is a run and is recorded**, failed and late ones too (PACKAGE §13-A4 A4-1).
5. **Feed.** The executor chooses the run whose output feeds each dependent step and records the choice.
6. **End.** Every step has a chosen output, or the executor stops, and the run records where it stopped (§13-A3).

**The barrier is a join.** For a step with *k* dependencies, a `system/continuation/join` whose `expected` is those *k*
step names, one execution; the executor advances a slot (`system/continuation` `advance`) when it chooses the output
for it. Deliveries never go straight into a slot: a late result from a re-placed step would race its successor for the one
fill, and an inbox-delivered slot carries no round
(`PROPOSAL-A-JOIN-S-ROUND-STATE-HAS-A-DECLARED-SITE-AND-A-SLOT-DELIVERED-THROUGH-AN-INBOX-MUST-CARRY-ITS-ROUND`). Both
models of COMPUTE-PROGRAM §4a apply: **host-managed** (the walk in host code) and **continuation-managed** (the joins in
the tree, so the orchestration travels).

### 4.2 S5 — what the plan run records `[MUST]`

For every run the executor caused: the step · the hosting peer · the runner identity · the job key · the input bindings
by bundle name · the outcome, and the output when there is one · and, per dependent step, **which run's output fed it**.
The format is the plan-run format's introducer's (§13-A3); these are the facts it must be able to hold.

### 4.3 S6 — recomputable orchestration

*Which steps are ready, and with which bindings* is a pure function of the plan and the chosen outputs. So the decision
can be a compute program whose output port is the set of jobs due (COMPUTE-PROGRAM §3: effects are declared, never
performed), and a driver, the placement of §3, actuates it. **Anyone holding the plan and the plan run can evaluate the
same program (`system/compute` `eval`) and check that every job dispatched was due, with exactly those inputs.**
Placement is not recomputable (it reads live capacity and a policy), so the plan run records it as a fact.

### 4.4 S7 — a failure, a retry and a witness are one act

A failed run is a run (A4-1). A retry is a new job request with a new key: another run (S3). **Placing one step on N
runners or N parties is the same act N times**, and the runs are read under one key as A4-2 reads them: one output is
evidence of determinism as far as what varied reaches, two are evidence of non-determinism. **[MUST NOT]** An executor
drops, hides or overwrites a run because a later one succeeded or disagreed. Which output feeds downstream is the
executor's choice, recorded (S5); requiring agreement across parties before feeding is a policy it may hold. N runs
on one runner lineage repeat at that lineage, and say nothing more (PACKAGE §2.4).

### 4.5 Liveness

A lost result is bounded by its `deliver_token` (§2.1). The join's deadline (CONTINUATION §3.5a) reaps on traffic, not
on a timer. **The executor's reconciliation pass** (DX §6.6: idempotent, at start-up, after a change, on a connection event)
reads each outstanding run at its host (WORKLOAD `get`) and re-places one the host does not hold. It backs off on *no
run changed state*, never on *no result arrived* (DX §6.3.4a). A restarted executor resumes from its declaration.

## §5 Timed and triggered work (S8)

**On a change** — continuous integration. `system/subscription` `subscribe` on a revision's head path; each
notification starts a plan run for the plan the new head yields. Deriving that plan is the plan format's (§13-A3). A
merge advances the head through every intermediate version (REVISION §4.4.4); each is a real version, and building one,
some or all of them is policy.

**At a time** — ⛔ **a hole.** `EXTENSION-CLOCK` has no wake-at: `tick` subscribes to the latest tick and every waiter
wakes every tick (§3.4). `PROPOSAL-CLOCK-ADDRESSABLE-TICK-AND-DEADLINE` addresses a future tick as a path and is a draft.
Until it lands, a timed start is a tick subscription the requester filters, or a host's own timer.

**S8 `[MUST]` — a timer does not dial.** DX §6.0: *a pass that establishes outbound connections MUST NOT be
timer-driven by default.* A placement a timer starts dispatches marked `open_connection_only`
(`PROPOSAL-EXTENSION-NETWORK-A-DISPATCH-MARKED-OPEN-CONNECTION-ONLY-TAKES-RUNG-ONE-AND-NEVER-DIALS`), so it reaches only a
peer with a session already open, or the requester itself. A candidate that needs a dial waits for a connection event.
Its `503 no_open_connection` is **not a run**. A requester that dials on a timer declares it (DX §6.0).

## §6 Security

- **Authority never widens.** The requester acts under its grant on the host; a job holds no capability unless one is
  delegated at `apply` (WORKLOAD §4.2). A build job needs none: its inputs are content by name. A compute
  executor's pure part holds none; its dispatches run under the requester's capability.
- **The host reads what it runs**: a placement on another party discloses the inputs (§3.3).
- **A result is a claim, not authority** (register `XM-4`). An output fed downstream carries its host's trust into every
  later step. S5 makes that chain auditable, and agreement across independent parties (§4.4) is the defence.
- **`deliver_token`**: scoped to the result path, bounded by expiry, revoked on abandon (§2.1; INBOX §6.2 on replay).
- **The capacity read is a fingerprinting surface** (DEVICE §5): the exact-fidelity grant is held only where the
  requester may place.
- **Amplification**: N placements times retries land on hosts; their admission (§3.2) caps it. **Storms**: S8.

## §7 Conformance — requirements a check set must meet

*Authored; not yet exercised.* Each needs two hosts, a requester and a host, of different implementations.

| id | requirement |
|---|---|
| **SJ-1** | A job placed by a requester of one implementation on a host of another is answered `202`, and its result reaches the requester's path once, when the job ends |
| **SJ-2** | A resend (same key, new envelope) starts no second run and yields the first run's result; a new key starts a second run |
| **SJ-3** | An `apply` whose `resources.reserve` exceeds `available` less `reserved` is refused before anything runs, and leaves no run record |
| **SJ-4** | Two requesters placing concurrently on one host cannot together reserve more than it has |
| **SJ-5** | A step with *k* dependencies is dispatched only after all *k* have a chosen output; a failed dependency never dispatches it |
| **SJ-6** | Re-evaluating the executor's decision from the plan and the plan run yields exactly the jobs dispatched, with their bindings |
| **SJ-7** | A step placed N times yields N run records; a late result after a re-placement is recorded and does not replace the output already fed |
| **SJ-8** | A timer-started placement on a peer with no open session fails `503 no_open_connection`, dials nothing, and records no run |
| **SJ-9** | A placement never binds on a `fidelity: coarse` capacity value, nor on a name-only `offered` match when the requester pins a runner identity |

## §8 What this needs from the drafts beside it

**From WORKLOAD DRAFT 1 — met, and relied on:** the job result delivered when the job ends, naming every run (§4.2) ·
`idempotency_key`, named apart from the envelope's `request_id` so a resend is not a second run (§4.1) · admission
reserves `resources.reserve`, counts it in `reserved` and refuses `insufficient_capacity` before any run record (§4.1)
· admission by runner identity (§3.2) · `stop` ends a run with `ended_by: "caller"` · the host mints the build records
(§4.6). **Open there and needed here:** the units of `reserve` (§7 item 8), without which SJ-3 and SJ-4 cannot compare.

**From VM.** Already there: the runner record's hash in `offered` and in `environment.runner` (§5), one value for
admission and provenance. **Open:** what a nested runtime is `offered` as (§9 item 4 there; a peer inside a guest has
its own `host/`); lean: a runtime inside a guest is offered by a peer in that guest, if one runs there, and otherwise is not a
placement target.

**From the plan-run format (PACKAGE §13-A3):** S5's facts. **From K-7:** the background-work declaration (§3.1).

## §9 Open questions

- **O1 — order and fairness inside one host** (register `XM-3`). Which admitted job runs first when more are admitted
  than run at once. Lean: refusing is the floor, a queue is the host's choice and visible as `pending`.
  `PROPOSAL-COMPUTE-BUDGET-PREEMPTION` covers fairness inside compute only.
- **O2 — supervision trees** (`XM-3`). The executor re-placing a lost step is one level of supervision. Links,
  monitors and fate-sharing between jobs are not proposed.
- **O3 — remote evaluation** (`XM-4`). A pure compute step placed on N peers is S1, and agreement is a hash
  comparison. Who pays the evaluator's budget stays open there.
- **O4 — a shared queue that workers claim from.** The pull model: idle builders claim steps from a queue the requester
  holds. Its shape would be a claim record written by a conditional put with an expiry, a lease, and the record a
  convention. Not designed until a second host needs it.
- **O5 — where an in-progress run lives.** §13-A3 names a run by the hash of its bytes, so a run still in progress has
  no home there. Lean: the executor's own state until it ends, then the record.
- **O6 — wake at a time** (§5), on `PROPOSAL-CLOCK-ADDRESSABLE-TICK-AND-DEADLINE`.
- **O7 — the placement record as a convention**, when a fleet view outside a plan must read where jobs run (`AD-7`).

---

## §10 Amendment 1 — 2026-12-09: S8 is withdrawn

> **S8 `[MUST]` and row SJ-8 are withdrawn.** Whether a placement a timer starts may open a connection to reach its
> candidate is the requester host's choice. The mark S8 dispatched under is removed from the core (0.8.4.15) and from
> `EXTENSION-NETWORK` (1.26), and the data exchange rule it applied is withdrawn (that proposal's §21).

**Why.** A candidate host cannot tell whether a placement it receives was started by a timer, so S8 constrained only
the requester's own scheduling, which is the requester's.
