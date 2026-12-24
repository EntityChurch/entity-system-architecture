# PROPOSAL — a person's device tells another of their peers what to keep, and reads how it is going

**Status:** DRAFT 0 — 2026-11-26; §4 gains K-6 and K-7, 2026-12-07; K-3 gains how each field is known, 2026-12-08; K-6 gains its third subject and K-8 (serving is a grant), 2026-12-08. **Amendment 1, 2026-12-10 (§6): telling a peer to keep a folder is a call to its handler, `app/files:join`, for build; §3's step 1 is corrected.** **Amendment 2, 2026-12-10 (§7): a keep is a standing `pull` its asker could make itself, run under the asker's authority, and it issues no grant; §6.2, §6.3's guard and §6.1's share write are withdrawn.** **Amendment 3, 2026-12-15 (§8): K-6, one keep declaration for any subject. `app/keep/declaration` at `/{keeper}/keeps/{kind}/{subject}/{from}`, written only by `app/keep` `keep`, one per (subject, source); the follow folds into it, the catalog gets its own, the folder member record and `join` retire. §8 is for build.** **Amendment 4, 2026-12-18 (§9): the `repository` kind is keyed by `{H}`; a pass that binds a copy needs `put` where it binds; the keeper's own keep names a root capability it issues itself; the mark is one `drop` ends and a `put` cannot restore, so a signature beside the record is not one.** **Amendment 5, 2026-12-19 (§10): holding a copy and adopting it are two acts. A pass that holds a claimant's copy at the claimant's address binds what it verified, as the keeper's own act, armed by its asker; one that writes the keeper's own claim runs under the asker, as before. §9.2's `put` check is withdrawn.** **Amendment 6, 2026-12-19 (§11), wording only: §10's *hold* and *adopt* are core §1.4's *cached remote data* and *authoritative data*, so a keep stores a cached copy or writes the keeper's own data; *hold*, *adopt* and *claimant* are withdrawn, and no rule moves.** ~~⛔ **Not for build, 2026-12-10:** §7.1 arms a keep's authority from a record that a tree `put` on its path can write, and arms the owner's authority when the field is absent. The correction is ruled and arrives as Amendment 3: only a keep record the `join` operation itself wrote arms anything. The rest of the draft is still the question. **The question, stated and walked down the ladder. Not designed, and not for build.**~~ *(superseded by §8.7: the member record retires, and §8.4 carries the rule)*
It is designed when file sync's second increment starts, from the shapes the hosts already run. Until then a peer
with no application is configured locally, which is a first step and not the answer.

**Proposes:** two record types (a keep record and its status), the paths they live at, and the grant set that lets one of a person's devices write the first and read the second at another of their peers, in `APP-CONVENTION-FILES` or a companion convention. DRAFT 0 states the question only.

**Tier:** applications (`specs/applications/`), as a part of `APP-CONVENTION-FILES` or its own convention. Which one is
decided at DRAFT 1.

**Answers:** `APP-CONVENTION-FILES` Amendment 10, A10-8 Q10.

**Scenario set:** the standing authority scenarios S1–S36, walked in §7.6 and §10.7
**Terms:** keeper — the peer told to keep a folder (§6)
**Terms:** asker — the caller of `join`, under whose capability the keep then runs (§7.1)
**Terms:** keep record — the keeper's own record that it keeps a folder in step with one remote: `app/files/member`, with its `authority` (§6.1, §7.1)
**Terms:** status record — what the keeper observed of a keep's last pass (K-3, §7.4)
*A cached copy and the keeper's own data are core §1.4's cached remote data and authoritative data, and an armed capability is core §6.3's (`check_caller_path`): landed words in their landed senses, so they are not declared here (§11.1).*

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

## §8 Amendment 3 — 2026-12-15: K-6, one keep declaration for any subject

**Why.** A host built the keep loop for three subjects (a followed feed, a folder, a conversation) and spiked one record
type in place of the three declarations. Written as one type and read by one reader, the three declarations gave the
loop the same kept set with nothing lost. **No subject had a keep setting of its own:** two of the three records were
empty, and the folder's merge rule turned out to be the subject's, not the keep's. A survey of the corpus counted
**eight** shapes of standing declaration, one per convention or host (`app/feed/follow`, `app/share/follow`,
`app/files/member`, a conversation keep, host-private records and others), each readable only by the code that wrote
it. That is §2's defect in kind, at eight sites. The keeping mechanism already states the rule they all meet
(`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` §6.6: *a declared
intent is a durable record with its own withdrawal act*; §20-6: *the reader's own record, never a field of the subject,
never another act's record standing in for it*). **This amendment designs the one record and the one operation that
writes it, and nothing else.** It decides K-1, K-2 (in part) and K-6, and corrects this draft's status line: no
Amendment 3 for the folder member record is owed, because that record retires here (8.7).

### 8.1 The ladder, walked (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0)

| step | what | rests on | rung |
|---|---|---|---|
| keeping a subject current | one pass over one subject | `PROPOSAL-SDK-DATA-EXCHANGE-…` §2–§4 (the entry point, a kind, the duty) | 1–3 |
| following a versioned prefix | `fetch`, then `merge` when the follower chooses | `EXTENSION-REVISION` §6.3 | 1 |
| the authority a keep runs under | a standing capability armed at the call | `ENTITY-CORE-PROTOCOL` §6.3 `check_caller_path`, §6.8; §7.1 here | 1 |
| what arms | only a record the validating operation itself wrote | `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` Am. 7 §20 | 1 |
| **the declaration's record and path** | **two hosts, and the person's other devices, must read one record** | **none: the hole** | **4** |

### 8.2 One declaration per (subject, source) `[MUST]` (K-6, granularity)

**[MUST]** A keep declaration names **one subject and one source**. A subject kept from three sources is three
declarations.

- **Withdrawal is the same kind of act as addition** (§6.6 of the keeping mechanism). Stopping one source removes one
  record. With a source list, stopping one source would be an edit, not a withdrawal.
- **Each declaration carries its own authority** (§7.1). Two askers keeping one subject from two sources arm two
  capabilities. One record holding both would need an authority per entry, which is two records in one.
- **Two of the person's devices declaring at once write two paths**, never a read-modify-write of one record
  (`tree = path → hash`).
- **The order of sources is not the declaration's.** The walker orders sources by leg (writer before republisher), and
  that order is read from each source (the keeping mechanism, 20-7). A within-leg preference, if one is ever needed, is
  a named field on each declaration, added by amendment.

### 8.3 The record `[MUST]` (K-1, K-2, K-6)

```cddl
keep-declaration = {                    ; type = app/keep/declaration
  kind:        tstr,                    ; the kind that keeps this subject (8.5); kebab-case
  subject:     tstr,                    ; the kind's key for the subject, one path segment (8.5)
  from:        peer-id,                 ; the source this declaration keeps it from
  authority:   system/hash,             ; the capability armed at the call (8.4); REQUIRED
  ? via:       tstr,                    ; how the subject was reached, as typed or scanned; display only
  since:       uint,                    ; ms since epoch, the declaring host's clock; orders nothing
}
```

- **[MUST]** It is bound at **`/{keeper}/keeps/{kind}/{subject}/{from}`**. The path is derived from the record's own
  three keys, so asking twice binds one path and any host reconstructs it from what it already holds.
- **[MUST]** `kind`, `subject` and `from` in the data equal the path's three segments. A record whose data and path
  disagree is not a keep: no pass runs for it, and the status says so.
- **There is no `settings` map, and its absence is deliberate.** No kind has a keep setting today. An open map whose
  unknown keys every reader ignores is where private shapes grow back, and a setting one host writes and another
  silently ignores is two answers across one boundary. **A setting is a named field, added by amendment when it is
  ruled**: K-2's byte choice, and K-7's placement. Unknown fields are ignored, as everywhere.
- **`since` is shown to a person and nothing else** (`APP-CONVENTION-REPOS` §3.3.2's rule for `authored_at`).

**Why `keeps/`, a root of its own** (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.0's four questions):
- **Audience is the person, never a stranger.** That rules out `app/{convention}/`, which §4.1b defines as published
  data. A static publication of it would publish who a person follows, which FEED §2.4 makes the reader's private
  data.
- **Not one host's.** That rules out `app/{app-id}/` (K-1), which is §2's defect.
- **Layer: the application tier.** The operation that writes it is registered by the shared SDK, not by an extension
  (8.4), so `system/` is not the place.
- **The same collision as `files/`** (§4.2a): a person's data landing under one application's id. §4.2a's answer was a
  root named for the domain, and this is that answer again.
- **Sync: bound to this peer.** A declaration says what *this* peer keeps. It never travels with the subject (F-14) and
  is not synced to the person's other peers.

### 8.4 One operation writes it, and only what it wrote arms `[MUST]`

**[MUST]** A keep declaration is written and withdrawn only by handler **`app/keep`**, a name in
`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b's closed set so that no application's state can occupy it:

| operation | input | output | resource |
|---|---|---|---|
| `keep` | `app/keep/keep` `{ kind, subject, from, ? via }` | `app/keep/kept` `{ kind, subject, from }` | `/{keeper}/keeps/{kind}/{subject}/{from}` |
| `drop` | `app/keep/drop` `{ kind, subject, from }` | `app/keep/dropped` `{ kind, subject, from }` | the same |

- **[MUST] At `keep`, before anything is written**, the keeper checks that the capability the call was admitted under
  covers every operation **the kind's pass performs at the keeper** (8.5). Otherwise the answer is **`403
  capability_denied`**, the same whether or not the subject is held, and nothing is written. This is §7.1's check,
  stated once for every kind: **a keep is the standing form of a pass its asker could make once, and it confers nothing
  more.**
- **[MUST] That capability is the declaration's `authority`**, retained with its chain (§7.1). A `keep` for the same
  path replaces `authority` and changes nothing else.
- **[MUST] Only a declaration this operation wrote arms anything.** A record bound at a `keeps/` path by a tree `put`
  names a capability and arms nothing, even if the capability it names is live. The keeper shows which records its
  operation wrote by something a `put` cannot produce (binding-admits Am. 7 §20; for example, retention keyed on the
  record's content hash). **No record arms by an absent field:** `authority` is required, and the owner's own keep is
  made by the same operation, under the owner's capability.
- **[MUST] `drop` removes the declaration** under a capability that would admit a `keep` of the same path. After it, no
  pass runs and the retained chain is released.
- **A keep issues no grant** (§7.2, unchanged).
- **The `kind` must be one the keeper registers.** A declaration of an unregistered kind is answered `400
  invalid_params` at the call, and no record is written.

### 8.5 Each kind names its subject key and its pass `[MUST]`

**[MUST]** A convention that defines a kind states its **subject key** (one path segment) and **the operations its
pass performs at the keeper**, which `keep` checks. The first five, for their conventions to adopt:

| kind | subject key | `from` | the pass at the keeper | today's declaration, until its convention adopts this |
|---|---|---|---|---|
| `feed` | the author's peer-id | the author, or a republisher | read the source's feed; bind the copy at the author's address | `app/feed/follow` (8.6) |
| `folder` | the folder id | the peer whose `files/{id}/` is followed | `EXTENSION-REVISION` `fetch` with `remote`, then `merge` into `/{keeper}/files/{id}/` (`put` on it, §7.1) | `app/files/member` (retires, 8.7) |
| `conversation` | the conversation's genesis hash, hex | another member | read the member's messages; bind them at the member's address | a host-private conversation keep |
| `catalog` | the publisher's peer-id | the publisher, or a republisher | read the publisher's catalog | an adoption standing in for it (8.6) |
| `repository` | `repo_id` | the repository's publisher | `EXTENSION-REVISION` `fetch` of the repository's prefix; the closure (`APP-CONVENTION-REPOS` §4.1) | none |

### 8.6 Two declarations that stand in today

- **The follow (K-6).** FEED §2.4's `app/feed/follow` is the feed kind's declaration, and it meets §6.6. **It folds
  into this record.** A follow is a declaration of kind `feed`, and FEED keeps only its subject vocabulary. The follow
  carries two things this record does not take:
  - `label` is a petname for the author, so it belongs where petnames live (`EXTENSION-REGISTRY` §6.5, a local name
    binding). Unfollowing someone never forgets what you call them.
  - `via` moves here.

  This is a FEED delta, folded with this convention. Until it folds, a host reads the follow as the feed kind's
  declaration (`PROPOSAL-SDK-DATA-EXCHANGE-…` §3: *a kind provides its declarations*).
- **The catalog (§20-6).** An adoption says *this host runs this release*. Used as the keep, it ties *run it* to *track
  its updates*, and *pin this version* cannot be said. **[MUST]** Tracking a publisher's catalog is a declaration of
  kind `catalog`, one per (publisher, source). **An adoption with no catalog declaration is a pinned install.**

### 8.7 What retires

- **The folder member record and `app/files:join`** (§6, §7). Keeping a folder is a declaration of kind `folder`,
  written by `keep`. §7.1's authority rule and §7.2's no-grant rule stand, now stated in 8.4 for every kind. §6.1's
  resource path and record type are withdrawn.
- **This draft's status line**, which said a correction arrives as Amendment 3 for the member record. That record
  retires instead, and 8.4 carries the rule.

### 8.8 Checks

| id | requirement | mode |
|---|---|---|
| `KEEP-ONE-1` | Three kinds declared through `keep` (feed, folder, conversation) are read by one reader as the same kept set their own declarations gave | one host |
| `KEEP-ONE-2` | A record planted at `/{K}/keeps/folder/{F}/{R}` by a tree `put`, naming a live capability of another asker: **no pass runs**, and the status says the record is not one the operation wrote. **The falsifier for 8.4** | two peers |
| `KEEP-ONE-3` | `keep` by a caller whose capability does not cover the kind's pass: `403 capability_denied`, identical whether or not the subject is held; nothing written | two peers |
| `KEEP-ONE-4` | `keep` twice for one path binds one record. `drop` removes it, and no later pass runs | one host |
| `KEEP-ONE-5` | A second host on the keeping peer reads every declaration the first wrote, with no knowledge of the first host | two hosts, one peer |
| `KEEP-ONE-6` | A data/path mismatch (`kind`, `subject` or `from`) runs no pass and is reported | one host |

### 8.9 Realization

| rule | rests on | rung |
|---|---|---|
| 8.2 one per (subject, source) | the keeping mechanism §6.6, 20-7; §7.1 | 4 |
| 8.3 the record and its path | `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.0, §4.2a | 4 |
| 8.4 `keep` / `drop` | `SDK-OPERATIONS` §11.6 (dynamic registration); `ENTITY-CORE-PROTOCOL` §5.1, §6.3, §6.8 | 1 |
| 8.4 only what it wrote arms | binding-admits Am. 7 §20 | 1 |
| 8.5 each kind's pass | `PROPOSAL-SDK-DATA-EXCHANGE-…` §3; `EXTENSION-REVISION` §6.3 | 1–3 |
| 8.6 the petname | `EXTENSION-REGISTRY` §6.5 | 1 |

**Designed at the hole: one record type, its path, and two operations.**

### 8.10 Open

| # | question |
|---|---|
| K-2 | Which bytes a keep holds (F-14's choice): the first named field when a host needs it |
| K-3 | The status record's path beside a declaration, for every kind (§7.4's table stands for its content) |
| K-7 | Which peer a device tells: a declaration beside the keep, unchanged |
| K-10 | A keep at a peer **another person** runs (a friend or a hosting service keeping your copy). `keep` checks the asker's capability, so the mechanism admits it; whether a person's surface ever offers it is not decided |
| K-11 | Where the guide records `keeps/` (§4.1c's table, or a §4.2b beside `files/`), and `app/keep` in §4.1b: written into the guide at fold |

## §9 Amendment 4 — 2026-12-18: the repository kind is keyed by `{H}`; a copy-binding pass needs `put` where it binds; the keeper's own keep names its own root capability; and the mark is one `drop` ends and a `put` cannot restore `[MUST]` (§8.4, §8.5)

**From the first host to build the `repository` kind and `keep` against §8** (AR-18c-1, -4, -5, -6). It
built every row of §8.8 that one host reaches, a two-peer keep, and a kept repository built on its keeper. Four of its
choices are ruled here.

### 9.1 The `repository` kind's subject is `{H}` `[MUST]` (corrects §8.5's row; AR-18c-1)

§8.5 keyed the kind by `repo_id`, which `APP-CONVENTION-REPOS` §2 makes unique only within its publisher. Two
publishers' repositories with one `repo_id`, kept from one republisher, would share one declaration path.

- **The subject key is the hex prefix hash `{H}`** of the repository's absolute versioned prefix (`EXTENSION-REVISION`
  §3.1), as `conversation`'s is a genesis hash. **`from` is the publisher or a republisher**, as `feed`'s is. The pass
  is unchanged, and binds at the publisher's address (REPOS §13i.2).

### 9.2 A pass that binds a copy needs `put` where it binds `[MUST]` (answers AR-18c-6; reads §7.1 and §8.4 together)

**The case:** an asker (one of a person's devices) tells a keeper (another of their peers) to keep a publisher's repository current. The keeper fetches from the publisher and writes the copy **into the keeper's own tree**, at the publisher's address. The publisher's part is only to let the keeper read. A `repository` or `feed` pass writes nothing under the keeper's own peer segment. **It still writes into the keeper's tree**: it binds what it obtained
by `system/tree` `put` (`PROPOSAL-SDK-DATA-EXCHANGE-…` §5), at the author's address on the keeper, and §7.1 dispatches
every pass under the keep's `authority`. So §8.4's check covers that `put`:

- **At `keep` for a kind that binds a copy, the capability must cover `system/tree` `put` over the paths the pass
  binds** (for `repository`: the record under `/{publisher}/app/repos/{repo_id}/`, the versioned prefix, and
  `system/revision/{H}/` at the publisher's address), **and the kind's reads at the source.** A grant to call `keep` on
  `keeps/repository/*` admits the call. It does not carry the pass.
- **Why.** The pass writes into the keeper's tree on the asker's behalf, so the keeper's grant to the asker must cover
  that write, as it would if the asker wrote it directly. A keep is the standing form of a pass its asker could make
  once (§7.1). The grant is the keeper's, to the asker; nothing is asked of the publisher beyond the read.

### 9.3 The keeper's own keep names a root capability it issues to itself `[MUST]` (answers AR-18c-5)

§8.4 requires `authority` and has the owner's keep made *"under the owner's capability"*. A dispatch the peer makes as
itself presents none (core §6.8), and naming the keeper's identity hash puts a hash of something that is not a
capability in a field every reader resolves as one.

- **The keeper issues itself a root capability covering the pass** (`parent` null, granter and grantee the keeper:
  core §5.5's root form, which `EXTENSION-ROLE` §4.5 uses for a peer's own startup grants), and the declaration's
  `authority` is its hash. **Every reader resolves `authority` the same way**, and a keeper's own keep needs no special
  case at the reader, the status or `drop`.

### 9.4 The mark is one `drop` ends and a `put` cannot restore `[MUST]` (answers AR-18c-4; completes §8.4)

§8.4 left the mark open (*"something a put cannot produce"*). The host signs the declaration's hash with the keeper's
key and binds the signature beside it. That defeats **a planted new record**: no one but the keeper can sign it.
**It does not defeat a replay.** After `drop`, the record and its signature are content that any reader of the path
held. A caller with `put` on the path re-binds both, the signature still verifies, and the record arms under the
dropped asker's authority, which may still be live. That is `KEEP-ONE-2`'s threat, through the door `drop` was meant
to close.

- **[MUST] The mark is state `drop` ends and no tree `put` can restore.** A binding in the tree, signed or not, does not
  qualify. Retention keyed on the declaration's content hash, held by the keeper outside the tree and kept across a
  restart, does: `keep` sets it, `drop` releases it, and a reader arms only a declaration whose hash it holds.
- **A host whose retention lapses at a restart** re-marks from nothing it can trust, so after a restart **no
  declaration arms until it is kept again**, and the status says so. That is fail-closed, and it is honest about what
  the host can prove.

### 9.5 Checks

| id | requirement | mode |
|---|---|---|
| `KEEP-ONE-7` | `keep`, then `drop`; a caller with `put` on the path re-binds the dropped record and everything bound beside it: **no pass runs**. **Mutation:** a signature beside the record as the mark | one host |
| `KEEP-ONE-8` | `keep` of kind `repository` by a caller whose capability admits `keep` but not `put` over the publisher's paths on the keeper: `403 capability_denied`, nothing written | two peers |
| `KEEP-ONE-9` | two publishers' repositories with one `repo_id`, kept from one republisher: two declarations at two paths, each pass binding only its own publisher's paths | three peers |

### 9.6 Realization

Rests on `EXTENSION-REVISION` §3.1 · REPOS §2, §13i.2 · `PROPOSAL-SDK-DATA-EXCHANGE-…` §5 · §7.1, §8.4 here · core §5.5
(a root capability), §6.8. **Re-keys one kind, and adds no record, field or operation.**

## §10 Amendment 5 — 2026-12-19: holding a copy and adopting it are two acts; a hold binds what it verified as the keeper's own act, armed by its asker; an adoption runs under the asker; §9.2 is withdrawn `[MUST]` (§7.1, §8.4, §8.5, §9.2)

**From the owner's question** on §9.2: *if the keeper can read it, it can keep it; the question is when something is
adopted into a peer's own namespace.* Traced through, the question is right and §9.2 is wrong.

### 10.1 Why §9.2 is withdrawn

§9.2 traced the operation correctly. Binding as obtained is a `system/tree` `put`
(`PROPOSAL-SDK-DATA-EXCHANGE-…` §5), and §7.1 ran every pass under the asker's authority, so the asker's capability had
to cover `put` over the publisher's paths on the keeper. **The conclusion holds only if a pass that holds a copy must
run under the asker, and it must not, for one reason:**

- **The check required a grant wider than the act it authorized.** To pass it, the keeper grants the asker `put` at
  `/{publisher}/…` in the keeper's tree. That grant lets the asker bind any bytes at the publisher's address, unbind
  the publisher's copy, or put back an older one: a claim the publisher never made, held as the publisher's. The pass
  does none of these. It binds the bytes the source served, after the kind has verified them against the claimant's
  signature and ordered them newer than what is held, and it removes a held copy only on a signed absence that orders
  newer (`PROPOSAL-SDK-DATA-EXCHANGE-…` §3, §5). The asker supplies the kind, the subject and the source, and no byte.
  §7.1's principle runs the other way: a keep confers nothing its asker could not do once, and it should require
  nothing its pass does not do.
- **A copy at another peer's address is the holder's storage, not its claim.** Core §1.4's three layers: anyone may
  write anything in their own tree, so holding proves nothing; a signature says whose a thing is; trust and freshness
  are the reader's. What a keeper holds at `/{publisher}/…` is the publisher's word, checked by the publisher's
  signature, whoever caused it to be held.

### 10.2 Two acts `[MUST]`

- **Holding** binds a claimant's copy at the claimant's address in the keeper's tree, `/{claimant}/…`: the `feed`,
  `conversation`, `catalog` and `repository` kinds.
- **Adopting** writes under the keeper's own peer segment, `/{keeper}/…`, which is the keeper's own claim: the `folder`
  kind (a merge into `/{keeper}/files/{folder_id}/`), and any kind that imports, forks or builds into the keeper's
  namespace.
- **[MUST]** A convention that defines a kind states which act its pass makes. §8.5's table gains the column (10.5).

### 10.3 A hold `[MUST]`

- **At `keep`**, the capability the call was admitted under must cover `app/keep` `keep` at the declaration's path
  (§8.4), and nothing over the claimant's paths. Admitting the call is the keeper's decision to hold that kind of
  subject for that asker: **what the keeper can read, an asker it admits may have it keep.**
- **Each pass binds what the kind verified, as obtained, as the keeper's own act** under the keeping handler's grant
  (core §6.8). A pass binds only under the claimant's segment. **A binding under `/{keeper}/…` is an adoption** and
  runs as 10.4 says.
- **The declaration's `authority` still arms the pass.** A pass runs only while that capability is live and still covers
  `keep` at the declaration's path. Otherwise it binds nothing, and the status says `unauthorized` (§7.1's lifecycle,
  unchanged). Revoking the asker stops the keep. §9.3's root capability arms the keeper's own keep, as before.
- **What is read at the source is the source's to judge**, at every pass, against the keeper (core §1.4; the source's
  grant to the keeper). §9.2's *"and the kind's reads at the source"* is withdrawn: the keeper's grant to its asker
  cannot express a read at another peer, so `keep` has nothing there to check.
- **Who may read the keeper's copy is decided by the keeper's grants, never by a keep** (§7.2, unchanged).

### 10.4 An adoption, unchanged `[MUST]`

§7.1 stands for a pass that writes under `/{keeper}/…`. The asker's capability must cover the pass's writes there
(`put` on `/{keeper}/files/{folder_id}/` for `folder`), checked at `keep` and on every pass. Those writes are the
keeper's own claim, and the asker steers them: a merge into the keeper's folder decides what the keeper says is there.
`PROPOSAL-SDK-DATA-EXCHANGE-…` §3 already says so of the folder: *"A folder's keep runs under the authority its asker
armed, never the keeper's own."*

### 10.5 Withdrawn and corrected

| where | before | now |
|---|---|---|
| §9.2 | `keep` of a copy-binding kind checks `put` over the paths the pass binds, and the kind's reads at the source | **withdrawn**: 10.3 |
| §8.4, *covers every operation the kind's pass performs at the keeper* | every kind | an adoption's writes under `/{keeper}/…` (10.4); a hold checks `keep` at its path (10.3) |
| §8.5, the table | five kinds | gains *act*: `feed` hold · `folder` adopt · `conversation` hold · `catalog` hold · `repository` hold |
| §9.5, `KEEP-ONE-8` | refused without `put` over the publisher's paths | replaced (10.6) |

### 10.6 Checks

| id | requirement | mode |
|---|---|---|
| `KEEP-ONE-8` (replaced) | `keep` of kind `repository` by an asker whose capability covers `keep` at `keeps/repository/*` and no `put` at the publisher's paths: admitted, and the next pass binds the publisher's record, versioned prefix and revision state at the publisher's address on the keeper. **Mutation:** `put` over the publisher's paths required (`403`) | two peers |
| `KEEP-ONE-10` | a hold whose source serves bytes the claimant did not sign: nothing is bound at the claimant's address, and the status says what was refused. **Mutation:** the pass binds what was served unverified | two peers |
| `KEEP-ONE-11` | after a hold is kept, the keeper's owner revokes the asker's capability: the next pass binds nothing, the status says `unauthorized`, and the declaration is still listed. **Mutation:** the pass runs on the handler's grant alone | two peers |
| `KEEP-ONE-12` | a hold binds nothing under `/{keeper}/…`, for every kind whose act is a hold | one host |

`KEEP-JOIN-2` stands for the adoption: no `put` on `/{keeper}/files/{F}/`, `403 capability_denied`.

### 10.7 Scenario walk

| id | verdict | why |
|---|---|---|
| S1 | holds | the keeper's own keep arms its own root capability (§9.3) |
| S2 | holds | a remote administrator's keep arms its capability; removing it stops its holds and its adoptions (10.3, 10.4) |
| S3 | cost | a public `default` covering `app/keep` `keep` lets any connecting peer have the keeper hold copies of what the keeper can read. Storage is spent; nothing is written in the keeper's own claim. Configuration |
| S4 | holds | a narrower child may be armed, and it bounds the keep |
| S5 | holds | this is a hold's read: the source's grant to the keeper judges every pass |
| S6 | holds | a lost device's keeps stop when it is revoked |
| S7 | untouched | — |
| S8 | holds | authority presented at `keep`, wielded at each later pass |
| S9 | holds | a lent child may be armed; revoking either link stops the keep |
| S10 | holds | a carried `keep` arms the carried request's author's capability |
| S11 | holds | a delegated administrator's keeps last as long as its anchor |
| S12 | holds | removing a co-administrator stops the keeps it armed |
| S13 | untouched | — |
| S14 | untouched | a keep writes no policy |
| S15 | holds | a delegate cannot write the keeper's claim beyond its `put` (10.4), and a hold binds only verified bytes (10.3) |
| S16 | untouched | — |
| S17 | holds | only the capability the call was admitted under is armed (§8.4) |
| S18 | holds | a hold binds only under the claimant's segment, so never the keeper's own `system/capability/` |
| S19 | holds | a stolen token cannot be presented, so it cannot be armed |
| S20 | cost | an armed capability with a lifetime ends the keep at expiry; asking again re-arms it |
| S21 | holds | a new keeper key is a new keeper; its armed authorities end with the old one |
| S22 | holds, cost | a compromised administrator's keeps run until it is removed, and each declaration names its `authority` |
| S23 | untouched | — |
| S24 | untouched | — |
| S25 | holds | a `keep` admitted from the inbox arms its author's capability |
| S26 | untouched | — |
| S27 | holds | the armed capability is the caller's own token |
| S28 | untouched | — |
| S29 | untouched | — |
| S30 | untouched | — |
| S31 | cost | a capability rooted at one keeper arms keeps at that keeper only |
| S32 | untouched | — |
| S33 | holds | the publisher's serving decision is its grant to the keeper, read at every pass (S5) |
| S34 | holds | an owner app inside the peer keeps under the owner's root capability |
| S35 | untouched | — |
| S36 | cost | a wide `default` covering `keep` lets every stranger have the keeper hold copies; configuration, as S3 |

### 10.8 Realization

Rests on core §1.4 (the three authority layers; a path at another peer's address in this peer's tree) and §6.8 (a
handler's grant, the peer's own act) · `PROPOSAL-SDK-DATA-EXCHANGE-…` §3 (a kind verifies and orders), §5 (bind as
obtained) · §7.1, §7.2, §8.4, §8.5, §9.3 here. **Withdraws one check and adds no record, field or operation.**

### 10.9 Open, added

- **K-10 gains a fact.** A hold reads the source under the keeper's own standing there. A keeper another person runs
  would hold, for an asker it admits, what the source lets that keeper read. Whether a surface offers that stays
  K-10's.

## §11 Amendment 6 — 2026-12-19: the words are the core's. A keep stores a **cached copy** or writes the keeper's **own data**; *hold*, *adopt* and *claimant* are withdrawn. Wording only: no rule, check, record or operation moves (§10)

**From the owner's review of §10.** §10's rule is right, but it says it in three words this draft coined, and the core already names both things it distinguishes. `ENTITY-CORE-PROTOCOL` §1.4 (*Local view*) divides every peer's tree into **authoritative data**, under the peer's own id, and **cached remote data**, under another peer's id. §10's *hold* is the second and its *adopt* is the first. A reader who knows the core learns nothing from the new words and has to map them back. *Adoption* was also already taken in this draft: §8.6 uses it for an installed release (*"an adoption says this host runs this release"*).

### 11.1 The words

| §10 said | the core says | so this draft says |
|---|---|---|
| *hold*, *a hold*, *holding* | cached remote data (§1.4) | **keeps a cached copy** · a **cached-copy kind** |
| *adopt*, *an adoption*, *adopting* (§10 only) | authoritative data (§1.4) | **writes the keeper's own data** · an **own-data kind** |
| *claimant* | the key holder; the authoritative peer (§1.4, layers 2–3) | **the authoritative peer**, and *its id* for its address |

*Adoption* in §8.6 keeps its existing meaning, an installed release, and is used for nothing else. *Keeper* (the peer
told to keep) and *asker* (the caller of `keep`) stay: each names a role in one call, defined in the header.

### 11.2 §10's rule, in these words and in terms of the grants

Every act below is the keeper's, on its own tree, so core §1.4's layer 1 needs no one's permission for it. The grants
that matter are who may tell the keeper to act, and who lets the keeper read.

- **A cached copy** (`feed`, `conversation`, `catalog`, `repository`): the keeper reads from the source and stores
  what the source served at the authoritative peer's id, `/{publisher}/…`, in its own tree.
  - **The asker needs** the keeper's grant for `app/keep` `keep` at the declaration's path, **and nothing over
    `/{publisher}/…`.** The asker supplies the kind, the subject and the source, and no bytes.
  - **The keeper needs** the source's grant to read, judged by the source on every read (`EXTENSION-REVISION` §9.4).
  - Revoking the asker stops the keep (§10.3's lifecycle, unchanged).
- **The keeper's own data** (`folder`, and any kind that merges, imports, forks or builds into `/{keeper}/…`): the
  writes are the keeper's own claim and the asker steers them. **The asker needs the keeper's `put` on those paths**,
  checked at `keep` and on every pass (§10.4, unchanged).
- **How often a pass runs is in no grant.** It runs at start-up, on a change to the declarations, on a connection to
  the source, and on a timer the host chooses (`PROPOSAL-SDK-DATA-EXCHANGE-…` §4).

### 11.3 Verifying a cached copy is the kind's rule, not the keep's authority

§10.1 gave two reasons a cached copy needs no `put` over the publisher's paths: the asker supplies no bytes, and what
is stored is verified. **Only the first decides the authority.** The keeper stores what the source served, so a grant
over `/{publisher}/…` would authorize writes the asker can never make through `keep`. Checking the bytes against the
publisher's signature, and ordering them newer than the copy already stored, is what a kind does to every copy it
stores (`PROPOSAL-SDK-DATA-EXCHANGE-…` §3), whoever asked. It is not part of the keep's authority. `KEEP-ONE-10`
stands, and checks the kind.

### 11.4 Where the words change

- **The header's *Terms*:** *hold* and *adopt* are withdrawn, and so is *armed capability*'s declaration: each is a landed word in its landed sense, and a landed word is used, never declared.
- **§10.2–§10.5 and §10.9** are read with 11.1's table. Their rules, checks and scenario verdicts are unchanged. §10's
  text stays as written, as the record of the amendment.
- **§10.5's *act* column** in §8.5's table reads `feed` cached copy · `folder` own data · `conversation` cached copy ·
  `catalog` cached copy · `repository` cached copy.
- **The teaching form of this distinction** is `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §1a: each act a person makes on
  their own tree and on another's, and the grant each takes.

### 11.5 Open, added: K-11, the name *keep* is already the core's

**`ENTITY-CORE-PROTOCOL` §6.2 has `system/signature:keep`**, which retains a signature while its target is held, and
`EXTENSION-GROUP` §4.2, `EXTENSION-QUORUM` §4.2.2 and `EXTENSION-IDENTITY` call the party that does it *the keeper*.
This draft's `app/keep` `keep` and its *keeper* (the peer told to keep a copy current) are a second sense of both words.
The wire names do not collide (`app/keep:keep` and `system/signature:keep` are two handlers), so nothing built breaks.
The prose does: *a keeper keeps* now means two things. Core §1.4 names this draft's act already: *"Synchronization
updates the cached data. Subscriptions keep it current."* **K-11: whether the handler and its roles take the core's
word for the act.** Open, and held with the rest of `app/keep`'s questions (`BACKLOG.md` B-602). What is built is not
renamed while it is. `spec coined` reports *keeper* and *asker* as redefinitions until it is.

### 11.6 Realization

Rests on core §1.4 (*Local view*, *Authority layers*) · `EXTENSION-REVISION` §9.4 · `PROPOSAL-SDK-DATA-EXCHANGE-…` §3,
§4 · §10 here. **Renames three words, and moves no rule, check, record, field or operation.**
