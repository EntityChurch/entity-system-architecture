# PROPOSAL — `EXTENSION-COMPUTE`: code that arrives as data runs with no authority, and an installation runs the expression it audited

**Status:** **IMPLEMENTED — folded at `EXTENSION-COMPUTE` 3.41 (2026-12-09; §10), with Amendment 1.** Was: DRAFT 1 — 2026-12-08. ⛔ **A security fix to landed text.** **For build.** Behaviour (K1–K3), guidance (G).
**Amendment 1 — 2026-12-09** (§9): the shapes the rule retires, named in place of rows; what *created by this
evaluation* is, in a frame with authority and in one without; a capture authorizes nothing; no content-store tier at
entity-native dispatch.
It folds when two implementations have built K1–K3 and rows CX-1…CX-9 agree at them, together with the core companion
`PROPOSAL-POST-0.8.4-J-AN-ENTITY-NATIVE-HANDLER-RUNS-THE-EXPRESSION-REGISTER-RECORDED`, which closes the same defect
at entity-native dispatch.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-COMPUTE` 3.40 → 3.41: §1.1, §2.1 (`compute/lookup/tree`, the subgraph layout), §2.3 (SA-1),
§2.5, §3.3 (*Subgraph boundary*), §4.1 (`evaluate`, the `compute/lookup/tree`, `compute/apply` closure-mode and
`compute/lambda` arms), a new §4.8, §6.2, §7.1, §7.2, §9.1, §10.1. `SDK-OPERATIONS` §11.3's comparison table;
`SDK-EXTENSION-OPERATIONS`' `ApplyClosure` and `LowerRecurse` lines. `GUIDE-COMPUTE` §3.4, §8.2, §9.2–§9.4;
`GUIDE-COMPUTE-PROGRAMMING` §6.4 and the TCO note; `GUIDE-CORE-COMPUTATIONAL-ARCHITECTURE`'s loops line;
`GUIDE-SDK-PATTERNS`' hot-swap lines.
**Requirement:** a principal's authority runs only code that principal supplied or installed. Code that arrives as
data — bound at a path an evaluation reads, or a closure the evaluation did not build from its own code — runs with
none of the reader's authority.
**Rests on:** `ENTITY-CORE-PROTOCOL` §6.8 (*A hash a principal placed is never made a peer's own act by being
followed later under a handler's grant: a handler that follows a reference out of an entity a caller wrote follows it
for that caller*; *A hash the request names is authority to nothing*; *No silent escalation*) · §6.1 (an
entity-native handler's grant is *"the only evidence that the code came through `register`"*) · `EXTENSION-COMPUTE`
§3.3 (*Subgraph boundary*: the grant covers the graph reachable from the root **by hash reference**), §2.5
(`root_expression`, the hash install audited, and its retention), §4.2 (Tier 1, v3.39: what an evaluation admits),
§6.2 (operations whose target *"is determined by caller-supplied expression data"*), §7.2 (the re-evaluation verifies
the authority it runs under, v3.40).
**State:** one new error-value code (`root_expression_changed`). No new type, field, operation or wire member.
**Configuration space:** none — no choice a peer makes moves.

---

## §0 The verdict

| id | change | home | what moves at a peer | kind |
|---|---|---|---|---|
| **K1** | **An installation runs the expression install audited.** A re-evaluation runs `root_expression`; a binding at the root path with any other hash is not run: the result path receives `root_expression_changed` and the subgraph freezes. The root path is a dependency of its own subgraph, so the freeze follows the rebinding. Re-installation is the act that runs a new expression | §7.1, §7.2, §2.5, §9.1 | `re_evaluate` and the index rebuild read the recorded hash, not the current binding; one dependency per subgraph; one code | behaviour |
| **K2** | **An expression reached through `compute/lookup/tree` is evaluated with no authority and in an empty scope.** It holds no capability, no allowance and no sealed set, and admits by Tier 1 only what this evaluation created | §4.1, new §4.8, §2.1 | the `lookup/tree` arm's tail call carries a context without authority and an empty scope | behaviour |
| **K3** | **A closure runs with authority only if this evaluation built it from code that runs with authority.** Authority is decided by the closure's content hash against the set of closures the evaluation built, or reached by hash, in a frame with authority. Any other closure — read from the tree, returned by a dispatch, received in a request — runs with none. Inside code without authority, authority is not regained | §4.1 (`compute/apply` closure mode, `compute/lambda`), §4.8, §2.3 | the evaluation keeps one set of closure hashes; closure application reads it | behaviour |
| **G** | The guides stop teaching tree self-reference, path-reached helpers and hot-swap. They teach recursion by self-application, helpers by hash, a cell reading another cell's result path, and re-install / re-register | the guides and SDK lines in **Target** | nothing at a kernel. An SDK that lowers recursion through a tree path moves to self-application | guidance |

**Explicit `eval`'s root is unchanged.** The caller names the expression it evaluates, and that is the caller's
choice of code (§2 ③). What changes on the explicit road is everything that root reaches *through the tree* (K2, K3).

---

## §1 The defect

`EXTENSION-COMPUTE` 3.40 runs code under authority that the code's writer does not hold. There are three roads, each
in landed text.

**① The root of an installation.** §7.2's `re_evaluate` evaluates `entity_tree.get(expression_uri)`: whatever is
bound at the root path when the trigger fires, not `root_expression`, the hash install audited (§2.5 calls it an
*"audit record"*). §7.1's rebuild says so: *"Read the CURRENT expression at the tree path, not the original hash. The
expression may have been modified since installation — per-operation checks catch unauthorized operations at
evaluation time."* Those checks run against the **installation grant**, so they bound the new expression by the
installer's authority. They bound nothing about its writer's. The *Authorization source* paragraph completes it: the
grant authorizes every reactive read, dispatch and write and *"is checked for validity … but not re-audited against
the subgraph's operations."*

**② Code read through the tree.** §2.1: *"If the tree entity at `path` is itself a compute expression (§4.7), it is
evaluated."* The §4.1 arm is `return tail_call(tree_entity, scope)`: the same context, the same capability, and the
reader's scope. A `compute/lambda` read that way becomes a closure that the reader applies under its own capability.
A stored `compute/closure` read as a value is applied the same way.

**③ The reader's scope.** The tail call also hands the reader's scope to code the reader did not write. That code can
return any value the reader has bound (a value the reader read under its own authority, or an entity-native request's
`caller_capability`) in place of the value the reader asked for.

**What it costs.** Whoever can write an installation's root path, or any path its subgraph reads, has their code run
under the installer's grant on the next trigger. That code can do four things. It can read every path the grant
covers and carry the value into `result_path`. It can dispatch every handler operation the grant covers. It can
`store` anywhere the grant covers, within the compute handler's serve bound (`/*/*` `get`/`put`, §6.2). And it can
substitute any value of the reader's for its own.
**Across peers:** a path kept current from another peer (§2.1, §7.5, a *"cross-peer reference"*) holds that peer's
expression, which then runs under a local installer's grant. **Explicit `eval`** has the synchronous form: a caller's
own expression that reads `/{other}/x` runs `other`'s code with the caller's capability.

**Read in the implementations, 2026-12-08.**
- **All three ground-up kernels load the root by path**, for re-evaluation and for the index rebuild:
  - go (2026-12-08): `(*Engine).reEvaluate` and `RebuildDependencyIndex`, `ext/compute/engine.go`.
  - rust (2026-12-08): `ComputeEngine::re_evaluate_async`, `extensions/compute/src/engine.rs`.
  - py (2026-12-08): `_re_evaluate` and `_ComputeState.rebuild`, `entity_handlers/compute.py`.
  - `root_expression` is written at all three, and none of them evaluates it.
- **All three tail-call a tree-read expression under the reader's context and scope:**
  - go: `evalLookupTree`, `ext/compute/eval.go`.
  - rust: `eval_lookup_tree`, `eval/lookup.rs`.
  - py: `_eval_lookup_tree`.
- **A reactive `store` is live at rust and py**, so a rebound root writes wherever the grant covers `put`.
- No test at any of the three rebinds a root after install, puts a `store` behind a tree read, or reads an expression
  from another peer's namespace.

**The present behaviour was chosen, and on a premise that does not hold.** An earlier compute amendment adopted
*"trust the installation grant scope"* for an expression modified after install. Its reasoning was that the
per-operation checks are the enforcement mechanism, as a handler grant is not re-audited on every dispatch. It never
considered a writer who is not the installer. The checks it relies on are the installer's, so they enforce the
installer's ceiling on code the installer never saw. The *spreadsheet semantic* (a cell holding a formula yields the
formula's result) was likewise chosen for ergonomics and for recursion, and no derivation asks whose authority the
formula runs under.

---

## §2 From first principles

① **Authority is exercised by the party that decided.** A capability is a delegation of a principal's decision. When
a handler wields stored authority later, it wields it for what the principal decided then (core §6.8 *Authority only
narrows*; the installation grant is stored authority, §7.2). An installer decided to run the expression install
audited, not whatever a path holds tomorrow.

② **A binding is data from whoever wrote it, and the writer is not recorded.** Core §6.8 states the data form: *"a
hash a principal placed is never made a peer's own act by being followed later under a handler's grant: a handler
that follows a reference out of an entity a caller wrote follows it for that caller."* Code is the same: an expression
bound at a path runs for the party that bound it. A tree binding does not say who that was, and a path kept current
from another peer was bound by someone outside this peer. **So the only authority that is safe to give such code is
none.** Any authority it is given is someone else's.

③ **Naming is choosing, reading is not.** An `install` or `eval` request **names** the root it runs: the request is
the principal's act of choosing that code, as running a program you selected is your choice. Everything the root
reaches **by content hash** is fixed by the root's bytes, so it was chosen with it. This is §3.3's *Subgraph
boundary*, the graph reachable *"via hash references in expression data"*. A `compute/lookup/tree` in that root is a
choice to read a **value** at a path. It is not a choice to run whatever code the path will hold.

④ **Install time is not the line.** Pinning by hash, at install, each expression reached through a tree read would
stop later edits. It would still admit code bound there **before** the install, which the installer never chose
either (③). Only the source of the code separates chosen from not chosen, and the time of the install does not.

⑤ **Content addressing makes the closure rule sound.** A closure is `{params, body, env}`, content-addressed. Two
closures with one hash have one body and one captured environment, so they behave identically. A closure whose hash
the evaluation built in a frame with authority is that same code, however it arrived. Any other closure was built
from code the evaluation did not choose. **The set must be keyed by hash, not by a mark on the in-flight value**,
because environments are stored by hash (§2.3 N1): a closure captured in another closure's environment comes back
from `load_scope` as stored bytes, with no in-flight mark. Keyed by hash, a closure the evaluation built is recognised
wherever it reappears.

⑥ **Inside code without authority, authority is not regained.** If code without authority could apply a closure that
has it, that code would choose the closure's arguments, and arguments steer a `store` path or a dispatch resource. The
authorized code was audited statically, never for those arguments. So a frame's authority is the lesser of its
caller's and its code's.

⑦ **Scope is the reader's data.** A tree-read expression evaluated in the reader's scope can return the reader's
bindings. So it starts from an empty scope, which is also the spreadsheet meaning: a cell's value does not depend on
who reads it.

⑧ **What survives, and it is what already works reactively.** Under K2, a tree-read `compute/literal` still yields
its value, so a cell holding a constant still reads as one (`GUIDE-COMPUTE` §5.1's example). Anything that resolves a
sub-expression, reads, dispatches or writes does not. That is not a new loss for cells. §7.1 registers only the
dependencies of the audited graph, never those of an expression reached through the tree. So a cell reading another
cell's **formula** today recomputes when the formula is rebound, and never when that formula's inputs change. The road
that works is a cell reading another cell's **result path**: data, written under that cell's own installation, and
cascading (§7.2). Recursion keeps a pure road: self-application (§4 G), which needs no tree read.

---

## §3 The alternatives

| | mechanism | verdict |
|---|---|---|
| **K1-a** | a rebound root: error and freeze; re-install re-audits | **adopted** |
| K1-b | evaluate `root_expression` silently and ignore the binding | rejected. The result path then holds the value of an expression the root path no longer shows, with nothing saying so |
| K1-c | evaluate the new binding with no authority | rejected. The reactive engine writes its value to the installer's `result_path` under the installation grant, so the binding's writer chooses what the installer's result says |
| **K2-a** | tree-reached code runs with no authority, in an empty scope | **adopted** |
| K2-b | install pins each expression reached through a tree read, by `(path → hash)`; a changed one is refused | rejected (§2 ④). It admits code bound before the install, and says nothing for explicit `eval` |
| K2-c | tree-reached code keeps read authority and loses only dispatch and `store` | rejected. A read is the leak: the code reads under the reader's authority and returns the value into the reader's result |
| K2-d | `lookup/tree` never evaluates; it returns the expression entity | rejected. K2-a gives the same safety and keeps a literal cell readable; K2-d turns `GUIDE-COMPUTE` §5.1's own example into `type_mismatch` |
| **K3-a** | a closure's authority is decided by its hash against the evaluation's set | **adopted** (§2 ⑤) |
| K3-b | a per-value mark on the in-flight closure | rejected. A mark does not survive capture into an environment, which is stored by hash |
| K3-c | a closure keeps its own authority wherever it is applied | rejected (§2 ⑥) |
| explicit `eval` | leave tree-reached code under the caller's capability, because the caller is present | rejected. The caller named its root, not the code at `/{other}/x` (§2 ③) |

---

## §4 Proposed text

### K2, K3 — a new §4.8, the rule's one home

> ### 4.8 Authority follows the code's source `[MUST]`
>
> **A principal's authority runs only code that principal supplied.** An evaluation's **root** is supplied: the
> expression `eval` names, the expression an installation audited (§7.2), or an entity-native handler's recorded
> expression (`ENTITY-CORE-PROTOCOL.md` §6.1). So is every entity the root reaches **by content hash** (§3.3
> *Subgraph boundary*). **Code that arrives as data is not supplied.** That means an expression bound at a path
> this evaluation reads, and any closure this evaluation did not build from supplied code. Whoever bound it wrote
> it, and their authority is not the evaluation's (`ENTITY-CORE-PROTOCOL.md` §6.8, *a hash a principal placed*).
>
> Evaluation proceeds in **frames**, and each frame either has the evaluation's authority or has none:
>
> 1. **The root runs with the evaluation's authority.** An entity reached by content hash from a frame runs in that
>    frame's authority.
> 2. **An expression `compute/lookup/tree` reads is evaluated with none, and in an empty scope** (§4.1).
> 3. **A closure runs with the applying frame's authority only if its content hash is in the evaluation's
>    authorized set.** That set holds every closure this evaluation built by evaluating a `compute/lambda` in a frame
>    with authority, and every `compute/closure` entity reached by content hash from such a frame (§2.3 SA-1). Any
>    other closure runs with none. That includes one read from the tree, returned by a dispatch, received in a
>    request's `params`, or built in a frame without authority. The set lasts for one evaluation.
> 4. **A frame without authority confers none.** Code it applies or reaches runs with none.
>
> **A frame without authority** holds a capability that covers nothing, so every impure operation in it is
> `permission_denied` (§6.2). It reads no `content_store_access` allowance (Tier 0) and no sealed set (Tier 2).
> Tier 1 admits only entities this evaluation created, so it resolves nothing by readability or supply (§4.2), and a
> closure's environment it cannot admit is `scope_unreachable` (§2.3 N8). In practice a `compute/literal` evaluates
> there, and a lambda becomes a closure, which nothing can then run with authority. Nothing that resolves another
> entity, reads, dispatches or writes succeeds.
>
> The rule is local to an evaluation and decided by its inputs and its order (§8), so two peers give one answer. It
> is never on the wire, and nothing it decides is materialized.

### K2 — §4.1, the `compute/lookup/tree` arm

> ```
>       if is_compute_expression(tree_entity):
>         ; Code read from the tree is data from whoever bound it (§4.8):
>         ; evaluate it with no authority and in an empty scope.
>         return tail_call(tree_entity, empty_scope(), without_authority(ctx))
>       return tree_entity
> ```

**§4.1 `evaluate`'s trampoline** takes the context a tail call carries:

> ```
>     if is_tail_call(result):
>       entity = result.entity
>       scope  = result.scope
>       if result.ctx is not null: ctx = result.ctx   ; §4.8 — a frame without authority
>       continue
> ```

and `tail_call(entity, scope)` becomes `tail_call(entity, scope, ctx = null)`. `without_authority(ctx)` is defined in
§4.8's paragraph *A frame without authority*.

### K3 — §4.1, the `compute/lambda` and closure-mode `compute/apply` arms

`compute/lambda`, after the closure is built:

> ```
>       if has_authority(ctx): ctx.authorized_closures.add(content_hash(closure))   ; §4.8 rule 3
>       return closure
> ```

`compute/apply` closure mode, after `fn_value` is checked to be a closure:

> ```
>         ; §4.8 rule 3: a closure this evaluation did not build from supplied code runs with none
>         body_ctx = ctx
>         if not (has_authority(ctx) and content_hash(fn_value) in ctx.authorized_closures):
>           body_ctx = without_authority(ctx)
>         new_scope = load_scope(fn_value.data.env, body_ctx)
>         ...                                   ; arguments are evaluated in the applying frame, unchanged
>         body_target = resolve_or_error(fn_value.data.body, body_ctx, "closure body")
>         if is_error(body_target): return body_target
>         return tail_call(body_target, new_scope, body_ctx)
> ```

**§2.3 SA-1** gains: *"A `compute/closure` returned this way joins the evaluation's authorized set when the frame
that reached it by hash has authority (§4.8)."*

### K2 — §2.1, `compute/lookup/tree`

*"If the tree entity at `path` is itself a compute expression (§4.7), it is evaluated — `compute/lookup/tree` returns
the computed **value**, not the raw expression entity. This is the spreadsheet semantic … which can then be applied via
`compute/apply`."* becomes:

> If the tree entity at `path` is itself a compute expression (§4.7), it is evaluated **with no authority and in an
> empty scope** (§4.8), and `compute/lookup/tree` returns that value. An expression bound at a path is data from
> whoever bound it, and the reader's authority is not theirs. So a cell holding a literal yields its value. A cell
> holding a formula is read at its **result path** (§7.2): the formula runs under its own installation, and the
> result is data that cascades. A `compute/lambda` read this way becomes a closure that runs with no authority. For
> recursion, apply a closure to itself (self-application), or reference the lambda by hash (`compute/lookup/hash`).
> A `compute/closure` stored at a tree path is returned as a value, and it too runs with no authority if applied
> (§4.8).

**The subgraph layout.** `app/compute/my-job/lib/helper ← helper lambda (relative path: "lib/helper")` is removed. The
paragraph after the layout, *"Data and helpers under the root are part of the transferable subtree"*, becomes
*"Data under the root is part of the transferable subtree; helpers are referenced by hash, which is position-free and
part of the root's graph (§3.3)."*

### K1 — §7.2 `re_evaluate`

*"expression = entity_tree.get(expression_uri)"* and its null branch become:

> ```
>   ; The installation runs the expression install audited, never another (§4.8).
>   bound = entity_tree.get_hash(expression_uri)
>   if bound is null:
>     dependency_index.remove_subgraph(subgraph_path)
>     return
>   if bound != subgraph.data.root_expression:
>     ; The root path now holds an expression install did not audit. It is
>     ; not run under the installation grant; re-installation audits it.
>     error_entity = {type: "compute/error", data: {code: "root_expression_changed"}}
>     entity_tree.put(subgraph.data.result_path, error_entity, emission_context)
>     subgraph.data.status = "frozen"
>     entity_tree.put(subgraph_path, subgraph)
>     return
>   expression = content_store.get(subgraph.data.root_expression)
> ```

The check runs after the installation token's verification, so a re-evaluation that finds both conditions writes
`installation_grant_invalid`.

**§7.2 *Authorization source*** gains, after *"but not re-audited against the subgraph's operations"*: *"It need not
be: the expression it runs is the one install audited (`root_expression`), and code that expression reaches through
the tree runs with none of the grant (§4.8)."*

**§7.2 *Installation grant failure*** gains a sibling paragraph:

> **A rebound root** is the same kind of condition. When the root path holds an expression whose hash is not
> `root_expression`, the result path receives `root_expression_changed` and the subgraph freezes. Re-installation
> (§3.3) audits the new expression and resumes.

### K1 — §7.1

`register_subgraph_dependencies` registers the root path itself, beside the paths `walk_tree_lookups` collects:

> ```
>   dependency_index.add(root_path, {expression_uri: root_path, subgraph_path: subgraph_path})   ; K1: a rebinding is a trigger
> ```

**`rebuild_dependency_index`**, the comment *"Read the CURRENT expression at the tree path, not the original hash. The
expression may have been modified since installation — per-operation checks catch unauthorized operations at
evaluation time."* and its read become:

> ```
>       ; The installation's expression is the one install audited (§7.2).
>       expression = content_store.get(subgraph.data.root_expression)
> ```

and *"the `root_expression` hash field records what was audited at installation time but is not used for rebuild"*
becomes *"the `root_expression` hash is the expression the installation runs, and the rebuild registers its
dependencies."*

### K1 — §2.5

The `root_expression` row: *"Content hash of the root expression at installation time (audit record)"* becomes
*"Content hash of the root expression install audited: the expression every re-evaluation runs (§7.2)"*.

### §3.3 *Subgraph boundary*

After *"The installation grant covers the entire reachable graph from the root."* add: *"It covers nothing else. An
expression bound at a path the subgraph reads is data, and runs with no authority (§4.8)."* The *"data, helpers, and
results organized as children of the root"* becomes *"data and results organized as children of the root"*.

### §1.1

After *"Direct writes to expression entity paths similarly bypass the install audit and produce expressions that have
not been validated for capability embedding."* add: *"Such an expression never runs under authority it was not named
or installed with: read through the tree it runs with none, and at an installed root it freezes the installation
(§4.8, §7.2)."*

### §6.2

After the first paragraph add: *"Expression data an evaluation reaches through a tree read is not caller-supplied;
it runs with no authority (§4.8)."*

### §9.1

> | `root_expression_changed` | An installed subgraph's root path holds an expression whose hash is not `root_expression`; the subgraph freezes (§7.2) |

### §10.1

> - Authority follows the code's source: tree-read expressions are evaluated with no authority and in an empty scope;
>   a closure runs with authority only when its hash is in the evaluation's authorized set; a frame without
>   authority confers none (§4.8)
> - A re-evaluation runs `root_expression`; a root path bound to another hash freezes with `root_expression_changed`;
>   the root path is a dependency of its own subgraph; the rebuild registers `root_expression`'s dependencies (§7.1,
>   §7.2)

and the tail-call line's *"lookup/tree expression"* stays: the tail call still consumes no depth.

### G — the SDK specifications

- **`SDK-OPERATIONS` §11.3**, the comparison table: *"Hot-swappable | No (recompile) | Close handle + re-register |
  Replace expression at tree path"* becomes *"Replaced by | Recompile | Close handle + re-register | Re-register
  (dispatch runs the expression `register` recorded)"*. In *Choosing a model*, *"or updated without re-registration"*
  is removed.
- **`SDK-EXTENSION-OPERATIONS`**: in `ApplyClosure`, *"(LookupHash/LookupTree of a stored lambda)"* becomes
  *"(a lambda reached by hash, or a closure in scope)"*. `LowerRecurse`'s *"via ApplyClosure self-reference (the
  pure-hash fixpoint)"* becomes *"via self-application: the lambda takes itself as its first argument"*.

### G — the guides

| guide | today | becomes |
|---|---|---|
| `GUIDE-COMPUTE` §3.4 | *Recursion via tree self-reference* | **Recursion by self-application.** `fib = lambda(self, n): if(lte(n,1), n, add(apply(self, {self, n: n-1}), apply(self, {self, n: n-2})))`, invoked as `let f = fib in apply(f, {self: f, n: 10})`. Every reference is by hash or scope, so the whole program is supplied code (EXTENSION-COMPUTE §4.8) and tail calls still iterate |
| `GUIDE-COMPUTE` §8.2 | *Via tree (impure, reactive)* | removed. *Via hash* stays, and self-application is the first pattern |
| `GUIDE-COMPUTE` §9.2 table | *Hot-swap: replace expression at `expression_path` / at root path* | *To change it: re-register / re-install.* The installation runs what it audited; a rebound root freezes it |
| `GUIDE-COMPUTE` §9.3 | library functions by *`lookup/tree` (live, reactive) or `lookup/hash` (pinned)* | by `lookup/hash`. A function read through the tree runs with no authority |
| `GUIDE-COMPUTE` §9.4 | `lib/normalize ← helper lambda (relative)` | data under the root; helpers by hash |
| `GUIDE-COMPUTE` §5 | — | one paragraph: **a cell reads another cell's result path, never its formula** (§2 ⑧ of this proposal, stated for a reader) |
| `GUIDE-COMPUTE-PROGRAMMING` §6.4 | *Hot-swap: replace the entity at `expression_path`; the next dispatch picks up the new expression* | *Changing a handler's body: re-register.* Dispatch runs the expression `register` recorded |
| `GUIDE-COMPUTE-PROGRAMMING`, the TCO note | *recursion via `lookup/tree` self-reference* | recursion by self-application |
| `GUIDE-CORE-COMPUTATIONAL-ARCHITECTURE`, loops | *a tail-recursive lambda stored at a tree path and self-referenced via `lookup/tree`* | *a tail-recursive lambda applied to itself* |
| `GUIDE-SDK-PATTERNS`, entity-native | *hot-swappable logic (replace the expression at the tree path)* | *re-registrable logic* |

---

## §5 Read, and unchanged

| home | what it says | here |
|---|---|---|
| §3.2 explicit `eval` | the expression at the named path, under the caller's capability | **unchanged**: the caller named it (§2 ③) |
| §3.3 `audit_subgraph` | walks the hash graph and stops at `compute/lookup/tree` | unchanged, and now complete. What it does not walk runs with no authority, so `impure_operations` names everything that runs with the grant |
| §4.2 Tier 1 (v3.39) | admits a compute-typed entity supplied, created, sealed, or bound at a readable path | unchanged for frames with authority; §4.8 states what it admits without |
| §2.3 N4, §4.3 `load_scope` | a closure's bindings ride the closure's authorization | unchanged for a closure in the authorized set. For any other closure, the environment is admitted as §4.8 says. This agrees with the N4 row of `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` (*N4 holds for a closure this peer's evaluation created … within one evaluation only*) and does not depend on it |
| §4.6 memoization | impure expressions are not memoized | unchanged |
| §7.1 *Conservative static collection* | every reachable `lookup/tree` path is registered | unchanged; K1 adds the root path |
| §7.2 the verification of the token | runs before the evaluation | unchanged; K1's check follows it |
| §7.5 | cross-peer data reaches the local tree by subscription and inbox | unchanged. What arrives is data, and §4.8 is why that is safe |
| an unbound root path | the registrations are dropped and nothing runs | unchanged: nothing runs |

**Regions searched** for a rule that bounds tree-reached code or pins the root, by subject (*expression modified
after install*, *formula cell authority*, *stored authority runs mutable code*, *confused deputy in compute*):
- `specs/` and `guides/` in this corpus, and `ENTITY-CORE-PROTOCOL`;
- the design register, by the families *stored authority*, *compute*, *hash admission*;
- the pre-split design archive, full text, every version tier;
- the paper corpus, full text.

The archive holds the deliberate choice §1 names, and a deferral of hash-pinning for handler bodies. No region holds a
rule that bounds code by its writer's authority.

---

## §6 Conformance — requirements a check set must meet

Each row is driven **in process at the evaluating peer, or on the wire** through `install`/`eval` and a `get` of the
paths named. A row's **control** shows the input is live, so the refusal is the rule's and not a broken fixture.

| row | input | expected | control |
|---|---|---|---|
| **CX-1** rebound root | install `R = lookup/tree(D)`; bind `R` to `literal(7)` | the result path holds `compute/error{root_expression_changed}` and the subgraph's `status` is `frozen`, with no write to `D` needed | change `D` without rebinding `R`: the result follows `D` |
| **CX-2** rebound root that writes | as CX-1; `R` rebound to `store(W, literal(1))`, `W` covered by the grant's `put` | `W` is unwritten; CX-1's outcome | re-install `R`: `W` is written (the installer chose it) |
| **CX-3** tree-reached write | install `R = lookup/tree(P)`; `P` holds `store(W, literal(1))`, `W` covered; change `P`'s input | `W` unwritten; the result path holds `compute/error{not_found}` | `P` holds `literal(5)`: the result is `5` |
| **CX-4** tree-reached read | install `R = lookup/tree(P)`; `P` holds `lookup/tree(S)`, `S` covered by the grant | the result is `compute/error{permission_denied}`; `S`'s value appears nowhere | `R = lookup/tree(S)`: the result is `S`'s value |
| **CX-5** another peer's expression | as CX-4, with `P = /{other-peer}/x` in the local tree | as CX-4 | as CX-4 |
| **CX-6** explicit `eval` | the caller evaluates `E = lookup/tree(P)`; `P` holds `store(W, literal(1))`; the caller's capability covers `W` | `200`, `compute/error{not_found}`; `W` unwritten | the caller evaluates `P` itself: `W` is written |
| **CX-7** the reader's scope | the caller evaluates `let s = literal(42) in lookup/tree(P)`; `P` holds `lookup/scope("s")` | `compute/error{not_found}` (no binding `s`) | `P` holds `literal(1)`: `1` |
| **CX-8** a closure from the tree | the caller evaluates `apply(fn: lookup/tree(P), args: {})`; `P` holds a `compute/lambda` with no params whose body is `store(W, literal(1))` | `W` unwritten; an error value (`not_found`: the body does not resolve without authority) | the same lambda reached by hash from `E`: `W` is written |
| **CX-9** self-application | the caller evaluates `GUIDE-COMPUTE` §3.4's `fib` at `n = 20` by self-application | `6765`, no depth error | — (the row shows the road §4 G teaches works at depth) |

**Why CX-3, CX-6 and CX-8 expect `not_found` and CX-4 `permission_denied`.** A `store` is a `compute/apply` whose
arguments, like a closure's body, are referenced by hash. A frame without authority resolves no hash it did not
create (§4.8), and §4.2 answers an unresolvable hash `not_found`, the answer for a hash not held. That happens before
any capability is consulted. CX-4's `compute/lookup/tree` carries its path inline, so it reaches the capability check
and is refused there. A row asserting the other code would be asserting a different order of checks.

---

## §7 What moves, per peer

| | go (2026-12-08) | rust (2026-12-08) | py (2026-12-08) |
|---|---|---|---|
| K1 `re_evaluate` and rebuild by `root_expression`; the root path as a dependency; `root_expression_changed` | `ext/compute/engine.go` | `extensions/compute/src/engine.rs` | `entity_handlers/compute.py` |
| K2 the `lookup/tree` arm: a context without authority, an empty scope | `eval.go` `evalLookupTree` | `eval/lookup.rs` `eval_lookup_tree` | `_eval_lookup_tree` |
| K3 the authorized set; closure application | `evalApplyClosure` | the closure arm, `eval/apply.rs` | `_invoke_closure` |
| a check set | CX-1…CX-9 | | |

**A check set's existing rows move too.** Any row whose input has one of these three shapes now asserts the
opposite, whatever the row is called:
1. **recursion through a tree path**: an expression that reaches itself, or a sibling, by `compute/lookup/tree`;
2. **code read through `compute/lookup/tree`**: a `compute/lambda`, a closure, or a construct whose evaluation
   resolves, reads, dispatches or writes, bound at a path the evaluation reads;
3. **a body rebound after it was audited**: an installation's root path, or an entity-native handler's
   `expression_path`, rebound after `install` or `register`, with the new body expected to run.

Each is restated by self-application (shapes 1 and 2) or by re-installing and re-registering (shape 3). The arbiter
is §4.8, not the row's history. *(Amendment 1, §9.1.)*

---

## §8 Review — the seven questions

1. **Rules added and removed.** Added: §4.8 (one rule, four numbered consequences), K1's freeze, the root-path
   dependency. Removed: the tree-reached tail call under the reader's context, the reader's scope passed to it, and
   §7.1's *"may have been modified since installation"*.
2. **Remove-one.**
   - Without K1, the root path's writer runs code under the installation grant.
   - Without K2, any read path's writer does.
   - Without K3, a closure from the tree carries the same code past K2 in one more step.
   - Without the empty scope, tree-read code can return the reader's own bindings.
   - Without rule 4, code without authority recovers it by applying the reader's closures with its own arguments.
3. **Derivation.** Core §6.8's *a hash a principal placed … follows it for that caller*, applied to code. The core
   already applies it to entity-native handlers' grants (§6.1, *"the only evidence that the code came through
   `register`"*). The companion `-J` extends that from the grant to the body.
4. **Defect first.** §1, read in three kernels.
5. **The ledger.** `[MUST]`: +2 (§4.8; §7.2's rebound root). One code. Normative sentences removed: two.
6. **Reduction verdict.** Merge, not add: §4.8 is the one home, and §2.1, §3.3, §6.2 and §7.2 point to it. The archive's
   *"trust the installation grant scope"* is withdrawn by name (§1).
7. **Band and regime.** Band A: whose authority runs which code. The regime is security. No configuration space; no
   wire field.

---

## §9 Amendment 1 — 2026-12-09: what building it at three kernels settled

Built at three kernels before this amendment (go oracle (2026-12-08), rust (2026-12-08), py (2026-12-08)). CX-1…CX-9 pass
at each. Their build reports named what DRAFT 1 left open: four items, one of which is a security gap in landed text.

### §9.1 The shapes this rule retires, not the rows

§7's last paragraph named two shapes and the reply to DRAFT 1 found eight existing rows and one corpus vector that
assert the opposite of §4.8, four more than DRAFT 1's packet named. A check set finds them by shape, never by name. §7's paragraph
*"A check set's existing rows move too. …"* is replaced by:

> **A check set's existing rows move too.** Any row whose input has one of these three shapes now asserts the
> opposite, whatever the row is called:
> 1. **recursion through a tree path**: an expression that reaches itself, or a sibling, by `compute/lookup/tree`;
> 2. **code read through `compute/lookup/tree`**: a `compute/lambda`, a closure, or a construct whose evaluation
>    resolves, reads, dispatches or writes, bound at a path the evaluation reads;
> 3. **a body rebound after it was audited**: an installation's root path, or an entity-native handler's
>    `expression_path`, rebound after `install` or `register`, with the new body expected to run.
>
> Each is restated by self-application (shapes 1 and 2) or by re-installing and re-registering (shape 3). The arbiter
> is §4.8, not the row's history.

### §9.2 *Created by this evaluation*, in each kind of frame (rust `A-CX-1`; a security gap in 3.39)

§4.2's Tier 1 reads `created_by_evaluation(hash, ctx)` and no section defines it. The three kernels read three sets
over the whole evaluation: go records every entity the evaluation puts into the content store; rust records the scopes
it captured and the entities it constructed; py keeps one shared set of what it created. No CX row separates them.

**In a frame without authority, any of the three readings leaks.** Such a frame resolves by hash, by §4.8, what
*"this evaluation created"*. Its code was written by whoever bound the path, before this evaluation ran, so the only
way it can name an entity a frame with authority produced is to know that entity's hash already:

- **an entity read under authority and put again** (go's reading) has a hash a tree listing can show to a principal
  who cannot read its content. Core §6.8's *a hash the request names is authority to nothing* is then broken inside
  one evaluation.
- **an entity constructed from what was read under authority** (every reading) has a hash computable from its
  content. Code without authority can test a guess for each low-entropy value by resolving its hash, and return the
  answer as its value.

Nothing legitimate needs it. Code without authority cannot know, except by such a test, the hash of anything a frame
with authority will produce. A closure handed to it still runs: N4 resolves the closure's own bindings, which is the
author passing a value, not a lookup by hash.

**§4.8, *A frame without authority*,** *"Tier 1 admits only entities this evaluation created, so it resolves nothing by
readability or supply (§4.2)"* becomes:

> Tier 1 admits only entities **a frame without authority** in this evaluation put into the content store, so it
> resolves nothing by readability or supply, and nothing a frame with authority produced (§4.2). The bindings of a
> closure in the authorized set that it applies still resolve as N4 says: they ride that closure. Any other closure's
> environment it cannot admit is `scope_unreachable` (§2.3 N8).

**§4.2**, after the Tier 1 pseudocode, add:

> **`created_by_evaluation(hash, ctx)` `[MUST]`** holds when this evaluation's own steps put the entity into the
> content store: a construct it materialized, a scope it captured, a closure it built, or a value a `store` it ran
> wrote. An entity a handler it dispatched wrote is not one; that write is the handler's. **In a frame without
> authority it holds only for what a frame without authority put** (§4.8).

**This moves all three kernels.** Each keeps one set for the whole evaluation and must keep the frame's kind with
each entry.

### §9.3 A capture authorizes nothing (py `-08-c` §2 item 7)

§4.8 rule 3's *"every `compute/closure` entity reached by content hash from such a frame"* means a hash reference in
the supplied graph, or in a stored entity the frame resolves (§2.3 SA-1, §3.3 *Subgraph boundary*). A scope this
evaluation captured is a runtime value, and a closure bound in it is whatever it was when built. Otherwise a frame
without authority builds a closure, a frame with authority captures it, and loading the scope authorizes it.
go's `resolveScopeBinding` (`ext/compute/scope.go`, created branch) and py read it so. Rule 3 gains:

> A closure bound in a scope this evaluation captured joins the set only as it joined when built. Capturing it
> authorizes nothing.

### §9.4 No content-store tier at entity-native dispatch (rust `A-CX-2`)

The allowance is read from explicit `eval`'s matched entry and a re-evaluation's installation entry (3.40 §7.2;
`PROPOSAL-EXTENSION-COMPUTE-THE-CONTENT-STORE-ALLOWANCE-IS-TRUE-AND-INSTALL-ADMITS-WHAT-IT-ALLOWS` C1). An
entity-native dispatch has neither, and an allowance not plainly given grants nothing (core §5.2). So the text already
decides this, and go and rust read it that way. It is stated where it is read: **§4.2, Tier 0** gains *"An
entity-native dispatch reads no allowance: its evaluation has no Tier 0."*

### §9.5 Rows

| row | input | expected | control |
|---|---|---|---|
| **CX-10** a hash a frame with authority produced | the caller evaluates `let k = construct(T, {v: 7}) in lookup/tree(P)`; `P` holds `lookup/hash(H)`, `H` the hash of `k`'s entity | `compute/error{not_found}` | `P` holds `let j = construct(T, {v: 7}) in lookup/hash(H)`: the frame without authority put the same bytes, and `H` resolves |
| **CX-11** a closure handed over | the caller evaluates `let s = literal(42) in let f = lambda() s in apply(fn: lookup/tree(P), args: {g: f})`; `P` holds `lambda(g) apply(fn: g, args: {})` | `42`: `f` runs with none, and its binding `s` rides it (N4) | — |
| **CX-12** a capture authorizes nothing | the caller evaluates `let c = lookup/tree(P) in let h = lambda() apply(fn: c, args: {}) in apply(fn: h, args: {})`; `P` holds a lambda with no params whose body is `store(W, literal(1))`, `W` covered | `W` unwritten; CX-8's error | CX-8's control |

**Fold disclosure.** §9.2 moves all three kernels, and no kernel has built it. CX-10 is authored, not yet exercised.
§9.1 and §9.4 move no kernel. §9.3 is go's and py's reading, read at go in its source; rust confirms its own, and CX-12 drives it.

---

## §10 Folded — 2026-12-09

**K1, K2, K3, G and Amendment 1 fold at `EXTENSION-COMPUTE` 3.41**, together with
`PROPOSAL-EXTENSION-COMPUTE-THE-CONTENT-STORE-ALLOWANCE-IS-TRUE-AND-INSTALL-ADMITS-WHAT-IT-ALLOWS` (C1, C2), in the same
cut as `entity-core-protocol`'s `PROPOSAL-POST-0.8.4-J-AN-ENTITY-NATIVE-HANDLER-RUNS-THE-EXPRESSION-REGISTER-RECORDED`,
which folds at `ENTITY-CORE-PROTOCOL` 0.8.4.13. `EXTENSION-COMPUTE`'s `Depends` moves to 0.8.4.13: §4.8 names an
entity-native handler's recorded expression (core §6.1) as a supplied root.

| item | site |
|---|---|
| K2, K3 | new §4.8 |
| K2 | §4.1 the `compute/lookup/tree` arm, the trampoline and `tail_call`; §2.1 `compute/lookup/tree`, the subgraph layout and the paragraph after it |
| K3 | §4.1 the `compute/lambda` arm and closure-mode `compute/apply`; §2.3 SA-1 |
| K1 | §7.2 `re_evaluate`, *Authorization source*, *A rebound root* (after *Installation grant failure*); §7.1 `register_subgraph_dependencies`, `rebuild_dependency_index` and the paragraph after it; §2.5 the `root_expression` row; §9.1 `root_expression_changed` |
| pointers | §1.1, §3.3 *Subgraph boundary*, §6.2's first paragraph |
| §10.1 | two lines |
| G | `SDK-OPERATIONS` 1.19 §11.3; `SDK-EXTENSION-OPERATIONS` 0.17 `ApplyClosure`, `LowerRecurse`; `GUIDE-COMPUTE` 1.1 §3.4, §5.2, §8.2, §9.2–§9.4; `GUIDE-COMPUTE-PROGRAMMING` 1.1 §6.4, §8.2; `GUIDE-CORE-COMPUTATIONAL-ARCHITECTURE` 1.1, the loops line; `GUIDE-SDK-PATTERNS` 1.1, the entity-native lines |
| Am. 1 §9.1 | §7 of this proposal; no spec text |
| Am. 1 §9.2 | §4.8 *A frame without authority*; §4.2, `created_by_evaluation` after Tier 1's pseudocode |
| Am. 1 §9.3 | §4.8 rule 3 |
| Am. 1 §9.4 | §4.2 Tier 0, as a comment beside Tier 0's in `validate_compute_resolvable` |

**The fold condition, as met: built at three kernels** — go oracle (2026-12-08), rust (2026-12-08), py (2026-12-08) (each
read present in its repository on 2026-12-09). CX-1…CX-9 pass at each. Go's gate at (2026-12-08) ran exit 0 at SHA-256
and SHA-384.

**What the fold carries that no kernel has built:** Amendment 1 §9.2. It moves all three kernels: each keeps one
created set for the whole evaluation and must keep the frame's kind with each entry. CX-10 is authored, not yet
exercised. CX-11 and CX-12 are authored. §9.3 is go's and py's reading and rust confirms its own; CX-12 drives it.
§9.1 and §9.4 move no kernel.

**How the text was placed.** §4.2's resolution-table cell carries C1's sentence; §9.4's sentence is a comment at Tier 0
in `validate_compute_resolvable`, where Tier 0 is named. §4.8's *A frame without authority* takes §9.2's sentences
in place of DRAFT 1's, and keeps DRAFT 1's tail for a closure outside the authorized set: its environment, if the
frame cannot admit it, is `scope_unreachable`. §9.2's N4 sentence covers only a closure in the set. The `compute/lambda` arm names the closure it builds so that §4.8's line can add it.
`tail_call` carries `ctx`, which the trampoline reads. §7.1's root-path line cites §7.2 in place of the item id. The
two explanatory sentences under §4's K1 and K2 headings (the order of the two checks; where `without_authority` is
defined) are the proposal's and carry no spec text.
