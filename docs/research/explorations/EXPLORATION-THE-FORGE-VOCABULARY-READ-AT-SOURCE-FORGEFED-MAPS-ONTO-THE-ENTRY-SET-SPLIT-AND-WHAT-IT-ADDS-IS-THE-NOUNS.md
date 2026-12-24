# EXPLORATION — the forge vocabulary, read at source: ForgeFed maps onto the entry/set split, and what it adds is the nouns

**Kind:** exploration — a design-space study. **Authority:** none; the specifications govern.
**Date:** 2026-12-15.

**The question.** A repository here is a revision-versioned prefix plus the commit records the revision extension
defers (`PROPOSAL-APP-CONVENTION-REPOS`). Everything a person calls a *forge* (issues, merge requests, reviews,
comments, milestones, releases) is metadata around that history, as a hosted forge is metadata around git. The
mechanism for that metadata is already specified: signed entries in their author's namespace, gathered sets in the
gatherer's (`SYSTEM-DATA-EXCHANGE` §1–§2; REPOS §6). **What the corpus lacks is the vocabulary** (REPOS §9.1). The
most developed open vocabulary for federated forges is ForgeFed. **Does it map onto our mechanism, where does it
not, and what would aligning with it cost?**

**How it is read.** By the rule this corpus already applies to external standards: *adopt the convergent
semantics, express them entity-native, justify each within our system*
(`ANALYSIS-LANDSCAPE-COMPLETENESS-AND-ENTITY-NATIVE-TRANSLATION` §4). §3's table is that rule applied, one row per
ForgeFed term.

**Why it matters.** The forge layer is the one where interoperation with deployed systems is most likely to be
asked for: a bridge to git hosting, or a peer talking to a federated forge. A vocabulary invented without the field's
map would make every such bridge lossy. A vocabulary copied without reading its model would import a shared mutable
place this system does not have (register `SC-52`).

**Status of earlier work.** The 2026-09-06 study
(`EXPLORATION-FEDERATED-REPOSITORIES-RADICLE-FORGEFED-AND-TWO-CVES-IN-OUR-OWN-DESIGN-SPACE` §3) described ForgeFed
**from a summary, not the specification**, and said so. This is the first reading of the text itself. §6 corrects
what that summary got wrong.

---

## §0 The result

1. **The structure maps.** ForgeFed's model has the same two layers ours does. *"Suggestions and comments are
   hosted by their authors, threads are hosted by the PatchTracker"* is the entry/set split stated for review
   comments, reached independently. A ticket is offered by its author and listed by the tracker, which is an
   author's entry plus a gatherer's set.
2. **What does not map is where a copy lives and who vouches for it.** On acceptance, ForgeFed's target actor *"MUST
   host its own copy, assigning an id"*, and the sender *"will just be mentioned as the author"*. Attribution in the
   hosted copy is the host's statement, which is the move `SYSTEM-DATA-EXCHANGE` §2.3 forbids: a carrier carries the
   author's signature and never supplies one. **So a ForgeFed object maps to an entry only when the author's
   original is still obtainable. Otherwise it is presented unattributed** (REPOS C5).
3. **The vocabulary is the contribution**: 7 activities, 9 actor types, 25 object types (§3). Most are records with an
   obvious home here. A few are policy (required approvals, code owners) and belong to the reader, not the record.
4. **Two concrete gaps in our own draft.** REPOS §6.2's `patch-series` names a target and no **origin**, and it has
   no **supersedes** edge for a revised series. ForgeFed's merge request carries both (`origin`, `previousVersions`).
5. **Authorization has converged further than the earlier summary said.** ForgeFed now specifies delegation chains of
   `Grant` activities with attenuation by role. The remaining difference is where a grant is verified: by the
   resource's server looking up *"that R indeed published g and considers it an active grant"*, where ours is a signed
   chain verified offline (register `K-1`).

## §1 What was read

The ForgeFed repository's `spec.bs` (one file, about 14,800 lines: modeling, behavior and vocabulary), read at the
`main` branch as published on 2026-11-26, in full for these parts:
- Objects and publishing (§ *Kinds of Objects*, *Object Publishing and Hosting*);
- the representations of Comment, Commit, Branch, Repository, Push, Ticket (task and merge request), Patch and the
  review family;
- the vocabulary type list;
- the object-capability introduction and verification steps;
- *Apply*;
- *Forks and Migrations*.

Workflows, enums, fields, milestones, roadmaps, releases, teams, organizations and factories were read at their
one-line definitions only.

## §2 ForgeFed's model in one paragraph

**ForgeFed is ActivityPub plus a forge vocabulary.** Activities are sent to actor inboxes, and four kinds of object
exist:
- **Activities**, which are messages.
- **Actors**: a repository, a ticket tracker, a patch tracker, a project, a team, and others. An actor has an inbox
  and manages access to what it holds.
- **Child objects**: tickets, commits, branches, comments on a tracker. These are *"hosted by"* a parent actor, and
  modified only through that parent's inbox.
- **Global helpers.**

Creating something on another party's actor is an `Offer`. The target actor inspects it, `Accept`s it, hosts a copy
under a URI it assigns, and lists it. **The tracker is a shared mutable place: one actor owns the list and the copies,
and everyone else asks it.**

## §3 The vocabulary, mapped

`exists` = the mechanism and a record are already specified · `noun` = the mechanism exists and the record is owed ·
`reader` = policy a reader derives, not a field · `not ours` = no equivalent by design.

| ForgeFed | what it is | here | status |
|---|---|---|---|
| `Repository` | a VCS repo actor with clone/push URIs, forks, trackers | `app/repos/repo` (REPOS §3.1) over a revision-versioned prefix | exists |
| `Commit` (`attributedTo`, `created`, `committedBy`, `committed`, `hash`, `summary`, `description`) | one commit's metadata | `app/repos/commit` (REPOS §3.3): `author` = signer, `message`, `authored_at`. **A committer is a second record signed by the committer**, never a field | exists; `committedBy` maps to a second record |
| `Branch` | a named ref | REVISION §3.1 refs, read from the author (REPOS §3.2) | exists |
| `Push` (`hashBefore`, `hashAfter`, ordered commits) | an event announcing new commits | a ref moving; a follower sees it by following (REVISION §6.3). No event record is needed for correctness | not needed; a feed entry if one is wanted for notification |
| `Ticket` (task / issue) | a work item with title, text, followers, replies, dependencies, resolution | **an entry in the author's namespace whose coordinate is the repository**, gathered by the tracker (F-9, `AT-85`) | **noun** |
| `Ticket` + `Offer` attachment (merge request) | a ticket carrying `origin`, `target`, an ordered patch collection, `previousVersions` | `app/repos/patch-series` (REPOS §6.2) **lacks `origin` and a supersedes edge** | **noun**; draft gap |
| `Patch` | one diff in a VCS's native patch format | a version entry in the contributor's history. A diff is derived from two snapshots, never the record | exists (by snapshot) |
| `Note` (comment: `context`, `inReplyTo`) | a comment, threaded | a FEED entry with a response edge (`PROPOSAL-APP-CONVENTION-FEED-THE-RESPONSE-EDGE-…`); `context` is the coordinate | exists in draft |
| `ReviewThread` (hosted by the tracker; `target` a `CodeQuote`) | a thread on lines of code | a gathered set (FEED §6 mirror) over a coordinate that names a version, a path and a line range | **noun** (the code anchor) |
| `CodeQuote` (`cqFile`, `cqLine`, `cqStart`/`cqEnd`, sides, `cqOutdated`) | the lines a thread is about | **a coordinate: version + path + range.** `cqOutdated` is derived by a reader comparing versions, never a field | **noun**; `outdated` → reader |
| `Suggestion` | proposed replacement text in a comment | an attachment of a comment entry | **noun** |
| `Review` (`verdict`, summary note, threads, `object` = the reviewed patch version) | a reviewer's verdict on one version | an entry by the reviewer naming the series **and the version reviewed** | **noun** |
| `Approval`, `reviewIsBinding`, `reviewIsByCodeOwner`, `requiredApprovals*` | the tracker's tally and rule | **a reader's policy over the gathered reviews.** *Binding* is whether the reviewer holds the grant to merge, which a reader checks rather than reads | reader |
| `Apply` | ask the tracker to merge an MR into a branch | **the target's holder merges** (REVISION merge) into its own prefix; nobody else can write it (REPOS §9.2) | exists; *apply* = merge by the holder |
| `Resolve`, `isResolved`, `resolvedBy` | close a ticket | an entry by someone the reader accepts as able to resolve; state is derived from the gathered entries | **noun** + reader |
| `Assign`, `TicketDependency` | who works on it; blocks/depends | entries naming the ticket | **noun** |
| `Edit` | edit an object | a new entry that supersedes the old one (the response-edge draft: *edit is one typed reference*) | exists in draft |
| `Like` (stars), `Follow` | social signals | FEED reactions; REVISION following | exists |
| `TicketTracker`, `PatchTracker` | actors owning the lists | **a gatherer's mirror** (REPOS §6.3). Any party may run one; the owner's is not privileged | exists |
| `Workflow`, `Enum`, `EnumValue`, `EnumTransition`, `Field`, `FieldValue` | custom labels, states and allowed transitions | a schema record a tracker publishes, and entries that set a field. **Which transitions are valid is the gatherer's policy** | **noun**, later |
| `Milestone`, `Roadmap`, `Release`, `ReleaseTracker` | planning and releases | releases: `PROPOSAL-EXTENSION-PACKAGE`'s records. Milestones and roadmaps: collections (FEED §5) | release exists; milestone a **noun**, later |
| `Project`, `Team`, `Organization`, `Factory` | grouping, membership, actor creation | GROUP and ROLE for membership. A project is a collection. No factory: anyone creates in their own namespace | mostly exists; `Factory` not ours |
| `Grant`, `Revoke`, `Invite`, `Join`, `Leave`, `Role`, `CapabilityUsage` | object capabilities with delegation | the capability system (signed chains, offline-verified) | exists; different verification |
| `SshPublicKey`, `pushUri` | remote push | **not ours**: there is no write into another peer's namespace (REPOS §9.2) | not ours |
| F3 (*Friendly Forge Format*) archives for forks and migrations | bulk export of a forge's data | an import (REVISION §7.3) of the history; a bridge for the metadata | unread (§7) |

## §4 Where ForgeFed converges with this design

- **Author-hosted comments, tracker-hosted threads.** §0 item 1. A thread is the set; its comments are entries.
- **A review names the version it reviewed.** `Review.object` is the patch collection version, whose `target` gives
  the commit. Ours would name the series and the version hash, for the same reason: a review of version 1 says
  nothing about version 2.
- **A merge request supersedes itself.** `previousVersions` and `currentVersion` are a supersedes chain. That is
  the shape our edit edge already has.
- **Applying is the repository holder's act.** *Apply* needs `write` on the tracker, and the tracker pushes into the
  repository. Here only the prefix's holder writes the prefix, and *apply* is that holder's merge. So *"what is
  applying a series"* has one answer in both systems: **the target merges each listed version in order, as REVISION
  merges** (REVISION §5). A carrier never reorders (REPOS C11).
- **Delegated, attenuated authority.** Both systems pass access down a chain, narrowing as it goes.

## §5 Where it differs, and why the difference is structural

| | ForgeFed | here | why |
|---|---|---|---|
| where an accepted object lives | the target actor hosts its own copy under a URI it assigns | under its author, always; a tracker lists a reference and may carry the original bytes and signature | **one authority per path** (core §1.4); a copy re-authored by its host is the forgery `SYSTEM-DATA-EXCHANGE` §2.3 forbids |
| what attribution rests on | `attributedTo`, a field the host writes, behind transport signatures | the author's detached signature over the entry (REPOS §3.3.1) | a field is the carrier's claim; a signature survives any carrier |
| who holds the list | one actor; asking it is the only road | any gatherer; lists are gatherable and union-mergeable (REPOS §6.3, `AT-84`) | **no privileged tier to centralize into** (`SC-14`) |
| how a grant is checked | the resource's server checks it published the grant and it is active | a signed chain the verifier checks without asking anyone | `K-1`: offline-verifiable authority |
| what a patch is | a diff in the VCS's patch format | a version (snapshot); a diff is computed | `tree = path → hash`; content dedup |
| committer | a field on the commit | a second record signed by the committer | a second party's statement is that party's record |
| push | write into another's repository over SSH | absent by design; the owner gathers and merges | no write into another peer's namespace |

**None of these makes interoperation impossible.** A bridge maps each ForgeFed object to an entry when the author's
original is reachable and verifiable. Otherwise it presents the object **as the host's claim, unattributed**. That
is the rule REPOS §3.3 already applies to an imported git author line.

## §6 Corrections to the 2026-09-06 summary

- *"Its unsolved problem is that anyone can run a server and claim to be an authority"* — **narrowed.** Actor
  identity is still a URL on a domain, so the identity half stands. But authorization is now a specified delegation
  chain, and the summary's framing implied it had none.
- *"We have `app/feed/entry` and a proposal"* — **out of date.** The corpus now has REPOS DRAFT 5 with commit,
  patch-series and queue records.
- *"Vocabulary breadth: tickets, patches, reviews and pushes"* — **understated.** ForgeFed also covers workflows
  with typed fields and transitions, milestones, roadmaps, releases, teams, organizations, and dependencies between
  tickets.

## §7 What this changes, and what is still unread

**Candidate records for the forge layer, in the order a second party would first need them** (not drafted; REPOS
§9.1 holds that vocabulary goes in when someone needs to file one):
1. **issue**: the entry and its coordinate;
2. **comment**: the response-edge entry, already drafted;
3. **offer**: delivery to the owner's inbox (`EXTENSION-INBOX`), naming a series or an issue;
4. **review**: verdict, the version reviewed, threads;
5. **code anchor**: version + path + line range;
6. **resolution**;
7. **assignment** and **dependency**;
8. later: **fields and workflows**, **milestones**.

**Draft gaps in REPOS** (for its next amendment, not decided here):
- `patch-series` gains `origin` (the contributor's ref) and a supersedes edge;
- REPOS Q8 (does a commit record carry what a git header needs) gains evidence: both git and ForgeFed carry a
  committer and its time, and here that is a second record.

**Unread, and the next reads:**
- **F3**, the forge export format, which decides what a migration carries;
- **one implementation's actual wire objects** (Vervis or Forgejo), since the specification marks several examples
  `TODO`;
- **the GitHub and GitLab object models**: the deployed vocabulary most people know, and what a git-hosting bridge
  would map;
- **Tangled**, already in the register as `PA-12`;
- ForgeFed's client-to-server part.
