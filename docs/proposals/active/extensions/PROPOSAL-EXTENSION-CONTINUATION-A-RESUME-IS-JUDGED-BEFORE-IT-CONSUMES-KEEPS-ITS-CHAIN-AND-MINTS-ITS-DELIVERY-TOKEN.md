# PROPOSAL — `EXTENSION-CONTINUATION`: a resume is judged before it consumes, keeps its chain, and mints its delivery token

**Status:** DRAFT 1 — 2026-12-09. For build. Behaviour (R1–R4), statement (R5).
It folds when two implementations have built R1–R4 and rows RESUME-BOUNDS-1, -2, RESUME-MERGE-1 and RESUME-DELIVER-1
agree at them.
**Amendment 1 — 2026-12-10** (§9): a `deliver_to` on an inbox the host does not own is `400 missing_deliver_token`,
at install and resume, before anything is consumed (§3.6a's premise as a check); an entry that does not satisfy §2.4's
type, a missing `chain_id` included, is `400 not_suspended`; `original_author` is who began the chain, and whoever
writes a suspended entry writes every member; the MUST binds the refusal, not when the token is signed; three rows
added. **§9 governs where it replaces DRAFT 1, and its fold condition replaces this one.**
**Amendment 2 — 2026-12-10** (§10): `original_author` is per peer, the verified author of the request that began
the chain there (no kernel moves); `install` with a `deliver_to` judges `-N` rule 4 against the `dispatch_capability`,
for build, and does not hold this draft's fold.
**Amendment 3 — 2026-12-10** (§11): INSTALL-CAVEAT-1's chain is resolved as the advance's mint resolves it, and every install with a `deliver_to` is judged, the peer's own included. No kernel that built it so moves.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-CONTINUATION` 1.34 → 1.35: §3.7 (`handle_resume` and the paragraphs after it), §5.3, §8.1.
`Depends` unchanged (`ENTITY-CORE-PROTOCOL` 0.8.4.10+): every core rule cited below is in that floor.
**Requirement:** a `resume` refuses a request it cannot run before it consumes the suspended entry; the dispatch it
makes stays on the suspended chain; and a `deliver_to` it is given is authorized for delivery, as every other
continuation's is.
**Rests on:** `ENTITY-CORE-PROTOCOL` §5.2 (*How deep member types goes*: member types *"stops at `params.data`, whose
type is the operation's `input_type` and is the handler's to judge (`400 invalid_params`)"*) · §3.3 (*Default-code
force and the code slot*: *"An undefined spelling is non-conformant, and it falls back to that status's default"*) ·
§5.9 (*Defaults*: *"If EXECUTE arrives without `bounds`, the peer applies its own defaults"*) · §3.11 (`chain_id`:
*"Stable across a flow — identity, not a bound"*) · §6.2 (*Mints at a caller's request*) · `EXTENSION-CONTINUATION`
§2.1 (*Merge* and *Merge (empty scaffold)*), §2.4, §2.6, §3.6 step 4, §3.6a, §3.9, §3.10.5 · `EXTENSION-INBOX` §2.3.
**State:** no new type, field, operation or code.
**Configuration space:** none — no choice a peer makes moves.

---

## §0 The verdict

| id | change | home | what moves at a peer | kind |
|---|---|---|---|---|
| **R1** | **The request is judged before the suspended entry is read.** `params` is judged against `system/continuation/resume-request`, through every type it names, after the effective-target checks and before the entry is read. A malformed member is `400 invalid_params`. Every refusal of a resume precedes the delete, so a refused resume consumes nothing | §3.7 | the judgment moves ahead of the read | behaviour |
| **R2** | **Bounds are the request's, member by member; the chain is the suspended one's.** Each member `bounds` carries is kept, a present zero included. Each absent member takes the peer's §5.9 default. `chain_id` is the suspended record's whatever the request carries; `chain_depth` is 0 | §3.7 | the resumed dispatch carries `suspended.data.chain_id` | behaviour |
| **R3** | **`merge` is §2.1's Merge mode.** `shallow_merge(suspended params or {}, resolution)`, the resolution's keys winning. A `resolution` that is not a map, or suspended params that are not a map when a `resolution` is given, is `400 invalid_params` | §3.7 | one code; a non-map is refused, never passed through or dropped | behaviour |
| **R4** | **A resume's `deliver_to` carries a `deliver_token`.** It is minted as §3.6 step 4 mints, by `mint_result_deliver_token` (§3.6a), attenuated from the resumer's presented capability. A `deliver_to` beyond it is `403 scope_exceeds_authority`. Minted before the delete | §3.7, §8.1 | the resumed EXECUTE carries the token the receiver requires | behaviour (a defect) |
| **R5** | **What each operation answers.** `resume` answers the response of the dispatch it makes. `abandon` answers `{abandoned: true, path}`. Neither has a declared output type, and none is added | §3.7 | nothing; a peer that answers with an invented type stops | statement |

---

## §1 The defect

§3.7 as written is four statements short of a resume two peers run alike, and one of them refuses every resume that
names a `deliver_to`.

**① The order is not written.** §3.7's pseudocode reads the suspended entry and then uses `params.bounds`,
`params.resolution` and `params.deliver_to`. It never says when the request is judged. Core §5.2 says who judges it:
member types *"stops at `params.data`, whose type is the operation's `input_type` and is the handler's to judge (`400
invalid_params`)"*. §3.1 declares `resume`'s `input_type` as `system/continuation/resume-request`. The handler must
judge it, and the text does not say whether that happens before the entry is read, or before it is deleted. A resume
that deletes the entry and then finds its `bounds` unusable has spent the only handle on the suspended work.

**② `params.bounds or peer_defaults` is the whole `bounds` or none of it, and it mints a fresh `chain_id`.**
`resume-request.bounds` is a `system/bounds` whose every member is optional (core §3.11). The expression takes either
the request's object as it stands or the defaults as a whole. It says nothing of a request that names `budget` alone.
And either arm produces the request's `chain_id` or a generated one (core §5.9's default is *"generated UUID"*), never
the suspended record's. Three landed sentences say the resumed dispatch keeps it:
- §2.4 stores `chain_id` on every suspended entry, which *"captures enough state to reconstruct the original EXECUTE
  with fresh bounds"*. `chain_id` is not a bound: core §3.11 calls it *"identity, not a bound"*.
- §3.9: *"`chain_id` stays stable (correlation is a separate axis from depth). Resume (§3.7) is likewise a fresh
  root."* The fresh root is the depth's, and the stable id is the chain's.
- §3.10.5: *"A handler originating a dispatch that belongs to a known chain MUST set `bounds.chain_id` to that chain's
  id `[MUST]`."* The continuation handler holds the id on the entry it is resuming.

So §3.7's pseudocode contradicts §3.10.5's MUST, and a resumed chain's failures land under a node unrelated to the
chain that was suspended.

**③ `merge` is not defined.** §3.7 calls `merge(execute.params, params.resolution)`. No section defines `merge`.
The one merge this extension defines is §2.1's *Merge* mode, `shallow_merge`, used by §3.6 step 2. `resolution` is
`primitive/any` (§2.6), so a resumer can send a value no merge can take. The text gives no code for it.

**④ A resume with `deliver_to` is refused at every conformant receiver.** §3.7 sets `execute.deliver_to =
params.deliver_to` and sets no `deliver_token`. `EXTENSION-INBOX` §2.3: *"When `deliver_to` is present without
`deliver_token`, the handler MUST reject with status 400 (`missing_deliver_token`)."* §3.6a: *"When `deliver_token` is
absent or does not name the delivering peer, the receiver MUST refuse the delivery `[MUST]`."* §8.1 already requires
the token on every dispatched EXECUTE with `deliver_to` (*"Result deliver_token … when `deliver_to` is set, the
dispatched EXECUTE MUST carry a `deliver_token`"*). §3.6 step 4 mints it for an advance and §3.7 does not, so §3.7 as
written cannot deliver. This is a defect, not wording. The receiver's refusal is correct; the sender is wrong.

**⑤ What `resume` answers was read two ways.** §3.7 ends `return dispatch(...)`, and §3.1 declares no `output_type`
for `resume` or `abandon`. A kernel invented a `system/continuation/resume-result` wrapper (go `-09-d` §5), and an
`abandon-result` (py `-09-b` §2 item 2). Neither type exists.

**Sources.** py `-09-b` §3 item 6 (SA-PY-160, -161, -162) and §2 item 2; go `-09-f` §4 (A-CN-1, SA-PY-160, -161,
-162); rust `-09-d` §3 (A-CN-1); go `-09-d` §5. What each kernel does today, read in its source: §7.

---

## §2 From first principles

① **A refused request changes nothing.** A suspended entry is the only handle on work that could not complete.
`resume` spends it, and `abandon` discards it. A resume that cannot run, for a fault in its own bytes or for
authority it lacks, must leave the handle where it was. Then a corrected resume succeeds. So every refusal precedes
the delete. The request's own bytes are judged before the entry is read, because their answer depends on nothing the
peer holds. That is the reason core §5.2 gives for judging resource admission before handler resolution.

② **Bounds are fresh; identity is not.** A resume is a new root for the depth brake (§3.9), because it is often
*caused by* that brake, and it is new intent from the resumer. But a chain's id names the relationship, not a budget. Core §3.11
separates the two (*"identity, not a bound"*), and §3.10.5 makes a handler that knows the chain set it. The resumer
supplies bounds. It does not supply which chain the work belongs to: the suspended entry already says.

③ **A partial object means its absent members.** `system/bounds` has only optional members. Core §5.9 gives a default
for each member a peer must have. A request that names `budget` has chosen its budget and nothing else. Reading
`{budget: 7}` as *"no defaults"* leaves `ttl` absent on a dispatch that must have one. Reading it as *"defaults"*
discards the budget the resumer chose. Member by member is the only reading that keeps both. A present `0` is a value
the resumer chose, so it is kept.

④ **One merge.** The extension already has one merge, with one rule for collisions and one for a non-map. A second,
undefined one is a second answer to the same question. `resolution` is the resumer's dynamic data over the suspended
static params, which is exactly §2.1's *dynamic over static*. A value that is not a map cannot be merged by that rule,
and core §3.3 gives the code: `invalid_params` is the core's specific 400 for a handler judging its `params`, and a
spelling no code set defines is non-conformant.

⑤ **A delivery is authorized by the party that asked for it.** The token is minted because someone asked for a
delivery. For an advance that is the installer (§3.6a *Bounded by the installer*). For a resume it is the resumer,
whose capability the resumed dispatch already runs under (§3.7). Core §6.2 *Mints at a caller's request* is the one
rule for both. The mint is the one §3.6a defines. A resume adds no second mint and no second token shape.

---

## §3 The alternatives

| | mechanism | verdict |
|---|---|---|
| **R1-a** | effective target, then judge the request, then read the entry; every refusal before the delete | **adopted**. It is install's order (§3.2 step 1, then step 2's `invalid_params`) |
| R1-b | judge the request before the effective target | rejected. Install judges the target first. Two orders inside one handler give one bad request two codes |
| R1-c | read the entry, then judge the request | rejected. A request's own bytes would answer `404` or `not_suspended` at one path and `400` at another |
| **R2-a** | absent members from the defaults; `chain_id` from the entry; `chain_depth` 0 | **adopted** |
| R2-b | the request's `chain_id` when it carries one | rejected. §3.10.5's MUST names the chain the handler knows, and the resumer cannot move work to another chain's markers |
| R2-c | a fresh `chain_id` with `parent_chain_id` = the suspended one | rejected. Core §3.11 reserves `parent_chain_id` for a sub-chain that a continuation dispatches. A resume continues the same work |
| **R3-a** | §2.1's `shallow_merge`; non-map → `400 invalid_params` | **adopted** |
| R3-b | a new `invalid_resolution` code | rejected. No code set defines it (Appendix A included). `invalid_params` is the core's code for exactly this, and a new code would be a new site for one fact |
| R3-c | a non-map `resolution` replaces the params | rejected. It is not a merge, and it silently discards the suspended static params |
| **R4-a** | `mint_result_deliver_token`, attenuated from the resumer's capability, before the delete | **adopted** |
| R4-b | a `deliver_token` carried on `resume-request` | rejected. It adds a field. The token must name the servicing peer, which the resumer does not choose |
| R4-c | drop `deliver_to` from `resume-request` | rejected. It removes a working capability. §2.6 carries it and §5.3 relies on it |

---

## §4 Proposed text

### R1–R4 — §3.7, `handle_resume`

The pseudocode block is replaced by:

> ```
> handle_resume(ctx, params):
>   ; params is system/continuation/resume-request (§2.6)
>   ; Step 1: the suspended path. Resolve through the EFFECTIVE set
>   ; (ENTITY-CORE-PROTOCOL.md §5.2) — never ctx.resource.targets[0].
>   effective = effective_targets(ctx.resource, ctx.local_peer_id)
>   if len(effective) == 0:
>     return error(400, "path_required",
>       "resume requires a resource target (the suspended path)")
>   if len(effective) != 1:
>     return error(400, "ambiguous_resource",
>       "resume requires exactly one resource target (the suspended path)")
>   if is_pattern(effective[0]):
>     return error(400, "malformed_resource",
>       "resume requires a concrete path, not a pattern")
>   suspended_path = effective[0]
>
>   ; Step 2: judge the request before any suspended state is read or changed.
>   ; Every member against its declared type, through every type it names:
>   ; bounds as system/bounds, deliver_to as system/delivery-spec.
>   if not matches_type(params, "system/continuation/resume-request"):
>     return error(400, "invalid_params")
>   if params.resolution != null and not is_map(params.resolution):
>     return error(400, "invalid_params", "resolution must be a map")
>
>   ; Step 3: read the suspended entry
>   suspended = entity_tree.get(suspended_path)
>   if suspended is null:
>     return error(404, "not_found")
>   if suspended.type != "system/continuation/suspended":
>     return error(400, "not_suspended")
>
>   ; Step 4: build the EXECUTE from suspended state
>   bounds = {}
>   for member in system/bounds:
>     if params.bounds != null and member is present in params.bounds:
>       bounds[member] = params.bounds[member]        ; a present zero is a value
>     else if peer_defaults has member:
>       bounds[member] = peer_defaults[member]        ; ENTITY-CORE-PROTOCOL.md §5.9
>   bounds.chain_id    = suspended.data.chain_id      ; the chain the work belongs to (§3.10.5)
>   bounds.chain_depth = 0                            ; a fresh root (below)
>   execute = {
>     uri:       suspended.data.target
>     operation: suspended.data.operation
>     resource:  suspended.data.resource
>     params:    suspended.data.params
>     bounds:    bounds
>   }
>
>   ; Step 5: merge the resolution, as §2.1's Merge mode
>   if params.resolution != null:
>     base = suspended.data.params or {}              ; §2.1 Merge (empty scaffold)
>     if not is_map(base):
>       return error(400, "invalid_params",
>         "the suspended params are not a map; a resolution cannot merge into them")
>     execute.params = shallow_merge(base, params.resolution)   ; resolution keys win
>
>   ; Step 6: chain link, as §3.6 step 4. servicing_peer is the peer that
>   ; will execute this EXECUTE and therefore perform the delivery.
>   if params.deliver_to != null:
>     token = mint_result_deliver_token(params.deliver_to, servicing_peer)   ; §3.6a
>     if is_error(token): return token        ; beyond the resumer: 403 scope_exceeds_authority
>     execute.deliver_to    = params.deliver_to
>     execute.deliver_token = token
>
>   ; Step 7: every refusal is above this line. Delete the suspended entity.
>   entity_tree.put(suspended_path, null)
>
>   ; Dispatch under the RESUMER's presented capability — never under the
>   ; continuation handler's own grant (see below). Its response is resume's.
>   return dispatch(execute, capability: ctx.execute.data.capability)
> ```

After the pseudocode, before *"Resume dispatches under the resumer's capability"*, add:

> **A resume is judged before it consumes `[MUST]`.** The handler judges `params` against
> `system/continuation/resume-request` after the effective target and before it reads the suspended entry: every
> member against its declared type, through every type that type names. `ENTITY-CORE-PROTOCOL.md` §5.2 member types
> stops at `params.data`, which is this handler's to judge. A member that does not have its type, a `resolution` that
> is not a map, and a `resolution` given for suspended params that are not a map are each **`400 invalid_params`**.
> **Every refusal of a resume precedes the delete**, whether it judges the request, the entry, the merge or the
> `deliver_to`. A refused resume leaves the suspended entry bound, and a corrected resume runs it.
>
> **Bounds are the request's, member by member; the chain is the suspended one's `[MUST]`.** Each member that
> `params.bounds` carries is used as carried, and a present `0` is a value, not an absent member. Each member it does
> not carry takes the peer's default (`ENTITY-CORE-PROTOCOL.md` §5.9). A member with no default stays absent. Then
> `chain_id` is set to `suspended.data.chain_id`, whatever the request carries: the resumed dispatch belongs to the
> chain that was suspended (§3.10.5), and `chain_id` is identity, not a bound (`ENTITY-CORE-PROTOCOL.md` §3.11). Depth
> is reset (below), and correlation is not.
>
> **`resolution` merges as §2.1's Merge mode `[MUST]`.** `execute.params` becomes
> `shallow_merge(suspended.data.params, resolution)`: top-level key union, no recursion, and the resolution's keys win
> on collision. Absent suspended params merge as `{}`, as §2.1's *Merge (empty scaffold)* row does.
>
> **A resume's `deliver_to` carries its `deliver_token` `[MUST]`.** The handler mints it as §3.6 step 4 does, by
> `mint_result_deliver_token` (§3.6a), granted to the servicing peer. The token is minted because the resumer asked,
> so it is attenuated from the resumer's presented capability, as §3.6a's *Bounded by the installer* attenuates an
> install's (`ENTITY-CORE-PROTOCOL.md` §6.2 *Mints at a caller's request*). A `deliver_to` beyond the resumer's
> authority is refused **403 `scope_exceeds_authority`**. Without the token the receiver refuses the delivery
> (§3.6a; `EXTENSION-INBOX.md` §2.3).
>
> **What `resume` and `abandon` answer.** `resume` answers the response of the dispatch it makes. `abandon` answers
> `{abandoned: true, path}` (§3.8). §3.1 declares no output type for either, and neither has one.

The paragraph *"Resume roots `chain_depth` at 0 (normative)."* gains, after *"Otherwise a chain resumed after a depth
suspension re-suspends immediately."*:

> Its `chain_id` is not reset: the depth is a bound and restarts, and the chain is the suspended one (above).

### §5.3

*"The `resume` operation on the continuation handler (§3.7) reconstructs the EXECUTE from suspended state and
dispatches it with fresh bounds, under the resumer's presented capability."* becomes:

> The `resume` operation on the continuation handler (§3.7) judges the request, reconstructs the EXECUTE from
> suspended state and dispatches it with fresh bounds on the suspended chain's `chain_id`, under the resumer's
> presented capability. A refused resume leaves the suspended entry in place.

### §8.1

After the bullet *"Result deliver_token (v1.22, §3.6a): …"*, add:

> - **Resume (§3.7):** the request is judged before the suspended entry is read, a malformed member is `400
>   invalid_params`, and every refusal precedes the delete; absent `bounds` members take the peer defaults and
>   `chain_id` is the suspended entry's; `resolution` merges as §2.1's Merge mode, and a non-map is `400
>   invalid_params`; a `deliver_to` carries a `deliver_token` minted per §3.6a and bounded by the resumer's capability

---

## §5 Read, and unchanged

| home | what it says | here |
|---|---|---|
| §2.6 `resume-request` | `bounds`, `resolution`, `deliver_to`, all optional | **unchanged.** No field is added; R1 judges the type as written |
| §3.1 the manifest | `resume` and `abandon` declare an `input_type` and no `output_type` | **unchanged** (R5) |
| §3.6a `mint_result_deliver_token` | the one result-token mint: self-rooted at the host, granted to the servicing peer, one handler, path and operation | **unchanged.** R4 calls it as written, with §3.6a's own premise that `deliver_to.uri` is in the host peer's namespace. This proposal does not reopen which of core §6.2's rules a result token carries; it takes §3.6a's reading |
| §3.7 *Resume dispatches under the resumer's capability* | the dispatch presents the resumer's capability | **unchanged.** R4's attenuation reads the same capability |
| §3.8 `abandon` | effective target, read, type check, delete, `{abandoned: true, path}` | **unchanged.** It has no request members to judge (`abandon-request` has none) |
| §3.9 | depth is a fresh root at resume; `chain_id` stays stable | **unchanged.** R2 is what §3.7's pseudocode now says to agree with it |
| §3.10.5 | a handler on a known chain sets `bounds.chain_id` | **unchanged** |
| Appendix A | the engine's reserved codes; *"Impls MAY emit non-reserved codes for impl-specific engine failures"* | **unchanged.** That MAY reads engine failures bound as markers. A refusal of a `resume` request is a response at a 400 with a core default and a core specific (`invalid_params`), so core §3.3 governs it |
| §8.4 *Internal deliver token generation for same-peer chain dispatch (§3.6 step 4)* | implementation-defined | **unchanged.** R4 requires a token, as §8.1 already does; how a same-peer token is generated stays the implementation's |
| `SDK-EXTENSION-OPERATIONS` `resume` | `resume(continuation_id: string) → Status` | **unchanged.** The SDK signature is not the wire answer; R5 states the wire answer |

**A citation fault, noted and not fixed here.** §3.4's two references to *"§2.2 `result_merge`"* and *"§2.2 dispatch-mode
table"* name a table that is in §2.1. R3 cites §2.1. The fix is editorial and moves no requirement.

**Regions searched** for an existing definition of resume's order, its `merge`, its bounds fill or its token, by
subject (*resume*, *resolution*, *merge*, *peer_defaults*, *deliver_token* at resume, *invalid_resolution*):
- `specs/` and `guides/` of this corpus;
- `ENTITY-CORE-PROTOCOL` 0.8.4.13;
- `docs/proposals/` (active and implemented), for `handle_resume` and `resume-request`.

The only proposal that touches resume's text, the bounds-propagation proposal, set `chain_depth` 0 and nothing else.
The pre-split archive and the paper corpus were not searched. No region holds a definition of `merge`, a bounds fill,
or a resume token.

---

## §6 Conformance — requirements a check set must meet

Each row is driven **on the wire** through `system/continuation:resume`. The fixture is a suspended entry bound by
direct `tree:put` at `system/continuation/suspended/{id}` (§1.1 permits it), with a `chain_id` the request never
carries. The target is a handler that records the EXECUTE it received. A row's **control** shows the input is live, so
the refusal is the rule's and not a broken fixture.

| row | input | expected | control |
|---|---|---|---|
| **RESUME-BOUNDS-1** malformed `bounds` | ① `resume` with `bounds: 5`; ② with `bounds: {ttl: "x"}`; ③ as ①, at a path holding no entry | ①② `400 invalid_params`; the entry is still bound and the target received nothing. ③ `400 invalid_params`, not `404`: the request is judged before the entry is read | `resume` of the same entry with `bounds: {budget: 7}`: the target is dispatched, and the entry is gone |
| **RESUME-BOUNDS-2** partial `bounds` | `resume` with `bounds: {budget: 7, chain_id: "other"}` | the target's EXECUTE carries `budget` 7, the peer's default `ttl`, `chain_depth` 0, and `chain_id` = the suspended entry's, not `"other"` | `bounds: {budget: 9}`: `budget` 9 reaches the target, so the request's members are read |
| **RESUME-MERGE-1** non-map `resolution` | ① suspended `params: {a: 1, b: 1}`, `resolution: 5`; ② suspended `params: "x"`, `resolution: {b: 2}` | `400 invalid_params` for each; the entry is still bound and the target received nothing | suspended `params: {a: 1, b: 1}`, `resolution: {b: 2, c: 3}`: the target receives `{a: 1, b: 2, c: 3}` |
| **RESUME-DELIVER-1** `deliver_to` | ① the resumer's capability covers the inbox path `deliver_to` names; ② it does not | ① the result is delivered to `deliver_to`. The dispatched EXECUTE carries a `deliver_token` granted to the servicing peer for that one handler, path and operation, and the inbox accepts it. ② `403 scope_exceeds_authority`; the entry is still bound | ① is ②'s control. ①'s control is the resume without `deliver_to`: the response is the dispatch's own |

**What the rows do not reach.** Whether a resume answers the dispatch's response (R5) is asserted by every row's
control. No row distinguishes a token minted per §3.6a from one minted otherwise beyond the receiver accepting it.
§3.6a's own scope rows do that.

---

## §7 What moves, per peer

Read in each kernel's source, on disk 2026-12-09, at go (2026-12-09), rust (2026-12-09) and py (2026-12-09) (each worktree
clean). **Read, not run:** no row above has been driven anywhere.

| | go `ext/continuation/resume.go` `handleResume` | rust `extensions/continuation/src/lib.rs` `handle_resume` | py `entity_handlers/continuation.py` `_handle_resume` |
|---|---|---|---|
| **R1** order | decodes the request first, then the path, then reads. The path check moves ahead of the decode | reads the entry, then decodes `resolution` and `bounds`. **Moves:** judge before the read | reads the entry (`_resolve_suspended`), then judges `bounds`. **Moves:** judge before the read |
| **R1** nothing consumed | every request refusal precedes `TreeRemove` | every refusal precedes `unbind` | every refusal precedes the delete |
| **R2** partial `bounds` | the request's `bounds` as given (`WithBounds`); the fill is the dispatcher's (reported *"same"* as py, go `-09-f` §4) | `requested_bounds.unwrap_or_default()`; the fill is not read | `Bounds.from_dict(...).apply_defaults()` |
| **R2** `chain_id` | **moves:** the request's or a generated one, never `suspended.ChainID` | **moves:** same | **moves:** same |
| **R3** | `mergeResolution`; non-map → `400 invalid_resolution`; absent params → the resolution replaces them. **Moves:** `invalid_params`; a non-map over absent params is refused | `merge_resolution`; a non-map on either side keeps the params unmerged, and absent params take the resolution whole. **Moves:** refuse both | `_merge_resolution` onto `{}`; `400 invalid_params`. **Holds** |
| **R4** bound | `boundDeliverToByInstaller` before the delete. **Holds** | `bound_deliver_to` before the delete. **Holds** | `_bound_deliver_to_by_installer` before the delete. **Holds** |
| **R4** token | the dispatcher mints on every dispatch carrying `deliver_to` (`mintDeliverToken`, `core/protocol/local.go`), but after `TreeRemove`. **Moves:** a mint refusal comes before the delete | `deliver_to` is passed to `execute_fn`; whether that mints a token was not read | `_servicing_delivery` mints for a cross-peer target after the delete; a local target is delivered by this host. **Moves:** the mint comes before the delete |
| **R5** | returns the dispatch's response; `abandon` answers `primitive/any`. **Holds** | returns the dispatch's result. **Holds** | dropped its `resume-result` and `abandon-result` types (py `-09-b` §2 item 2). **Holds** |

**For R4, that a token is minted is read in source at go and py and is unmeasured at all three.** No row drives a
resume with `deliver_to` to a receiver. Both seats report bounding `deliver_to` by the resumer's capability (go `-09-f`
§4 SA-PY-162).

**Seen while reading, and not this proposal's.** At rust, a resume path holding no entry reaches
`HandlerError::Internal("not found")`, which rust's response mapping answers `500 internal_error`. §3.7 answers `404
not_found`. At go, an absent resource answers `400 invalid_params` where §3.7 answers `path_required`. Both are against
landed text, and both are routed as findings.

**A check set's existing rows.** go's `continuations.resume_dispatches_under_the_requests_bounds` asserts the
request's `bounds` reach the target. It is unchanged unless it asserts the target's `chain_id`. A row asserting a
generated or request-supplied `chain_id` on a resumed dispatch now asserts the opposite of R2.

---

## §8 Review — the seven questions

1. **Rules added and removed.**

   | rule | landed sentence it replaces |
   |---|---|
   | R1 order and nothing consumed | none. The pseudocode had no judgment step. This is an addition |
   | R2 member-by-member fill | `bounds: root_chain_depth_0(params.bounds or peer_defaults)`, a reading the text left open |
   | R2 `chain_id` from the entry | the same line, which minted a fresh id against §3.10.5's MUST. A correction toward landed text, not a reversal |
   | R3 Merge mode, `invalid_params` | `merge(execute.params, params.resolution)`, undefined |
   | R4 the token | `execute.deliver_to = params.deliver_to` with no token. This applies §3.6a and §8.1 to the one site that skipped them |
   | R5 | none. A statement of §3.7's `return dispatch(...)` and §3.8's `return` |

2. **Remove-one.**
   - Without R1, a resume with a bad `bounds` consumes the only handle on the work, and one bad request answers `400`
     at one peer and `404` at another.
   - Without R2's fill, `{budget: 7}` is two dispatches at two peers.
   - Without R2's `chain_id`, a resumed chain's failures land under an id nobody holds.
   - Without R3, one input is `invalid_params`, `invalid_resolution` or silently unmerged, at three peers.
   - Without R4, every resume with `deliver_to` is refused at a conformant receiver.
   - Without R5, a kernel can answer with a type no spec defines, as two did.
3. **Derivation.** No new mechanism. The rules rest on `system/continuation:resume`, whose parameter is
   `resume-request`. The capability is the resumer's, presented on the request. The rest is existing pieces: core
   §5.2's handler judgment, core §5.9's defaults, §2.1's `shallow_merge`, §3.6a's mint, core §6.2's attenuation, and
   core §3.3's `invalid_params`. Every term used is owned at or below this extension. *Servicing peer* is §3.6a's, and
   *chain* is core §3.11's.
4. **Defect first.** §1. ④ is a landed contradiction: §3.7 against §3.6a, §8.1 and `EXTENSION-INBOX` §2.3. ② is a
   landed contradiction: §3.7 against §3.10.5. ① and ③ are undefined text that three kernels each read their own way
   (§7).
5. **The ledger.** `[MUST]`: +4 paragraphs under §3.7 and one §8.1 bullet that restates them. Removed: two undefined
   expressions (`params.bounds or peer_defaults`, `merge`). No code, field or type is added.
6. **Reduction verdict.** Merge, not add. R3 is §2.1's merge, R4 is §3.6 step 4's mint, R2's `chain_id` is
   §3.10.5's rule, and R1's order is install's order (§3.2). Searched: §5.
7. **Band and regime.** Band A: one request must get one answer at every peer. The regime is protocol correctness,
   and R4 is also authority: a token minted on a caller's behalf. No configuration space; no wire field.

---

## §9 Amendment 1 — 2026-12-10: a `deliver_to` no host can mint for is `400` before anything is consumed, an entry that is not §2.4's type is not suspended, and `original_author` is who began the chain

Three kernels built DRAFT 1 and read it where it named one case and was silent on its neighbours: go `-09-h` §4
(R-N1…R-N4), rust `-09-e` §6 item 3 (A-RS-1), py `-09-c` §3 items 3, 4, 10 (SA-PY-165, SA-PY-166). Each was ruled once.
**Where §9 replaces DRAFT 1's text, §9 governs; everywhere else DRAFT 1 stands.**

### §9.1 A `deliver_to` on another peer's inbox is `400 missing_deliver_token`, before anything is consumed (R-N4, A-RS-1 (2), SA-PY-165)

**What DRAFT 1 left open.** R4 calls `mint_result_deliver_token` and refuses a `deliver_to` beyond the resumer's
authority `403 scope_exceeds_authority`. It does not say what happens when `deliver_to` names an inbox on another peer.
Built three ways: go and rust refuse `400 missing_deliver_token` before the delete; py refuses `403
scope_exceeds_authority`, from *Bounded by the installer*'s subset test.

**Ruled: `400 missing_deliver_token`.** §3.6a's mint rests on a premise it states as a comment: the host mints *"from
its own authority over the inbox it owns. deliver_to.uri is in the host peer's namespace."* An inbox on another peer is
not one the host owns, so **no token this host can mint is one the receiver accepts**. That is a property of the
request, not of the caller's capability. Py's `403` comes from the subset test, so a caller holding `*` passes it, and
the host then mints a token the receiver refuses (§3.6a's last paragraph). A `deliver_to` that nothing on this road can
supply a token for is `EXTENSION-INBOX` §2.3's own condition, answered before anything is consumed. `403` would say the
caller lacked a permission; no permission would help.

§3.6a gains, as the first bullet after the pseudocode:

> - **The inbox is the host's `[MUST]`.** The host mints from its own authority over an inbox it owns, so a
>   `deliver_to` whose `uri` is not in the host peer's namespace has no token this host can produce. It is refused
>   **`400 missing_deliver_token`** (`EXTENSION-INBOX.md` §2.3) wherever a `deliver_to` is taken for a later mint (an
>   install, §3.2, and a resume, §3.7), **before anything is stored or consumed, and before *Bounded by the installer*
>   reads the caller's authority.** No capability makes it mintable: a caller whose authority covers every path still
>   asks for a token the receiver refuses.

**For a reader who wants the result at another peer** (informative, not proposed text). Only that inbox's owner can
authorize a delivery into it: the owner mints the token, granted to the peer that will deliver (`EXTENSION-INBOX` §1.1,
§5.1), and the caller obtains it from that owner and carries it. `resume-request` has no member to carry one, so today
the road is to deliver to the resumer's own inbox and forward from there, under a grant the other peer gave. A
`deliver_token` member on `resume-request` would be a proposal of its own, with a use case; DRAFT 1's R4-b rejected
it for a different reason (the servicing peer is not the resumer's choice), and that stands for a token the host mints.

### §9.2 An entry that does not satisfy §2.4's type is not a suspended continuation (R-N3, A-RS-1 (3), py §3 item 10)

**What DRAFT 1 left open.** Step 3 tests the entry's type name only. An entry carrying that name with no `chain_id`,
which §2.4 requires, reached three answers: go generates a fresh id, rust likewise and asked for the fallback to be
stated or the entry refused, py does nothing special.

**Ruled: `400 not_suspended`, before the delete.** `chain_id` is required by §2.4's type, and it is **identity**, not a
bound (core §3.11). A fresh one invents an identity the work never had, which is what R2 removed from the request's side.
Only a `tree:put` can produce such an entry (§1.1), so a fresh id would let its writer move work out of its chain. An
entry that does not satisfy the type is not a suspended continuation, whatever its type name says.

Step 3's type test becomes:

```
  if suspended.type != "system/continuation/suspended"
     or not matches_type(suspended.data, "system/continuation/suspended"):   ; §2.4, every required member
    return error(400, "not_suspended")
```

and R1's paragraph *A resume is judged before it consumes* gains: *"An entry whose data does not satisfy §2.4's type,
a missing `chain_id`, `original_author` or `suspended_at` included, is `400 not_suspended`."*

### §9.3 Whose `original_author`, and when `suspended_at` (SA-PY-166)

**Asked by py**, about a suspension written during an `advance`: py wrote none at the depth brake and now writes the
propagated author. Rust's depth-brake suspension writes neither member (read by py on disk), so under §9.2 a resume
refuses rust's own suspensions.

**Ruled.** §2.4's *"`original_author` identifies who initiated the chain"* means **the author of the request that began
the chain, carried with the chain**. It is never the continuation handler, and it is the peer only when the peer's own
act began the chain. `suspended_at` is the time the suspension was written. §2.4's last paragraph gains:

> `original_author` is the author of the request that began the chain, as the chain carries it: never the handler that
> writes the suspension, and the peer itself only when the peer's own act began the chain. `suspended_at` is when the
> entry was written. **Whoever writes a suspended entry writes every member the type requires `[MUST]`**: the dispatch
> layer at a depth or bound suspension (§3.9), the continuation handler during an advance (§3.3), and any handler that
> preserves an error. An entry missing one is not suspended (§3.7).

### §9.4 The MUST binds the refusal, not when the bytes are made (A-RS-1 (1))

DRAFT 1's R4 says the token is *"Minted before the delete"*. Rust's handler holds no key: every refusal is judged before
the delete and the signature is made after. **The property is *a refused resume consumes nothing*,** so the MUST binds
the refusal. Every refusal, *cannot mint* included, precedes the delete. When the token's bytes are made and signed is
the kernel's.

DRAFT 1's step 6 comment and R4 paragraph read:

```
  ; Step 6: chain link, as §3.6 step 4. Every refusal the mint can give is
  ; decided here, before the delete; when the token's bytes are signed is
  ; the kernel's.
```

> … A `deliver_to` beyond the resumer's authority is refused **403 `scope_exceeds_authority`**. **Every refusal the mint
> can give precedes the delete; when the token is signed is the implementation's.** …

§0's R4 row, *"Minted before the delete"*, reads *"Every refusal precedes the delete"*.

### §9.5 Step 2, with §9.1's check

DRAFT 1's step 2 gains, after the `resolution` test:

```
  ; §3.6a: a deliver_to on an inbox this host does not own has no token this
  ; host can mint. A property of the request: judged here, before the entry
  ; is read and before the resumer's authority is.
  if params.deliver_to != null and not in_namespace(params.deliver_to.uri, ctx.local_peer_id):
    return error(400, "missing_deliver_token")
```

### §9.6 Rows

**RESUME-BOUNDS-2 names its recording target (R-N1).** The target is a handler that records the EXECUTE it received,
as received: a test handler the check set registers for the row. A read one advance hop later does not meet the row for
`ttl`, because §3.6 step 6 seeds `ttl` there, and a defaulted `ttl` and a carried one cannot be told apart. **A member
with no default stays absent (R-N2, confirmed):** the row asserts no member the peer has no default for.

| row | input | expected | control |
|---|---|---|---|
| **RESUME-DELIVER-1** (gains ③) | ③ `deliver_to` names an inbox on another peer; the resumer's capability covers every path | **`400 missing_deliver_token`**; the entry is still bound and the target received nothing. ③ at a path holding no entry is also `400 missing_deliver_token`, not `404` | ① |
| **INSTALL-DELIVER-1** (new) | `install` of a forward continuation whose `deliver_to` names an inbox on another peer; the installer's capability covers every path | **`400 missing_deliver_token`**; nothing is stored at the install path | the same with `deliver_to` on the host's own inbox: installed |
| **RESUME-CHAIN-1** (new) | the fixture entry with no `chain_id`, bound by `tree:put` | **`400 not_suspended`**; the entry is still bound and the target received nothing | the same entry with a `chain_id`: dispatched, on that `chain_id` |
| **RESUME-AUTHOR-1** (new) | a chain begun by a request from author X reaches the depth brake during a continuation's advance, and is suspended | the suspended entry carries `original_author` = X's identity hash and a `suspended_at`; a `resume` of it is not refused `not_suspended` | — (the resume is the control) |

### §9.7 What moves, per kernel, and the fold condition

Read in the three packets named in §9; the source is re-read at the fold.

| kernel | moves |
|---|---|
| go | an entry with no `chain_id` is `400 not_suspended` (§9.2), not a fresh id |
| rust | the same (§9.2); the depth-brake suspension writes `original_author` and `suspended_at` (§9.3) |
| py | a foreign `deliver_to` is `400 missing_deliver_token`, not `403` (§9.1); adds §9.2's check |

**Fold condition**, replacing the Status line's: two implementations have built R1–R4 and §9, and rows RESUME-BOUNDS-1,
-2, RESUME-MERGE-1, RESUME-DELIVER-1, INSTALL-DELIVER-1, RESUME-CHAIN-1 and RESUME-AUTHOR-1 agree at them.

### §9.8 The header, corrected

**Target** gains §2.4 (the `original_author` paragraph, §9.3) and §3.6a (the premise as a check, §9.1). **State**: no
new type, field, operation or code; `missing_deliver_token` (`EXTENSION-INBOX` §2.3) is answered at two more sites.

### §9.9 Review — the seven questions, for the delta

1. **Rules added and removed.** Added: §3.6a's premise as a check; *whoever writes a suspended entry writes every
   required member*. Restated: step 3's type test (data, not name), R4's timing (the refusal, not the bytes). Removed:
   nothing.
2. **Remove-one.** Without §9.1, a caller holding `*` gets a token the receiver refuses, after the entry is spent.
   Without §9.2, a `tree:put` writer moves work to a chain of its choosing. Without §9.3, a kernel's own depth
   suspension is refused at resume. Without §9.4, a kernel with no key cannot conform.
3. **Derivation.** §3.6a's own premise; core §3.11's *identity, not a bound*; §2.4's type. Nothing new.
4. **Defect first.** Each change answers a reading a kernel built (§9's heading).
5. **The ledger.** `[MUST]` +2 (the premise check; writing every member). One code at two new sites.
6. **Reduction verdict.** Merge: a premise stated as a comment becomes the check that enforces it.
7. **Band and regime.** Band A, protocol correctness and authority. No configuration space; no wire field.

## §10 Amendment 2 — 2026-12-10: `original_author` is per peer, and `install` judges the chain an advance mints under

Origin: py `-10-a` §4 items 2 and 4 (SA-PY-177, SA-PY-178). **§9 stands.**

### §10.1 `original_author` is per peer (SA-PY-177)

§9.3 says *"the author of the request that began the chain, as the chain carries it"*. `system/bounds` carries
`chain_id` and `chain_depth`, and no author. **Ruled: the record is the peer's own view, and nothing new is carried.**
A `bounds` member naming the author would be a claim the sender makes and the receiver cannot verify, and nothing in
this extension authorizes on `original_author` (§2.4: it *"identifies"*). What a peer can verify is the author of each
request it receives. So §9.3's added sentence, *"`original_author` is the author of the request that began the chain,
as the chain carries it"*, becomes:

> `original_author` is the verified author of the first request of the chain **at this peer**: the request this peer
> received, or its own act, that carried the chain's `chain_id` first. On a peer the chain crossed into, that is the
> peer that sent it there.

How long a peer remembers the first author of a chain is the peer's choice. A `resume` seeds it from the entry. That is
py's reading as built, and RESUME-AUTHOR-1, driven at one peer, does not move.

### §10.2 `install` judges the chain an advance will mint under (SA-PY-178)

At an advance, `-N` rule 4 reads the `dispatch_capability` (`-N` Am. 2, reading (e)). At `install` nothing does. So a
`dispatch_capability` whose chain denies a child passes `install`, and then every delivery is lost to a
`capability_denied` the caller never sees. **Ruled: `install` refuses what every advance would refuse.** §3.2 gains,
after the R1 creator-authorization check (step 4):

> **When the continuation carries a `deliver_to`, `install` runs `-N` rule 4's caveat check for the
> `dispatch_capability`'s chain, with the result `deliver_token` in the child's place `[MUST]`. Where it denies,
> `install` is refused `403 capability_denied` and stores nothing.** The token is minted at each advance (§3.6a). This
> check only moves to `install` a refusal that each advance would otherwise make where the caller cannot see it.

| row | input | expected | control |
|---|---|---|---|
| **INSTALL-CAVEAT-1** | `install` of a continuation with a `deliver_to` on the host's inbox, whose `dispatch_capability` carries `{no_delegation: true}` | **`403 capability_denied`**; nothing is stored | the same `dispatch_capability` without the caveat → `200` |

**For build. It does not hold this draft's fold**, which §9.7 states. It is a refusal moved earlier, not one changed.

| kernel | moves |
|---|---|
| go, py, rust | `install` with a `deliver_to` judges the `dispatch_capability`'s chain (INSTALL-CAVEAT-1) |

## §11 Amendment 3 — 2026-12-10: the chain INSTALL-CAVEAT-1 judges is the one the advance would mint under

**Origin.** A kernel's interim reading from building §10.2. §10.2 places `-N` rule 4's caveat check for the
`dispatch_capability`'s chain after step 4, whose chain is read from the request's `included` only. It does not say
whether the check follows a root's `minted_under` or reads the store, nor whether the peer's own install is judged.

**Landed:** `ENTITY-CORE-PROTOCOL` §6.2 *Mints at a caller's request* and §5.7, as `-N` proposes rule 4. The caveat
check reads the chain the mint stands under, which for stored authority is the chain its `minted_under` names. §10.2's
reason is to refuse at install what the advance would refuse. This is how this draft uses that rule, and core is not
touched.

**Ruled: as the kernel built it.**
- **The chain is resolved exactly as the advance's mint will resolve it** (the request's `included`, then what the
  peer holds, following a root's `minted_under`). The point of §10.2 is that `install` refuses what the advance would
  deny. A different resolution would let the two disagree, and then the refusal would reach only a party who cannot
  act on it.
- **Every install with a `deliver_to` is judged, the peer's own included.** The chain judged is the
  `dispatch_capability`'s, not the installing act's, so who installs does not change it.
- The check runs before §3.6a's *Bounded by the installer*, so a pattern `deliver_to` under a denying chain answers
  `403 capability_denied`.

**Proposed text.** §10.2's sentence gains: *"The chain is resolved as the advance's mint resolves it, and the check
applies to every install that carries a `deliver_to`, the peer's own included."*
