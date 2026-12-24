# PROPOSAL — `APP-CONVENTION-FILES`: the person's files — a folder is an id with a label, a file is its bytes and nothing a disk observed, and every attachment hangs off the folder

**Status:** DRAFT 6 — 2026-11-13, **amended 2026-11-19** (Amendment 1 to DRAFT 6: A-D6-5, A-D6-6, A-D6-7), **2026-12-19** (**Amendment 20: `.conflicts` is reserved as `.merge-rule` is, and a folder's rule is read from the merge's own state — REVISION 4.0**), **2026-12-13** (**Amendment 19: F-7's mount row is withdrawn — a folder is never a root; a disk directory is linked to a folder by keeping two prefixes the same, and what does that is `EXTENSION-HOST-FILESYSTEM`'s DRAFT 2 question**), **2026-12-12** (**Amendment 18: a past version's bytes are read through the folder at that version, under the versions grant, and the handler's own proof is the delivery record**), **2026-12-11** (**Amendment 17: A-D6-5's order rides the folder's `.merge-rule`, read from each side's declaration beside the entry**), **2026-12-11** (**Amendment 16: F-13 replaced — a folder's merge rule is its `.merge-rule`, bound from its first version; the record's `merge` field retires**), **2026-12-09** (**Amendment 15: A13-1's timer rule is withdrawn — when a later run may dial is the host's**), **2026-12-08** (**Amendment 14: a person's file is a file-bundle entry `{content, ? executable: true}`, links travel, `app/files/file` and `app/files/directory` retire, and `media_type` and `modified_at` move to a declaration beside the binding; a person's folder IS a file bundle; §7's Q2 and Q10 closed**), **2026-12-07** (Amendment 13: A10-1's later run may be started by a timer only over a connection already open; a run that must dial waits for data exchange's triggers, and no host limit refuses one), **2026-11-28** (Amendment 12: `get-request`'s input is `app/files/get-request`; a follower's watch is on the head, inside the versions grant; a folder's members cost one grant per pull; a remove names the record it read), **2026-11-27** (Amendment 11: after the person's first Save, an app may save that file again without asking; Q7 does not gate it), **2026-11-21** (Amendment 4: a versions grant alone admits nothing; F-12's byte grant names a resource no grant can hold), **2026-11-23** (Amendment 5: a folder's bytes are read through the folder, at one named handler), **2026-11-26** (**Amendment 10, for build, revised the same day from two implementations' reviews: A10-1 states the outcome (a kept file it lacks is asked for again with no further write; one file's failure does not stop the rest), and A10-8 names what is open, each with its home. A folder is kept current by a pull and then the kept files it lacks, over `app/files`, wherever they run; a peer's own package may be the host; the handler's response is bounded; `app/files` joins the closed `app/` set. Amendments 8 and 9 are withdrawn.** Amendment 9, now withdrawn: a folder kept current by `system/replica`), **2026-11-25** (**Amendment 8, withdrawn by Amendment 10 except A8-5 and A8-6: a folder is kept current by DATA-EXCHANGE's follow, and FILES supplies the rule, the keep selector, the mount and the share grant; the one-handler ruling withdrawn in part; DRAFT for review.** Amendment 6: a folder on three or more of the person's peers is one folder with no origin; **Amendment 7: F-1's adoption rule and Amendment 6's means are withdrawn. The folder a `pull` writes is its caller's `prefix`, chosen under the caller's grant, with any remote**) **and 2026-11-20** (Amendment 2: A-D6-5 waits for L-1, the order is redrawn each round, the order field is not bounded by a clock. Amendment 3: F-1's means named, *My files* removed, content merge by file type is a named hole, a shared space is a folder). **and 2026-12-04** (§7: Q2 answered by `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §7, with the mode-keeping write it owes the disk bridge; Q10 received from it). **A prototype specification: build against it, and it is refined by amendment as
hosts build.** It folds once two independent hosts hold one folder between them through it. *DRAFT 6 makes* keep both
*the default for a folder (F-13, closing Q6): when two devices each change one file while out of touch, both end with both files, and a
default folder never holds an open conflict. DRAFT 5 corrects how
F-13 is applied: the host passes the agreed rule on the `pull` itself, never as a peer-wide merge config, because a merge
config cannot name one folder; that rests on `EXTENSION-REVISION` 3.17 H-7. F-13 compares effective rules. F-11 says a
delete travels from every version, made by `commit` or by auto-version alike. F-7 says a mount is a backing behind the
hub, never a road between peers. DRAFT 4 was DRAFT 3 with
two rules added and one name corrected. A folder's merge rule is the folder's, carried on its record and applied only
when both sides hold the same one (F-13, closing Q8). Which file bytes a device keeps is that device's choice, and a
surface says per file whether they are here (F-14). And the attachment DRAFT 3 called* history *is* versions*: its
mechanism is `EXTENSION-REVISION`, never `EXTENSION-HISTORY`. §9 lists every change.*

**Tier:** applications (`specs/applications/`). **Format, and one named handler.** It defines no operation: the one handler it names, `app/files`, answers `EXTENSION-CONTENT` §4.2's existing `get-request` convention (Amendment 5). **Every rule
that names a mechanism rests on operations the substrate already specifies, and §2a lists them** — a host builds those
rules from §2a, not from this document's prose (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0).

**Proposes:** a new `APP-CONVENTION-FILES` (v0.1): the `files/` domain's structure, three types (`app/files/folder`,
`app/files/file`, `app/files/directory`), the rules a record must keep to travel between two of a person's devices, and
the glossary every host uses.

**Rests on:** `EXPLORATION-THE-APP-AS-A-TRANSFERABLE-UNIT-ONE-ENVELOPE-PER-PAYLOAD-PROFILE-AND-THE-THREE-THINGS-AN-APP-ASKS-FOR`
§7 (files and folders) · `EXPLORATION-SPIKE-FILES-FOLDERS-AND-THE-SWARM-WHAT-A-SYNC-FOLDER-IS-AND-WHAT-BITTORRENT-ALREADY-MAPS-TO`
§1 (the four nouns). This proposal answers the questions those two left open.

**Depends on:** `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a (the `files/` and `imports/` domains and their MUSTs) ·
`EXTENSION-TREE` (a path may hold an entity and have children) · `EXTENSION-CONTENT` §2 (blob and chunk) ·
~~`EXTENSION-DISCOVERY` §2 and `EXTENSION-IDENTITY` (an admission decision or an agent certificate: which peers are the person's, F-1)~~ withdrawn by Amendment 7, which rests on `EXTENSION-REVISION` §4.4.6, §4.4.8 and §9.5 instead · core capabilities (`ENTITY-CORE-PROTOCOL` §6.2: a share's grants, F-12) ·
`EXTENSION-SUBSCRIPTION`, `EXTENSION-INBOX`, `EXTENSION-CONTINUATION` (a standing pull, F-11) · `EXTENSION-HISTORY` (an audit of changes a host may show beside the versions; never what a share carries) ·
`APP-CONVENTION-SHARE` (the share record, F-12) · `EXTENSION-REVISION`, with `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
H-1, H-3, H-4 and H-7 (a kept version keeps a folder's bytes; a share reads them; a merge admits only what was delivered;
a `pull` carries a merge rule for that call).

**Changes, in other documents:** `DOMAIN-LOCAL-FILES` comes to depend on this convention (§5.1) · `APP-CONVENTION-APPLICATION`
§6 names the folder a slot is bound to (§5.2) · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a points here (§5.3).

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of a host that keeps a person's files, and of the filesystem bridge.
**Terms:** folder id — the opaque path segment that names a folder under `files/` and never changes (F-1)
**Terms:** folder record — the `app/files/folder` entity at `files/{id}/.folder`, carrying the label (F-1)
**Terms:** file record — the `app/files/file` entity bound at a file's path (F-2)
**Terms:** kept copy — the second file a `keep-both` merge binds beside the first (F-13); the landed text names the binding, not the file
**Terms:** attachment, attachments — a binding that hangs off a folder: a mount, a share, an app slot, versions, a publication (F-7)
**Terms:** app slot — what `APP-CONVENTION-APPLICATION` §6.2 calls an app slot: a standing grant over one folder, named by the app (F-7)
**Terms:** folder, folders — `files/{id}/` with its folder record; the hub (F-1)
**Terms:** folder prefix — the tree prefix `files/{id}/`, to which every attachment is bound (F-7)
**Terms:** mounted — a folder with one or more mounts; a mounted file is a file under one (F-7)
**Terms:** composed, decomposed — a name in Unicode Normalization Form C, and one in a decomposed form (F-4)
**Terms:** ~~the person's devices, person devices — the peers of one identity; between them a folder keeps its id (F-1)~~ *the reason behind a grant, never a rule's precondition* (Amendment 7, A7-4)
**Terms:** kept current — a folder whose versions are pulled from another peer and merged, by `EXTENSION-REVISION` `pull` (F-11)
**Terms:** content mirror — a copy of another peer's current files made by `fetch-diff` then `tree:merge`; it receives no delete (F-11)
**Terms:** falsifier — the check that fails when a rule is broken, named beside the rule it tests (§6)
**Terms:** versions grant — the right to follow a folder's versions: `system/revision` `fetch` and `fetch-entities` on its prefix (F-12)
**Terms:** merge rule — the folder's `strategy` and `deletion_resolution`, carried on its folder record (F-13)
**Terms:** second leg — fetching a file's bytes by the hash its record names, after a `pull` has brought the record (F-14)
**Terms:** kept here, kept on this device — a file whose bytes are in this peer's own content store, so it opens with no other peer reachable (F-14)
**Terms:** live view — a read-only reading of what another party holds now, with no versions; never a kept-current folder (F-12)
**Terms:** this device — the disk of the machine in front of the person, and nothing else (§3)
**Terms:** person act, the person's act — something the person did, as opposed to something a host or app did on its own: placing, combining, accepting a share (F-1, F-7, F-9). *A surface's word: a rule states the operation it reaches* (Amendment 7, A7-4)
**Configuration space:** two choices removed, one added. The added one is the person's, not the host's: whether a share
with another person includes the versions grant (F-12). Today a host chooses its own file record, and seven deployed
types are a file; after this, one record travels. A host chooses how a folder is kept current on another peer; after
this, it is `pull` (F-11). A host chooses its own merge rule for a folder; after this, the folder carries it (F-13).
**One choice stays the host's and is named so:** which file bytes a device keeps, and its default (F-14). No
reach-cutting choice is touched.

---

## §0 In one page

**The person's files are the hub.** Everything that touches a person's data — a disk, another device, an app, its
versions — attaches to a **folder**. The folder is the person's, held by their peer. The layers:

| layer | what it is | its authority | owned by |
|---|---|---|---|
| **content** | blobs and chunks, deduplicated, hash-verified. This is also the substrate a many-holder swarm would use, unchanged | the hash | `EXTENSION-CONTENT` |
| **the person's files** | `files/` → **folders** → file records and directories. **This document** | the peer | **here** |
| attachment: **mount** | a folder bound to a host directory | the disk, at the edge only | `DOMAIN-LOCAL-FILES` |
| attachment: **share** | a folder held by another peer, kept current in a direction — between the person's own devices too | the grant | `EXTENSION-REVISION` `pull` on the folder's prefix (F-11) |
| attachment: **app slot** | a folder granted to an app | the grant | `APP-CONVENTION-APPLICATION` §6.2, §6.4 |
| attachment: **versions** | every change to a folder kept, with its bytes | the version DAG | `EXTENSION-REVISION` (auto-version) |
| attachment: **publication** | a folder offered beyond the people granted it | an explicit act | `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a, `APP-CONVENTION-SHARE` |
| **presentation** | a Files window, places, *Open with* | — | **the host** |

| id | rule | the principle |
|---|---|---|
| **F-1** | `files/` holds folders. A folder is `files/{id}/`, its record at `files/{id}/.folder` carries the label, and the id never changes | Attachments key on a prefix; a name a person may change cannot be one |
| **F-2** | A file record is `{content, size, ? media_type, ? modified_at}`. **Its name is its path**, and it holds nothing a disk observed | A record that travels must be the same on every device that holds the same bytes |
| **F-3** | Unchanged bytes are not a write | A replica that re-reads what it was sent must not send it back as a change |
| **F-4** | A name is NFC, compared as bytes, never case-folded; a disk that cannot hold two names apart is a conflict at the edge | Two devices that disagree about a name hold two files |
| **F-5** | A directory is inferred from the paths under it; a record exists only for an empty one | One fact, one home |
| **F-6** ⛔ | A folder serves only bytes delivered into it. A record that names a hash its writer did not deliver is listed and has no bytes | A hash names bytes; it does not deliver them |
| **F-7** | Each attachment is bound to the folder's prefix and is owned by its own document | The hub states the relation, not the mechanism |
| **F-8** | A reader checks a record's type before decoding it | A path a sync can deliver to holds whatever was delivered |
| **F-9** | `imports/` and the shared-peer nesting stand as §4.2a has them | Unchanged; restated for position only |
| **F-10** | What a surface pins and what it is free on | *Would two conformant hosts disagree observably?* |
| **F-11** | A folder is kept current by `pull`, never by a content mirror; a delete is a version binding the deletion marker | A copy that cannot receive a delete is not the same folder |
| **F-12** | A folder's versions are followed only under the versions grant. A share between the person's own devices includes it; a share with another person, only when the person says so | A grant discloses what the person was told it does, and fetched versions cannot be recalled |
| **F-13** | A folder's merge rule is on its record. A merge applies it only when both sides' records carry the same rule; otherwise a collision is a conflict entity | Two devices that resolve one collision under different rules never converge |
| **F-14** | `pull` converges a folder's records; its bytes are a second leg, by hash. Which bytes a device keeps is that device's, and a surface says per file whether they are here | A folder is not on a device whose bytes are elsewhere |

## §1 Why a document, and why now

**Seven deployed types are a file**, across two hosts and the filesystem bridge (the transferable-unit exploration
§7.1), and none can read the others. The only shared file vocabulary is `DOMAIN-LOCAL-FILES`, so every host that
wanted folders reached for the bridge's record, including hosts with no disk. **Three facts from building, each found
independently, are the ground this document starts from:**

1. **The vocabulary needs no disk.** The bridge's types compile alone, with no filesystem import, for a native target, a
   browser target and a WASI target. That was measured in one implementation language, and the same seam was found
   from the browser side in a second language. Two code bases, no shared code, opposite directions.
2. **A browser is a replica, never a bridge.** No engine has a change-notification API. One engine's directory picker
   gives a root with no watcher, and another's gives a one-shot copy. A host in a browser holds a person's files; it does
   not mirror a disk.
3. **A folder is a record in the tree, and a disk contributes rows.** The first host to build a folder with no disk found
   that its listing had never depended on the disk. What depended on it was the decode of each row, which understood only
   the bridge's record.

And one fact about the text: `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a puts two MUSTs on `files/` and `imports/`,
and **no implementation writes either today.** A MUST that has no shape to build against cannot fail. This document is
that shape.

## §2 The rules

### F-1 — a folder is an id with a label `[MUST]`

`files/` holds **folders and nothing else.** A folder is the prefix `files/{id}/`, and its **folder record** is bound
inside it, at `files/{id}/.folder`:

```
app/files/folder := {
  fields: {
    label: {type_ref: "primitive/string"}
           ; What the person calls it. Any string; it is not a path segment and is never parsed as one.
    merge: {type_ref: "app/files/merge-rule", optional: true}
           ; The folder's merge rule (F-13). Absent means the convention's default.
  }
}
```

- **The record is inside the prefix, so it travels with the folder.** Everything an attachment carries, a share or a
  set of versions, carries the label too, and a relabel on one device reaches the others. **The name `.folder` at the top of a
  folder is reserved for it**: no file is bound there, and a disk entry of that name at a mount's root is a conflict the
  bridge reports. **The reservation is at the folder's top level only.** `files/{id}/sub/.folder` is an ordinary file,
  and a host that refused it would refuse a name a conformant counterpart stores (F-4).
- ⚠ **Inside the prefix, it is also inside every listing of the prefix.** A host excludes it from a folder's file
  listing on purpose, at every place it keeps a set of the folder's files. Otherwise the folder shows a first file
  named `.folder`.
- **Why the folder's record is inside its prefix and a directory's record is at its own path (F-5).** A folder is the
  unit that attachments bind to and a `pull` carries, so its record must be inside what they reach. A directory is not
  such a unit. It is inferred from the paths below it, and its record exists only to hold it while it is empty.
- **The id is opaque, minted when the folder is created, and never changes.** It MUST be a valid path segment. It MUST
  carry at least 128 bits from a random source, so that two of a person's devices creating folders while apart do not
  collide. It MUST NOT be derived from the label. A host MAY show the id when a folder has no record.
- **The id appears once: as the path segment.** The record does not repeat it. A record carrying its own id could
  disagree with the path it is bound at, and then a reader has two answers.
- **Renaming a folder rewrites the label and nothing else.** Every attachment (F-7) names the folder by its prefix, so a
  rename that moved the prefix would break each of them: the share, the app slot, the versions, the mount.
- **Two folders with the same label are two folders.** Two devices that each create *Photos* while apart hold two
  folders after they meet, both labelled *Photos*. A host MAY offer to combine them. **It MUST NOT combine them without
  the person's act**, because a label is the person's word and not a statement that the contents are one.
- ⛔ **WITHDRAWN by Amendment 7 (A7-1, A7-2). Do not build the rule in this bullet.** It conditions a folder's id on who the
  sender is to the person, which no layer this convention rests on can check. ~~**An id is adopted only from the person's own peers `[MUST]`.**~~ A copy of one of the person's folders, arriving from
  another of the person's peers, keeps its id: that is what makes it the same folder. **"The person's peer" means a peer
  the receiving host has established as one of the person's own, by a means the sender does not assert and the host
  can state**: a DISCOVERY decision the person made admitting that peer as their device (`EXTENSION-DISCOVERY` §2, the
  `decide` draft), or an agent certificate under the person's identity (`EXTENSION-IDENTITY`). A peer id alone is not
  an identity, and one host may run an agent per identity it serves. A host that has neither for a sender treats it as
  anyone else. A table the host keeps beside DISCOVERY is not such a means (A-137). **A folder
  shared by anyone else is given a new id by the receiving host**, and the share maps the sender's prefix to it (`fetch`
  takes a `remote_prefix`). Otherwise a sender who learned the id of one of the recipient's folders could offer a folder
  under that id, and its versions would be grafted onto a folder it has nothing to do with (`EXTENSION-REVISION` §8.7.3).

⚠ **Why not `files/{label}/`.** The exploration's lean was *a folder is a prefix*. It still is: `files/{id}/` is a
prefix. **What changes is that the top-level segment is not a name.** A label-keyed prefix fails twice at the cross-device
seam. A rename moves every path, and two same-named folders created apart merge silently on first contact. Within a folder
the name *is* the path (F-2), because nothing attaches to a sub-path by identity.

### F-2 — a file record is its bytes, and nothing a disk observed `[MUST]`

> ⛔ **Amended by Amendment 14 (A14-1, A14-3).** The record below is replaced by the file-bundle entry; `size` leaves,
> and `media_type` and `modified_at` move to a declaration beside the binding (A14-2).

```
app/files/file := {
  fields: {
    content:     {type_ref: "system/hash"}
                 ; The system/content/blob carrying the file's bytes.
    size:        {type_ref: "primitive/uint"}
                 ; The blob's total_size. MUST equal it.
    media_type:  {type_ref: "primitive/string", optional: true}
                 ; Declared by whoever wrote the file. Absent when nobody declared one.
    modified_at: {type_ref: "primitive/uint", optional: true}
                 ; ms since epoch: when the WRITER changed the content. Carried unchanged by every replica
                 ; and every mount. Never a replica's own observation.
  }
}
```

**The file's name is the last segment of the path it is bound at.** The record has no `path` and no `name`. So a copy is
one new binding of the same entity, a rename is a re-bind, and identical files are one entity. That is the record-level
deduplication `EXTENSION-TREE` and `EXTENSION-CONTENT` already assume.

**Nothing in the record is an observation a host made.** A disk's modification time, a root-relative path, a permission
bit, a guessed media type and a *written* flag are each true of one device and false of the next. A record carrying any of
them is a different entity on every device that holds the same bytes. Then two replicas of one folder disagree about a
file neither changed, and versioning records a version for it. **Where a bridge needs those values, it keeps them in its
own host-local record** (the `DOMAIN-LOCAL-FILES` v1.6 proposal, DRAFT 4 §11a L-1), never on the file record.

`media_type` and `modified_at` are **declarations**. An app that saved a file knows its media type, and a writer knows
when it changed the content. A host that infers a media type from an extension does so at display time. It MUST NOT
write the guess into the record, because two hosts' extension tables differ (cf. `APP-CONVENTION-APPLICATION` §6.3,
which rules the same thing for *Open with*). A bridge indexing a file that exists only on a disk has no writer to ask, so
the disk's modification time is the best declaration of the writer's time and it MAY use it, **once, at first index**.
After that, F-3 holds the value.

### F-3 — unchanged bytes are not a write `[MUST]`

**A party that indexes, re-reads or re-saves a file whose bytes hash to the `content` of the record already bound at that
path MUST NOT rebind the path.** The comparison chunks the bytes with the bound blob's own `chunk_size` and `chunking`,
never with a local default. That is the rule `DOMAIN-LOCAL-FILES` §5.5 already makes for the reverse write, and without
it a peer with a different default sees a change in every file it re-reads. That covers a bridge rescanning a disk, a watcher woken by a write that the bridge itself
just made, and an app saving without a change.

**The failure it prevents, derived from the landed pseudocode and not yet driven by a check set:**
- Under `DOMAIN-LOCAL-FILES` v1.5 §5.3 and §6.2, a reverse write to the disk wakes the watcher. The watcher re-chunks
  the file to the same blob and binds a new `local/files/file`, because `modified_at` is now the receiving disk's time.
- The tree write syncs back to the sender as a change. The sender's reverse write skips it, because the blob hashes
  match (§5.5). So the loop stops after one bounce, but the bounce is a real change to every replica, and versioning
  layered over the folder records it.
- F-2 removes the cause and F-3 removes the class. A record that changes only when the content does cannot bounce, and
  this holds for any field a future revision adds.

### F-4 — a name is one string on every device `[MUST]`

**A path segment in the person's files is valid UTF-8 in Unicode Normalization Form C**, and is compared as bytes.
Whoever binds a name normalizes it first: an app's write through the host, a host's own surface, a bridge indexing a
disk. A name that is not valid UTF-8 is refused (`DOMAIN-LOCAL-FILES` §10.2's `invalid_filename`). **No case folding,
anywhere**: `Notes` and `notes` are two files.

**A segment is admitted by `ENTITY-CORE-PROTOCOL` §1.4's path rules and nothing stricter `[MUST]`**, plus this
convention's own reservation of `.folder` (F-1). A host MUST NOT apply a name floor written for another domain — a
registry local-name, a handler pattern. A space is a naming character. **Refusing a name another conformant host stores breaks
replication at the seam exactly as admitting a bad one does**, and it is harder to see: nothing fails, and a conformant
counterpart's folder cannot be held.

**Why one form, and why this one.** Disks disagree. One family stores a name's bytes verbatim, and another hands back a
decomposed form of a name it was given composed. A folder replicated between the two would then hold one file under two
names, and each replica would send the other a "new" file. Pinning a form at the binding is what makes *the same name*
mean the same bytes on every device. NFC is the form `DOMAIN-LOCAL-FILES` §10.2 already recommends at the disk
boundary, and the form its paging order (DRAFT 3 §5) is equal over. ⚠ **A SHOULD is not enough here.** One host
binding NFC and another binding verbatim disagree observably on the first decomposed name, so this convention makes it
a MUST for the person's files. *The cost, stated:* an app that writes a decomposed name reads back the composed one.

**The disk is the edge, and the edge is the bridge's** (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §1, question 6). Two
things can happen there, and both are the `DOMAIN-LOCAL-FILES` v1.6 proposal's to specify (DRAFT 4 §11a L-4):

- **Two disk names normalize to one name**, or a case-insensitive disk cannot hold two names apart. That is a
  **conflict the bridge reports**, never one file, and never one silently overwriting the other.
- **A disk hands back a name in another form** than the one the bridge wrote. The bridge maps it back to the bound
  name. Normalizing it does this for the composed/decomposed case.

**A name that arrives in a version is not rewritten.** Renaming a path inside a received version would change its trie,
and so its hash. So a merge that would bind a name under `files/` that is not in NFC does not bind it: it records a
conflict at that path (`EXTENSION-REVISION` §2.2), and the person or the sender resolves it.

### F-5 — a directory is inferred; a record holds an empty one

Inside a folder, a directory is **inferred from the paths below it**. `files/{id}/src/main.rs` is enough for `src` to
exist. **`app/files/directory`**, a record with no fields, is bound at a directory's path only to hold a directory with
nothing in it. A reader MUST treat a recorded directory and an inferred one as the same directory. A host MAY remove
the record once the directory has contents, and MUST NOT require one to list a directory.

### F-6 ⛔ — a folder serves only bytes delivered into it `[MUST]` — *direction ruled, mechanism open*

> ⚠ **Not ready to build as a mechanism.** The rule's principle is ruled. Its mechanism is `EXTENSION-REVISION`
> §8.6a, which an independent review found defeatable through a binding primitive that binds a hash nobody supplied
> (that proposal's §2.3). Until the binding-primitive fix lands, a host building this convention **MUST NOT serve a
> file's bytes on the strength of a record naming them alone**, where the record could have been bound by another
> party. On a single-person peer with no share that takes writes, every record is the person's own, and this does not
> bite.

**Security ruling.** A file record names its bytes by hash. A party that can bind a record in a folder, and that knows a
hash, can name bytes it has never held. If the folder's peer holds those bytes for another reason (another folder,
another resident of a shared peer, a cache), and serves them because the record names them, then the folder has handed
them over: to that party, and to everyone the folder is shared with. That breaks the rule that *knowing a hash grants
nothing* (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a; `EXTENSION-CONTENT` §6.5: *"a peer must have both the hash AND a
valid capability"*). It is also a confirmation oracle: the read succeeds if and only if the peer holds the file.

**The rule is about provenance, not about who may write.** *Delivered* is `EXTENSION-REVISION` §8.6a's definition, with
the folder's prefix as the prefix. In short: the writer supplied the bytes, a bridge indexed them from a disk, they were
fetched from the party whose version named them, or the writer could already read them in another prefix.

1. **A folder's bytes are served only where they are delivered into it**, to every reader, the person's own sessions on
   a shared peer included. That covers a host's surface, an app slot, a share's `fetch-entities`, and the bridge's
   `get-request`.
2. **A record whose content is not delivered is listed, and has no bytes.** A host shows it as such, never as an empty
   file and never by resolving it from bytes held elsewhere. **It becomes readable when the bytes are delivered**: when
   the writer supplies them, or a merge fetches them from the party that sent the version (H-4).
3. **No rule here limits who may write.** Grant posture stays the deployment's, as §4.2a says, and an app's write
   through a slot is whatever its grant allows. A bare-hash binding, by anyone, produces a record of kind 2.

**This is the general form of two rules already ruled.** `DOMAIN-LOCAL-FILES` (the v1.6 proposal, §3.2) serves a mounted
file only from the handler's own record for the path. `EXTENSION-CONTENT` (the v3.9 proposal, R2) serves a blob only
where a record the handler wrote or validated references it. F-6 is the same rule for a folder with no handler in front
of it, and §8.6a is the same rule for any prefix under version control.

### F-7 — each attachment is bound to the folder's prefix

**Each attachment is owned by its own document.** This convention fixes only the relation: each attachment is bound to a
prefix at or under `files/{id}/`, and survives anything F-1 allows to happen to the folder.

| attachment | how it binds | what the hub requires of it |
|---|---|---|
| ⛔ **mount — withdrawn by Amendment 19; do not build this row** | ~~`DOMAIN-LOCAL-FILES` root mapping, with the folder's prefix as its tree prefix~~ | A folder has zero, one or several mounts, including two on one host. **The mount's name is local**: the folder that travels is identified by its id and labelled by its record, never by a directory's basename. Disk observations stay in the bridge (F-2). **A mount is a backing behind the hub, never a road between peers**: the folder travels by its share, and a peer whose folder is backed by a disk and one whose folder is held in its own store meet at the hub identically, because neither one's backing is on the wire |
| **share** | `EXTENSION-REVISION` on the folder's prefix, kept current by `pull` (F-11). Each side keeps its own copy in its own tree and pulls from the other. A direction is a grant, so a two-way share is **two grants**, one each way. What the grant carries, versions included, is F-12 | **Records travel through `pull`; bytes are a second leg, by hash** (F-14). The holder serves them through `fetch-entities` under the versions grant, which serves what is delivered into the prefix (H-3), or `system/content` `get` under the read grant. **A mounted root under versioning retains its chunks** (the v1.6 proposal, §2.2), so a shared mounted folder takes the same road |
| **app slot** | `APP-CONVENTION-APPLICATION` §6.2: a `grant-entry` whose `resources` is the folder's prefix. §6.4: the same, for one run | The app addresses `{slot}:/{relative path}` and never learns the id or the label |
| **versions** | `system/revision/config` with `prefix` = the folder's prefix and `auto_version: true` | Every version's delivered bytes are retained with it (H-1). A shared folder has versions on each side, because the share rides them |
| **publication** | an explicit act, per §4.2a. Never a side effect of a write | — |

⚠ **The two people a share involves are not the same case.**
- **Between two of one person's devices**, both sides are the person. The folder keeps its id (F-1) and both sides pull.
- **With another person**, the other side is a counterpart. **Accepting the share is the person's act of placing it**:
  the receiving host creates a new folder with a new id (F-1), records the share as that folder's attachment, and pulls
  into it. So it is not an import in §4.2a's sense. The folder is the boundary that keeps *this arrived* distinguishable
  from *I made this*, and each version's origin is on its remote pointer (`EXTENSION-REVISION` §3.1). The counterpart's
  copy is in **their** `files/`, and each person owns their own.

### F-8 — a reader checks the type before decoding `[MUST]`

**A reader decoding an entity bound under `files/` MUST check its type tag first**, and MUST treat an entity of another
type as *not a record of this convention*, never as an empty or zero-valued one. A share can deliver any entity to a path.
A decoder that fits whatever fields happen to align reads one record as another without failing. This was measured: a
document record decoded cleanly as a file record and reported the right size. **A zero-valued record is not the absence
of a record.**

**And one row that does not decode costs that row, never the listing `[MUST]`.** A reader listing a folder that meets a
record it cannot decode shows the rest and reports that one, as unreadable. **[MUST NOT]** It shows the folder as empty
or fails the whole listing: a person cannot tell an empty folder from a folder whose listing failed.

### F-9 — `imports/` and the shared peer, as they stand

`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a stands unchanged. An imported subgraph lands under `imports/{stamp}/`, never
directly in `files/`, and **placing it into a folder is the person's act**. On a shared peer the whole domain nests under
`storage/{identity}/files/`, and every rule here reads with that prefix.

**A file the person adds from this device is placed, not imported.** Opening a disk file and saving it into a folder,
dropping a disk file onto a folder, or an app's *save* that the person directed into a folder, are each the person's act of
placing it. The file record is written in the folder directly, as any write is. `imports/` is for a subgraph that arrived
from elsewhere and has not been placed: what the glossary means by *not anything the person made*.

### F-10 — what a surface pins, and what it is free on

**The test:** *would two conformant hosts disagree **observably**: across a peer boundary, across one person's two devices,
or in a sentence one party's surface says about another party?* If yes, this convention pins it. If the difference is
visible only inside one host's own surface, it is the host's.

| **pinned** | **the host's** |
|---|---|
| the paths, the three records, the id rule, F-2 to F-6 | the window, the layout, places and lenses over the one tree, icons, sort order |
| what a refusal means. **A write refused is not a delete**, and an unreadable disk is not an empty one (the `DOMAIN-LOCAL-FILES` v1.6 proposal, §8) | how much is automatic and how much is asked, and when consent is asked (at grant or at first use) · which file bytes a device keeps, and its default (F-14) |
| what a grant reaches: the folder grant is the byte grant · the merge rule (F-13) · whether a file is *kept here*, said truly (F-14) | which folders exist by default, and what they are labelled |
| **a sentence about another party**, which MUST be true of that party: *not available to you on this peer*, never *not installed*, from an absence; never *private* for a file whose blob a broad grant or a publication reaches (§4.2a) | wording that makes no claim about anyone |
| the security floors: F-6, `EXTENSION-REVISION` §8.6a, §4.2a's privacy MUSTs | whether to expose versions as *track changes*, as a repository to manage, or not at all |

### F-11 — a folder is kept current by `pull`, never by a content mirror `[MUST]`

**Keeping a folder the same on two peers is `EXTENSION-REVISION` `pull` on the folder's prefix**: `fetch`, then
`fetch-entities`, then `merge` (§4.4.8). It runs on demand, or standing, by a subscription on the other side's head
(§6.3). **What `pull` converges is the folder's records**: which files exist, at which paths, naming which content
hashes. A file's bytes are reached by hash, and fetching them is a second leg (F-14).

**[MUST] A host reaches `pull` as one dispatchable operation.** `EXTENSION-REVISION` §4.2 classes it *convenience*,
which means an implementation holding the content store can compose it. It does not mean a host can assemble it from
`fetch`, `fetch-entities` and `merge` over dispatch: between the two fetches, `pull` ingests the fetched entities into
the local store and walks the version's trie for what is still missing, and both need the store. A host whose kernel
does not offer `pull` cannot keep F-11, and MUST NOT write its own convergence walk in its place. That holds between two of the person's devices and between two people (F-7). Everything a person expects of a
synced folder comes with that one road:

- **Edits** arrive as versions, and *same head hash* means *same files* (§7.2).
- **A delete is a version.** The deleting side's version binds the path to the canonical deletion marker
  (`ENTITY-NATIVE-TYPE-SYSTEM` §4.9). Mere absence is not deletion (§4.4.4). The receiving `merge` applies the marker as
  an unbind, so the file is gone on the other side too. **Every version binds it**, one made by an explicit `commit` and
  one made by the versions attachment alike (`EXTENSION-REVISION` §6.1). A version whose trie merely lacks the path
  is absence, and the receiving `merge` keeps its own copy and reports success. `FILES-DELETE-TRAVELS` is run on both
  roads for that reason.
- **Delete against edit** is the folder's `deletion_resolution` (§2.3, carried as F-13 says). The default,
  `preserve-on-conflict`, keeps the edit.
- **A deleted file is recoverable** from every retained version before the delete, and a retained version keeps every
  byte it names (H-1).
- **Edit against edit** is the folder's merge strategy (§2.3, F-13). The default, `keep-both`, keeps both files.

**[MUST NOT]** A host keeps a folder current by either of two other roads:

1. **A content mirror** — `fetch-diff` then `tree:merge` (§4.4.19). `EXTENSION-TREE` §5.4 makes a merge additive, so a
   file deleted on one side stays on the other. A delete is the one change a person most needs to travel, and it never
   does.
2. **Copying a disk bridge's records between peers.** The bridge's records describe what one device observed (F-2): a
   root-relative path, a modification time, a guessed media type. So the same bytes are a different record on every
   peer that holds them, and two peers cannot agree on one record of a file. It also holds every file twice. *The
   obstruction is the record, not the backing*: `DOMAIN-LOCAL-FILES` is a handler contract, and a mount stays legal as
   an attachment (F-7).

**A content mirror is still a legitimate read-only view** of another party's files. **[MUST NOT]** A host presents one
as a share or as a folder that is kept current. The sentence a surface says about it is about another party (F-10):
*a copy, as of when it was taken*.

**Not ruled here:** a folder that is auto-versioned by its own writes and kept current from another peer at once.
`revision:merge`'s own tree writes would then be versioned on top of the other side's. That is the REVISION 3.17 draft's
open question (its §3a.3), and it is Q7 below. **It is the case a person's two devices are in**, so it is decided by two
hosts running `FILES-DELETE-TRAVELS` and `FILES-EDIT-APART` against each other, before it is worded.

### F-12 — versions travel only with the versions grant `[MUST]`

**A share grants what its policy entries grant.** Reading a folder is `system/tree` `get` — on a path, or on the prefix as a listing (`ENTITY-CORE-PROTOCOL` §6.3) — and
`system/content` `get` over the folder's prefix; watching it is `system/subscription` `subscribe` / `unsubscribe` over
the same prefix. A watch discloses *when* something changed and nothing a reader could not already read, so a read
grant includes it.

**Following the versions of a folder is a separate grant, the versions grant:** `system/revision` `fetch` and
`fetch-entities` on the prefix. It discloses every retained version, including files the person deleted, as far back
as the granter's retention goes (H-1). **Fetched versions cannot be recalled.** So:

⚠ **The versions grant is `EXTENSION-REVISION`'s, and only that.** `EXTENSION-HISTORY` is a separate extension, an audit
of who changed what, installable without versioning and without being part of any share. A host that offers it to
another party grants it separately, and that grant is not this rule's.

- **[MUST]** Between two of the person's devices, the versions grant is part of the share. Keeping a folder the same is
  following its versions (F-11), and S4 and S5 need it.
- **[MUST]** With another person, the versions grant is part of a share **only by the person's act**, and the sentence in
  front of them names past versions and deleted files and says that versions, once fetched, stay fetched.
- **[MUST]** The choice is **expressed at the wire**: on the share record (`APP-CONVENTION-SHARE`) and as the
  capability policy entries derived from it (`ENTITY-CORE-PROTOCOL` §6.2 `configure`). One act of the person is one
  record, from which the entries are derived. A host's private flag is not an expression of it, because another
  peer cannot read it.
- ⭐ **[MUST] Letting another person keep a folder in sync both ways is letting their changes into the folder.** Two-way
  sync is each side pulling the other (F-11), so a reader that publishes its copy back, and is followed, writes into
  the person's folder through the person's own pull. No share carries a write grant. The authority is the person's choice to
  follow the copy back. The sentence in front of the person says that their changes come back. **[MUST]** A host
  follows a copy back only when the copy names a folder of the person's own, and the person's own records show that
  folder shared with that reader with the versions grant (`APP-CONVENTION-SHARE`'s `copy_of`, an amendment owed). A
  claim to be a copy of a folder the person never shared that way is ignored, and so is a claim naming another folder.
- **A reader without the versions grant has a live view**, not a kept-current folder: it reads the counterpart's
  current files and re-reads on a change. F-11's *content mirror* paragraph applies to it.

⚠ **Not settled here:** whether a reader with tree and content read can reach an old blob by naming its hash. That is
the general rule for every dereference of a caller-named hash, open in
`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`, and F-6 rests on it.

### F-13 — a folder's merge rule is the folder's `[MUST]`

**Two devices that resolve one collision under different rules do not converge.** `EXTENSION-REVISION` §7.2 promises
that two peers merging the same inputs produce the same version, and that promise holds only when they run the same
merge. Its `merge-config` lives in each peer's own namespace (§2.3), so nothing in the substrate makes two devices hold
the same one. A folder on one person's several devices has several writers that must converge, which makes it a
`shared` subject, and a `shared` subject's rule is the subject's, never the reader's
(`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` §6.5). **So the
rule is a field of the folder record**, which already travels with the folder (F-1):

```
app/files/merge-rule := {
  fields: {
    strategy:            {type_ref: "primitive/string"}
                         ; Edit against edit: "three-way" | "keep-both" | "manual" (EXTENSION-REVISION §2.3)
    deletion_resolution: {type_ref: "primitive/string", optional: true}
                         ; Delete against edit: "preserve-on-conflict" | "deletion-wins" | "three-way-fallthrough".
                         ; Absent means "preserve-on-conflict".
  }
}
```

- **[MUST] Absent `merge` means the convention's default**, `keep-both` with `preserve-on-conflict`. *The default is a
  constant of this convention, never a host's setting*: a host that fills an absent rule from its own preference is the
  defect this rule removes. Q6 may change the constant; it stays one value for every host.
- ⭐ **Why `keep-both` is the default (DRAFT 6).** Two devices that edited one file apart each hold a change the person
  made. Every other value either picks one of them or holds the decision on one device:
  - `three-way` cannot merge two file records whose bytes both changed, because `content` and `size` collide. The
    collision becomes a conflict entity, and the path keeps whichever side is first in `deterministic` order, so the
    choice is made by byte order. The conflict entity stays on the peer that merged (`EXTENSION-REVISION` §2.2), and a
    version that looks settled then travels to the other device.
  - `keep-both` keeps both changes as tree content: one at the path, the other beside it (§2.3). The version that
    records it is settled, it travels as what it is, and after one round each device has both files.

  With `preserve-on-conflict` (a delete against an edit keeps the edit, with no conflict entity), **a folder on the
  default rule never holds an open conflict.** A person who wants to be asked sets `manual`. A person who wants
  three-way sets `three-way`.
  - *A file record loses nothing by skipping three-way.* §2.3's `keep-both` keeps both without trying three-way first.
    For a file record that costs nothing: F-3 refuses a write that leaves the bytes as they were, so two sides that both changed a record
    both changed its bytes, which is the case three-way cannot resolve.
  - *A one-way share is not made to diverge by it.* A reader who edits its copy of a folder it does not publish back
    has diverged from the owner by that edit, under every strategy. `keep-both` keeps both files present on that
    reader, where `three-way` would keep one of them, chosen by hash, and hide the other in a conflict entity on the
    reader alone.
- **The kept copy's name is `EXTENSION-REVISION` §2.3's**, made by the merge identically on every device, so it
  converges. **[MUST NOT]** A host renames a kept copy by a write of its own. *Owed:* the form that keeps the file's
  extension, `{stem}.keep-both-{hex8}.{ext}`, is a §2.3 change that every kernel makes. It is scheduled for REVISION
  3.17 and this rule will cite it. Until then a host MAY show a kept copy's original name next to it, as a display
  concern.
- **When each copy was written is the record's `modified_at`** (F-2), where its writer declared one, so a surface can
  say which copy is newer. Whose device each copy came from is not on the record, because identical files are one
  entity (F-2). A host that holds the history attachment MAY show the author of each write.
- **[MUST] A host writes `merge` only by the person's act**, and never writes it to restate the default. An explicit
  default and an absent one are two different records of one folder (F-10).
- **[MUST] The values are the ones above and no others.** *The two fields take different sets*: `keep-both` is a
  `strategy` and never a `deletion_resolution` (§2.3 refuses it there with `400 invalid_strategy`), so a host that
  carries the rule onto the wrong field fails only for a folder with a non-default rule. `source-wins` and `target-wins` are excluded because, under
  the `deterministic` merge order this rule requires, the side that wins is chosen by hash, so a person's edit is
  discarded by byte order. `lww` is excluded because it degrades to a conflict anyway (§2.3). `handler` is excluded
  because it names code at a path on one peer, which another of the person's peers need not have. The `deterministic`
  `deletion_resolution` is excluded for the same reason as `source-wins`.
- **[MUST] A folder's prefix merges with `merge_order: "deterministic"`**, the substrate's default (§2.4).
- ⭐ **[MUST] A merge applies the rule only when both sides carry the same rule.** Before a pull, the host reads the
  counterpart's folder record and compares the two **effective** rules: an absent `merge` is the default, so an absent
  rule and an explicitly written default are equal. **If they are equal**, the host passes that rule on the `pull`
  itself, as its `strategy` and `deletion_resolution` (`EXTENSION-REVISION` §4.4.8, 3.17 H-7). **If they differ**, or
  either side's rule holds a value this host does not know, the host passes `three-way` with `three-way-fallthrough`, so
  that a collision in that merge becomes a conflict entity, a reported and recoverable outcome, and nothing is resolved
  by either rule. Both sides compute the same outcome, so they converge in the same round.
- **[MUST] Both halves are passed on every `pull` of a folder, the default included.** A value passed on the call
  outranks every `merge-config` on the peer for that merge alone and is never stored, so a config written for a
  file type cannot decide a folder's collision, and one folder's rule never governs another merge. **[MUST NOT]** A host
  writes a `merge-config` to carry a folder's rule: a merge config is peer-wide (`EXTENSION-REVISION` §4.4.18), and
  matches paths relative to whichever prefix is merging, so it cannot name one folder.

  *Why the round matters.* A rule changed on one device reaches the other through the same pull that carries the
  colliding change. If each side resolved under its own rule, one would delete the file and the other keep it, and the
  next merge would choose between those two outcomes from whichever common ancestor it found, which is not unique
  (§3.3). Comparing first means the round in which the rule changes resolves nothing by guessing. From the next round
  on, both sides hold the new rule.
- **This is the general `shared`-subject rule in its files form.** Where that proposal says a reader that cannot read
  the rule holds the colliding change and reports it, a folder reader always holds a rule, its own record's. What it may
  lack is agreement, and the conflict entity is its hold.
- ⚠ **A race the substrate leaves open.** A counterpart can change its rule between the host's read and the pull. Then
  that one merge resolves under the rule the host read, and the next round resolves under the agreed one. It costs a
  round and converges. The race-free form is for the merge itself to compare the rule carried by the two heads it
  merges (Q9).

### F-14 — `pull` converges the records; the bytes are a second leg, and which bytes a device keeps is that device's `[MUST]`

**A `pull` carries a folder's records**: which files exist, at which paths, naming which content hashes (F-11). **A
file's bytes are reached by hash, as a second leg**: from a peer that holds them, through `fetch-entities` under the
versions grant (H-3) or `system/content` `get` under the read grant. A `pull` that reports `fast_forward` has made the
folder's shape the same on both sides. It has not put any file's bytes on this device.

- **[MUST NOT] A host reports a `pull`'s success as the folder being on this device.** A sentence that a file is
  available here, or kept here, is a sentence about this device's own content store, and it MUST be true of each file
  it is said of.
- **[MUST] A file whose bytes are not here is not absent.** It is listed, it is not a delete, and nothing is written for
  it. When no peer holding its bytes is reachable, the surface says so: *not available until* the holder *is
  reachable*. Never *missing*, *empty* or *deleted*.
- **When the second leg runs is the device's choice**: every byte at pull time, each file when it is opened, or a
  person's *keep this folder on this device*. **The default is the host's** (F-10). *The test is F-10's.* Two devices
  that keep different bytes of one folder disagree about nothing another party can observe, because the records and
  the head hash are the same.
- ⭐ **[MUST] That choice is recorded off the folder.** A *keep on this device* record is host-local and is never bound
  under the folder's prefix, because anything under the prefix travels to every device. *F-13 and F-14 are one
  principle from two sides*: what every device must agree on is carried by the folder, and what may differ per device
  never is.
- ⚠ **Recovery depends on a holder.** A version keeps every byte it names on the peer that retains it (H-1). A device
  that never fetched a file's bytes recovers a deleted version of it only from a peer that did. A surface that says
  *recoverable* says it of a holder the person can reach.

## §2a Realization — what each rule rests on

**Each row names the operations a host uses to keep the rule, by the section that specifies them.** A rule with no
operation is a rule about a record's shape, and is kept by writing the record correctly. A host that builds a rule
some other way than its row builds a second answer, and two hosts that each did so do not interoperate.

| rule | rests on |
|---|---|
| F-1 folder, record, id | core tree `get` / `put` (`ENTITY-CORE-PROTOCOL` §6.2, §6.3) · which peers are the person's: `EXTENSION-DISCOVERY` §2 (an admission decision, through `decide`) or `EXTENSION-IDENTITY` §4.2 (agent certificates), §11.3 |
| F-2 file record | `EXTENSION-CONTENT` `ingest` (§6.3), `get` (§6.2); blob and chunks §2 · core tree `put` |
| F-3 unchanged bytes | the writer compares content hashes before `put`; no operation |
| F-4 names | the record's shape · the core's path rules (`ENTITY-CORE-PROTOCOL` §1.4) |
| F-5 directories | core tree `get` on a path ending `/`, which returns a listing (`ENTITY-CORE-PROTOCOL` §6.3) |
| F-6 delivered bytes | `EXTENSION-REVISION` §8.6a · the open binding-admission proposal · **at `app/files`: A5-2's admission by the principal that placed the record** |
| F-7 attachments | each attachment's own document: `DOMAIN-LOCAL-FILES` §4 (`read`, `write`, `list`, `delete`, `watch`) for a mount; F-11 and F-12 for a share; `APP-CONVENTION-APPLICATION` §6.2, §6.4 for an app slot; `EXTENSION-REVISION` `config` (§4.4.17) with `auto_version` for versions |
| F-8 type check | the reader checks `type` before decoding; `EXTENSION-TYPE` `validate` where a host validates |
| F-11 kept current | **on demand:** `system/revision:pull` (§4.4.8), which is `fetch` (§4.4.6) → `fetch-entities` (§4.4.7) → `merge` (§4.4.4) · **standing:** `system/subscription:subscribe` (§3.1) on the other side's `system/revision/{H}/head` → `system/inbox:receive` (§3.1) → a `system/continuation:install`ed continuation (§3.1) that runs the pull (`EXTENSION-REVISION` §6.3) · **deletes:** the deletion marker (§4.4.4) · **conflicts:** the folder's rule passed on `pull` as `strategy` and `deletion_resolution` (§4.4.8, 3.17 H-7; F-13); `resolve` (§4.4.5) · **recovery:** `checkout`, `revert` |
| F-12 a share's grants | core `system/capability` `configure` (`ENTITY-CORE-PROTOCOL` §6.2) writing policy entries derived from the share record · read: `system/tree` `get` (a path, or the prefix as a listing); `app/files` `get-request` on the prefix (A5-1) · watch: `system/subscription` `subscribe`, `unsubscribe`, and the follower's grant back to the granter to deliver (`system/inbox:receive`) · versions: `system/revision` `fetch`, `fetch-entities` |
| F-13 the merge rule | the folder record, read with core tree `get` on the own and the counterpart's `.folder` · `EXTENSION-REVISION` `pull` (§4.4.8) carrying the agreed rule as `strategy` and `deletion_resolution` (3.17 H-7), never `merge-config` · `merge_order` `deterministic`, the default (§2.4) · `resolve` (§4.4.5) for a conflict entity |
| F-14 the second leg | **`app/files` `get-request` (`EXTENSION-CONTENT` §4.1, §4.2, §4.4), resource = the file's path, under the read grant on that path; admitted by core `-L`'s *Readable* anchored at that path (A5-1)** · `EXTENSION-REVISION` `fetch-entities` (§4.4.7) under H-3, for versions · the content store's own presence, for *kept here* |
| admitting a device or a person before any share | `EXTENSION-DISCOVERY` §2: a `system/discovery/decision` whose grant names a core capability grant |

## §3 The glossary — one set of words for every host

| word | means | is not |
|---|---|---|
| **file** | a file record at a path in a folder | a disk file (that is the bridge's), and not an app's projection of a file (`{slot}:/path` and a version) |
| **folder** | `files/{id}/`, with its label | a root mapping, a directory on a disk, or a *place* in a window |
| **directory** | a path inside a folder that has paths below it, or an empty-directory record | a folder: nothing attaches to a directory by identity |
| **mount** | a folder bound to a host directory | an **app slot**. ⚠ `APP-CONVENTION-APPLICATION`'s key `slots` declares app slots; in this glossary *mount* unqualified is always the disk binding, never a descriptor a compute host loads |
| **this device** | the disk of the machine in front of the person | the person's files that happen to be stored on this machine. A surface that says *this device* for a place in the tree tells the person their files are on a disk they can take away |
| **device** | a person's word for one of their own peers (*my laptop*) | a host's facts about the machine it runs on |
| **workspace** | an app's own storage, outside the entity system (`APP-CONVENTION-APPLICATION` R17) | anything under `files/`. **Never a word for a folder** |
| **share** | a folder kept current with another peer, in a direction (F-11) | a publication (which has no audience), and a content mirror (which receives no delete) |
| **app slot** | a standing grant of one folder to one app | a path the app chose |
| **versions** | the kept states of a folder, with their bytes (`EXTENSION-REVISION`) | a backup, which is a copy on another device; and not `EXTENSION-HISTORY`'s audit of who changed what |
| **kept here** | a file whose bytes are in this device's own store (F-14) | *synced*: a pulled folder is synced and may keep none of its bytes here |
| **import** | a subgraph staged under `imports/` until placed | anything the person made |
| **kept copy** | the second file a `keep-both` merge binds beside the first, named by `EXTENSION-REVISION` §2.3 (F-13) | a conflict entity, and a duplicate the person chose to make: it is an ordinary file from then on, and travels like one |
| **place** | a host's view over the tree (*Saves*, *Offered*; the place showing the person's folders is named by the host) | a container: a place shows records; it holds none |

**Two words to keep off a surface.** *Sync folder* names either a mount or a share depending on who says it, so say which
one. (*Kept on your other devices* is a share between the person's own devices, F-11.) *Delete*, for a person's data, means unbind: copies another party received are theirs (`APP-CONVENTION-FEED` §7.5).

## §4 The six configurations — the test that the split is right

These are the configurations a person means and could not say before the split. Each is built from F-1 and F-7 alone.

| configuration | what it means to a person | built from |
|---|---|---|
| folder, no attachment | notes kept in the system, no disk anywhere | F-1 |
| folder + one mount | *keep this directory in my files* | F-1 + mount |
| folder + mount + share | today's shared folder | + share |
| folder + share, **no mount** | two of my devices hold a folder neither puts on a disk | F-1 + share; bytes by the second leg (F-14, H-3) |
| folder + **two** mounts | one folder at two places on one host | two root mappings, one prefix; the mount name is local |
| folder + app slot | an app works in a folder it cannot name | F-1 + app slot |

**The fourth row needs no `get-request`.** Its bytes are in the holder's content store, so `fetch-entities` under H-3
serves them, as the second leg (F-14).
Only a **mounted** folder's index-not-copy bytes need the bridge's per-path read.

## §5 What changes in other documents

### 5.1 `DOMAIN-LOCAL-FILES` (the v1.6 proposal, DRAFT 4 §11a)

**The bridge binds `app/files/file` records** at a mount's paths. It keeps everything that is about the disk: root
mapping, watcher, reverse write, reconcile, `get-request`, and the record of disk state. The record of disk state is
host-local and is where a disk's modification time, root-relative path and name form live (F-2, F-4). `local/files/file`
retires as a bound record. The bridge's operation shapes (`directory`, `directory/entry`, `deleted`, `write-request`,
`watch-request`) stay its own, since they are responses and requests, not the person's records. **The vocabulary has a non-bridge
home, and the bridge depends on it.** The `files/` convention is the home; the bridge is the edge.

**§7.3's sync grants narrow to what a share uses.** Today they give a syncing peer `system/tree` `put` on the shared
prefix. A share rides `EXTENSION-REVISION`, where each side's own peer writes its own tree when it merges, so the
counterpart needs `fetch` and `fetch-entities` on the prefix, and not `put`. Least authority drops it. This is not the
security rule, which is F-6 and holds whatever is granted. `fetch` takes a `remote_prefix`, so the sender's folder prefix
is pulled into the receiver's.

### 5.2 `APP-CONVENTION-APPLICATION` (its DRAFT 5)

§6.2 and §6.4 say that the folder a slot is bound to is a folder of this convention, and that the grant's `resources` is
its prefix. **The manifest key is `slots`** (`APP-CONVENTION-APPLICATION` Amendment 5), which agrees with the noun §3 of
this document names.

> **Withdrawn, and the withdrawal is the lesson.** This section read *"the manifest key `mounts` stands: it is wire
> surface that hosts and publishers are adopting."* **Measured 2026-11-28: zero declarers, in both the publishing seat
> and the host that built the request surface.** The sentence was a build-state claim, it was plausible, nothing
> contradicted it — and it was the only argument for keeping a key that three separate passages had to disclaim. A
> build-state claim inside a normative document is re-read as a rule and outlives its truth; this one nearly bought a
> permanent name.

### 5.3 `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a

Three sentences:
- *The structure of `files/` — folders, records, and what attaches to them — is `APP-CONVENTION-FILES`.*
- *Accepting a share from another person places it, as a new folder, so it is not an import* (F-7).
- The *who can read the bytes* paragraph gains the version-controlled road, as `EXTENSION-REVISION` 3.17 states it
  (§8.6a). The same grant table decides it.

## §6 What a check set must drive — requirements, not vectors

| id | requirement | mode |
|---|---|---|
| `FILES-FOLDER-ID` | a relabel changes only `files/{id}/.folder`; every path under the folder, and every attachment, is unchanged | one host |
| `FILES-TWO-SAME-LABEL` | two folders created apart with one label are two folders after a share joins them | two peers |
| `FILES-RECORD-PORTABLE` | one file synced to a second device, then mounted on both, has **one entity hash** on both | two peers, one with a mount |
| `FILES-NO-BOUNCE` | a reverse write to a mount produces no tree write back from that mount | one bridge peer. **The falsifier for F-3** |
| `FILES-ONE-NAME` | a name written decomposed is bound composed on every host; a file created on a disk that decomposes names arrives at the other device under the name it was given; two disk names that compose to one are reported as a conflict | two peers, one decomposing disk |
| `FILES-BARE-HASH` ⛔ | a party binds, in a folder it may write, a record naming the hash of a file the peer holds in another folder that party cannot read. The record is listed as having no bytes, and no road (a host read, an app slot, `fetch-entities`) serves that file's bytes through the folder | one host, and two peers for the share road. **The falsifier for F-6** |
| `FILES-FOREIGN-ID` | a folder shared by another person under an id equal to one of the recipient's folders arrives as a new folder with a new id, and the existing folder is unchanged | two peers |
| `FILES-LABEL-TRAVELS` | a relabel on one of the person's devices is the label on the other after a pull | two peers |
| `FILES-TYPE-CHECK` | an entity of another type at a file path is reported as not a file record, never listed with a size | one host |
| `FILES-DELETE-TRAVELS` | a file deleted in a folder on one of the person's devices is unbound on the other after a `pull`, and its bytes are readable from the version before the delete on both. Run twice: the deleting side versioned by an explicit `commit`, and by the versions attachment | two peers, each road. **The falsifier for F-11** |
| `FILES-SHARE-NO-VERSIONS` ⛔ | a person shares a folder read-only with another person and does not grant versions: the reader lists, reads and watches what the folder holds now; its `system/revision:fetch` and `fetch-entities` on the prefix are refused; a file deleted before the share is unreachable through every road. With the versions grant, the same fetch succeeds | two peers. **The falsifier for F-12** |
| `FILES-NAME-FLOOR` | a file whose name has a space, and one whose name has a character another domain's floor refuses but `ENTITY-CORE-PROTOCOL` §1.4 admits, travel between two hosts and are held by both | two peers. **The falsifier for F-4's floor** |
| `FILES-EDIT-APART` | one device edits a file and the other deletes it while apart; after both pull, the edit survives under the default `deletion_resolution`, and both devices have one head hash | two independent hosts. *(DRAFT 5 asked for hosts whose local defaults differ; F-13 takes the decision away from local defaults, so that property no longer selects anything)* |
| `FILES-RULE-OUTRANKS-CONFIG` | a peer holds a `merge-config` of `strategy: manual` on `*.md`. **Both sides change the same `.md` record in different fields** (a `media_type` against a `modified_at`; two byte edits collide on `content` and resolve under no rule). Pulled with the folder's rule, the collision resolves under that rule, with no conflict entity at the path (under `three-way` the merged record carries both changes; under the default `keep-both`, both records are bound), and no `merge-config` is written. **The same collision pulled with no rule passed resolves under the peer's config**, a conflict at the path. A strategy is consulted only where both sides changed a path, so a one-sided edit merges cleanly with or without the rule and discriminates nothing | one host, three arms; the third is what makes the second evidence. **The falsifier for F-13's per-call road** |
| `FILES-KEEP-BOTH` | on the default rule, two devices each change one file while out of touch; after both pull, each has the file and its kept copy, with the same two content hashes, no conflict entity on either, and one head hash after one round | two independent hosts. **The falsifier for F-13's default** |
| `FILES-RULE-TRAVELS` | the person sets `deletion-wins` on one device; after a pull, a delete-against-edit collision resolves as a delete on both, and both have one head hash | two independent hosts. **The falsifier for F-13** |
| `FILES-RULE-IN-FLUX` | one device changes the rule while a collision with the other is pending; after both pull, the collision is a conflict entity on both, and both have one head hash | two independent hosts |
| `FILES-BYTES-ELSEWHERE` | a pulled folder whose bytes are not kept on the follower, with the holder unreachable: each file is listed, said to be unavailable until the holder is reachable, and never said to be missing or deleted; once fetched, it opens with the holder unreachable | two peers. **The falsifier for F-14** |
| `FILES-DOT-FOLDER-DEPTH` | a file named `.folder` in a directory inside a folder is stored and travels; one at the folder's top is refused | two independent hosts |

## §7 Open — each with the question that decides it

| | open | decided by |
|---|---|---|
| ~~**Q1**~~ | ~~A display name that is not a legal path segment~~ | **Answered by one host: none does**, once the floor is the core's path rules and not a stricter one borrowed from another domain. Worded in F-4. A second host's run makes it a fact of the tier |
| ~~**Q2**~~ | ~~An executable bit for a source tree~~ | ⛔ **Re-answered by Amendment 14 (A14-4): a person's file carries the flag.** *Superseded:* answered by `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §7 (2026-12-04): a person's file carries no executable bit. A folder becomes a software tree only through that proposal's §3 — from a fresh stat where the folder is mounted and the file system probed, else from the parent tree. **Owed here, by the disk bridge: a write into a mounted file keeps its mode, including a write that replaces the file**; and links are found by walking the mount |
| ~~**Q10**~~ | **Closed by Amendment 14 (A14-4): a person's folder IS a file bundle.** ~~May a person's folder hold a software tree directly?~~ *(Received from `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`, its O4)* | a folder a person builds from in place |
| **Q3** | Whether a directory record survives its last file being removed | do two hosts disagree observably about an empty directory after a share? That is check `FILES-RECORD-PORTABLE`'s shape, applied to directories |
| **Q4** | The folder id's form beyond its floor | does anything parse it? F-1 says nothing may |
| **Q5** | Whether a share's direction belongs in a record of this convention or only in the grants | can a person's second device show *this folder is shared with X* from the grants alone? |
| ~~**Q6**~~ | Whether *keep both* is the default when two devices edit one file apart | **ruled in DRAFT 6: yes** (F-13). `FILES-KEEP-BOTH` is the measurement that confirms it converges between two hosts. The extension-keeping name is owed in REVISION 3.17 |
| **Q7** | A folder auto-versioned by its own writes and kept current from another peer at once (F-11) | `FILES-DELETE-TRAVELS` and `FILES-EDIT-APART`, run between two hosts with auto-version on: one version or two per merge, and one head hash or a fork? **One-sided `FILES-DELETE-TRAVELS` converges on one kernel. On another, the follower's apply minted one auto-version per bound path on top of the fetched head, so the next pull was a three-way merge.** The count of follower versions per pull is the measurement that decides it. **`FILES-EDIT-APART` is run at one kernel (11-12): +2 versions per pull on both sides at 5 and at 13 bound paths, flat in folder size, one head hash after one round.** The per-path minting seen on the other kernel is a REVISION defect in the text, not a FILES question: under auto-version a merge's intermediates assert deletions of paths it is still applying (A-153, filed against REVISION §4.4.4 and §6.1). Q7 stays open until two kernels are measured after that fix; a host may hold auto-version off around `pull` meanwhile |
| ~~**Q8**~~ | ~~Where a folder's merge rule lives, so every device applies the same one~~ | **Ruled in F-13**, from the authority axis: on the folder record, applied only when both sides carry the same rule. `FILES-RULE-TRAVELS` and `FILES-RULE-IN-FLUX` falsify it |
| **Q9** | Whether `merge` should compare the rule carried by the two heads it merges, closing F-13's race | an `EXTENSION-REVISION` question: is a merge rule carried inside the versioned prefix a general need, beyond files? |

## §8 What builds against this draft

- **A host with no disk** (a browser host): the three records, F-1 to F-6 and F-8, versions on the files prefix, the
  merge rule on the record (F-13) and the second leg (F-14). A
  host that already plans a place for the person's folders as the root and a Files window with folders is building this document; it needs
  only the type tags and the delivery rule.
- **A host with a disk** (a desktop host): the same records, plus the mount through the `DOMAIN-LOCAL-FILES` v1.6
  proposal (DRAFT 4 §11a), and a share record that references a folder by prefix rather than carrying a host directory. A
  provisional folder type with an `id` field becomes `app/files/folder` at `.folder`, without the field.
- **App publishers**: nothing. An app sees a slot and a path.
- **The reference implementations**: nothing in this document. H-3 and H-4 are REVISION's, and the bridge's record
  change is the `DOMAIN-LOCAL-FILES` v1.6 proposal's (DRAFT 4).

## §9 What changed from DRAFT 5

- **F-13: the default is `keep-both` with `preserve-on-conflict`** (Q6, closed). The reasons, a file record's
  three-way, the one-way share, the kept copy's name (owed in REVISION 3.17) and when each copy was written are in F-13.
- **F-11:** edit against edit names the default.
- **F-12:** two-way sync with another person is letting their changes in, said to the person, and followed back only on
  the person's own records (A-143's `copy_of`).
- **§6:** `FILES-KEEP-BOTH`, new. `FILES-RULE-OUTRANKS-CONFIG`'s second arm holds under either resolving rule.
- **§7:** Q6 closed.

## Amendment 20 to DRAFT 6 (2026-12-19): `.conflicts` is reserved as `.merge-rule` is, and a folder's rule is read from the merge's own state

**Origin.** `EXTENSION-REVISION` 4.0, folded today from
`PROPOSAL-EACH-FILE-IS-DECIDED-BY-ITS-OWN-WRITES-A-SYNC-MERGE-DECIDES-NOTHING-AND-A-CONFLICT-TRAVELS-IN-THE-VERSION`.
It records an open conflict inside the prefix, at `.conflicts/{path}` (§2.2), and reads the rule record from the
merge's own state at `.merge-rule` (§2.3a), never from a merge base. REVISION §2.2 already says that a convention that
projects the prefix as files lists no binding at `.conflicts` and refuses a file of that name at the top level. This
amendment says it in this convention, where a host builds it.

### A20-1 — the rule `[MUST]`

- **`.conflicts` is reserved at the folder's top level, with every path below it**, as A16-1 reserves `.merge-rule`. A
  person's file or directory of that name there is refused, and the disk bridge reports a disk entry of that name at a
  mount's root as it reports `.folder`, and never binds it. `notes/.conflicts` is an ordinary file.
- **A16-1's *"A merge reads it from the merge base"* now reads *"going in reads it from its own state at `.merge-rule`"***
  (REVISION §2.3a). The folder still binds the rule in its first version, so the rule is in every version a device
  holds.
- **F-13's reason for `keep-both` changes and the choice stands.** A conflict no longer stays on the peer that merged:
  every device holding the version shows it, under any rule. `keep-both` stays the default because a person sees both
  copies as files and closes the conflict by deleting one, and the latest save keeps the name (A17-1's order).
- **What a host shows a person** is the folder's state: a kept copy is a file, and `.conflicts/` is not listed as part of
  the folder. A host that offers a resolve action calls REVISION `resolve` (§4.4.5), or deletes the copy the person
  chose.

### A20-2 — conformance

**FILES-CONFLICTS-RESERVED-1** (REVISION's `REV-CONFLICTS-RESERVED`): a person's file named `.conflicts` at the folder's
top is refused; at `notes/.conflicts` it is stored. **FILES-CONFLICT-ON-EVERY-DEVICE-1:** one file edited on two
devices while out of touch, then each pulls the other and a third pulls either: all three show the same kept copy, and
deleting it on any one closes the conflict on all three after their next pull.

**Realization.** A20-1 rests on REVISION 4.0 §2.2 (the record, the unit, the display) and §2.3a (the rule from the
state), and on the disk bridge's reserved-name rule for `.folder`. **No new operation, no new field.**

## Amendment 19 to DRAFT 6 (2026-12-13): F-7's mount row is withdrawn — a folder is never a root

*The filesystem and the person's files are two different extensions. Each takes its own changes in and out, and
linking them is a sync set up under the grants between them.
`PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED`
Amendment 4 (§15) is the extension's half.*

### A19-1 — what is withdrawn `[MUST]`

- **F-7's mount row.** A folder's prefix is never a root's tree prefix. `EXTENSION-HOST-FILESYSTEM` places every root at
  `host/filesystem/{root}/` and nowhere else (that proposal's §15.1). The filesystem extension never binds under
  `files/`.
- **"A folder has zero, one or several mounts, including two on one host."** It becomes this: a folder may be linked to
  zero, one or several roots, on one host or several. Each root is its own root, so none overlaps another.

What the row said about a backing still holds of a linked root. **It is never a road between peers.** The folder
travels by its share. Disk observations stay in the bridge (F-2). The root's name is local.

### A19-2 — what a link is, and what is open `[direction]`

**A disk directory is linked to a folder by keeping the root's prefix and the folder's prefix the same,** in both
directions, by tree writes under grants that cover both. An entry under both is one blob bound twice.

**What keeps them the same is open:** `EXTENSION-REVISION`, a subscription kept standing, or `DATA-EXCHANGE`. Its cost
under many file changes decides it (the HOST-FILESYSTEM proposal §15.3). **Open with it:**

- where the disk's time reaches the folder's declaration (A14-2, A14-7);
- what §2a's realization row for the mount becomes.

### A19-3 — what the hosts change

- **A host that binds a disk root at a folder's prefix** (a `local/files` root whose `prefix` is `files/{id}/`) **is on
  the withdrawn row.** It keeps working where it runs today. It is not extended, and it is not moved to
  `host/filesystem`, which has no such field. It is replaced when A19-2's mechanism is chosen.
- **No host adds a field that places a root at a folder.**

## Amendment 18 to DRAFT 6 (2026-12-12): a displaced version's bytes are read through the folder, at that version, and the handler's own proof is the delivery record

**Origin.** One application host's two-browser leg (its `B-371`). Both members merge one pair of heads at once, both
bind the same side, and the other side is **displaced at both**. The person whose side holds the path asks for the
other side's bytes to compare or keep both, and every road answers *not held*. `get-request` serves the record bound
**now** (A5-1). `fetch-entities` serves trie members, never the blob a record names. H-3, which A5-1 and F-14 pointed
to, has no record behind its *delivered* (the kept-version proposal's §3i was withdrawn by A10-5). The host's reading
`A-11i-1` asks what would record delivery so a kernel could read it.

**The ladder, walked** (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0).
- *Step 1:* no extension operation serves the bytes a record names in a past version. `EXTENSION-REVISION` §4.4.7
  serves trie members, and H-3 is unlanded.
- *Step 2:* `EXTENSION-CONTENT` §4.1–§4.2. A handler serves the content it manages through `get-request`, and §4.4
  step 1 judges the record at the request's resource. A5-1 uses this for the head, and a folder's history is content
  the same handler manages.
- *Step 3:* who may read a past version is already decided. F-12 puts it behind the versions grant, because it
  discloses deleted files.

**The hole is one operation name**, so that a grant can say which of the two disclosures it gives. Designed here: the
name, its input, and the grant row. **The kernel gets nothing new.**

### A18-1 — the version road `[MUST]`

> **`app/files`, operation `get-version-request`.** The input type is `app/files/get-version-request`:
> `{version: system/hash, blob_hash: system/hash, hashes: [* system/hash]}`. The output is
> `system/content/content-response`. **The resource is the file's path**, `files/{id}/…`, and dispatch checks the
> caller's grant on that path before the body runs. The body serves only what the record at that path **in `version`**
> says:
>
> 1. **`version` is not a version of this folder's history** (`EXTENSION-REVISION` §3.1): every requested hash is
>    answered as not held.
> 2. **No file entry is bound at the path in `version`'s tree, or its `content` is not `blob_hash`, or a requested hash
>    is neither that blob nor one of its chunks:** that hash is answered **exactly as a hash not held**, as A5-1 item 2
>    answers it.
> 3. **Otherwise** the blob and the requested chunks are judged by A5-2 against **that** record, and served as `found`
>    where A5-2 admits them.
>
> An input of another type, or one without `version` or `blob_hash`, is `400 invalid_params`, as A12-1 says.

**A displaced side is always a version of the folder's history.** It is a parent of the merge that displaced it.

### A18-2 — who may call it `[MUST]`

**A share that carries the versions grant (F-12, A4-1) grants `app/files` `get-version-request` on `files/{id}/*`,
beside `fetch` and `fetch-entities`. A share without the versions grant does not.** A past version's bytes include
files the person deleted, which is exactly the disclosure F-12 puts behind the person's act. Between the person's own
devices the versions grant is part of the share (F-12), so the version road is too.

### A18-3 — what records the delivery: the handler's own proof, never a kernel record (`A-11i-1`)

**Nothing new in the kernel.** `EXTENSION-CONTENT` §4.4 makes step 1's outcome conformance and its method the
implementation's: *"What step 1 verifies is Conformance; how … is implementation-defined."* A5-2 already lets a host
admit by its own record of what it placed. That record is the handler's. It is host-local, and nothing reads it but
the handler, so it never has to be kernel-readable.

- **[MUST] A host that admits by its own record keys it by the record it placed, not by the path alone**, so that it
  answers for a record in any version. Keying by the file entry's content hash is enough. *Read 2026-12-15 with REPOS Amendment 10 (13g.1): enough only where the handler serves one person's folders. A host serving several people's folders through one `app/files` keys it by (the folder's prefix, the record), or one person's collaborator names another's private bytes.* A ledger keyed by path answers
  only for whatever is bound there now.
- **What the record holds.** A file entry whose bytes this handler admitted: the person's own write, which supplied
  them, or bytes it fetched and verified by hash from the member whose version named them, through that member's
  `get-request`.
- **A5-2's single-person relaxation applies unchanged.** Where no grant the host writes allows a write under
  `files/`, every record in every version was placed by the person.

### A18-4 — one rule, two rows (`A-12a-3`)

Who may read the bytes a record names is one question everywhere. **Who wrote the record at this path, and does the
serving handler hold proof of it?** That is `EXTENSION-CONTENT` §4.4 step 1.

| record at the path | who binds it | step 1's proof |
|---|---|---|
| a feed entry (`APP-CONVENTION-FEED`) | its author only, under `/{author}/app/feed/` | the record itself, while no grant the host writes lets another party write there |
| a file in a person's folder, at any version | the person's own writes, and the records their pull brings in from a copy they follow back (F-12) | the handler's own proof (A5-2, A18-3) |

### A18-5 — what is amended

- **A5-1**'s *"A version the folder has moved past is not served through the path. That is the versions grant's, through
  `fetch-entities` (F-14, H-3)"* reads: *"A version the folder has moved past is not served by `get-request`. It is
  served by `get-version-request` (A18-1), under the versions grant."*
- **F-14**'s *"through `fetch-entities` under the versions grant (H-3) or `system/content` `get` under the read grant"*
  reads: *"through this convention's handler: `get-request` for what the folder holds now (A5-1), and
  `get-version-request` for a past version (A18-1)"*.
- **§2a**: F-6's row reads *"at `app/files`: A5-2's admission by the principal that placed the record, and A18-3's
  proof for a past version"*. F-12's versions entry gains *"`app/files` `get-version-request` (A18-2)"*. F-14's row
  replaces *"`EXTENSION-REVISION` `fetch-entities` (§4.4.7) under H-3, for versions"* with *"`app/files`
  `get-version-request` (A18-1), for versions"*.
- **F-6**'s ⚠ no longer names §8.6a as its mechanism. At the handler, F-6 is A5-2 and A18-3.

### A18-6 — §6 gains three requirements

| id | requirement | mode |
|---|---|---|
| `FILES-DISPLACED-READ` | two members merge one pair of heads at once, and both bind the same side. The member whose side holds the path reads the other side's bytes through `get-version-request` at the member that wrote them, and *compare* and *keep both* complete | two peers. **The falsifier for A18-1** |
| `FILES-VERSION-NEEDS-THE-VERSIONS-GRANT` | a share without the versions grant: `get-version-request` is `403` at dispatch. With it, served | two peers. **The falsifier for A18-2** |
| `FILES-VERSION-BARE-HASH` ⛔ | a record in a past version naming a hash whose bytes the handler never admitted for that record → its hashes are not held, while the same bytes are held for another folder | one host. **The falsifier for A18-3**; `FILES-BARE-HASH` at a version |

**Realization:** `EXTENSION-CONTENT` §4.2 (the operation), §4.4 (step 1) · `EXTENSION-REVISION` §3.1 (the folder's
history) · core `system/capability` `configure` for A18-2's grant row. **One operation name and one input type; no
kernel change.**

## Amendment 17 to DRAFT 6 (2026-12-11): A-D6-5 has its mechanism again — the folder's rule names where its writer's time is

**Origin.** An application host measured A-D6-5 as a no-op since Amendment 14 (its reading `A-11d-1`). Sixteen
two-peer merges with the order passed per call and without it gave the same result. `keep_both_order` read
`modified_at` from the entity at the path, and A14-2 moved it beside the entry.

### A17-1 — the default rule carries the order `[MUST]`

A16-1's default record, bound in a folder's first version, becomes `keep-both` with `keep_both_fields: ["content"]`,
**`keep_both_order: "modified_at"` and `keep_both_order_beside: ".folder/declared/"`**. REVISION reads each side's
declaration from that side's head, the one with the smallest key, as A14-2's reader rule already picks it
(`PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3r.1;
`PROPOSAL-FOLLOWING-IS-FETCH-GOING-IN-IS-MERGE-AND-TWO-PEERS-MERGING-ONE-PAIR-OF-HEADS-MAKE-ONE-VERSION` Amendment 5).

- **A host passes no order per call.** The rule is the folder's, read from the merge base, as A16-1 says. A per-call
  order would make two hosts' merges of one pair of heads differ.
- **A16-1's default is replaced:** *"carrying the default (`keep-both`, with `keep_both_fields: ["content"]`)"* reads
  *"carrying the default (`keep-both`, with `keep_both_fields: ["content"]`, `keep_both_order: "modified_at"` and
  `keep_both_order_beside: ".folder/declared/"`)"*.
- **What the order means, named.** By A14-3 a declaration is written once per entry, so the time is *when these bytes
  were first declared in this folder*. An edit back to bytes the folder already declared ranks by that earlier time.
  Both copies are kept either way.
- **Folders a host already made** carry the old default record. They are the host's own to rewrite, as A14-7 says of
  its stored records. Nothing here is owed for them.

### A17-2 — conformance

`FILES-KEEP-BOTH`'s one-way arm (Amendment 1) is driven again, now through the record: the owner's later edit keeps
`notes.txt` whichever way the hash order falls, and both devices merging each other's pre-merge heads produce one
version. **Realization:** REVISION H-8 item 3 with §3r.1's beside read, and R-4's record from the merge base.
**No new operation.**

## Amendment 16 to DRAFT 6 (2026-12-11): F-13 is replaced — a folder's merge rule is its `.merge-rule`, bound from its first version

**Origin.** `PROPOSAL-FOLLOWING-IS-FETCH-GOING-IN-IS-MERGE-AND-TWO-PEERS-MERGING-ONE-PAIR-OF-HEADS-MAKE-ONE-VERSION` R-4
(*a shared prefix's rule record travels inside it*) and its §4.4, which names this convention as the case that found it
and leaves the move to this convention's own revision. An application host built the move (its reading `A-11a-1`):
under R-4, F-13's *"only the person's act writes the rule"* cannot hold, because a folder with no rule record in its
merge base falls to each peer's local default, `three-way`, not this convention's `keep-both`.

### A16-1 — the rule `[MUST]`

- **F-13 is replaced:** *"A folder's merge rule is the `system/revision/merge-rule` record at the folder's `.merge-rule`
  (REVISION R-4). **The folder binds it in its first version**, carrying the default *(⛔ widened by A17-1: it also carries the order)* (`keep-both`, with
  `keep_both_fields: [\"content\"]`), and the person's choice replaces it by an ordinary version. A merge reads it from the
  merge base."* F-13's *"applies it only when both sides' records carry the same rule"* retires: reading the rule from
  the merge base is what makes one rule apply at both peers.
- The folder record's `merge` field retires. A host neither writes it nor decides from it.
- **`.merge-rule` is reserved at the folder's top level only.** A person's file of that name there is refused, and the
  disk bridge reports a disk entry of that name at a mount's root as it reports `.folder`, and never binds it.
  `notes/.merge-rule` is an ordinary file.
- **The record's own entries come first:** `.folder` and `.merge-rule` each take `keep-both`, so a label or a rule
  changed on two devices binds one record under the field rule of the kept-version proposal's §3p.1, rather than a
  conflict no surface offers to settle.

### A16-2 — conformance

**FILES-RULE-FIRST-1:** a folder created on one device and pulled by a second, each then changing one file while out of
touch: both end with both files, with no host passing a rule per call. **FILES-RULE-RESERVED-1:** a person's file named
`.merge-rule` at the folder's top is refused; at `notes/.merge-rule` it is stored. **FILES-RULE-TRAVELS** (R-4's row): a
rule changed on one device decides from the first merge whose base holds it.

**Realization.** A16-1 rests on REVISION R-4 (a record read from the merge base) and §2.3's strategies, and on the
disk bridge's reserved-name rule for `.folder` (rung 4). **No new operation, no new field.**

## Amendment 15 to DRAFT 6 (2026-12-09): when A10-1's later run may dial is the host's, and A13-1's timer rule is withdrawn

> **A13-1's first two sentences and its third are withdrawn:** *"A10-1's later run MAY be started by a timer only over a
> connection already open …"*, *"A run that must establish a connection … is started by data exchange's triggers"* and
> *"A cadence that dials is a setting the person or the deployment turns on"*. **What starts the later run, and whether
> it may open a connection, is the host's** (A10-1 already left the interval to the host). Row `FILES-NO-TIMER-DIAL` is
> withdrawn with them.

- **Why.** No peer can tell whether a run it serves was started by a timer, so the rule constrained only the host that
  states it. The data exchange rule it applied is withdrawn (that proposal's §21), and the dispatch mode it rested on
  is gone from `EXTENSION-NETWORK` (1.26) and the core (0.8.4.15).
- **What stands:** A13-1's last sentence (*a host's own limit on dialing MUST NOT refuse a run started by one of those
  triggers*), which is A10-1's restart rule, and its row `FILES-RESUMES-WITHOUT-A-LINK`. A13-1's bullet on a kept link
  stands as a description of `EXTENSION-NETWORK` §4.1.

**Rests on:** A10-1 · data exchange §6.6 and §21. **No new operation; no wire form.**

## Amendment 14 to DRAFT 6 (2026-12-08): a person's file is a file-bundle entry, and the writer's declarations sit beside it

**Why.** F-2 keeps `modified_at` and `media_type` as the writer's declarations and drops the executable bit as a disk's
observation. The bit is the writer's declaration too, and the only one of the three that changes what a file does. The
symptoms were here: Q2's answer owed the disk bridge a mode-keeping write for a bit the record could not carry, Q10 asked
whether a folder may hold a software tree, and a developer's folder of code lost its flags and links. And `modified_at`
inside the record makes the same bytes a different entity for every writer, which defeats F-2's own *identical files are
one entity*. `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` DRAFT 9, the convention now `APP-CONVENTION-FILE-BUNDLE`, states
the criterion: **an entry carries exactly what a materialized file system must reproduce for the files to behave the
same**, and a writer's declarations that do not change behaviour sit beside the binding. This amendment applies it.

### A14-1 — a file is a file-bundle entry `[MUST]`

A file is bound as `app/file-bundle/file` `{content, ? executable: true}`, a link as `app/file-bundle/link` `{target}`,
and an empty directory as `app/file-bundle/directory` `{}` (that convention's §2). **`app/files/file` and
`app/files/directory` retire.** *File record* in this document reads *file entry*.

- **Why the entries are bound directly, not given `app/files/` names.** A type tag is inside an entity's hash. An
  `app/files/file` with the bundle entry's fields would be a second entity for one file, so a person's folder and the
  repository it holds would never share a name: the split this amendment closes. Binding the bundle's entries adds no
  type; this convention keeps only what is the person's — the folder, the declaration, the merge rule.
- **`size` leaves.** A file's size is its blob's `total_size` (`EXTENSION-CONTENT` §2.1). The blob entity is fetched by
  hash before any chunk (F-14's second leg); a host that does not hold it yet says the size is not known yet.
- **The flag** is read as that convention's §3 says: a fresh stat on a probed mount; from the parent bundle when a write
  comes from a source that keeps no mode (a browser's picker, an upload, a disk without modes). A host that cannot
  materialize it keeps it, as it keeps a media type it cannot display. **A link** is stored as written, never followed;
  a host that cannot materialize one lists it as a link, with its target.
- **A person's folder IS a file bundle**: the bindings under `files/{id}/` outside `files/{id}/.folder` (A14-2). Its
  name is that convention's §2.2 name.

### A14-2 — the writer's declarations sit beside the binding `[MUST]`

```
app/files/declaration := {
  fields: {
    media_type:  {type_ref: "primitive/string", optional: true}
    modified_at: {type_ref: "primitive/uint", optional: true}  ; ms since epoch: when the WRITER changed the content
  }
}
```

Bound at **`files/{id}/.folder/declared/{entry_hex}/{declaration_hex}`**: `{entry_hex}` is the hash of the file entry
it describes, `{declaration_hex}` the hash of the declaration itself, each in the floor format (derive-to-meet, as the
bundle convention's §2.3 `{name_hex}`), so the key is one on peers of different home formats.

- **Inside the folder's prefix, under `.folder`.** It travels by every road the files do, is versioned with them, and
  is read under the same grant; and it is never a file. **F-1's reservation widens: nothing at or below
  `files/{id}/.folder` is a file**, and a host's listing excludes all of it.
- **Keyed by the entry, not by the path or the version.** By path, a declaration would not follow a kept copy, whose
  name the merge derives from the entity's hash (`EXTENSION-REVISION` §2.3) — the very case F-13 reads `modified_at`
  for — and a rename would move two bindings. By version, a version cannot hold its own hash, and a share without the
  versions grant (F-12) reads no versions. By entry, a rename, a copy and a kept copy each find it with no write.
- **Keyed by its own hash, so it never collides.** Two writers of the same bytes apart bind two paths, so no merge, under
  any rule, sees two changes at one path. **[MUST]** A reader shows the declaration with the lowest `{declaration_hex}`,
  compared as bytes, so every host shows the same one. A host MAY remove the others.
- **Who writes it: the writer of the entry** — an app's save through the host (an app slot's grant is the folder's
  prefix, so it reaches `.folder/declared/`), a host's own surface, the bridge at first index with the disk's time, once,
  as F-2 already allowed. F-2's rule against writing a guessed media type stands.
- **It never changes the entry's hash, or the folder's bundle name.** It is read only for an entry bound in the folder;
  a writer that unbinds an entry's last binding MAY remove its declarations, which the versions keep with it.
- **What the versions already record.** The version DAG records in which version a path's entry changed, and
  `EXTENSION-HISTORY` each write's local clock. Neither carries the writer's time across a share without the versions
  grant, so `modified_at` stays a declaration, and only that.

### A14-3 — what F-2, F-3, F-4, F-5, F-8 and F-13 become

- **F-2:** *a file is its bytes and whether it runs — a file-bundle entry — and holds nothing else.* Its list of a
  disk's observations stands for a time, a path, a name form and a guessed media type; **the permission bit leaves it**:
  the owner-execute bit is the writer's statement, read from a probed mount by a fresh stat, and every other mode bit
  stays the bridge's. Its declarations paragraph is A14-2.
- **F-3:** *an unchanged entry is not a write.* The comparison is over the entry, content and flag. **A change to the
  executable flag alone IS a write**; an edit to content keeps the flag. A re-save of the same bytes writes neither an
  entry nor a declaration, and a writer whose entry already has a declaration adds none.
- **F-4 stands.** A bundle placed into a folder whose names are not NFC, or with `.folder` at its top, is renamed on
  placement and reported as lowered (the bundle convention's §2, §3.2): it is then a different bundle.
- **F-5:** the record is `app/file-bundle/directory`, and one with paths below it is ignored by the bundle name. Q3 stands.
- **F-8:** a file's types are the bundle's three; `app/files/declaration` is read only under `.folder/declared/`.
- **F-13:** three-way collides on `content`; *when each copy was written* is each copy's entry's declaration.
- §0, §2a (F-2's row gains core tree `put` at `.folder/declared/`), §3 and §8 read accordingly.

### A14-4 — §7's Q2 and Q10 closed, Q13 opened

- **Q2, closed: a person's file carries the executable flag** (A14-1). The disk bridge owes: the probe; a fresh stat,
  never its stat-cache; links walked and bound as written; a reverse write that applies the flag and writes links; a
  write that replaces a file keeps its mode.
- **§7's Q10, closed: a person's folder IS a file bundle**, and its flags and links travel. A folder a person builds from in
  place is handed by its bundle name (that convention's §5).
- **Q13, open.** F-13 passes a strategy on every `pull`, which outranks the bundle's per-type handler
  (`EXTENSION-REVISION` §4.4.8). Under `keep-both` a file against a link keeps both whole; under `three-way` it joins
  them and the bundle's post-merge check refuses the version. Does a folder's `three-way` treat a cross-type pair as a
  conflict? *Decided by:* R16's fold, and the first folder merge of a file against a link.

### A14-5 — §6

| id | requirement | mode |
|---|---|---|
| `FILES-RECORD-PORTABLE` | **widened**: two writers save the same bytes at different times; both folders bind one entity and have one bundle name | two peers |
| `FILES-RULE-OUTRANKS-CONFIG` | its different-fields arm reads: one side sets `executable`, the other edits `content` | unchanged |
| `FILES-FLAG-AND-LINK-TRAVEL` | an executable file and a link written on a mounted device arrive at a host with no disk with the flag and as a link, survive an edit there, and are materialized on a third device with the flag and as a link | three peers. **The falsifier for A14-1** |
| `FILES-DECLARATION-BESIDE` | two devices save the same bytes apart with different `modified_at`; after both pull, no conflict under any rule, one entry, and every host shows the same time | two hosts. **The falsifier for A14-2** |
| `FILES-FOLDER-IS-BUNDLE` | a folder's bundle name equals the name the bundle convention computes for the same files from a mount | two hosts |

### A14-6 — what the hosts change

| host | change |
|---|---|
| **every host** | decode and write the bundle's three types, retiring `app/files/file` and `app/files/directory`; read a size from the blob; exclude all of `.folder/` from a listing; write and read A14-2's declaration; keep the flag on a content edit; compare the whole entry for F-3 |
| **a host with no disk** | carry the flag and links it cannot materialize, and show them; take the flag from the parent bundle on an upload; a download that cannot carry the flag says so |
| **a host with a disk, and its bridge** | bind the flag by the probe and a fresh stat; bind links as written, never followed; apply the flag and write links on a reverse write; keep the mode across a replacing write; write a first-index time as a declaration, not into the entry |

**Rests on:** the bundle convention's §2–§3, §2.2 · core tree `get` / `put` · `EXTENSION-CONTENT` §2.1 ·
`EXTENSION-REVISION` §2.3, §4.4.8. **No new operation; no wire form.** One new type, `app/files/declaration`.

### A14-7 — the bridge's declaration, read for a build (2026-12-10) `[MUST]`

A kernel planning the bridge half asked what A14-2's *"the bridge at first index with the disk's time, once"* means.
- **Once per entry the bridge binds, not once per path.** The bridge is the writer of each entry it binds from the disk,
  so each such entry gets one declaration carrying the disk's time. *Once* means a rescan of an unchanged entry writes
  nothing. A per-path reading would leave every file edited on the disk with the time of its first version.
- ⚠ *Amendment 19: the bridge no longer binds under `files/{id}/`, so where the disk's time reaches a folder is open with the link's mechanism (A19-2).* **Only under `files/{id}/`.** The bundle entries are the file-bundle convention's and bind wherever the bridge binds.
  The declaration is this convention's and lives under a folder's `.folder`. Where the bridge binds outside a folder,
  the time has no home and is not written.
- **What the disk's mode support is, is the implementation's** (per filesystem is the natural unit). **A mount the
  bridge cannot probe**, such as a read-only one, is treated as keeping no modes: the flag comes from the bound entry, as
  for any modeless source.
- A host's own stored records from before this amendment are its own to carry; nothing here is owed for them.


## Amendment 13 to DRAFT 6 (2026-12-07): A10-1's later run may wait on a timer over an open connection, and dials only on data exchange's triggers

**Why.** A10-1 requires that a kept file this device lacks be asked for again with no further write, and names *"a
timer or equivalent"* as what starts the later run. `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`
§6.0 says a pass that establishes outbound connections is not timer-driven by default. **The two compose, and A10-1
read alone does not say how.** Read alone, it reads as a timer that dials, and that reading was built: a sweep that
dialed every holder on a fixed interval, beside a local limit on dialing that also refused the run after a restart, so
a kept folder stopped catching up after a reload. The composition was built too, by another host: a timer that
re-reads over a connection already open and never dials, and a separate pass that dials, and keeps links, from what
the peer has declared it keeps, run at start-up and when the person asks, never on a timer. This amendment states the
composition, so that A10-1 is not read alone again. **The outcome A10-1 requires is unchanged.**
*Corrected 2026-12-10:* the second host's timer was documented as never dialing and did dial: every read in its pass
went through a dispatch that dials on a pool miss, so a holder that was offline was dialed every interval (measured by
that host itself). The evidence for *"never dials"* was that host's prose, not its behaviour.
Amendment 15 withdraws the rule this paragraph motivates.

### A13-1 — what starts the later run, and what it may dial `[MUST]`

> A10-1's later run **MAY** be started by a timer **only over a connection already open** to the holder. **A run that
> must establish a connection to reach a holder is started by data exchange's triggers** (§6.6 of the proposal above):
> start-up, a change to what this peer keeps or whom it keeps it with, and a connection event. **A cadence that dials is
> a setting the person or the deployment turns on** (§6.0, *by default*); this convention sets none. **A host's own
> limit on dialing MUST NOT refuse a run started by one of those triggers** for a folder this peer keeps.

- **The last sentence is A10-1's restart rule, stated at the place it was broken.** A10-1 already requires that after a
  restart the next run resumes; a run refused by a local limit does not resume.
- **A link the peer keeps by `system/network` `maintain-peer` is a declaration of its own**, withdrawn by
  `release-peer` (`EXTENSION-NETWORK` §4.1, §4.2). Its reconnects are that extension's, not this sweep's, and a run that
  finds such a link open is a run over an open connection.
- **The interval of a timer over an open connection stays the host's** (A10-1). So does whether it backs off.

**Rests on:** `EXTENSION-NETWORK` §4.1, §4.2 (a kept link and its withdrawal) · data exchange §6.0 (the dialing
qualifier) and §6.6 (the triggers, and intent as a declaration with a withdrawal act). **No new operation; no wire
form.** A13-1 has no §2a row, for the reason A10-7 gives A10-1's timer.

### A13-2 — §6 gains two requirements

| id | requirement | mode |
|---|---|---|
| `FILES-NO-TIMER-DIAL` | the follower keeps a folder whose holder it holds no connection to; with no trigger and nobody acting, over several of the follower's timer periods, the holder records **no** connection from it; on the holder dialing in, the run completes | two peers; counted at the holder. **The falsifier for A13-1's first sentence** |
| `FILES-RESUMES-WITHOUT-A-LINK` | the follower restarts while it holds no connection to the holder and nobody acts; the run started by start-up establishes the connection and the folder arrives, records and bytes | two peers. **The falsifier for A13-1's last sentence** |

## Amendment 12 to DRAFT 6 (2026-11-28): the byte road's input has a name, the follower's watch is on the head, a folder's members cost one grant per pull, and a remove names what it read

**Why.** Two hosts built this draft against each other and three of its sentences each admitted two readings, each
built by one of them: the type of `get-request`'s input, the resource a follower's watch names, and what a folder on
many members costs to authorize. A fourth was data loss at one host: a remove done blind unbinds a newer version that
sync landed while the person acted, and nothing here forbade it. Each is answered from the text it rests on.

### A12-1 — the input of `app/files` `get-request` is `app/files/get-request` `[MUST]`

> The input entity of A5-1's `get-request` has the type **`app/files/get-request`**, with the fields `EXTENSION-CONTENT`
> §4.2 gives the convention: `blob_hash` (`system/hash`, required) and `hashes` (array of `system/hash`). Its output is
> `system/content/content-response`. A handler refuses an input of any other type, or one without `blob_hash`, with
> **`400 invalid_params`**.

**From the text.** `system/content/get-request` is already a type, the system content handler's `get` input, and its
schema is `{hashes}` (`EXTENSION-CONTENT` §6.2). A type is one schema, so that name cannot also carry `blob_hash`. §4.2
reuses the system type for the **response** and says so; it says no such thing of the input, and calls the operation
the handler's and *"not a system-level op"*. A handler's input type sits beside the handler, as the record types do
(A5-1, *Why the handler has this name*). `blob_hash` is required because A5-1 item 2 judges every requested hash
against it.

**Rests on:** `EXTENSION-CONTENT` §4.2 (the operation and its fields) and §6.2 (the response, and the system input this
one is not) · A5-1 (the handler and its resource). **No new operation or grant; one type named.**

### A12-2 — a follower's watch is on the folder's head, and it is part of the versions grant `[MUST]`

> **The versions grant (F-12) is `system/revision` `fetch` and `fetch-entities` on the folder's prefix, and
> `system/subscription` `subscribe` / `unsubscribe` on that prefix's head path, `system/revision/{H}/head`**, with `{H}`
> the prefix hash of the granter's absolute folder prefix (`EXTENSION-REVISION` §3.1). It names that one path, never
> `system/revision/*`. The read grant's watch is unchanged: `subscribe` / `unsubscribe` over the folder's prefix.

**From the text.** F-11's standing follow subscribes on the other side's head (`EXTENSION-REVISION` §6.3 step 1), and
the head path is not under `files/{id}/`. A grant that names only the prefix does not reach it, so a host that follows
F-11 is refused by a host that granted F-12, which is what two hosts measured. The head watch is useful only to a
follower that then pulls, which already needs the versions grant, so it belongs there. It discloses when the head
moved and the hash it moved to, which grants nothing (core P-13). A reader without the versions grant keeps a live
view (F-12) by watching the prefix.

**Rests on:** `EXTENSION-REVISION` §3.1 (the head path and `{H}`) and §6.3 (the follow) · `EXTENSION-SUBSCRIPTION`
`subscribe` (the resource is the path subscribed). **No new operation.**

### A12-3 — what a folder's members cost to authorize `[informative]`

**Each pull needs a grant from the member it pulls** (F-12; no share implies a grant back, A7-2). So the cost of a
folder on `n` members is **one versions grant per pull edge** the hosts run, and the folder converges when those edges
connect every member to every other, following direction. Every member pulling every other is `n(n−1)` grants. A star
(one member pulls each of the others, and each pulls it) is `2(n−1)`. A single directed cycle is `n`, at the cost of
`n − 1` hops for a change to reach the last member. **Which edges run is the hosts' choice, and every connected choice
is authorized and safe** (A6-2, A7-3). The convention requires none of them.

**Rests on:** F-12 (what a pull needs) · A7-2 (no sender authors a grant for the receiver) · A8-5 (three or more members
merge in `deterministic` order, so the order of arrival does not change the result).

### A12-4 — a remove, and a rename's remove, names the record it read `[MUST]`

> A host that removes a file record by a person's act, or as the second half of a rename, removes it **only while it
> is the record that act read**: a `system/tree` `put` with `entity` absent and `expected_hash` the hash of the record
> read. On **`409 hash_mismatch`** the remove does not happen, a rename's new binding is taken back the same way, and
> the person is told the file changed. **A delete of a whole folder** is an act on the folder, not on what the person
> saw in it, and MAY remove what is there when it runs; a version that landed in between stays recoverable from the
> retained versions before the delete (F-11).

**Why.** On this road a remote edit landing while the person acts is the normal case (F-11). F-2's *a rename is a
re-bind* and F-11's *a delete is a version* say what the result is, and neither said the unbind names what it read, so a
host that removed blind was conformant and lost the newer version, and a move left the older one at the new path.

**Rests on:** `system/tree` `put` with `entity` absent (a removal) and its `expected_hash` precondition, `409
hash_mismatch` (`EXTENSION-TREE` Appendix A; `ENTITY-CORE-PROTOCOL` §6.3). **No new operation, parameter or grant.**

### A12-5 — §6 gains three requirements

| id | requirement | mode |
|---|---|---|
| `FILES-GET-REQUEST-TYPED` | a `get-request` whose input is `system/content/get-request`, and one whose `app/files/get-request` input lacks `blob_hash`, are each refused `400 invalid_params`; one with both fields is served as A5-1 says | one peer, then two independent hosts |
| `FILES-FOLLOW-ON-THE-HEAD` | a host that is granted a folder with the versions grant subscribes on the granter's `system/revision/{H}/head` and is admitted; a host granted the read grant alone is refused there and admitted on the prefix | two peers, two independent hosts |
| `FILES-REMOVE-NAMES-WHAT-IT-READ` | a person's delete of one file, and a rename, are begun; a pull lands a newer version at the old path before the remove; the remove is refused `409`, the newer version is still bound, a rename's new path is unbound, and the person is told | one host, with a second peer driving the pull |

## Amendment 11 to DRAFT 6 (2026-11-27): after the person's first Save, an app may save that file again without asking — and Q7 does not gate it

**Why.** An app team asked (`TO-ARCHITECTURE` A4; leaned 11-13, never ruled) whether an app may autosave into the
person's files. Their next phase waited on the answer because the lean tied it to Q7. **It is not tied to Q7.** Q7 asks
what a folder that is **auto-versioned by its own writes** does when it is also kept current from another peer. That is a
property of the folder's version setting and the merge, and it holds the same whether a write came from a person's
click or an app's timer. How often an app writes is the *upstream mechanism* `EXTENSION-REVISION` §6.2 already leaves
to the writer: auto-version *"does not itself debounce."*

### A11-1 — the rule `[MAY]` / `[MUST NOT]`

- **[MAY]** Once the person has saved a file to a place in their files (the Save names the file, and the Save's pick
  is the grant), the app MAY write that same file again **without a new pick** — within the run, and across runs only
  where the pick is a kept pick (`APP-CONVENTION-APPLICATION` §6.4, conditions 1–4).
- **[SHOULD]** It coalesces: it writes after an idle interval, at a bounded maximum rate, and on close. **The values are
  the app's.** The convention fixes none, because no interop outcome depends on them.
- **[MUST NOT]** It does not write over a file in a kind it cannot round-trip. An app that opened a file as a lossy
  projection of its kind writes it back only through an explicit Save, so an autosave never silently drops what the
  app could not represent.
- **[MUST NOT]** Before that first Save, a draft stays in the app's workspace. **`APP-CONVENTION-APPLICATION` R17 stands:** the only road from a
  workspace into the person's files is a write the person caused.

**Rests on:** the Save's pick, and a kept pick across runs (`APP-CONVENTION-APPLICATION` §6.4), for the grant · `system/tree` `put` on the file's
path for the write · `EXTENSION-REVISION` §6.2 for why the rate is the writer's. **No new operation, parameter or grant.**

### A11-2 — what Q7 still decides

Q7 is unchanged. A host that keeps a folder current from another peer **MAY hold auto-version off around `pull`**
until two kernels are measured after the A-153 fix (§7). An app's autosave into such a folder is then a sequence of
ordinary writes that the next pull carries. Coalescing (A11-1) is what keeps that sequence short. **It is not a
correctness requirement of the merge.**

## Amendment 10 to DRAFT 6 (2026-11-26): a folder is kept current by a pull and a byte sweep, wherever they run, and Amendments 8 and 9 are withdrawn

**Why.** Two hosts built F-11, F-14 and Amendment 5 separately, and both arrived at the same loop: a records `pull`,
then a sweep over every file whose bytes the device keeps, fetching only missing chunks through `app/files`
`get-request` at the file's path. Both survive a restart, and both are tested between two peers. Amendments 8 and 9
each replaced that loop with a new mechanism, and nothing built needs either one. **This amendment states the loop
that runs as the rule, and says where it may run**, so a peer with no application keeps a folder the same way a host
does.

**The ladder, walked** (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0). *Step 1:* the records rest on
`system/revision` `pull` (F-11). *Step 2:* the bytes rest on `EXTENSION-CONTENT` §4.2 `get-request`, at the handler
Amendment 5 names. *Step 3:* the trigger rests on `system/subscription` `subscribe` on the other side's head, as F-11
already says. **Only two things are designed here: a timer, which is host-local and has no wire form, and who may
register `app/files`.**

### A10-1 — keeping a folder current: the records by a pull, then every kept file it lacks `[MUST]`

*Revised the same day, before any host built it, from two implementations' reviews (A10-8). It states the outcome a
host must reach. Today's full sweep is one way to reach it.*

- **A run pulls the folder's records** (F-11), **then asks `app/files` `get-request` at each file's path for the chunks
  it lacks**, for every file whose bytes this device keeps (F-14) and does not hold (A5-1).
- **[MUST] A file this device keeps and lacks is asked for again on a later run, with no further write to the folder
  at either end.** So a run starts on a trigger that does not depend on the other side's head moving, a timer or
  equivalent, as well as on head changes. The interval is the host's. *A host with no such trigger leaves a file the
  holder once failed to serve waiting until somebody edits the folder.*
- **A full sweep of every kept file on every run meets this rule** and is what both hosts run today. A host that keeps
  its own list of what it lacks meets it too. **What a run lacks is decided from the store's presence of each hash,
  never by reading bytes it holds** `[SHOULD]`, so a run's cost scales with what is missing, not with the folder.
- **One file's failure does not stop the rest `[MUST]`.** A fetch that fails, or does not complete within a bound
  the host sets, is a failure for that file on this run, and the run goes on to the next file. **A holder found
  unreachable ends the byte leg toward that holder for this run** `[SHOULD]`, rather than spending every file's
  retries against it.
- **A hash refused as `too_large`** (`PROPOSAL-A-RESPONSE-THAT-STOPS-AT-THE-FRAME-BUDGET-DEFERS-THE-REST-AND-MISSING-STAYS-TERMINAL`
  D-5) **is not asked for again on that connection**, and the surface says why (F-14's sentence for an unavailable
  file, with this reason).
- **[MUST] What a device keeps, and which peers it keeps the folder in step with, survive a restart.** The record is
  off the folder (F-14) and belongs to the peer that keeps it. **Off the folder does not mean unwritable from
  elsewhere:** another of the person's devices may write it under a grant that peer gives, and the record's shape and
  that grant are open (A10-8, Q10). After a restart the next run resumes. Nothing is written at the far end.

F-11's prohibitions stand: no convergence walk of a host's own, and no content mirror.

### A10-2 — a host is whatever keeps the person's `files/` domain at a peer `[MUST]`

**"Host" in this convention names a role, not a kind of process.** An application process, or a package a peer
installs for itself, keeps the folder by the same rules. Nothing on the wire tells them apart: the records, the
handler's name, its admission (A5-1, A5-2) and its response are the same.

- **A peer registers `app/files` once.** A peer whose own package serves the folder does not also register an
  application's handler at the same name.
- **A peer that keeps no folder registers no `app/files`**, as Amendment 5 already says.
- **No core or extension specification names `app/files`, and no kernel conformance check requires it.** A kernel
  that ships the handler ships it as an opt-in package, and a peer without it is fully conformant to the core and
  every extension.

### A10-3 — the handler's response is bounded `[MUST]`

`app/files` `get-request` is `EXTENSION-CONTENT` §4.2's convention, so the connection's frame budget bounds its
response, and what does not fit is deferred
(`PROPOSAL-A-RESPONSE-THAT-STOPS-AT-THE-FRAME-BUDGET-DEFERS-THE-REST-AND-MISSING-STAYS-TERMINAL` D-1). **This adds no
rule.** It states where an existing rule applies, because a handler that inlines a file's whole chunk set sends a
response the caller is required to refuse once the file is larger than the budget.

### A10-4 — the name is in the closed set `[MUST]`

`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b's closed set of `app/` names gains **`app/files`**, declared by this
convention. Without it, an application may claim the app-id `files`, and its private state then occupies the name the
handler is registered at. **§5.3 gains this as its fourth sentence.**

### A10-5 — what is withdrawn

- **Amendment 9, whole**, with the drafts it rests on as far as this convention is concerned:
  `PROPOSAL-A-REPLICA-KEEPS-A-PREFIX-CURRENT-ACROSS-ITS-MEMBERS-UNDER-ITS-DECLARER-S-AUTHORITY` and
  `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3i.
- **Amendment 8**, except A8-5 and A8-6, which stand.
- **Nothing that either amendment withdrew from DRAFT 6 or Amendments 1 to 7 stays withdrawn.** F-14's second leg is
  the host's again, and Amendment 5's handler serves both a reader browsing a folder and a device keeping a copy.

### A10-6 — §6 gains five requirements

| id | requirement | mode |
|---|---|---|
| `FILES-SWEEP-RETRIES` | the holder refuses or drops one file's `get-request`; with no further write to the folder, the follower's next run fetches it | two peers. **The falsifier for A10-1's timer** |
| `FILES-ONE-FILE-HANGS` | the holder never answers one file's `get-request`; every other kept file arrives on the same run, and the hung file arrives on a later run once the holder answers | two peers. **The falsifier for A10-1's failure rule** |
| `FILES-RESTART-MID-SYNC` | a follower restarted part-way through a sweep resumes and completes it, and the folder's head hash is unchanged at both ends | two peers |
| `FILES-OVER-ONE-FRAME` | a file whose chunk set exceeds the connection's frame budget arrives whole through `app/files` `get-request` | two peers. **The falsifier for A10-3** |
| `FILES-THREE-PEERS` | one folder kept across three peers in a chain, the middle one keeping it with no application loaded; an edit at each end reaches the other end, records and bytes | three peers. **The falsifier for A10-2** |

**The fold condition is unchanged:** two independent hosts hold one folder between them through this convention.

### A10-7 — realization

The F-11 and F-14 rows of §2a stand as written. **A10-1's timer has no row:** it is host-local and rests on no
operation. A10-2 adds nothing to §2a, because the rows already name operations, never processes.

### A10-8 — what A10 leaves open, each with its home

From two implementations' reviews of A10 as first written. **Nothing here blocks I1.** Each row names where it is
decided, so none of it is answered by default.

| | open | where it is already ruled, or decided |
|---|---|---|
| deletes | a delete travels as F-11 says. **No bytes are reclaimed under this convention**; a host that reclaims does so outside it | reclamation: open, after the I3 measurements |
| conflicts | F-13, unchanged | — |
| what a reader shows while records are ahead of bytes | F-14's *not available until*, unchanged | — |
| a pull's apply after a crash | REVISION's (one act is one version) | the kept-version proposal's H-11 |
| **Q10** — **who may tell a peer to keep a folder, the keep record's shape, and a status another device can read** | three keep shapes and two status shapes exist today, one per seat | `PROPOSAL-A-PERSON-S-DEVICE-TELLS-ANOTHER-OF-THEIR-PEERS-WHAT-TO-KEEP-AND-READS-HOW-IT-IS-GOING` (DRAFT 0). **Blocks I2's gate** |
| **Q11** — which peers serve a folder's bytes: the one pulled from (a star, today) or any member holding them | — | the research round, after I2 |
| **Q12** — devices apart longer than a host's history depth come back in conflict | a host's own depth (`EXTENSION-REVISION` §4.4.6's shallow boundary) | measured in I1's run first; a finding only if it is not the host's constant |
| cost | A10-1's presence SHOULD; no bound beyond it | I3-S's measurements at 1k and 10k files |

## Amendment 9 to DRAFT 6 (2026-11-26): a folder is kept current by `system/replica`, and Amendment 8's follow is withdrawn — ⛔ **withdrawn by Amendment 10**

**Why.** Amendment 8 placed the follow in a general data-exchange mechanism. Review by the implementations that build
it found that the mechanism gives a folder nothing it needs. It also imports constraints written for public feeds, and
those constraints hurt a folder: a source offline at start-up is never dialed again, there is one source per intent, and
a signed root is required. Its draft text also named no authority for the writes a follow makes. **A folder's members
are few and know each other.** The handler that keeps one current is its own small extension, `EXTENSION-REPLICA` 0.1
(`PROPOSAL-A-REPLICA-KEEPS-A-PREFIX-CURRENT-ACROSS-ITS-MEMBERS-UNDER-ITS-DECLARER-S-AUTHORITY`). The bytes travel by
REVISION's `fetch-entities`, reached by a named hop
(`PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3i).
**What FILES supplies is unchanged in kind: parameters.**

### A9-1 — keeping a folder current is declaring a replica `[MUST]`

A host keeps a folder current by `system/replica` `declare`, with:

| intent field | from FILES |
|---|---|
| `prefix` | the folder's local prefix, the caller's own (Am. 7) |
| `sources` | every member this device keeps the folder in step with, and the folder's prefix at each |
| `rule_path` | `.folder`. F-13's `merge` field is the rule |
| `default_rule` | **F-13's constant default**: `keep-both` with `preserve-on-conflict` |
| `content_fields` | `["content"]`, the file record's blob field (F-2) |
| `keep` | **the device's choice (F-14).** Absent means `all`. *Records only* is `mode: none` |
| `authority` | the capability of the person declaring it, which holds `pull` and `tree put` on the folder |

F-11's prohibitions stand, and they are met by construction: a host MUST NOT write its own convergence walk, and MUST
NOT keep a folder current by a content mirror. **A host that keeps its folders current through `system/replica` MUST
NOT also run a loop of its own for them.** A host whose loop predates the replica retires that loop in its next feature
round. This obligation is the host's own, and it never turns on when another implementation ships something.

### A9-2 — what is withdrawn

- **Amendment 8's A8-1, A8-2's follow clause, A8-3, A8-4 and A8-7.** A8-2's first clause stands: `app/files` keeps
  `get-request`, the road for a reader who browses a folder without keeping a copy (Am. 5). **A8-5** stands with its
  citation moved to `EXTENSION-REPLICA` §3 step 2. **A8-6** stands.
- **F-14's "bytes are a second leg"**, as an obligation on the host. The replica brings the bytes `keep` admits.

### A9-3 — the mount `[MUST]`

F-7's mount is `DOMAIN-LOCAL-FILES`' reverse write. **A file is written to the disk when its blob enters the folder's
kept set** (`EXTENSION-REPLICA` §7, amending `DOMAIN-LOCAL-FILES` §5.3). A file whose bytes are not kept is not written
to the disk, and no placeholder is written. **A host shows it from `explain`:** *excluded by choice* and *not arrived
yet* are different sentences to a person, and the replica's answer tells them apart.

### A9-4 — the grant a share gives `[MUST]`

Sharing a folder with a member gives that member, on the folder's prefix:
- `EXTENSION-REPLICA` §5's set: the versions grant, `system/tree` `get`, and subscription on the head;
- **and `app/files` `get-request`** (A5-1, A5-3), the road for a reader who browses without keeping a copy.

No `system/content` grant is given (Am. 4). *A host that can follow a folder and cannot share one gives a person half of
the act.*

### A9-5 — a host's surface for what a device keeps `[SHOULD]`

A host SHOULD offer `keep: all` as the default, and a surface that narrows a device's `keep` SHOULD say that a narrowed
device does not hold a copy of what it excludes. *Nothing in this version detects that the last copy of a file is gone
(`EXTENSION-REPLICA` §9), so the first report would be a person opening the file.*

### A9-6 — realization, the rows this amendment replaces

| rule | rests on |
|---|---|
| F-11 kept current | **standing:** `system/replica` `declare` / `withdraw` / `reconcile` (`EXTENSION-REPLICA` §2), whose pass is `system/revision` `pull` (§4.4.8) with `pull-params` (H-7, §3i) · **on demand:** `system/replica` `reconcile`, or a single `system/revision` `pull` |
| F-14 the device's bytes | `system/revision` `fetch-entities` by hop (§3i.1), against the kept set (§3i.2), under the `keep` selector (§3i.4) · browsing without a copy: `app/files` `get-request` (A5-1) |
| F-7 the mount | `DOMAIN-LOCAL-FILES` §5.3's reverse write, triggered when a blob enters the kept set (`EXTENSION-REPLICA` §7) · state: `system/replica` `explain` |

## Amendment 8 to DRAFT 6 (2026-11-25): a folder is kept current by DATA-EXCHANGE's follow, and FILES supplies its parameters — ⛔ **withdrawn by Amendment 10, except A8-5 and A8-6**

⚠ **Withdrawn in part by Amendment 9 (2026-11-26):** A8-1, A8-2's follow clause, A8-3, A8-4 and A8-7. A8-5 and A8-6 stand. The text below is kept as the record.

**Why.** The previous ruling made the follow FILES' own handler, so that serving and following were one handler. A
wider search found the follow already specified one layer down. DATA-EXCHANGE §6.6 covers
the intent and its reconcile, §6.4 the position, and §6.0 the entry point. F-13 already calls a folder a `shared`
subject of that mechanism. Nothing in the follow is specific to files. A content site, or an application's assets,
needs the same intent, retry and state. Under dependency direction the follow belongs below this convention, so it is
`EXTENSION-DATA-EXCHANGE` 0.1
(`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` §18). The bytes
travel by REVISION's own `fetch-entities`, choosing what to keep with `keep`
(`PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3h).
**What is left for FILES is the convention's own rules, as parameters.**

### A8-1 — following a folder is declaring a DATA-EXCHANGE intent `[MUST]`

A host keeps a folder current by `system/data-exchange` `declare`, with:

| intent field | from FILES |
|---|---|
| `prefix` | the folder's local prefix, the caller's own (Am. 7) |
| `source_peer`, `source_prefix` | the member followed, and the folder's prefix there |
| `authority` | `shared` (F-13) |
| `rule_path` | the folder record's path, `files/{id}/.folder`. F-13's `merge` field is the rule. When the two heads' records differ, **F-13's constant default applies**: `keep-both` with `preserve-on-conflict` |
| `keep` | **the device's choice (F-14).** Absent means `all`. *Records only* is `mode: none`, a value and not a mode of FILES |

F-11's prohibitions stand, and they are now met by construction. A host MUST NOT write its own convergence walk, and
MUST NOT keep a folder current by a content mirror. **A host MUST NOT run its own follow loop for a folder on a peer
that offers `system/data-exchange`.**

### A8-2 — what is withdrawn

- **The one-handler ruling, in part.** *"Serving and following are one handler"* is withdrawn. `app/files` keeps `get-request`, the
  road for a reader who browses a folder without following it (Am. 5). The follow is DATA-EXCHANGE's.
- **F-14's "bytes are a second leg"**, as an obligation on the host: the follow's `pull` brings the bytes `keep`
  admits. The device's choice stays F-14's.
- **A follow record of FILES' own.** Its content is DATA-EXCHANGE §18.1–§18.3.

### A8-3 — the mount is LOCAL-FILES' reverse write, unchanged `[MUST]`

F-7's mount leg is the reverse write LOCAL-FILES already performs on a bound `app/files/file` (v1.6, L-1/L-2).
- **A file whose bytes are not kept is not written to the mount.** It appears in the hub as absent, with the
  follow's reason. **No placeholder file is written.** A placeholder is a second file format no reader of the disk
  knows, and opening it offline hangs.
- **In the normal case the write happens once.** A pass fetches the blobs `keep` admits before it binds the records
  that name them (kept-version §3h.3), so the reverse write fires with the bytes present.
- **When a blob is kept on a later pass, the reverse write MUST run again** for each mounted record that names it.
  This happens on the peer: the follow's move of a member to *kept* is the trigger. ⚠ *LOCAL-FILES 1.5 §5.3 says
  the reverse write "completes when subsequent chunk arrivals fill the gap and the subscription fires again". A blob
  kept by a retry binds nothing in the tree, so no subscription fires, and the file never reaches the disk. That failure
  has been measured before.* §5.3's sentence is amended with
  this rule when the convention folds.

### A8-4 — the grant a share gives `[MUST]`

Sharing a folder with a member gives that member DATA-EXCHANGE §18.4's set on the folder's prefix: the versions
grant, `system/tree` `get`, and subscription on the head. No `system/content` grant is given (Am. 4).
**A host's surface for sharing a folder issues exactly this set.** *A host that can follow a folder and
cannot share one gives a person half of the act.*

### A8-5 — a folder on three or more members merges in `deterministic` order `[MUST]`

DATA-EXCHANGE §18.2 requires it for any `shared` subject with more than two followers. Am. 6's folder is one.

### A8-6 — citations corrected

F-6 and F-10 cite a landed REVISION *"§8.6a"*. No such section has landed. The delivery rule is kept-version
§3h.2, which is a draft. *"3.17 H-7"* throughout reads as **3.18 H-7**.

### A8-7 — the interim, for the hosts

A host's existing follow loop stays as it is, with fixes only, until its peer offers `system/data-exchange`. It then
retires. No host builds a byte leg or a follow loop in the meantime.

## Amendment 7 to DRAFT 6 (2026-11-25): the folder a `pull` writes is its caller's `prefix`. F-1's adoption rule is withdrawn

From one host's correction of its own ask. F-1's word *device* came from that host's 11-10 filing, and this convention
then turned it into a `[MUST]`. Amendment 6 then turned it into a wire field on another extension's record. **A device is
real, the unit a person thinks in, but it is defined at none of the layers this convention rests on.** Its layer, the
administration of a person's peers, is not designed yet. So a rule here cannot rest on it. A rule in this convention is
stated as an operation, its parameters, the grant that authorizes it, and the handler's configuration. Why a person
grants something (*it is my laptop*) is their reason, and a grant may go to any peer for any reason.

**Withdrawn:** F-1's bullet *"An id is adopted only from the person's own peers"*, with both of its means.
Amendment 6's dependence on `own_device`. `PROPOSAL-DISCOVERY-RECORDS-A-DECISION-THROUGH-ITS-OWN-OPERATION-AND-THE-OPERATION-IS-WHERE-THE-IDENTITY-CHECK-IS-ENFORCED`
Amendment 1 is withdrawn by its own Amendment 2.

**The ladder, walked** (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0). Every step rests on an operation already landed.
Nothing is designed.

| step | what it rests on | rung |
|---|---|---|
| merge another peer's history of a folder into one of ours | `EXTENSION-REVISION` `pull` `{prefix, remote, remote_prefix, strategy}` (§4.4.6, §4.4.8) | 1, an operation |
| who may do it | the caller's capability: `pull` on `system/revision`, and `put` on each binding the merge writes, checked by `check_caller_path` (§9.1, §9.5). The remote authorizes its own read: `fetch`, `fetch-entities` on its prefix (§9.4; F-12's versions grant) | 1 |
| which folder it lands in | the `prefix` parameter | 1 |
| how two histories with no common ancestor merge | the folder's merge rule, passed on the `pull` (F-13, H-7), and REVISION's `config` / `merge-config` (§4.4.17, §4.4.18, §8.7.3) | 1, handler configuration |
| standing | a follow the caller installs, which carries the pull's parameters in its continuation (§6.3) | 2, a composition |

### A7-1 — keeping a folder's id is a parameter, not a rule

**A folder keeps its id at another peer when its caller pulls with `prefix` = `remote_prefix` = `files/{id}/`. It gets a new
id when its caller pulls with `prefix` = `files/{new id}/` and `remote_prefix` = `files/{their id}/`.** Either is the
caller's choice, with any remote it can reach. The remote's identity is not an input to `pull`, and this convention
adds none. *One folder on N peers* (Amendment 6, A6-1) is N callers that each chose the same `prefix`.

### A7-2 — the local `prefix` is never taken from the remote `[MUST]`

> **A `pull`'s `prefix` is set by its caller**, the grantee of the capability the `pull` is dispatched under
> (`EXTENSION-REVISION` §9.5), when it dispatches the `pull` or installs the follow that carries it. **A value the remote supplies reaches only `remote` and `remote_prefix`.** That includes a
> share record, an offer, a notification, or a folder record arriving in a fetch. A host MUST NOT derive a `pull`'s
> `prefix`, or the pairing of one of its folders with a remote one, from such a value. That includes a matching id and a
> matching label.

**Why this is the rule F-1 was reaching for.** F-1's threat (`EXTENSION-REVISION` §8.7.3) is real. A sender that
learned the id of one of the receiver's folders offers *its* folder under that id. If the receiving host fills `prefix`
from the offer, the merge grafts the sender's history onto the receiver's folder. **The capability check does not stop
this.** The receiving host is the caller and holds the capability on its own prefix, so every `check_caller_path` passes, and the grant check
cannot see that the parameter came from the sender. **This is the confused-deputy shape (`ENTITY-CORE-PROTOCOL` §6.2, §6.8: a value supplied from outside steers a
handler that holds the authority), and it is closed only by where the parameter comes from.** A7-2 closes it for every sender at once. A rule about *which* senders may be trusted closes
it for none of them, because the model cannot state that rule.

- **What A7-2 allows.** The caller may merge with whoever it chooses: a follow installed on a named remote at `files/`
  ↔ `files/` keeps every folder's id from that remote. That is a choice the caller made for a named remote, and it is
  not a value the remote supplied.
- **What it costs.** Nothing that any reference host has built. Every host's current error is a new id per kept folder,
  and that is A7-2's safe default.
- **F-1's label rule restated.** *"Two folders with the same label are two folders. It MUST NOT combine them without the
  person's act"* becomes: **two folders are combined only by a merge whose `prefix` and `remote_prefix` the caller
  chose (A7-2). A matching label is never a merge's parameter.**

### A7-3 — Amendment 6, restated

- **A6-1 stands.** A *member* of a folder is any peer whose caller pulls it with the same `prefix`. Nothing
  records membership, and no member is an origin.
- **The *who is a member* row** becomes `EXTENSION-REVISION` `pull`, rung 1, under the caller's grant (A7-1).
- **A6-2.** A star is what a host produces when its callers choose a new `prefix` per keeper. It is a choice, and it is
  safe (A7-2), but it is not an error that a missing means forces.
- **A6-3 is closed: there is no separate case for two people.** B keeps C's copy current by pulling it into whatever
  `prefix` B chooses. No sender chooses B's prefix (A7-2), so no discriminator is needed.
- **A6-4 stands.**

**§6: `FILES-ADOPTED-ID` is withdrawn and replaced.**

| id | requirement | mode |
|---|---|---|
| `FILES-PREFIX-IS-THE-CALLERS` | (a) a caller pulls `files/{id}/` with `prefix` = `remote_prefix` from a remote whose history of it shares no ancestor. The merge applies the folder's merge rule, and no identity check runs. (b) the receiver holds `files/{X}/`. A share record or offer naming `files/{X}/` arrives and is processed by the host at the receiver. Nothing is bound under the receiver's `files/{X}/` and its head is unchanged until the caller dispatches a `pull` with that `prefix`. **(b) is the falsifier for A7-2** | two peers, two independent hosts |

### A7-4 — the rules that rest on a device or on *the person's act*, and what each becomes

*Device* and *the person's act* may explain a reason in this convention's prose. **They are never a rule's
precondition**, because nothing at this layer can check them. The device's own layer is owed, and it will say what a
device groups (peers, agents, grants) and how one is switched off. This convention will not be where that is decided.

**The translation:**

| the draft says | stated in the model |
|---|---|
| *the person's act*, *only by the person's act* | the caller dispatches the operation, or sets the parameter, or the granter writes the policy entry |
| *between two of the person's devices / own peers* | no precondition. The rule is whatever the grant says, for any two peers |
| *this device*, *kept on this device* | this peer's own content store |

**Still to restate in DRAFT 7** (each site is a rule resting on one of them, so each needs a ruling):

| site | the gate | why it is more than a reword |
|---|---|---|
| F-12, first `[MUST]` | *between two of the person's devices* the versions grant is part of the share | the condition is unstatable. Becomes: a share kept current by `pull` carries the versions grant, because F-11 needs it |
| F-12, second `[MUST]` | *with another person … only by the person's act* | becomes: the versions grant is in a share only when its granter's policy entry puts it there, and the surface discloses what it reaches |
| F-12, follow-back `[MUST]` | *a folder of the person's own* | reaches `APP-CONVENTION-SHARE` `copy_of`, a second convention, so it is restated with that convention, not here |
| F-13, `[MUST]` | *a host writes `merge` only by the person's act* | becomes: the merge rule is written by a caller with `put` on the folder record, never derived |
| F-14, `[MUST NOT]` / `[MUST]` | *this device* | a reword: this peer's own content store |

## Amendment 6 to DRAFT 6 (2026-11-25): a folder on three or more of the person's peers is one folder, with no origin

> **Restated by Amendment 7 (A7-3).** A6-1 and A6-4 stand. The *who is a member* row, A6-2's framing, *The hole,
> named: the means*, A6-3 and `FILES-ADOPTED-ID` are withdrawn.

From one reference kernel's question: which model this convention specifies for three or more
peers, one shared identity or a star.

**The rules already answer it, and the answer is not a star.** Walked by `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0:

| step | what it rests on | rung |
|---|---|---|
| the same folder at every member | F-1: a copy arriving from another of the person's peers **keeps its id** | 4, this convention's format |
| kept current | F-11: `EXTENSION-REVISION` `pull` on the folder's prefix (§4.4.8) | 1, an operation |
| standing | `EXTENSION-REVISION` §6.3: a subscription on the other member's head, and a continuation that pulls | 2, a composition |
| any member from any member | §6.3 (*"any number of followers"*; bidirectional sync is each side's own subscription) and §7.2 (one head hash once every head has been merged) | 1 and 2 |
| one rule at every member | F-13: the rule travels on the folder record, and both sides compare it before each pull | 4 |
| who is a member | F-1's means: a peer the host has established as one of the person's own | 1, `EXTENSION-DISCOVERY` (see the hole) |
| the bytes | F-14 and A5-1: by hash, through `app/files` | 1 |

**A6-1 — one folder, no origin.** A folder held on three or more of the person's peers is **one** folder, `files/{id}/`
at each of them. Every member may pull it from every other member, and none of them is its origin: the peer that
created it holds no authority over it that the others lack. **A member names the folder at another member by that
member's peer and the same id**, the prefix `files/{id}/` read in that member's namespace. Nothing else is needed. In
particular a record naming which member a copy came from is not needed among the person's own peers, and a host that
keeps one keeps it off the folder (F-14's rule: what may differ per device is never under the prefix).

**A6-2 — what produces a star, and why it is safe.** A host that cannot establish a sender as one of the person's own
gives the arriving folder a new id (F-1). That is the correct error. A new id can never graft a history onto an
unrelated folder (`EXTENSION-REVISION` §8.7.3). But it makes the folder one per keeper, and two keepers of one folder
can never converge with each other. **A star is therefore what F-1 produces when its means is missing**, not a model
this convention specifies.

**The hole, named: the means.** F-1 names a DISCOVERY decision *"admitting that peer as their device"*, and the
decision record could not say that: its outcomes were `ignore`, `track`, `grant-limited` and `grant-more`. It is closed
by `PROPOSAL-DISCOVERY-RECORDS-A-DECISION-THROUGH-ITS-OWN-OPERATION-AND-THE-OPERATION-IS-WHERE-THE-IDENTITY-CHECK-IS-ENFORCED`
Amendment 1 (`own_device`). F-1's second means, an agent certificate under the person's identity, is unchanged.

**A6-3 — what is not ruled.** **Two people's copies of one folder.** By F-1, a folder that A shares with two other
people, B and C, has a new id at each of them. Whether B and C may keep each other's copies current, and how one of
them would name the other's copy as the same folder, is open. It needs a discriminator that neither sender chooses, so
that no sender can graft onto a recipient's folder. Not needed for one person's peers, and not ruled here.

**A6-4 — Q7 is not a three-peer question.** Q7 (auto-versioning and `pull` on one folder) is already the two-device case
(F-11), and it gates two members exactly as it gates five. A third member adds no rule. It adds a measurement: a merge
of two heads whose histories cross can find a different common ancestor at each member (`EXTENSION-REVISION` §3.3,
*Non-uniqueness*). §7.2 says that converges on a later merge, and only a check that runs three members shows how many
rounds it costs.

**§6 gains two requirements:**

| id | requirement | mode |
|---|---|---|
| `FILES-THREE-MEMBERS` | three of the person's peers hold one folder. Each edits a different file while apart, then each pulls from one other member in a ring. After the members pull in turn, every member has all three edits and one head hash, with no conflict entity. Run again with two members editing one file: both kept copies are on every member | three peers, two independent hosts among them |
| `FILES-ADOPTED-ID` | a folder kept from a peer the host admitted as the person's device keeps its id. Kept from a peer admitted without `own_device`, it gets a new id | two peers. **The falsifier for F-1's means** |

## Amendment 5 to DRAFT 6 (2026-11-23): a folder's bytes are read through the folder, at one named handler

From two hosts that each built Amendment 4's interim, a content namespace per folder, and named it two different ways,
so a folder shared from one could not be read by the other. One host then replaced the interim with the road below and
measured it on two peers. The other supports it, and retires its namespace. **The namespace was the wrong repair:** it is
a second authority for a fact the folder's read grant already decides, and the cost of two authorities is the cases
where they disagree. `DOMAIN-LOCAL-FILES` v1.6 §3.2 rejects it for a mount on the same ground.

**The ladder, walked** (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0). *Step 1:* no extension operation serves a blob
because the record at a tree path names it. `system/content` `get` is scoped to a content namespace, never to a path
(A4-2), and `system/tree` `get` answers the record, not its bytes. *Step 2:* `EXTENSION-CONTENT` §4.1 already specifies
the road. A client with a capability for a handler's path reaches the content that handler manages, and §4.2's
`get-request` is the convention for serving it. Core `-L`'s *Readable* admits a blob that an entity bound at the path
the operation names references. **So nothing is designed except the handler's name**, and a name is what two hosts must
agree on.

### A5-1 — the byte road `[MUST]`

> **A folder's file bytes are served by the handler `app/files`, operation `get-request`** (`EXTENSION-CONTENT` §4.2:
> `{blob_hash, hashes}` → `system/content/content-response`). **The resource is the file's path**, `files/{id}/…`, and
> the dispatch checks the caller's grant on that path before the body runs. The body serves only what the record at
> that path says:
>
> 1. **No `app/files/file` bound at the path:** `404 not_found`, the answer a tree `get` of the path gives. The caller
>    may read the path, so this discloses nothing about the store.
> 2. **The record's `content` is not `blob_hash`, or a requested hash is neither that blob nor one of its chunks:**
>    that hash is **inadmissible**, and it is answered **exactly as a hash not held**, in `missing` (core `-L` L2). The
>    request is not an error.
> 3. **Otherwise** the blob and the requested chunks are admitted under *Readable*, anchored at the path the request
>    names, and served as `found`, subject to A5-2.
>
> **It serves what the folder holds now.** A version the folder has moved past is not served through the path. That
> is the versions grant's, through `fetch-entities` (F-14, H-3).

**F-12 and A4-2 are amended.** A share that reads a folder grants `system/tree` `get` on `files/{id}/*` (a listing is a `get` of a trailing-slash path; the tree handler has no `list` operation, `EXTENSION-TREE` §1)
**and `app/files` `get-request` on `files/{id}/*`**, and **no `system/content` entry**. A4-2's interim (*a content
namespace that holds only that folder's bytes*) is withdrawn. The namespace a host stores bytes in is storage and
decides nothing. A host MUST NOT write a `system/content` grant for another person in order to share a folder.

**Why the handler has this name.** The record types are `app/files/*`, and a handler beside its types is the core's own
shape (`system/tree` beside `system/tree/*`). It names no host and no app. **Any host that keeps the person's `files/`
domain registers it.** A host that registers no `app/files` serves no folder bytes to another party, and says so.

| name | kind | operations | resource |
|---|---|---|---|
| `app/files` | handler | `get-request` (`EXTENSION-CONTENT` §4.2) | a file's path, `files/{id}/…` |

### A5-2 — F-6 at the handler: whose record it is `[MUST]`

**The record at a path names a blob, and whoever bound the record chose the hash.** A party with `put` under a folder
could bind a record naming a blob the peer holds for another folder, and the handler would serve it. That is
binding-admission §16.1's reverse-write shape, with a reader instead of a disk. **Same rule:**

> **The handler serves a blob only when it is admitted for the principal whose write placed the record**: supplied in
> that write, or readable by that principal at the time of the write. A host MAY instead admit by its own record of
> what it placed. Otherwise the blob is not delivered, the record is F-6's kind 2, and the handler answers its hashes
> as not held.

**When the bound record is enough.** On a single-person peer where **no grant the host writes allows a write under
`files/`**, every record there was placed by the person, who reads every blob they placed, so checking the bound
record *is* admitting by the placing principal. A host that relies on this **MUST enforce the condition**: no
share, slot or device grant it writes may name `put` under `files/`. A host checks its own grant writer against it.
**The day it writes such a grant, it admits by the placing principal or by its own record.** It does not need to keep
its own record from the start.

### A5-3 — §6 is amended

- **`FILES-SHARE-LEAST-GRANT`'s negative half**: remove the `app/files` `get-request` entry and no bytes arrive; the
  read grant without it lists the folder and serves no bytes. **The byte-namespace arm is withdrawn** with A4-2's interim.
- **New, `FILES-READ-THROUGH-THE-FOLDER`** ⛔: a reader granted one folder asks for a file in an unshared folder by its
  hash, through every road: `system/content` `get` on any namespace, `app/files` `get-request` at the unshared path
  (`403` at dispatch), and at a shared path naming the other blob (its hashes `missing`). **No road returns its bytes.**
  Run between two independent hosts, each serving the other.
- **`FILES-BARE-HASH`** now names `app/files` `get-request` among its roads.

### A5-4 — `system/content` `get` grants, wherever they are still written

**A grant of `system/content` `get` on a namespace `N` needs both `N` and `N/*`.** The bare form is the dispatch's
resource, and each blob is checked at `N/{hex(H)}`. A grant of `N` alone dispatches and admits nothing, and reads as
correct. This is not a new rule; it is the consequence of `EXTENSION-CONTENT` §6.4.2 and core `-L`. **At the fold,
every sentence that grants `system/content` `get` states both**, and the three sentences that grant it for a folder
(F-12's read grant, F-14's second leg, §2a's F-12 row) are replaced by A5-1's road.

## Amendment 4 to DRAFT 6 (2026-11-21): a versions grant alone admits nothing, and F-12's byte grant names a resource no grant can hold

From a reference SDK's report that **every folder-pull result it had sent was measured under a wildcard grant**, and
that no production grant set for a `pull`-kept share existed. Building one exposed two things in this text.

### A4-1 — a `pull`-kept share is the read grant AND the versions grant `[MUST]`

F-12 implied this and did not say it. **A grant of the history handler's own operations decides only whether they may
be dispatched; it never makes a byte readable** (`PROPOSAL-POST-0.8.3.33-L-A-HASH-THE-CALLER-NAMES-IS-AUTHORITY-TO-NOTHING`
Amendment 3, item 6). A follower holding `fetch` and `fetch-entities` but not `system/tree` `get` on the prefix is
refused every node as *not held*, as that proposal's L2 requires. So F-12 gains:

> **A `pull`-kept share carries the read grant and the versions grant together. A versions grant without the read
> grant admits nothing, and a host MUST NOT write one alone.**

### A4-2 — ⛔ F-12's byte leg names a resource no grant can hold, and the defect is ours

F-12 says reading a folder includes *"`system/content` `get` over the folder's prefix."* **`system/content` `get`'s
resource is a content namespace** (`EXTENSION-CONTENT` §6.2, §6.4.2), never a folder prefix. So the sentence names a
grant that cannot be written. F-14's other byte road, `fetch-entities` under the versions grant, rests on REVISION 3.17's
H-3, which that draft marks **not ready to build**. **Today no grant scoped to one folder reaches that folder's bytes.**

The obvious repair is a grant of `system/content` `get` over `system/content/*`. **That reads every blob bound in every
content namespace on the peer, so it is a cross-folder over-grant, and it is not a share.** F-12 is amended:

> **Until a folder-scoped byte road is specified, a share's byte grant is `system/content` `get` on a content namespace
> that holds only that folder's bytes. A grant of `system/content` `get` over `system/content/*`, or any namespace
> holding other folders' bytes, MUST NOT be written for another person.**

**What closes it is open, and it is not ruled here.** The candidate is to re-ground H-3's delivery rule on `-L`'s
*Readable*: a blob or chunk is served when an entity bound at a path the principal may `get` names it, in a version
reachable from a reference the history keeps. H-3 was parked because its delivery rule rested on binding primitives
that `-L` has since closed. **That is a question for the kernels that build `fetch-entities`**, and it goes to them.

### A4-3 — §6 gains one requirement

**`FILES-SHARE-LEAST-GRANT`:** a two-peer `pull` of a shared folder is driven under the **least** grant set F-12 names,
never a wildcard. Its positive half delivers the folder's records and bytes. **Its negative half removes each grant
entry in turn** and asserts the matching refusal: no read grant gives nothing; no versions grant gives no history; and a
byte grant over a namespace not holding the folder gives no bytes. **A result measured under a wildcard grant is
published with that condition stated, and it is not coverage of this rule.**

 F-1's means, *My files* removed, content merge by file type, and a space is a folder

From the first host, four items held since 11-10 to 11-14.

**F-1 — how a host knows a peer is the person's own (A-133).** F-1 required an agent certificate under
`EXTENSION-IDENTITY`. That put the simplest configuration this document has (*my laptop and my browser hold one
folder*) behind an extension still being exercised. **The property F-1 protects** is that a sender cannot graft its
versions onto a folder by offering it under that folder's id (`EXTENSION-REVISION` §8.7.3). It is served by any
discriminator that **the sender does not choose** and **the receiver can verify**. A decision the person made, in
front of the receiving machine, admitting the peer as their device, is one. **F-1 now names two means**: a DISCOVERY
decision (`EXTENSION-DISCOVERY` §2, recorded through the `decide` operation in
`PROPOSAL-DISCOVERY-RECORDS-A-DECISION-THROUGH-ITS-OWN-OPERATION-AND-THE-OPERATION-IS-WHERE-THE-IDENTITY-CHECK-IS-ENFORCED`),
or an agent certificate. A host-private table is not a means, because a second host cannot read it (A-137). *Residual,
named:* a peer the person admits may serve more than one identity. A host SHOULD say so in the admission dialogue when
it knows.

***My files* is removed** from Terms and from every example (A-155 §2). The name of the place showing the person's
folders is the host's choice (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, step 6). A suggested name led every reader to a word that means *on my computer*,
which is not what a folder here is.

**Content merge by file type is a named hole, with its floor ruled now (A-145).** The diagnosis stands, verified
against the text: REVISION §5.1's per-type cascade sees one entity type for every file, the per-path form is excluded
by F-13 (*"it names code at a path on one peer"*), and §5.3's handler receives records, not the bytes behind them.
**Ruled now, as the floor any design must keep:** a content merge produces bytes its media type accepts, or it
declines. A decline lands as the folder's catch-all (`keep-both` by default, a conflict otherwise), never as merged
bytes. **Owed:** the proposal that makes it a road: a dispatch key a file can match (the declared `media_type`), a
named merge vocabulary a second device can be assumed to have, and how a handler's output blob reaches the other side.
It is sequenced after REVISION 3.17's H-8, which it builds on.

**A shared space between devices is a folder (A-155 §1).** Multiplayer between devices is an app writing into a
folder kept current both ways (F-11, F-12), one writer per path, watched. That walks §0's ladder to step 2, a
composition of FILES, `pull` and a subscription, so no delivery road is designed. When `APP-CONVENTION-SPACE` is
written, it is a layout over FILES (genesis, members, one append-only lane per writer), never a second road.

## Amendment 2 to DRAFT 6 (2026-11-20): A-D6-5 waits for L-1, the order is redrawn every round, and the order field takes no clock bound

From the first host's measurement of Amendment 1: five arms, two live peers, the kernel's own `pull`. Four asks, each
ruled here.

**A-D6-5 is built only after `L-1` `[sequencing]`.** A-D6-5 orders a collision by `modified_at` because it is the
writer's declaration (F-2). At the one mount road measured, the field is still the disk's observation: the bridge stamps
`info.ModTime()` into the record on every write. That is the reading `DOMAIN-LOCAL-FILES` v1.6 `L-1` removes (the disk's
observation moves to the stat-cache record, and the bound record carries a declaration or nothing). Two devices holding
the same bytes then declare different times, so the order is no longer the same on both devices, and that sameness is
the property A-D6-5 was chosen for. **Until `L-1` is built at a host's mount road, that host builds the landed hash
order and not A-D6-5.** The hash order is at least the same on every device. A host that writes no `modified_at` gets
the hash order from A-D6-5 anyway, because an absent value falls back to it. So building A-D6-5 there changes nothing,
and the host owes the declaration on its writers first.

**The order is redrawn every round, not once per collision.** Amendment 1 said *"decided by hash order, once per
collision."* That was wrong. Each round's heads are new versions, so their order is drawn again, and under the landed
order a stale side can hold the path in round 1, lose it in round 2 and hold it again in round 3. Each flip leaves a
kept copy under a new name. The measured worst case is three kept copies of one file for two changes a person made.
**No change a person made was lost in any arm.** What the landed order loses is which file is the file. That makes
A-D6-5 more necessary, not less.

**A touch against an edit is `H-8`'s reproducer.** Device A edits a file and device B only re-stamps it. Under the
landed `keep-both`, B's stamp counts as a change to the record. After one round, both devices bind the file's name to
the superseded bytes and exile A's edit to a kept copy, with `conflicts=0`. That is a presentation defect in landed
text: the bytes are preserved, but the person's file loses its name to what they replaced. `H-8` item 1 (three-way
first, and keep both only where `content` differs) is what closes it. The arm is the reproducer `H-8` cites, ahead of
§3d.1's two cases.

**`keep_both_order` gets no clock bound. Declined, with the reason.** The proposal was: *"a value ahead of the merging
peer's clock is treated as absent."*
- *It breaks the property A-D6-5 exists for.* Each device merges for itself, and both must reach the same version
  (`EXTENSION-REVISION` §7.2). A rule that reads the merging peer's own clock gives two devices different answers for
  any value inside their clock skew. One treats it as present, the other as absent, and they produce different versions.
  That is the failure that declined Amendment 1's arriving-side binding.
- *The `created_at` rule it was compared with has a different shape.* That rule is applied once, by the minter, to its
  own value. No second party has to agree with it. A merge order is applied by every party, and every party must agree.
- *Every convergent bound found is decided by the writer.* A merge's inputs are each side's records and versions, and
  every time in them was written by the party being bounded. So a bound computed from them limits honest mistakes, not
  a hostile writer.
- *What remains, named.* A counterpart who declares a far-future `modified_at` keeps the path on every collision with
  that file. They capture the name, never the bytes: `keep-both` keeps both sides, and nothing a person changed is
  lost. Only a party that already writes into the folder can do it. That is a party the person has granted versions
  to (F-12). **A host SHOULD show a kept copy's origin** (whose change it is) so the person can see which file was moved
  aside and by whom.

**The kept copy's name is carried, not ruled.** The `hex8` of the losing side's content hash changes whenever the
loser changes, so a redraw strands the old copy under a name nobody collects. A name derived from the collision would
be stable across redraws: the base version and the author peer of the moved side. Carried to DRAFT 7 with the
question that decides it: is a name both devices compute alike available from the merge's inputs alone? A date is
not, because it is a writer's clock. A-D6-5 removes most redraws by itself, so this waits on A-D6-5 being built.

## Amendment 1 to DRAFT 6 (2026-11-19): which side keeps the path, a collision that changed no bytes, and a corrected declaration

From the first host to build DRAFT 6, which measured `FILES-KEEP-BOTH` and the one-way road and asked
three questions. Each is ruled here from F-2, F-3, F-13 and `EXTENSION-REVISION` §2.3 as landed.

**A-D6-5 — which side keeps the path. The path goes to the side whose record declares the later `modified_at`; a tie or
an absent value falls to the landed order.** `[MUST]`, with the mechanism owed in REVISION 3.17.
- *What the landed text does.* REVISION §2.3's `keep-both` puts *local* at the path and *remote* beside it. Under the
  `deterministic` merge order F-13 requires, *local* and *remote* are assigned by comparing the two heads' hashes, not
  by which peer merges (§2.3, and `normalizeMergeSides` in one kernel's `ext/revision/merge.go`, which orders the
  heads lower-hash first). **So which change keeps the path is decided by hash order, once per collision.**
- *Why that breaks §2's argument for the default.* On the one-way road only the first round collides: the owner's next
  versions change a path the reader left alone, so they merge cleanly. If the hash order puts the owner's change at the
  path, the reader's edit sits beside it under a stable name and every later owner version arrives at the path. That
  is the measured run. If the order is the other way, the reader's stale edit holds the path, the next owner version
  collides with it again, and each owner version arrives as a new kept copy. That is the churn the host's objection
  predicted. **Both are one coin flip on the same inputs.** The measured run is the favourable side of it, not
  evidence that the rule binds the arriving side.
- *Why the host's proposed binding is not taken.* *"The path takes the arriving side, the kept copy the merging
  peer's own"* names a different winner on each device. When both devices merge each other's heads, they produce
  different versions and do not converge. REVISION §7.2's promise (the same inputs give the same version) needs an
  order both devices compute alike, which is why the landed order is by hash. The host named this case as unmeasured
  (*two devices merging simultaneously*).
- *The ruling.* Both properties hold only under an order that is the same on every device **and** ranks the newer
  change first. The record already carries the one signal that fits: `modified_at`, the writer's own declaration of
  when the content changed (F-2). On a `keep-both` collision of two file records, the record with the later
  `modified_at` keeps the path. Equal or absent values fall back to the landed hash order, which is still the same on
  every device.
- *Owed:* `EXTENSION-REVISION` 3.17, beside the extension-keeping name: a `keep-both` merge takes an **order field**,
  passed on the `pull` with `strategy` (H-7's per-call road). The entity whose `data` carries the greater value of that
  field keeps the path; ties and absent values fall to the deterministic order. FILES passes `modified_at`. **Written as H-8** of
  `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` (`keep_both_order`,
  `keep_both_fields`, and the extension-keeping name). Until it lands, a host builds the landed hash order, and
  `FILES-KEEP-BOTH` gains the arm below.

**A-D6-7 — a corrected `media_type` is a write. F-3 is narrowed to what it is for.** `[MUST]`
- F-3 exists so that a party that *observes* a file (a rescan, a watcher woken by its own write, an app saving
  unchanged) never rebinds it. A person or an app correcting a wrong `media_type` is not an observation. It is the
  declaration F-2 says the field holds, made again.
- **F-3, replaced:** *"A party that indexes, re-reads or re-saves a file whose bytes hash to the `content` of the
  record already bound at that path MUST NOT rebind the path, **unless the write changes a declared field (`media_type`)
  by an act of the person or of the app that wrote the file**. The new record carries the bound record's `content`,
  `size` and `modified_at` unchanged: `modified_at` declares when the content changed, and it did not. A value a host
  inferred is never such a change (F-2)."* The rest of F-3 stands. The no-bounce argument is unchanged, because a
  replica carries the corrected record as it is and observes nothing.

**A-D6-6 — a collision that changed no bytes is not two files.** `[MUST]`, with the mechanism owed in REVISION 3.17.
- Under the narrowed F-3, two devices can each change a declared field of one file without changing its bytes. Under
  `keep-both` as landed, that binds two records naming **one** content hash: a kept copy of bytes that never diverged.
  DRAFT 6's argument for skipping three-way (*"two sides that both changed a record both changed its bytes"*) was true
  only while F-3 forbade every other change.
- **The ruling:** for file records, `keep-both` keeps both only when the two sides' `content` differ. Otherwise the
  collision is merged field by field, as `three-way` would: different fields merge, and the same field changed two
  ways keeps the value the A-D6-5 order ranks first.
- *Owed:* REVISION 3.17 states `keep-both` as *three-way first, and keep both only where three-way conflicts on a field
  the type names* (FILES names `content`). That is one sentence beside the order field above, and it is what DRAFT 6's
  argument assumed.
- **`FILES-RULE-OUTRANKS-CONFIG`'s fixture is corrected.** *A `media_type` against a `modified_at`* is unreachable:
  no conforming write changes `modified_at` without the bytes. The arm becomes **a `media_type` correction on one
  device against a byte edit on the other**. That is reachable under the narrowed F-3, and it still collides on a path
  where both sides changed the record.

**`FILES-KEEP-BOTH`, a new arm.** Run the one-way road twice: once with the owner's head ordered first, and once with
it ordered second. Use any fixture that fixes the order: choose the edits' bytes, or plant a reversed order in a test
build. Under the landed order the second run churns, and under A-D6-5 both runs converge. **The arm is what shows that
A-D6-5 is needed.** It also runs `FILES-KEEP-BOTH` with both devices merging each other's pre-merge heads, the case
the first host named as unmeasured.

**Not changed, and why.** F-11 stands as written. A host whose shipped delivery road reconciles by a host-local rule is
in a transitional state that the host has named and owns. A convention describes the target, so it gets no sentence
here.

## Amendment 1 to DRAFT 5 (2026-11-13, kept for the record)

- **§6 `FILES-RULE-OUTRANKS-CONFIG`** is a collision with three arms. As DRAFT 5 worded it, a host with no per-call rule
  at all passed it: a merge consults a strategy only where both sides changed a path.
- **§6 `FILES-EDIT-APART`** no longer selects hosts by differing local defaults, a property F-13 removed.
- **§7 Q7** records the first one-kernel count and separates the other kernel's per-path minting out as a REVISION defect.

## What changed from DRAFT 4 (kept for the record)

- **F-13:** the agreed rule is passed on the `pull` as `strategy` and `deletion_resolution`, on every pull, never written
  as a `merge-config`. A merge config is peer-wide and its pattern is relative to the merging prefix, so DRAFT 4's
  *merge-config for the folder's prefix* named nothing; a host that built it held a peer-wide config for the length of
  the pull, outranked by any more specific config on the peer. Rests on `EXTENSION-REVISION` 3.17 H-7. The comparison is
  of effective rules. The note that `keep-both` is a `strategy` and never a `deletion_resolution`. DRAFT 4's *passes no
  per-call strategy* is removed: the per-call value is now the folder's rule.
- **F-11:** every version binds the deletion marker, by `commit` and by auto-version alike; road 2's reason is the
  record, not the backing.
- **F-7:** a mount is a backing behind the hub, never a road between peers.
- **§2a:** F-11's conflicts and F-13's rows name `pull`'s per-call rule.
- **§6:** `FILES-DELETE-TRAVELS` runs on both version roads; `FILES-RULE-OUTRANKS-CONFIG`, new.
- **§7 Q7:** the first measurements, and the count that decides it.

## What changed from DRAFT 3 (kept for the record)

- **F-13, new:** a folder's merge rule is a field of its record (`merge`, an `app/files/merge-rule`), applied only when
  both sides carry the same rule; otherwise a collision is a conflict entity. The values are narrowed to those that
  neither discard by byte order nor name code on one peer. Closes Q8; opens Q9 for `EXTENSION-REVISION`.
- **F-14, new:** `pull` converges the records and the bytes are a second leg by hash. Which bytes a device keeps is the
  device's, recorded off the folder, and a surface says per file whether they are here.
- **F-11:** says what `pull` converges, and that a host reaches it as one operation, because it cannot be assembled
  over dispatch.
- **F-7:** the share row no longer says bytes travel through `pull`. §4's fourth row is corrected the same way.
- **Renamed:** the attachment *history* is *versions*, and the *history grant* is the *versions grant*. F-12's
  realization no longer names `system/history` `query`, and §2a's recovery no longer names `EXTENSION-HISTORY`
  `rollback`; that extension is an audit a host may offer separately. `FILES-SHARE-NO-HISTORY` is
  `FILES-SHARE-NO-VERSIONS`.
- **F-1:** the record carries `merge`. The `.folder` reservation is at the folder's top level only; a host excludes the
  record from a folder's listing on purpose; and the rule says why a folder's record is inside its prefix while a
  directory's is at its own path.
- **§6:** `FILES-RULE-TRAVELS`, `FILES-RULE-IN-FLUX`, `FILES-BYTES-ELSEWHERE`, `FILES-DOT-FOLDER-DEPTH`;
  `FILES-EDIT-APART` runs between hosts whose defaults differ; `FILES-FOLDER-ID` names the record's address.
- **Terms, Configuration space** updated: one host choice removed (the merge rule), one named as the host's (which
  bytes a device keeps).

## What changed from DRAFT 2 (kept for the record)

- **F-12, new:** the history grant, separate from reading — by default between the person's own
  devices, by the person's act with another person — expressed on the share record and as policy entries. A reader
  without it has a live view.
- **§2a, new:** every rule mapped to the operations that discharge it. The tier line no longer says *"no required SDK
  surface"*: it says the rules rest on §2a. **Depends** adds core capabilities, subscription, inbox, continuation,
  history and the share convention.
- **F-4:** a segment is admitted by the core's path rules and nothing stricter. Q1 is answered.
- **§6:** `FILES-SHARE-NO-HISTORY`, `FILES-NAME-FLOOR`.
- **Terms, Configuration space** updated: one choice added, the person's.

**Amendment, 2026-11-11 (DRAFT 3 unchanged otherwise):** §7 **Q8**: where a folder's merge rule lives so every device
applies the same one. Filed with a lean; nothing in F-1–F-12 changes until two hosts run `FILES-EDIT-APART` against it.

## What changed from DRAFT 1 (kept for the record)

- **F-11, new:** a folder is kept current by `pull`; a delete is a version binding the deletion marker. A content mirror
  and a copy of the bridge's records are ruled out as roads, and a content mirror is a read-only view that is never
  presented as a share. The share row in §0 and F-7 points here.
- **F-9:** a file the person adds from this device is placed, not imported.
- **§3:** *this device*, *device* and *workspace* defined; *mount* excludes the compute host's sense; *share* excludes a
  content mirror.
- **§6:** `FILES-DELETE-TRAVELS` and `FILES-EDIT-APART`.
- **§7:** Q6 (*keep both*) and Q7 (auto-version and kept current at once).
- **Terms and Configuration space** updated to match.

### A5-5 — two corrections (2026-11-24)

- **The read grant names `get` only.** A5-1 named `system/tree` `get` and `list`. The tree handler has two operations,
  `get` and `put`, and a listing is a `get` of a trailing-slash path (`EXTENSION-TREE` §1). A `list` entry authorizes
  nothing. It is harmless beside `get`, and a grant naming `list` alone reads nothing. A5-1 is corrected in place.
- **Why the byte namespace was retired, kept as rationale.** A namespace that cannot be granted separately is not a
  boundary. A4-2's interim was right to keep folder bytes out of `system/content/`, and retiring it keeps that property
  in a stronger form: the folder's read grant **is** the byte grant, so no separately grantable namespace exists for
  anyone to grant by mistake.
