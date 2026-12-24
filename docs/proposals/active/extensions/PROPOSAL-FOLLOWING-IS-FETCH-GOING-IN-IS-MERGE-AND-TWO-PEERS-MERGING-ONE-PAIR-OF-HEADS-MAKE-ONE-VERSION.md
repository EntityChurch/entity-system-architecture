# PROPOSAL — following is fetch, going in is merge, and two peers merging one pair of heads make one version

**Status:** ⭐ **Amendment 17 FOLDED 2026-12-18 as `EXTENSION-REVISION` 3.23 (§31): `remote_prefix`'s default is `prefix` as the caller gave it, resolved at the remote.** · ⭐ **Amendment 16 FOLDED 2026-12-17 as `EXTENSION-REVISION` 3.22 (§29): `since` excludes by ancestry; a version asked for in `frontier` is served; `checkout` binds as every transcription does.** · ⭐ **Amendments 11–15 FOLDED 2026-12-17 as `EXTENSION-REVISION` 3.21 (§27): §22, §23 less 23.2, §24, §25, §26.** · **Amendment 15 (2026-12-17, §26): a cross-link's place in history is the content versions under it, at `since` and at the relationship; `since` is a list; 3.21 folds with it.** · **Amendment 14 (2026-12-16, §25): the S5/5 lost write was an apply bound in two steps; the check and the binding are one step; the cost under `manual` is the newest save; 3.21 folds (§22, §23 less 23.2, §24, §25).** · **Amendment 13 (2026-12-16, §24): §23.2 is withdrawn on measurement; an inner merge decides nothing; keep-both never ranks a deletion marker; 3.21 waits on the trace of one lost write.** · **Amendment 12 (2026-12-16, §23): the virtual base is the inner merge's result; an open conflict against a delete binds the edit; an inner merge reads the rule an outer merge reads.** · ⭐ **FOLDED 2026-12-14 as `EXTENSION-REVISION` 3.18; Amendments 8 and 9 FOLDED 2026-12-15 as 3.19 (§20); Amendment 10 FOLDED 2026-12-15 as 3.20 (§21)**, its condition met at go, rust and py (`-STALE` and `-KEEPS-LINEAGE` red under their mutations at two kernels; `-MUTUAL-FOLLOW-SETTLES` reported as a rate: red at go over ~450 rounds and at py under fixed one-round staleness, green 10/10 at rust under the pair mint and red 10/10 under `max`). It **stays in `active/`** for Q9, open until a build meets it. · **Amendment 11 (2026-12-15, §22): a merge decides from content, never from a version hash; a criss-cross merges against a recursive virtual base. Q4 answered.** · **Amendment 10 (2026-12-15, §21): two heads with one root go in by one cross-link, named by the content versions under them.** · **Amendment 9 (2026-12-15, §19): the head writers' serialization holds across nested prefixes.** · **Amendment 8 (2026-12-14, §18): seven corrections to the folded text from three kernels' per-row runs**, with `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` and the REVISION rows of `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`: R-1 to R-8 and Amendments 1–7, every row in 3.18 §11.2a. The glossary's *follow chain* is retired for *following*. **Still open here:** Q4 (a recursive merge base, when a real criss-cross shows the smallest-hash base is not enough) and Q9 (what `push` is under R-1; until a build needs it, R-8 holds and 3.18 §4.4.9 says so). DRAFT 2 — 2026-12-10. **For build.** **Amendment 7 (2026-12-13, §17): REVISION's outbound `fetch` entry declares `peers: ["*"]` in §9.4, and the two own-gate rows state their posture; for build.** **Amendment 6 (2026-12-12, §16): `status` returns no relationship and walks nothing; a boundary both walks reach hides neither head; for build.** **Amendment 1 (§11, same day): R-7, §5.2's field merge at its two
undefined edges, and the edges of R-1, R-3 and R-4 that a kernel planning the build found; for build.** **Amendment 2 (§12, same day): R-3's establishment cannot be fooled by a common shallow boundary; R-8, the remote pointer names only a version the remote holds; for build. `push` under R-1 is open (Q9).** **Amendment 5 (2026-12-11, §15): the rule record carries `keep_both_order` and `keep_both_order_beside`; for build.** **Amendment 4 (2026-12-11, §14): `check_relationship` answers `diverged` only from a complete walk, and otherwise `409 shallow_history`; `diverged` includes independent histories; for build.** **Amendment 3 (2026-12-11, §13): R-4's edges (an entry with no `deletion_resolution`; a deletion marker at `.merge-rule`), R-3's deepen, `fetch` at a prefix with no head, `fetch`'s frame budget, and a convention's default bound in the prefix's first version; for build.** DRAFT 1 (same day) went to implementers as questions; two application
hosts answered it from their folder code, and §10 says what each answer changed. Q4 stays open until a real criss-cross
is built. It folds with
`PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` as `EXTENSION-REVISION` 3.18.

**Proposes:** six changes to `EXTENSION-REVISION`, folding as 3.18:
- **(R-1)** Following another peer's versions is `fetch`. It writes the remote pointer and the content store, and
  nothing in the live tree. Going in is `merge`, at a time the follower chooses. §6.3 becomes normative, and names the
  four answers a follower reads from its head and its remote pointer.
- **(R-2)** `fetch-diff` followed by `tree:merge` is a content transport, not a follow. It carries no delete and moves
  no version.
- **(R-3)** The merge base is one version, chosen the same way at every peer, and never guessed across a shallow
  boundary.
- **(R-4)** A shared prefix carries its rule record inside itself, in a record the merge reads from the merge base, so
  two peers merging one pair of heads apply one rule.
- **(R-5)** §7.2's convergence claim lists the conditions it rests on, and §5.1 stops naming strategies that do not
  exist.
- **(R-6)** The conformance requirements that prove two implementations converge.

**Target:** `EXTENSION-REVISION` §2.3, §2.4, §3.3, §4.4.4, §4.4.6, §4.4.10, §4.4.19, §5.1, §5.2, §6.3, §7.2, §11.2 (3.17 → 3.18) ·
the glossary entry *follow chain* (re-homed, R-2).
**Depends:** `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §13.1 and §14.1 (`fetch`
client mode: `fetch-params.remote`, the remote pointer written after the trie is admitted, authorized as `pull`). That
row folds at 3.18 with this proposal. · `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
H-1 (a history bound never cuts a merge base), H-7 and H-8 (per-call merge fields), H-11 (one act is one version), H-15
(`pull` starts from the remote pointer).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of `EXTENSION-REVISION`, and of anything that keeps a versioned prefix current between
peers.
**Terms:** following, follower — fetching a remote's versions of a prefix into this peer's content store and remote pointer, binding nothing in the live tree (R-1)
**Terms:** going in — merging a followed version into a prefix of this peer's, by `merge` (R-1)
**Terms:** merge base — the common ancestor §3.3 finds between a head and a remote pointer; reused from `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`, and made single-valued here (R-3)
**Terms:** remote pointer — `system/revision/{H}/remotes/{peer_id}`; reused from the kept-version proposal
**Terms:** rule record, the merge base's rule record — the `system/revision/merge-rule` entity a prefix binds at its trie-relative path `.merge-rule` (R-4)
**Terms:** client mode — `fetch` run by this peer against a remote, with `fetch-params.remote`; reused from `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §14.1
**Terms:** shared prefix — a prefix that more than one peer merges versions of (R-4)
**Terms:** per-call value — a merge field passed on one `merge` or `pull` and never written: H-7's `strategy` and `deletion_resolution`, H-8's two `keep_both_*` fields
**Terms:** maximal common ancestor — a common ancestor of two heads that is not an ancestor of another common ancestor of them (R-3)
**Terms:** criss-cross — a pair of heads with more than one maximal common ancestor (R-3)
**Terms:** effective rule — the strategy and deletion resolution a merge applies to one path, after every source of rule is consulted (R-4)
**Configuration space:**
- **Removed:** the choice of merge base among several common ancestors, which §3.3 left to the implementation (R-3).
- **Narrowed:** the peer-wide merge config no longer decides a path that the merge base's rule record covers (R-4).
- **Named:** whether a follower goes in automatically. It is the follower's, never the remote's (R-1).

**Intake:** a derivation of the person's folder from the substrate, checked against two independent implementations' REVISION
source (`REVIEW-2026-12-10-A-FOLDER-IS-A-VERSIONED-PREFIX-KEEPING-AND-SHARING-IT-ARE-FETCH-AND-MERGE-AND-NOTHING-ABOUT-THEM-IS-FOLDER-SPECIFIC`
§6–§8).
- **What it found:** a folder kept between peers needs nothing beyond following and merging. Three defects in this
  document's text stand between that and two peers converging.
- **Where it was measured:**
  - one kernel cannot follow without going in;
  - one host guessed a merge base across a 50-version fetch and *"every file became a conflict"*;
  - one host's shared-folder merge rule varied with the counterpart's reachability: it read the other side's rule
    from the other side's head over the wire, applied `keep-both` when that read succeeded and `three-way` when it
    failed. The same pair of heads merged two ways (DRAFT 2, §4.1);
  - each application convention that keeps a prefix current carries a merge strategy on a record of its own, because
    this extension has nowhere to put one.

---

## §0 The items

| id | change | the principle it follows from | who changes code |
|---|---|---|---|
| **R-1** | §6.3 normative: following = `fetch` (client mode) + `fetch-entities`; going in = `merge` of the remote pointer's version; `pull` = both. A follower's state is its remote pointer. The four answers come from `check_relationship(head, remote pointer)` | Reading another party's history and changing my own tree are two acts, with two authorities and two times | a kernel whose `fetch` has no client mode, or that writes no remote pointer on `fetch` or `pull` |
| **R-2** | §4.4.19 says what `fetch-diff` is: a content transport for a read of the remote's current state. *"The canonical 2-step follow chain"* is removed; so is the sibling repository path in the same paragraph | A road that cannot carry a delete cannot keep a copy current | text and glossary; **a host that built a follow on this chain re-points it at §6.3** (at least one host's follow verb and public reconcile entry point cite §4.4.19 as their authority) |
| **R-3** | §3.3: the merge base is the smallest-hash member of the set of maximal common ancestors. A merge whose walk reaches a shallow boundary before that set is known does not merge on a guess: `pull` deepens, and a bare `merge` refuses | Two peers merging one pair of heads must compute one result, or the second-order divergence §7.2 claims to remove returns | every kernel: replace a tie-break that depends on walk order; deepen or refuse at a shallow boundary |
| **R-4** | A prefix may bind a rule record at `.merge-rule`. A merge reads it **from the merge base**, and where the base binds one it decides every path: a path it does not match takes the default, never the peer-local cascade. Precedence: per-call (H-7, H-8) → the merge base's rule record → (no record only) §5.1's peer cascade → default | A rule two peers must share cannot live where only one of them can read it. The merge base is the one version both sides already agree on | every kernel: one lookup before the §5.1 cascade |
| **R-5** | §7.2 lists the conditions its guarantee needs. §5.1's *"three-way, last-write-wins, concat"* sentence names the strategies that are commutative | A guarantee whose preconditions are unstated is re-read as unconditional | none; text only |
| **R-6** | Conformance requirements, cross-implementation | A claim about what two peers compute is not validated until two implementations exchange it | the conformance anchor |

---

## §1 R-1 — following is `fetch`; going in is `merge`

### 1.1 The defect

- **§6.3 is informative** (*"implementations are free to compose differently"*). It describes the follow as
  subscription, then continuation, then `fetch`, then `merge`.
- **`fetch` has no client mode in landed text**, and §3.1.1 attributes `remotes/{peer_id}` to `pull`, whose pseudocode
  never writes it. Only `push` writes the remote pointer.
- **So a follower cannot read a remote's new versions without merging them**, and has no record of the last version it
  took from that remote.
- **The client mode is specified, in draft:** `PROPOSAL-A-BINDING-ADMITS-…` §13.1 and §14.1. One kernel has built it;
  the other has not.
- **What hosts do without it:** each convention that keeps a prefix current has written its own loop around `pull`,
  which fuses following with going in. A person who wants to see a friend's changes before taking them has no road.

### 1.2 From first principles

- **Two acts.** Reading another party's history is authorized by **that party's** grant (§9.4). Changing my tree is
  authorized by **mine** (§9.5). They are different acts, under different authorities, and nothing requires them to
  happen together.
- **No location.** A version carries no location (§2.1). A fetched version is therefore already usable by any prefix of
  this peer: going in later, into any prefix, needs nothing the fetch did not bring.
- **What the follower holds.** Its state for a remote is the last version it took from it. §3.1 already reserves the
  place for it: the remote pointer.

### 1.3 The change

1. **§6.3's heading loses *(informative)*.** Its first paragraph is replaced:
   > **Following** a prefix of another peer is `fetch` with `remote` (§4.4.6, client mode), then `fetch-entities` until
   > every entity the fetched versions' tries name is held. Following binds nothing in the live tree and does not
   > move `head` `[MUST]`. It writes only the content store and `system/revision/{H}/remotes/{peer_id}`, where `H` is
   > the **follower's** prefix hash and `peer_id` is the responder's. The pointer is written after the trie it names
   > is admitted (`PROPOSAL-A-BINDING-ADMITS-…` §14.1).
   >
   > **Going in** is `merge` of the remote pointer's version into a prefix of the follower's, at a time the follower
   > chooses (§4.4.4). `merge` admits a version that a remote pointer names, as it admits one that `head`, a branch or
   > a tag names. **`pull` is following and going in, in one operation.**
   >
   > **Whether a follower goes in automatically is the follower's choice `[MUST]`.** No field of the remote's history,
   > grant or notification may cause a merge on the follower.
2. **The standing part stays a composition, and stays non-normative**, because it is a trigger and not a rule. It is
   the subscription on `system/revision/{H}/head` at the remote, delivered to the follower's inbox, with a continuation
   that follows. Which loop runs it belongs to whatever keeps data current on this peer.
3. **The four answers.** §3.4's `check_relationship(head, remote pointer)` answers what a follower needs to decide its
   next act, and §6.3 says so:

   | `check_relationship` | what the follower has | its next act |
   |---|---|---|
   | `in_sync` | the same version | none |
   | `behind` | the remote is newer | go in by fast-forward, when it chooses |
   | `ahead` | the follower is newer | none; the remote follows the follower if it wishes |
   | `diverged` | both changed | go in by three-way merge under the effective rule (R-4), when it chooses |

   This is the compare that a general keep-current loop asks of a versioned prefix. That loop's text cites this table
   and never restates it.
4. **§3.1.1's row for `remotes/{peer_id}`** names `fetch` (client mode) and `pull` as writers, beside `push`. §4.4.8's
   pseudocode writes the pointer after its fetch half, as `fetch` does.
5. **The fold carries the client-mode row** of `PROPOSAL-A-BINDING-ADMITS-…` §14.1 into §4.4.6 verbatim, with its
   authorization: a caller holding only `fetch` is refused `403` before any outbound act. That proposal's row is
   marked *carried by `EXTENSION-REVISION` 3.18*.

### 1.4 Not changed

- **Where a followed copy is read in place.** A follower may also bind the remote's data at the remote's own address
  (core §1.4). That is a tree act, unchanged.
- **Which bytes a follower keeps.** That is the `keep` selector of `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3i.4.
- **Who may follow.** §9.2 already says it: a principal who may read the whole prefix.

---

## §2 R-2 — `fetch-diff` is a content transport

### 2.1 The defect

§4.4.19 opens:

> *"This is the bandwidth-efficient core of cross-peer revision-follow — the canonical 2-step follow chain is
> `subscribe head → revision:fetch-diff(prefix, base) → tree:merge`."*

The same section says the chain does neither job a follow needs:
- *"Apply step is content-only … It does **not** advance the follower's local version DAG."*
- `tree:merge` is additive (`EXTENSION-TREE` §5.4: *"Merge does not remove paths from the target tree that are absent
  in the source snapshot"*). A delete, which is a binding to the deletion marker since 3.1, either is skipped as a
  conflict or writes the marker into a live index that never holds one.

So the road this document calls the canonical follow carries no delete and moves no version. §6.3's follow does both.
`PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3k.4 repeats the claim (*"`fetch-diff` … is the road for a read-only view"*). Its
call-pattern list also names a sibling implementation's source file, which a specification does not do.

### 2.2 The change

1. **§4.4.19's first paragraph** reads:
   > Incremental content transport: bundle the content closure of what changed between a caller-supplied base version
   > and the handler peer's current head, in one round trip. **It is not a follow (§6.3): it moves no version, and
   > applying its envelope with `tree:merge` adds and replaces bindings but removes none.** A caller that must see
   > deletions reads the remote's version itself (§6.3) or uses `EXTENSION-SUBSCRIPTION` §2.2's mirror recipe, which
   > carries a removal.
2. **§4.4.19's call-pattern 1** loses *"follow chain"* in its name. **Call-pattern 2** loses its parenthetical naming a
   source file.
3. **The *Apply step is content-only* paragraph** stays. Its last sentence, *"Keeping the canonical follow recipe at
   `tree:merge` is …"*, is removed.
4. **The glossary entry *follow chain*** is retired. **Following** is defined with its home at §6.3 (R-1). That proposal's
   §3k.4 is corrected in the same edit: the read-only road that carries deletes is following without going
   in (R-1).

---

## §3 R-3 — one merge base, chosen the same way everywhere

### 3.1 The defect

§3.3, *Non-uniqueness*:

> *"Deterministic ancestor selection is not required for convergence … The merge result may differ with different
> ancestors, but … the DAG converges on subsequent merges."*

**It is required, as soon as two implementations merge.**
- **Two implementations give two versions.** Two peers that merge one pair of heads with different ancestors compute two
  roots, so two merge versions with the same parents.
- **The next merge repeats the ambiguity.** Each pulls the other's merge, and the pair is diverged again. Both of the
  original heads are now common ancestors of the two merges (a criss-cross), so the next merge's base is ambiguous in
  the same way.
- **Nothing closes the loop.** If each implementation's walk order prefers a different ancestor, every round recreates
  the split. The structural-entry argument in §7.2 holds only when both peers compute the same root.
- **Bilateral BFS cannot guarantee one choice.** The order in which it meets equal-depth ancestors depends on the walk.

**A shallow history makes it worse.**
- §4.4.6 says the oldest fetched version *"becomes a shallow boundary"*, and *"merge … will see a truncated DAG."*
- **A merge base past the boundary is found as no ancestor at all.** Every path is then compared with no base, and
  every two-sided change becomes a conflict.
- **This was measured:** one host's default fetch depth of 50 versions *"turned every file into a conflict"*.
- **The same pair of heads merges differently** at a peer with the full history.

### 3.2 From first principles

- **What a merge base must be.** It must be a function of the two heads and the DAG, which both peers hold identically
  once both have fetched. The set of maximal common ancestors has that property: the common ancestors that are not
  ancestors of another common ancestor.
- **How to pick one.** Choosing one member of that set by a total order on hashes is again a function of the DAG.
- **Where it cannot be computed.** A peer that has not fetched to the base does not hold the DAG, and so cannot compute
  the function. It must get the history, or not merge.

### 3.3 The change `[MUST]`

1. **§3.3, *Non-uniqueness*, is replaced:**
   > **The merge base is one version.** Let *C* be the set of versions that are ancestors of both heads, and *M* the
   > members of *C* that are not an ancestor of another member of *C*. **The merge base is the member of *M* whose hash
   > is smallest, compared as unsigned bytes** `[MUST]`. Any walk may be used to find *M*. The answer does not depend
   > on it.
   > **A merge whose ancestor walk reaches a shallow boundary (§4.4.6) before *M* is established does not merge**
   > `[MUST]`. `pull` fetches the missing ancestors from the remote it is pulling and continues. A bare `merge`
   > answers `409 shallow_history`, carrying the version whose parents are not held. *M* is established once every
   > path from both heads has reached a member of *C*, or a root of the DAG.
2. **§4.4.10 `find-ancestor`** returns that merge base.
3. **Considered:** merging the members of *M* recursively into a virtual base, as git's recursive strategy does. It
   gives fewer conflicts on a criss-cross, and it is the better result. **It is not proposed now.** It is deterministic
   only if the virtual base's merge is, which makes R-4 recursive. The smallest-hash rule is simple, deterministic and
   replaceable in a later revision without breaking any stored version.

---

## §4 R-4 — a shared prefix's rule record travels inside it

### 4.1 The defect

- **§5.1's cascade is all local.** Steps 1 and 2 read `system/revision/config/merge/{type,path}/*`. That is peer-wide
  configuration: never synced, and committed to no version.
- **§2.4's per-prefix config is local too**, and it carries `merge_order` but no strategy.
- **So two peers configured differently merge one pair of heads to different roots.** §7.2 says *"same merge inputs
  produce the same version hash"*. The merge inputs include configuration that neither peer can see at the other.
- **Each application convention that keeps a prefix current has had to carry its rule on a record of its own**, then
  pass it on every call: the per-call fields H-7 and H-8 exist for that. And each has had to say what happens when the
  two sides' records disagree.
- **Measured (DRAFT 2): one host's merge result depended on whether the counterpart was reachable.** Its folder record
  carries the rule. Before each `pull` it read the counterpart's rule from the counterpart's head, over the wire, and
  applied the agreed rule (`keep-both`, `preserve-on-conflict`) when the read succeeded, and a fallback (`three-way`,
  `three-way-fallthrough`) when it did not. Falling back was deliberate: handing a failed read the default would
  manufacture agreement. **The cause is where the rule lives.** A rule only the other peer can read must be read
  across the wire, and that read can fail. A merge result that varies with reachability is not a function of the DAG.
  Reading the rule from the merge base, which this peer holds, leaves nothing to fail.

### 4.2 From first principles

- **A rule both sides must apply has to be readable by both.** A path inside the prefix is the one place both hold. It
  travels with the versions, is authorized as the prefix is, and is versioned like everything else in it.
- **Which version supplies the rule.** Both peers already compute the same merge base (R-3). Reading the rule from the
  merge base gives both peers one rule with no coordination.
- **A change to the rule** takes effect at the first merge whose base contains it. Every peer sees that at the same
  merge. **This is intended, and it has a visible cost.** Reading the rule from either head would let two peers read
  two rules. So a change decides nothing until both sides hold it below a merge: between one person's devices, one
  more exchange; between two people, until the other side has gone in once, which is that side's choice (R-1). A
  surface that offers the change says when it applies; what it says is the convention's.
- **The rule record merges like any other path**, under the rule it carries in the base.

### 4.3 The change `[MUST]`

1. **§2.3 declares the rule record:**

   ```
   system/revision/merge-rule := {
     fields: {
       rules:            {array_of: "system/revision/merge-config"}
                          ; each entry as §2.3: pattern (trie-relative), strategy,
                          ; handler, deletion_resolution — first match wins
       keep_both_fields: {array_of: "primitive/string", optional: true}   ; as H-8
     }
   }
   ```

   **Where it binds.** A prefix carries one by binding it at the **trie-relative path `.merge-rule`, at the prefix's top
   level only** `[MUST]`. A `.merge-rule` in a directory inside the prefix (`notes/.merge-rule`) is an ordinary path and
   is never read as a rule. The name is reserved by this extension. A convention that projects the prefix as files
   lists no binding at that path and refuses a person's file of that name there; that is the convention's own text.

   **What counts.** It is written by an ordinary tree `put`, and it arrives inside another peer's versions, so **no
   write-time check can be relied on. The merge validates it when it reads it** `[MUST]`. An entity at `.merge-rule`
   whose type is not `system/revision/merge-rule` is no rule record: step 0 is skipped, as it is when the base binds
   none. An entry that §2.3's rejection contract would refuse is skipped, and so is an entry that names a handler
   (item 5). A skipped entry decides nothing, and the path goes on to the next entry. Every peer skips the same
   entries, so skipping does not split a merge.

   **Who may write it: whoever may write the prefix**, and no one else needs to be asked. That is no new power. A party
   who may write the prefix can already rewrite every path in it. The rule only chooses, among deterministic built-in
   strategies and deletion resolutions, what a merge the follower chose to make (R-1) does to paths both sides changed.
   Each side's own change stays in its own history.

   **Keep-both order.** The rule record names no order field. Under a rule record, `keep-both` gives the path to the
   side the deterministic order (§2.4) ranks first. Both hosts that built `keep-both` order by version hash and name the
   kept copy by hash. An order field in `data` has no field to read once a file entry keeps its modification time
   outside the record.
2. **§5.1 gains a step before step 1:**
   > **0. The merge base's rule record.** If the merge base binds `.merge-rule`, the first entry whose `pattern`
   > matches the path decides it. The record is read **from the merge base, never from either head**. **A path that no
   > entry matches takes the default three-way, never §5.1's per-type or per-path config** `[MUST]`.
   > Where the base binds no rule record, steps 1 and 2 apply as today.

   *Why the record is complete where it exists.* Peer-local config is never synced. If a path the record does not
   match fell to it, two peers configured differently would merge that path two ways, silently, which is the defect
   §4.1 removes. The default is a constant of this extension, the same at every peer. A prefix that binds no record
   keeps the peer-local cascade, and §7.2 (c) says what that costs on a prefix other peers merge.
3. **Precedence, stated once in §5.1:**
   1. a per-call value (H-7, H-8);
   2. where the merge base binds a rule record: that record, then the default three-way;
   3. where it binds none: the per-type config, then the per-path config, then the default three-way;
   4. a conflict entity.
4. **A fast-forward reads no rule**, and neither does a first sync into an empty prefix. Independent histories (no
   common ancestor) have no merge base: step 0 is skipped, as it is when the base binds no record.
5. ⛔ **A rule record never names a handler** `[MUST]`: an entry with `strategy: "handler"`, or a `deletion_resolution`
   that is a handler path, is skipped (item 1). **This is a security ruling.**
   - **Why.** The record is data that another party wrote into a shared history. A handler path in it would be resolved
     **at the follower** and dispatched under the follower's authority, with entity hashes the remote chose: the remote
     would pick which local handler runs, and when. That is a confused deputy, whatever the handler does with a
     `merge-request`.
   - **Where a handler still belongs.** Which handler code runs on a peer is that peer's own configuration (§5.1 steps 1
     and 2). A peer that wants a handler for a shared prefix configures it locally, and §7.2 (c) says what that costs.
   - **What a rule record can still choose:** a built-in strategy, a `deletion_resolution` value from §2.3's table, and
     H-8's two fields. None of them dispatches.
6. **A follower that disagrees with the rule** passes a per-call value (H-7), and §7.2 says that merge is not
   guaranteed to converge. Going in is the follower's act (R-1). The rule decides only what a merge the follower chose
   to make does to paths both sides changed.

### 4.4 What it replaces elsewhere

- **H-7 and H-8's per-call fields stay**, for a caller that wants one merge decided differently. §7.2 says a per-call
  value on a prefix that other peers also merge voids the guarantee for that merge.
- **An application convention that carries a merge strategy on its own record** (a folder's record is the case that found
  this) moves it to `.merge-rule` and stops passing it per call. That change is the convention's own revision. It is
  named here so the fold is not read as leaving two homes.

---

## §5 R-5 — §7.2 says what it rests on, and §5.1 names only real strategies

### 5.1 The change

1. **§7.2's *Convergence is guaranteed because* list** is preceded by:
   > **Conditions.** Two peers that merge the same pair of heads compute the same version when:
   > - **(a)** both hold the two heads and their ancestry down to the merge base (R-3);
   > - **(b)** the merge base is chosen as §3.3 says;
   > - **(c)** the effective rule for every path is the same at both. A rule record in the merge base makes it so by
   >   construction (§5.1 step 0, which leaves no path to peer-local config); a per-call value does not, and neither
   >   does a peer-local config deciding a path of a prefix that binds no rule record and that other peers merge;
   > - **(d)** `merge_order` is `deterministic` (§2.4, the default);
   > - **(e)** every strategy that decides a path is a deterministic function of `(base, local, remote)` under that
   >   order. `three-way`, `keep-both`, `manual`, `source-wins` and `target-wins` under `deterministic`, and every
   >   `deletion_resolution` value, are. A handler is only if it is written so;
   > - **(f)** the merge is one act and records one version (H-11).
   >
   > Where one of these fails, two peers may compute two versions. The next exchange then sees them diverged, and the
   > guarantee below does not hold for that pair.
2. **§5.1's sentence** *"Built-in merge strategies (three-way, last-write-wins, concat, etc.) are commutative by
   construction"* is replaced by *"The built-in strategies of §2.3 are deterministic under `merge_order:
   deterministic`."* `lww` does not resolve (§2.3, v3.10), and no `concat` strategy exists.

---

## §6 R-6 — conformance requirements

**Each requirement is two implementations, wire-observable, unless it says otherwise.** The anchor authors the sets.
These are the requirements a set must satisfy.

| id | requirement |
|---|---|
| `REV-FIRST-SYNC` | `pull` into a prefix with no head fast-forwards from the empty trie (§4.4.4, landed): head equals the remote's version, the live tree binds its paths, and no error is returned |
| `REV-THREE-WAY-FIELDS` | the same pair of diverged versions, differing in different fields of one entity, merged at each implementation: one version hash, no conflict entity |
| `REV-FOLLOW-BINDS-NOTHING` | `fetch` with `remote`: afterwards the remote pointer names the remote's head; the live tree and `head` are unchanged; a later `merge` of the remote pointer's version succeeds |
| `REV-DELETE-TRAVELS` | A deletes a path and commits; B follows and goes in: the path is unbound at B. Control: `fetch-diff` + `tree:merge` leaves it bound (R-2's statement, exercised) |
| `REV-CRISS-CROSS` | a DAG with two maximal common ancestors; the same pair of heads merged at each implementation gives one version hash; `find-ancestor` returns the smaller hash at both |
| `REV-SHALLOW-REFUSES` | a follower that fetched to depth 1 merges a diverged head: bare `merge` answers `409 shallow_history`; `pull` deepens and gives the version an unbounded peer gives |
| `REV-RULE-FROM-BASE` | two peers with different peer-local merge configs merge one pair of heads whose base binds a `.merge-rule` deciding the conflicting path: one version hash. **Arm 2:** a second conflicting path that no entry matches, which each peer's local config decides differently: the default three-way decides it at both, one version hash. **Arm 3:** an entity of another type bound at `.merge-rule`, and the same at `notes/.merge-rule`: neither is read as a rule. Control: the same without the rule record gives two |
| `REV-RULE-NAMES-NO-HANDLER` ⛔ | the base's rule record has an entry naming a handler, and the follower has that handler installed and configured: the handler receives no `merge-request`, and the merge result equals the one with that entry removed, at both peers. The security row of R-4 item 5 |
| `REV-RULE-CHANGES-AT-BASE` | A changes `.merge-rule` after the base; the first merge reads the old rule at both peers, the next merge (whose base now carries the change) reads the new one at both |
| `REV-THREE-PEERS-CONVERGE` | three peers, each editing and each following both others in an arbitrary order, going in on every follow: after the edits stop and every peer has followed every other twice, all three hold one head. **A set that drives it states what a green run does not cover**: which orders it drew, which paths conflicted, and that no handler strategy was exercised |

---

## §7 Not in this proposal, named so nobody assumes it was considered

- **The standing declaration of what a peer keeps following**, for any subject. It belongs to the data-exchange loop,
  not to this extension.
- **Which road reads a followed file's bytes.** That is `EXTENSION-CONTENT`'s.
- **The two defects one kernel has against landed 3.17** (merge with no head; field-level three-way). They are landed
  text, and need no proposal. `REV-FIRST-SYNC` and `REV-THREE-WAY-FIELDS` are listed here because nothing yet drives
  them across implementations.
- **An application convention's own revision**, to move its rule to `.merge-rule` (§4.4), reserve the name at its
  projection, and say what its surface tells a person about when a changed rule applies (§4.2).
- **A transition for a kernel that does not read step 0.** There is no installed base to carry. A kernel that does not
  read the merge base's rule record does not implement 3.18; `REV-RULE-FROM-BASE` is what makes that visible.
- ⛔ *(Withdrawn by Amendment 5, §15: the order rides the record again.)* **H-8's per-call `keep_both_order`.** This draft takes it out of the rule record (§4.3 item 1). Its one named user
  passes `modified_at`, which `APP-CONVENTION-FILES` Amendment 14 moves out of the file record, and neither host that
  built `keep-both` reads an order field. Whether the per-call field stays is decided with the files rework, in that
  draft.

---

## §8 Review — the questions, before any implementer reads it

1. **Rules added and removed.**

   | rule | landed sentence it replaces |
   |---|---|
   | R-1 following binds nothing; going in is the follower's choice | §6.3's informative composition. A **reversal** of *"implementations are free to compose differently"*, for the follow's operations only; the trigger stays free |
   | R-2 | none normative; it removes a descriptive claim that contradicts §4.4.19's own paragraph |
   | R-3 the single merge base | §3.3 *Non-uniqueness*. A **reversal**: *"not required for convergence"* becomes required |
   | R-3 the shallow refusal | §4.4.6's *"will see a truncated DAG"*. An **addition**: a merge on a truncated DAG was silently allowed |
   | R-4 the rule record | none. An **addition**, arguing for itself: §4.1's defect |
   | R-5 | §5.1's commutativity sentence, corrected. §7.2's conditions are an addition that makes an existing claim true |

2. **Remove-one.**
   - **Without R-1:** follow-then-decide has no road, and every convention writes its own loop (measured).
   - **Without R-3:** two implementations can split forever on a criss-cross, and a shallow follower conflicts on everything
     (measured).
   - **Without R-4:** a shared prefix converges only if every peer is configured alike out of band, which a peer
     another person runs cannot be made to do.
   - **Without R-5:** the guarantee is read as unconditional.
   - **R-2 adds no rule.** It removes a wrong one.
3. **Derivation.**
   - **R-1** is existing operations: `fetch` client mode is drafted, `merge` admits a version a pointer names, and
     `check_relationship` already exists.
   - **R-3** is a function over the DAG plus an existing fetch.
   - **R-4** is one tree binding, of an existing type's entries, read by an existing cascade one step earlier. **No new
     operation is added.**
4. **Defect first.** Each item's §N.1 names the landed property that fails, in text and, for R-1 and R-3, at a seat.
5. **The ledger.**
   - **Added:** about 11 normative sentences (R-1 3, R-3 3, R-4 5).
   - **Removed:** 4 (§3.3's three, §5.1's one).
   - **Made conditional:** one (§7.2's guarantee).
   - **The cost of the addition** is one lookup per conflicting path and a walk-independent base.
6. **A reduction verdict.**
   - ***Merge with:*** R-1's client mode **is** the binding-admission proposal's §14.1 row, carried here and not
     restated.
   - ***Already covered:*** H-11 covers the auto-version-intermediates condition, so (f) cites it rather than adding
     a rule.
   - ***Drop:*** the §3k.4 claim of `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`.
   - **Searched for a prior answer to R-3 and R-4:** this corpus' `specs/`, `guides/`, `docs/proposals/` and
     `docs/research/` (merge base, common ancestor, criss-cross, merge config travel, `.gitattributes`) and the
     archive's `v7.0-core-revision` sync reviews. The register row on CRDT hosting names (c)'s condition as unstated
     and proposes no mechanism. **None found.**
7. **The band and the regime.** Band A: a determinism property between two implementations, argued from the DAG,
   not from preference.
8. **Operation, parameter, grant; which peer, whose grant.**

   | rule | operation | parameter | grant | runs on | authorized by |
   |---|---|---|---|---|---|
   | R-1 follow | `fetch` with `remote`, then `fetch-entities` | — | **`pull`** at the follower (client mode, §14.1); `fetch` / `fetch-entities` at the remote | the follower | the remote's grant for the read; the follower's own `pull` for the pointer write |
   | R-1 going in | `merge` | `prefix`, `remote_version` | the follower's | the follower | the follower's |
   | R-3 | `merge`, `find-ancestor` | — | — | the merging peer | — |
   | R-4 | the rule record | a tree `put` at `{prefix}.merge-rule` | whoever may write the prefix | — | — |

   **Walked where another person runs the remote and has granted only a share's read and versions grant:** every step
   holds, once R-4 item 5 is in. Without it, the remote's rule record could name a local handler for the follower to
   run. The follower writes only its own store and pointer, and goes in only to its own prefix. The remote's rule
   record reaches the follower inside the remote's versions. **The follower applies it only to merges whose base
   carries it, and only into the follower's prefix**, under the follower's write authority. A remote cannot cause a
   merge, choose the prefix, or decide a path outside the merge.

   **Terms used, and their layer:** *version*, *merge base*, *remote pointer*, *strategy*, *deletion resolution*,
   *shallow boundary*: this extension. *Following* and *going in*: coined here, homed at §6.3. **No higher-layer term**
   (folder, device, person, member) **is a precondition of any rule.**

## §9 Open, for the implementers' review

- **Q1** *Answered in DRAFT 2.* `.merge-rule` stays. The reservation is this extension's, at the prefix's top level
  only; the exclusion and the refusal of a person's file of that name are each projecting convention's (§4.3 item 1).
  Both hosts that answered put it there; one has built the same thing once for its folder record.
- **Q2** *Answered in DRAFT 2.* Hash order. The rule record carries no order field (§4.3 item 1, §7).
- **Q3** *Answered in DRAFT 2.* Refuse, as §3.3 item 1 has it. A `merge` that deepens is a `merge` that opens a
  connection, from under a caller who treats `merge` as local. `pull` already dials, and deepens there.
- **Q4** *Answered 2026-12-15 by Amendment 11 (§22.4): no; a criss-cross merges against a recursive virtual base.* Is the smallest-hash merge base good enough until a recursive base is needed (§3.3 item 3)? A real
  criss-cross from two implementations would answer this. Two hosts have offered the fixtures: a two- and three-peer
  harness on one lineage, three-member tests on the other.
- **Q5** *Answered in Amendment 2 (§12.1).* §11.3's *"every path from both heads has reached a member of C"* is satisfied when a member of C is
  itself a shallow boundary, and then the held maximal set can be wrong. Heads `a → {B, P}`, `b → {B, Q}`, with
  `B → Y1 → (not held) → z`, `P → z`, `Q → z`. The held set is {B, z}, the whole DAG's is {B}, because `z` is an
  ancestor of `B` through what is not held. A depth-bounded `fetch` produces this, and a peer taking the smallest hash
  answers `z` where a peer holding the history answers `B`: two bases for one pair. A kernel building R-3 refuses it:
  a common boundary decides when some member of the held set is neither that boundary nor a held descendant of it,
  and `version` is the smallest *deciding* boundary, since §11.3's *"among the versions the walk reached"* includes
  boundaries below the base that a walk stopping at the base never reaches. Rule that reading, or rule the literal text
  and say the two-bases case is conformant.
- **Q6** *Moved* to the kept-version proposal, §3o.1. The kept-version proposal's H-14 at two edges: (a) a dial that never reaches a responder has no code
  in core §4.7, whose codes are a responder's refusals; one kernel answers `503 connection_broken`. Name the code.
  (b) An answer that arrives but is not the declared envelope, or an error answer with no code: core §6.12's
  `502 protocol_error`?
- **Q7** *Moved* to the kept-version proposal, §3o.2. The kept-version proposal's §3n.1 names the grantee *"the revision handler, as for an installation
  grant"*, but an installation grant is the installer's own capability and names no handler. One kernel grants to the
  local peer's identity, the author completion already runs as: granter the local peer, `put` on the prefix's
  bindings, no expiry, recorded at issuance. Confirm, or name the grantee.
- **Q8** *Answered in Amendment 2 (§12.2).* §4.4.9 defines `push` as `status`, a diff, a send and the remote's integration. A kernel's `push`
  does none of it: it binds `remotes/{peer_id}` to the local head and answers `pushed`, so the remote pointer names a
  version the remote never received. H-15 rests on the opposite (*that version is in the remote's history, because the
  remote served it*), and R-1 makes the remote pointer what a follower reads. Until a `push` that sends is built,
  should `push` write the remote pointer at all?
- **Q9** *Open.* What `push` is under R-1. §4.4.9's pseudocode sends to an `integrate` operation that §4.4.9's own
  prose says does not exist (*"the existing `merge` operation handles both"*), and a remote's `merge` is the remote's act
  at a time it chooses (R-1: whether a follower goes in is the follower's, never the remote's). The candidates: `push`
  is a send into the remote's content store that the remote then follows as it follows anyone, or `push` is a request
  the remote may honour by fetching. A build that needs `push` answers this. Until then R-8 holds (§12.2).

## §10 What DRAFT 2 changed, and from which review

Two application hosts answered DRAFT 1 from their folder code. Both endorse R-1 to R-6 on substance.
- **R-4 decides every path where a record exists (§4.3 items 2–3).** DRAFT 1 let a path the record did not match fall
  to the peer-local cascade. That is the divergence R-4 exists to remove, arriving silently through the precedence
  list an implementer reads. One host asked for exactly this rule, keyed on the prefix having a remote; it is keyed
  here on the record existing, which a kernel can see, and it leaves a prefix with no record its local handlers.
- **§4.1's second measured defect** (a merge rule that varied with reachability) and the Intake line.
- **`.merge-rule` at the top level only, an entity of another type is no record, who may write it** (§4.3 item 1).
  One host measured that its folder projection admits a person's file named `.merge-rule` today.
- **The rule record carries no order field** (Q2).
- **R-2's code column** names the hosts that built a follow on the chain.
- **R-6:** `REV-RULE-FROM-BASE` gains two arms; `REV-RULE-NAMES-NO-HANDLER` is added, the conformance check R-4's
  security ruling lacked; `REV-THREE-PEERS-CONVERGE` states what a green run does not cover.
- **§4.2:** when a changed rule applies is stated as intended, with its cost.
- **Not taken:** a transition sentence for a kernel without step 0 (§7).

## §11 Amendment 1 to DRAFT 2 (2026-12-10): §5.2 at its two edges, and the edges a build plan found

A kernel planning the build of R-1 to R-4 read each against its own code and against a second kernel's, and found
edges the text leaves open. Each is decided here, and the kernels build to this.

### 11.1 R-7 — §5.2's field merge: a removed key, and a changed type `[MUST]`

**The defect.** §5.2's pseudocode reads `merged_data[key] = remote_val`, where `remote_val` is `.get(key)` on a key the
remote removed. That reads as either a null value or no key. And it takes `{type: local.type, …}` without comparing
types. Two kernels read it two ways. One writes `key: null` and refuses unless the three types are equal. The other
omits the key and takes `local.type`. **For a removal or a type change, the same three entities merge to two hashes.**
`REV-THREE-WAY-FIELDS` as written edits different fields and never sees it.

**From first principles.**
- **Absent is a state of a key, not a value.** A side that removed a key and a side that bound it to null wrote two
  different entities, with two hashes: ECF has `null`, and a null-valued field is encoded, never dropped
  (`ENTITY-CBOR-ENCODING`, *All fields present in the logical data MUST be encoded*). Comparing `.get(key)` collapses them. The merge must compare a key's presence
  and value together, and write what the chosen side has: no key, if the chosen side has none.
- **A field means what its type says it means.** Merging fields across two types builds an entity of one type from
  another type's fields, which no writer made. And `local` is a hash-order assignment under `deterministic`, so
  `local.type` names whichever side sorts first, not a side anyone chose. A field merge exists only within one type.

**The change.** §5.2's pseudocode and prose:
1. **Each key is compared as `(present, value)`.** Values are equal when their ECF encodings are byte-equal. The
   merged entity binds a key exactly when the chosen side binds it, with that side's value. A key that one side removed
   and the other left unchanged is absent from the merged data `[MUST]`.
2. **The field merge runs only when `ancestor.type`, `local.type` and `remote.type` are equal**, and the merged entity
   takes that type. Otherwise the path is not resolved, a conflict `[MUST]`. A path reaches §5.2 only when both sides
   changed it (§4.4.4), so the rule never touches a type change one side made alone.
3. **`data` that is not a map on any of the three gets no field merge:** the path is not resolved.
4. **A dry run stores no merged entity.** The pseudocode's `content_store.put` happens only on a merge that applies.

**R-6 gains:** `REV-THREE-WAY-FIELDS` adds a **removal arm** (local removes field `a`, remote edits field `b`: one hash
at both kernels, and the merged entity has no `a`), a **null arm** (local binds `a` to null, remote removes `a`: not
resolved, a conflict), and a **type arm** (both change the entity, one also changes its type: not resolved, a
conflict, at both).

### 11.2 The edges of R-4

| edge | ruled |
|---|---|
| an entry whose `strategy` is absent or not one §2.3 names | **skipped** (§4.3 item 1: the rejection contract refuses it) |
| a built-in `strategy` with a `handler` member present | **skipped.** An entry that carries a handler path names a handler, whatever its `strategy` says (§4.3 item 5) |
| a `system/revision/merge-rule` whose `rules` is malformed | **still a record.** Every path takes the default three-way. Falling to peer-local config would reopen §4.1 |
| the base binds `.merge-rule` and its entity is not held | **never skipped:** a rule that depended on what a peer happens to hold would split the merge. `pull` fetches it with the base's closure. A bare `merge` answers `409 shallow_history` (§11.3) |
| `cherry-pick` and `revert` | **Step 0 runs on `merge` and on the `pull` that wraps it, only.** Their ancestor is a picked version's parent, which no other peer merges against. §5.1 says so |

### 11.3 The edges of R-3 and R-1

| edge | ruled |
|---|---|
| `409 shallow_history`'s payload | member **`version`**: among the versions the walk reached whose parents are not all held, the one with the smallest hash, compared as unsigned bytes. One value at every kernel. Where what is missing is the base's rule record (§11.2), `version` is the merge base |
| `find-ancestor` at a shallow boundary | the same `409` |
| `pull` cannot deepen, because the remote does not serve the ancestors its own versions declare | **`502 incomplete_walk`**, as `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` H-14's third row |
| a `pull` whose merge half is refused | **the fetch half's remote pointer stands.** Following and going in are two acts (R-1) |
| client-mode `fetch`'s answer | the `system/revision/fetch-result` envelope `fetch` already declares (§4.5): `head`, `versions`, `has_more`, as the remote answered and this peer admitted |
| **the remote pointer's segment** `remotes/{peer_id}` | **the responder's peer id, verbatim, as it appears as a namespace root** (`/{peer_id}/…`, the universal address space). It is the identity the connection authenticated, never a string from `params` (`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §14.1). No other encoding: `REV-FOLLOW-BINDS-NOTHING` reads one path at every kernel |

## §12 Amendment 2 to DRAFT 2 (2026-12-10): R-3 at a common shallow boundary, and R-8, what the remote pointer names

Two kernels' build reports: one found, reviewing its own R-3 build, a shallow history in which two conformant walks
choose two bases; the other found its own `push` writing a remote pointer for a version the remote never received.

### 12.1 R-3 — a common boundary can hide an ancestor `[MUST]`

**The defect.** §11.3 reads *"M is established once every path from both heads has reached a member of C"*. That is
satisfied when a member of C is itself a shallow boundary. Heads `a → {B, P}` and `b → {B, Q}`, with `B → Y1 →
(not held) → z`, `P → z` and `Q → z`: every path meets C = {B, Y1, z}, and the held maximal set is {B, z}. The
DAG's is {B}, because `z` is an ancestor of `B` through the versions not held. A peer holding only this answers `z`
where `z` sorts first, and a peer holding the history answers `B`: two bases for one pair of heads, which R-3 exists to
prevent. A depth-bounded `fetch` produces it whenever one side's path to the shared history is shorter than the
other's.

**From first principles.** An ancestor relation between two held versions can run only through versions not held,
and a walk reaches those only past a boundary. A member *m* of the held set can be a hidden ancestor of another member
only through a boundary *b* that *m* does not descend from in what is held. When every member descends from *b*, or is
*b*, nothing behind *b* can relate two of them, since an ancestor of *b* is an ancestor of every member at once.

**The rule.** A **boundary** is a version the walk reached whose parents are not all held.
- A boundary **decides** when it lies outside C on a path from a head (§11.3, unchanged), or when it is in C and some
  member of the held maximal set is neither the boundary nor a held descendant of it.
- **M is established once every path from both heads has reached a member of C and no boundary decides.** Otherwise
  `merge`, `pull`'s merge and `find-ancestor` answer `409 shallow_history`.
- **`version` is the smallest deciding boundary**, compared as unsigned bytes. A boundary below every member of the held
  set decides nothing and is never named, so every conformant walk names the same version. Where what is missing is the
  base's rule record (§11.2), `version` is still the merge base.

This replaces §11.3's first two rows' establishment sentence and its `version` row.

*Row.* **REV-SHALLOW-COMMON-1:** the shape above, built so that `z` sorts before `B`, at `find-ancestor` and `merge` →
`409 shallow_history`, `version` = `Y1`. Control: the same heads with `Y1`'s parent held → base `B` at both kernels. A
second control: a boundary below `B` only, with `B` the sole held maximal member → base `B`, nothing named.

### 12.2 R-8 — the remote pointer names only a version the remote holds `[MUST]`

**The defect.** R-1 makes `remotes/{peer_id}` what a follower reads, and the kept-version proposal's H-15 starts a
`pull` from it on the ground that *"that version is in the remote's history, because the remote served it"*. §4.4.9's
pseudocode writes the pointer after sending to the remote whatever the remote answered, and a `push` that sends
nothing can write it too. Then `pull` walks from a version the remote does not hold, and a follower reads *"in sync"*
of a remote that never received anything.

**The rule.**
- **`system/revision/{H}/remotes/{peer_id}` is written only on evidence that the remote holds the version it names:**
  by client-mode `fetch` and the `pull` that wraps it, from the answer this peer admitted (§11.3), and by `push` only
  after the remote has answered that it holds the pushed head.
- A `push` that has not had that answer writes nothing at the pointer and does not answer `pushed`.
- **A peer whose `push` cannot send** answers `501 unsupported_operation` (`ENTITY-CORE-PROTOCOL` §3.3) until it can.
  It never answers `pushed` for a version only it holds.

**Proposed text (`EXTENSION-REVISION` §4.4.9).** Before *"; Update remote tracking pointer"*, the result of the send is
read, and the pointer is written only when it is a `200` naming the pushed head. The comment becomes *"; Update the
remote pointer: only the remote's answer that it holds `local_head` writes it (R-8)"*. §3.1's row for
`remotes/{peer_id}` gains *"written only on evidence the remote holds the version (R-8)"*.

*Row.* **REV-PUSH-POINTER-1:** a `push` to a remote that refuses or does not answer → no pointer is written, and
`push` does not answer `pushed`. Control: a `fetch` from the same remote writes the pointer to the head it served.

## §13 Amendment 3 to DRAFT 2 (2026-12-11): R-4, R-3 and R-1 at the edges two builds found, and what a folder carries from its first version

**Origin.** One kernel built R3 and R4 of the REVISION order and one application host switched its folders onto R-4
(their readings `R-10u-2`, `R-10u-4`, `R-11a-1`…`R-11a-3`, `A-11a-1`). Every reading was built as stated. H-8's and
H-14's edges from the same reports are the kept-version proposal's §3p.

### 13.1 R-4 at two more edges `[MUST]`

| edge | ruled |
|---|---|
| **an entry matches the path and names no `deletion_resolution`** | that entry decides the path, and a delete-against-edit takes §2.3's default. The first match decides (§4.3 item 1); a later entry is never consulted for a missing field |
| **the merge base binds a deletion marker at `.merge-rule`** | **no rule record: step 0 is skipped**, and it is never `409`. A marker has no body, so there is nothing not held (§11.2's fourth row is about an entity that exists and is not held) |

### 13.2 R-3's deepen, and `fetch` at a prefix with no head `[MUST]`

- **What `pull` sends to deepen.** At `409 shallow_history`, `pull` asks the remote's `fetch` for a `frontier` page of
  the boundary's unheld parents, with no `since`, and reads every page (H-12). The remote pointer stays at the head the
  first page named (R-8: a frontier page carries no newer version, so a head the remote has since moved to would name a
  closure this peer has not fetched). Then it merges again. **One deepen per boundary:** if, after every page, the same
  boundary still decides (§12.1), the answer is `502 incomplete_walk` with `missing_hash` the smallest unheld parent and
  `declared_by` the boundary.
- **`fetch` at a prefix that has a history and no head** (a follower that fetched and never went in): `frontier` is
  checked against the history, the walk runs, and the answer's `head` is absent. A follower may serve what it holds.
  Following and going in are two acts (R-1).

### 13.3 `fetch` states its frame budget `[MUST]` (proposed text for `EXTENSION-REVISION` §4.4.6)

With no `depth`, §4.4.6's answer was the whole history in one envelope, which a receiver must refuse past its frame
limit (core §4.10 (a)). **§4.4.6 gains:** *"The responder returns versions in walk order while they fit in one frame,
and at least one. A cut sets `has_more`, which then means exactly that a version reachable from the walk's start, and
not at or behind `since`, was not returned (§3f.4)."*

### 13.4 A folder binds its rule record from its first version (for `APP-CONVENTION-FILES`) `[MUST]`

Under R-4 a prefix with no rule record in the merge base falls to each peer's local cascade, whose default is
`three-way`. A convention whose default is anything else and lives only in a host's code would conflict on every
collision while two peers each believe they apply it. **So a convention that chooses a default for its prefixes binds
that default as the prefix's `.merge-rule` in the prefix's first version.** For a person's folder that is
`APP-CONVENTION-FILES` Amendment 16. *How an existing deployment gets there is that host's own migration; the convention
states only the design, as for every change here.*

*Rows.* **REV-RULE-MARKER-1:** a merge base binding a deletion marker at `.merge-rule` → step 0 skipped, no `409`.
**REV-SHALLOW-DEEPEN-2:** a remote that serves the deepen page → base found, merge completes; a remote that serves the page
without the boundary's parents → `502 incomplete_walk`, `declared_by` the boundary. **REV-FETCH-BUDGET-1:** a history
larger than one frame, fetched with no `depth` → the first page fits, `has_more` true, and repeating with `frontier`
returns the rest with nothing twice.

## §14 Amendment 4 to DRAFT 2 (2026-12-11): R-1's four answers at a shallow boundary

**Origin.** One kernel's review of DRAFT 2, with a second kernel's reading beside it. Neither kernel waits on it: R-3 is
not yet built at either.

### 14.1 The relationship a follower reads is a walk too `[MUST]`

**The defect.** R-1's table (§1.3 item 3) takes a follower's next act from `check_relationship(head, remote pointer)`.
Landed §3.4 answers `diverged` when neither `is_ancestor` walk finds the other head. That walk stops at a version
whose parents are not held, as the merge's does. A follower whose fetch is shallower than its distance behind is
`behind`, but reads `diverged`, and the table tells it to three-way merge. R-3 (§3.3, §11.3, §12.1) names `merge`,
`pull`'s merge and `find-ancestor`, and not this walk.

**From first principles.** `in_sync`, `behind` and `ahead` are found: the walk reaches the other head, and nothing it
did not reach can undo that. `diverged` is an absence: neither walk reached the other head. An absence is an answer
only when the walk was complete. That is R-3's rule, and `EXTENSION-TREE` §3.8's (*the absence of a node is never an
answer*).

**The rule.** `check_relationship` answers `in_sync`, `behind` or `ahead` whenever its walk finds the other head. It
answers `diverged` only when neither walk reached a version whose parents are not all held. **Otherwise it has no answer.
Every operation that returns it or acts on it answers `409 shallow_history`**, with `version` the smallest such version
either walk reached, compared as unsigned bytes (§11.3's payload). That covers `status` and `pull`'s choice of act, as
well as R-3's three operations. `pull` deepens, as §13.2 says, and asks again.

**`diverged` includes independent histories.** Two heads with no common ancestor are `diverged`: neither is an ancestor
of the other. Going in merges them as §4.3 item 4 says. §3.4 names no fifth value, and none is added. A kernel whose
walk answers *unrelated* answers `diverged`, and only when its walk was complete.

**Proposed text.** §3.4, after the pseudocode: *"`is_ancestor` that reaches a version whose parents are not all held,
before it finds `potential_ancestor`, has no answer. `check_relationship` returns `diverged` only when neither walk
reached such a version. Otherwise the operation that asked answers `409 shallow_history` (§3.3) `[MUST]`. Two heads with
no common ancestor are `diverged`."* R-1's table (§1.3 item 3) gains a note below it: *"At a shallow boundary the
relationship may have no answer (§3.4), and the follower deepens first."*

*Rows.* **REV-SHALLOW-RELATION-1:** a follower whose head is two versions below the remote's newest fetches at depth 1,
then asks `status` → `409 shallow_history`, `version` the boundary. Control: the same fetch at full depth → `behind`.
**REV-SHALLOW-RELATION-2:** a follower whose head descends from the remote pointer, with its own history below the
pointer not held → `ahead`. The walk from its head finds the pointer, and a found answer is never refused.

## §15 Amendment 5 to DRAFT 2 (2026-12-11): the rule record carries `keep-both`'s order again, and where to read it

**Origin.** An application host measured that a folder's `keep-both` order is a no-op since `APP-CONVENTION-FILES`
Amendment 14 moved `modified_at` beside the entry (its reading `A-11d-1`). §7 took `keep_both_order` out of the rule
record for that reason and left the question to the files rework. The kept-version proposal's §3r.1 answers it: the
order may be read from a declaration beside the entry.

**Ruled: the order is part of a prefix's rule, so it rides the record.** A folder's rule comes from its merge base so
that both peers apply one rule (R-4). An order supplied only per call is one more input two hosts must agree on, and
nothing makes them agree: a host that passes it and a host that does not split one pair of heads into two versions.

**The change `[MUST]`.** §4.3 item 1's record gains two fields:

```
system/revision/merge-rule := {
  fields: {
    rules:                  {array_of: "system/revision/merge-config"}
    keep_both_fields:       {array_of: "primitive/string", optional: true}   ; as H-8
    keep_both_order:        {type_ref: "primitive/string", optional: true}   ; as H-8 item 3
    keep_both_order_beside: {type_ref: "primitive/string", optional: true}   ; as kept-version §3r.1
  }
}
```

- **Validated when read, like every field** (§4.3 item 1, *What counts*). A value of the wrong type, or a
  `keep_both_order_beside` that is not a relative path ending in `/` with no empty, `.` or `..` segment, is read as
  absent. The ordering falls to the deterministic order, as for any absent field (H-8 item 3).
- **Precedence is §4.3 item 3's, unchanged.** A per-call value decides first. The record's value decides where the
  call gives none.
- **No security change.** Both fields choose among deterministic orders, and the beside read stays inside the prefix.
  §4.3 item 5's ruling covers what a record may not name, and neither field names a handler.

§7's bullet *"H-8's per-call `keep_both_order`. This draft takes it out of the rule record"* is withdrawn by this
amendment.

*Row.* **REV-RULE-ORDER-FROM-BASE:** two peers whose merge base binds a `.merge-rule` carrying `keep-both`,
`keep_both_order` and `keep_both_order_beside`, with no per-call fields; a collision on `content` → both peers put the
side with the later declared value at the path, and produce one version hash.

## §16 Amendment 6 to DRAFT 2 (2026-12-12): `status` returns no relationship, and a boundary both walks reach hides neither head

**Origin.** Two kernels built §14.1, and one gated DRAFT 2's wire rows at both hash formats. Two readings came back
from that: `status` has no member that can say `behind`, and §14.1 withholds an answer at a boundary that cannot hide
either head. Both are this document's text, and both are ruled here.

### 16.1 `status` is not among the operations §14.1 names `[MUST]`

**The defect.** §14.1 says the `409` *"covers `status` and `pull`'s choice of act"*. §4.4.3's `status` returns `head`,
the remote heads, the conflict count and the pending change count. It returns no relationship and acts on none. Both
kernels built a walk inside `status` to produce the `409`, and REV-SHALLOW-RELATION-1's control (*full depth →
`behind`*) has nowhere to appear.

**From first principles.** A read of state does not fail on a walk it does not need. A `status` that answers `409`
because one remote pointer's history is cut withholds the head and the conflict count from a caller that asked for
neither. The relationship is already observable wherever something acts on it: `merge` answers `already_in_sync`,
`fast_forward`, `already_ahead`, or a merge, and `pull` reports the same.

**The rule.** §14.1's *"That covers `status` and `pull`'s choice of act, as well as R-3's three operations"* becomes
*"That covers `pull`'s choice of act, as well as R-3's three operations"*. `status` walks nothing and answers as
§4.4.3 says. **No member is added.** A kernel that built the walk into `status` removes it.

**Not added, and why.** A per-remote relationship in `status`. No reader has asked to read the relationship without
acting on it. A reader that needs one asks for a member by proposal, and that member's answer at a cut history is
§14.1's.

*Rows, reworded.*
- **REV-SHALLOW-RELATION-1:** a follower whose head is two versions below the remote's newest fetches at depth 1, then
  `merge`s the remote pointer → `409 shallow_history`, `version` the boundary. `status` at the same state answers `200`.
  Control: the same fetch at full depth → `merge` answers `fast_forward`.
- **REV-SHALLOW-RELATION-2:** a follower whose head descends from the remote pointer, with its own history below the
  pointer not held → `merge` answers `already_ahead`.

### 16.2 A boundary both walks reach hides neither head `[MUST]`

**The defect.** §14.1 answers `diverged` *"only when neither walk reached a version whose parents are not all held"*.
Take two diverged heads over a common version `X` whose parent is not held. Both walks reach `X`, so the relationship
is withheld. `merge` asks the relationship before it looks for a base, so it answers `409 shallow_history` naming `X`,
although §12.1 makes `X` the base and says that a boundary below every member of the held maximal set *"decides
nothing"*. That sentence is then reachable from `find-ancestor` only, and a shallow follower deepens its whole history
before any diverged merge.

**From first principles.** A version that both walks reached is an ancestor of both heads, or one of them. A head `b`
can hide behind a boundary `X` only if `b` is an ancestor of `X`. But `b`'s own walk reached `X`, so `X` is an ancestor
of `b`. With content-hashed parents a cycle is impossible, so `b` would be `X`, and the walk would have found it.
Nothing behind `X` can be either head, so the walk is complete for the question it asks. That is §14.1's own test:
*an absence is an answer only when the walk was complete.* A boundary reached by only one walk is different, because
the other head may lie behind it.

**The rule.** §14.1's rule sentence becomes: *"It answers `diverged` only when every version either walk reached whose
parents are not all held was reached by both walks. A boundary both walks reached hides neither head. Otherwise it has
no answer."* `version` in the `409` is the smallest boundary reached by exactly one walk, compared as unsigned bytes.
The proposed §3.4 text changes the same way. **Determinism holds:** an answer of `diverged` is true of the whole DAG,
so a peer holding more history gives the same answer or gives one where this peer has none. It never gives a different
one.

*Rows.*
- **REV-SHALLOW-RELATION-3:** two diverged heads over a common `X` whose parent is not held, and `X` the only held
  maximal common ancestor → `merge` merges with base `X`. No `409`. Control: the same heads with a boundary that only
  one walk reaches → `409 shallow_history` naming it.
- **REV-SHALLOW-COMMON-1's second control** is asserted at `merge` too: base `B`, and the merge completes.

## §17 Amendment 7 to DRAFT 2 (2026-12-13): REVISION declares the reach of its own `fetch`, and the own-gate rows state their posture

**Origin.** The second kernel gated DRAFT 2 against the first kernel's oracle. Its first run printed twelve REVISION wire
rows as *NOT MEASURED*: its own gate refused a `pull` before asking the remote anything. The cause was declaration, not
behaviour. One kernel's REVISION handler declared its outbound `fetch` with `peers: ["*"]`. The other declared no
`peers`, so it could dial only a remote that had minted it a credential at a handshake. §9 names REVISION's outbound
reach nowhere, so both readings were conformant, and every row was green on its own side. Measured A/B on one tip: `122 P · 12 W · 1 F` → `135 P · 0 W · 0 F`.

### 17.1 §9.4 names REVISION's outbound reach `[MUST]`

§9.4 gains:

> *The revision handler's own grant declares an outbound entry for `system/revision` `fetch` and `fetch-entities` with
> `peers: ["*"]`. A pull's remote is its caller's argument (§4.4.8) and cannot be named when the handler is
> registered.*

**Why this widens nothing.**
- The caller's `pull` is checked here, before any outbound act (`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`
  §14.1).
- The remote judges the fetch under what **it** granted this peer (that proposal §15.6, *`pull`'s outbound
  credential*).
- What lands is admitted under the caller's capability (§9.5).

The only remotes `*` adds are ones that serve their history to anyone, and any caller could read those directly.

**A peer's owner who wants a narrower reach narrows the stored grant.** That is the posture 17.2's rows run under.

### 17.2 Two rows state their posture `[MUST]`

`REV-PULL-OWN-GATE` and `REV-PULL-OPEN-ONLY-FIRST` read: *"a follower whose owner narrowed its stored REVISION grant to
name no peers"*. Under the declared grant, no follower is refused by its own grant, so without the posture both rows
would be vacuous at every kernel that declares as 17.1 says. `REV-PULL-UNREACHABLE` keeps its own input, an unreachable
remote, under the declared grant.

**At the fold.** Both sentences enter `EXTENSION-REVISION` §9.4 and the conformance rows with the rest of DRAFT 2.
**Realization:** core §6.2 (a handler's declared grant), §6.8 (a sub-dispatch decided on the executing handler's grant);
§4.4.8 and §9.5 here.

## §18 Amendment 8 (2026-12-14): seven corrections to the folded 3.18, from three kernels' per-row runs

Three kernels ran every row of 3.18 §11.2a against the folded text and each read the fresh pseudocode. They found the
items below. R18-1, R18-2, R18-3, R18-4 and R18-5 are built at two kernels as stated here. Each item names the section of 3.18 it
corrects. Where an item reverses `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`,
that proposal points here.

### R18-1 `fetch` returns versions in topological order `[MUST]` (§4.4.6, §3.2)

§3.2 lets any traversal that visits each version once order the walk. With §4.4.6's frame budget, a breadth-first cut
can return a version and leave one of its descendants unreturned. That descendant is then in the next page's
`frontier`, and the walk from it returns the version again. `H → {A, B}`, `A → C`, `B → D → C`, cut after `C`: the
frontier is `{D}`, and `D`'s page returns `C`. One kernel measured 301 repeats over 300 random merge histories with
plain breadth-first; another, 20 of 40.

§4.4.6's walk gains: **the responder returns versions so that each comes after every walked version that names it as a
parent.** Then no returned version is an ancestor of an unreturned one, and no `frontier` page repeats a version.
Breadth-first in Kahn's order over the walked set is the reference. §3.2's freedom stands for `log`. `REV-FETCH-BUDGET-1`
runs over a history with merges, and its *"nothing twice"* holds across every page.

### R18-2 A stale transcription applies nothing `[MUST]` (§4.4.4 invariant (2), `transcribe`)

**This reverses kept-version §3n.3.** As folded, `transcribe` landed its bindings, then swapped head. A head that moved
first left every binding the newer head did not touch in the live tree, under no version, and answered
`stale_local_head_retry`. The next unrelated write's auto-version captured them, so the merge's content entered history
under someone else's version. That is the outcome *one act, one version* forbids. The caller was also told nothing
happened when part of it had. §3n.3 held that the conditional bind made this safe. It keeps another writer's live
edits from being overwritten, but it does not keep the act's bindings out of a version that is not the act's.

- **`transcribe` checks that head is still `from` before its first binding, and no writer of that prefix's head
  advances it between the check and the transcription's own advance.** A head that moved answers `200
  stale_local_head_retry`, names no version, and applies nothing.
- **Invariant (2) reads:** every writer of a prefix's head (the enumeration stands) is serialized against every other
  writer of that head, from its read of head to its advance. *"Compare-and-swap OR a mutex"* is removed. A swap alone
  cannot stop a writer advancing head between a transcription's check and its advance.
- The paragraph *"A transcription advances head last … its compare-and-swap on head can fail only after its bindings
  are applied"* is replaced by the first bullet. The conditional bind stays. Live writes are not head writers, and a
  user's edit made during the transcription is still left alone.

Two kernels build it this way. One holds a lock all head writers share; the other runs on a single-threaded loop with
no suspension point between the check and the advance. The third built §3n.3 and moves.

### R18-3 A deletion marker is a delete, and `deletion_resolution` decides every delete against an edit (§5.1, §4.4.4)

Three places disagreed:
- §5.1's `resolve_leaf_conflict` detected a delete by a `null` hash, but a trie carries deletion markers (§6.1).
- When the base binds a rule record and no entry matches, it sent a delete to `default_three_way`, which is defined for
  two entities.
- With no record, no step read a config's `deletion_resolution`.
- §4.4.4's comment *"Built-in strategies: delete-vs-edit always produces a conflict"* contradicts §2.3 Amendment 4,
  whose default is `preserve-on-conflict`, with no conflict entity.

**§2.3 is the rule, and §5.1 reads:**
- A side is deleted when its hash is `null` or a deletion marker (ENTITY-NATIVE-TYPE-SYSTEM §4.9).
- A delete against an edit is decided by the first `deletion_resolution` found: the per-call value, then, where the
  base binds a rule record, the matched entry's, or `preserve-on-conflict` when the entry names none or no entry
  matches; where it binds none, the per-type config's, then the per-path config's, then `preserve-on-conflict`.
- It never reaches `default_three_way`.
- §4.4.4's comment reads *"a delete against an edit is decided by `deletion_resolution` (§2.3, §5.1)"*.

**Row `REV-DELETE-VS-EDIT-DEFAULT`:** no per-call value, no record, no config; local deleted `p`, remote edited it:
the edit is bound and no conflict entity is written. The same with a record whose entries match nothing else.

### R18-4 The frontier row covers only frontiers a served version declared (§4.4.8's table; §4.4.6 client mode)

Kept-version §3u ruled that a `404` to any frontier a `pull` sends is `incomplete_walk`, because every one is a parent
the remote's own versions declared. That holds for `pull`, which drives its own cursor. Client-mode `fetch` (§4.4.6)
takes `frontier` from its caller, and a caller's frontier was declared by no version: there is no `declared_by`.
**The row reads *"any `frontier` that a version the remote served declared"*.** A `404` to a caller's own frontier is
the remote answering with an error: `502 remote_refused`, `remote_status` 404, `remote_code` `version_not_found`.

### R18-5 `conditional_bind` compares live values (§4.4.4)

`from_trie.get(path)` is a deletion marker's hash where `from` deleted the path, while the live path is unbound. A
literal read skips the bind as *"a live write"*, so a revert of a deletion never binds the path again. **The live value
of a deletion marker is unbound.** `conditional_bind` compares the live path against the live value of the value it
read and of the target. **Row `REV-REVERT-REBINDS-DELETED`:** commit `p`, delete `p`, commit, revert the deletion: `p`
is bound again.

### R18-6 The oscillation branch is retired (§2.4, §4.4.4, §4.5)

Invariant (3) compares a merge candidate's `{root, sorted_parents}` with recent ancestors. A candidate names
`local_head` as a parent, and a version is named by the hash of content that includes its parents, so no ancestor of
`local_head` can do that without a hash cycle. No depth changes it. The detection `[MUST]`, the conflicts it writes and
`oscillation_depth` govern a branch no peer reaches. All three kernels follow invariant (3), and each holds the branch
as dead code. The reference block compared roots only, which is the reachable form and the one invariant (3) forbids.

**Removed:** the detection and its pseudocode, `status: "oscillation_detected"` and the conflict `strategy` of that
name, `oscillation_depth` with validation row V5, and the recovery paragraphs. **Kept:** invariant (3)'s second
paragraph, restated as a merge rule. A merge whose result has an existing version's root and different parents is a
cross-link and is committed. What stops two peers that keep merging each other's merges is the `deterministic` order:
two peers merging one pair of heads make one version (R-4), and the next pull is a fast-forward. Under
`caller-perspective` they can make a new version each round. Detection never stopped that, because it could not fire.

### R18-7 `version_local` names the `local` side's version (§2.2)

The text and two kernels record the merge's ordered versions; one writes the caller's head beside `caller_side`.
`caller_side` already says which side is the caller's. §2.2's comment *"Local version hash"* reads *"the version on the
`local` side (§2.4's order)"*. No rule changes; the kernel that differs moves.

**Realization.** Each item rests on `EXTENSION-REVISION` 3.18's own operations: the walk (§3.2, §4.4.6), the head
writers (§4.4.4 invariant (2)), the cascade (§2.3, §5.1), the pull table (§4.4.8), and the conflict record (§2.2). No
new operation, field or code. R18-6 removes one status, one field and one validation row.
**Folds as** `EXTENSION-REVISION` 3.19 once the kernel that moves under R18-2 has built it and the rows above run at
two kernels.

## §19 Amendment 9 (2026-12-15): the head writers' serialization holds across nested prefixes `[MUST]` (§4.4.4 invariant (2))

**From two kernels' builds of R18-2.** R18-2 serializes every writer of a prefix's head from its read of head to its
advance. Built with one lock per prefix, it deadlocks. A transcription of `/` holds `/`'s lock and binds `data/sub/x`,
which fires `data/sub/`'s auto-version, which waits on `data/sub/`'s lock. A transcription of `data/sub/` holds that
lock and binds a path `/`'s config versions, whose emit waits on `/`'s. Each holds what the other waits on. Nesting
runs both ways (a covering config fires for a nested write, and a nested config for a covering transcription's write),
so no lock order removes it. Both kernels that built R18-2 hold one section per peer for every head writer.

**Invariant (2) gains:** *the serialization MUST NOT deadlock when writers of nested prefixes run at once; a writer's
own writes may trigger a writer of a covering or a nested prefix, and those run within its section.* One section per
peer is one conformant way. Its cost is that head writers of unrelated prefixes take turns. A section holds only local
work (bindings, a trie build, the head write) and never a network wait: a `fetch` or `pull`'s transfer runs outside it.

*Row.* **`REV-NESTED-HEADS-1`:** configs at `/` and at `data/sub/`. Two merges start at once, one into each, each
binding paths the other's config versions. Both complete, each answering a version or `stale_local_head_retry`, and
every binding either is in a version or was never applied. A per-prefix lock with no nesting rule deadlocks here.

**Realization.** Rests on §4.4.4 invariant (2) as R18-2 states it, and on §6.1's auto-version emit. No new operation,
field or code. **Folds with Amendment 8 as 3.19.**

## §20 Folded — 2026-12-15: Amendments 8 and 9 as `EXTENSION-REVISION` 3.19

| item | site |
|---|---|
| R18-1 | §4.4.6 *The walk*: *The order* (topological; Kahn's order the reference); the frame budget cuts in that order |
| R18-2 | §4.4.4 invariant (2): every head writer serialized from read to advance, *"compare-and-swap OR a mutex"* removed; the head check before the first binding; `transcribe` returns `STALE` before binding and writes head last with no CAS |
| R18-3 | §5.1: the precedence for a delete against an edit; `resolve_leaf_conflict` reads a deletion marker as a delete and sends every delete against an edit to `deletion_resolution_for`, never `default_three_way`; §4.4.4's comment |
| R18-4 | §4.4.8's table: *any `frontier` that a version the remote served declared*; §4.4.6 client mode: a caller's frontier answered `404` is `502 remote_refused` |
| R18-5 | §4.4.4 `conditional_bind` compares live values (`live()`) |
| R18-6 | removed: the pseudocode block, `detect_oscillation`, *Traversal flexibility*, *Oscillation detection*, *Oscillation recovery*, `oscillation_detected` in §4.5, `oscillation_depth` in §2.4, V5 (retired, not renumbered). Invariant (3) restated as the cross-link rule, with why no candidate can repeat an ancestor |
| R18-7 | §2.2: `version_local` is *the version on the `local` side (§2.4's order)* |
| Am. 9 | §4.4.4 invariant (2): the serialization does not deadlock across nested prefixes |
| §11.2a | rows `REV-STALE-APPLIES-NOTHING`, `REV-NESTED-HEADS-1`, `REV-DELETE-VS-EDIT-DEFAULT`, `REV-REVERT-REBINDS-DELETED`, `REV-FRONTIER-CALLER-404`; `REV-FETCH-BUDGET-1` over merges; `REV-STALE-PICK-1` reworded |

**The fold condition, met:** the kernel that moved under R18-2 has built it (rust, `-14-n`), and R18-1 to R18-6 run at
go and at rust, each with rows red under their mutations. R18-7 is text; py is the kernel that moves.

**Carried with it, from core `-O`** (`ENTITY-CORE-PROTOCOL` 0.8.4.15, implemented): §4.4.8's *Not attempted* row
(`503 no_open_connection` under the open-only option) is deleted, and `REV-PULL-OPEN-ONLY-FIRST` is retired. The core
removed both; REVISION still stated them. Core floor 0.8.4.15.


**Also corrected, as guide changes:** `GUIDE-REVISION` 1.2 (the merge statuses, the config example, V5) and
`GUIDE-REVISION-AUTO-VERSION` 1.2 (the divergence checklist's step 5) taught `oscillation_detected` and
`oscillation_depth`. They now teach `stale_local_head_retry` and the `deterministic` order.

## §21 Amendment 10 (2026-12-15): two heads with one root go in by one cross-link, named by the content versions under them `[MUST]` (§4.4.4, §6.3, §7.2)

**DRAFT 1, for build.** It amends a landed MUST, invariant (3), and the content-identity branch of §4.4.4's
pseudocode, and corrects a sentence R18-6 folded at 3.19.

### 21.1 What was measured, and the two readings it exposed

Two auto-versioned peers, each following the other on one folder, were given a burst of writes on both sides. In
every run of the burst posture they locked: the files were identical at both, no path conflicted, and each peer
minted about 90 versions a second for as long as the run lasted. Each pull read the other's head one merge stale. So
each merge took a pair the other side never took, and each result was a new version with the same root, which woke
the other side.

**The landed text says two incompatible things about that merge**, and the kernels split along the line between them:

- **Invariant (3)**: a merge reaching an existing root with different parents **MUST** be committed as a cross-link.
  A kernel reading it this way mints `{root, sorted[local, remote]}` for every pair, and a stale view gives a new pair
  every round. **This is the storm.**
- **The pseudocode's content-identity check** (a SHOULD in §11.2): when the two roots are equal, head moves to
  `max(local, remote)` and nothing is minted. A kernel reading it this way never storms. **But it drops a lineage.**
  When the two heads cover different content versions, the lower head's own versions are no longer under head. Its
  history loses them, and a third peer still holding them merges against an older base. Worked case: A writes `f=1`
  then `f=2`, B writes `f=2`, and A adopts B's head. C, which took `f=1` from A and then edited `g`, merges with A.
  The base is now the version before `f=1`, so `f` conflicts (`1` against `2`) where a base under both would have
  merged cleanly.

The study that introduced the check (structural version entries, v2.1) assumed both heads were merges of one pair of
content versions, so the winner had both as parents. Structural entries made exactly that case `in_sync` before the
branch is reached. **The only same-root case that reaches the branch is the one where `max` drops a content version.**

No cross-implementation row drives a same-root merge, so the two readings were never compared. 3.19 did not cause
the storm. The branch that mints on every pair predates it, and the old oscillation check never covered this case.

### 21.2 Considered: only the lower head mints

When the two heads have one root and neither descends from the other, the side whose head is lower in byte order mints
`{local, remote}`. The other answers without a version, and fast-forwards when that cross-link arrives. This keeps
every lineage, and with fresh views exactly one side mints. **It does not prove termination.** Under stale views, A at
`a` reading `b'` and B at `b` reading `a'` both mint when `a < b'` and `b < a'`. Byte order is not monotone along
descent, so nothing rules that out. A chase becomes improbable but stays possible. It also leaves a one-way follower
whose head is higher waiting for a cross-link that never comes. **Not adopted**: a rule whose termination is
probable is not a convergence guarantee.

### 21.3 The rule `[MUST]`

**A cross-link** is a version with two or more parents, each of whose `root` is its own. **Every other version is a
content version.** The test reads only the version and its parents' entries.

**The content versions under a version**, `under(v)`: `{v}` for a content version. For a cross-link, it is the union
of `under(p)` over its parents, keeping only the members that no other member descends from.

**When `merge` finds the two heads diverged with one root:**

1. `N` = the members of `under(local_head) ∪ under(remote)` that no other member descends from.
2. The target `X` is `N`'s one member when `N` has one, and otherwise the version `{root, parents: sorted(N)}`.
3. If `X` is `local_head`, nothing is written. Otherwise `X` is stored and head moves to `X` under invariant (2),
   binding nothing: both versions have one root, so the live tree already matches.
4. The answer is `200 converged_identical`, with `version: X`. Under `dry_run` nothing is stored or moved, and the
   answer is the same.

`X` is a content-addressed function of `N`, so two peers computing it store the same entity. A parent this peer does
not hold, or an ancestry walk that meets a shallow boundary, answers `409 shallow_history`, as any merge does (§3.3).

**Invariant (3) is restated.** A merge of two heads with **different** roots whose result reaches an existing root
is committed as `{root, sorted[local, remote]}`. Its parents' roots differ, so it is a content version. Two heads with
**one** root go in by step 1–4 above, never by `max(local, remote)` and never by a cross-link of the two heads
themselves. The pseudocode's content-identity branch becomes steps 1–4. The §11.2 row *Content-identity check in
merge* is a MUST.

### 21.4 Why it settles, and what it keeps

1. **No lineage is dropped.** Every content version under the old head is under the new one. Only a cross-link can
   leave head's ancestry, and a cross-link carries no content.
2. **One cover, one head.** `X` depends only on the set of content versions under the two heads. Two peers whose heads
   cover the same content versions hold the same `X`, which is the same hash, so `check_relationship` answers
   `in_sync`.
3. **Head moves only when its cover grows.** The exception is one step to replace a cross-link not built by this
   rule. That step may move head to a content version the replaced cross-link descends from, when the
   cross-link's cover is that one version: the content is the same, and nothing under the old head is lost. With no write, no content version is made, the cover cannot grow without bound, and every peer stops. **The
   cross-links a peer mints are bounded by the content versions it learns of**, never by how often it exchanges. A
   storm (no writes, versions without end) cannot occur.
4. **A stale view only lags.** A stale remote head covers a subset of what the fresh one covers, so it can delay the
   growth and never fork it.
5. **Every follow graph in which each peer reaches each other** (two mutual follows, a ring, a mesh) ends at one `X`
   once its heads have one root. When writes stop, each peer's cover holds every other's. Heads with different roots
   go in by a content merge (§5), under §7.2's conditions, unchanged here. This amendment claims nothing new about
   them.

A cross-link built by this rule has only content versions as parents, so `under(X)` is its parent list and costs no
walk.

### 21.5 Debouncing a follow (R-15g-2)

§6.3 already lets a follower rate-limit the continuation that drives its follow, so waiting for a quiet head before
pulling is allowed. It is not a fix. The rule above settles without it, and no row may depend on it.

### 21.6 Corrections carried, every home of the rule

| site | today | becomes |
|---|---|---|
| §4.4.4 invariant (3) | every same-root merge is committed | §21.3's restatement |
| §4.4.4 pseudocode, content-identity branch | `max(local, remote)`, no version | steps 1–4 |
| §4.4.4 *Two peers that keep merging each other's merges* (R18-6, 3.19) | *"what stops that is the `deterministic` order"* | `deterministic` order makes one pair one version; **same-root heads settle by §21.3, because a cross-link is named by the content versions under it** |
| §4.5 `merge-result` | `version` on `converged_identical` unstated | `converged_identical` names `version`, the head after |
| §6.3 *Bidirectional sync* | *"Loops terminate because re-fetching a version already in the content store is a no-op"* | loops terminate because a head moves only when the content versions under it grow (§21.4) |
| §7.2 *Convergence is guaranteed* item 3 | *"the number of distinct heads … is monotonically non-increasing"* | holds for one pair; same-root heads by §21.4 |
| §7.2 *Asymmetric strategy caveat*, last sentence | *"Oscillation detection (§4.4.4) catches and halts any cycling"* (removed at 3.19, left here) | deleted |
| §11.2 | *Content-identity check in merge*: SHOULD | MUST, as §21.3 |
| `GUIDE-REVISION` §4.5 statuses, §4.8 *Oscillation detection* (left at 3.19) | teaches a removed check, and that `deterministic` prevents cycling | §4.8 replaced by *Two heads with one root* |
| `GUIDE-REVISION-AUTO-VERSION` §1 (*"In mesh topologies this oscillates"*), §9 step 5 | `deterministic` is what stops repeated merges | adds the same-root case and §21.3 |
| §4.4.1 `handle_commit` pseudocode (found 12-15: the rule has two homes and the pseudocode is the narrower one; not this amendment's rule, carried so 3.20 fixes it) | builds a version on every call; §6.2's *"Implementations MUST apply a dedup check in `revision/commit`"* is stated only there | the dedup step written where the version is built: a fresh root equal to head's answers head, and nothing is stored |

### 21.7 Rows, the requirements a check set satisfies (§11.2a)

| row | requirement |
|---|---|
| `REV-SAME-ROOT-ONE-CROSS-LINK` | two peers with content heads `a`, `b`, one root, neither descending: a merge each way leaves both heads at `{root, sorted[a, b]}`, one hash; the next merge each way answers `in_sync` |
| `REV-SAME-ROOT-STALE` | a head that is a cross-link of `a` and `b0`, where `b0` is an ancestor of `b`, merged with `b`: head is `{root, sorted[a, b]}`, and no version names `b0` beside `b` |
| `REV-SAME-ROOT-KEEPS-LINEAGE` | after either merge above, `a` and `b` are both ancestors of head at both peers (red under `max(local, remote)`) |
| `REV-MUTUAL-FOLLOW-SETTLES` | two mutual standing follows on one auto-versioned prefix under a burst on both sides: after the last write, both heads stop changing, are one hash, and the versions minted after the last write are bounded by the content versions the burst wrote (red under a cross-link of the two heads) |
| `REV-SAME-ROOT-RING` | three members in a chain, each holding a content head of one root: every member ends at one head, with all three content versions under it |

**Realization.** Rests on `EXTENSION-REVISION`'s own operations: the version entry (§2.1: root and sorted parents),
the ancestry walk (§3.2, §3.4), the head writers (§4.4.4 invariant (2)) and `merge`'s answer (§4.5). No new
operation, field or code. One existing status now names a version.
**Configuration space:** no new choice. A peer cannot opt out, because the rule is what makes two peers' heads one hash.
**Folds as** `EXTENSION-REVISION` 3.20 once the kernels holding the two readings have both built it, and
`REV-MUTUAL-FOLLOW-SETTLES`, `REV-SAME-ROOT-KEEPS-LINEAGE` and `REV-SAME-ROOT-STALE` run at two kernels, each red
under its mutation. **`REV-SAME-ROOT-STALE` is the deterministic one.** It builds the storm's state directly, and it is
red under the storm's mint on every run. `REV-MUTUAL-FOLLOW-SETTLES` is red under that mutation only when two pulls
happen to read each other's heads one merge stale, which a burst makes likely and never certain. A kernel reports
that row's red as the rounds run and the red rate, never one run (added 12-15, from the first kernel's build).

## §22 Amendment 11 (2026-12-15): a merge decides from content, never from a version hash, and a criss-cross merges against a recursive virtual base `[MUST]` (§2.2, §2.3, §2.4, §3.3, §4.4.10, §7.2)

**Answers Q4.** R-3 chose the smallest-hash merge base and named the recursive base as *"the better result … replaceable
in a later revision without breaking any stored version"*, open *"until a real criss-cross is built"*. A many-peer
harness built one.

### 22.1 What was measured

Four peers in a mesh, two writing one path with different content each round (`S14`, go's many-peer phase 1). After the
last write, four heads over **two roots** that differ only in which content holds the conflicted name; every peer holds
the same `keep-both` copies. Each merge across the two families conflicts at that path. **The side that keeps the name
is the side with the smaller version hash** (§2.3, from KEPT §3p.1), every merge mints a new version, and so the winner
flips from merge to merge: the mesh never has one root, which §21.4 item 5 requires and does not claim. A second kernel
built to the text has the same behaviour (rust `keep_both_ranked`). With the rank by content hash at one kernel, the
storm went from 1/8 red to 0/12, still with runs that minted thousands of versions before settling: the merge base is
the other degree of freedom. Two peers had no conflict at N = 2 because there every merge of one pair of heads is
**one** version (§7.2); at N ≥ 3 different pairs meet in different orders.

### 22.2 The rule

**[MUST] Every choice a merge makes at a path is a function of the entities at that path in the merge base, the local
head and the remote head, and of the prefix's rule. It never reads a version hash.** A version hash is minted by
merging, so it encodes the order merges ran in. A rule that reads one keeps §7.2's guarantee (two peers merging one
pair of heads make one version) and loses order-independence (the same writes, met in a different order, make the same
root), which is what a graph of three or more peers needs. Three sites read one:

1. `keep-both`'s fallback order (§2.3: *"the smaller version hash"*);
2. the side bound at a path an unresolved conflict leaves, and the side `source-wins` and `target-wins` take, both
   from `normalize_merge_sides` under `deterministic` (§2.4);
3. the merge base on a criss-cross (§3.3: *"the member of M whose hash is smallest"*).

### 22.3 The order at a path `[MUST]`

Under `merge_order: deterministic`, wherever a merge chooses between the two sides' entities at a path, **`low` is the
entity whose content hash is smaller** (floor format, compared as unsigned bytes) **and `high` the other.** Two
different entities have two hashes, so the order is total; two equal entities are not a conflict.

- **`keep-both`**: where `keep_both_order` does not decide, `low` keeps the path and `high` goes beside it.
- **An unresolved conflict** (the default three-way on an overlap, `manual`): `low` is bound at the path, and is the
  conflict entity's `local`. `caller_side` still says which side was the caller's.
- **`source-wins` takes `high`, `target-wins` takes `low`.** Under `deterministic` they never meant *incoming* or
  *mine*; they are a fixed pick, and now a pick from content. A deployment that means *incoming wins* uses
  `caller-perspective` with an authoritative peer (§2.4).
- **`deletion_resolution` is unchanged**: it reads which side deleted, never the order. *Corrected by Amendment 12
  (23.3): `three-way-fallthrough` bound by order, and now binds the edit.*
- `normalize_merge_sides` still orders the two heads, and that order now decides nothing at a path. It only sets
  `caller_side`.

### 22.4 The merge base `[MUST]`

*M* is §3.3's maximal common ancestors, found as §3.3 says, shallow boundaries included.

- **One member:** it is the merge base, as now.
- **More than one:** the base is a **virtual base**. Order *M* by **root** (content hash, unsigned bytes); members
  with one root count once. Fold left: the first member is the running base; each next member is merged into it as
  §5 merges two heads, where the base of that inner merge is found by this same rule over the DAG, and the running
  base is the virtual version `{root, parents: sorted(the members folded so far)}`.
- *Replaced by Amendment 12 (23.2): the virtual base is the inner merge's result.* **An inner merge invents nothing `[MUST]`.** Where it would leave a conflict, or keep both, the virtual base binds the
  inner base's entity at that path, or nothing where the inner base binds nothing, and no binding beside it. *A
  binding the base had and a side lacks reads as that side's deletion, so a copy invented in a base would be deleted
  by the merge that uses it.*
- **The rule record** for the outer merge is read from the virtual base's root (§5.1 step 0), and each inner merge reads
  its own base's.
- **What names the base:** `{root: <the virtual base's root>, parents: sorted(M)}`, content-addressed, so every peer
  computes one hash. `find-ancestor` answers it. *(Struck by Amendment 12, 23.6: a conflict entity's `base` is the virtual base's entity at the path.)* A peer **[MAY]** store it;
  it **[MUST NOT]** become a head.
- **It ends.** Every member of *M* is a proper ancestor of a head, and each inner merge's base is a proper ancestor of
  its members, so the recursion descends a finite DAG. A walk at any depth that meets a deciding shallow boundary
  answers `409 shallow_history` as §3.3 says.

*Not taken:* the member of *M* with the smallest **root**. It reads content, but it is arbitrary between members: with
`A` resolved on both sides and a later edit `A'` on one, a base holding `B` sees both sides changed and conflicts on a
path nobody edited concurrently, and keeps the superseded `A` beside `A'`. The virtual base holds what both sides
already agree on, so it does not.

### 22.5 What this claims, and what it leaves to measurement

- **Claimed, by construction:** a merge's result reads only roots in the DAG under its two heads and the prefix's rule,
  and no hash a merge minted. Two concurrent writes at a path resolve to one entity wherever, and in whatever order,
  they meet: `low` at the path, `high` beside it under `keep-both`.
- **Not claimed:** that every order of merging one set of writes reaches one root. Three-way merge is not associative in
  general, and no text here proves it for these strategies. **It is the claim the many-peer set measures** (K3 at S5,
  S8, S10, S14), each red under the version-hash rank and reported as a rate (§21.7's practice). §21.4 item 5 then
  holds when those rows hold.

### 22.6 Every home of the rule

| home | today | reads |
|---|---|---|
| `EXTENSION-REVISION` §2.3 `keep_both_order` | *"the smaller version hash"* | 22.3's `low` |
| §2.2 *Side-channel storage* | *"the entity at the path is the `local` side"*, local by version order | `low`, and `local` = `low` |
| §2.4 *Merge side ordering* and its table | *"Asymmetric … Convergent in all topologies"* under `deterministic` | **false at N ≥ 3 as written**; true per path under 22.3 |
| §3.3 *The merge base is one version* | the smallest-hash member of *M* | 22.4 |
| §4.4.10 `find-ancestor` | one version | 22.4's named base |
| §7.2 *Conditions* (b), (d), (e) | base by §3.3; order `deterministic` | adds **(g)**: no choice at a path reads a version hash (22.2) |
| the pseudocode: `normalize_merge_sides`, `find_merge_base`, `apply_strategy` | version order | 22.3, 22.4 |
| KEPT §3p.1, row three | *"the smaller version hash"* | a pointer to 22.3 |

### 22.7 Rows, the requirements a check set satisfies

| row | requirement |
|---|---|
| `REV-KEEP-BOTH-BY-CONTENT` | concurrent writes `X`, `Y` at one path, merged through two different orders at three peers: one entity at the path at every peer, the smaller content hash; the other beside it under one name (red under the version-hash rank) |
| `REV-CONFLICT-SIDE-BY-CONTENT` | one unresolved conflict reached by two pairs of heads whose version-hash order is opposite: one entity at the path in both results |
| `REV-CRISS-CROSS-VIRTUAL-BASE` | *M* = {`P`, `Q`}, `A` and `B` written concurrently and resolved on both sides, a later edit `A'` on one side: the merge binds `A'`, no conflict, no copy (red under the smallest-hash base when that base holds `B`) |
| `REV-VIRTUAL-BASE-INVENTS-NOTHING` | an inner merge with a conflict: the virtual base binds the inner base's entity there, and no `.keep-both-` path |
| `REV-VIRTUAL-BASE-ORDER` | *M* of three members: one virtual root at two kernels; `find-ancestor` one hash |

**Many-peer:** K3 at S5 (N = 3, 5), S8, S10, S14 green over runs, each red under `version-rank` and `smallest-base`.

**Realization.** Rests on §2.1 (a version is root and sorted parents), §3.2–§3.3 (the ancestry walk and *M*), §5 (the
merge itself) and content hashes. No field, operation or code. **No stored version changes:** a version names its
root, and the rule decides only merges made after it. **Configuration space:** none. A peer cannot opt out, since a
peer that ranks by version hash keeps the mesh from one root. **Folds as** `EXTENSION-REVISION` 3.21 once two kernels
run the rows above, red under their mutations.

## §23 Amendment 12 (2026-12-16): the virtual base is the inner merge's result, an open conflict against a delete binds the edit, and an inner merge reads the rule an outer merge reads `[MUST]` (§2.2, §2.3, §3.3, §5.1, §5.2)

**From the first build of Amendment 11** (G-16a-1…5) **and a second kernel's reading of it** (R-16a-1). It corrects
22.3's fifth bullet and replaces 22.4's third; nothing else in §22 moves.

### 23.1 What was found

- **G-16a-1.** `R` binds `doc` = `z`; `P` writes `x`, `Q` writes `y`; two heads each merge `P` and `Q` (with other
  changes, so they are two versions) and both bind `low` at `doc`, `high` beside it. A later edit on one side writes
  `x'`. *M* = {`P`, `Q`}; the inner merge conflicts at `doc`, so under 22.4 the virtual base binds `z`, and the outer
  merge sees both sides changed from `z`: a new copy under `keep-both`, a conflict under `manual`. **On a path both
  sides had already resolved alike.** The row 22.7 named for this case put `A` and `B` at two paths, so it passed.
- **Go's repair** (bind `low`, nothing beside) gave `x'` cleanly, and in the mesh lost a write once in five runs (K5 at
  S8) and missed K3 once in five (S5/5). Measured in a scratch tree, not committed, not traced.
- **R-16a-1.** `deletion_resolution: three-way-fallthrough` leaves a delete against an edit open, and binds
  *"local-by-deterministic-hash"*: `normalize_merge_sides`' version order. **22.2's fourth site**, and 22.3's fifth
  bullet said there was none. Rust found it by reading; the many-peer harness writes no delete and runs no
  fallthrough prefix, so it could not.
- **G-16a-2…5.** A side that binds nothing; members with one root; the rule an inner merge reads; what a conflict
  entity's `base` names.

### 23.2 The virtual base is the inner merge's result `[MUST]` (replaces 22.4's third bullet)

**An inner merge is a merge.** It is §5 applied to the running base and the next member, under its own base (22.4) and
its rule (23.4), with 22.3's order, and **the virtual base binds every binding it makes**: a resolved entity, `low` at
an unresolved conflict, the edit at an open delete against an edit (23.3), `low` at the path and `high` beside it under
`keep-both`. It writes no conflict entity; that is peer-local working state, and a virtual base is a snapshot.

**Why 22.4's reason does not hold.** *"A binding the base had and a side lacks reads as that side's deletion"* is true,
and it guarded against a copy a side does not hold. Under 22.3, which entity keeps the path and which goes beside it,
and the copy's name (`hex8` of `high`, §2.3), are functions of the two entities alone. So **every side that merged
those two members under that rule holds exactly the inner merge's result**, and a side lacks a binding of it only
because something after that merge changed it, which is a change the outer merge should take. The reason was sound
under the version-hash order, where which copy existed depended on the order merges ran in. It was written beside
22.3 and argued against the state 22.3 replaced.

**What 22.4 as written costs, beyond G-16a-1:** a side that resolved the conflict (deleted the copy, or bound `high`
and deleted the copy) has its resolution undone. The base binds `z` and no copy, so the resolution reads as one more
concurrent change: a conflict at the path, and the copy kept because the other side *"added"* it.

**Go's repair is between the two.** It binds `low` and drops the copy, so it removes G-16a-1's conflict and keeps the
resurrected copy. **Its K5 red is not explained by this argument.** A binding both sides hold and the base lacks reads
as both adding it, which keeps it and drops nothing. So the trace of that run is owed. If it shows a mechanism that
also reaches this rule, this section is withdrawn before it is built (go `-16-a`, A-16a-2).

### 23.3 An open conflict against a delete binds the edit `[MUST]` (G-16a-2, R-16a-1)

Where a merge leaves a delete against an edit open (`three-way-fallthrough`, or a handler that answers unresolved),
**the edit is bound at the path.** The conflict entity's `local` is the edit and `remote` is absent; `caller_side`
says which side was the caller's, as at any conflict.

- **Why the edit and not the marker's byte order** (rust's recommendation): §2.2's premise is that at an open conflict
  *"the entity at the conflicting path is NOT replaced — the document stays visible."* An open conflict is a
  question put to a person. The delete is a one-step answer to it (`resolve` with the deletion). Unbinding by byte
  order would hide the document in about half the cases, on a basis §2.3 itself calls *"convergent but arbitrary."*
  `deterministic` stays the value for a deployment that wants the byte order.
- **It changes no meaning.** `three-way-fallthrough` means *explicit conflict signalling*, and it still signals. What
  it bound was never part of its meaning: it was the version order, which is the defect.
- **22.3's fifth bullet is corrected:** three of `deletion_resolution`'s values read which side deleted. The fourth
  bound by order, and now binds the edit.
- Go's reading (absence ranks after any entity) gives the same binding at every site where 22.3 orders two sides and
  one is absent. Under 23.3, no such site is left outside `deletion_resolution`.

### 23.4 An inner merge reads the rule an outer merge reads `[MUST]` (G-16a-4)

An inner merge resolves its rule by §5.1's cascade, with step 0 reading **its own base's** rule record, and takes no
per-call value. Go's reading is the rule.

- **Not §2.3's default.** The virtual base must be the state the sides hold, and the sides merged under the cascade.
  A base merged under another rule disagrees with both sides at every path the peer's own rule decides, and that is
  G-16a-1's cost brought back by configuration.
- **Two peers with different peer-local rules** at a prefix that binds no rule record name two virtual bases. Their
  merges already differ there: §5.1's precedence says a peer-local config deciding such a path voids §7.2's guarantee.
  The cross-peer promise is for a prefix whose rule travels with it (R-4), and there every peer names one base.

### 23.5 Members with one root fold in together (G-16a-3)

Go's reading is the rule. *M* is ordered by root; **the members sharing a root are one step**, folded in at once,
and the running base's parents name all of them, so the next inner base is found over their joint ancestry. Picking
one member of a root would need a rule for which, and every such rule reads a version hash.

### 23.6 A conflict entity's `base` is an entity (G-16a-5)

**§2.2's type block is right, and §5's pseudocode agrees with it.** The merge loop rebinds `ancestor_hash =
ancestor_bindings.get(path)`, so `base: ancestor_hash` writes the base's entity at the path. The two readings come
from the name being reused for the version. **22.4's *"a conflict entity's `base` carries it"* is struck.** Under a
virtual base, the conflict entity's `base` is the virtual base's entity at that path. Where an inner merge minted that
entity (a field merge), a merge that applies stores it, so the hash resolves. `find-ancestor` still answers the
virtual base's name. Go changes nothing.

### 23.7 Homes, added to 22.6

| home | today | reads |
|---|---|---|
| §2.3 `three-way-fallthrough` row | *"local-by-deterministic-hash entity stays at the path (or path unbinds …)"* | the edit stays at the path (23.3) |
| §2.2 type block, `local` | *"Absent when that side deleted the path"* | never absent at a delete against an edit; `remote` is |
| §5.2's merge loop, the unresolved arm | *"Keep the local state at the path"* | `low` at an edit against an edit; the edit at a delete against an edit |
| §5.2's merge loop, `ancestor_hash` | the name the version also has | `base_entity` (wording only; 23.6) |
| `find_merge_base` and §3.3 | 22.4 | 22.4 with 23.2, 23.4, 23.5 |
| 22.3, fifth bullet | *"`deletion_resolution` is unchanged"* | corrected by 23.3 |

### 23.8 Rows, added to and replacing 22.7's

| row | requirement |
|---|---|
| `REV-CRISS-CROSS-SAME-PATH` | G-16a-1's shape at **one** path. Under `keep-both`: `x'` at `doc`, `high` beside it unchanged, no new copy. Under `manual`: `x'` at `doc`, no conflict entity. Red under 22.4's inner-base entity and under `smallest-base` |
| `REV-VIRTUAL-BASE-KEEPS-A-RESOLUTION` | the same criss-cross; one side deletes the copy after its merge, the other is unchanged: no copy and no conflict in the result. Red under 22.4's inner-base entity |
| `REV-VIRTUAL-BASE-IS-THE-INNER-RESULT` | **replaces `REV-VIRTUAL-BASE-INVENTS-NOTHING`.** An inner merge with a `keep-both` conflict: the virtual base binds `low` at the path and `high` beside it |
| `REV-FALLTHROUGH-EDIT-HOLDS` | a delete and an edit at one path under `three-way-fallthrough`, reached through two pairs of heads whose version order is opposite: the edit bound in both results, and a conflict entity at each whose `local` is the edit. Red under the version rank |

`REV-KEEP-BOTH-BY-CONTENT`, `REV-CONFLICT-SIDE-BY-CONTENT`, `REV-CRISS-CROSS-VIRTUAL-BASE` (two paths) and
`REV-VIRTUAL-BASE-ORDER` stand.

**Many-peer.** K3 **and K5** at S5 (N = 3, 5), S8, S14 and a new S16 (S14's two writers, one of them deleting, under a
`three-way-fallthrough` prefix), as rates, each red under `version-rank` and `smallest-base`. Run with the 22.4
inner-base entity as a third mutation, so the two bases are compared on one harness. **S10 leaves 22.5's claim.** A
star merges at its hub, so it seldom forms a criss-cross, and go measured it discriminating neither mutation. It still
carries its own K-rows.

**Realization.** Rests on §5 (an inner merge is a merge), §2.2, §2.3, §5.1, and content hashes. No field, operation or
code. **Configuration space:** none. **Not claimed:** 22.5 stands. Every merge order reaching one root is measured,
never claimed. **Folds with §22 as `EXTENSION-REVISION` 3.21** once two kernels run 22.7's rows as amended here, red
under their mutations, and one kernel reports the many-peer rows above.

## §24 Amendment 13 (2026-12-16): §23.2 is withdrawn; an inner merge decides nothing; keep-both never ranks a deletion marker `[MUST]` (§2.3, §3.3, §5.1, §5.2)

**From the first build of Amendment 12** (G-16d-1…3) **and the second kernel's** (R-16e-1…3). It withdraws 23.2,
restates 22.4's third bullet once, for every kind of decision, and corrects 23.4. 23.3, 23.5 and 23.6 stand.

### 24.1 What was measured

S5/5, 30 runs per base, interleaved on the same seeds in one load window, K3 (heads that never agree):

| the virtual base at an inner conflict | K3 red |
|---|---|
| 22.4: the inner base's entity, nothing beside | **0/30** |
| 23.2: `low` at the path, `high` beside | **7/30** |
| `low`, nothing beside (the scratch repair) | **8/30** |

The many-peer rows under the current rule (22.4 with 23.3) are green at S5/3, S8, S14 and S16, ten runs each, with
one K5 red at S5/5 (1/10): a write lost under 22.4, untraced. A deterministic in-process mesh never fails under any of
the three bases, so the red needs merges running while the heads they read move.

**23.2's own condition is met.** It said it is withdrawn if the repair's mechanism reaches it. The two differ only in
the copy beside the path, and the copy path reads alike under both, so the measurement reaches 23.2 directly.

### 24.2 Why 23.2 fails: an inner merge's result is a state no side need have passed through

23.2 argued: *"every side that merged those two members under that rule holds exactly the inner merge's result."* True
of a side that merged that pair **directly**. A side that holds both members in its history reached them through
other merges, in another order, and **three-way merge is not associative** (22.5): `merge(merge(P, X), Q)` and
`merge(P, Q)` can bind different entities at one path. So a virtual base holding the inner result claims an agreement
the sides do not have. A side whose path binds the other entity reads as having *changed* it against that base, wins
one-sided, and the next pair, whose base binds the other entity, flips it back. That is the red run's shape: the
heads differ only at one path, and every head holds a copy of the entity at its own path.

**A merge base is evidence of what both sides already hold.** A binding qualifies when both sides descend from it. A
binding a merge **decided** qualifies only at a side that ran that merge. 22.4's *"an inner merge invents nothing"* was
right, and its stated reason (an invented copy reads as a deletion) was a symptom of this one.

### 24.3 An inner merge decides nothing `[MUST]` (replaces 22.4's third bullet and 23.2)

At each path, the virtual base binds:

- the members' entity, where the two members bind one entity (or both bind nothing);
- **the changed member's entity, where exactly one member differs from the inner base** (a clean take: the change is in
  both outer sides' history, and nothing was decided);
- **otherwise the inner base's entity, or nothing where the inner base binds nothing, and no binding beside it.**

**Nothing else.** No strategy, field merge, deletion resolution or handler runs inside an inner merge, and no
`.keep-both-` path is made there. **Every peer computes one virtual base from the DAG alone**, whatever its rule or
capability. 22.4's *"every peer computes one hash"* now holds without a condition.

- **23.4 is corrected.** An inner merge reads no rule, because a clean take needs none. *Why not the cascade:* a rule
  only decides a path where both members changed it, and those paths take the inner base's entity.
- **R-16e-2 (`A-F12-1`, a handler in an inner merge) is answered by it.** No handler runs, so the virtual base is not
  a function of the caller's capability. Rust's alternative (*"an inner merge never delegates"*) is the rule, with the
  inner base's entity, not `low`, at such a path.
- **23.6 stands, narrowed.** An inner merge mints no entity, so a conflict entity's `base` is always an entity some
  member's history holds.

**The cost, recorded as measured and accepted:** G-16a-1. Two sides that each merged `P` and `Q` and resolved a
same-path conflict alike still see both changed against the inner base: a new copy under `keep-both` or a conflict
under `manual`, on a path nobody edited concurrently. Where a side deleted the copy after its merge, the copy can come
back. Both resolve to one result everywhere (22.3), so neither holds the mesh apart. **The pairwise design cannot remove
this cost without a base that claims agreement the sides do not have.** `AUDIT-2026-12-16-a-the-history-converges-the-merge-does-not-and-a-shared-folder-could-be-a-function-of-its-writes`
§5 names a design that would.

### 24.4 Keep-both never ranks a deletion marker `[MUST]` (G-16d-2; §2.3, §5.1)

Under `three-way-fallthrough`, a delete against an edit goes to the path's strategy. **Under `keep-both`, the edit
holds the path, and nothing is kept beside it.** A deletion marker is not content. It is never ranked, never copied
and never bound at a path while an edit of that path is kept. *Why:* `keep-both` means *lose no content*, and the only
content in a delete against an edit is the edit. Ranking the marker by content hash hid the document in about half the
cases, and moved the edit to a name nobody chose. That is §23.3's defect in the arm §23.3 did not reach. **23.3's
first sentence now reads:** *where a merge leaves a delete against an edit open, or a strategy that keeps both sides
meets one, the edit is bound at the path.*

### 24.5 S16 leaves its conflicts open (G-16d-3)

S16 as written runs `keep-both` follows, so a delete against an edit is never open and 23.3 is not exercised. **S16 runs
its fallthrough prefix under `manual`**, so conflicts stay open. Its K5 counts a write as held **at a peer** when that
peer binds it at its path or names it in an open conflict entity there (`local` or `remote`). Report K5 per peer, with
the peer that recorded each conflict. An entity named only in another peer's conflict record is **not** held at this
one. Conflict entities are peer-local (§2.2), and counting what a peer cannot show its user would measure the
harness's view, not the peer's.

### 24.6 Readings

- **R-16e-3 item 1 (22.3's *floor format*).** The text decides: the order compares floor-format content hashes,
  derived for a side homed at another format. Rust's reading is the rule. Go's comparison of the binding's own bytes
  ranks a SHA-384 side by its algorithm code. Rust has asked go to correct it (rust `-16-f`).
- **R-16e-3 item 3 (a `409` naming a virtual base).** Left as is. Under 24.3 the virtual base still binds only
  entities its members' histories hold, so a record body held by no peer that merged it is no more likely than at a
  real base.

### 24.7 Rows, replacing 23.8's

| row | requirement |
|---|---|
| `REV-VIRTUAL-BASE-DECIDES-NOTHING` | **restores and widens `REV-VIRTUAL-BASE-INVENTS-NOTHING`.** An inner merge whose members both changed one path, under `keep-both`, under a field-mergeable kind and under a handler: the virtual base binds the inner base's entity at each, no `.keep-both-` path; and two callers whose capabilities differ on the handler name one `find-ancestor` hash. Red under 23.2's inner result and under a handler run in the inner merge |
| `REV-VIRTUAL-BASE-CLEAN-TAKE` | an inner merge where one member changed a path and the other did not: the virtual base binds the change. Red under *inner base's entity at every differing path* |
| `REV-FALLTHROUGH-EDIT-HOLDS` | as 23.8 |
| `REV-KEEP-BOTH-FALLTHROUGH-EDIT-HOLDS` | a delete and an edit at one path under `three-way-fallthrough` and `keep-both`, the edit drawn to sort after the marker, from both ends: the edit at the path, no `.keep-both-` path, no conflict entity. Red under a marker ranked by content hash |

**Withdrawn:** `REV-CRISS-CROSS-SAME-PATH`, `REV-VIRTUAL-BASE-KEEPS-A-RESOLUTION`, `REV-VIRTUAL-BASE-IS-THE-INNER-RESULT`.
They assert 23.2's behaviour. A kernel that built them keeps them as 23.2's mutation rows. `REV-KEEP-BOTH-BY-CONTENT`,
`REV-CONFLICT-SIDE-BY-CONTENT`, `REV-CRISS-CROSS-VIRTUAL-BASE` (two paths) and `REV-VIRTUAL-BASE-ORDER` stand.

**Many-peer:** as 23.8, with **23.2's inner result as the third mutation** in place of 22.4's, and S16 as 24.5.

**Realization.** Rests on §3.3 (the ancestry walk and *M*), §5's per-path comparison of base, local and remote, and
content hashes. No field, operation or code. **Configuration space:** removed: the rule and handler an inner merge
reads. **Folds with §22 and §23 (less 23.2) as `EXTENSION-REVISION` 3.21** once two kernels run 24.7's rows red under
their mutations, one kernel reports the many-peer rows, **and the one K5 red under the rule being folded (S5/5) is
traced.** A lost write under the rule being folded is not a rate to report; it is a defect to explain first.

## §25 Amendment 14 (2026-12-16): the lost write was an apply, the conditional bind is one step, the cost under `manual` is the newest save, and 3.21 folds `[MUST]` (§4.4.4 invariant (2))

**From the trace 24.7's condition asked for** (G-16f-1, -2), **the first many-peer run of Amendment 13** (G-16h-1, -2) and
a second kernel's check of its own apply (R-16h-1, G-16f-3).

### 25.1 The S5/5 lost write is not in any merge rule (G-16f-1)

Traced with a per-peer record of every change at a path. The writer's own `merge` applied its result into the live tree
0.57 ms after a `put` at the same path, and overwrote it. The apply read the path, found it still bound as `from`
bound it, and then wrote: **two steps**, and the put landed between them. No version ever held the put, so no merge
decided anything about it. A seam test lands a put in that gap and is red under a read-then-write bind. Bound in one
step, S5/5 is green in 100 of 100 runs (1 in 40 before, on the same code otherwise). **24.7's third condition is met:
the red is explained, and it is not the rule being folded.**

### 25.2 The check and the binding are one step `[MUST]` (G-16f-2; §4.4.4 invariant (2))

Invariant (2)'s last paragraph (*"The conditional bind stays: … a user's edit made during the transcription is left
alone"*) gains, after it: **"The check and the binding are one step against every other write to that path: a write
that lands after the check is not overwritten."** The rule was right and incomplete. Every in-process row passed under a
read-then-write bind, because each landed its live write between two paths, where the read sees it. A write that lands
**inside** one path's read and write is the case, and only concurrency makes one. One kernel's bind was already one
step (a compare-and-swap against `from`'s value); its row was blind in the same way, and now is not.

- **`checkout` is in invariant (2)'s list of writers**, so its bindings are already conditional under 3.20, and a put
  that lands during a checkout stands. A checkout that binds unconditionally is a defect against the landed text, not
  an open question. The put is versioned by the next auto-version. The answer gains no field.

### 25.3 The cost under `manual` is the newest save, not a spurious conflict (G-16h-2; restates 24.3's cost)

24.3 recorded the cost as *"a new copy under `keep-both` or a conflict under `manual`, on a path nobody edited
concurrently"*. **Measured under `manual`, it is larger.** S14 with every follow under `manual` (two writers, one path,
six rounds, four peers): K5 red 10/10; S16 7/10; the rule as it was before 24.3 gives the same rates. At the end every
peer shows an older save, while the writers' newest saves are in every history (K4 green). Of 65 lost-at-a-peer
instances, 56 are named only in a conflict entity that peer has superseded, and 9 are in no record at that peer: all 9
at peers that do not write. Three mechanisms, each traced:

1. **A display reads as a write.** An open `manual` conflict leaves one side bound at the path. The next pairwise merge
   reads that binding as the version's change against its base, so an older save shown by one merge competes with a
   newer one as if they were concurrent.
2. **The record is replaced.** A new conflict at a path supersedes the open one (§2.2), naming the two sides that merge
   compared, often two displays.
3. **A peer that only syncs records nothing.** A fast-forward records a conflict only for a merge naming the peer's own
   previous head.

**24.3's cost now reads:** *under `keep-both`, a new copy on a path nobody edited concurrently; **under `manual`, a
person's newest save can leave the path and the open conflict entity, and at a peer that does not write, every
conflict entity it holds. The save stays in every peer's history.*** **Not claimed by 3.21:** that a peer following
under `manual` shows a person every save no other save descends from. Each mechanism is a pairwise merge reading what
two heads **bind** as what was **written**, which 24.3 already says the pairwise design cannot remove. Two narrower
repairs exist (a record that accumulates the sides it supersedes; a fast-forward that records conflicts across its
span), and neither reaches mechanism 1. `PROPOSAL-EACH-FILE-IS-DECIDED-BY-ITS-OWN-WRITES-A-SYNC-MERGE-DECIDES-NOTHING-AND-A-CONFLICT-TRAVELS-IN-THE-VERSION`
removes all three by construction (its §10.9), and S14/manual and S16 are its first K5 rows.

*Why keep-both read green:* the newest save is somewhere in the folder, as a copy, and K5 counted any path. Whether it
keeps the name was not measured. A claim about what a peer keeps is measured under a strategy that keeps nothing beside.

### 25.4 3.21 folds (G-16h-1)

**24.7's condition is met:** its rows run red under their mutations at two kernels, one kernel reports the many-peer
rows (K3 and K5 green at S5/3, S5/5, S8, S14 and S16 under `keep-both`), and the one K5 red is traced (§25.1). **The
amendments fold: §22, §23 less 23.2, §24 and this one, as `EXTENSION-REVISION` 3.21, with §25.3's cost stated in the
text.**

*Why fold a rule the per-file proposal will retire.* It is what both kernels run. It removes the four version-hash
reads that held S14 apart under 3.20 (22.1). And the per-file proposal has a condition that can fail (its §7 item 4,
the cost of the walk): if it fails, 3.21 is the rule. Holding 3.21 for it would leave the landed text describing a
merge nobody runs.

### 25.5 Rows

| row | requirement |
|---|---|
| `REV-APPLY-CONDITION-IS-ATOMIC` | a put lands at a path after an apply has read it and before it binds (a seam, tried after each read): the put stands, and the next auto-version holds it. **Red under a read-then-write bind**, while a row that lands the put between two paths stays green under it |
| `REV-CHECKOUT-LEAVES-A-LIVE-WRITE` | the same seam inside a `checkout`: the put stands. Red under an unconditional checkout bind |

**Realization.** Rests on §4.4.4 invariant (2) and the location index's conditional write. No field, operation or wire
form. **Configuration space:** unchanged.

## §26 Amendment 15 (2026-12-17): a cross-link's place in history is the content versions under it, at `since` and at the relationship; `since` is a list `[MUST]` (§3.4, §4.4.6, §4.4.8, §4.4.9)

**From the first kernel's count** (G-16k-0, G-16k-1), made for the per-file proposal's §12.4 and found in the landed
text: the same cause, under 3.20's cross-links.

### 26.1 What was measured

S8, three runs, the 3.21 build with no per-file code: **24–33% of the first `fetch` pages that carried a `since` had it
dropped as unplaceable, and those pages carried 73–83% of every version served** (about 110 versions a page, against
about 11 on every other first page). Every dropped `since` was a cross-link that no reference reached. No error is
reported anywhere, and none should be: §4.4.6 makes an unplaceable `since` a full walk, not a fault.

**Nothing is lost.** A dropped `since` serves versions the follower already holds. Every write still arrives and the
content store keeps one copy of each entity. The cost is bandwidth and walk time, on a quarter to a third of pulls.

### 26.2 The cause

A cross-link's parents are the content versions under the two heads (§4.4.4 invariant (3), *Two heads with one root*).
When a peer learns one more content version, its new cross-link `X2 = {A, B, C}` is **not a descendant** of its old
one, `X1 = {A, B}`. That is what makes one set of content versions one hash, and it stays. But §3.4 and §4.4.6 place a
version in history by ancestry, which assumes every new head descends from the old one. Invariant (3) already reads
`in_sync` by the content versions under the heads. `ahead`, `behind` and `since` still read ancestry.

### 26.3 The rule `[MUST]`

**A version's place in history is the content versions under it. `v` is at or behind `h` when every content version
under `v` is `h` or an ancestor of `h`.** A content version is the only content version under itself, so for content
versions this is ancestry, unchanged.

| site | as landed | now |
|---|---|---|
| `fetch` `since` (§4.4.6), and `pull`'s *Where to start* (§4.4.8) | one version; one the responder cannot place makes the walk a full one | **`since` is a list** (`array_of system/hash`, optional). A version is behind `since` when it is behind any member. A `pull` passes the content versions under its remote pointer. A member the responder cannot place is dropped alone, and the walk runs from the rest; with none left it runs from the start, as today |
| relationship (§3.4), read by `merge`'s fast-forward and by `push` (§4.4.9) | `behind` and `ahead` by `is_ancestor` | `behind` when local is at or behind remote and they differ, `ahead` the other way, by this rule. `push` fast-forwards a remote it covers |

**`push` over a stale cross-link, as landed.** A remote at `X1` and a pusher at `X2` are `diverged` by ancestry, so
`push` refuses. Whether a pull first recovers depends on whether the two roots differ. The first kernel read this and
has not run it, because its `push` is not built. The row below settles it either way. The rule above is right in both
cases.

**Checked, and unaffected:** a `fetch` page's `frontier` (a replaced cross-link has no child, so no page names it),
kept versions (a reference), `log` and `find-ancestor` (queries over the history, outside which a replaced cross-link
lies, as any unreferenced version does).

*Why fold it now and not with the per-file proposal.* The defect is in the landed text, and 3.21 has not folded. The
per-file proposal's §12.4 states the same rule over derived versions, which include this case once it folds. Folding
3.21 without this rule would land text with a defect that has already been measured.

### 26.4 Rows

| row | requirement |
|---|---|
| `REV-SINCE-IS-UNDER` | `F` follows `P`, and `F`'s pointer is the cross-link `X1 = {A, B}`. `P` learns `C` and moves to `X2 = {A, B, C}`, then commits once. `F`'s next pull is served no version under `X1`: only `C`'s history, `X2` and the commit. **Mutation:** `since` as the pointer alone (the whole history served) |
| `REV-RELATIONSHIP-IS-UNDER` | local at `X2`, remote at `X1`: `check_relationship` answers `ahead`, and the other way `behind`. Where `push` is built, it answers `pushed` and the remote moves to `X2`. **Mutation:** relationship by `is_ancestor` (`diverged`) |

**Condition for §26 to fold with 3.21:** one kernel builds it in its default build (the first kernel holds the code
behind its spike), S8 under 3.21 shows no `since` dropped, and both rows are red under their mutations.

**Realization.** Rests on `fetch`'s walk and §3.4's relationship. **One wire change:** `fetch-params.since` becomes a
list. No new operation, code or type. **Configuration space:** unchanged.

**Target, added:** `EXTENSION-REVISION` §3.4, §4.4.8, §4.4.9 (§4.4.6 is already listed).

**3.21 folds:** §22, §23 less 23.2, §24, §25 and §26.

## §27 Folded — 2026-12-17: Amendments 11–15 as `EXTENSION-REVISION` 3.21

**The conditions, met.** §25.4: 24.7's rows red under their mutations at two kernels, one kernel's many-peer rows
(K3, K5 at S5/3, S5/5, S8, S14, S16 under `keep-both`), and the one K5 red traced (§25.1). §26.4: the first kernel
builds §26 in its default build, both rows red under their mutations, and S8 under 3.21 dropped no `since` on 1,272
first pages.

| item | site |
|---|---|
| 22.2, 22.3 | §4.4.4 *The order at a path* replaces *Merge side ordering*; `order_at_path` replaces `normalize_merge_sides` and is read per path; §2.2's type block and *Side-channel storage*; §2.3's `source-wins`, `target-wins`, `keep_both_order`; §2.4's `merge_order` comment |
| 22.4, 23.5, 24.3 (23.4 corrected) | §3.3: the virtual base, members sharing a root folded together, an inner merge decides nothing; `find_merge_base` over sides, `virtual_base`, `inner_merge`; the rule record read from the virtual base's root; §4.4.10 names it |
| 23.3, 24.4 | §2.3's `three-way-fallthrough` row and *KeepBoth path naming*; §5.1: `apply_deletion_resolution` written (it was called and never defined), fallthrough to `resolve_by_strategy`, `keep-both` binds the edit; §4.4.4's unresolved arm |
| 23.6 | §4.4.4's loop: `base_entity` |
| 25.2 | §4.4.4 invariant (2): the check and the binding are one step; `conditional_bind` written atomic |
| 25.3 | §7.2 *What a pairwise merge costs*, with its *not claimed* |
| 26.3 | **§3.4 states the rule as the definition of a version's place**, not as a list of sites, with *cross-link*, *content version* and `under`/`maximal` moved there from §4.4.4; `at_or_behind`; `check_relationship`; §4.4.6 `since` a list, a member dropped alone, `has_more`; §4.4.8 *Where to start*; §4.4.9's integration and *Diverged* wording |
| 22.2 (g) | §7.2 condition (g), and *Three or more peers* with 22.5's *not claimed* |
| rows | §11.2: four MUST rows, the smallest-hash row replaced, `pull`'s start; §11.2a: the twelve rows of 22.7, 24.7, 25.5 and 26.4 standing (23.8's three withdrawn rows are not carried) |

**Guides changed with it:** `GUIDE-REVISION` 1.4 (the merge base, the order at a path, the strategy table,
`since` a list, `pull`'s start); `GUIDE-REVISION-AUTO-VERSION` 1.4 (*Deterministic* explained from content).

**Not carried:** that admission is decided once per operation is the core's rule, and goes to the core as its own
proposal. The per-file proposal keeps §12.4's rule for derived versions, now stated over §3.4's definition.

## §28 Amendment 16 (2026-12-17): `since` names what the caller holds, so it excludes by ancestry; a version asked for by name is served; `checkout` binds as every transcription does `[MUST]` (§3.4, §4.4.6, §4.4.8, §4.4.12, §11.2a)

**From three kernels' builds of 3.21.** Each read §4.4.6's `since` against its text, for the same reason, before this
was written; that agreement is not the argument, which is 28.1's. Two items that 3.21's fold left in the body are
corrected with it (28.3).

### 28.1 `since` excludes by ancestry `[MUST]` (corrects §26.3's first row)

**The hole.** §26.3 put `fetch`'s `since` among the sites that read §3.4's *at or behind*. `since` names what the
caller **holds**. *At or behind* says where a version's **content** is. A caller that holds every content version under a
cross-link does not thereby hold the cross-link's own entry.

**The case, reachable in 3.21.** The responder's head `W` is a commit on the cross-link `X = {A, B}`. The caller's
`since` is `M`, a commit on `X2 = {A, B, C}`. `X` is at or behind `M`, so it is withheld. `W` is served and names `X` as
a parent, so the caller's next page asks AT `X` under the same `since`, and is answered nothing. Only §4.4.8's deepen,
which asks with no `since`, brings `X`, and it brings the whole history with it: the re-send §26 exists to end. Under
the per-file proposal a derived version is the same case.

**The rule.** §4.4.6 *The walk*, first bullet, reads: **"Behind `since` is each member and every version reachable from
one by parent links. The returned set is the versions reachable from the walk's start and behind no member."** §3.4's
sentence naming what reads its placement keeps the relationship and `pull`'s start, and drops `fetch`'s `since`. The
`since` field comment reads *"the walk returns no member and no ancestor of one"*.

**Why §26's measurement still holds.** What ended the dropped `since` is `pull`'s **start**: the content versions under
its remote pointer. They are never replaced, so the responder can always place them, and ancestry places them exactly.
`REV-SINCE-IS-UNDER` passes under both readings and cannot tell them apart. 28.4's first row can.

### 28.2 A version asked for in `frontier` is served `[MUST]`

A caller can hold a version and not its history: a shallow fetch, or a history bound (§8.6). It names that version in
`since` because it holds it. When a later version names one of its unheld ancestors as a parent, the caller asks AT
that ancestor, and under 28.1 alone the ask is answered nothing: the caller must deepen to recover one version. **A
responder never refuses an explicit ask because it judges the caller to hold the version.** The caller knows what it
holds, and `since` is only its summary of that.

§4.4.6's `frontier` bullet gains: **"A listed version is returned even when it is behind `since`. The walk from it still
stops at `since`."** The `has_more` bullet reads: *"… a version reachable from the walk's start, and either listed in
`frontier` or behind no member of `since`, was not returned."* The `frontier` field comment reads *"The walk begins AT
each listed version, inclusive, instead of the head. Each listed version is returned, and the walk from it still stops
at `since`."*

- **What it costs:** only the versions asked for. A caller that wants a whole gap at once still deepens (§4.4.8).
- **Unchanged:** a listed version that is not in the prefix's history answers `404 version_not_found`.

### 28.3 Two corrections the 3.21 fold left in the body

- **`checkout` binds conditionally (§4.4.12; completes §25.2).** §25.2 says `checkout` is in invariant (2)'s list of
  writers, and that a checkout binding unconditionally is a defect against the text. The fold changed invariant (2)
  and not §4.4.12, whose pseudocode still binds unconditionally and whose *Uncommitted changes* paragraph still says
  uncommitted changes are overwritten. The pseudocode's two loops become
  `conditional_bind(prefix + path, current_bindings.get(path), null)` and
  `conditional_bind(prefix + path, current_bindings.get(path), hash)`, run inside the head writers' serialization as a
  merge's apply is. The paragraph reads: *"**Uncommitted changes.** A path whose live value differs from the committed
  head's is a live write, and checkout leaves it as it is (§4.4.4 invariant (2)). The next version records it. Checkout
  MUST NOT refuse because the tree holds uncommitted changes."* The bullet list under *What checkout does to the tree*
  gains: *"A path whose live value is not the committed head's is left as it is."*
- **`REV-CRISS-CROSS` (§11.2a; completes §27's replacement of the smallest-hash row).** *"`find-ancestor` returns the
  smaller hash at both"* reads *"`find-ancestor` returns one hash at both, the virtual base's name (§3.3, §4.4.10)"*.

### 28.4 Rows

| row | requirement |
|---|---|
| `REV-SINCE-BEHIND` | the responder's head `W` is a commit on `X = {A, B}`; the caller holds `M`, a commit on `X2 = {A, B, C}`, and fetches with `since = [M]`: `X` is returned with `W`, and no ancestor of `M` is. **Mutation:** `since` read by *at or behind* (`X` withheld, and a `frontier` page at `X` under the same `since` returns nothing) |
| `REV-FRONTIER-BEHIND-SINCE` | a caller fetches with `since = [M]` and `frontier = [Q]`, `Q` a strict ancestor of `M`: `Q` is returned, and no ancestor of `Q` is. **Mutation:** a listed version behind `since` skipped (nothing returned, `has_more` false) |
| `REV-CHECKOUT-LEAVES-A-LIVE-WRITE` | the committed head binds `e₁` at `p`, the target binds `e₂`, and an uncommitted put has bound `e₃`: after `checkout` the live tree binds `e₃` at `p`, and the next version records it. **Mutation:** the unconditional bind (`e₂` bound) |

### 28.5 The fold condition

Each part folds as `EXTENSION-REVISION` 3.22 when the check set carries its rows, each shown red under its mutation, and
two kernels pass them. **A part whose condition is met folds without the others.**

| part | built at | owed |
|---|---|---|
| 28.1 | three kernels (each reads ancestry) | `REV-SINCE-BEHIND` in the check set |
| 28.2 | none | two kernels build it; `REV-FRONTIER-BEHIND-SINCE` |
| 28.3, `checkout` | two kernels (conditional binds) | `REV-CHECKOUT-LEAVES-A-LIVE-WRITE` in the check set |
| 28.3, `REV-CRISS-CROSS` | wording | none: folds with the first part that does |

**Realization.** Rests on `fetch`'s walk and `conditional_bind`. No new field, operation, code or type. **Configuration
space:** unchanged.

## §29 Folded — 2026-12-17: Amendment 16 as `EXTENSION-REVISION` 3.22

**The conditions, met (§28.5), every part.** The three rows are in the first kernel's check set, each red under its own
mutation and green under the other two, at the kernel and over the wire. **28.1 and 28.3's `checkout`:**
three kernels pass. **28.2:** three kernels pass, each scored by the first kernel's validator (`revision` 142 P · 0 F at
each). *Consistent under one oracle, which is not independent convergence.*

| item | site |
|---|---|
| 28.1 | §4.4.6 *The walk*, first bullet; the `since` field comment; §3.4's sentence naming what reads a version's place drops `fetch`'s `since`; §11.2's MUST row split in two |
| 28.2 | §4.4.6's `frontier` bullet and the `frontier` field comment; the `has_more` bullet |
| 28.3, `checkout` | §4.4.12: both loops bind by `conditional_bind` inside the head writers' serialization; *What checkout does to the tree* gains its last bullet; *Uncommitted changes* rewritten |
| 28.3, `REV-CRISS-CROSS` | §11.2a's row reads the virtual base's name |
| rows | §11.2a: `REV-SINCE-BEHIND`, `REV-FRONTIER-BEHIND-SINCE`; `REV-CHECKOUT-LEAVES-A-LIVE-WRITE` gains §28.4's arm beside §25.5's, under one id, because the first kernel's check names both by it and neither arm detects the other's seam |

**Every home of the rule, enumerated by subject.** `GUIDE-REVISION` 1.5 §3.6 said checkout overwrites uncommitted
changes; it now says checkout leaves them. `SDK-EXTENSION-OPERATIONS` 0.19 §16's open question 5 rested on the same
sentence and is answered. No other text in `specs/`, `guides/` or the core reads `fetch`'s `since` by *at or behind*.

**Not carried:** nothing. The per-file proposal reads its `since` row through this fold (its §15.7).

## §30 Amendment 17 (2026-12-18): `remote_prefix`'s default is `prefix` as the caller gave it, resolved at the remote `[MUST]` (B-600; §4.4.6, §4.4.8, §4.4.9, §11.2a)

**From reading the three kernels against the text.** §4.4.6 said an absent `remote_prefix` defaults to *"same as
`prefix` (both peers use the same prefix)"*. That sentence has two readings, and §4.4.9's pseudocode took the one no
kernel built. It resolves `prefix` to the caller's absolute path and then defaults `remote_pfx` to that. A
peer-relative `files/x/` then asks the remote for its copy of `/{caller}/files/x/`, not its own `/{remote}/files/x/`.

**The three kernels send the caller's string unresolved on `fetch` and `pull`.** The remote resolves it in its own
frame, as core §1.4 resolves every peer-relative path where it is used. `push` sends nothing at any kernel yet (R-8).

### 30.1 The rule

The prefix sent to the remote is `remote_prefix`, or else `prefix` **as the caller gave it, never resolved by the
caller.**
- A peer-relative prefix names the remote's own subtree at that path. This is how one folder lives on N peers
  (FILES A7-1).
- An absolute prefix names that path as the remote holds it. This is how a holder of `/{D}/` follows another holder's
  copy of it.
- Resolving first collapses the first case into the second. It asks for a different prefix, which has its own history.

### 30.2 Sites

§4.4.6 gains *The remote's prefix* in client mode, and its field comment changes. §4.4.9's pseudocode and the
`push-params` comment change. §4.4.8 reads §4.4.6's fields with the same meaning, so it needs no edit.

### 30.3 Row

`REV-REMOTE-PREFIX-AS-GIVEN` (§11.2a), in both forms, with the mutation *the caller resolves first*.

### 30.4 Conditions

Built at three kernels before it was written: each sends `remote_prefix`, or else the caller's `prefix` as given, on
`fetch` and `pull`, read in source. **`push`'s half is authored, not
exercised:** no kernel's `push` sends.

## §31 Folded — 2026-12-18: Amendment 17 as `EXTENSION-REVISION` 3.23

| item | site |
|---|---|
| 30.1 | §4.4.6 client mode, *The remote's prefix* `[MUST]`; the `fetch-params` comment |
| 30.1, `push` | §4.4.9's `handle_push` pseudocode; the `push-params` comment |
| row | §11.2a `REV-REMOTE-PREFIX-AS-GIVEN` |

**Every home, enumerated by subject.** `remote_prefix` and its default appear nowhere else in `specs/`, `guides/` or
the core. FILES A7-1 and A7-2 pass both prefixes, and read the same under this fold.

**Not carried:** nothing. **The drive state:** the `fetch`/`pull` default is consistent at three kernels, read in
source. It is not driven by a check: the row is authored, not yet exercised. `push` is unbuilt everywhere.
