# EXPLORATION — keeping a folder in step is not merging a branch: what the field learned, and why each file is decided by its own writes

**Status:** Exploration (design record). Not a proposal, not normative. Written 2026-12-16.

**What this is for.** It is the foundational research behind how `EXTENSION-REVISION` keeps a shared folder the same
across several peers, and behind the design that replaces its pairwise merge for that job
(`PROPOSAL-EACH-FILE-IS-DECIDED-BY-ITS-OWN-WRITES-A-SYNC-MERGE-DECIDES-NOTHING-AND-A-CONFLICT-TRAVELS-IN-THE-VERSION`).
It is written so that nobody has to re-derive it: a developer asking *why does the merge work this way*, a person
asking *why did I get two copies of my file*, or a future designer about to reach for three-way merge again.

**Read with:** that proposal (the design), `EXTENSION-REVISION` §2.2, §3.3, §5, §7.2 (the landed text it changes),
`PROPOSAL-FOLLOWING-IS-FETCH-GOING-IN-IS-MERGE-AND-TWO-PEERS-MERGING-ONE-PAIR-OF-HEADS-MAKE-ONE-VERSION` §21–§24 (the
pairwise design and its measured limits), and `PROPOSAL-APP-CONVENTION-FILES` (what a person's folder does).

**Its standing.** Every external citation in §10 was checked against its source. The worked example in §3 is derived
by hand from the rules it names and is small enough to check the same way. The design it supports is a **draft**: it
is justified here, and it is validated only when independent implementations run its conformance rows.

---

## §0 The answer in one page

**There are two problems that look like one.** A person *merging* two lines of work (git, jj, Mercurial) is a
deliberate act with someone present to judge the result. A folder *kept in step* across several devices or people
(LOCUS, Coda, Unison, Dropbox, Syncthing) is an unattended background process with nobody present when it runs. The
field solves them differently, for a reason: the second must give the same answer **whatever order** the copies meet
in, and the first need not.

**What this project did.** `EXTENSION-REVISION` stores a content-addressed history of versions, and that history is
a proper replicated data structure: two peers holding the same versions hold the same history, in any order. It then
computed a folder's *current* state by git's method, merging **pairs** of heads three-way over a common ancestor. Each
such merge **decided** things and wrote its decisions into a new version that later merges read as fact. Three-way
merge is not associative, so the same edits meeting in a different order can produce a different folder, and a
concurrent edit can be lost (§3). The design was refined four times, each time removing one order-dependent decision,
and the last could not be removed.

**What the field does instead, and what this project now does.** Decide **each file by its own edits**: an edit that
a later edit to the same file was made on top of is superseded; the edits left are the file's *frontier*. **One edit
left is the file. Several is a conflict**, shown identically everywhere and never silently decided. This is the
version vector of 1983, the multi-value register of the CRDT literature, and the conflict copy a Dropbox or
Syncthing user already knows. Here the stored history is the clock, so nothing new is stored. A person closes a
conflict the way the literature says: **by writing** (keep one, delete the other).

**Why REVISION stays the home.** The design reads only the history REVISION already keeps. A separate sync extension
would need the same history and would make two authorities for one folder. What was wrong was the algorithm: the
right one for deliberate merges, used for the synchronizer's job.

---

## §1 Two problems, two answers

| | **merging two lines of work** | **keeping copies of one folder in step** |
|---|---|---|
| who acts | one person, once, deliberately | every copy, continuously, unattended |
| what it must guarantee | a reviewable result that reflects the person's choices | **the same result at every copy, whatever order edits arrive in**, and no edit silently lost |
| unit of decision | the whole tree, three-way, over a common ancestor | **each file**, by which edit was made knowing which |
| a conflict is | a question for the person present | a fact every copy shows alike, until someone writes |
| representative systems | git, Mercurial, jj, Fossil | LOCUS, Coda, Ficus, Bayou, Unison, Dropbox, Syncthing, Dynamo/Riak |

**Why the whole-tree method belongs to the first column.** A commit is a unit a person made, and a merge is a person's
act. Git's recursive strategy can afford to build a *virtual ancestor* when histories criss-cross, because a person
inspects the outcome. A synchronizer has no such person, and every copy must reach the same answer on its own.

**Within the second column there is a further split, and it matters here.** Unison and Dropbox's Nucleus engine keep
a **per-file merge base**: the last state the two sides agreed on (Unison's archive, Nucleus's *Synced Tree*, of
which its authors write *"you can think of each node in the Synced Tree as a merge base"*). That works because there
are exactly **two** parties, a client and its server or a pair of replicas. Systems with **many** peers and no hub
(LOCUS, Ficus, Syncthing, Dynamo) cannot keep one agreed base per pair, and track **causality per file** instead, with
version vectors. A folder followed among several peers is the many-party case.

---

## §2 What converges, and what did not

| layer | what makes two peers agree | converges by construction? |
|---|---|---|
| an entity | same type and data, same hash | yes |
| a tree's root | same path → hash bindings, same trie, same root | yes |
| **the history** (the set of versions) | union of content-addressed versions; a version is its root plus its sorted parents | **yes**: a grow-only set, joined by union |
| **the folder's current state, under pairwise merge** | a sequence of merges, each minting a version that later merges read | **no** |

**Where the belief that the merge is a CRDT came from.** The project's pre-publication design notes (*Convergence and
Distributed History*, its section *"The System Is a Layered CRDT"*) argued that the version graph is a
join-semilattice and that the merge is its join. They defined:

```
Merge(state_A, state_B) = (
  DAG:     state_A.DAG ∪ state_B.DAG ∪ {merge_version}
  Head:    merge_version.hash
  Content: three_way_merge(ancestor.trie, A.trie, B.trie)
)
```

and stated associativity *"for non-conflicting changes"*, commutativity under conflict *"IF resolution strategy is
commutative"*, and, in their summary table, that conflicting content with a CRDT handler converges *"always"*.

**Three things are wrong with that argument, and each is now visible in the text.**

1. **Adding `{merge_version}` makes it not a join.** The join of two histories is their union. A merge version is a
   new element, with content the merge chose, added *after* the join. Idempotence and monotonicity survive.
   Associativity of the *content* does not follow from associativity of union.
2. **Commutativity is not enough.** Order independence among three or more copies needs associativity, and
   three-way merge does not have it. The base of a later merge can be an earlier merge's output, so a decision enters
   the next comparison as if it were an edit.
3. **A perfect resolver does not rescue it.** The *"always"* row assumes that a commutative, associative resolver
   makes the merge order-independent. §3 shows a resolver with every algebraic property a CRDT has (`max`), under
   which pairwise three-way merge still loses a concurrent write, and under git's own recursive strategy every copy
   then *agrees* on the wrong answer.

**The later specification stated the limit honestly.** The pairwise design's own text says: *"Not claimed: that every
order of merging one set of writes reaches one root. Three-way merge is not associative in general"*
(`PROPOSAL-FOLLOWING-IS-FETCH-…` §22.5).

---

## §3 A worked example: a perfect resolver, pairwise merge, and a lost write

One file `x`, an integer, under a **max** handler (a CRDT: commutative, associative, idempotent). Three-way merge at a
path: if only one side differs from the base, take that side; if both differ, call the handler.

```
V0:  x = 0
VP:  x = 3   (parent V0)          VQ: x = 5   (parent V0)          VR: x = 4   (parent V0)
M1 = merge(VP, VQ), base V0  →  both changed  →  max(3,5) = 5
V7:  x = 2   (parent M1)          a person, having seen 5, sets 2
```

The writes are `VP`, `VQ`, `VR` and `V7`. `V7` was made on top of `VP` and `VQ`. **`VR` and `V7` are concurrent**:
neither was made knowing the other. A max register over concurrent writes `{2, 4}` should show **4**.

**Route A** (a peer that met `VR` against `M1` first):

```
S2 = merge(M1, VR), base V0      →  5 vs 4, both changed  →  max = 5   (S2 binds the same x as M1)
merge(V7, S2), base M1 (unique)  →  S2 equals base: "unchanged"  →  take V7  →  x = 2
```

**Route B** (a peer that met `VR` against `V7` directly):

```
merge(V7, VR), base V0           →  2 vs 4, both changed  →  max = 4
```

**The same four writes, two results: 2 and 4.** On route A, `VR`'s write is gone. The merge that absorbed it (`S2`)
produced a value equal to its base, so the next merge read *"nothing changed on this side."* Three-way merge infers
*who changed what* by comparing **states** against one base, and a decision that happens to equal the base is
indistinguishable from no edit.

**When the two peers meet**, their heads (`Z`, x = 2, and `W`, x = 4) have two maximal common ancestors, `V7` and
`VR`: a criss-cross. The result depends on the base rule:
- choose `V7` → 4; choose `VR` → 2. A rule like *"the smallest hash"* makes the answer a coin flip on hashes;
- git's recursive strategy merges the two into a virtual base: `merge(V7, VR)` = 4. Against base 4, `Z` changed and
  `W` did not → **2**. **Every peer converges, on the value that lost the concurrent write.**

**Decided per file by its writes**, the frontier of `x` is `{V7, VR}` on every route: `V7` supersedes `VP` and `VQ`
because it descends from them, and nothing supersedes `VR`. The handler sees `{2, 4}` → **4**, in any order and any
topology, and the merges themselves record no decision.

**What this shows and what it does not.** It does not show that pairwise merge usually fails. Most edits touch
different files and never meet. It shows that the property the system needs, *order independence with no lost
write*, is **not available** from pairwise three-way merge at any setting, which is why refining it converged
toward the per-file model rather than to a fixed point. A many-peer test harness running the pairwise design
measured the same shape as a rate: order-dependent heads, and a lost write.

---

## §4 The literature, by lineage

Each entry: what it established, and what this project takes from it. Full citations are in §10.

### 4.1 Causality per object: version vectors and siblings

- **Parker et al., LOCUS (1983).** *Version vectors* detect, per file, whether two copies are ordered (one was made
  knowing the other) or concurrent. Concurrent is a conflict, reported, never silently decided. **Taken:** the
  per-file causal test. A content-addressed history answers *"descends from"* directly, so no vector is stored.
- **Dynamo (DeCandia et al., 2007) and Riak.** Concurrent writes to one key are kept as **siblings**; a read returns
  them all with a causal context, and the client reconciles and **writes back with that context**, which supersedes
  every sibling it saw. Dynamo distinguishes *syntactic* reconciliation (one version descends from the other: drop
  the older) from *semantic* reconciliation (concurrent: the application decides). Riak later adopted dotted version
  vectors after plain vector clocks produced *sibling explosion* that depended on delivery order. **Taken:** a
  conflict is closed by a write that descends from every member, and nothing else closes it.

### 4.2 Disconnected file systems: resolvers and determinism

- **Coda (Kistler & Satyanarayanan, 1992; Kumar & Satyanarayanan, 1995).** Disconnected operation, per-file conflict
  detection on reconnect, and **application-specific resolvers** chosen by rule; a person resolves only when the
  resolver fails. **Taken:** REVISION's handler slot as the per-type resolver.
- **Ficus (Reiher et al., 1994).** Detects every conflict, resolves many automatically by file type, from personal
  and system-wide resolver lists; measured that conflicts were rare. **Taken:** the same, and the expectation that
  conflicts are uncommon in practice.
- **Bayou (Terry et al., 1995).** Each write carries a dependency check and a merge procedure. Merge procedures
  *"cannot access time-varying or server-specific information"* so they behave the same on every server; a write
  that cannot be fixed is logged for a person. **Taken:** a handler must be **deterministic in its input** to run in
  a synchronizer. (Bayou also commits writes in an order fixed by a primary server; that alternative is §8.)

### 4.3 File synchronizers

- **Balasubramaniam & Pierce (1998); Pierce & Vouillon, *What's in Unison?* (2004).** A file synchronizer specified
  formally: propagate a change only where the other replica has not changed since the last agreement, and **report
  the rest as conflicts, never decide them.** **Taken:** a sync step decides nothing that causality alone does not
  decide.
- **Dropbox Nucleus (2020).** Three trees per client (remote, local, synced), the synced tree being a per-node merge
  base, with randomized testing (CanopyCheck, Trinity) because sync planners are hard to get right. Conflicts become
  *conflicted copies*. **Taken:** the two-party per-file base is the right tool when there are two parties (§1), and
  the conflicted copy as the form a person recognizes.
- **Syncthing.** Many peers, no hub, a version vector per file. On a concurrent change, *"the file with the older
  modification time will be marked as the conflicting file and thus be renamed"* to
  `<name>.sync-conflict-<date>-<time>-<modifiedBy>.<ext>`, and the conflict file is then *"treated as a normal file"*
  and propagated to every device. **Taken:** the person-facing shape: both copies on every device, closed by deleting
  one. **Not taken:** the choice by modification time, since clocks differ between devices; the shown copy here is
  chosen from content.

### 4.4 Replicated data types

- **Shapiro, Preguiça, Baquero & Zawirski (2011).** State-based convergence needs a merge that is commutative,
  associative and idempotent. The **multi-value register** (INRIA RR-7506, §3.2.2) keeps every concurrent write;
  *"clients can later reduce multiple values to a single one, by a new assignment."* The report names Dynamo as an
  instance. **Taken:** each path of a shared folder is a multi-value register over the history.
- **Sanjuan et al., *Merkle-CRDTs* (2020).** A Merkle DAG of content-addressed events is itself a logical clock
  (a *Merkle-Clock*), usable in place of version vectors, and is a grow-only set. **Taken:** why the stored history
  needs no vector beside it.
- **Gentle & Kleppmann, *Eg-walker* (2025).** A CRDT used as a **merge computation**, replayed from the event graph
  when needed, with no CRDT state stored. **Taken:** REVISION's CRDT handler (§5.4) as written; under the per-file
  model it receives the whole concurrent set at once and its result is never fed back, which is how Eg-walker is
  meant to be used.
- **Kaki et al., *Mergeable Replicated Data Types* (2019).** Builds replicated types from a three-way merge over the
  lowest common ancestor, *"version control for data types."* **Its relevance:** it is the closest published attempt
  to use three-way merge as replication, and it depends on a well-defined common ancestor; the criss-cross of §3 is
  exactly where that assumption is under strain in a peer mesh.

### 4.5 Version control

- **Git (recursive, now `ort`).** Three-way merge of two heads; when several common ancestors exist, *"it creates a
  merged tree of the common ancestors and uses that as the reference tree."* Right for deliberate merges; §3 shows
  what the virtual ancestor does when nobody reviews it.
- **Khanna, Kunal & Pierce, *A Formal Investigation of Diff3* (2007).** The first careful study of three-way merge's
  properties: several natural intuitions about it are false in general (it is, for example, not idempotent).
  **Taken:** three-way merge's good behaviour is empirical, not algebraic, and nothing about it should be assumed.
- **Jujutsu.** Conflicts are first-class, committable data (`Merge<T>`). **Taken:** a conflict as a value that
  travels in the version.
- **Pijul (patch theory; Mimram & Di Giusto, *A Categorical Theory of Patches*, 2013).** Merge as a pushout, order
  independent by construction, at the price of a patch-based store. Discussed in §8.

### 4.6 The namespace: moves and indirect conflicts

- **Tao, Shapiro & Rancurel (SYSTOR 2015).** Separates **direct** conflicts (one file edited twice) from
  **indirect** ones in the namespace (a file where another copy made a directory of the same name; cycles).
- **Kleppmann, Mulligan, Gomes & Beresford (IEEE TPDS 2022, online 2021).** Concurrent **moves** in a replicated tree,
  with bugs demonstrated in Google Drive and Dropbox, and a move operation proved correct in Isabelle/HOL.
- **Both are open here** and open in most shipping synchronizers (§9).

---

## §5 How this project got here

Read in order; each step was reasonable from where it stood.

1. **The landscape survey** (pre-publication notes, *Sync and Version Landscape*) compared git, jj, Pijul, Mercurial,
   Fossil, Automerge, Eg-walker, Syncthing and IPFS. It recorded that Syncthing keeps **vector clocks per file**,
   detects conflicts by concurrency and keeps both copies, and concluded: *"Syncthing's lack of history means it
   can't do three-way merge — this is what the version graph adds."* **That sentence is the fork in the road.** The
   version graph could have served as Syncthing's per-file clock. It was used instead to enable git's merge, on the
   ground that *"every widely-adopted system (Git, Mercurial, jj) uses three-way merge."* Every system named there
   is a version-control system.
2. **The same survey chose how a conflict is represented:** its Option B, *"a conflict entity at the path"*, in the
   tree, so that it travels with the version. **The landed specification moved it** to a side channel outside the
   version, `system/revision/{H}/conflicts/`, and states that conflicts *"are NOT synced to other peers."* So a
   conflict became visible only on the copy that happened to run the merge. The per-file design returns to the
   survey's original choice, with the record beside the path rather than replacing it.
3. **The *layered CRDT* argument** (§2) gave the merge a convergence guarantee it did not have, and the belief that
   the merge is a CRDT was carried from there.
4. **The pairwise design was then built for peers following one another, and measured.** A many-peer test harness
   (up to fourteen peers, in star, ring and mesh shapes) found order-dependent results, and four successive amendments each
   removed one decision a merge made that depended on order: per-peer fields in the version entry (removed earlier,
   giving the structural `{root, sorted parents}` entry); a version hash used to rank sides, choose a base or order
   kept copies; a virtual base holding an inner merge's decision, which *"claims an agreement the sides do not
   have"*; and finally the rule that **an inner merge decides nothing**. Each was right about its site, and each
   measurement found the next one. The pairwise design keeps a spurious conflict on criss-crosses that it cannot
   remove.
5. **The application tier worked around the conflict defect.** `PROPOSAL-APP-CONVENTION-FILES` made `keep-both` the
   default because a conflict entity *"stays on the peer that merged … and a version that looks settled then travels
   to the other device."*

**The lesson worth keeping:** a conclusion (*"the system is a CRDT"*) was carried for months; the derivation under it
asserted the one property that fails. **Read the derivation, not the conclusion.**

---

## §6 The design, and where each part comes from

| part (`PROPOSAL-EACH-FILE-IS-DECIDED-…`) | what it says | prior art |
|---|---|---|
| **P-1** each path is decided by its frontier of writes | a write is a version's binding that differs from what its parents give it; edits that a later edit to the path descends from are superseded; one left is the file, several is an open conflict | version vectors (LOCUS); the multi-value register; Merkle-Clocks |
| **P-2** going in decides nothing | a sync merge's version is a content-addressed function of the writes under the heads, so peers holding the same writes mint the same version | Unison's *never decide what causality does not*; a CRDT's join |
| **P-3** the conflict travels in the version | the record lives inside the folder, at `.conflicts/{path}`; it is closed by any write to the path, its record or its kept copy | jj's conflicts as data; the survey's Option B; Syncthing's conflict file propagated as a normal file |
| **P-4** a merge a person asks for adds their decisions as writes | `source-wins`, a patch series, joining unrelated histories: the sync merge, then the caller's choices, recorded as writes that sync like any other | git's workflow, preserved for the deliberate case; Dynamo's semantic reconciliation |
| **handlers** decide from the set | a JSON field merge, a CRDT text merge or a custom handler receives every concurrent version at once, must be deterministic, and its result is never fed back | Coda/Ficus resolvers; Bayou's determinism rule; Eg-walker |

**Why it converges, in four lines.** The state is a function of the set of writes, and the set grows by union. A sync
merge writes nothing, so it can supersede nothing, and no write is lost. Nothing reads which pair met first, a
version hash, or a merge base. A derived version adds no write, so heads stop moving when writes stop.

---

## §7 What a person sees, and why

- **Edits to different files never conflict.** Offline on two devices, reconnect, and both edits are simply there.
- **The same file edited on two devices** becomes a conflict, **shown the same way on every device**. Under the
  default (`keep-both`) one version stays at the file's name and the other sits beside it as a copy, on every
  device. Deleting either one closes the conflict everywhere once that change arrives.
- **Which version stays at the name** is chosen from content, so every device agrees. It is not chosen by clock,
  because device clocks disagree, and it is not *"mine"*, because "mine" differs on each device.
- **If two people resolve the same conflict differently** at the same time, the result is a new conflict between
  their two resolutions. That is the only answer that loses neither person's decision.
- **Some file types merge themselves.** A JSON record edited in different fields, a counter, or a text document with
  a CRDT handler produce one result with no conflict, computed alike on every device.
- **Nothing is ever silently dropped.** An edit leaves the folder only when someone writes over it knowing it was
  there.
- **Deliberate merges still work like git.** Merging a contributor's branch with a strategy is your decision, it is
  recorded as your write, and it syncs like any edit.

---

## §8 Alternatives considered, and why not

| alternative | why not |
|---|---|
| **Keep pairwise three-way merge and refine it** | Tried, four times. The missing property is associativity, and no base rule supplies it (§3) |
| **Agree on one order** (a primary server, as Bayou commits; consensus) | Needs a coordinator every copy can reach. Hub-and-spoke deployments still work under the chosen design, but they are not required for it |
| **Last writer wins by timestamp** | Clocks differ between devices, and it discards the other edit silently. A person loses work and is not told |
| **Store CRDT state for every file** (Automerge-style) | Every file carries merge metadata forever. Replaying a CRDT from history as a merge computation (Eg-walker) gives the same result for the types that want it, and stores nothing |
| **Patch theory** (Pijul) | Order-independent by construction, but requires a patch-based store. The tree here maps a path to one content hash, and the history is of snapshots |
| **Several hashes at one path** (jj-style, the survey's Option C) | Changes the tree's invariant that a path maps to one hash, which every layer above relies on. The conflict record beside the path carries the same information |
| **A separate sync extension** | It would need REVISION's history and become a second authority for the same folder |
| **Per-file merge base** (Unison, Dropbox) | Right for two parties. Among many peers there is no single last-agreed state per pair to keep |

---

## §9 Open, and what would show the design wrong

**Open for every synchronizer, this one included:**
1. **A folder moved while someone edits inside it.** Here a move is a delete plus a write, so the edit is shown as a
   conflict at the old location. A move done right is the subject of Kleppmann et al.
2. **A file in one copy where another copy has a folder of the same name** (an indirect conflict, Tao et al.). What
   the tree admits and what a host shows are still to be settled.

**Open for this design:**
3. **Cost.** Finding a path's frontier walks its history, though only where the heads differ, and a conflict record
   bounds the walk. It must be measured against long, auto-versioned histories.
4. **The record on a disk.** A host that mirrors a folder to a filesystem should not expose `.conflicts/` as files a
   person edits by accident.
5. **A handler's base when several qualify.** A three-way field merge may have more than one per-path base; the
   proposal leaves the conflict open there, and the rate is to be measured.

**What would falsify it:** any run in which peers holding the same writes reach different states, or in which a write
disappears without a later write descending from it. The proposal's conformance rows are built to look for exactly
that, with the pairwise design as the control.

---

## §10 Sources

**Causality and replication**
- D. S. Parker Jr., G. J. Popek, G. Rudisin, A. Stoughton, B. J. Walker, E. Walton, J. M. Chow, D. Edwards, S. Kiser,
  C. Kline. *Detection of Mutual Inconsistency in Distributed Systems.* IEEE Trans. Software Eng. SE-9(3):240–247,
  May 1983. doi:10.1109/TSE.1983.236733
- G. DeCandia et al. *Dynamo: Amazon's Highly Available Key-value Store.* SOSP 2007.
- Riak KV documentation, *Conflict Resolution* (siblings, causal context, dotted version vectors).
- Y. Saito, M. Shapiro. *Optimistic Replication.* ACM Computing Surveys 37(1), 2005.

**Disconnected file systems**
- J. J. Kistler, M. Satyanarayanan. *Disconnected Operation in the Coda File System.* ACM TOCS 10(1), 1992.
- P. Kumar, M. Satyanarayanan. *Flexible and Safe Resolution of File Conflicts.* USENIX Winter 1995, 95–106.
- P. Reiher, J. Heidemann, D. Ratner, G. Skinner, G. Popek. *Resolving File Conflicts in the Ficus File System.*
  USENIX Summer 1994, 183–195.
- D. B. Terry, M. M. Theimer, K. Petersen, A. J. Demers, M. J. Spreitzer, C. H. Hauser. *Managing Update Conflicts in
  Bayou, a Weakly Connected Replicated Storage System.* SOSP 1995; ACM SIGOPS OSR 29(5):172–182.

**File synchronizers**
- S. Balasubramaniam, B. C. Pierce. *What is a File Synchronizer?* ACM/IEEE MobiCom 1998.
- B. C. Pierce, J. Vouillon. *What's in Unison? A Formal Specification and Reference Implementation of a File
  Synchronizer.* Univ. of Pennsylvania Tech. Report MS-CIS-03-36, 2004.
- I. Goldberg. *Testing sync at Dropbox.* Dropbox Tech Blog, 2020 (Nucleus, the three trees, CanopyCheck, Trinity).
- Syncthing documentation, *Understanding Synchronization* (conflicting changes).

**Replicated data types**
- M. Shapiro, N. Preguiça, C. Baquero, M. Zawirski. *Conflict-free Replicated Data Types.* SSS 2011, 386–400.
- M. Shapiro, N. Preguiça, C. Baquero, M. Zawirski. *A Comprehensive Study of Convergent and Commutative Replicated
  Data Types.* INRIA RR-7506, January 2011 (§3.2.2, the multi-value register).
- H. Sanjuan, S. Pöyhtäri, P. Teixeira, I. Psaras. *Merkle-CRDTs: Merkle-DAGs meet CRDTs.* arXiv:2004.00107, 2020.
- J. Gentle, M. Kleppmann. *Collaborative Text Editing with Eg-walker: Better, Faster, Smaller.* EuroSys 2025,
  311–328. doi:10.1145/3689031.3696076
- G. Kaki, S. Priya, K. C. Sivaramakrishnan, S. Jagannathan. *Mergeable Replicated Data Types.* PACMPL 3 (OOPSLA),
  Article 154, 2019. doi:10.1145/3360580

**Version control and merge**
- Git documentation, *merge-strategies* (`ort`, `recursive`: a merged tree of the common ancestors as the reference).
- S. Khanna, K. Kunal, B. C. Pierce. *A Formal Investigation of Diff3.* FSTTCS 2007, LNCS 4855, 485–496.
  doi:10.1007/978-3-540-77050-3_40
- S. Mimram, C. Di Giusto. *A Categorical Theory of Patches.* ENTCS 298, 2013 (the theory behind Pijul).
- Jujutsu documentation (first-class conflicts, `Merge<T>`).

**The namespace**
- V. Tao, M. Shapiro, V. Rancurel. *Merging Semantics for Conflict Updates in Geo-Distributed File Systems.*
  SYSTOR 2015, Article 10. doi:10.1145/2757667.2757683
- M. Kleppmann, D. P. Mulligan, V. B. F. Gomes, A. R. Beresford. *A Highly-Available Move Operation for Replicated
  Trees.* IEEE TPDS 33(7):1711–1724, 2022 (online 2021). doi:10.1109/TPDS.2021.3118603
