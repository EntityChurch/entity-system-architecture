# PROPOSAL — `APP-CONVENTION-FILES`: the person's files — a folder is an id with a label, a file is its bytes and nothing a disk observed, and every attachment hangs off the folder

**Status:** DRAFT 2 — 2026-11-09. **A prototype specification: build against it, and it is refined by amendment as
hosts build.** It folds once two independent hosts hold one folder between them through it. *DRAFT 2 is DRAFT 1 with
the road stated: a folder is kept current by `pull`, never by a content mirror, so a delete travels as a version does
(F-11). It also says a file the person adds from their own disk is placed, not imported (F-9), and gives *this device*,
*workspace* and *device* one meaning each (§3). §9 lists every change.*

**Tier:** applications (`specs/applications/`). **Format only.** It defines no handler and no operation, and it has no
kernel feature and no required SDK surface (`GUIDE-APPLICATION-DEVELOPMENT` §2).

**Proposes:** a new `APP-CONVENTION-FILES` (v0.1): the `files/` domain's structure, three types (`app/files/folder`,
`app/files/file`, `app/files/directory`), the rules a record must keep to travel between two of a person's devices, and
the glossary every host uses.

**Rests on:** `EXPLORATION-THE-APP-AS-A-TRANSFERABLE-UNIT-ONE-ENVELOPE-PER-PAYLOAD-PROFILE-AND-THE-THREE-THINGS-AN-APP-ASKS-FOR`
§7 (files and folders) · `EXPLORATION-SPIKE-FILES-FOLDERS-AND-THE-SWARM-WHAT-A-SYNC-FOLDER-IS-AND-WHAT-BITTORRENT-ALREADY-MAPS-TO`
§1 (the four nouns). This proposal answers the questions those two left open.

**Depends on:** `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a (the `files/` and `imports/` domains and their MUSTs) ·
`EXTENSION-TREE` (a path may hold an entity and have children) · `EXTENSION-CONTENT` §2 (blob and chunk) ·
`EXTENSION-IDENTITY` (agent certificates: which peers are the person's, F-1) · `EXTENSION-REVISION`, with `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
H-1, H-3 and H-4 (history keeps a folder's bytes; a share reads them; a merge admits only what was delivered).

**Changes, in other documents:** `DOMAIN-LOCAL-FILES` comes to depend on this convention (§5.1) · `APP-CONVENTION-APPLICATION`
§6 names the folder a slot is bound to (§5.2) · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a points here (§5.3).

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of a host that keeps a person's files, and of the filesystem bridge.
**Terms:** folder id — the opaque path segment that names a folder under `files/` and never changes (F-1)
**Terms:** folder record — the `app/files/folder` entity at `files/{id}/.folder`, carrying the label (F-1)
**Terms:** file record — the `app/files/file` entity bound at a file's path (F-2)
**Terms:** attachment, attachments — a binding that hangs off a folder: a mount, a share, an app slot, a history, a publication (F-7)
**Terms:** app slot — what `APP-CONVENTION-APPLICATION` §6.2 calls a mount slot: a standing grant over one folder, named by the app (F-7)
**Terms:** folder, folders — `files/{id}/` with its folder record; the hub (F-1)
**Terms:** folder prefix — the tree prefix `files/{id}/`, to which every attachment is bound (F-7)
**Terms:** mounted — a folder with one or more mounts; a mounted file is a file under one (F-7)
**Terms:** My files — a host's usual name for the place showing the person's folders; a presentation word, not a record (§3)
**Terms:** composed, decomposed — a name in Unicode Normalization Form C, and one in a decomposed form (F-4)
**Terms:** the person's devices, person devices — the peers of one identity; between them a folder keeps its id (F-1)
**Terms:** kept current — a folder whose versions are pulled from another peer and merged, by `EXTENSION-REVISION` `pull` (F-11)
**Terms:** content mirror — a copy of another peer's current files made by `fetch-diff` then `tree:merge`; it receives no delete (F-11)
**Terms:** this device — the disk of the machine in front of the person, and nothing else (§3)
**Terms:** person act, the person's act — something the person did, as opposed to something a host or app did on its own: placing, combining, accepting a share (F-1, F-7, F-9)
**Configuration space:** two choices removed, none added. Today a host chooses its own file record, and seven deployed
types are a file; after this, one record travels. And a host chooses how a folder is kept current on another peer; after
this, it is `pull` (F-11). No reach-cutting choice is touched.

---

## §0 In one page

**The person's files are the hub.** Everything that touches a person's data — a disk, another device, an app, a
history — attaches to a **folder**. The folder is the person's, held by their peer. The layers:

| layer | what it is | its authority | owned by |
|---|---|---|---|
| **content** | blobs and chunks, deduplicated, hash-verified. This is also the substrate a many-holder swarm would use, unchanged | the hash | `EXTENSION-CONTENT` |
| **the person's files** | `files/` → **folders** → file records and directories. **This document** | the peer | **here** |
| attachment: **mount** | a folder bound to a host directory | the disk, at the edge only | `DOMAIN-LOCAL-FILES` |
| attachment: **share** | a folder held by another peer, kept current in a direction — between the person's own devices too | the grant | `EXTENSION-REVISION` `pull` on the folder's prefix (F-11) |
| attachment: **app slot** | a folder granted to an app | the grant | `APP-CONVENTION-APPLICATION` §6.2, §6.4 |
| attachment: **history** | every change to a folder kept, with its bytes | the version DAG | `EXTENSION-REVISION` (auto-version) |
| attachment: **publication** | a folder offered beyond the people granted it | an explicit act | `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a, `APP-CONVENTION-SHARE` |
| **presentation** | a Files window, places, *My files*, *Open with* | — | **the host** |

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
  }
}
```

- **The record is inside the prefix, so it travels with the folder.** Everything an attachment carries, a share or a
  history, carries the label too, and a relabel on one device reaches the others. **The name `.folder` at the top of a
  folder is reserved for it**: no file is bound there, and a disk entry of that name at a mount's root is a conflict the
  bridge reports.
- **The id is opaque, minted when the folder is created, and never changes.** It MUST be a valid path segment. It MUST
  carry at least 128 bits from a random source, so that two of a person's devices creating folders while apart do not
  collide. It MUST NOT be derived from the label. A host MAY show the id when a folder has no record.
- **The id appears once: as the path segment.** The record does not repeat it. A record carrying its own id could
  disagree with the path it is bound at, and then a reader has two answers.
- **Renaming a folder rewrites the label and nothing else.** Every attachment (F-7) names the folder by its prefix, so a
  rename that moved the prefix would break each of them: the share, the app slot, the history, the mount.
- **Two folders with the same label are two folders.** Two devices that each create *Photos* while apart hold two
  folders after they meet, both labelled *Photos*. A host MAY offer to combine them. **It MUST NOT combine them without
  the person's act**, because a label is the person's word and not a statement that the contents are one.
- ⛔ **An id is adopted only from the person's own peers `[MUST]`.** A copy of one of the person's folders, arriving from
  another of the person's peers, keeps its id: that is what makes it the same folder. **"The person's peer" means a peer
  whose capability signer holds an agent certificate under the person's identity** (`EXTENSION-IDENTITY`). A peer id
  alone is not an identity, and one host may run an agent per identity it serves. A host that cannot verify that
  certificate treats the sender as anyone else. **A folder
  shared by anyone else is given a new id by the receiving host**, and the share maps the sender's prefix to it (`fetch`
  takes a `remote_prefix`). Otherwise a sender who learned the id of one of the recipient's folders could offer a folder
  under that id, and its history would be grafted onto a folder it has nothing to do with (`EXTENSION-REVISION` §8.7.3).

⚠ **Why not `files/{label}/`.** The exploration's lean was *a folder is a prefix*. It still is: `files/{id}/` is a
prefix. **What changes is that the top-level segment is not a name.** A label-keyed prefix fails twice at the cross-device
seam. A rename moves every path, and two same-named folders created apart merge silently on first contact. Within a folder
the name *is* the path (F-2), because nothing attaches to a sub-path by identity.

### F-2 — a file record is its bytes, and nothing a disk observed `[MUST]`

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
file neither changed, and a history records a version for it. **Where a bridge needs those values, it keeps them in its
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
  match (§5.5). So the loop stops after one bounce, but the bounce is a real change to every replica, and every history
  layered over the folder records it.
- F-2 removes the cause and F-3 removes the class. A record that changes only when the content does cannot bounce, and
  this holds for any field a future revision adds.

### F-4 — a name is one string on every device `[MUST]`

**A path segment in the person's files is valid UTF-8 in Unicode Normalization Form C**, and is compared as bytes.
Whoever binds a name normalizes it first: an app's write through the host, a host's own surface, a bridge indexing a
disk. A name that is not valid UTF-8 is refused (`DOMAIN-LOCAL-FILES` §10.2's `invalid_filename`). **No case folding,
anywhere**: `Notes` and `notes` are two files.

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
| **mount** | `DOMAIN-LOCAL-FILES` root mapping, with the folder's prefix as its tree prefix | A folder has zero, one or several mounts, including two on one host. **The mount's name is local**: the folder that travels is identified by its id and labelled by its record, never by a directory's basename. Disk observations stay in the bridge (F-2) |
| **share** | `EXTENSION-REVISION` on the folder's prefix, kept current by `pull` (F-11). Each side keeps its own copy in its own tree and pulls from the other. A direction is a grant, so a two-way share is **two grants**, one each way | Records and bytes both travel through `pull`. The bytes come through `fetch-entities`, which serves what is delivered into the prefix (H-3). **A mounted root under a history retains its chunks** (the v1.6 proposal, §2.2), so a shared mounted folder takes the same road |
| **app slot** | `APP-CONVENTION-APPLICATION` §6.2: a `grant-entry` whose `resources` is the folder's prefix. §6.4: the same, for one run | The app addresses `{slot}:/{relative path}` and never learns the id or the label |
| **history** | `system/revision/config` with `prefix` = the folder's prefix and `auto_version: true` | Every version's delivered bytes are retained with it (H-1). A shared folder has a history on each side, because the share rides it |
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
| what a refusal means. **A write refused is not a delete**, and an unreadable disk is not an empty one (the `DOMAIN-LOCAL-FILES` v1.6 proposal, §8) | how much is automatic and how much is asked, and when consent is asked (at grant or at first use) |
| what a grant reaches: the folder grant is the byte grant | which folders exist by default, and what they are labelled |
| **a sentence about another party**, which MUST be true of that party: *not available to you on this peer*, never *not installed*, from an absence; never *private* for a file whose blob a broad grant or a publication reaches (§4.2a) | wording that makes no claim about anyone |
| the security floors: F-6, `EXTENSION-REVISION` §8.6a, §4.2a's privacy MUSTs | whether to expose a history as *track changes*, as a repository to manage, or not at all |

### F-11 — a folder is kept current by `pull`, never by a content mirror `[MUST]`

**Keeping a folder the same on two peers is `EXTENSION-REVISION` `pull` on the folder's prefix**: `fetch`, then
`fetch-entities`, then `merge` (§4.4.8). It runs on demand, or standing, by a subscription on the other side's head
(§6.3). That holds between two of the person's devices and between two people (F-7). Everything a person expects of a
synced folder comes with that one road:

- **Edits** arrive as versions, and *same head hash* means *same files* (§7.2).
- **A delete is a version.** The deleting side's version binds the path to the canonical deletion marker
  (`ENTITY-NATIVE-TYPE-SYSTEM` §4.9). Mere absence is not deletion (§4.4.4). The receiving `merge` applies the marker as
  an unbind, so the file is gone on the other side too.
- **Delete against edit** is the prefix's `deletion_resolution` (§2.3). The default, `preserve-on-conflict`, keeps the
  edit.
- **A deleted file is recoverable** from every retained version before the delete, and a retained version keeps every
  byte it names (H-1).
- **Edit against edit** is the merge strategy (§2.3).

**[MUST NOT]** A host keeps a folder current by either of two other roads:

1. **A content mirror** — `fetch-diff` then `tree:merge` (§4.4.19). `EXTENSION-TREE` §5.4 makes a merge additive, so a
   file deleted on one side stays on the other. A delete is the one change a person most needs to travel, and it never
   does.
2. **Copying a disk bridge's records between peers.** The bridge's records describe a disk (F-2). Keeping a folder
   current through them works only while a disk is attached on both sides. It breaks for a folder held in a browser, and
   it holds every file twice.

**A content mirror is still a legitimate read-only view** of another party's files. **[MUST NOT]** A host presents one
as a share or as a folder that is kept current. The sentence a surface says about it is about another party (F-10):
*a copy, as of when it was taken*.

**Not ruled here:** a folder that is auto-versioned by its own writes and kept current from another peer at once.
`revision:merge`'s own tree writes would then be versioned on top of the other side's. That is the REVISION 3.17 draft's
open question (its §3a.3), and it is Q7 below. **It is the case a person's two devices are in**, so it is decided by two
hosts running `FILES-DELETE-TRAVELS` and `FILES-EDIT-APART` against each other, before it is worded.

## §3 The glossary — one set of words for every host

| word | means | is not |
|---|---|---|
| **file** | a file record at a path in a folder | a disk file (that is the bridge's), and not an app's projection of a file (`{slot}:/path` and a version) |
| **folder** | `files/{id}/`, with its label | a root mapping, a directory on a disk, or a *place* in a window |
| **directory** | a path inside a folder that has paths below it, or an empty-directory record | a folder: nothing attaches to a directory by identity |
| **mount** | a folder bound to a host directory | an **app slot**. ⚠ `APP-CONVENTION-APPLICATION`'s key `mounts` declares app slots; in this glossary *mount* unqualified is always the disk binding, never a descriptor a compute host loads |
| **this device** | the disk of the machine in front of the person | the person's files that happen to be stored on this machine. A surface that says *this device* for a place in the tree tells the person their files are on a disk they can take away |
| **device** | a person's word for one of their own peers (*my laptop*) | a host's facts about the machine it runs on |
| **workspace** | an app's own storage, outside the entity system (`APP-CONVENTION-APPLICATION` R17) | anything under `files/`. **Never a word for a folder** |
| **share** | a folder kept current with another peer, in a direction (F-11) | a publication (which has no audience), and a content mirror (which receives no delete) |
| **app slot** | a standing grant of one folder to one app | a path the app chose |
| **history** | the versions of a folder, with their bytes | a backup, which is a copy on another device |
| **import** | a subgraph staged under `imports/` until placed | anything the person made |
| **place** | a host's view over the tree (*My files*, *Saves*, *Offered*) | a container: a place shows records; it holds none |

**Two words to keep off a surface.** *Sync folder* names either a mount or a share depending on who says it, so say which
one. (*Kept on your other devices* is a share between the person's own devices, F-11.) *Delete*, for a person's data, means unbind: copies another party received are theirs (`APP-CONVENTION-FEED` §7.5).

## §4 The six configurations — the test that the split is right

These are the configurations a person means and could not say before the split. Each is built from F-1 and F-7 alone.

| configuration | what it means to a person | built from |
|---|---|---|
| folder, no attachment | notes kept in the system, no disk anywhere | F-1 |
| folder + one mount | *keep this directory in my files* | F-1 + mount |
| folder + mount + share | today's shared folder | + share |
| folder + share, **no mount** | two of my devices hold a folder neither puts on a disk | F-1 + share (H-3 carries the bytes) |
| folder + **two** mounts | one folder at two places on one host | two root mappings, one prefix; the mount name is local |
| folder + app slot | an app works in a folder it cannot name | F-1 + app slot |

**The fourth row needs no `get-request`.** Its bytes are in the content store, so `fetch-entities` under H-3 serves them.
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
its prefix. **The manifest key `mounts` stands**: it is wire surface that hosts and publishers are adopting, and §3 of
this document names the noun it declares.

### 5.3 `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a

Three sentences:
- *The structure of `files/` — folders, records, and what attaches to them — is `APP-CONVENTION-FILES`.*
- *Accepting a share from another person places it, as a new folder, so it is not an import* (F-7).
- The *who can read the bytes* paragraph gains the version-controlled road, as `EXTENSION-REVISION` 3.17 states it
  (§8.6a). The same grant table decides it.

## §6 What a check set must drive — requirements, not vectors

| id | requirement | mode |
|---|---|---|
| `FILES-FOLDER-ID` | a relabel changes only `files/{id}`'s record; every path under the folder, and every attachment, is unchanged | one host |
| `FILES-TWO-SAME-LABEL` | two folders created apart with one label are two folders after a share joins them | two peers |
| `FILES-RECORD-PORTABLE` | one file synced to a second device, then mounted on both, has **one entity hash** on both | two peers, one with a mount |
| `FILES-NO-BOUNCE` | a reverse write to a mount produces no tree write back from that mount | one bridge peer. **The falsifier for F-3** |
| `FILES-ONE-NAME` | a name written decomposed is bound composed on every host; a file created on a disk that decomposes names arrives at the other device under the name it was given; two disk names that compose to one are reported as a conflict | two peers, one decomposing disk |
| `FILES-BARE-HASH` ⛔ | a party binds, in a folder it may write, a record naming the hash of a file the peer holds in another folder that party cannot read. The record is listed as having no bytes, and no road (a host read, an app slot, `fetch-entities`) serves that file's bytes through the folder | one host, and two peers for the share road. **The falsifier for F-6** |
| `FILES-FOREIGN-ID` | a folder shared by another person under an id equal to one of the recipient's folders arrives as a new folder with a new id, and the existing folder is unchanged | two peers |
| `FILES-LABEL-TRAVELS` | a relabel on one of the person's devices is the label on the other after a pull | two peers |
| `FILES-TYPE-CHECK` | an entity of another type at a file path is reported as not a file record, never listed with a size | one host |
| `FILES-DELETE-TRAVELS` | a file deleted in a folder on one of the person's devices is unbound on the other after a `pull`, and its bytes are readable from the version before the delete on both | two peers. **The falsifier for F-11** |
| `FILES-EDIT-APART` | one device edits a file and the other deletes it while apart; after both pull, the edit survives under the default `deletion_resolution`, and both devices have one head hash | two peers |

## §7 Open — each with the question that decides it

| | open | decided by |
|---|---|---|
| **Q1** | A display name that is not a legal path segment | does any filename a person actually uses fail the core's segment rules? If none does, there is nothing to solve |
| **Q2** | An executable bit for a source tree | does a fork of an app's source (`APP-CONVENTION-APPLICATION` DRAFT 5's source dataset) need one to build? |
| **Q3** | Whether a directory record survives its last file being removed | do two hosts disagree observably about an empty directory after a share? That is check `FILES-RECORD-PORTABLE`'s shape, applied to directories |
| **Q4** | The folder id's form beyond its floor | does anything parse it? F-1 says nothing may |
| **Q5** | Whether a share's direction belongs in a record of this convention or only in the grants | can a person's second device show *this folder is shared with X* from the grants alone? |
| **Q6** | Whether *keep both* is the default when two devices edit one file apart | what people expect from file sync is two files, not a chosen winner. Does a merge strategy that keeps both exist in two hosts, and does it converge to one head? |
| **Q7** | A folder auto-versioned by its own writes and kept current from another peer at once (F-11) | `FILES-DELETE-TRAVELS` and `FILES-EDIT-APART`, run between two hosts with auto-version on: one version or two per merge, and one head hash or a fork? |

## §8 What builds against this draft

- **A host with no disk** (a browser host): the three records, F-1 to F-6 and F-8, and history on the files prefix. A
  host that already plans *My files* as the root and a Files window with folders is building this document; it needs
  only the type tags and the delivery rule.
- **A host with a disk** (a desktop host): the same records, plus the mount through the `DOMAIN-LOCAL-FILES` v1.6
  proposal (DRAFT 4 §11a), and a share record that references a folder by prefix rather than carrying a host directory. A
  provisional folder type with an `id` field becomes `app/files/folder` at `.folder`, without the field.
- **App publishers**: nothing. An app sees a slot and a path.
- **The reference implementations**: nothing in this document. H-3 and H-4 are REVISION's, and the bridge's record
  change is the `DOMAIN-LOCAL-FILES` v1.6 proposal's (DRAFT 4).

## §9 What changed from DRAFT 1

- **F-11, new:** a folder is kept current by `pull`; a delete is a version binding the deletion marker. A content mirror
  and a copy of the bridge's records are ruled out as roads, and a content mirror is a read-only view that is never
  presented as a share. The share row in §0 and F-7 points here.
- **F-9:** a file the person adds from this device is placed, not imported.
- **§3:** *this device*, *device* and *workspace* defined; *mount* excludes the compute host's sense; *share* excludes a
  content mirror.
- **§6:** `FILES-DELETE-TRAVELS` and `FILES-EDIT-APART`.
- **§7:** Q6 (*keep both*) and Q7 (auto-version and kept current at once).
- **Terms and Configuration space** updated to match.
