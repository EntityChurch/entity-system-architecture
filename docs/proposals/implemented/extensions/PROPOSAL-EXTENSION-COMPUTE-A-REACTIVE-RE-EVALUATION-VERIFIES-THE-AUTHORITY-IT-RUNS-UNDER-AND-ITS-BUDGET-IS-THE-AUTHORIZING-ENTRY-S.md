# PROPOSAL — `EXTENSION-COMPUTE`: a reactive re-evaluation verifies the authority it runs under, revocation included, and draws its budget from the entry that authorized it

**Status:** **IMPLEMENTED — folded at `EXTENSION-COMPUTE` 3.40 (2026-12-08; §10), with Amendment 1.** Was: DRAFT 1 — 2026-12-07. **For build.** Correction, security. It folds with `entity-core-protocol`
`PROPOSAL-POST-0.8.4-G-A-GRANT-SCOPED-AWAY-FROM-THIS-PEER-AUTHORIZES-NONE-OF-ITS-PATHS` (G4, Amendment 3), and §2
folds whether or not that one does.
**Amendment 1 — 2026-12-08 (§9): a store read that fails during the verification freezes nothing (a refusal freezes); `content_store_access` is read from the authorizing entry, as the budget is; CR-3, CR-4.**
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-COMPUTE` `3.39`: §3.3 (install, Phase 3's comment), §5.2 `init_budget`, §5.5, §7.2
`re_evaluate` and its *Revocation is automatic* and *Optional fail-fast optimization* paragraphs, §7.4
`reactive_budget`. **With it** (no peer moves, §7): `EXTENSION-SUBSCRIPTION` §3.1, `EXTENSION-INBOX` §2.3,
`EXTENSION-CONTINUATION` §3.6 step 5.
**Rests on:** `ENTITY-CORE-PROTOCOL` §5.1 (markers are the only revocation authority; `is_revoked` walks, *for
authority a handler stored, what the handler persisted*) · §5.5 `verify_capability_chain` (its `included` is, *for
authority a handler stored, the entities it persisted*) and *Root trust* · §6.5 *a handler that stores authority for
later* · §6.8 *Propagated caller capability is not a dispatch gate* and §5.2's three-valued dispatch authority (an
in-process sub-dispatch is gated on the executing handler's grant) · §5.2 G4 as core `-G` restates it (*a handler
applies the terms of the grant entry that authorized the access*) · §3.6 (`constraints` is a member of a grant entry,
not of the token).
**State:** no new type, field, code or wire shape. One `[MUST]` added (§2): a re-evaluation verifies the installation
authority before it runs. One `MAY` withdrawn (the fail-fast `is_revoked`), which the `[MUST]` subsumes.
**Term:** none new.

---

## §1 The defect: a revoked installation keeps running

§7.2's `re_evaluate` checks the installation grant for presence and expiry, and nothing else. It says why:

> *Revocation is checked automatically by dispatch-layer verify_request … compute does not need to call is_revoked
> explicitly. If the grant is revoked, the first dispatched impure op fails.*

and §7.2 repeats it: *"Compute's reactive re-evaluation dispatches sub-operations via `ctx.dispatch_execute` (tree reads
via `compute/lookup/tree`, handler calls via `compute/apply`, store writes via the store builtin). Each sub-dispatch goes
through `verify_request`."* **The mechanism it names never runs on that road.**

1. **`compute/lookup/tree` is not a dispatch.** Its own rule (§7.2's conformance list, §4.1) is *"MUST check
   `ctx.capability` and `ctx.serve_bound` cover the target path before reading (`check_caller_path`)"*. That is a
   coverage check over the grant's fields, and it reads no marker.
2. **The result write is a direct tree write** (`entity_tree.put(result_path, …)`), which §7.2 requires
   (*"Result writes MUST use the standard tree write path"*). No request is verified.
3. **An in-process sub-dispatch is not gated by `verify_request`.** It is gated on the executing handler's grant
   (core §5.2's three-valued authority, case (b); §6.8). `verify_request` is the wire entry's check, over a capability
   the request carries, and a reactive re-evaluation carries none.

So nothing on the reactive road reads a marker on the installation token's chain. **A subgraph installed under a token
that is later revoked keeps re-evaluating on every change of its dependencies: it reads under the revoked authority and
writes results under it, indefinitely, until the token expires, or forever when it has no `expires_at`.** Core `-F`'s
withdrawal guarantee (*nothing a withdrawal covers is honored afterwards*) fails at compute, and so does a single
`revoke`.

**It is built that way.** Read on disk 2026-12-07, each of three reference kernels follows §7.2's pseudocode: the
re-evaluation tests expiry only, dispatches nothing, and has no revocation read anywhere in its compute code (searched).
Each is conformant to the text, so this is the text's defect, not theirs. §3.3's comment carries the same premise
(*"re-evaluation (§7.2) dispatches through verify_request, which needs every link"*).

**The text also contradicts itself.** §7.2 *Authorization source* says *"At reactive time, the grant is checked for
validity (not expired, not revoked)"*, and the code table names `installation_grant_invalid` as *"revoked, expired, or
missing"*. The pseudocode below both sentences checks one of the three.

## §2 From first principles

The installation token is **stored authority** (core §6.5): compute persisted its chain at install so it could be
verified later, and a re-evaluation is that later use. A revocation marker is the only revocation authority (core §5.1),
and it is honored at every link of every chain, so **authority exercised without reading the markers on its chain is
authority revocation cannot end.** Nothing about the reactive road makes it an exception. The core already names the
check: `verify_capability_chain` and `is_revoked` each take, *"for authority a handler stored, what the handler
persisted"*, and §6.8 item 5 re-reads the same facts for a handler's grant (that the chain is still held, every link's
revocation, every link's validity, the root's issuance record).

**Once per re-evaluation, before it runs.** The authority cannot change during one re-evaluation in a way the
re-evaluation could act on safely, since its writes are the effect a revocation must stop. Checking per impure
operation is more work for no further guarantee, and it would leave a pure prefix running under a revoked token.

| | change | verdict |
|---|---|---|
| **a** | `re_evaluate` verifies the installation authority from what install persisted, before each re-evaluation; a failure is `installation_grant_invalid` and the subgraph freezes | **adopted** |
| b | route every reactive read and write through a real dispatch with `verify_request` | refused: it changes what a reactive read is (a coverage check with the serve bound as ceiling, core §6.8 row 1), costs a full verification per operation, and still leaves a pure evaluation unchecked |
| c | keep the text and make the fail-fast `is_revoked` a `MUST` | refused as stated: revocation alone leaves the chain's validity and the root's record unread, which §6.8 item 5 reads for the same kind of authority |

## §3 Proposed text

**§7.2 `re_evaluate`.** Replace the comment block and the expiry test from *"; Verify installation grant is still
available and not expired."* through the `return` after the freeze with:

```
  ; The installation token is stored authority (ENTITY-CORE-PROTOCOL.md §6.5),
  ; and this is its later use. Verify it from what install persisted, before
  ; the evaluation runs [MUST]: every link held, the chain
  ; (verify_capability_chain over the persisted links, with validity at now),
  ; every link's revocation (is_revoked over the same chain, §5.1), and the
  ; root's issuance record (§5.5 Root trust). Nothing on the reactive road
  ; reaches verify_request: lookup/tree is a coverage check, the result write
  ; is a tree write, and an in-process sub-dispatch is gated on a handler's
  ; grant. This is the only place revocation is read.
  installation_grant = content_store.get(subgraph.data.installation_grant)
  if installation_grant is null
     or not stored_authority_valid(installation_grant, persisted_chain(subgraph_path), now()):
    error_entity = {type: "compute/error", data: {code: "installation_grant_invalid"}}
    entity_tree.put(subgraph.data.result_path, error_entity, emission_context)
    subgraph.data.status = "frozen"
    entity_tree.put(subgraph_path, subgraph)
    return
```

**§7.2, the paragraphs *"Revocation is automatic via ENTITY-CORE-PROTOCOL.md §5.2."*, *"Compute does NOT need to call
`is_revoked` explicitly …"* and *"Optional fail-fast optimization."*** are replaced with one:

> **Revocation is read before every re-evaluation `[MUST]`.** No operation on the reactive road passes through
> `verify_request`, so `re_evaluate`'s verification of the installation token is where a revocation of any link of its
> chain, an expiry, a link no longer held, or a dropped issuance record of its root ends the subgraph. A re-evaluation
> that finds any of these writes `installation_grant_invalid` and freezes. One that has begun completes under the
> verdict it was given.

**§7.2's *Implementation helpers*** lose the sentence *"called by ENTITY-CORE-PROTOCOL.md §5.2 `verify_request`
automatically"*, and gain `stored_authority_valid(token, chain, now)`, which is `verify_capability_chain` over the
persisted chain with validity at `now`, `not is_revoked` over it, and the root's issuance record held (core §5.1, §5.5,
§6.8 item 5).

**§3.3, Phase 3's comment.** *"re-evaluation (§7.2) dispatches through verify_request, which needs every link"* reads
*"re-evaluation (§7.2) verifies the stored token from them before each run, which needs every link"*. The stored
`installation_grant` is the content hash of the token the caller presented, never a re-encoding of it.

## §4 The budget reads the entry that authorized the access

§5.2 `init_budget` and §7.4 `reactive_budget` read `capability.data.constraints?["system/compute"]`. A
`system/capability/token` has no `constraints` member. Constraints belong to each grant entry (core §3.6), and §5.5's
opening sentence describes the token as it was before entries carried them. With the text silent, three kernels chose
three readings at the reactive road: the tightest limit across every entry, twice, and the entry install matched,
once. Core `-G` G4 (Amendment 3) decides it. **The entry that authorized the access**: for an explicit `eval`, the
entry dispatch matched; for a re-evaluation, the entry `install` matched, since a re-evaluation runs under the
installation's access.

- **§5.2 `init_budget`**: its signature takes `entry`, the grant entry that authorized this evaluation (core §5.2 G4), in
  place of `capability`, and reads `entry.constraints?["system/compute"]`.
- **§7.4 `reactive_budget`**: takes `installation_entry`, the entry of the installation token that `install`'s
  `check_permission` matched (recorded at install, or re-derived by the same check over the same request, since the
  token is signed and its `grants` order is fixed), and reads `installation_entry.constraints?["system/compute"]`.
- **§5.5's first sentence** reads: *"The compute extension places resource limits in a grant entry's `constraints`
  (ENTITY-CORE-PROTOCOL.md §3.6), under the `system/compute` key."* The code block's left-hand side reads
  `grant_entry.constraints["system/compute"]`.

## §5 Conformance — requirements a check set must meet

| row | input | expected | control |
|---|---|---|---|
| **CR-1** a revoked installation stops, in process or on the wire | a subgraph is installed under token T and its result written; T (or any link of its chain) is revoked; a dependency changes | the result path holds **`installation_grant_invalid`** and the subgraph is **frozen**; a further dependency change writes nothing | no revocation → the re-evaluated result |
| **CR-2** an installation whose root's record is dropped stops, in process | as CR-1, with T's root's issuance record dropped in place of the revocation | **`installation_grant_invalid`**, frozen | as CR-1 |
| **G-7** (core `-G` §12.1) | the budget of a re-evaluation is the authorizing entry's | as there | as there |

CR-1 is the withdrawal property at compute. A check set that carries core `-F`'s rows drives it beside F-5.

## §6 What moves, per peer

Each reference kernel's reactive re-evaluation gains the verification before it runs (§3), over the chain it persisted
at install. A kernel that stores the installation token as anything but the presented token stores it as presented. The
two kernels that take the tightest limit across entries read the authorizing entry (§4).

## §7 What it touches elsewhere: the same premise in three documents, where no peer moves

The sentence §1 refutes has three siblings. Each says a stored token's revocation is *"handled automatically by
dispatch-layer verification"*, and each is false on the same-peer road for the reason in §1 item 3:

- **`EXTENSION-SUBSCRIPTION` §3.1 *Revocation*.** Its own §4.2 delivers same-peer under the server's handler grant for
  `system/inbox` (*"The deliver token is not used at dispatch time"*), so no verification of the token runs.
- **`EXTENSION-INBOX` §2.3 *Revocation*.** Its own §4.3 lets a same-peer re-dispatch use *"the server's own handler grant
  for the inbox handler rather than the caller's deliver token"*.
- **`EXTENSION-CONTINUATION` §3.6, step 5's comment.** A local target is an in-process dispatch, which `verify_request`
  does not gate.

**Unlike compute, every reference kernel already verifies these at each use** (read on disk 2026-12-07: the stored
token presented through the local arrival pipeline, or verified as a standing capability, with revocation read),
building from two active proposals that have not folded (`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`
and `PROPOSAL-THE-PUBLISHER-CHECKS-THAT-THE-INBOX-S-PEER-MINTED-THE-DELIVER-TOKEN-AND-THE-INBOX-DECIDES-WHAT-IT-COVERS`).
The text is what is behind. **Each of the three sentences is replaced** with: *"A stored token is verified each time
it is used, from what was persisted (`ENTITY-CORE-PROTOCOL.md` §5.1, §5.5, §6.5): its chain, every link's revocation and
validity, and its root's issuance record. On a cross-peer delivery that is the receiving peer's `verify_request`; on
the same peer it is this handler's check, since an in-process dispatch does not pass through `verify_request`."*
Where one of the two proposals above already rewrites the sentence, its text governs and this edit is dropped.

`EXTENSION-SUBSCRIPTION`'s `include_payload` read authority is the same subject: §4.2 checks it once, at subscribe.
Every kernel re-checks it before each delivery, under the first proposal above, which carries that rule. Nothing is
added here.

## §8 Review — the seven questions

Remove §3 and a revoked or withdrawn installation runs forever. Remove §4 and three conformant peers budget one token
three ways. The `[MUST]` has its enforcement point in CR-1. Band A: no wire shape, a security property restored.

---

## §9 Amendment 1 — 2026-12-08: a store that does not answer freezes nothing, and the content-store allowance is the authorizing entry's

**Found building DRAFT 1 at three kernels.** Two questions §3 and §4 leave to the implementer, each with one answer from
the text.

### §9.1 A refusal freezes; a store read that fails does not

Three kernels built three readings of a store read that fails during §3's verification: one freezes, one ends the
re-evaluation with an internal error and never freezes, and one skips that re-evaluation and verifies again at the next
change. In all three nothing runs under authority that was not verified.

**A verification that refuses and a read that fails are different facts.** A refusal is the store's answer: a link is
revoked, not valid at `now`, not held, or the root's issuance record is not held. Each is a verdict on the token, and
the subgraph freezes on it. A read that fails is no answer: the store said nothing about the token. Freezing on it
would end a valid installation on a storage fault, and recovery from a freeze is re-installation (§3.3), an act the
installer must take. So a re-evaluation whose verification cannot be completed does not run, writes nothing to the
result path, and leaves the subgraph `active`; the next trigger verifies again.

**§3's pseudocode.** Before the freeze, add:

```
  verdict = stored_authority_valid(installation_grant, persisted_chain(subgraph_path), now())
  if verdict is READ_FAILED:
    ; The store did not answer: no verdict on the token. Nothing runs and
    ; nothing is written; the subgraph stays active and the next trigger
    ; verifies again. A freeze is for a refusal, never for a fault.
    return
```

and the freeze's condition reads `installation_grant is null or verdict is DENY`. **§3's replacement paragraph** gains,
after *"…writes `installation_grant_invalid` and freezes."*: *"A verification the store could not complete is no
verdict: that re-evaluation does not run, writes nothing, and the subgraph stays active."* **`stored_authority_valid`**
answers ALLOW, DENY or READ_FAILED.

### §9.2 `content_store_access` is read from the entry that authorized the access

§4 moves the budget to the authorizing entry. `allowances.content_store_access` is the same kind of term, read from
*"the installation grant"* (§4.2's table) and *"the evaluation capability"* (`resolve`), neither of which carries
`allowances`: a grant entry does (core §3.6). Core G4 decides it as it decides the budget: an allowance applies from
the entry that authorized the access, and to that access only.

- **§4.2's table, the *Content store (allowance)* row.** *"Requires `allowances.content_store_access` on the
  installation grant"* reads *"Requires `allowances.content_store_access` on the grant entry that authorized the
  evaluation: dispatch's matched entry for an explicit `eval`, `install`'s for a re-evaluation (ENTITY-CORE-PROTOCOL.md
  §5.2 G4)"*.
- **`resolve`'s comment.** *"if the evaluation capability includes content_store_access allowance"* reads *"if the
  grant entry that authorized this evaluation carries the `content_store_access` allowance"*.
- **§5.2 `init_budget` and §7.4 `reactive_budget`** are where the entry is in hand; `ctx.has_content_store_access` is
  set from the same entry.

### §9.3 The rows

| row | input | expected | control |
|---|---|---|---|
| **CR-3** a store read that fails does not freeze, in process | as CR-1 without a revocation; the store fails the verification's read of a chain link; a dependency changes; the store recovers; a dependency changes | after the first change, nothing is written and the subgraph is **active**; after the second, the **re-evaluated result** | CR-1: a revocation → `installation_grant_invalid`, frozen |
| **CR-4** the allowance is the authorizing entry's, in process | an installation token whose first entry authorizes `system/compute` `install` with no allowance, and whose second entry, for another resource, carries `allowances.content_store_access`; an installed expression resolves a non-compute hash with no path hint; a dependency changes | `not_found` at the result path | the allowance on the first entry → the entity resolves |

### §9.4 What moves, per peer

A kernel whose store reports a failed read as a miss reads it distinctly at the verification. A kernel that sets the
content-store allowance from anything but the authorizing entry reads it from that entry. One `[MUST]` is unchanged
(§2's); none is added. **Seven questions.** Remove §9.1, and a storage fault ends a valid installation until someone
re-installs it, or three peers answer one fault three ways. Remove §9.2, and a token's allowance is read from an entry
that authorized nothing compute does. Band A, as §8.

---

## §10 Folded — 2026-12-08

**§3, §4, §7 and Amendment 1 fold at `EXTENSION-COMPUTE` 3.40**, with `EXTENSION-SUBSCRIPTION` 3.24,
`EXTENSION-INBOX` 5.17 and `EXTENSION-CONTINUATION` 1.34 (§7's sentence), beside core 0.8.4.10, which folds
`-G` G4 (Amendment 3's reading). Each `Depends` moves to 0.8.4.10.

**The fold condition, as met.** The three ground-up kernels built §3 and §4: CR-1, CR-2 and G-7 run in process at all
three, each red under a stated mutation, and the gate exits 0 at every kernel at the pass that measured them (go
`ROUTING-2026-12-08-a-entity-system-architecture-THE-PASS-CLOSES-F-AM-5-G-AM-3-H-AM-2-AND-THE-COMPUTE-PROPOSAL-HOLD-AT-THREE-KERNELS-EXIT-0-Q-1-PASSES-EVERYWHERE-AND-F17S-SHAPE-IS-AT-SIX-MORE-SITES`
§2). The compute fixtures at two kernels installed under tokens nobody signed or recorded and froze once the
verification ran: the defect's cover, fixed with the build. **Amendment 1 is newer than the measurement:** §9.1
states what two kernels already do (neither freezes on a failed read) and moves the third, and §9.2 states what one
kernel already does; CR-3 and CR-4 are not yet rows anywhere. Disclosed; neither changes an answer on the wire.

**What changed:** §3.3's Phase 3 comment and the `installation_grant` row; §4.2's allowance row and `resolve`'s
comment; §5.2 `init_budget` takes the authorizing entry; §5.5; §7.2 `re_evaluate` (the verification, `READ_FAILED`,
the entry), the revocation paragraph replacing three, the helpers, *Installation grant failure*; §7.4
`reactive_budget`. §7's three sentences as written there.
