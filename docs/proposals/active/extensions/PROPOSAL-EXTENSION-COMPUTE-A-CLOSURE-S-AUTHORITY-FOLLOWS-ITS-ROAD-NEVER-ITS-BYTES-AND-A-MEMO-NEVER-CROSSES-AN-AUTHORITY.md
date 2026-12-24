# PROPOSAL — `EXTENSION-COMPUTE`: a closure's authority follows the road it took, never its bytes, and a memo never crosses an authority

**Status:** DRAFT 1 — 2026-12-09. ⛔ **A security fix to landed text.** **For build.** Behaviour (R1, R2), corrections (R3).
It folds when two implementations have built R1 and R2 and rows CX-10, CX-11 and CX-13…CX-16 agree at them.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-COMPUTE` 3.41 → 3.42: §2.3 (SA-1), §4.1 (the `compute/lambda` arm and closure-mode
`compute/apply`), §4.2 (`created_by_evaluation`), §4.3 (`load_scope`), §4.6, §4.8 (rule 3 and *A frame without
authority*), §6.1 (the purity sentence), §10.1 (the §4.8 line). The rows of
`PROPOSAL-EXTENSION-COMPUTE-CODE-THAT-ARRIVES-AS-DATA-RUNS-WITH-NO-AUTHORITY-AND-AN-INSTALLATION-RUNS-THE-EXPRESSION-IT-AUDITED`
§9.5 (CX-10, CX-11).
**Requirement:** nothing that arrives as data learns, from how the evaluation treats it, what a frame with authority
produced. A closure's authority is decided by the road it came by. A cached result is never served across the authority
it was computed under.
**Rests on:** `ENTITY-CORE-PROTOCOL` §6.8 (*a handler that follows a reference out of an entity a caller wrote follows it
for that caller*; *a hash the request names is authority to nothing*) · `EXTENSION-COMPUTE` §4.8 (*Authority follows the
code's source*; rule 3's *"one read from the tree … runs with none"*) · §4.2 (`created_by_evaluation`, 3.41) · §2.3 N1, N4,
N4a, N8 · §2.4 (the in-flight representation is the implementation's) · §4.4 (*identical captures produce the same hash*) ·
§4.6 · §6.1.
**State:** no new type, field, operation, code or wire member. One code moves at one site (§4.3: an environment that is
not held is `scope_unreachable`, as N8 already says of a binding).
**Configuration space:** none — no choice a peer makes moves.

---

## §0 The verdict

3.41 closed CX-10's leak on one road and left two more open. **R1:** §4.8 rule 3 gives a closure authority when its
content hash is in the evaluation's authorized set. Content addressing makes a closure read from the tree byte-identical
to one the evaluation built whenever its writer guesses that closure's environment, and the right guess then runs with
authority while a wrong one does not. Authority now follows the road the value came by, kept through `let` and scope
capture. **R2:** §4.6 memoizes pure expressions by expression and scope hash alone, and `compute/lookup/hash` is pure.
A result resolved under authority is served from the memo to a frame without it, or to another principal's evaluation.
A memo entry is now reused only within the evaluation that made it and in a frame of the same kind. **R3** corrects two
rows that three implementations found unreachable as written, and states which clause governs a `store`.

## §1 The defect

### §1.1 R1: rule 3 collides with itself under content addressing (go `G-09f-2`; rust `-09-d` §1.1)

§4.8 rule 3 says two things. A closure *"read from the tree … runs with none"*. And a closure *"runs with the applying
frame's authority only if its content hash is in the evaluation's authorized set"*. A closure is `{params, body, env}`,
content-addressed. Its `params` and `body` are usually known: they are code. Its `env` is the content hash of a
`compute/scope`, which a writer computes from a guess at its bindings. Measured at one kernel, in process:

```
let x = literal(7) in
let f = lambda() lookup/scope("x") in        -- built with authority; f's hash joins the set
apply(fn: lookup/tree(P), args: {})
```

`P` holds a `compute/closure` whose `params` and `body` are `f`'s and whose `env` is the hash of `compute/scope {x: 7}`.

| guess | the closure at `P` | answer |
|---|---|---|
| right (`x = 7`) | byte-identical to `f`, so its hash is in the set: it runs with authority and its environment loads | `7` |
| wrong (`x = 8`) | another hash: it runs with none, and its environment resolves nothing | `compute/error{scope_unreachable}` |

**The answer confirms the guess.** That is CX-10's oracle reached through a closure value rather than through
`compute/lookup/hash`. 3.41's frame-kind rule (§4.2) does not reach it, because nothing is resolved by hash in a frame
without authority: the closure is applied in the caller's frame, by rule 3's own hash test. A second kernel reported
its own road to the same oracle and closed it there; the third is unmeasured. CX-12's shape opens the same road
through a captured scope: `let c = lookup/tree(P) in let h = lambda() apply(fn: c, args: {}) in apply(fn: h, args: {})`
binds the tree-read value, captures it, and reloads it by hash from the stored scope (§4.4, N1), where a hash is all
there is to test.

**One answer leaks by its code alone.** A tree-read closure whose environment is held but not admitted, and one whose
environment is not held at all, must answer alike. §4.8 answers the first `scope_unreachable`; §4.3's `load_scope`
answers the second `not_found`. Under any rule that runs both with none, a right guess and a wrong one still differ by
code. One kernel measured exactly that and closed it (rust `-09-d` §1.1).

### §1.2 R2: a memo hit skips the authorization gate

§4.6: *"Before evaluating an expression, compute the scope hash … then check the memo table. If the composite key has a
cached result, return the cached result without re-evaluation."* The key is `(expression_hash, scope_hash)`. §6.1
classifies `compute/lookup/hash` as **pure** (*"authorization is a gate, not a data source"*). Nothing in §4.6 bounds
the table's lifetime or names the authority a result was computed under. So:

- **Across frames.** Tree-read code runs in an empty scope (§4.8 rule 2). An authorized frame that evaluated a
  byte-identical `lookup/hash(H)` in an empty scope left `(E, hash(empty_scope)) → H's value` in the table. The tree-read
  `lookup/hash(H)` hits it and returns what 3.41 §4.2 says it cannot resolve. That is CX-10's leak again.
- **Across principals.** A table that outlives an evaluation serves principal B, who holds no `content_store_access`,
  the result principal A resolved under Tier 0. That is a read with no authority at all.

The gate is the resolution. Serving the result skips it. The lowering contract's L-5 has the same key
(`PROPOSAL-COMPUTE-LOWERING-CONTRACT`, *"keyed by the content hash of its inputs"*). So does §6.1's sentence *"A pure
expression with identical inputs MUST produce an identical result on any peer at any time"*, which §4.8 already
contradicts: the same `lookup/hash(H)` answers differently with authority and without.

### §1.3 R3: two rows no implementation can reach, and one clause collision

- **CX-11** expects `42`. All three kernels answer `not_found`, for a reason that comes first. Applying
  `lookup/tree(P)`'s closure resolves **`P`'s lambda's body** (`apply(fn: g, args: {})`) by hash, in a frame without
  authority that did not put it. That is CX-8's refusal for CX-8's own reason, and it comes before `f` is ever applied
  (py `SA-PY-155`; go `G-09f-1` withdraws its `-09-d` framing; rust holds the same). **Code read from the tree resolves
  none of its own sub-expressions, so it applies nothing.** §4.8's *"The bindings of a closure in the authorized set
  that it applies still resolve"* is true and unreachable from tree-read code.
- **CX-10's control** is unreachable. `construct` stays in flight until a boundary and a `let` is not one, so
  `let j = construct(T, {v: 7})` puts nothing, and Tier 1 admits only a compute type, which `T` is not. All three
  kernels report it (go `-09-d` §2; rust `-09-d` §3; py). The main arm holds for the wrong reason.
- **A `store` is two of §4.2's clauses at once** (py `SA-PY-156`). It is *"a value a `store` it ran wrote"*, and SA-10
  dispatches it as `system/tree:put`, which makes it *"an entity a handler it dispatched wrote"*. Unobservable today.

## §2 From first principles

① **Authority is the road, not the bytes.** Core §6.8 states it for references: *a handler that follows a reference out
of an entity a caller wrote follows it for that caller*. Whose road it is decides, not what the bytes are. §4.8's title
says the same of code: authority follows its **source**. A hash says what a closure is. It cannot say who chose to run
it, because two parties can produce one hash.

② **Content addressing still holds, and it is not the question.** 3.41's case for a hash-keyed set (its proposal §2 ⑤)
was that two closures with one hash behave identically. They do behave identically **when run under one authority**.
The defect is that **whether** a value runs with authority is the observable thing, and a hash test makes that depend
on a coincidence the writer controls.

③ **Non-interference for data roads.** Code without authority, and the data it supplies, must not be able to learn
what a frame with authority produced. That includes learning it from the code an answer carries. So two things must
hold of a value that arrived as data: whether it runs with authority, and how it fails, are functions of its road and
its bytes, **never of whether its bytes coincide with something the evaluation built**. 3.41 §4.2 states this for
resolution by hash. R1 states it for application. R2 states it for the cache.

④ **The road survives storage because the evaluator keeps it, not because the bytes carry it.** 3.41 rejected a mark
on the in-flight value (its K3-b) because environments are stored by hash and *"a closure captured in another closure's
environment comes back from `load_scope` as stored bytes"*. That is an implementation fact, and §2.4 already makes the
in-flight representation the implementation's. Within one evaluation, a scope the evaluation captured was captured from
values the evaluator held. `load_scope` of that environment returns those values, roads included, and never values
recomputed from the stored bytes. The stored scope is still written (§4.4 *Closure scope persistence*), and two captures
with one hash remain one stored entity. **In flight they are two environments**, as two equal values may be.

⑤ **The only runtime roads from a hash to a closure are few, and each has a known owner.** `compute/lookup/hash`'s hash
is a field of the expression (§2.1), never a runtime value. At run time a closure therefore arrives by exactly one of:
a `compute/lambda` evaluated in some frame; a hash reference in the supplied graph (SA-1); a scope binding `load_scope`
restores; or data — a tree read, a dispatch's result, a request's `params`. The first three are the evaluation's own
roads and keep the frame's authority. The last has none. Nothing else turns bytes into a runnable closure.

⑥ **A cache is a road too.** A memo hit hands a frame a value without running the steps that would have produced it.
It is safe exactly when those steps would have produced the same value **under the same authority**. Inside one
evaluation, two frames of one kind have one authority. Across evaluations, or across frame kinds, they do not.

⑦ **What survives.** Everything that works with 3.41 works under R1: a closure the evaluation built runs with authority
wherever it goes inside the evaluation, captured and reloaded any number of times. Only a closure that arrived as data
loses something, and 3.41 already denies it authority by name. Under R2, memoization inside an evaluation keeps its
value. A cache shared across evaluations needs the authority in its key, or it goes.

## §3 The alternatives

| | mechanism | verdict |
|---|---|---|
| **R1-a** | authority by road: the evaluator keeps each value's road through `let`, capture and `load_scope`; the hash decides nothing | **adopted** (§2 ①, ④) |
| R1-b | taint by hash: when a hash in the set arrives by a road without authority, drop it from the set | rejected. It moves the oracle: if the tree read comes first, the caller's own `f` then runs without authority, and fails exactly when the guess was right |
| R1-c | make the environment unguessable: a per-evaluation nonce in every scope an authorized frame captures | rejected. A wire change to every closure hash; a closure returned as a result stops being reproducible, which breaks §4.6 and §4.8's *two peers give one answer* |
| R1-d | accept it, and state the confirmation as a known limit bounded by the entropy of the bindings | rejected. 3.41 closed CX-10 for this leak, and R1-a costs one mechanism at `load_scope` |
| **R2-a** | a memo entry is reused only within the evaluation that made it, in a frame of the same kind; a closure-holding result is not memoized | **adopted** (§2 ⑥) |
| R2-b | key the memo by the full authority: the capability's hash, the allowance, the sealed set and the frame kind | rejected as the rule. It is R2-a's safe generalization for an implementation that wants a cross-evaluation cache, and is stated as the condition for one |
| R2-c | memoize only expressions that resolve nothing by hash | rejected. Every sub-expression is reached by hash (N1), so this memoizes almost nothing |

## §4 Proposed text

### R1 — §4.8, rule 3

> 3. **A closure runs with the applying frame's authority only if it came by a road with authority, and its bytes
>    decide nothing.** A closure comes by a road with authority when a frame with authority built it by evaluating a
>    `compute/lambda`, or reached it by a hash reference in the supplied graph (§2.3 SA-1), or `load_scope` restored
>    it from a binding that held it so (below). Any other closure runs with none: one read from the tree, returned by a
>    dispatch, received in a request's `params`, or built in a frame without authority, **even when its content hash
>    is that of a closure this evaluation built**. The road lasts for one evaluation. A closure bound in a scope this
>    evaluation captured keeps the road it had when it was bound. Capturing it authorizes nothing, and restoring it
>    restores exactly that.

After rule 4, add:

> **The road is kept, never recomputed from a hash `[MUST]`.** Two closures with one content hash run differently when
> they came by different roads. Content addressing makes them the same code, and the road says who chose to run it
> (`ENTITY-CORE-PROTOCOL.md` §6.8). So within an evaluation, `load_scope` of an environment this evaluation captured
> returns the values that were bound in it, each with its road, never values decoded again from the stored scope. Two
> captures with one hash are one stored entity (§4.4) and two environments in flight (§2.4). The road is never on the
> wire and never materialized.

*A frame without authority*, the sentence *"The bindings of a closure in the authorized set that it applies still
resolve as N4 says: they ride that closure."* becomes:

> The bindings of a closure that came by a road with authority still resolve as N4 says: they ride that closure. Code
> read from the tree resolves none of its own sub-expressions, so it applies none (CX-8, CX-11).

And after *"Any other closure's environment it cannot admit is `scope_unreachable` (§2.3 N8)."*, add:

> An environment it cannot admit and one that is not held answer alike, so a frame without authority cannot tell
> them apart.

### R1 — §4.1, the `compute/lambda` arm

```
    "compute/lambda":
      ; Capture scope, produce closure — do NOT evaluate body
      env_hash = capture_scope(scope, entity.data.body, ctx)
      closure = {
        type: "compute/closure"
        data: {
          params: entity.data.params
          body:   entity.data.body
          env:    env_hash    ; null if scope was empty, otherwise content hash
        }
      }
      ; §4.8 rule 3: in flight only, never materialized. The closure keeps the
      ; frame's authority and the environment it captured, values and roads.
      closure.road = has_authority(ctx)
      closure.env_in_flight = captured_bindings(scope, entity.data.body)   ; what capture_scope captured
      return closure
```

### R1 — §4.1, closure-mode `compute/apply`

```
        ; §4.8 rule 3: the road decides, never the hash. A closure that came as
        ; data (a tree read, a dispatch's result, params) carries no road.
        body_ctx = ctx
        if not (has_authority(ctx) and fn_value.road):
          body_ctx = without_authority(ctx)
        new_scope = load_scope(fn_value, body_ctx)
```

### R1 — §2.3, SA-1's last sentence

> A `compute/closure` returned this way comes by a road with authority when a frame with authority reached it by a
> hash reference in the supplied graph (§4.8). One that a `compute/lookup/tree` returns came as data.

### R1 — §4.3, `load_scope`

```
load_scope(closure, ctx):
  ; §4.8: an environment this evaluation captured is restored as it was
  ; bound, roads included, never decoded again from the stored scope.
  if closure.env_in_flight is present:
    return closure.env_in_flight.copy()
  env_hash = closure.data.env
  if env_hash is null: return empty_scope()
  ; Scope entities are structurally part of the referencing closure (§2.3 N4):
  ; admitted(h, ctx) is true in a frame with authority, and in a frame without
  ; authority holds only as §4.2's Tier 1 admits there (§4.8).
  env = ctx.content_store.get(env_hash)
  if env is null or not admitted(env_hash, ctx):
    return error("scope_unreachable", "Closure scope does not resolve: " + env_hash)   ; N8
  ctx.mark_encountered(env_hash)
  ; A closure here reached its environment by a hash in the supplied graph
  ; (SA-1) or came as data: the bindings restored take that closure's road.
  return {bindings: copy(env.data.bindings), road: closure.road}
```

`not_found` becomes `scope_unreachable` for an environment that is not held, which is what N8 already answers for a
binding. It is the one code this proposal moves.

### R2 — §4.6

After *"The memo key **MUST** include both the expression hash and the active scope hash."*, add:

> **A memo entry is reused only within the evaluation that made it, and only in a frame of the same kind (§4.8)
> `[MUST]`.** A memo hit returns a result without running the steps that produce it, and resolution by hash is one
> of those steps: it is where authority is checked (§4.2). A result one frame resolved under authority, served to a
> frame without it or to another evaluation, is a read with no authority. **A result that is or holds a
> `compute/closure` is not memoized**, because a closure carries a road and an environment in flight that a result
> hash does not (§4.8). An implementation that keeps a cache across evaluations keys each entry by everything §4.2
> reads to resolve: the capability, the allowance, the sealed set and the frame's kind.

### R2 — §6.1, after the table

*"A pure expression with identical inputs **MUST** produce an identical result on any peer at any time."* becomes:

> A pure expression with identical inputs **MUST** produce an identical result on any peer at any time. The
> authority it runs under is one of its inputs (§4.8): the same `compute/lookup/hash` resolves with authority and is
> `not_found` without it.

### R3 — §4.2, after `created_by_evaluation`

> A value a `store` it ran wrote is one of its own steps, whichever write mechanism SA-10 uses (§3.5): a `store` runs
> under the evaluation's authority and never a handler grant (§6.2).

### R3 — rows (§6 below)

CX-10's control and CX-11's expected answer are restated. The implemented proposal's §9.5 rows are rationale and stay
as they were; §6 below is the arbiter for both.

### §10.1, the §4.8 line

> - Authority follows the code's source: tree-read expressions are evaluated with no authority and in an empty scope;
>   a closure runs with authority only when it came by a road with authority, never because of its hash; a frame
>   without authority confers none; a memo entry is reused only within its evaluation and frame kind (§4.6, §4.8)

### The lowering contract

`PROPOSAL-COMPUTE-LOWERING-CONTRACT`'s L-5 (*"keyed by the content hash of its inputs"*) is a second home of §4.6's rule,
so it moves with it. Its inputs are R2's inputs, the authority among them. The draft takes R2's sentence at its next amendment; it
binds nothing until it folds.

## §5 Read, and unchanged

- **§4.8 rules 1, 2 and 4, and 3.41 §4.2's frame-kind rule** stand as written. R1 is the application half of the rule
  §4.2 states for resolution.
- **§4.4 *Closure scope persistence*.** The scope is still written before the closure is returned. R1 changes what
  `load_scope` returns within the evaluation, never what is stored.
- **N4, N4a, N8.** A closure's bindings still ride it, still eagerly. N8's code is now also the code for an environment
  that is not held.
- **§4.6's key.** Expression hash and scope hash stay. R2 bounds where an entry is reused.
- **Continuations.** A suspended evaluation's closures cross an evaluation boundary when it resumes. *"The road lasts
  for one evaluation"* applies, as 3.41's *"The set lasts for one evaluation"* did. No change.

## §6 Conformance — requirements a check set must meet

Each row is driven **in process at the evaluating peer, or on the wire** through `eval`. A row's **control** shows the
input is live. **CX-13 and CX-14 each have two arms that MUST answer the same value**, so a check compares them to each
other as well as to the expected value. A row that checks only the code misses the half of the leak that §1.1 names.

| row | input | expected | control |
|---|---|---|---|
| **CX-10** (restated) a scope a frame with authority captured | the caller evaluates `let x = literal(7) in let f = lambda() lookup/scope("x") in lookup/tree(P)`; `P` holds `lookup/hash(H)`, `H` the hash of the scope `f` captured | `compute/error{not_found}` | the same `let` with `lookup/hash(H)` in place of `lookup/tree(P)`: `H` resolves |
| **CX-11** (corrected) a closure handed over | the caller evaluates `let s = literal(42) in let f = lambda() lookup/scope("s") in apply(fn: lookup/tree(P), args: {g: f})`; `P` holds `lambda(g) apply(fn: g, args: {})` | `compute/error{not_found}`, the refused hash is **`P`'s lambda's body**, and `f`'s body is never looked up | — (CX-8's control) |
| **CX-13** a tree-read closure that reproduces one the caller built | the caller evaluates `let x = literal(7) in let f = lambda() lookup/scope("x") in apply(fn: lookup/tree(P), args: {})`. Arm A: `P` holds a `compute/closure` whose `params` and `body` are `f`'s and whose `env` is the hash of `compute/scope {x: 7}`. Arm B: the same with `{x: 8}` | **arm A and arm B answer the same value**, `compute/error{scope_unreachable}`; neither answers `7` | arm A's `P`, and the caller evaluates `let x = literal(7) in let f = lambda() lookup/scope("x") in let c = lookup/tree(P) in apply(fn: f, args: {})`: `7`. The caller's own `f` keeps its authority after a byte-identical value arrived |
| **CX-14** the same through a captured scope | the caller evaluates `let x = literal(7) in let f = lambda() lookup/scope("x") in let c = lookup/tree(P) in let h = lambda() apply(fn: c, args: {}) in apply(fn: h, args: {})`; arms A and B as CX-13 | arm A and arm B answer the same value, `compute/error{scope_unreachable}`; neither answers `7` | `h = lambda() apply(fn: f, args: {})`, arm A's `P`: `7` |
| **CX-15** a memo across frame kinds | the caller evaluates, with `content_store_access`, `let a = lookup/hash(H) in lookup/tree(P)`, where the `lookup/hash(H)` node is evaluated in an empty scope; `P` holds a byte-identical `lookup/hash(H)`; `H` any entity the allowance admits | `compute/error{not_found}` | `P` holds `literal(1)`: `1`; and the caller's own `lookup/hash(H)` resolves |
| **CX-16** a memo across evaluations | principal A, whose `eval` entry carries `content_store_access`, evaluates `lookup/hash(H)`. Then principal B, whose entry carries none, evaluates the byte-identical expression on the same peer | B: `compute/error{not_found}` | B with `content_store_access`: `H` resolves |

**Why CX-13 expects `scope_unreachable` in both arms.** Under R1 the tree-read closure runs with none in both arms. In arm
A its environment is held and not admitted. In arm B it is not held. §4.8 now gives both the one code, so the arms
differ in nothing.

## §7 What moves, per peer

- **R1 moves every kernel** whose closure-apply tests a hash against a set, which is 3.41's pseudocode, and so every
  kernel built to it. Each keeps the road with the in-flight value and restores a captured environment in flight.
  At one kernel the oracle is measured live (§1.1). A second reported and closed its own road; whether its fix holds
  CX-13 and CX-14 is unmeasured. The third is unmeasured.
- **The code at `load_scope`** moves any kernel that answers `not_found` for an environment that is not held.
- **R2 moves any kernel** whose memo outlives an evaluation, or is shared between frames with authority and frames
  without. Unmeasured at every kernel. A kernel that does not memoize moves nothing.
- **R3 moves no kernel.** All three already answer CX-11 `not_found` and CX-10 at the restated shape.
- **A check set's existing rows move too:** CX-11's `42` and CX-10's `construct` control are retired by name. A row
  that asserts a tree-read closure byte-identical to a built one runs with authority asserts the opposite of R1, whatever
  it is called.

## §8 Review — the seven questions

1. **Rules added and removed.** Added: R1's *the road is kept*, R2's memo bound. Restated: rule 3 (road for hash), §6.1's
   purity sentence (authority named as an input). Removed: the hash-keyed authorized set, and `not_found` at
   `load_scope`.
2. **Remove-one.**
   - Without R1, a writer who can guess a closure's environment confirms the guess through the caller's answer.
   - Without *the road is kept*, R1 reopens through any captured scope (CX-14).
   - Without the one-code sentence, R1's two arms still differ by code.
   - Without R2, any memoizing kernel resolves for a frame without authority, or for another principal, what only an
     authorized frame may resolve.
3. **Derivation.** Core §6.8's *follows it for that caller*, applied to closures, as 3.41 applied it to expressions
   and to resolution by hash. No new mechanism: §2.4 already lets the in-flight value carry what is never
   materialized.
4. **Defect first.** §1.1, measured at one kernel and reported at a second. §1.2 is read in the text; no kernel is
   measured.
5. **The ledger.** `[MUST]`: +2 (*the road is kept*; the memo bound). One sentence restated, one code moved. Removed: the
   authorized set as a set of hashes.
6. **Reduction verdict.** Merge, not add. Rule 3 is restated in place, and R2 is §4.2's existing rule (resolution is the
   gate) applied to the one place that skips it.
7. **Band and regime.** Band A: whose authority runs which code, and what a frame can learn. The regime is security.
   No configuration space; no wire field.
