# PROPOSAL — `APP-CONVENTION-REPOS`: a repository is a revision-versioned prefix, a signed head, and the commit metadata the revision extension defers

**Status:** DRAFT 1 — 2026-11-28. **A prototype specification: build against it, and it is refined by
amendment as hosts build.** It folds once two independent implementations exchange a repository through
it.

> **Under review (2026-12-04), read before building §2.1 and §3.2:** DRAFT 2 drops the head pin (§3.2). A reader
> learns a repository's refs by asking its author (`EXTENSION-REVISION` §6.3, §4.4.6), in a response the author signs
> (core §3.3); statically, the refs sit under the published root. §2.1's *circular* argument does not hold, but its
> conclusion does, for another reason: commit records inside the versioned prefix break §7.2's convergence of
> concurrent merges. See `EXPLORATION-REPOSITORIES-FORKS-AND-BUILDS-READ-FROM-SOURCE-WHAT-EXISTS-WHAT-THE-FIELD-LEARNED-AND-THE-SIX-DESIGN-QUESTIONS` §13.

**Kind**: proposal · **Authority**: non-binding until folded; the MUSTs below bind the specification this
proposes, not any shipped binary · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever publishes a repository, whoever consumes one, and the build track.
**Tier:** applications (`specs/applications/`). **Format only** — it defines no operation, no wire change
and no new extension. **Every rule rests on operations the substrate already specifies, and §5 lists
them** (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0).

**Proposes:** a new `specs/applications/APP-CONVENTION-REPOS.md`.

**Why it exists, in one sentence.** `EXTENSION-REVISION` §2.1 defines a version entry as **two fields**
— `{ root, parents }`, carrying **no author, no timestamp, no message and no signature** — and states
where the rest went: *"Metadata is tree content. Commit metadata (author, timestamp, message) is stored
as entities at paths in the tree, **managed by application convention.**"* **No application convention
was ever written.** An implementation reached the same hole independently and deferred it in those words
— *"application-level metadata can be stored as a separate entity that references this version hash,
**once we decide where to bind it**"* — and nobody decided. **This proposal decides it, and adds the one
other thing a published repository needs: a head somebody signed.**

**Rests on:**
`EXPLORATION-THE-SOURCE-DOOR-IS-A-BARE-HASH-FETCH-THE-REPO-NOUN-IS-FOUR-SEPARABLE-LAYERS-AND-A-THIRD-RADICLE-DISCLOSURE-IS-A-CONFORMANCE-RULE`
§3A (the derivation; register `SC-12`…`SC-16`) ·
`EXPLORATION-SPIKE-REPO-BUILD-ENVIRONMENT-SOURCE-TO-ARTIFACT-TO-RUNNING-MACHINE-AND-THE-VM-THAT-IS-ALREADY-A-TREE`
§1 (the repo record's first sketch) ·
`EXPLORATION-FEDERATED-REPOSITORIES-RADICLE-FORGEFED-AND-TWO-CVES-IN-OUR-OWN-DESIGN-SPACE` (the two
signed-reference failures §4.2 is written against).

**Depends on (each authoritative for its own rules):** `EXTENSION-REVISION` §2.1, §3.1 (the DAG and the
refs) · `EXTENSION-TREE` (the snapshot a `root` names) · `EXTENSION-CONTENT` (the bytes) ·
`SYSTEM-DATA-EXCHANGE` v0.3 §1–§2 (closure, and the republication rules §6 rests on entirely) ·
`APP-CONVENTION-SEMANTIC-CONTENT-SITE` §2, §6.0, §6.1 (the pin this generalizes, and `.entsite`) ·
`APP-CONVENTION-FEED` §4, §5, §6 (the three set shapes) · `APP-CONVENTION-REFERENCE` §2.1 (`peer-id`,
the reference atoms) · `EXTENSION-SUBSTITUTE` §7.1 (how a consumer that holds a hash gets the bytes) ·
`PROPOSAL-EXTENSION-PACKAGE` §3 (`source_ref`, which §7 binds to).

**Configuration space:** no change. This convention adds no choice a peer makes.

**Terms:** repository — a revision-versioned tree prefix, plus the records in §3 that say what it is
**Terms:** commit record — the author, message and time for one version entry; §3.3. **Never a second DAG**
**Terms:** head pin — a publisher's signed claim that one version is a named branch's current one; §3.2
**Terms:** repo catalog — a publisher's list of the repositories it publishes; §3.4
**Terms:** patch series — an ordered, bounded, complete set of version entries offered for merge; §6.2

---

## §0 What this is, and what it deliberately is not

**It is three records and one rule.** The DAG, the merge, the refs, the bytes, the transfer and the
serialization are all specified elsewhere and are cited, never restated. **What is new here is only the
part the substrate deliberately left to a convention**, which is: *who made this version, what did they
say about it, which version is current, and what is this prefix called.*

**It is not a forge.** §6 states how third-party contributions work, because the mechanism is already
specified and leaving it unsaid would invite a second answer — but **issues, reviews, labels and
comments are out of DRAFT 1** (§9.1), and nothing here blocks them.

**It introduces no second history.** ⛔ **The version DAG is the only history.** A commit record is a
*leaf annotation* on a version entry, never a link in a chain, and §3.3's rules exist to keep it that
way. **Two DAGs that can disagree is the failure this section names in advance.**

## §1 The three properties everything else follows from

**1. The version DAG is the history, and it is unsigned on purpose.** A version entry is
`{ root, parents }`, content-addressed, with parents sorted by hash so *"two peers using the same
`content_hash_format` and performing the same merge produce the exact same version entry hash"*
(`EXTENSION-REVISION` §2.1). **That determinism is why the entry carries no author and no time:** either
field would make the same logical merge produce different hashes on two peers. ⇒ **[MUST NOT]** This
convention adds any field to a version entry, and **[MUST NOT]** a commit record is required for a
version entry to be valid.

**2. The author is the namespace, and a commit is attributed by a detached signature.** A commit record
lives under the peer that wrote it and is signed at the invariant pointer
`/{signer_peer_id}/system/signature/{target_hash_hex}`, which *"verifies with no key distribution and no
second fetch"* and so **survives detachment from the author's root** (`SYSTEM-DATA-EXCHANGE` §2.2). ⇒ a
commit carried by a third party is still that author's commit, and one whose signature cannot be
obtained is **unattributed**, never attributed to whoever served it (§2.3 rule 3 there).

**3. A publisher's claim about *which* version is current is a separate, signed thing.** The DAG says
what descends from what; it cannot say *what I am shipping*. That is the head pin (§3.2), and it is the
only mutable record this convention has.

## §2 Placement

**[MUST]** A repository's published records live under the publisher's `app/repos/` tree namespace, and
this convention declares that namespace as the one it owns
(`GUIDE-APPLICATION-DEVELOPMENT` §2.3). ⚠ `app/repos/…` also spells this convention's type tags; **the
type-tag namespace and the tree-path namespace are two namespaces with one spelling**, as the feed
convention states for its own.

| record | path | mutable? |
|---|---|---|
| the repo catalog (§3.4) | `app/repos/catalog` | **yes** — the one mutable pointer |
| a repository record (§3.1) | `app/repos/{repo_id}/repo` | yes, rarely |
| a head pin (§3.2) | `app/repos/{repo_id}/heads/{branch}` | **yes**, and it is signed |
| a commit record (§3.3) | `app/repos/{repo_id}/commits/{version_hash_hex}` | **no** — immutable once written |
| the log index (§5.1) | `app/repos/{repo_id}/log`, pages at `…/log/{page}` | append-mostly |

**[MUST]** `repo_id` matches `[a-z0-9]+(-[a-z0-9]+)*`, and is unique within the publisher. A
repository's identity is `{publisher, repo_id}`, exactly as an app's is `{publisher, id}`.

### 2.1 ⛔ The committed prefix and the records are DISJOINT, and this corrects a sketch in our own text

**[MUST NOT]** Any record in the table above is bound inside the tree prefix the repository versions.

**`EXTENSION-REVISION` §10.1 sketches the opposite** and should be read as superseded for this purpose:
it suggests storing author, timestamp and message *"as metadata entities at paths in the tree … e.g.
`.meta/{version_hash}/{peer_id}/`."* **Read as a path inside the versioned prefix, that is circular and
cannot work:** the record for version *N* describes *N*, so writing it into the versioned tree produces
*N+1*, whose record produces *N+2*. The metadata never catches up, and every commit is followed by a
commit about the previous commit.

⇒ **the records sit beside the versioned prefix, not inside it** — which is also what makes a version
entry's determinism (§1.1) survive: the tree a version names is the project's content and nothing else.

> **This is a finding against `EXTENSION-REVISION` §10.1, not a disagreement with it.** The sketch is
> ambiguous rather than wrong — `.meta/` *could* be a sibling prefix — **and the ambiguity is load-bearing,
> because it is precisely where the one implementation that reached this point stopped.** §10.1 should
> say which, and that is a one-sentence hygiene change to that document, routed separately.

## §3 The records

### 3.1 `app/repos/repo` — what this prefix is

```cddl
repo = {
  publisher:        peer-id,            ; who signs the heads (§3.2)
  id:               repo-id,
  name:             tstr,               ; human-facing
  ? description:    tstr,
  prefix:           tstr,               ; the versioned tree prefix, e.g. "wt/" — §3.1.1
  default_branch:   branch-name,        ; the branch a consumer takes when it was given no other
  ? readme:         tstr,               ; a path INSIDE `prefix`, relative to it
  ? license:        tstr,               ; an SPDX identifier, or a path inside `prefix`
  ? upstream:       pinned-ref,         ; §4.3 — set when this repository is a fork
}

repo-id     = tstr .regexp "[a-z0-9]+(-[a-z0-9]+)*"
branch-name = tstr .regexp "[a-z0-9]+([._-][a-z0-9]+)*"
```

`peer-id` and `pinned-ref` are **imported** from `APP-CONVENTION-REFERENCE` §2.1, not defined here.

#### 3.1.1 `prefix` is declared because it is not derivable

A repository versions *a prefix*, not a whole peer, and the prefix is the publisher's choice — the one
shipped implementation picked `wt/` and recorded why: a dedicated prefix *"keeps the peer's namespace
open for non-vcs entities (capability grants, handler registrations, etc.) that bootstrap installs at
peer construction time."* **That reasoning is correct and generalizes**, so the prefix is declared rather
than fixed. **[MUST]** A consumer reads `prefix` and never assumes one.

### 3.2 `app/repos/head-pin` — which version is current, and who says so

```cddl
head-pin = {                            ; type = app/repos/head-pin
  repo:      repo-id,
  branch:    branch-name,
  version:   content-hash,              ; a system/revision/entry hash — NOT a tree root
  ? prior:   content-hash,              ; the head this one replaces; absent only on the first
}
```

**[MUST]** The pin is signed by the publisher's identity-entity, and **[MUST]** the signature target is
the canonical encoding of the pin entity's `(type, data)` — **the same canonical bytes its content hash
is computed over.** *One signing surface*, and no ad-hoc concatenation. This is
`APP-CONVENTION-SEMANTIC-CONTENT-SITE` §2's signing contract, unchanged, and that document is the
authority for it.

#### 3.2.1 ⭐ Why there is no `seq`, and why this is stronger than the site pin's

A signed assertion over a mutable coordinate must bind three things or it is portable to contexts where
it is false: **the coordinate** (so it cannot be grafted into another repository), **the target**, and
**a predecessor** (so an older valid assertion cannot be replayed). The site pin binds the first two and
approximates the third with a monotonic `seq`, verifiers taking the highest valid one. **A deployed forge
disclosed a replay vulnerability against exactly that shape, and its fix was a parent pointer, not a
counter.**

**Here the predecessor is free twice over**, which is why `seq` is absent:

1. **`version` names a revision, and a revision carries its own ancestry in `parents`.** So *"is this
   newer?"* is answerable from the DAG, structurally, with no counter to trust.
2. `prior` makes the pin's *own* succession explicit, so a verifier holding pin *N* rejects a pin whose
   `prior` is not the head it knows — without needing the DAG at all.

**And the coordinate is bound by the path**, because a tree path is absolute and begins with the
peer-id: a pin at `/{alice}/app/repos/{id}/heads/main` **cannot be grafted into another publisher's
namespace**, and a verifier requires `signer == the path's first segment`.

#### 3.2.2 **[MUST]** Descent, not recency — *different, not newer*

**[MUST]** A consumer holding version *V* and offered a head *W* checks whether *W* descends from *V* in
the version DAG. **If it does not, *W* is DIFFERENT, NOT NEWER**, and **[MUST NOT]** a consumer presents
it as an update or takes it as one silently.

**This is not new and is not this convention's invention.** It is `APP-CONVENTION-APPLICATION` §2.5's
rule, which exists *"because a stale or withheld catalog must not be able to offer a silent rollback"* —
**and a publication time is not evidence of freshness** (`EXTENSION-TREE` §3.3a). Here it is the same
rule over a DAG that can actually answer the question, where the app convention's single-parent
`replaces` chain could only answer it linearly.

### 3.3 `app/repos/commit` — the metadata the revision extension defers

```cddl
commit = {                              ; type = app/repos/commit
  version:     content-hash,            ; THE system/revision/entry this annotates
  author:      peer-id,                 ; and MUST equal the signer — §3.3.1
  ? message:   tstr,
  ? authored_at: uint,                  ; ms since epoch, the AUTHOR's clock — §3.3.2
  ? committer: peer-id,                 ; set only when it differs from `author`
}
```

**[MUST]** It is bound at `app/repos/{repo_id}/commits/{version_hash_hex}` **under the peer that wrote
it**, where `version_hash_hex` is the lowercase hex of `version`. **The key is derived from the thing it
describes**, so any reader holding a version hash constructs the path without being told it.

#### 3.3.1 **[MUST]** Attribution is the signature, never the field

**[MUST]** A commit record carries a detached signature at
`/{author}/system/signature/{commit_hash_hex}`, and **[MUST]** a reader attributes the commit by
verifying that signature against `author`. **[MUST NOT]** A reader attributes a commit record whose
signature it cannot obtain — it presents it as **unattributed**, and **[MUST NOT]** attributes it to the
publisher, the repository owner, or whoever served it.

> **This is `SYSTEM-DATA-EXCHANGE` §2.3 rules 2 and 3 over this record**, and it is what makes a
> multi-author history work with no server: **Alice's commit records live under Alice and are signed by
> Alice**, wherever they are carried. A publisher aggregating contributions republishes the bytes and the
> signatures and **cannot author in a contributor's name** — *"you do not hold their key; you cannot
> author in their name; you cannot alter a byte without the signature failing."*

#### 3.3.2 `authored_at` orders nothing

**[MUST NOT]** A reader relies on `authored_at` for correctness, ordering or freshness. **The DAG orders
commits**; this field is what a person is shown on a line they read. *(The feed convention says the same
of `created_at`, and the app convention of `taken_at`; this is that rule, not a third one.)*

#### 3.3.3 **[MUST NOT]** A commit record is never a link in a chain

**[MUST NOT]** A commit record names another commit record, carries parents, or is required to resolve
before a version entry can be read. **[MUST]** A version entry with no commit record anywhere is a valid
version with an unknown author and no message.

> **Why this is a MUST NOT and not a style note.** A commit record that pointed at other commit records
> would be a second history, parallel to the DAG, able to disagree with it — and nothing would detect the
> disagreement, because both would verify. **The DAG is the history; this record is a leaf.**

### 3.4 `app/repos/catalog` — a publisher's list

```cddl
catalog = {                             ; type = app/repos/catalog
  content_namespace: tstr,              ; where the blobs these repositories name are bound
  entries: [* catalog-entry],
}
catalog-entry = {
  id:            repo-id,
  repo:          content-hash,          ; the current `app/repos/repo` record. AUTHORITATIVE
  ? name:        tstr,                  ; a display copy, so a browser lists without fetching each
  ? description: tstr,
}
```

**[MUST NOT]** A catalog lists one `id` twice. **[MUST]** A reader meeting a duplicated `id` treats it as
a publisher error **for that `id` only** — that repository is shown as broken rather than as either
entry, and every other entry is read normally. *(The app convention's §2.4 rule, for its reason:
refusing the whole catalog lets one bad row hide every other repository.)*

**[MUST]** Per `SYSTEM-DATA-EXCHANGE` §2.5's test, this convention states which side each of its
collections falls on:

| collection | grows with | side |
|---|---|---|
| `catalog.entries` | **the publisher adding repositories** | **author-bounded** — a flat list is correct |
| `repo` fields, `heads/` | the publisher | author-bounded |
| **the log (§5.1)** | **the history, forever** | ⛔ **unbounded — bounded head plus key-addressed pages** |
| **a patch queue (§6.3)** | **how many parties contributed** | ⛔ **unbounded — paged** |

## §4 Cloning, holding and forking — all three already exist

**[MUST NOT]** This convention introduces an operation for any of the three.

### 4.1 Clone is a fetch, and the route is already specified

A consumer that holds a head pin holds a version hash, and from there **a refs-walk reaches everything**:
version → `parents` → `root` → the trie → the leaves. Every step is a content-addressed fetch, and
`EXTENSION-SUBSTITUTE` §7.1's **Mechanism A** is exactly that path — *"if a consumer already knows the
hash it wants (from a prior conversation, a signed link, an out-of-band share, **or a refs-walk from a
known root**), it fetches via A without the publisher ever publishing a manifest"*, building
`content_url_prefix + content_layout + H`, hash-verifying (**MUST**) and ingesting.

⇒ **a repository published as static objects at a content-addressed route is a Mechanism-A substitute
source, and a clone is a refs-walk against it.** Nothing here is new.

### 4.2 A bundle is `.entsite`'s shape with one constraint changed

**[MUST]** A single-file repository bundle is the core's materialized envelope, packaged per
`APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0, with that section's three constraints and **one
substitution** in the first:

| §6.0 constraint | here |
|---|---|
| 1. `root` is a **site subtree root**, and MUST equal `pin.root` when a pin travels | **`root` is a `system/revision/entry` hash**, and **MUST** equal the head pin's `version` when a pin travels |
| 2. `included` is **closure-complete** | unchanged — and for a repository the closure **[MUST]** include the version entries reachable through `parents` to the depth the bundle claims, every trie node, and every leaf blob with its chunk closure |
| 3. **canonical encoding only**, so the same input is byte-identical across implementations | unchanged, and **this is the property the build track needs** |

**[MUST]** §6.1's canonical chunker parameterization applies unchanged. **Its reproducible-publish
check — one fixture, two publishers, an identical root — is this convention's too**, and §8 claims no
conformance without it.

> ⭐ **A bundle that carries only the head version and its tree, with `parents` not followed, is a
> SNAPSHOT and [MUST NOT] be called a repository bundle.** It is a legitimate and useful object — §7
> is built on it — but a consumer **[MUST]** be able to tell which it received, so **[MUST]** a bundle
> states the ancestry depth it carries (§4.2.1).

#### 4.2.1 **[MUST]** A bundle states what it carries

**[MUST]** A repository bundle declares `ancestry: "full"` or `ancestry: { depth: uint }`, and
**[MUST NOT]** a consumer assumes full history from a bundle that does not say so. **A truncated
history is honest; a truncated history presented as complete is the omission `SYSTEM-DATA-EXCHANGE`
§2.3 rule 4 forbids** — *"a republished set can OMIT but never SUBSTITUTE."*

### 4.3 A fork names what it forked, and nothing is copied

**A fork is a new repository whose `repo.upstream` names the one it came from**, and whose first head is
a version that descends from an upstream version. **No bytes move:** the new repository's references bind
the same content blobs, which the content store dedups — *"a fork of a held closure binds new references
to the same blobs and signs a new release over them"* (`APP-CONVENTION-APPLICATION` Amendment 3, over its
own noun). **[MUST NOT]** A fork is presented as the upstream, and **[MUST]** the fork's heads are signed
by the fork's publisher.

## §5 The log, and why it is an index rather than a walk

### 5.1 **[MUST]** The log is a bounded head plus key-addressed pages

```cddl
log-head = { type: "app/repos/log-head", data: {
  repo: repo-id, current: uint, ? oldest: uint, updated_at: uint } }
log-page = { type: "app/repos/log-page", data: {
  page: uint,                           ; MUST equal its key
  versions: [* content-hash],           ; newest-first within the page, as ordered by the publisher
  updated_at: uint } }
```

**Why an index at all, and the reason is not convenience.** *"Verifying a known region of a published
tree costs the tree's depth. But **discovering what is new under a prefix costs the whole tree**, because
the trie is keyed by hash bits rather than by path locality"* (`APP-CONVENTION-FEED` §4.1). **That is
true of commits identically**, so the log *"is a prerequisite of the reader loop rather than a later
optimization."*

**[MUST]** Pages are addressed by key, never chained by hash; **[MUST NOT]** they are renumbered, merged
or compacted; **[MUST NOT]** a producer emits an unbounded page and **[MUST NOT]** a reader assumes a
page size. **The reasons are `APP-CONVENTION-FEED` §4.3's and are not restated**: a hash back-chain makes
removing one entry republish the archive, and renumbering invalidates every reader's cursor.

### 5.2 ⛔ **[MUST NOT]** The log is the authority

**[MUST NOT]** A reader treats the log as authoritative for what the history contains. **[MUST]** A
reader that cannot fetch it walks `parents` from the head — slower, same answer — and **[MUST NOT]**
rejects a version for being unlisted.

> **Floor obligation, and it closes the same hole the feed convention's does:** were the log
> authoritative, it would be **a place for a publisher to lie by omission about its own history**, and a
> reader would have no way to tell an omission from an absence. **Here the DAG makes the lie detectable**,
> which is strictly better than the feed case — `parents` is a cryptographic chain, so a version omitted
> from the log is still reachable from any descendant.

## §6 Contributions — the mechanism is specified; DRAFT 1 adds only the shape

**[MUST NOT]** An implementation builds a second answer to any of this. `SYSTEM-DATA-EXCHANGE` §1–§2 is
the authority and the rules below are its instance.

### 6.1 The closure split is what makes this work without a server

| layer | closed? | here |
|---|---|---|
| **entry** — verify, attribute, render | **YES**, one code path | a **version entry** and a **commit record**: verified and attributed identically whoever served them |
| **set** — how a reader finds them | **NO** | **a head pin is the publisher's and only the publisher may sign it**; a gathered patch queue is the gatherer's |

**[MUST NOT]** A peer publishes, under its own namespace, another publisher's **head pin** — *"MUST NOT
publish, under its own namespace, an author's own set-layer object over content that author did not place
there."* **[MAY]** A peer publish a gathered queue of contributions (§6.3) and its own head pins for its
own fork.

### 6.2 A patch series is a collection

**A patch series is `APP-CONVENTION-FEED` §5's collection**, and it passes that section's test exactly:
bounded, complete, and **the order is authored and is part of the content** — *"a collection re-sorted is
a different collection."*

```cddl
patch-series = {                        ; type = app/repos/patch-series
  target:      pinned-ref,              ; the repository and the version this applies onto
  versions:    [+ content-hash],        ; ORDERED, and the order is content
  ? title:     tstr,
  ? note:      tstr,
}
```

**[MUST]** A consumer applies `versions` in the order given. **[MUST NOT]** A series is reordered,
deduplicated or merged by a carrier.

### 6.3 A patch queue is a mirror

**[MUST]** A gathered view of *"every series offered against this repository"* is
`APP-CONVENTION-FEED` §6's **mirror** over the repository as its coordinate, in the **gatherer's**
namespace, **paged in gather order**, with that section's rules unchanged — including **[MUST]**
`gathered_at` derived from the gathered set and never from a clock, so **re-gathering an unchanged
subject is a no-op** rather than republishing a root.

> ⭐ **This is the piece every comparable system lacks.** A gathered queue is itself gatherable — the
> fixed point is `gathered → gathered` — so ***who collects the contributions has no privileged
> answer.*** A repository owner's queue, a contributor's queue and a bystander's queue are one type, and
> a reader consumes all three with one code path.

## §7 The build chain — what a build is handed, and what it hands back

**This section is the reason the convention is wanted now, and it adds no record.**

**[MUST]** A `source_ref` naming a repository version is
`{ subgraph_type: "revision", hash: <version> }` per `PROPOSAL-EXTENSION-PACKAGE` §3. ⇒ **a build input
is a version hash**, the bytes arrive by §4.1's route, and the build's record is that proposal's
`build-provenance` attestation over the artifact, carrying this `source_ref`.

**[MUST NOT]** A build input is named by the hash of an archive of a tree. An archive's hash names **one
serialization**: change one file and the name moves wholesale, every byte re-ships, and two versions
sharing almost all their content **share nothing in the store** — against `tree = path → hash` and
content-store dedup. **An archive is a lowering of a version (§4.2), never its name.**

**A foreign commit id travels as evidence, not as the name.** **[MAY]** A commit record or a bundle carry
the upstream version-control identifier it was imported from; **[MUST]** it be checked against the
imported bytes where the import format carries it, and **[MUST NOT]** it be used as the content name.

## §5a Realization — what each rule rests on

| § | rule | rests on |
|---|---|---|
| §1.1 | the DAG is the history; no field added | `EXTENSION-REVISION` §2.1 — `revision:commit`, `revision:log` |
| §2 | placement under `app/repos/` | core tree put/get at a declared app namespace |
| §3.2 | the head pin, signed, one signing surface | `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §2; `EXTENSION-IDENTITY` |
| §3.2.2 | descent, not recency | `EXTENSION-REVISION` §3.2 DAG traversal, §3.3 common ancestor |
| §3.3.1 | attribution by detached signature | `SYSTEM-DATA-EXCHANGE` §2.2, §2.2.1; the invariant pointer |
| §4.1 | clone | `EXTENSION-SUBSTITUTE` §7.1 Mechanism A; `EXTENSION-CONTENT` |
| §4.2 | the bundle | `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.0, §6.1; the core's materialized envelope |
| §4.3 | fork | content-store dedup; nothing else |
| §5.1 | the paged log | `APP-CONVENTION-FEED` §4.2–§4.3; `SYSTEM-DATA-EXCHANGE` §2.5 |
| §6 | contributions | `SYSTEM-DATA-EXCHANGE` §1.1–§1.2, §2.3; `APP-CONVENTION-FEED` §5, §6 |
| §7 | the build input | `PROPOSAL-EXTENSION-PACKAGE` §3 |

**Nothing in this table is at rung 7 of `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0.** §3.1, §3.2 and
§3.3 are **rung 4** — *a record two hosts must agree on* — and every other row is rung 1 or rung 2.

## §8 Conformance — what a check must discriminate

**[MUST]** An implementation claiming this convention discriminates:

| # | check |
|---|---|
| C1 | a head pin whose signature verifies against the publisher **vs** one signed by anyone else — **refused** |
| C2 | a head pin at one publisher's path **vs** the same bytes under another's — **the second is refused**, `signer == path's first segment` |
| C3 | a pin whose `prior` is the held head **vs** one whose `prior` is older — **the second is a replay and is refused** |
| C4 | an offered head that **descends** from the held version **vs** one that does not — *newer* vs ***different*** (§3.2.2) |
| C5 | a commit record with an obtainable signature **vs** without — **attributed vs UNATTRIBUTED**, never attributed to the server |
| C6 | a commit record whose `author` ≠ its signer — **refused** |
| C7 | a version entry with no commit record — **valid**, unknown author (§3.3.3) |
| C8 | a version **omitted from the log but reachable from a descendant** — **accepted** (§5.2) |
| C9 | a bundle declaring `ancestry: full` **vs** a depth **vs** one declaring neither — the third is **not a repository bundle** (§4.2.1) |
| C10 | ⭐ **two publishers bundling one fixture repository produce an identical root** — §6.1's reproducible-publish check, over a revision root |
| C11 | a patch series applied in its given order **vs** reordered — a carrier that reorders is **non-conformant** (§6.2) |
| C12 | a re-gather of an unchanged patch queue **does not move the mirror head's hash** (§6.3) |

⛔ **Not ratifiable on prose.** Per the corpus's own rule, **a normative claim about what bytes a route
returns or what a name resolves to is not validated until a cross-implementation run exercises it.**
C10 and C2 are the two that cannot be reviewed into correctness. **The honest state of this draft is:
authored; not yet exercised.**

## §9 Out of DRAFT 1, deliberately

### 9.1 Issues, reviews, comments, labels
**The mechanism is §6's and needs nothing new** — an issue is an entry, a thread is a mirror over a
coordinate. **What is missing is the vocabulary**, and vocabulary written before anyone files an issue is
vocabulary written from imagination. **It goes in when a second party needs to file one.** The
ForgeFed vocabulary is the best available map of what that tier eventually needs, and is freely licensed.

### 9.2 Push
**Deliberately absent.** A contributor publishes in **their own** namespace and the repository publisher
gathers (§6.3) — *that is what push is for, with no write access to anyone else's tree.* **A write into
another peer's namespace is not this convention's to invent**, and §6.1's prohibition is the reason.

### 9.3 Branches beyond the declared set, tags, and `.gitignore` semantics
`EXTENSION-REVISION` §3.1 already ships `{H}/branches/{name}` and `{H}/tags/{name}` as peer-local refs;
**what this convention adds is only the *published, signed* head per branch** (§3.2). A published tag
record is a one-field addition and is deferred until something needs it. Ignore semantics are the
implementation's.

### 9.4 The `bridge/` prefix for a Git bridge
`EXTENSION-REVISION` §10.2 states that the bridge is *"planned — not yet authored"* and that **the first
bridge specification authored settles the prefix**, which the corpus currently spells two ways. **This is
not that specification** and does not settle it.

## §10 Open questions

| # | question | whose |
|---|---|---|
| Q1 | Should `repo.prefix` be allowed to be `""` (version the whole peer)? The one shipped implementation argues no, for a stated reason (§3.1.1). **Recommend: forbid it in DRAFT 1**, and revisit if a peer-per-repo deployment wants it | arch, on an implementation's report |
| Q2 | A repository's identity is `{publisher, repo_id}`. **Should a repository have a content-addressed identity independent of its publisher**, so a fork can claim common ancestry with no shared publisher? `repo.upstream` covers the practical case; a RID-shaped identity is the alternative, and the archive holds a sketch of one | arch |
| Q3 | Does a head pin need to cover **more than one branch at a time**, so a publisher's branches move atomically? One pin per branch is DRAFT 1's answer and is simpler | an implementation that ships branches |
| Q4 | `committer` is in §3.3 for the rebase/relay case. **Is it earned?** No implementation has needed it. **Recommend: cut it in DRAFT 2 unless something asks** | arch |
| Q5 | Where does a **signed substitute-entry** for a published repository come from? Mechanism A's trust contract requires the *source entry* be signed, and the one shipped publisher defers it | the publishing implementation · arch to confirm the shape |

## §11 What this does not establish

- **No type here has been exchanged between two implementations.** Every record is authored, none is
  exercised; §8 says so and the draft is not ratifiable until it is.
- **The three records are the only new design.** If a reviewer finds any of §4–§7 inventing a mechanism
  rather than citing one, that is a defect in this draft and not a feature.
- **The repository-shaped reading of other conventions is a derivation, not a claim about their intent.**
  The site, feed and app conventions were written for sites, feeds and apps; that their shapes carry a
  repository is a finding about the shapes, and **consistency across four cases is evidence that they
  CAN be shared, never that they must be.**
- **Nothing here is a build-state claim about any implementation.** Where a shipped binary is described,
  it is cited to the source read and to the commit it was read at, in the packet that accompanies this
  draft — not here.
