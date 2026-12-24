# PROPOSAL — a person's device tells another of their peers what to keep, and reads how it is going

**Status:** DRAFT 0 — 2026-11-26; §4 gains K-6 and K-7, 2026-12-07; K-3 gains how each field is known, 2026-12-08; K-6 gains its third subject and K-8 (serving is a grant), 2026-12-08. **Amendment 1, 2026-12-10 (§6): telling a peer to keep a folder is a call to its handler, `app/files:join`, for build; §3's step 1 is corrected.** **Amendment 2, 2026-12-10 (§7): a keep is a standing `pull` its asker could make itself, run under the asker's authority, and it issues no grant; §6.2, §6.3's guard and §6.1's share write are withdrawn.** ⛔ **Not for build, 2026-12-10:** §7.1 arms a keep's authority from a record that a tree `put` on its path can write, and arms the owner's authority when the field is absent. The correction is ruled and arrives as Amendment 3: only a keep record the `join` operation itself wrote arms anything. The rest of the draft is still the question. **The question, stated and walked down the ladder. Not designed, and not for build.**
It is designed when file sync's second increment starts, from the shapes the hosts already run. Until then a peer
with no application is configured locally, which is a first step and not the answer.

**Proposes:** two record types (a keep record and its status), the paths they live at, and the grant set that lets one of a person's devices write the first and read the second at another of their peers, in `APP-CONVENTION-FILES` or a companion convention. DRAFT 0 states the question only.

**Tier:** applications (`specs/applications/`), as a part of `APP-CONVENTION-FILES` or its own convention. Which one is
decided at DRAFT 1.

**Answers:** `APP-CONVENTION-FILES` Amendment 10, A10-8 Q10.

**Scenario set:** the standing authority scenarios S1–S36, walked in §7.6
**Terms:** keeper — the peer told to keep a folder (§6)
**Terms:** asker — the caller of `join`, under whose capability the keep then runs (§7.1)
**Terms:** keep record — the keeper's own record that it keeps a folder in step with one remote: `app/files/member`, with its `authority` (§6.1, §7.1)
**Terms:** armed capability — *a standing capability a principal armed for this handler* (`ENTITY-CORE-PROTOCOL` §6.3, `check_caller_path`); a keep's `authority` is one
**Terms:** status record — what the keeper observed of a keep's last pass (K-3, §7.4)

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`

---

## §1 The question

A person works in a browser and wants *"my home peer keeps this folder too."* The home peer has no application. Three
things are needed and nothing specifies them:

1. **Authority:** what lets one of the person's devices set what another of their peers keeps, and nothing more.
2. **The keep record:** one shape for *this peer keeps folder F in step with peers P, and keeps these bytes*, readable
   and writable by any of the person's hosts. Today each host has its own, and none is portable.
3. **Status:** one shape a device reads from another peer to say how a folder is going: in step, behind, which files
   are unavailable and why (F-14's sentences, and A10-1's *too large for this connection*).

**Why it matters:** this is where *easy to understand and configure* is decided. A peer configured only from a shell
on its own machine is a peer the person has to visit.

## §2 What exists — three keep shapes and two status shapes, one per seat

| | keep record | status |
|---|---|---|
| a browser host | a per-app kept-folder record under its own `app/{app-id}/` | a per-folder sync-status record, shown on a card |
| a desktop host | a per-app folder-follow record under its own `app/{app-id}/` | a run record and per-file byte state, on its CLI |
| a kernel's follow | a stored continuation at the follow's inbox | none |

Each is host-private by construction (under the host's own app-id, or the kernel's own inbox), so no other host can
read or write it. **That is the defect in kind:** the record is correct for one host and invisible to every other.

## §3 The ladder, walked (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0)

- **Step 1, the core and the extensions** *(corrected by §6.1: the keep is written by its keeper, on a call)*: a record at a path on another peer is written by core tree `put` under a
  core capability grant, and read by tree `get`. A change is observed by `system/subscription` `subscribe`. **So
  writing another peer's keep record, and reading its status, need no new operation.**
- **Step 2, the authority:** the keeping peer issues the person's other devices a grant for `tree` `put` on its keep
  record's path, and `get` on its status path, by core `system/capability` `configure`, exactly as F-12 issues a
  share's grants. **No new authority mechanism.** What is open is only *which path*, so that the grant names nothing
  else.
- **Step 3, the hole:** **the two record shapes and the paths they live at.** That is a convention's job, and nothing
  above it decides them.

**So the design is narrow:** two types, two paths and one grant set, all resting on operations that exist.

## §4 What DRAFT 1 has to decide

| | decision | constraint already ruled |
|---|---|---|
| K-1 | the keep record's path: not under `files/{id}/` (F-14: what may differ per device never travels with the folder), and not under any one host's `app/{app-id}/` | F-14 · GUIDE-PEER-CONCERNS §4.1 |
| K-2 | the keep record's fields: the folder id, its local prefix (A7-2: the keeping peer's own), the peers it keeps in step with and their prefixes, and what bytes it keeps (F-14's choice) | A7-2 · F-14 |
| K-3 | the status record: per folder, and per file only where a file is unavailable, with F-14's reasons and `too_large`. `[12-08]` **Each field says how it is known: declared (this peer wrote it), observed (it happened), or unknowable (it lives in another peer's tree).** Whether another peer still authorizes this one is always unknowable, and no field states it as a fact | F-14 · the deferred proposal's D-5 |
| K-4 | the grant set: `put` on one keep record, `get` on its status, and nothing on the folder itself, which a share's own grants already govern | F-12 · A5-1 |
| K-5 | whether the keeping peer must accept a keep it cannot serve (no grant at the named peer) or refuses it, and how that shows in status | — |
| K-6 `[12-07]` | **a folder's keep record, or any subject's.** One shape (a subject, the sources it is kept from, and the act that withdraws it) would serve a followed feed, an installed app's catalog and a folder alike. A peer reconciling every one of a person's declarations would then read one record type, not one per convention | data exchange §6.6: intent is a durable declaration with a withdrawal act. `[12-08]` **Three subjects already want it: a folder, an installed app's catalog, and a conversation.** A conversation's genesis is the subject and a member's own share is another act, so neither can be the keep (data exchange §20-6) |
| K-7 `[12-07]` | **how a device chooses which peer to tell.** Where a peer can be reached is its signed transport set. What its host is (storage free, idiom) is `host/platform/`, read under a grant. Neither holds **that a peer will carry background work for the person**. That is a declaration with an undo, not a platform fact, so it belongs beside the keep record, readable only under the person's grant. It never restates the transport set or the host facts | `EXTENSION-NETWORK` §6.5.1c · `PROPOSAL-SYSTEM-DEVICE` Am. 2 and §5 (coarse by default, gated by path) · `PROPOSAL-APP-CONVENTION-CHAT` §7a (why an activity fact is not published) |
| K-8 `[12-08]` | **serving is not a field of the keep.** *I serve this to this audience* is a grant on the namespace the copy is bound in, withdrawn by revoking it; a keep with no grant is a private copy. So a seed is a keep plus a grant, each withdrawn without the other | data exchange §20-6 · `EXTENSION-CONTENT` §6.4.2–§6.4.3 |

## §5 What a check set will drive (requirements, sketched)

A device writes a keep record at a second peer that has no application; that peer then keeps the folder in step with a
third peer, records and bytes; the first device reads the second's status and sees the folder in step. A device
without the grant is refused, and the folder is unchanged.

## §6 Amendment 1 — 2026-12-10: telling a peer to keep a folder is a call to its handler, and a join never widens a folder its host already holds

**From one host's build.** A host now asks another to keep a folder by calling a handler on it, and the keeper's own body
writes its records; the handler is in the shared SDK two hosts link (`join`, with `{folder, remote, label}`, written
against this draft's K-1, K-2 and K-5 and marked provisional by its authors). It answers K-1, K-4 and K-5 for the folder
case, and one question the build raised: the caller supplies the folder id the keeper merges into. Is that safe?
**As built, no** (§6.3). K-2's byte choice, K-3, K-6, K-7 and K-8 stay open.

### 6.1 The act is a call, and the keeper writes its own records `[MUST]`

§3's step 1 said another device writes the keep record by tree `put` under a grant. **That puts a pen in another peer's
tree to tell it what to do.** The grant then names a path, not an act; any value can be written there, and the keeper
learns of a bad one only after it is bound. **A call to a handler on the keeper** has the kernel check the grant on the
call's resource before the body runs (`ENTITY-CORE-PROTOCOL` §5.1), refuses on the call with a typed code (§3.3), and
leaves every write to the keeper's own body, which validates first. Both rest on operations that exist: dynamic
registration (`SDK-OPERATIONS` §11.6) and the core grant. **[MUST]** A peer is told to keep a folder by calling
`app/files` operation `join` on it. **[MUST NOT]** A keep grant carries `system/tree` `put` into the keeper's tree.

| | |
|---|---|
| handler | `app/files`: the name FILES A10-4 already put in the closed set, so no application's state can occupy it. `join` is its second operation, beside `get-request` |
| resource | the member record's path, `/{keeper}/app/files/members/{folder_id}/{remote}` (K-1: under the convention's own name, not `files/{id}/` and not any one host's `app/{app-id}/`) |
| input | `app/files/join` `{ folder: folder-id, remote: peer-id, ? label: tstr }` |
| output | `app/files/joined` `{ folder: folder-id }` |
| record | `app/files/member` at the resource path, data empty *(Amendment 2 §7.1: it carries `authority`)*: *this peer pulls `files/{folder_id}/` from `remote`*, prefix = `remote_prefix` = `files/{folder_id}/` (FILES A7-1) |

- **[MUST]** The resource and the input name the same pairing; otherwise `400 invalid_path`, and nothing is written.
  The grant checked is then the grant for the pairing asked for.
- **[MUST]** `remote` is not the keeper; a malformed `folder` or `remote` is `400 invalid_params`.
- ⛔ *Withdrawn by Amendment 2 (§7.2): a join writes the keep record and nothing else.* ~~**[MUST]** A join writes only the keeper's member record and the keeper's own share of the folder
  (`APP-CONVENTION-SHARE`), with `remote` as a member with the versions grant (FILES F-12).~~ Every write is a `set`, so
  asking twice changes nothing.
- **K-5, ruled:** a keeper accepts a join it cannot yet serve. Its first pull fails at `remote` if `remote` never shared
  the folder, and the status says so (K-3). Refusing at the call would need a read at `remote`, which the call cannot
  make without dialing.

### 6.2 What a keep grant means, stated for whoever issues one — ⛔ **withdrawn by Amendment 2 (§7.3)**

The resource path names folder and remote, so the grant's pattern says who may pair what:

| grant to the caller | means |
|---|---|
| `join` on `app/files/members/*/{R}`, held by `R` | *R may ask this peer to keep R's folders with R* |
| `join` on `app/files/members/*`, held by another of the person's peers | *that peer may tell this one what to keep, with anyone* |

**[MUST]** The surface that issues either names what F-12 names for the versions grant: every peer this one keeps a
folder with sees all its versions, deleted files included, and once fetched they stay fetched; and that peer's changes
come into the folder.

### 6.3 A join never widens a folder its keeper already holds — ⛔ **withdrawn by Amendment 2 (§7.3)**: the threat stands, the guard does not

**The case the build raised:** the caller names the folder id the keeper merges into. If the keeper already holds
`files/{F}/`, kept with other peers, a join naming `F` would do two things the keeper's person never chose:

1. **Disclosure.** The keeper's share of `F` gains `remote` with the versions grant: every version of `F`, deleted files
   included, readable by `remote` and not recallable.
2. **A graft.** The keeper pulls `remote`'s `files/{F}/` into its own, so `remote`'s history merges into the folder.

That is FILES A7-2's threat, a value from outside choosing which of the keeper's folders is paired, and **the grant
check cannot see it**: a grant of `members/*/{R}` covers `members/{F}/{R}` for every `F`, and a folder id is a name, not
a secret. Folder ids are random, which makes guessing hard and leaking easy: an id travels in every share record and
offer for the folder.

**[MUST]** A join for a folder the keeper holds (any binding under `files/{F}/`, or a share of it) is admitted only
when the keeper's share of `F` **already** names `remote` with the versions grant. Then it writes the member record and
nothing else. Otherwise it is refused **`409 folder_held`**, and nothing is written. **A join may create a folder at its
keeper, or affirm a pairing the keeper's own share already made. It never widens a held folder's audience, and it
never raises a member's role.**

- **So the id a caller supplies is safe in both remaining cases.** It names a folder the keeper does not hold, so there
  is nothing to disclose and nothing to graft onto; or a folder the keeper already shares with `remote` both ways, which
  the keeper chose.
- **What this costs.** Adding a third member to a folder a keeper already holds (*"my home peer, which keeps F with my
  phone, should keep it with my laptop too"*) is a write to the keeper's share, not a join. Who may make that write at
  a keeper with no application is **K-9**, open below. Nothing built today needs it: both hosts' flows join a folder
  their keeper does not hold yet.

### 6.4 Open, added

| | decision | constraint |
|---|---|---|
| K-9 | who may widen a held folder's share at a keeper with no application: a share operation on the keeper, its grant, and what its surface discloses | F-12 (the versions grant only by its granter's entry) · §6.3 |

### 6.5 Checks

| id | requirement | mode |
|---|---|---|
| `KEEP-JOIN-1` | A calls `join {F, A}` on B, which does not hold `F`, under `members/*/{A}`: B's share of `F` names A with versions, B's member record exists, and B's next run pulls `files/{F}/` from A | two peers, two hosts |
| `KEEP-JOIN-2` | B holds `F` shared with C only. A, granted `members/*/{A}`, calls `join {F, A}`: `409 folder_held`; B's share of `F`, its member records and `files/{F}/` are unchanged, and no pull from A runs. **The falsifier for §6.3** | two peers, two hosts |
| `KEEP-JOIN-3` | the resource names `members/{F}/{A}` and the input names `{G, A}`: `400 invalid_path`, nothing written | one host |
| `KEEP-JOIN-4` | a caller with no `join` grant on the resource: refused by the kernel before the body runs; nothing written | one host |
| `KEEP-JOIN-5` | `join` asked twice: the second answers `joined` and writes nothing new | one host |

**Realization.** 6.1 rests on `ENTITY-CORE-PROTOCOL` §5.1 and §3.3 and `SDK-OPERATIONS` §11.6 (step 1: the core and the
SDK) and on FILES A7-1, A10-1 and A10-4 · 6.2 on the core grant's pattern matching (§5.4) and FILES F-12 · 6.3 on FILES
A7-2 and F-12 and `APP-CONVENTION-SHARE` (step 2: a convention's records). **Designed at the hole: one operation's
name, its input and output types, one record type, and one refusal code.**

## §7 Amendment 2 — 2026-12-10: a keep is a standing `pull` its asker could make itself, it runs under the asker's authority, and it issues no grant

**Why.** §6 authorized a join on the member record's path, then let it change two other things: the keeper's folder
(every later pull merges into it) and the keeper's grants (the share it widened). Both changes ran under the keeper's
own authority, steered by values the caller supplied. **That is the confused-deputy shape FILES A7-2 names, and it is
standing**: the keeper's loop acts on it at every trigger, indefinitely. §6.3 saw one instance — the grant
`members/*/{R}` covers every folder id — and closed it with a check on the keeper's state. The class stayed open:

- **A grant that admits a join is write authority over the keeper's `files/`, undisclosed.** For a folder the keeper
  does not hold, a join names any `remote`, and the keeper's next pull fills a new folder in its own namespace with
  whatever that remote serves.
- **Revoking the asker stops nothing.** The keep record stays, the keeper keeps pulling under its own authority, and
  the versions grant the join wrote stays live. Every derived act should stop with the authority it came from, and
  none does.
- **The join issued a grant as a side effect**, against K-8 (*serving is a grant, not a field of the keep*) and FILES
  F-12 (with another person, the versions grant only by its granter's own entry, with its sentence).
- **`409 folder_held` answers *does this peer hold folder F* to anyone holding the join grant.** A refusal decided by
  the capability alone, before anything is read, answers nothing (`EXTENSION-REVISION` §9.2 states this for a history).

**The ladder already holds the answer.** FILES A7's ladder places a standing pull at rung 2: *"a follow the caller
installs, which carries the pull's parameters"*. The caller installs it, so it runs under the caller's authority.
`EXTENSION-CONTINUATION` is the landed form of that rule. A `dispatch_capability` is minted by one peer, persisted at
another, and wielded later by the second against its own namespace; install checks it (§3.1a, §3.2) and every advance
dispatches under it (§3.6b). `PROPOSAL-A-REPLICA-KEEPS-A-PREFIX-CURRENT-ACROSS-ITS-MEMBERS-UNDER-ITS-DECLARER-S-AUTHORITY`
stated the same rule for exactly this subject (*"Every write a pass makes … is made under the intent's `authority`,
never under the peer's own"*). It was superseded for its mechanism, and its authority rule was dropped along with it.
**This amendment restores that rule and designs nothing else.**

### 7.1 A keep runs under the authority that asked for it `[MUST]`

> **A keep is the standing form of a `pull` its asker could dispatch at the keeper itself** (`EXTENSION-REVISION`
> §4.4.8, §9.4, §9.5). **It confers nothing its asker could not do once.**

- **[MUST] At the call, before anything is read or written,** the keeper checks that the capability the call was
  admitted under covers `system/revision` `pull` (§9.1), and that it covers `system/tree` `put` on the folder's prefix
  `/{keeper}/files/{folder_id}/` by `check_caller_path` (§9.5; `ENTITY-CORE-PROTOCOL` §6.3). Otherwise the answer is
  **`403 capability_denied`**. It is the same answer whether or not the keeper holds the folder, and nothing is
  written.
- **[MUST] That capability becomes the keep's `authority`.** The keep record carries its hash: `app/files/member`
  data `{ authority: system/hash }`. The keeper retains the capability's chain with each link's signature, as install
  retains a `dispatch_capability` (`EXTENSION-CONTINUATION` §3.2), until the keep is withdrawn or its authority
  replaced.
- **[MUST] The armed capability is the one the call was admitted under.** A token named in the input, or carried in
  `included`, is never armed. A peer arms only authority presented as the caller's own.
- **[MUST] Every pass dispatches its `pull` under the keep's `authority`.** The core already names this case: the
  principal capability of an access is *"the live caller's verified capability, or a standing capability a principal
  armed for this handler (an installation grant, a continuation's `dispatch_capability`) — never a propagated one"*
  (`ENTITY-CORE-PROTOCOL` §6.3, `check_caller_path`; §6.8 row 1). So `EXTENSION-REVISION` §9.5 checks every binding the
  merge writes against the asker's capability, on every pass, and the dispatch itself is gated by the keeper's handler
  grant (§6.8). This convention adds no check of its own.
- **[MUST] When the authority ends** (expired, revoked, a link marked), no further pass writes. The status says
  `unauthorized`, with the refusal it received, and the keep stays listed until it is withdrawn: *a keep whose
  authority lapsed would otherwise look exactly like a working one.* **A join for the same pairing replaces the
  `authority` and changes nothing else.** That is how an asker whose capability carries a lifetime keeps a standing
  keep alive: it asks again when it next connects. Otherwise it arms a capability with no `ttl_ms`.
- **A keep with no `authority` is one this peer's owner made locally**, the owner's own act at this peer, and it runs
  under the owner's authority, as before.
- **FILES A7-2 now holds verbatim.** The asker is the caller who sets the pull's `prefix`, and the grantee of the
  capability the pull is dispatched under. `remote` supplies only the history it serves.
- *What this asks of a host that issues the grant:* a peer permitted to have the keeper keep its folders holds `pull`
  and `put` on them. **That is what the permission always conferred**, and the grant now says so (7.3).

### 7.2 A keep issues no grant `[MUST]`

> **A join writes the keep record and nothing else.** It writes no share, no policy entry and no grant. §6.1's share
> write is withdrawn.

- **Who may read the keeper's copy is decided by the keeper's grants, never by a keep** (K-8; the data exchange
  proposal §20-6: *"A share is not a keep"*, and *seeding is two declarations, a keep and a grant*).
- **Between one person's peers**, the grants come from admission: *"Admission is a decision with a grant"*
  (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §4). A peer admitted to read and follow the keeper's `files/` already
  follows the folder back. **With another person**, a share made by FILES F-12's act, with its sentence.
- **K-9 is restated:** making or widening a share at a keeper that runs no application. It is a share act, not a keep,
  with the authority of a policy write. It stays open, and no flow built today needs it.

### 7.3 What is withdrawn from §6

- **§6.2's table, whole.** A grant for `join` lets its holder ask. What a keep may do is what its `authority` covers
  (7.1). **[MUST]** A surface that gives a peer `pull` and `put` over another peer's `files/` tells the person it lets
  that peer write those folders, including by having them kept in step with any peer it names. F-12's sentence applies
  wherever the person grants the versions grant.
- **§6.3's guard, `409 folder_held`, and its two closing bullets.** The threat §6.3 names stands, and 7.1 and 7.2
  close it without reading the keeper's state. A graft needs `put` on the folder (7.1). A disclosure needs a grant,
  and a keep issues none (7.2).
- **What a narrow asker gets instead.** A peer that wants a keeper to hold *its own* folder for it, with no authority
  over any folder of the keeper's, is not served by `join`: it is refused `403`. Its road is a copy held at the
  asker's own address, `/{asker}/files/{folder_id}/` in the keeper's view (`ENTITY-CORE-PROTOCOL` §1.4, *cached remote
  data*). Such a copy cannot be grafted into any folder of the keeper's, because a path begins with its peer-id. It
  is kept only from the peer whose namespace it is, since an unsigned version carried by anyone else is attributable
  to nobody. That is K-6's keep of any subject. **It is named here and not designed.**

### 7.4 Status: what is stored, and what is derived (K-3, narrowed)

| fact | kind | where |
|---|---|---|
| this peer keeps F with `remote`, under `authority` | declared | the keep record |
| this peer is in step with `remote` | **derived, never stored**: equal head hashes, or `check_relationship` | `EXTENSION-REVISION` §3.4, §7.2 |
| the last head of `remote` this peer merged | observed | `system/revision/{H}/remotes/{remote}` (§3.1) |
| the last pass: why it ran, whether it looked, whether it changed, whether work is left | observed | the status record (`PROPOSAL-SDK-DATA-EXCHANGE-ONE-ENTRY-POINT-A-KIND-JUDGES-A-SOURCE-ONLY-ANSWERS-A-DUTY-SCHEDULES-AND-OBTAINED-BYTES-ARE-BOUND-AS-OBTAINED` §4) |
| which files' bytes this peer lacks, and why | observed | the status record (FILES F-14, A10-1) |
| the keep's authority ended | observed | the status record, `unauthorized` (7.1) |
| `remote` still authorizes this peer | unknowable until the next pass | never stated as a fact |

- **[SHOULD]** A follower passes as `since` the last head of `remote` it merged, never its own head. After a merge, its
  own head is a version `remote` does not hold, so `remote`'s walk never meets it and runs to the depth bound on
  every pull until `remote` pulls back. The pointer is written by `fetch` and `pull` after admission, keyed on the peer
  that answered (`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §14.1), and `pull` uses
  it as its default `since` (`PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
  §3k.2), so a follower that passes no `since` gets this.

### 7.5 Checks

`KEEP-JOIN-1` and `-2` are replaced; three are added.

| id | requirement | mode |
|---|---|---|
| `KEEP-JOIN-1` | A's capability at B covers `join`, `pull` and `put` on `/{B}/files/{F}/`. A calls `join {F, A}`: B's keep record exists, carrying A's capability's hash; B's next pass pulls `files/{F}/` from A under it; **B's shares and capability policy are unchanged** | two peers, two hosts |
| `KEEP-JOIN-2` | A's capability covers `join` and not `put` on `/{B}/files/{F}/`. A calls `join {F, A}` twice, once with B holding `F` and once without: both `403 capability_denied`, identical; nothing written; no pull runs. **The falsifier for 7.1** | two peers, two hosts |
| `KEEP-JOIN-6` | after `KEEP-JOIN-1`, B's owner revokes A's capability. B's next pass writes nothing under `files/{F}/`, its status says `unauthorized`, and the keep record is still listed. A asks again with a live capability, and the next pass resumes. **The revocation probe** | two peers, two hosts |
| `KEEP-JOIN-7` | for every join, held folder or not: B's share records and capability policy entries are byte-identical before and after. **The falsifier for 7.2** | one host |
| `KEEP-JOIN-8` | a join whose input or `included` carries a token other than the one the call was admitted under: the keep's `authority` is the admitted one | one host |

### 7.6 Scenario walk

Every standing authority scenario, with its verdict under this amendment.

| id | verdict | why |
|---|---|---|
| S1 | holds | a keep the owner makes locally carries no `authority` and runs as the owner's act |
| S2 | holds | a remote administrator's join arms the administrator's capability. Removing the administrator stops its keeps (7.1), and the keeps stay listed |
| S3 | untouched | a public `default` that grants no `put` on `files/` admits no keep |
| S4 | untouched | a narrower child may be armed. It bounds the keep, and nothing widens it |
| S5 | holds | the keeper's fetch from `remote` runs under `remote`'s grant to the keeper, unchanged (K-5) |
| S6 | holds, cost | a lost device's keeps stop when it is revoked; the records it wrote stay listed until withdrawn |
| S7 | untouched | the head subscription a pass uses is the keeper's own, as in FILES A12-2 |
| S8 | holds | the same shape: authority presented at install, wielded later at the installing target |
| S9 | untouched | a lent child may be armed; revoking either link stops the keep |
| S10 | holds | a carried join arms the carried request's author's capability, verified as the core verifies it |
| S11 | holds | a delegated administrator's child, armed. It lasts as long as its anchor does |
| S12 | holds | removing a co-administrator stops the keeps armed with its capability |
| S13 | untouched | roles fill the grants; the keep reads only the armed capability |
| S14 | untouched | no extension writes policy here; a keep writes none (7.2) |
| S15 | holds | a delegate's join can do only what its armed capability covers, and REVISION §9.5 checks that on every pass |
| S16 | untouched | a keep runs no handler code of the asker's |
| S17 | holds | 7.1 arms only the capability the call was admitted under (`KEEP-JOIN-8`) |
| S18 | untouched | the keep record lives off the folder and outside `system/capability/`, and it never travels |
| S19 | holds | a stolen token cannot be presented, so it cannot be armed |
| S20 | cost | an armed capability with a lifetime ends the keep at expiry. A re-ask re-arms it (7.1) |
| S21 | holds | a new peer key is a new keeper, and every armed authority ends with the old one |
| S22 | holds, cost | a compromised administrator's keeps run until it is removed. Each keep record names its `authority`, so the keeps it armed can be found and withdrawn |
| S23 | untouched | — |
| S24 | untouched | asking for more is not a keep |
| S25 | holds | a join admitted from the inbox arms its author's capability, verified as the core verifies it |
| S26 | untouched | — |
| S27 | holds | this is S27: a standing capability that is the caller's own token |
| S28 | untouched | the convention installs no default grant |
| S29 | untouched | — |
| S30 | untouched | — |
| S31 | cost | a capability rooted at one keeper arms keeps at that keeper only |
| S32 | untouched | — |
| S33 | untouched | — |
| S34 | holds | an owner app inside the peer makes local keeps, with no `authority` |
| S35 | untouched | — |
| S36 | cost | a wide `default` that covers `put` on `files/` lets every stranger arm a keep. That is configuration, and 7.3's sentence names it |

### 7.7 Realization

| rule | rests on | rung |
|---|---|---|
| 7.1 the check at the call | `EXTENSION-REVISION` §9.1, §9.5; `ENTITY-CORE-PROTOCOL` §6.3 `check_caller_path` | 1 |
| 7.1 the authority armed and retained | `ENTITY-CORE-PROTOCOL` §6.3 (`check_caller_path`: a standing capability a principal armed), §6.8 row 1; `EXTENSION-CONTINUATION` §3.1a, §3.2, §3.6b | 1 |
| 7.1 every pass under it | `EXTENSION-REVISION` §4.4.8, §9.5 | 1 |
| 7.2 no grant | FILES F-12; K-8; `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §4 (admission is a decision with a grant) | 4 |
| 7.3 the copy at the asker's address | `ENTITY-CORE-PROTOCOL` §1.4, §1.7 | named, not designed |
| 7.4 in step, derived | `EXTENSION-REVISION` §3.4, §7.2 | 1 |

**Designed at the hole: one field, `authority`, on a record §6 already has.**
