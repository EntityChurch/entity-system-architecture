# PROPOSAL — every handler says what a request asks of a grant entry, and a query names its scope

**Status:** FOLDED 2026-12-15 as `EXTENSION-QUERY` 1.13, `EXTENSION-COMPUTE` 3.42 and `EXTENSION-SUBSTITUTE` 1.6, with core `-P` at `ENTITY-CORE-PROTOCOL` 0.8.4.16 (§8). DRAFT 3, Amendment 2 — 2026-12-14, with core `-P` DRAFT 4. The fold waits for both builds and
for a model run over these handler readings, and goes out with `-P`. **Amendment 2 (§7)** reads an ask at most at the
peer's default, so an ask no entry can grant does not let order pick the entry; a peer that keeps no content-store
index answers `501 unsupported_scope`; and `C-P-5`'s negative arm is the install's refusal. **Amendment 1 (§6)** states two readings an
implementation's build of DRAFT 3 surfaced: a content-store query's named types are admitted by `content_store_types`
too, and install records its content-store ask for its re-evaluations. DRAFT 3 amends DRAFT 2 in place. A model run of `-P` found that three landed readings
let a delegate exceed its holder, by adding a `constraints` key that §5.6 allows a child to add. COMPUTE's limits have no
ceiling when present (§2). QUERY's `max_results` has none either, and QUERY admits the content store only when
`type_scope` is present (§1). `-P` DRAFT 4 §1a now forbids that reading for every handler. DRAFT 2 entrenched the COMPUTE
shape in `C-P-4`. The same run found that COMPUTE's content-store ask cannot see a lookup reached at run time, so the
request now names it (§2). An implementation's build asked what `count` asks and whether a named glob `type_filter`
refuses (§1.2). Review of DRAFT 1 found: COMPUTE's depth had no ask a request could state, and an
evaluation was bounded at the authorizing entry's own limit, so a larger entry was hidden by order (§2); the
enumeration missed SUBSTITUTE §8, which reads the matched entry's `constraints` (§2a); the narrowing fallback's answer
depends on order and no check said so (`Q-P-6`); and moving `scope` onto the request changes what an existing
content-store grant answers, silently (§1.6).
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extensions.
**Target:** `EXTENSION-QUERY` 1.13 · `EXTENSION-COMPUTE` 3.42 · `EXTENSION-SUBSTITUTE` 1.6.
**Proposes:** for each landed extension whose handler reads a grant entry's `allowances` or `constraints`, what a request
asks for when it names nothing and which terms refuse or narrow, as core
`PROPOSAL-POST-0.8.4-P-AN-ENTRY-THAT-GRANTS-NOTHING-FOR-AN-ACCESS-NEVER-HIDES-ONE-THAT-DOES` DRAFT 4 §1 requires, read
so that delegation cannot widen it (its §1a). New request fields: QUERY's `scope`, and COMPUTE's `max_depth` and
`content_store_access`. One new allowance: QUERY's `content_store_types`. SUBSTITUTE declares the constraint keys §8
already reads, and their types.
**Rests on:** core §3.6 (`allowances`, `constraints`; absent is the most restricted mode; as `-P` DRAFT 4 §1a amends it, a
key's presence never widens) · core §5.2 as `-P` DRAFT 4 amends it (the authorizing entry is the first that admits what
the request asks for; an access an entry admits is bounded at the ask) · core §5.6 (`grant_covered_by`;
delegation keeps a key's value) · `EXTENSION-QUERY` §5.2, §5.4, §5.5 · `EXTENSION-COMPUTE` §4.2, §5.2, §5.5, §9.3 · `EXTENSION-SUBSTITUTE` §3, §8.
**Configuration space:** no change.
**Also amended, in their own drafts:** `host/process` (its proposal's Amendment 7, §18) and WORKLOAD (its proposal's
Amendment 7, §15). Neither is landed, so their rules stay in their own drafts.

## §0 Why

Core `-P` (DRAFT 3 onward) makes the authorizing entry the first that admits everything the request asks for, and requires each
handler to say, for each term it reads, what a request asks for when it names nothing and whether the term refuses or
narrows. Without that, "admits" has no meaning for the handler and the order of entries decides again.

**QUERY cannot satisfy it as written.** It takes `scope` from the entry (`allowances.scope or "tree"`): the request
never says whether it is a tree query or a content-store query, so the entry decides what the request means, which
`-P` forbids. It also clamps by the first entry's `max_results` and filters by the first entry's `type_scope`, so a
later entry that grants more is never reached however the caller words the query.

**What this does not do:** judge each result over the whole grant. The 12-14 audit proposed it for `type_scope`. It
mixes terms across entries: an entry admitting `app/secret` with `max_results: 1` beside one admitting `app/user` with
`max_results: 1000` would answer up to 1000 results including secrets, a combination neither granter wrote. One entry
authorizes the query, and its terms apply whole. A result's **path** check stays per result over the whole capability,
as today, because reading that path is a separate access the tree handler authorizes.

## §1 `EXTENSION-QUERY` 1.13

### 1.1 The expression names its scope

§4's `system/query/expression` gains:

```
    scope:             {type_ref: "primitive/string", optional: true}
                       ; "tree" (default) or "content_store". Which entities the query
                       ; may return (§5.5.2). Any other value: 400 invalid_scope.
```

### 1.2 What a query asks of an entry `[MUST]`

New paragraph at the head of §5.5, after its first:

> **What a query asks for, and what an entry's terms do with it** (ENTITY-CORE-PROTOCOL.md §5.2: the authorizing entry
> is the first that admits everything the request asks for). A query asks for:
>
> | term | the query asks for | the entry's term | kind |
> |---|---|---|---|
> | scope | `expression.scope`, or `"tree"` | `"tree"` is admitted by every passing entry. `"content_store"` is admitted only by an entry whose `allowances.scope` is `"content_store"` **and** which carries `allowances.content_store_types`, an id-scope of the types it may return without a path | refuses |
> | types | `expression.type_filter`, or every type (`"*"`) | `constraints.type_scope` admits it when it covers every type the filter matches, a glob filter included; absent admits every type. **For a content-store query, `allowances.content_store_types` must also cover every type the filter matches.** A result with no path is returned only when `allowances.content_store_types` covers its type | refuses when `type_filter` is named, both terms; **narrows** (filters results, step 6a) when it is not |
> | count | `expression.limit`, or `DEFAULT_QUERY_LIMIT`; **at most `MAX_QUERY_LIMIT`** (Amendment 2) | `constraints.max_results`, read as `MAX_QUERY_LIMIT` when absent **or larger**, admits it when it is at least that | narrows (clamps, step 8) |
>
> The terms of the authorizing entry apply whole: one entry's `type_scope` and `max_results`, never one entry's of each.
> When no passing entry admits the query, the answer is the first passing entry's: `scope_not_authorized`,
> `content_store_requires_types` or `type_not_authorized`, in the table's order. **`count` asks no count**: it returns a
> number and ignores `limit` (§5.3), so `max_results` neither admits nor narrows it. **A named glob `type_filter` that
> `type_scope` covers only in part is refused, not filtered**: the caller named the types it asks for, and an entry that
> excludes one of them does not admit the ask. A caller that wants whatever its grant allows names no `type_filter`.
>
> **An unreadable `content_store_types`** (an unknown field inside the id-scope, or not an id-scope) **is read as
> absent** (core `-P` §1a, as Amendment 1 states it): a content-store query is refused `content_store_requires_types`,
> and the entry's other terms still grant what they grant. An unreadable `type_scope` or `max_results` still makes the
> entry unreadable for QUERY, as any constraint does.
>
> **Why the content store is an allowance and not a constraint's presence.** Core §5.6 lets a delegate add a
> `constraints` key and never an `allowances` key (core §3.6, as amended). When `type_scope`'s presence admitted the
> content store, a holder that was refused it could delegate the same entry plus `type_scope: {include: ["*"]}` and the
> delegate read every type. The types a granter opens to pathless reads are now part of what it grants.

### 1.3 §5.2's algorithm

Step 1 becomes:

```
  ; 1. The authorizing entry (ENTITY-CORE-PROTOCOL.md §5.2). `ctx.passing` is the
  ;    entries check_permission passed, in order. The query asks for its scope,
  ;    its types and its count (§5.5's table); absent fields ask for the defaults.
  scope = expression.scope or "tree"
  if scope not in ["tree", "content_store"]:
    return error(400, "invalid_scope")
  asked_types = expression.type_filter or "*"
  asked_count = min(expression.limit or DEFAULT_QUERY_LIMIT, MAX_QUERY_LIMIT)  ; Amendment 2
  entry = first e in ctx.passing where
            admits_scope(e, scope) and admits_types(e, asked_types)
            and admits_count(e, asked_count)
  if entry is null:                       ; none admits as asked: a narrowing term
    entry = first e in ctx.passing where  ; may narrow, a refusing one may not
              admits_scope(e, scope)
              and (expression.type_filter is null or admits_types(e, asked_types))
  if entry is null:
    return refusal_of(ctx.passing[0], scope, expression.type_filter)  ; §5.5's order
  constraints = entry.constraints or {}
```

Steps 2 and 3 are removed: they are `admits_scope` and `admits_types` and are decided in step 1. For a content-store
query `admits_types` reads both `constraints.type_scope` and `allowances.content_store_types` (§1.2's `types` row);
otherwise an entry whose `content_store_types` omits a named type would admit the query and drop that type's pathless
results, and the entries' order would decide whether the caller sees them. Step 6a reads
`constraints.type_scope` of `entry`, as today, and drops a result with no path whose type `entry`'s
`allowances.content_store_types` does not cover. Step 8 reads:

```
  ; 8. Apply limits. A present max_results above MAX_QUERY_LIMIT is MAX_QUERY_LIMIT
  ;    (core §3.6: a constraint never admits more than its absence).
  cap = min(constraints.max_results or MAX_QUERY_LIMIT, MAX_QUERY_LIMIT)
  effective_limit = min(expression.limit or DEFAULT_QUERY_LIMIT, cap)
```

The implementation note *"Constraint and allowance access (step 1)"* is replaced by:

> **The authorizing entry (step 1).** The handler needs the entries `check_permission` passed, in order (`ctx.passing`),
> or re-runs that loop over the same request and keeps them. It never selects an entry by matching grant dimensions
> itself. Each result's read (step 6b) is a separate access with its own entry, judged by `check_caller_path` over the
> whole capability.

### 1.4 §5.4 and §5.5.2

- §5.4 gains `400 invalid_scope` (*`scope` is not `"tree"` or `"content_store"`*) and `403 scope_not_authorized`
  (*the query names `scope: "content_store"` and the first passing entry carries no `allowances.scope:
  "content_store"`*). `content_store_requires_type_scope` is replaced by **`content_store_requires_types`**: *the query
  names `scope: "content_store"` and the first passing entry carries `allowances.scope: "content_store"` and no
  `allowances.content_store_types`.*
- §5.5.1's allowance type gains `content_store_types: {type_ref: "system/capability/id-scope", optional: true}`, *"the
  types a content-store query may return without a path; read only beside `scope: "content_store"`"*.
- §5.5.2's *"Tree scope (default). No `allowances`, or `allowances.scope` absent."* reads *"The query names no `scope`,
  or `scope: "tree"`."* *"Content store scope. `allowances.scope: "content_store"`."* reads *"The query names `scope:
  "content_store"`, and an entry admits it only with `allowances.scope: "content_store"` and
  `allowances.content_store_types`."* Its rationale (*"the granter must explicitly declare which types are accessible
  without path filtering"*) stands, and now the declaration is one a delegate cannot add. The table's *Default* row reads
  *"the query names no scope" / "the query names it, and the entry carries both allowances"*.
- §5.5.4: the key-retention line names `max_results` and `type_scope`, the key-containment line adds
  `content_store_types`, and the relaxation bullet *"`max_results`: … Null (unlimited) can delegate to any value"* reads
  *"`max_results`: delegated value MUST be at most the parent's, an absent one counting as `MAX_QUERY_LIMIT`"*. An
  absent `max_results` is `MAX_QUERY_LIMIT`, never unlimited (step 8).
- §5.4 gains **`501 unsupported_scope`** (Amendment 2): *the query names `scope: "content_store"`, an entry admits it,
  and this peer does not support content-store queries (§3.1)*. It is answered after admission, never a `200` carrying
  tree-bound results only.
- §8's statements that `content_store` maintenance is MUST *"when the implementation supports `allowances.scope:
  "content_store"` queries"* read *"supports `scope: "content_store"` queries"*.

### 1.5 Checks

- **`Q-P-1`** `[{find, type_scope: ["app/user"]}, {find}]`, `find` with no `type_filter`: results of every type. Control:
  the second entry removed → `app/user` only.
- **`Q-P-2`** `[{find, max_results: 10}, {find, max_results: 1000}]`, `find` naming `limit: 50`: up to 50. Control: the
  second entry removed → up to 10.
- **`Q-P-3`** `[{find, max_results: 1, type_scope: ["app/secret"]}, {find, max_results: 1000, type_scope: ["app/user"]}]`,
  `find` naming `type_filter: "app/secret"`, `limit: 500`: at most 1 result, every one `app/secret`.
- **`Q-P-4`** `[{find}, {find, allowances: {scope: "content_store", content_store_types: ["*"]}}]`, `find` naming `scope:
  "content_store"`: admitted, pathless results returned. Reversed: the same. A query naming no `scope` against the
  second entry alone returns tree-bound results only.
- **`Q-P-5`** `[{find}]`, `find` naming `scope: "content_store"`: `403 scope_not_authorized`. `scope: "disk"`: `400
  invalid_scope`.
- **`Q-P-6`** `Q-P-3`'s grant, `find` naming **no** `type_filter` and `limit: 500`: no entry admits every type, the first
  admits everything else, so at most 1 result, every one `app/secret`. Reversed: up to 500, every one `app/user`. Both
  are the rule working (core `-P` P-8): a caller that names `type_filter` gets an answer order cannot change.
- **`Q-P-7`** (core `-P` §1a) holder `[{find, allowances: {scope: "content_store"}}]` delegates `[{find, allowances:
  {scope: "content_store"}, constraints: {type_scope: {include: ["*"]}}}]`; each runs `find` naming `scope:
  "content_store"`: both `403 content_store_requires_types`. Landed QUERY admits the delegate.
- **`Q-P-8`** (core `-P` §1a) `[{find, max_results: 1000000}]`, `find` naming `limit: 50000` over more than 10,000
  matches: at most 10,000 results (`MAX_QUERY_LIMIT`). Landed QUERY answers 50,000.
- **`Q-P-9`** `[{find, type_scope: {include: ["app/*"], exclude: ["app/secret"]}}]`, `find` naming `type_filter:
  "app/*"`: `403 type_not_authorized`. Naming no `type_filter`: admitted, no `app/secret` result. `count` naming
  `limit: 5` under `[{count, max_results: 1}]` over 3 matches: `3`.
- **`Q-P-10`** (Amendment 1) `[{find, allowances: {scope: "content_store", content_store_types: ["app/user"]}}, {find,
  allowances: {scope: "content_store", content_store_types: ["*"]}}]` over a pathless `app/secret`, `find` naming
  `scope: "content_store"`, `type_filter: "app/secret"`: the pathless `app/secret` is returned. Reversed: the same.
  Control: the first entry alone → `403 type_not_authorized`, and the same for a named `type_filter: "app/*"`.

### 1.6 What changes for a grant written today

**A grant whose entry carries `allowances.scope: "content_store"` no longer makes a query that names no `scope` a
content-store query.** The query is a tree query, answered with tree-bound results, not an error. A client that wanted
content-store results names `scope: "content_store"`. QUERY 1.13's version note says so, and the release notes for the
fold name it as a change in what an existing grant answers.

**Three more, each a change in what an existing grant answers, each in the release notes.** A content-store grant
writes its types in `allowances.content_store_types`. One that writes them only in `type_scope` is now refused
`content_store_requires_types`. A `max_results` above `MAX_QUERY_LIMIT` answers `MAX_QUERY_LIMIT`. A named glob
`type_filter` that `type_scope` partly excludes is refused, where it was filtered.

## §2 `EXTENSION-COMPUTE` 3.42

COMPUTE already applies the authorizing entry's terms. What changes is which entry that is, and the two terms are
stated.

- **§4.2's table, *Content store (allowance)* row:** *"on the grant entry that authorized the evaluation: dispatch's
  matched entry for an explicit `eval`, `install`'s for a re-evaluation"* reads *"on the grant entry that authorized the
  evaluation (ENTITY-CORE-PROTOCOL.md §5.2): the explicit `eval`'s, or `install`'s for a re-evaluation"*.
- **§3's `eval` params gain `max_depth: uint`, optional**: the recursion depth the evaluation asks for. Absent:
  `peer_default_max_depth`. `params.budget` already names the operations it asks for.
- **`eval` and `install` params gain `content_store_access: bool`, optional**: whether the evaluation asks to resolve
  hashes from the content store (§4.2 Tier 0). Absent: `false`. Selection cannot infer the ask from the expression:
  helpers are referenced by hash and reached at run time (§4.8), so a pathless lookup inside one is invisible when the
  entry is chosen, and the first entry admitting the visible ask would be chosen without the allowance while a later
  one carries it. That is the order defect core `-P` removes, back again one level down. So the request names it, as a
  query names its `scope`.
- **Install records its ask (Amendment 1).** A re-evaluation's entry is install's, re-derived from install's ask
  (§7.2's `install_entry_of`), and the install request is gone when a dependency changes. §2.5's
  `system/compute/subgraph` gains `content_store_access: {type_ref: "primitive/bool", optional: true}`, absent `false`:
  install writes `true` when its request named it and omits the field otherwise (Amendment 2: one value, one
  encoding), and §7.2 re-derives `installation_entry` from it and runs the
  re-evaluation with the content-store tier only when it is `true` and that entry admits it. The field is an ask, never
  authority: a record that says `true` selects among the entries of the installation grant, which §7.2 verifies, and
  admits nothing that grant does not. Re-deriving the ask from the expression is the inference this draft removes.
- **§5.2's `init_budget`** reads:

  ```
  init_budget(params, entry, bounds):
    ; entry: the grant entry that authorized this evaluation (ENTITY-CORE-PROTOCOL.md
    ; §5.2): the first that admits the ask below, or, when none does, the first
    ; that admits everything else (§5.5).
    ; An ask is read at most at the peer's default (Amendment 2): no entry's
    ; limit is above it, so an ask above it is one no entry could admit.
    asked_ops   = min(params.budget or infinity, bounds.budget or peer_default_max_ops,
                      peer_default_max_ops)
    asked_depth = min(params.max_depth or peer_default_max_depth, peer_default_max_depth)
    compute_constraints = entry.constraints?["system/compute"] or {}
    ; A present limit above the peer's default is the default (core §3.6:
    ; a constraint never admits more than its absence).
    ops_limit   = min(compute_constraints.max_compute_operations or peer_default_max_ops,
                      peer_default_max_ops)
    depth_limit = min(compute_constraints.max_compute_depth or peer_default_max_depth,
                      peer_default_max_depth)
    return {
      operations: min(asked_ops, ops_limit)
      depth:      min(asked_depth, depth_limit)
    }
  ```

  When `entry` admits the ask, both minimums are the ask: the evaluation gets what it asked for, whichever admitting
  entry authorized it. §7.4's `reactive_budget` clamps the same way. §5.5's *"Absent keys fall back to peer-wide
  defaults"* gains *"and a present key above its default reads as the default"*. Its *"Allowances for resource
  limits"* paragraph stands: no grant raises a limit above the peer's default. A peer that wants larger evaluations
  raises its default.
- **§5.5 gains, after its first paragraph:**

  > **What an evaluation asks of an entry `[MUST]`** (ENTITY-CORE-PROTOCOL.md §5.2). An `eval` or `install` naming
  > `content_store_access: true` asks for it, and an entry admits it only with `allowances.content_store_access: true`:
  > that term **refuses**, at both operations. One that does not name it asks for no content-store tier and gets none,
  > whatever its entry carries. Its pathless lookups resolve by the other tiers or answer `not_found`, and `install`'s
  > Phase 2b refuses a pathless lookup it audits. Every evaluation asks for `asked_ops` operations and
  > `asked_depth` depth (§5.2), and an entry admits that when its `constraints["system/compute"]` limits, each absent
  > one read as the peer's default, are at least the ask: those terms **narrow**. The evaluation is bounded at the ask
  > when an entry admits it. When none does, the first entry that admits everything else authorizes it and its limits
  > bound it, below the ask.
- **Checks.** **`C-P-1`** `[{eval, max_compute_operations: 10}, {eval}]`, an evaluation needing 1,000 steps:
  completes. Control: the second entry removed → stopped at 10. **`C-P-2`** `[{eval}, {eval, content_store_access:
  true}]`, an `eval` naming `content_store_access: true` whose pathless lookup sits in a helper reached by hash: the
  lookup resolves; reversed: resolves. The same `eval` not naming it: `not_found` for the lookup, in either order.
  Control: the second entry removed, naming it → `403`. **`C-P-3`** `[{eval, max_compute_depth: 100}, {eval}]`, an
  `eval` naming `max_depth: 500` that recurses 500 deep: completes, either order. Control: the second entry removed →
  `depth_exceeded`. **`C-P-4`** (core `-P` §1a) `[{eval, max_compute_operations: 1000000000}]` on a peer whose default
  is 100,000, `params.budget` and `bounds.budget` 500,000, an evaluation needing 200,000 steps: `budget_exhausted` at
  100,000. The same with `max_compute_depth: 4096` and `max_depth: 2000`, recursing 2,000 deep: `depth_exceeded` at
  1,024. Landed COMPUTE completes both. This is the core's P-10 and replaces DRAFT 2's `C-P-4`, which asserted the
  escalation. **`C-P-5`** (Amendment 1) an `install` naming `content_store_access: true` under `[{install, eval},
  {install, eval, content_store_access: true}]` whose expression holds a pathless lookup: the subgraph record carries
  `content_store_access: true`, and a re-evaluation after a dependency changes resolves the lookup. The same install
  not naming it: `400 no_authorization_path` at install (§3.3's audit reaches the lookup by hash, Phase 2b), and no
  subgraph record (Amendment 2).
- **3.42's version note** says an entry that grants more than the default no longer raises an evaluation that does not
  ask for more, and a present limit above the peer's default now reads as the default. An evaluation that wants the
  content store names `content_store_access`. A caller that wants a larger depth names `max_depth`, a larger budget
  `params.budget` and `bounds.budget`, each up to the default.

## §2a `EXTENSION-SUBSTITUTE` 1.6

§8 narrows the consult by the matched entry's `constraints.source_peer_id` and `substitute_types`. It declares neither
key nor its type, so under core §3.6 an entry carrying either is unreadable at a handler that declares only what it
enforces, and nothing says what a consult asks.

- **§3.1's handler gains `constraint_keys: ["source_peer_id", "substitute_types"]`**, and §8 gives their types:
  `source_peer_id: system/hash`, one publisher; `substitute_types: [tstr]`. A grant for several publishers writes an
  entry for each: under core §5.2 a grant grants what each entry grants.
- **§8's sentence** *"The `constraints` it narrows by are those of the entry that check matched … never another
  entry's"* reads:

  > **Each source the chain consults is its own access `[MUST]`**, and asks for the claimed `source_peer_id` and that
  > source's `substitute_type`. An entry admits it when its `source_peer_id` is absent or equal to the claimed one, and
  > its `substitute_types` is absent or holds that type: both terms **refuse**. The authorizing entry for that source is
  > the first passing entry that admits it (ENTITY-CORE-PROTOCOL.md §5.2), and its terms apply whole. A source no entry
  > admits is not consulted.
- **Check `SUB-P-1`** `[{consult, source_peer_id: A}, {consult, source_peer_id: B}]`, a consult for B's content: B's
  sources are consulted, in either order. Control: the second entry removed → not consulted (404). **`SUB-P-2`**
  `[{consult, substitute_types: ["http"]}]` and a chain holding an `http` source and another: only the `http` source
  is consulted.

## §3 Every reader, enumerated

The landed and drafted handlers that read an entry's terms. DRAFT 1 searched by the strings `allowances`,
`constraints[`, `constraint_keys` and *authorizing entry* and missed SUBSTITUTE §8, which writes *"the `constraints` it
narrows by are those of the entry that check matched"*. DRAFT 2 searched by subject: every section of `specs/`,
`guides/` and `docs/proposals/active/` that names `constraints` or `allowances` at all, and every sentence naming the
*matched*, *matching*, *authorizing* or *applied* entry, read (2026-12-14):

| handler | term | asks, when the request names nothing | kind | home |
|---|---|---|---|---|
| `system/query` | `allowances.scope`, `allowances.content_store_types` | `"tree"` | refuses | §1 here |
| `system/query` | `constraints.type_scope` | every type | refuses if named, else narrows | §1 here |
| `system/query` | `constraints.max_results` | `DEFAULT_QUERY_LIMIT`, an ask at most `MAX_QUERY_LIMIT`; `count` asks none | narrows; above `MAX_QUERY_LIMIT` reads as it | §1 here |
| `system/compute` | `allowances.content_store_access` | not asked unless `eval`/`install` names `content_store_access: true`; a re-evaluation asks what install's subgraph record carries | refuses | §2 here |
| `system/compute` | `constraints["system/compute"]` | `params.budget` ∧ `bounds.budget`, `params.max_depth`; the peer's defaults where absent, and at most them | narrows, bounded at the ask; above the default reads as it | §2 here |
| `system/substitute/sources` `consult` | `constraints.source_peer_id`, `constraints.substitute_types` | the claimed source peer, the consulted source's type | refuses, per source | §2a here |
| `host/process` | `allowances.programs`, `allowances.terminal` | the request names its program; `terminal` asked when present | refuses | process Am. 7 §18.1 |
| `host/workload` | `allowances.payload_kinds`, `allowances.devices` | named by the description applied | refuses | WORKLOAD Am. 7 §15 |

**Every row meets core `-P` §1a**, read term by term: no `constraints` key admits more present than absent, and no
`allowances` key admits more absent than present. `programs`, `terminal`, `payload_kinds`, `devices`,
`content_store_access`, `scope` and `content_store_types` are allowances. SUBSTITUTE's two constraints admit every
source when absent and one value when present. QUERY's and COMPUTE's limits read a value above their default as the
default. DRAFT 2's table failed it in three rows, and the table is where a new reader adds the next one.

`APP-CONVENTION-SHARE` §2.5's SHOULD on how a `default` policy entry is written is about the policy table (core
§6.2), which `-P` DRAFT 4 §3 leaves unchanged, not about the entries of a capability. `PROPOSAL-COMPUTE-BUDGET-PREEMPTION`'s quantum is not a grant term (its §7) and is unchanged.

## §4 Review — what the reviewing implementations are asked

1. Does your QUERY take `scope` from anything but the entry today, and does any caller of yours depend on the entry
   choosing it?
2. Is there a term in §3's table whose kind (refuses or narrows) you implement the other way?
3. Is there a handler you hold that reads an entry's terms and is not in §3's table?

## §5 The review, answered

DRAFT 1's §4, answered by an implementation: (1) its QUERY takes `scope` from the entry only, and its open-access grant
puts a content-store query entry first, so every query there was a content-store query (§1.6); (2) every kind in §3's
table matched its build; (3) SUBSTITUTE, added as §2a. Its own consult gate declares only `source_peer_id`, which is
fail-closed and short of §8.

DRAFT 2, answered by the same implementation's build and by the model run:
- **`content_store_access` at `eval`.** The build asked that the term narrow at `eval` rather than refuse, because
  refusing an evaluation that holds a pathless lookup would refuse evaluations that resolve by the other tiers and work
  today. The model run showed the ask cannot be inferred from the expression at all (helpers). Both are answered by
  the request naming it: an evaluation that does not name it is never refused for it and runs as it would without the
  allowance, and one that names it is refused only when no entry grants what it named. The term refuses at both
  operations; it no longer narrows anywhere.
- **`count`**: asks no count (§1.2). **A named glob `type_filter`**: refused when `type_scope` covers it only in part,
  as built (§1.2, `Q-P-9`).
- **Delegation**: three readings widened under an added key (§1.2, §2, core `-P` §1a); `Q-P-7`, `Q-P-8` and `C-P-4`
  each fail on landed text.

## §6 Amendment 1 — 2026-12-14: two readings DRAFT 3's build surfaced

An implementation built DRAFT 3 and found two places where the draft left order or a lost request to decide. Both are
stated as it built them; each has a check that fails without the rule.

- **A content-store query's named types are admitted by `content_store_types` as well as `type_scope`** (§1.2's
  `types` row, §1.3, `Q-P-10`). DRAFT 3 let `content_store_types` only filter. Under
  `[{cs, content_store_types: ["app/user"]}, {cs, content_store_types: ["*"]}]` a query naming `type_filter:
  "app/secret"` was admitted by the first entry and lost every pathless `app/secret`. With the entries reversed they
  came back, so order decided the answer to a query that named its types, which core `-P` P-8 rules out. Admitted
  only when both terms cover the named types, and filtered only when no types are named, it is the `types` row's own
  rule applied to the allowance.
- **An unreadable `content_store_types` is absent** (§1.2), as core `-P` DRAFT 4 Amendment 1 rules for every allowance.
  Two builds read it two ways, both closed; the narrower refusal is the one §1a's asymmetry gives. Row: core `-P` P-11.
- **Install records its content-store ask** (§2, `C-P-5`). A re-evaluation runs under install's entry, re-derived
  from install's ask, and the ask is now partly a request field that no longer exists when a dependency changes. The
  subgraph record carries it. The record is an ask and selects among the installation grant's entries. It grants
  nothing, so whoever can write it can change only which of those entries is chosen.

**Realization.** §1 rests on `EXTENSION-QUERY` §4, §5.2, §5.3, §5.4, §5.5 and core §3.6 and §5.2 as `-P` DRAFT 4 amends
them. §2 rests on `EXTENSION-COMPUTE` §2.5, §3, §4.2, §4.8, §5.2, §5.5, §7.2, §7.4, §9.3 and the same. No new operation
or mechanism. New request fields: QUERY's `scope`, COMPUTE's `max_depth` and `content_store_access`, and one new record
field, the subgraph's `content_store_access`. One new allowance key, QUERY's `content_store_types`, which moves a
declaration QUERY already requires from a place a delegate can add it to one it cannot.

## §7 Amendment 2 — 2026-12-14: an ask is read at most at the default, a peer with no content-store index says so, and `C-P-5`'s negative arm

Three builds of DRAFT 3 Amendment 1 reported against the text. Each item below is stated as the builds found it, and
each has a check that fails without it.

- **An ask is read at most at the peer's default** (§1.3's `asked_count`, §2's `init_budget`). §1a caps every entry's
  limit at the default, and the ask was not capped. An ask above the default was then admitted by no entry, and the
  fallback took the first passing entry: under `[{eval, max_compute_operations: 10}, {eval}]`, an `eval` with
  `bounds.budget: 500000` on a peer whose default is 100,000 ran 10 steps, and 100,000 with the entries reversed. The
  second entry grants everything this peer can give, and order hid it, which is the defect core `-P` removes. Reading
  the ask at most at the default changes no budget, because the budget is `min(ask, limit)` and every limit is at most
  the default. It changes only which entry is selected. It is §1a's reading applied to the other operand, and QUERY's
  `limit` against `MAX_QUERY_LIMIT` takes the same rule.
- **A peer that does not support content-store queries answers `501 unsupported_scope`** (§1.4), after admission.
  QUERY §3.1 makes content-side index maintenance a MUST only where the peer supports content-store queries, and said
  nothing about what a peer that does not support them answers. A `200` with tree-bound results only lets the caller
  read *"no pathless entity exists"* where the truth is *"this peer does not look"*. Support stays optional.
- **`C-P-5`'s negative arm is the install's refusal** (§2). COMPUTE §3.3's audit walks into helpers reached by hash, so
  an install whose expression holds a pathless lookup and does not name `content_store_access` is refused `400
  no_authorization_path` at Phase 2b. No re-evaluation runs. The subgraph record carries `content_store_access` only as
  `true`; it is absent otherwise, never `false`.

**Checks.**
- **`C-P-6`** `[{eval, max_compute_operations: 10}, {eval}]` on a peer whose default is 100,000, an `eval` with
  `params.budget` and `bounds.budget` 500,000 needing 200,000 steps: `budget_exhausted` at 100,000, in either order.
  The depth arm: `[{eval, max_compute_depth: 10}, {eval}]`, `max_depth: 2000`, recursing 2,000 deep: `depth_exceeded`
  at the default depth, in either order. Control: the second entry removed → stopped at 10.
- **`Q-P-11`** `[{find, max_results: 10}, {find}]`, `find` naming `limit: 50000` over more than 10,000 matches: up to
  `MAX_QUERY_LIMIT` results, in either order. Control: the second entry removed → up to 10.
- **`Q-P-12`** a peer that does not support content-store queries, `[{find, allowances: {scope: "content_store",
  content_store_types: ["*"]}}]`, `find` naming `scope: "content_store"`: `501 unsupported_scope`. The same query under
  `[{find}]`: `403 scope_not_authorized`, as `Q-P-5`.

---

## §8 Folded — 2026-12-15

**§1, §2 and §2a fold as `EXTENSION-QUERY` 1.13, `EXTENSION-COMPUTE` 3.42 and `EXTENSION-SUBSTITUTE` 1.6**, as
Amendments 1 and 2 leave them, in one release with core `-P` (`ENTITY-CORE-PROTOCOL` 0.8.4.16).

**The fold condition, met:** two implementations built DRAFT 3 with both amendments, each check red under its
mutation, and the model run over these readings holds M1–M5, the Requirement and both answer properties, with each
amendment load-bearing.

| item | site |
|---|---|
| §1.1 | QUERY §4.1: `scope` |
| §1.2 | QUERY §5.5: *What a query asks for, and what an entry's terms do with it*; §5.3: `count` asks no count |
| §1.3 | QUERY §5.2: step 1 selects the authorizing entry, steps 2–3 removed, step 6a's pathless rule, step 8's cap; the step-1 implementation note |
| §1.4 | QUERY §5.4 (`invalid_scope`, `scope_not_authorized`, `content_store_requires_types`, `unsupported_scope`); §5.5.1, §5.5.2, §5.5.4; §3.1, §3.4; §6.3 |
| §2 | COMPUTE §2.5 (`content_store_access`), §3.2 and §3.3 (each selects its entry), §4.2, §5.2 (`asked_ops`, `asked_depth`, `ops_limit`, `depth_limit`, `compute_entry`, `init_budget`), §5.5, §7.2, §7.4; the two §1 descriptions of the content-store tier |
| §2a | SUBSTITUTE header (`constraint_keys`), §3 step 5 (each source is its own access), §8 |

**Three things the fold states that the draft left implicit, each read from the builds:**
- **COMPUTE's refusal code.** A `content_store_access` ask no passing entry admits is `403 capability_denied`, as both
  builds answer it.
- **COMPUTE's selection, written once.** `compute_entry` in §5.2 is called by `eval`, `install` and §7.2's
  re-derivation, so the three select alike. Install asks for the peer's default limits, the ones every re-evaluation
  runs at.
- **SUBSTITUTE's per-source access needs a site in the algorithm.** §3 step 5 skips a source no entry admits. §8's
  sentence alone would have left step (2)'s single gate as the only check.

**A ruling this fold keeps:** G-07i-A2 (a reactive re-evaluation is bounded by the entry `install` authorized under, and no other) stands. §7.2 now re-derives that entry with `compute_entry` over install's recorded ask, so it is the same entry install's own selection chose.

**Also moved, because they restate the fields:** `SDK-EXTENSION-OPERATIONS` 0.18 (`QueryExpression` gains `scope`; `InstallParams` and the L3 `eval`/`install` wrappers gain `content_store_access`; the `eval` wrapper's depth ask is `max_depth`, where it read `depth`, a field no COMPUTE version carried).

**Also corrected, as a guide change:** `GUIDE-COMPUTE` §6.2 taught that the allowance alone opens Tier 0 for an
explicit `eval`. It now says the `eval` names the ask too.

