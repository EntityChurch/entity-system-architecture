# PROPOSAL — `APP-CONVENTION-REPOS`: a repository is a revision-versioned prefix and the commit metadata the revision extension defers

**Status:** DRAFT 5 — 2026-12-04 (DRAFTs 2–4 the same day; DRAFT 1 — 2026-11-28; what changed: §12). **A prototype specification: build against it, and it is refined by
amendment as hosts build.** It folds once two independent implementations exchange a repository through
it.
**Amendment 12 — 2026-12-18 (§13i):** a build is keyed by the prefix's `{H}`, never by `repo_id`, and 13h.2's `offered` is withdrawn; a kept repository is held at its author's address by either road; a repository, a folder and an application's releases are one versioned prefix with different records beside it. **Amendment 11 — 2026-12-18 (§13h):** a build's runs are indexed under `app/builds/{repo_id}/`; `offered` joins the reserved ids, by 13b's rule read over every namespace a `repo_id` keys; 13g.3's held bundle is withdrawn where the supervisor builds WORKLOAD 23, which derives it. **Amendment 10 — 2026-12-15 (§13g):** 13f.2's proof is keyed by the record **within the repository**; a directory's commit goes in as one act, never through a checkout; a host that builds a repository's versions holds their bundles. **Amendment 9 — 2026-12-15 (§13f):** a repository's bytes are read through the handler `app/repos`: `get-request` for the head and `get-version-request` for any version of the prefix's history, FILES A18-1's shape. It serves a blob only for a record whose bytes it admitted for that record (supplied by the host's own commit, or fetched from the party whose version named it), never because the store holds it. §4.1's live clone moves bytes through it. The peer-to-peer substitute is a different road (§13f.4). Rows C29–C31; Q14, Q15 open.
**Amendment 8 — 2026-12-15 (§13e):** a directory committed into a repository has a base, the version it was last written from or committed as, and a commit from it is that base's child, going in by merge when the head has moved; with no base, a commit that differs from the head is refused. A directory whose every path is excluded is not in the version. A record with `exclude` has a prefix ending in `/`. No form for a name at any depth (Q13). Rows C27, C28.
**Amendment 7 — 2026-12-15 (§13d):** a writer binds a version's commit record once; a repository's selection is the record's `exclude`, in `EXTENSION-REVISION` §2.4's grammar, and §9.3's *"ignore semantics are the implementation's"* is withdrawn; a condensed history is a chain of its own, which joins the full one by one version per shared root. Rows C25, C26; Q12 open. **Configuration space (Am. 7):** removes one choice, which files of a directory a committer selects; the repository declares it.
**Amendment 6 — 2026-12-15 (§13c):** a version is committed from a direct read of the directory, and a bundle produced through a root that pins a name form is reported lowered; Amendment 5's row is C23. **Amendment 5 — 2026-12-13 (§13b):** `repo_id` MUST NOT be `commits`, `listings` or `catalog`, the three names §2 binds beside the repositories. From the first writer.
**Amendment 4 — 2026-12-11:** Q11 closed (§13a): a version's directory listing. One record,
`app/repos/listing`, takes a reader from a version to its bundle name and the root of the bundle's listing
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.4); a static publication publishes it for the versions it publishes. One
directory at a version costs a few fetches however large the repository grows.
**Amendment 3 — 2026-12-10:** §3.2's static route, from the first static walk (§13): a publication holds the refs its
publisher chooses and the content closure of each, and binds no version; a static reader enters at the repo record;
creating a repository creates its default branch; the log a static reader reads is §5.1's. Q11 (listing a directory
of a version) is open, with the measurement.
**Amendment 2 — 2026-12-04:** §2.2 says what a cross-type merge commits (the local side, the conflict recorded on the
merging peer only) and that per-path merge configs are the peer's, not the repository's; C17 says *refuses*, as the tree
model's check does; §8's note moved below the table. Q9 (commit records across home formats) and Q10 (a subset
bundle's root) are open for whoever builds them.
**Amendment — 2026-12-04:** the software tree is an L5 convention again (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1a);
its entry types are `app/software-tree/*`. Namespace wording only.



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
**once we decide where to bind it**"* — and nobody decided. **This proposal decides it.**

**Rests on:**
`EXPLORATION-THE-SOURCE-DOOR-IS-A-BARE-HASH-FETCH-THE-REPO-NOUN-IS-FOUR-SEPARABLE-LAYERS-AND-A-THIRD-RADICLE-DISCLOSURE-IS-A-CONFORMANCE-RULE`
§3A (the derivation; register `SC-12`…`SC-16`) ·
`EXPLORATION-SPIKE-REPO-BUILD-ENVIRONMENT-SOURCE-TO-ARTIFACT-TO-RUNNING-MACHINE-AND-THE-VM-THAT-IS-ALREADY-A-TREE`
§1 (the repo record's first sketch) ·
`EXPLORATION-FEDERATED-REPOSITORIES-RADICLE-FORGEFED-AND-TWO-CVES-IN-OUR-OWN-DESIGN-SPACE` (the two
signed-reference failures) ·
`EXPLORATION-REPOSITORIES-FORKS-AND-BUILDS-READ-FROM-SOURCE-WHAT-EXISTS-WHAT-THE-FIELD-LEARNED-AND-THE-SIX-DESIGN-QUESTIONS`
§13 (what DRAFT 2 changes, and why).

**Depends on (each authoritative for its own rules):** `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2, §2.1, §2.2, §3, §4, §6 (what a version holds, when it is well-formed, its bundle name, how it is produced, how it merges, its closure) · `ENTITY-CORE-PROTOCOL` §3.1.1 (the envelope a bundle is),
§3.3 (every response is signed by its responder) · `EXTENSION-REVISION` §2.1, §3.1, §6.3, §7.2, §7.3 (the DAG, the
refs, following, convergence, import) · `EXTENSION-TREE` §3, §6 (the snapshot a `root` names; extract) · `EXTENSION-CONTENT` (the bytes) ·
`SYSTEM-DATA-EXCHANGE` v0.3 §1–§2 (closure, and the republication rules §6 rests on entirely) ·
`APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.1 (canonical chunking) ·
`APP-CONVENTION-FEED` §4, §5, §6 (the three set shapes) · `APP-CONVENTION-REFERENCE` §2.1 (`peer-id`,
the reference atoms) · `EXTENSION-SUBSTITUTE` §7.1 (how a consumer that holds a hash gets the bytes) ·
`PROPOSAL-EXTENSION-PACKAGE` §3 (`source_ref`, which §7 binds to).

**Configuration space:** no change. This convention adds no choice a peer makes.

**Terms:** repository — a revision-versioned tree prefix, plus the records in §3 that say what it is
**Terms:** commit record — the author, message and time for one version entry; §3.3. **Never a second DAG**
**Terms:** repo catalog — a publisher's list of the repositories it publishes; §3.4
**Terms:** patch series — an ordered, bounded, complete set of version entries offered for merge; §6.2

---

## §0 What this is, and what it deliberately is not

**It is two records and one rule.** The DAG, the merge, the refs, the bytes, the transfer and the
serialization are all specified elsewhere and are cited, never restated. **What is new here is only the
part the substrate deliberately left to a convention**, which is: *who made this version, what did they
say about it, and what is this prefix called.* Which version is current is `EXTENSION-REVISION`'s branch and tag
refs, and nothing here restates them (§3.2).

**It is not a forge.** §6 states how third-party contributions work, because the mechanism is already
specified and leaving it unsaid would invite a second answer — but **issues, reviews, labels and
comments are out of DRAFT 1** (§9.1), and nothing here blocks them.

**It introduces no second history.** ⛔ **The version DAG is the only history.** A commit record is a
*leaf annotation* on a version entry, never a link in a chain, and §3.3's rules exist to keep it that
way. **Two DAGs that can disagree is the failure this section names in advance.**

**What a version holds is a file bundle** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`): files with an executable flag,
links and empty folders, the model git converged on. This convention adopts it rather than restating it (§2.2).

**How a repository is kept current between peers is exchange, not this convention's subject.** §3.2's live and static
routes, §4.1's clone and §6.3's gathered queue describe exchange and are carried here until the exchange documents take
them (Q6). **The records and what a version holds are this convention.**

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

**3. Which version is current is the author's answer, and the author already signs it.** A reader learns a
repository's branches and tags by asking its author (`EXTENSION-REVISION` §6.3, §12), and every response is signed by
the peer that gives it and verifies by its own bytes whatever carried it (`ENTITY-CORE-PROTOCOL` §3.3). Statically,
the refs sit under the author's published root (`EXTENSION-TREE` §3.3a). ⇒ **[MUST NOT]** This convention defines a
second signed record of a head.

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
| a commit record (§3.3) | `app/repos/commits/{version_hash_hex}` | **no** — immutable once written |
| the log index (§5.1) | `app/repos/{repo_id}/log`, pages at `…/log/{page}` | append-mostly |
| a listing record (§13a.1) | `app/repos/listings/{version_hash_hex}` | **no** — immutable once written |

**[MUST]** `repo_id` matches `[a-z0-9]+(-[a-z0-9]+)*`, and is unique within the publisher. **A repository's
identity is the path of its record, `/{publisher}/app/repos/{repo_id}/`**, whose first segment is the publisher.
That segment names a peer, which is a device; attributing several devices' repositories to one person is
`EXTENSION-IDENTITY`'s, as it is for every record. **Commit records are keyed by version alone** (§3.3), because
a version entry is location-independent (`EXTENSION-REVISION` §2.1, §7.3): the same version in a fork is the same
version, and its commit records apply to both.

### 2.1 ⛔ The committed prefix and the records are DISJOINT, because records inside it break convergence

**[MUST NOT]** Any record in the table above is bound inside the tree prefix the repository versions.

**The reason is `EXTENSION-REVISION` §7.2's convergence guarantee.** A record about version *N* written inside
the versioned prefix makes a new version. Two peers that follow each other and merge the same inputs reach the
same merge version, because a version entry carries nothing peer-dependent (§7.2). If each then records the merge
it made inside the prefix, each produces a different version from it; they merge again, reach one version again,
record again, and never come to rest. **The guarantee that the number of distinct heads does not grow holds only
while nothing peer-dependent enters the versioned tree.** Beside the prefix, each author's records sit in that
author's own namespace and the versioned tree stays the project's content and nothing else.

> DRAFT 1 argued this from a *circular* record (*"every commit is followed by a commit about the previous
> commit"*). That argument does not hold: a record that lags its version by one is a lag, not a loop, and
> nothing obliges the next version to carry a record. The convergence argument above replaces it.

**`EXTENSION-REVISION` §10.1 sketches metadata *"at paths in the tree … e.g. `.meta/{version_hash}/{peer_id}/`"*,
which is ambiguous between inside and beside the prefix.** This convention takes *beside*; §10.1's wording is a
one-sentence hygiene change to that document, routed separately.

### 2.2 The versioned prefix holds a file bundle

**[MUST]** Every entity bound under a repository's versioned prefix, and every binding of its versions' tries other
than a deletion marker, is a file-bundle entry (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2): `app/file-bundle/file`, `…/link` or `…/directory`. **[MUST]** A party
**names, builds from and publishes only well-formed versions** (that proposal §2.1). *A merge can commit a version that
is not one — an entry below a file — and a later version repairs it; until then nothing names it.*

- **A change that only makes a file executable is a version**, as it is in git.
- **A version's bundle name** (that proposal §2.2: the trie root with deletion markers removed) is the name a build or a
  bridge uses for the version's files. **The version entry's hash stays the history's name**: two versions with the same
  files and different deletion histories have one bundle name and two version hashes. **Every version carries its
  deletion markers, an imported one included** (that proposal §4).
- **Committing from a working directory is producing a file bundle** (that proposal §3): from the file system where
  the host reads the files directly, else from the parent version's flags, else reported as unknown.
- **Merging goes through the file-bundle merge** (that proposal §4): a mode change on one side and a content change
  on the other become one entry carrying both; a file against a link at one path is a conflict, which REVISION records
  on the merging peer only while the merged version keeps the local side (§4.4.4); an edit against a delete is decided
  by `deletion_resolution`, so the peer's per-path merge configs (global, REVISION §3.1.1) still apply; and the party that
  merged checks the result is well-formed before anyone names it, which catches an entry the other side put below a
  file.

**[MUST] Every hash this convention introduces is hold-and-fetch** (`SPECIFICATION-FORMAT` §8.4.6): `commit.version`
and the `{version_hash_hex}` segment, `catalog-entry.repo`, a log page's `versions`, a patch series' `versions`. Each
names a stored entity — a version entry, a record — in its holder's format, and a reader uses it verbatim. *A bundle name
is the one derive-to-meet name a repository carries, and it is the file bundle's.*

## §3 The records

### 3.1 `app/repos/repo` — what this prefix is

```cddl
repo = {
  id:               repo-id,            ; the publisher is the first segment of this record's path (§2)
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

### 3.2 Which version is current: `EXTENSION-REVISION`'s refs, read from the author

**This convention adds no head record.** A repository's current version is its author's branch or tag ref,
`system/revision/{H}/branches/{name}` or `tags/{name}`, with `{H}` the hash of the versioned prefix
(`EXTENSION-REVISION` §3.1), public by convention (§12 there).

- **Live:** a reader follows by subscribing to the author's `system/revision/{H}/head` and calling
  `revision/fetch` against the author (`EXTENSION-REVISION` §6.3, §4.4.6). The answer is a response the author
  signs (`ENTITY-CORE-PROTOCOL` §3.3), so it remains the author's statement when relayed: authentic, though not
  proven fresh.
- **Static** *(amended: §13.1 replaces this bullet's MUST)***:** the refs sit under the author's published root, which carries `seq` and `predecessor`
  (`EXTENSION-TREE` §3.3a). **[MUST]** A repository published statically binds its refs, its version entries and
  the trie of each published version under that root, so that a reader that cannot ask can still walk history.
- **[MUST]** `repo.default_branch` names a branch that exists in the author's refs.

#### 3.2.1 **[MUST]** Descent, not recency — *different, not newer*

**[MUST]** A consumer holding version *V* and offered a head *W*, by any route, checks whether *W* descends from *V* in
the version DAG. **If it does not, *W* is DIFFERENT, NOT NEWER**, and **[MUST NOT]** a consumer presents
it as an update or takes it as one silently.

**This is not new and is not this convention's invention.** It is `APP-CONVENTION-APPLICATION` §2.5's
rule, which exists *"because a stale or withheld catalog must not be able to offer a silent rollback"* —
**and a publication time is not evidence of freshness** (`EXTENSION-TREE` §3.3a). Rollback needs no counter: an
offered head that is an ancestor of *V* is already integrated (`EXTENSION-REVISION` §7.2). Here it is the same
rule over a DAG that can actually answer the question, where the app convention's single-parent
`replaces` chain could only answer it linearly.

### 3.3 `app/repos/commit` — the metadata the revision extension defers

```cddl
commit = {                              ; type = app/repos/commit
  version:     content-hash,            ; THE system/revision/entry this annotates
  author:      peer-id,                 ; and MUST equal the signer — §3.3.1
  ? message:   tstr,
  ? authored_at: uint,                  ; ms since epoch, the AUTHOR's clock — §3.3.2
}
```

**[MUST]** It is bound at `app/repos/commits/{version_hash_hex}` **under the peer that wrote it**, where
`version_hash_hex` is the lowercase hex of `version`. **The key is derived from the thing it describes**, so any
reader holding a version hash and an author constructs the path without being told it, in any repository that
mounts the version.

**[MUST]** A party other than the author with something to say about a version (whoever applied, relayed or
reviewed it) writes its own record in its own namespace. There is no `committer` field: a second party's statement
is a second record, signed by that party.

**[MUST NOT]** A peer that imports a version from a foreign system writes a commit record for it: `author` must equal
the signer (§3.3.1), and the importer is not the author. What the foreign system said about the version — its author
line, message, signature — is not a record of this convention, and a reader that shows it shows it as a claim the
importer carries. The imported version is valid with an unknown author (§3.3.3).

#### 3.3.1 **[MUST]** Attribution is the signature, never the field

**[MUST]** A commit record carries a detached signature at
`/{author}/system/signature/{commit_hash_hex}`, and **[MUST]** a reader attributes the commit by
verifying that signature against `author`. Read from the author directly, the record also arrives in a response
the author signs; the detached signature is what lets it travel apart, in a bundle or a third party's copy. **[MUST NOT]** A reader attributes a commit record whose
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
| `repo` fields | the publisher | author-bounded |
| **the log (§5.1)** | **the history, forever** | ⛔ **unbounded — bounded head plus key-addressed pages** |
| **a patch queue (§6.3)** | **how many parties contributed** | ⛔ **unbounded — paged** |

## §4 Cloning, holding and forking — all three already exist

**[MUST NOT]** This convention introduces an operation for any of the three.

### 4.1 Clone is a fetch, and the route is already specified

**Live, a clone is `revision/fetch` then `revision/fetch-entities` against the author** (`EXTENSION-REVISION`
§4.4.6, §4.4.7), under the grants the author gives. **Statically**, a consumer that holds a version hash (from a ref
read under the author's published root, or from any signed link) reaches everything by **a refs-walk**:
version → `parents` → `root` → the trie → the leaves. Every step is a content-addressed fetch, and
`EXTENSION-SUBSTITUTE` §7.1's **Mechanism A** is exactly that path — *"if a consumer already knows the
hash it wants (from a prior conversation, a signed link, an out-of-band share, **or a refs-walk from a
known root**), it fetches via A without the publisher ever publishing a manifest"*, building
`content_url_prefix + content_layout + H`, hash-verifying (**MUST**) and ingesting.

⇒ **a repository published as static objects at a content-addressed route is a Mechanism-A substitute
source, and a clone is a refs-walk against it.** Nothing here is new.

### 4.2 A bundle is the core's envelope, rooted at a version

**[MUST]** A single-file repository bundle is the canonical encoding of a `system/envelope`
(`ENTITY-CORE-PROTOCOL` §3.1.1) with these constraints:

1. **`root` is the `system/revision/entry` the bundle carries**, as an entity.
2. **`included` is closure-complete** to the depth the bundle claims (§4.2.1): the version entries reachable
   through `parents`, and for each version **every node of `version.root`'s own trie — deletion markers included** —
   with every entry it binds, every file's blob and every blob's chunks. *Not the marker-free trie a bundle name is
   computed over (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2): a bundle that carried that one could not resolve its own
   root, and a consumer rebuilding versions from it would lose every deletion, which the next merge undoes.* It **[MAY]** also carry
   commit records (§3.3), the `repo` record, and their detached signatures.
3. **Canonical encoding only, and one content hash format.** **[MUST]** Every hash in one bundle is in one
   `content_hash_format`, and two bundles are compared only within one format: two correct peers on different
   formats hold different hashes for the same content (`ENTITY-CORE-PROTOCOL` §1.2a; `EXTENSION-REVISION` §2.1).

**[MUST]** `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.1's canonical chunker parameterization applies unchanged, and
its reproducible-publish check — one fixture, two publishers, an identical bundle — is this convention's too.
**A tree with no version** (a chosen subset of a version's paths, or a tree with no history) is bundled the same way,
rooted at its bundle name. `tree:extract` (`EXTENSION-TREE` §6, its `paths` filter for a subset) supplies the trie nodes
and entries **but neither blobs nor chunks**; the holder adds those (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §6).

> ⭐ **A bundle that carries only the head version and its tree, with `parents` not followed, is a
> SNAPSHOT and [MUST NOT] be called a repository bundle.** It is a legitimate and useful object — §7
> is built on it — but a consumer **[MUST]** be able to tell which it received, so **[MUST]** a bundle
> states the ancestry depth it carries (§4.2.1).

#### 4.2.1 **[MUST]** A bundle states what it carries

**[MUST]** A repository bundle declares `ancestry: "full"` or `ancestry: { depth: uint }`, and
**[MUST NOT]** a consumer assumes full history from a bundle that does not say so. *Where the declaration is carried
is open (Q7): the core envelope's fields are fixed, and the root is the version entry.* **A truncated
history is honest; a truncated history presented as complete is the omission `SYSTEM-DATA-EXCHANGE`
§2.3 rule 4 forbids** — *"a republished set can OMIT but never SUBSTITUTE."*

### 4.3 A fork is an import, and nothing is copied

**A fork is `EXTENSION-REVISION` §7.3's cross-prefix import into the forker's own prefix**: the same version
entries and the same DAG, mounted where the forker chooses, with commits on top. **No bytes move**: the content
store dedups every shared blob. Its `repo.upstream` **[MAY]** name the repository it came from; nothing depends on
it, because shared history is already visible as shared version hashes. **[MUST NOT]** A fork is presented as the
upstream.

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
| **set** — how a reader finds them | **NO** | **a repository's refs, record, catalog and log are its publisher's**; a gathered patch queue is the gatherer's |

**[MUST NOT]** A peer publishes, under its own namespace, another publisher's **refs, `repo` record, catalog or
log** as its own — *"MUST NOT
publish, under its own namespace, an author's own set-layer object over content that author did not place
there."* **[MAY]** A peer publish a gathered queue of contributions (§6.3) and its own refs for its own fork.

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

**[MUST]** A build input taken from a repository is named by the version's **bundle name**
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2); it **[MAY]** carry the version as provenance:
`{ subgraph_type: "content", hash: <bundle name>, ? version: <version hash> }` (`PROPOSAL-EXTENSION-PACKAGE` §3, whose
convergence key ignores `version`). A subset of a version's paths is a tree of its own, named the same way. ⇒ **a
builder handed a version and one handed the same files from a git import record one input**, and a verifier holding
only a git commit whose tree lowers losslessly (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §3.2) can compute the bundle name from
it and compare. *DRAFT 2 named the input by its version hash; a version hash depends on deletion
history, so the two would have disagreed.*

**[MUST NOT]** A build input is named by the hash of an archive of a tree. An archive's hash names **one
serialization**: change one file and the name moves wholesale, every byte re-ships, and two versions sharing almost all
their content **share nothing in the store** — against `tree = path → hash` and content-store dedup. **An archive is a
lowering of a version (§4.2), never its name.**

**A foreign commit id is a bridge's statement about a version**, never a field here, never in a build record, and
never the name.

**What it hands back** *(2026-12-15, `PROPOSAL-EXTENSION-PACKAGE` A6-2)*: every run a builder keeps is bound under each
input it was handed, at `app/builds/inputs/{input_hex}/{run_hex}` *(Amendment 11, §13h.1: at `app/builds/{repo_id}/inputs/{input_hex}/{run_hex}`)*. A reader holding a version computes its bundle name
and lists that prefix at a builder, to find every run that read the version, failed ones included, and from each run
its outputs and their records. No field is added here.

## §5a Realization — what each rule rests on

| § | rule | rests on |
|---|---|---|
| §1.1 | the DAG is the history; no field added | `EXTENSION-REVISION` §2.1 — `revision:commit`, `revision:log` |
| §2 | placement under `app/repos/` | core tree put/get at a declared app namespace |
| §3.2 | refs read from the author | `EXTENSION-REVISION` §3.1, §6.3, §12 — `revision:fetch`; `ENTITY-CORE-PROTOCOL` §3.3; `EXTENSION-TREE` §3.3a |
| §3.2.1 | descent, not recency | `EXTENSION-REVISION` §3.2 DAG traversal, §3.3 common ancestor |
| §3.3.1 | attribution by detached signature | `SYSTEM-DATA-EXCHANGE` §2.2, §2.2.1; the invariant pointer |
| §4.1 | clone | `EXTENSION-SUBSTITUTE` §7.1 Mechanism A; `EXTENSION-CONTENT` |
| §4.2 | the bundle | `ENTITY-CORE-PROTOCOL` §3.1.1; `EXTENSION-TREE` §6 `tree:extract`; `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.1 |
| §4.3 | fork | `EXTENSION-REVISION` §7.3 import; content-store dedup |
| §5.1 | the paged log | `APP-CONVENTION-FEED` §4.2–§4.3; `SYSTEM-DATA-EXCHANGE` §2.5 |
| §6 | contributions | `SYSTEM-DATA-EXCHANGE` §1.1–§1.2, §2.3; `APP-CONVENTION-FEED` §5, §6 |
| §2.2 | the versioned prefix holds a file bundle | `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2, §2.1, §3, §4; `EXTENSION-REVISION` §5.1–§5.3 |
| §7 | the build input is a bundle name | `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2; `PROPOSAL-EXTENSION-PACKAGE` §3 |

**Nothing in this table is at rung 7 of `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0.** §3.1 and
§3.3 are **rung 4** — *a record two hosts must agree on* — and every other row is rung 1 or rung 2.

## §8 Conformance — what a check must discriminate

**[MUST]** An implementation claiming this convention discriminates:

| # | check |
|---|---|
| C1 | a commit record found at `/{author}/app/repos/commits/{version_hex}` from the version hash and the author alone, in the upstream and in a fork that mounts the same version |
| C2 | a commit record bound inside the versioned prefix — **non-conformant** (§2.1) |
| C3 | two peers that follow each other and merge the same inputs, each writing commit records — **they still reach one version** (§2.1; `EXTENSION-REVISION` §7.2) |
| C4 | an offered head that **descends** from the held version **vs** one that does not — *newer* vs ***different*** (§3.2.1) |
| C5 | a commit record with an obtainable signature **vs** without — **attributed vs UNATTRIBUTED**, never attributed to the server |
| C6 | a commit record whose `author` ≠ its signer — **refused** |
| C7 | a version entry with no commit record — **valid**, unknown author (§3.3.3) |
| C8 | a version **omitted from the log but reachable from a descendant** — **accepted** (§5.2) |
| C9 | a bundle declaring `ancestry: full` **vs** a depth **vs** one declaring neither — the third is **not a repository bundle** (§4.2.1) |
| C10 | ⭐ **two publishers bundling one fixture repository produce an identical root** — §6.1's reproducible-publish check, over a revision root |
| C10a | a bundle of a version with deletions in its history: its `included` set holds `version.root`'s trie with the markers, and a consumer resolves the root from the bundle alone |
| C11 | a patch series applied in its given order **vs** reordered — a carrier that reorders is **non-conformant** (§6.2) |
| C12 | a re-gather of an unchanged patch queue **does not move the mirror head's hash** (§6.3) |
| C13 | a version whose only change makes one file executable is a **new version with a new bundle name** (§2.2) |
| C14 | two versions of the same files with different deletion histories — one committed natively, one imported with its markers: **one bundle name, two version hashes** (§2.2) |
| C15 | an imported version: **no commit record** by the importer; the foreign author line is shown as the importer's claim (§3.3) |
| C16 | a build input from a repository names the **bundle name**; one carrying `version` and one not are one input (§7) |
| C17 | a merge in which one side makes `a/` a file and the other adds `a/y`: the merging party refuses to name that version, its refusal naming both paths, and no build names it (§2.2) |

*C14 and C15 need an import to drive them, so a check of this convention runs them with a bridge beside it. That is a
fixture's need, not a rule's dependency.*

⛔ **Not ratifiable on prose.** Per the corpus's own rule, **a normative claim about what bytes a route
returns or what a name resolves to is not validated until a cross-implementation run exercises it.**
C10 and C3 are the two that cannot be reviewed into correctness. **The honest state of this draft is:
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

### 9.3 Branches, tags, and `.gitignore` semantics
Branches and tags are `EXTENSION-REVISION` §3.1's refs, read from the author (§3.2); this convention adds none.
Ignore semantics are the implementation's.

### 9.4 The `bridge/` prefix for a Git bridge
`EXTENSION-REVISION` §10.2 states that the bridge is *"planned — not yet authored"* and that **the first
bridge specification authored settles the prefix**, which the corpus currently spells two ways. **This is
not that specification** and does not settle it.

⟶ **Settled since, 2026-12-05, by decision rather than by the first bridge:** `ext/<technology>/`, so a git bridge's
bookkeeping is `ext/git/` (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a). Nothing in this convention changes.

## §10 Open questions

| # | question | whose |
|---|---|---|
| Q1 | Should `repo.prefix` be allowed to be `""` (version the whole peer)? The one shipped implementation argues no, for a stated reason (§3.1.1). **Recommend: forbid it in DRAFT 1**, and revisit if a peer-per-repo deployment wants it | arch, on an implementation's report |
| ~~Q2~~ | **Closed in DRAFT 2: no.** Shared ancestry is visible as shared version hashes, and a fork is an import (§4.3). Original question: a repository's identity is `{publisher, repo_id}`. **Should a repository have a content-addressed identity independent of its publisher**, so a fork can claim common ancestry with no shared publisher? `repo.upstream` covers the practical case; a RID-shaped identity is the alternative, and the archive holds a sketch of one | arch |
| ~~Q4~~ | **Closed in DRAFT 2: cut** (§3.3; a second party writes its own record). Original question: `committer` is in §3.3 for the rebase/relay case. **Is it earned?** No implementation has needed it. **Recommend: cut it in DRAFT 2 unless something asks** | arch |
| Q6 | **The exchange rules** (§3.2's live and static routes, §4.1's clone, §6.3's gathered queue) are exchange, not this convention's subject. Where do they live once the exchange documents take them? Carried here until then | arch, in the communication phase of the build plan |
| Q7 | **Where a bundle's `ancestry` declaration lives** (§4.2.1). A `system/envelope` has fixed fields and its `root` is the version entry, so the declaration needs a carrier: an entity in `included` the root does not reach, a wrapper, or the repo record | arch, before two implementations exchange a bundle |
| Q8 | **Does a commit record carry what a git commit header needs** — a parent order (git's first parent) and the committer and time-zone fields DRAFT 2 cut — so a bridge can emit a commit from records alone (`PROPOSAL-EXTENSION-BRIDGE-GIT` Form C)? Without them Form C stays blocked on records, not on modes | arch, with the git bridge's egress |
| Q5 | Where does a **signed substitute-entry** for a published repository come from? Mechanism A's trust contract requires the *source entry* be signed, and the one shipped publisher defers it | the publishing implementation · arch to confirm the shape |
| Q9 | **A commit record across home formats.** A record is keyed by version hash, which is format-relative (REVISION §2.1), so a fork on another home format holds different version hashes and cannot find the upstream author's records, which name hashes it does not hold. Scope §2's *"applies to both"* to one format, or key the record by a name both formats derive? | the first fork across two home formats |
| Q10 | **A subset bundle's root** — `tree:extract`'s keys, or the subset re-rooted, as a build input is named? `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` O12 | the same run as that question |
| ~~Q11~~ | **Closed in Amendment 4 (§13a): a per-version listing record naming the bundle's listing.** Original question: **Listing a directory of a version, statically** (§13.4). A version's trie is keyed by hash, so listing one directory walks the version: measured 1 → 601 fetches and 1 KB → 298 KB for one 16-file directory as the repository grows 16 → 4096 files. A publisher's per-prefix listing is one fetch but names the bound paths, the head's, never a version's. **Lean:** a per-version directory index the author signs, pre-rendered at publish, in the family of §5.1's log | arch |

## §11 What this does not establish

- **No type here has been exchanged between two implementations.** Every record is authored, none is
  exercised; §8 says so and the draft is not ratifiable until it is.
- **The two records are the only new design.** If a reviewer finds any of §4–§7 inventing a mechanism
  rather than citing one, that is a defect in this draft and not a feature.
- **The repository-shaped reading of other conventions is a derivation, not a claim about their intent.**
  The site, feed and app conventions were written for sites, feeds and apps; that their shapes carry a
  repository is a finding about the shapes, and **consistency across four cases is evidence that they
  CAN be shared, never that they must be.**
- **Nothing here is a build-state claim about any implementation.** Where a shipped binary is described,
  it is cited to the source read and to the commit it was read at, in the packet that accompanies this
  draft — not here.

## §12 What DRAFT 5 changed, and why

| finding | DRAFT 5 |
|---|---|
| ⛔ **a bundle's closure was the marker-free tree's**, which cannot resolve `version.root` and drops every deletion | §4.2 item 2: `version.root`'s own trie, markers included. C10a |
| "every version is well-formed" conflicted with a merge the tree model admits | a party names, builds from and publishes only well-formed versions |
| no hash here stated its disposition | §2.2: all hold-and-fetch |
| §7 cited "that proposal §3.2" with PACKAGE nearest; C14, C15 need a bridge to run | cited by name; said |

## §12a What DRAFT 4 changed, and why

| change | why |
|---|---|
| **the software tree is a system extension now** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` DRAFT 6): entries are `system/software-tree/*`, and every version is well-formed | the git and Nix bridges and this convention all need it, and the stack builds neither on the other |
| **§2.2: merging goes through the software-tree merge**, not REVISION's type-agnostic one; imported versions carry markers | a field merge joined a file and a link into one entry; an import without markers resurrected deleted files on merge. C17 |
| **§3.3, §7: nothing here depends on a bridge's records** | a convention and a bridge sit side by side; the foreign metadata is a claim a reader shows, wherever the bridge keeps it |
| **§7: `version` is a MAY**, and the key ignores it; recomputing a tree name from a git commit needs a lossless lowering | B11 and B8 of the attack. C16 restated |
| **Q7** (where `ancestry` lives) and **Q8** (what a commit record needs for git's Form C) | both had no home |

## §12b What DRAFT 3 changed, and why

| change | why |
|---|---|
| **§2.2: the versioned prefix holds a software tree** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`); a mode-only change is a version; a version has a tree name beside its hash | the domain's model carries the executable flag; a version hash depends on deletion history |
| **§3.3: an importer writes no commit record** | `author` must equal the signer; the foreign metadata is the bridge's |
| **§4.2: a bundle's closure is the software tree's** — blobs and chunks included; `tree:extract` supplies neither, and the holder adds them | DRAFT 2 asked for the chunk closure and then built from `extract`, which carries none |
| **§7: a build input is the version's tree name, the version as provenance**; the foreign commit id moves to the bridge | a git import and a native commit of the same files must name one input |
| **Q6: the exchange rules are marked as exchange**, carried until the exchange documents take them | data model first; how copies are kept current is a separate concern |
| C13–C16 | each new rule has a check |

## §12c What DRAFT 2 changed, and why

| change | why |
|---|---|
| **The head pin (DRAFT 1 §3.2) is removed**, with its conformance checks and Q3 | A reader learns refs by asking the author, in a response the author signs (`ENTITY-CORE-PROTOCOL` §3.3); statically they sit under the published root. A second signed head record restated both |
| **§2.1's reason replaced** | The *circular* argument did not hold. Records inside the versioned prefix break `EXTENSION-REVISION` §7.2's convergence of concurrent merges, which is why they sit beside it |
| **Commit records keyed by version alone**, `app/repos/commits/{version_hash_hex}` | A version entry is location-independent, so its records apply wherever it is mounted, forks included |
| **`committer` cut** (Q4) | A second party's statement is a second record in its own namespace |
| **`repo.publisher` removed** | The record's path names its publisher |
| **The bundle is the core's `system/envelope`**, one hash format, rooted at a version; a versionless tree comes from `tree:extract` | DRAFT 1 built on `.entsite` §6.0, whose envelope shape matches no core version, and did not pin the hash format |
| **A fork is a `EXTENSION-REVISION` §7.3 import**; `upstream` is optional | Shared history is visible as shared version hashes |
| Q2 closed | as the fork row |


## §13 Amendment 3 — 2026-12-10: what a static publication of a repository holds, and where its reader starts

**From the first static walk.** One repository was published as static objects and walked from its root alone, by a
reader that shares no code with its publisher. Every step of the walk resolved. Four of its findings are this
convention's to state, and one is open (Q11). Static publication is a convenience for a reader that runs no peer, and
it publishes the branch its publisher chooses.

### 13.1 A static publication holds chosen refs and the content closure of each `[MUST]` (P1-1; replaces §3.2's static MUST)

A version entry is `{ root, parents }` and `root` names a trie by hash (`EXTENSION-REVISION` §2.1, §3.1). Neither is
bound at a path, so a publication that publishes what is bound under a prefix emits refs whose every pointer fails.
**[MUST]** A repository published statically holds:

1. **the repo record** (§3.1);
2. **the refs its publisher chooses**, at `system/revision/{H}/branches/{name}` or `tags/{name}`, at least
   `default_branch`. **[MUST NOT]** a reader assumes a ref the publisher did not publish exists nowhere: an unpublished
   ref is unpublished, not absent;
3. **at the content route, the closure of each published ref**: every version entry reached by `parents` from it, and
   every such version's trie and leaves (`EXTENSION-SUBSTITUTE` §7.1, Mechanism A; the closure is
   `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §6's);
4. **the log** (§5.1), when the repository keeps one.

The refs and the record lie under two different subtrees of the author's root (`system/revision/{H}/`, and §2's
records), and the closure lies under neither. **A publication is a set of these, never one prefix.**

### 13.2 A static reader enters at the repo record (P1-2)

`{H}` is the hash of the absolute prefix string (`EXTENSION-REVISION` §3.1), so a reader cannot name the directory its
refs are in until it has the string. **The repo record is the static reader's entry point:** it reads `prefix` (§3.1.1),
computes `{H}`, and looks up `default_branch` or the ref it was given. Nothing here is new; §3.1.1's *"a consumer reads
`prefix` and never assumes one"* is the rule, and statically it is the only road.

### 13.3 Creating a repository creates its default branch `[MUST]` (P1-5)

A commit advances the head and the **active** branch (`EXTENSION-REVISION` §3.1); a prefix that has never had a branch
created has a head and no branch (§8.3). §3.2 already requires `default_branch` to exist in the author's refs.
**[MUST]** An author creating a repository creates `default_branch` from its first version and checks it out
(`EXTENSION-REVISION` §4.4.11 `create`, §4.4.12), so later commits advance it. A publication of a repository that has
only a head names no branch, and is not a publication of this convention.

### 13.4 The log a static reader reads is §5.1's, and a directory listing is Q11

- **The log.** `revision:log` is an operation; a static origin has none. §5.1's log head and pages are records, keyed
  pages, built for exactly this: the walk measured `head → parents` instead, one fetch per version, unordered by
  anything but the DAG. **A static publication that publishes §5.1's log gives its reader the first page in one fetch**,
  and §5.2 still holds: a reader that cannot fetch it walks `parents`.
- **A directory of a version (Q11).** A path the reader knows is a point lookup: measured 2 → 4 fetches as the
  repository grows 16 → 4096 files. A directory is not: the trie is keyed by hash bits, not path (`EXTENSION-TREE`
  Appendix B), and the bundle binds no directory but an empty one (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2), so
  listing one walks the version. The publisher's per-prefix listing answers in one fetch but enumerates **bound** paths,
  the head's, asserted by the origin; it cannot list a directory at a tag. **This draft adds no index.** Q11 holds the
  measurement and the lean.

### 13.5 What changes in the body, and new checks

§3.2's static bullet reads 13.1; §3.1.1 gains 13.2's sentence; §3.2 gains 13.3 after its `default_branch` MUST; §5.1
gains 13.4's first bullet; Q11 is added. **C18** a static publication of a repository with two branches, one published:
a reader with only the origin URL and the repo record's path reaches the published branch's head, its parents and one
file at a path; every pointer resolves; the unpublished branch is not found and the reader reports it unpublished.
**C19** a repository created and committed twice: `branches/{default_branch}` names the second version.

**Realization.** 13.1 rests on `EXTENSION-REVISION` §2.1, §3.1 and `EXTENSION-SUBSTITUTE` §7.1 (rung 2: operations an
extension specifies) · 13.2 on §3.1.1 and REVISION §3.1 · 13.3 on REVISION §4.4.11, §4.4.12, §8.3 · 13.4 on §5.1–§5.2
and `EXTENSION-TREE` Appendix B. **Designs nothing; no wire form.**

## §13a Amendment 4 — 2026-12-11: a version's directory listing, so browsing a repository is not a walk of it (Q11)

**Q11 closed.** The measurement is §13.4's: a point read stays flat as a repository grows, and one directory of a
version costs the whole version. The structure that fixes it is a file bundle's, because a release payload and a build
output have the same hole: **`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.4, a bundle's listing**, one entity per
directory, derived from the bundle, named by hash. This convention adds one record that gets a reader from a version
to its listing, and one item to a static publication.

### 13a.1 `app/repos/listing` — from a version to its bundle name and its listing

```cddl
listing-record = {                      ; type = app/repos/listing
  version: content-hash,                ; THE system/revision/entry this describes
  bundle:  content-hash,                ; its bundle name (that proposal §2.2), derivation 1
  listing: content-hash,                ; the root listing of that bundle (that proposal §2.4)
}
```

- **[MUST]** It is bound at **`app/repos/listings/{version_hash_hex}`** under the peer that computed it, and carries a
  detached signature at `/{signer}/system/signature/{record_hash_hex}`, exactly as a commit record does (§3.3, §3.3.1).
  **Keyed by version alone**, for §2's reason: the same version in a fork has the same listing.
- Anyone may write one. It has no `author` field: the path names who computed it, and the signature
  attributes it. *The listing is a function of the version, so two records for one version that name one `listing` make
  one claim, made twice.* A reader **[MUST NOT]** attribute a record whose signature it cannot obtain, and treats its
  listing as unattributed: every file it shows from it as the version's is checked (that proposal §2.4).
- **[MUST]** It is immutable once written, as a commit record is. A record that names the wrong bundle or listing is
  shown wrong by recomputation, and its signer is the party that was wrong.
- **[MUST NOT]** It is bound inside the versioned prefix (§2.1).

**It also hands the reader the version's bundle name**, which is the name a build input carries (§7). Until now a
reader computed it by walking the version.

### 13a.2 A static publication publishes the listings of the versions it publishes

§13.1's list gains a fifth item: **5. for each published ref's version, when the publisher keeps listings: its listing
record, the record's signature, and at the content route every listing reached from it** (`EXTENSION-SUBSTITUTE` §7.1,
Mechanism A). **[SHOULD]** A publisher keeps listings for the versions its refs name. **[MAY]** for any other version.

**A static reader lists a directory at a version** in: the listing record (1), its signature (1), the root listing (1),
and one listing per directory level below the root. A directory one level below the root is **4 fetches**, where P1
measured 601 for its 16-file directory at 4096 files. The count grows with the directory's depth, never with the
repository's size. A reader that cannot fetch the
record walks the version as before, and gets the same answer (§5.2's floor, applied to listings).

**What the publisher pays.** A commit that changes files in *k* directories adds at most the listings on the paths from
those directories to the root. Every unchanged directory's listing is shared by content, as an unchanged subtree's
git tree object is.

### 13a.3 What changes in the body, and new checks

§2's table gains the row `listing record (§13a.1) · app/repos/listings/{version_hash_hex} · no`; §2.2's hold-and-fetch
list gains `listing.version` and the `{version_hash_hex}` segment; `listing.bundle` is the derive-to-meet name, as §2.2
already says of bundle names; §13.1 gains item 5; Q11 is closed. **C20** P1's fixture at 4096 files, published with
listings: a reader holding the origin URL and the repo record lists a 16-file directory at the default branch's version
in a fetch count independent of the repository's size, and the files it shows are the version's. **C21** two peers
that each write a listing record for one version name one `bundle` and one `listing`. **C22** a listing record whose
listing adds a file the version does not bind: a reader presenting that file as the version's checks it, refuses it, and
walks.

**Realization.** 13a.1 rests on §3.3.1's detached signature and core tree put at a keyed path (rung 1) · the listing
it names is `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.4, a computation over §2.2's bindings (rung 2) · 13a.2 on
`EXTENSION-SUBSTITUTE` §7.1 and `EXTENSION-TREE`'s point lookup (rung 2). **One new record, a rung-4 record two hosts
must agree on. No operation, no wire form.**

## §13b Amendment 5 — 2026-12-13: the names §2 binds beside the repositories are reserved

**From the first writer.** The first implementation of this convention's records found that §2's `repo_id` pattern
admits the three names §2 binds beside the repositories. A repository named `commits` binds `app/repos/commits/repo` among the commit records. One
named `catalog` binds under the catalog's own path. No key collides, since a version hex is never `repo`, so nothing
resolves wrongly today. But a reader enumerating `app/repos/` meets the other kind.

### 13b.1 Three ids are reserved `[MUST]`

§2 gains: ***`repo_id` MUST NOT be `commits`, `listings` or `catalog`.*** A writer refuses to create one. A reader that
meets one reads it as no repository.

**Why reserve the names, not move the repositories under a sub-prefix.** The three names are the convention's own, and
a sub-prefix would move every path the first writer and the static publisher (P1) already name, to fix a collision no
key reaches. **The rule for a namespace that mixes fixed names with caller-chosen ids is to reserve the fixed ones.**
So any fixed name a later amendment adds beside the repositories joins this list in the same amendment.

*Row.* **C23** *(numbered C21 until Amendment 6, §13c.2)***:** creating a repository named `commits`, `listings` or `catalog` is refused, and a `repo` record found
at `app/repos/catalog/repo` is not listed as a repository.

**Realization.** §2's table. **No operation; no landed change.**

## §13c Amendment 6 — 2026-12-15: a version is committed from a direct read, and the second C21 is C23

**From an implementation's review of the forge and build chain.** Two items; neither adds a record.

### 13c.1 A version is committed from a direct read of the directory `[MUST]` (A6-1; §2.2)

§2.2's *"committing from a working directory is producing a file bundle"* did not say through which road. A host that
reads the directory through a `EXTENSION-HOST-FILESYSTEM` root gets every name NFC (its §8.5a binds them so), while a
direct read and a git import keep names as bytes. For any decomposed name (every accented name created on macOS), the
two roads give two bundle names for one directory, and checks C10 and C14 then pass or fail by road.

- **[MUST] A version is committed from a direct read of the directory** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §3, its
  first row): names as the source holds them, modes as the file system reports them.
- **This convention pins no name form for its versioned prefix.** A repository is read by tools that keep names as
  bytes, git and NAR among them, and a build input named by a bundle name (§7) must get the same name whether the
  version was committed natively or imported from git.
- **A bundle produced through a root that binds names in a pinned form** is a production into that form: its report
  lists each renamed name as **lowered** (that proposal §3.2), and it is a different bundle from the directory's. It
  may be committed, and it is not lossless.

*Row.* **C24:** one directory holding a decomposed name, committed by a direct read and imported from git: **one bundle
name**. The same directory committed through a host-filesystem root: a different bundle name, and the production reports
that name lowered.

### 13c.2 Amendment 5's row is C23 (A6-2; §13b)

Amendment 4 (§13a.3) numbered its rows C20–C22, and Amendment 5 then numbered its own row C21 again. **Amendment 5's row
is C23:** creating a repository named `commits`, `listings` or `catalog` is refused. §13a.3's C21 keeps its number.

**Realization.** 13c.1 rests on `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2 (the name-form note), §3 and §3.2, and on
`EXTENSION-HOST-FILESYSTEM` §8.5a. No new record, field or operation.

## §13d Amendment 7 — 2026-12-15: a commit record is written once; a repository's selection is its declared `exclude`; a condensed history is a chain of its own

**From go's first pass at `ext/repos`, built against the first writer, and a question from a host about publishing one
version per release.** One new optional field. No operation, no new record.

### 13d.1 A writer binds a version's commit record once `[MUST]` (A7-1; §3.3)

§3.3 keys a commit record by the version it describes, under its writer. A commit that changes nothing answers the
head it already has (`EXTENSION-REVISION` §6.2's dedup), so a writer that annotates every commit rebinds that key with a
second record. Both records verify: each has its own detached signature, keyed by its own hash (§3.3.1). Nothing orders
them (§3.3.2). A reader that fetched the first and a reader that fetched the second hold two signed statements by one
author about one version, and neither can tell which stands.

- **[MUST]** A writer binds `app/repos/commits/{version_hash_hex}` at most once. A commit whose answer is a version that
  already has this writer's record writes no record. **[MUST NOT]** A writer rebinds that path.
- Another party with something to say about the same version writes its own record in its own namespace (§3.3),
  unchanged.
- A second message for an unchanged directory has no home in this draft. A host tells the person nothing changed.

*Row.* **C25:** one writer commits an unchanged directory twice, with two messages: one version, one record, the
first; the record's path is bound once.

### 13d.2 A repository's selection is its declared `exclude` `[MUST]` (A7-2; §9.3)

§9.3 left the choice of which files of a directory a version holds to each implementation. Two cases show that the
choice crosses a peer boundary:

1. **Two publishers committing one directory reach one root only if they choose the same files** (C10). Today two
   implementations meet there because the second took the first's rule. A third that chooses differently fails C10
   and is conformant.
2. **Two peers following each other on one repository, choosing differently, do not converge.** The peer that leaves a
   path out commits a version without it. `GUIDE-REVISION-AUTO-VERSION` §9 already names different excludes as a cause
   of heads that do not converge, and says to make them agree. Nothing records what they should agree on.

`EXTENSION-REVISION` already has the mechanism: §2.4's `exclude`, patterns relative to the prefix read by §2.4's
`glob_match`, applied when a version is built (§4.4.1). What is missing is the place where the repository states which
patterns apply.

- **The repo record gains `? exclude: [* tstr]`** (§3.1): patterns in `EXTENSION-REVISION` §2.4's `glob_match`
  grammar, relative to `prefix`.
- **[MUST]** A peer committing to a repository builds each version under the record's `exclude`, and no other: its
  `system/revision` config for the prefix carries exactly those patterns, or none when the field is absent. A version
  holds every path of the direct read (§13c.1) that no pattern matches, empty directories included.
- **[MUST NOT]** A committer applies a selection rule of its own: a `.gitignore`, a fixed list of build directories, a
  git index. A host **[MAY]** read such a file once, when it creates a repository, to propose the record's `exclude`.
  The record it writes is what binds, and the file is not read again.
- A peer that creates a repository from another's (a clone, §4.1; a fork, §4.3) takes that repository's `exclude`.
- §9.3's sentence *"Ignore semantics are the implementation's"* is withdrawn.

**C10's fixture is a directory and an `exclude`.** *Row.* **C26:** two implementations commit one directory under one
`exclude` that holds a directory pattern and a pattern at depth (`.git/*`, `*.o`): one root. The same directory with
`exclude` absent: one root, holding every file and every empty directory.

**Open, Q12:** two peers following each other whose records' `exclude` differ, for instance after one person changes
theirs. Does a follow take the followed record's patterns, or does each peer keep its own and the difference show up as
§9's divergence? To settle when a host first changes `exclude` on a followed repository.

### 13d.3 A condensed history is a chain of its own, and it joins the full one at each root they share (A7-3; §3.2.1, §13.1)

A publisher that publishes one version per release, out of a history that has many, has two choices with different
consequences. This section states them; it adds no rule.

1. **Publish the release refs of the full history.** §13.1 item 3 then publishes every ancestor's version entry and
   trie, because a ref's closure is its whole ancestry. Nothing is condensed. A publication that leaves the ancestors
   out leaves a reader at a shallow boundary between two releases (`EXTENSION-REVISION` §3.4). §3.2.1's descent check
   between them then has no answer, so §13.1 does not permit it.
2. **Mint a chain of its own:** one version per release, `{root, parents: [the previous release's version]}`. Its
   roots are the full history's roots at those releases, so every blob and every trie is shared, and only the
   version entries are new. **It is a different history.** A reader holding a release of one is offered the other's
   head as *different, not newer* (§3.2.1).

**Joining them later is one version per shared root.** Two heads with one root go in by one cross-link named by the
content versions under them (`PROPOSAL-FOLLOWING-IS-FETCH-GOING-IN-IS-MERGE-AND-TWO-PEERS-MERGING-ONE-PAIR-OF-HEADS-MAKE-ONE-VERSION`
§21.3, Amendment 10, building). Merging the full history's release version into the condensed one gives
`{root, sorted[condensed, full]}`. It descends from the condensed head, so that history's reader is offered it as newer,
and both lineages are under it. No path conflicts, because the roots are equal. **So it is one repository whose history
later gains a second lineage, never two views of one history.** Publishing commits authored fresh at a release boundary
is case 2.

### 13d.4 What changes in the body, and the realization

§3.3 gains 13d.1's rule after its first MUST. §3.1's `repo` gains `exclude`. §9.3 loses its last sentence and points at
13d.2. §13.1 gains a pointer to 13d.3. §8 gains C25 and C26. §10 gains Q12.

**Realization.** 13d.1 rests on `EXTENSION-REVISION` §6.2 (a commit that changes nothing answers the head) and on §3.3
and §3.3.1 here. 13d.2 rests on `EXTENSION-REVISION` §2.4 (`exclude`, `glob_match`) and §4.4.1 (a version is built
under its config's excludes), and on §13c.1. 13d.3 rests on `EXTENSION-REVISION` §2.1 and §3.4, §13.1 and §3.2.1 here,
and FOLLOWING Amendment 10 §21.3. One optional field. No operation, code or record.

## §13e Amendment 8 — 2026-12-15: a directory committed into a repository has a base; what a version holds of a directory whose every path is excluded; `exclude` needs a prefix that ends in `/`

**From go's build of Amendment 7 and its first two-peer run with a directory.** No record, field or operation.

### 13e.1 A directory has a base, and a commit from it is a child of that base `[MUST]` (A8-1; §13c.1)

§13c.1 commits a version from a direct read of a directory. When the prefix also receives versions by another road (a
standing follow, a pull, a second writer on the same peer), the directory is a **working copy**: a version's content
plus the edits made in it since. A commit that does not know which version that is cannot tell *edited here* from
*not yet received here*, and commits the directory as a child of the head. **Every path the head moved since the
directory was last written then reverts, as a fast-forward, at every peer that follows**, and no conflict is raised.
One implementation reproduced it: two peers following each other; one commits an edit; the other's follow takes it;
the other then commits its own directory, which never saw the edit. The edit is gone at both. The history still holds
it, and nothing tells either person.

- **[MUST]** A host that commits a directory into a repository holds the directory's **base**: the version the
  directory was last written from or last committed as. The base is host state, per directory and repository. It is
  never published and never bound under the versioned prefix (§2.1's reason applies).
- **[MUST]** The version a commit from the directory makes has the base as its parent. When the head is the base, that
  is `EXTENSION-REVISION` §4.4.1's ordinary commit. When the head has moved past the base, the new version and the head
  are two heads whose merge base is the base, and the new version goes in by `EXTENSION-REVISION` §4.4.4's merge under
  the prefix's configured strategy. A conflict is the strategy's, resolved by §4.4.5, as between two peers. The base
  moves to the version the directory is next written from.
- A directory whose direct read has the base's bundle name has nothing to commit (C25's rule). A host **[MAY]** then
  write the head to the directory and move the base.
- **[MUST]** A host that holds no base for a directory (a first run against an existing repository; lost host state)
  commits it only when the direct read's bundle name is the head's. Otherwise it **refuses, naming the head**; the
  directory is written from a version first, and that version becomes its base. **Failing closed is the point**: the
  behaviour it replaces reads as success.
- A repository created from a directory has the first version as that directory's base.

**Nothing changes for a repository only one directory writes:** its base is its head at every commit. The rule is
about the directory, not the follow, so it binds any host that commits a directly read directory into a prefix that
can move without it.

*Rows.* **C27:** peers A and B follow each other on one repository. B edits `f` and commits; A's follow takes it; A's
directory, written from the version before B's and since edited only at `g`, is committed. At both peers the final head
holds B's `f` and A's `g`. Red when the directory's version is made a child of the head. **C28:** a host with no base
for a directory whose direct read differs from the head refuses the commit, and the refusal names the head.

### 13e.2 A directory whose every path is excluded is not in the version (A8-2; §13d.2)

§13d.2's *"empty directories included"* means a directory with no entry **on disk**. A file bundle holds files, links
and empty directories, and a non-empty directory is implied by its contents (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`
§2). So:

- a directory whose every entry is excluded (`build/` holding only `x.o` under `*.o`; `.git` under `.git/*`) is **not**
  in the version. It was never empty; it is unselected;
- a directory empty on disk **is** in the version unless a pattern matches its own path. `cache/*` names nothing under
  an empty `cache`, so `cache` stays; the exact pattern `tmp` leaves an empty `tmp` out.

Emptiness is read before the patterns are applied, never after: an implementation that applies the patterns first gets
`build` and `.git` as empty-directory entries and a different root. *C26's vector is this reading (one implementation
pinned it): `[".git/*", "*.o"]` over a fixture holding `build/x.o` gives a version with no `build`.*

### 13e.3 A repository with an `exclude` has a prefix that ends in `/` `[MUST]` (A8-3; §3.1.1)

§13d.2 puts the record's patterns on the prefix's `system/revision` config, and `EXTENSION-REVISION` §4.4.17 **V1**
refuses a config whose prefix does not end in `/`. A record with `exclude` on such a prefix asks for a config no peer can
write.

- **[MUST]** A repo record carrying `exclude` has a `prefix` ending in `/`. A writer refuses to write one that does
  not, and a reader refuses to read one. A record without `exclude` is unchanged.

### 13e.4 A name at any depth: not in this amendment (A8-4; §13d.2)

`EXTENSION-REVISION` §2.4's four forms cannot say *a directory of this name at any depth* (`node_modules/`, `target/`,
`__pycache__/`), which is the commonest unanchored `.gitignore` line, and its grammar is closed on purpose: the forms
decide a version's root. **This amendment adds no form.** A host proposing a record's `exclude` from a `.gitignore`
(§13d.2's MAY) **[MAY]** name each directory the line matches in the directory it reads, as `<path>/*`, and shows the
person the line itself as unsaid. A matching directory created later is versioned until the record changes.

**Open, Q13:** a fifth form in `EXTENSION-REVISION` §2.4, *a segment equal to `<literal>`*, which keeps the matcher
deterministic. It is a change to every kernel's matcher and to REVISION's text, so it is a REVISION proposal, not this
convention's.

### 13e.5 What changes in the body, and the realization

§13c.1 gains 13e.1 after its first MUST. §13d.2's *"empty directories included"* gains 13e.2's reading. §3.1.1 gains
13e.3. §8 gains C27 and C28, and C26 gains 13e.2's case. §10 gains Q13.

**Realization.** 13e.1 rests on `EXTENSION-REVISION` §4.4.11 (a branch at the base), §4.4.1 (a commit on it), §4.4.10
(the merge base) and §4.4.4–§4.4.5 (the merge and its conflicts), and on §13c.1 and §13d.1 here. 13e.2 rests on
`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2 and §13d.2. 13e.3 rests on `EXTENSION-REVISION` §4.4.17 V1. No new record,
field or operation.

## §13f Amendment 9 — 2026-12-15: a repository's bytes are read through `app/repos`, at the head and at any version of its history, and the handler serves a blob only for a record whose bytes it admitted

**From the first compare against a live peer, and a held ask to name the serve handler.** A compare between two versions
failed on every changed and removed file, because the one byte road a repository has serves the head's files only.
Two implementations had built that road under a prototype name, and one held its next step until the name was given.
One handler name and two operations, both `EXTENSION-CONTENT` §4.2's convention. No record, no field, no kernel change.

**The ladder, walked** (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0).
- *Step 1:* no extension operation serves the bytes a record names. `EXTENSION-REVISION` §4.4.7 `fetch-entities`
  serves the nodes of a version's trie and the leaves it binds, never the blob a leaf names (its step 3 checks trie
  membership), and `ENTITY-CORE-PROTOCOL` §6.8 says why that is right: a hash inside an entity admits nothing by
  itself. So §4.1's *"live, a clone is `revision/fetch` then `revision/fetch-entities`"* moves every version and every
  file entry, and no file's bytes.
- *Step 2:* `EXTENSION-CONTENT` §4.1–§4.4. A handler serves the content its records name through `get-request`, and
  §4.4 step 1 judges the record at the request's resource. `APP-CONVENTION-FILES` Amendment 18 (A18-1) added the form
  for a past version of a folder. A repository is the same object: a revision-versioned prefix of file entries.
- *Step 3:* who may read a repository's history is already decided. A reader is granted `fetch` and `fetch-entities`
  on the prefix (§4.1), and those disclose every retained version. The version road discloses nothing more.

**The hole is a name**, and one admission rule that came with it (13f.2).

### 13f.1 `app/repos`: the head, and any version of the history `[MUST]` (A9-1; §4.1)

| name | kind | operations | resource |
|---|---|---|---|
| `app/repos` | handler | `get-request` · `get-version-request` (`EXTENSION-CONTENT` §4.2) | a file's path under a repository's versioned prefix |

The dispatch checks the caller's grant on the path before the body runs. Both operations answer
`system/content/content-response`.

- **`get-request`**, input `app/repos/get-request` = `{blob_hash, hashes}`. It serves what the record bound at the
  path **now** says:
  1. no `app/file-bundle/file` bound at the path: `404 not_found`, the answer a tree `get` of the path gives;
  2. the record's `content` is not `blob_hash`, or a requested hash is neither that blob nor one of its chunks: that
     hash is answered **exactly as a hash not held**, in `missing`;
  3. otherwise the blob and the requested chunks are judged by 13f.2 against that record, and served as `found` where
     it admits them.
- **`get-version-request`**, input `app/repos/get-version-request` = `{version, blob_hash, hashes}`. It serves what
  the record at the path **in `version`** says:
  1. `version` is not a version of this prefix's history (`EXTENSION-REVISION` §3.1): every requested hash is answered
     as not held;
  2. no file entry is bound at the path in `version`'s tree, or its `content` is not `blob_hash`, or a requested hash is
     neither that blob nor one of its chunks: that hash is answered exactly as a hash not held;
  3. otherwise as `get-request`'s item 3, against **that** record.

  `version` is a version hash, never a bundle name: the history is keyed by version.
- An input of another type, or one without `blob_hash` (or, for `get-version-request`, without `version`), is
  `400 invalid_params`.
- **The shape is FILES A18-1's, field for field**, so one client reads a folder's past and a repository's past the
  same way, at a different handler.

### 13f.2 The handler serves a blob only for a record whose bytes it admitted `[MUST]` (A9-2; FILES A5-2, A18-3)

**The record at a path names a blob, and whoever placed the record chose the hash.** In a repository, the host's own
commits are not the only things that place records: every version a follow or a pull merges binds file entries another
party wrote (C3, §13e.1). A collaborator who knows the hash of bytes the host holds for some other reason (a private
file, another repository) writes a file entry naming it, and the host's merge binds it. A handler that serves any held
blob a bound record names then serves those bytes to whoever reads the repository, the collaborator included. **That
the store holds a blob admits it for no one** (`ENTITY-CORE-PROTOCOL` §6.8).

- **[MUST]** `app/repos` serves a blob and its chunks for a record only when it admitted those bytes **for that
  record**: supplied by the host's own commit (§13c.1's direct read), or fetched for that record from the party whose
  version named it, through that party's `app/repos` (13f.1), and verified by hash. Otherwise the record's hashes are
  answered as not held, and the record is a file whose bytes this host does not have.
- **[MUST]** A host keys that proof by the record, not by the path. The file entry's content hash is enough
  (FILES A18-3), so the proof answers for that record in every version that binds it.
  *Corrected by Amendment 10 (13g.1): keyed by the record **within the repository**; the entry alone is not enough where
  one host serves several repositories.*
- **When the bound record is enough.** A repository into which no other party's version is ever merged (no follow, no
  pull, no second writer) holds only records the host's own commits placed. A host that relies on this **MUST** enforce
  it: the first time it merges another party's version, it admits by its own record.

### 13f.3 A clone moves the bytes through `app/repos` (A9-3; §4.1 amended)

§4.1's first sentence reads: *"**Live, a clone is `revision/fetch` then `revision/fetch-entities` against the author**
(`EXTENSION-REVISION` §4.4.6, §4.4.7), which bring the versions, their tries and their file entries, **and then the
bytes of each file it wants through the author's `app/repos`**: `get-request` for the head, `get-version-request` for any
other version (§13f.1), under the grants the author gives."* A clone **[MAY]** fetch bytes when they are first wanted.
Until then the file is not held here, and 13f.2 serves nothing for it.

**What a reader is granted.** A host that lets a party read a repository grants `system/tree` `get` on the records
(§2), the refs and the prefix (a listing is a `get` of a path ending in `/`; the tree handler has no other read,
`ENTITY-CORE-PROTOCOL` §6.3); `system/revision` `fetch` and `fetch-entities` on the prefix; and `app/repos`
`get-request` and `get-version-request` on `{prefix}*`. **[MUST NOT]** It writes a `system/content` grant for the
purpose: the bytes are read through the files (FILES A5-1's rule, for the same reason).

### 13f.4 Why this is not the peer-to-peer substitute (A9-4)

`EXTENSION-SUBSTITUTE` §2.1 names a `peer-to-peer` type that no extension defines, and it had been taken for this
road. **It is a different road.** The substitute chain runs on the consulting peer's own miss, from sources that
peer configured, under that peer's own authority (§8, §10 there). A read made **for a caller** admits a hash only
from a source the operation names, under a read the caller is authorized for there (`ENTITY-CORE-PROTOCOL` §6.8,
*Supplied*). A peer's own substitute sources are neither, so a runner fetching a caller's build input from them would
be `PROPOSAL-SYSTEM-RUNNER-ONE-INTERFACE-FOR-EVERY-RUNNER-A-STACK-IS-AN-ENVIRONMENT-PLUS-A-COMMAND-AND-A-RUNNER-MAY-BE-AN-APP`
17.3's confused deputy, across two peers.

**A build input reaches a runner** by the caller's own write into it, or by the runner's own follow of the repository,
whose copy the caller may read there (`PROPOSAL-SYSTEM-WORKLOAD-WHAT-A-PEER-HOSTS-A-DESCRIPTION-BY-HASH-AN-INSTANCE-UNDER-A-SUPERVISOR-AND-DEPLOYING-IS-REPLACING-IT`
§4.2). The follow moves bytes through 13f.1. **None of the three cases the substitute was wanted for (a clone between
peers, a build input on another peer, a compare) needs it.** What does need a peer-shaped substitute is a hash with no
anchor at all: a holder known only from a locator's claim. That is not this convention's.

### 13f.5 What changes in the body, new checks, and the realization

§4.1 per 13f.3. §5a's §4.1 row gains `EXTENSION-CONTENT` §4.2, §4.4 and `ENTITY-CORE-PROTOCOL` §6.8. §8 gains:

| row | check |
|---|---|
| **C29** | A commits `f` in v1 and changes it in v2. B, granted read, asks `get-version-request` at `f` in v1 and gets v1's bytes; `get-request` at `f` naming v1's blob answers its hashes as not held. **The falsifier for A9-1** |
| **C30** ⛔ | B's repository merges a version from A whose `x` names a blob that B holds only for another prefix, which A never served. A reader of B's repository, A included, asks `get-request` at `x`: every hash is `missing`, while the same bytes stay held for the other prefix. Red when the handler serves any held blob a bound record names. **The falsifier for A9-2**; FILES' `FILES-VERSION-BARE-HASH`, for a repository |
| **C31** | a live clone of a repository with three versions, through `fetch`, `fetch-entities` and `app/repos`, reproduces every version's bytes. Control: `fetch` and `fetch-entities` alone hold every file entry and no blob |

§10 gains:
- **Q14**: should `get-version-request` be stated once in `EXTENSION-CONTENT` §4.2, beside `get-request`, as the
  convention for any handler whose prefix is revision-versioned? FILES and this convention carry it now with one
  shape, and one SDK already decodes it for any handler. *Whose:* arch, at the fold of either.
- **Q15**: §3.4's `content_namespace` says where a repository's blobs are bound, and no rule binds or reads anything
  there. Two implementations write `repos` as a default. The byte road does not use it, and neither does a static
  publication (§13.1 publishes the closure at the content route). *Lean:* remove it at the next draft, unless a reader
  names a use. *Whose:* arch.

**Realization.** 13f.1 rests on `EXTENSION-CONTENT` §4.2 (the operation convention) and §4.4 (steps 1 and 2), and on
`EXTENSION-REVISION` §3.1 (the prefix's history) for item 1 of the version form. 13f.2 rests on `ENTITY-CORE-PROTOCOL`
§6.8 (*Supplied*; *that the content store holds it admits it for no one*) and on §13c.1 here. 13f.3 rests on
`EXTENSION-REVISION` §4.4.6–§4.4.7 and 13f.1, and its grant row on core `system/capability` `configure`. **Rung 2
throughout: `EXTENSION-CONTENT`'s convention, applied.** One handler name, two operation inputs, no kernel change.

## §13g Amendment 10 — 2026-12-15: the proof is keyed within the repository, a directory's commit is one act, and a host that builds holds what it builds

**From the first two builds of Amendment 9 and Amendment 8, and from the builds view.**

### 13g.1 13f.2's proof is keyed by the record within the repository `[MUST]` (A10-1; corrects 13f.2's second MUST)

A file entry is `{content, ? executable}`: it names no path and no repository. **A host serves several repositories,
with different readers.** B holds a private repository with `secret.txt`, entry `{content: S}`, admitted there
rightly. A, a collaborator in a second repository B follows, knows `S`'s hash, binds `{content: S}` at `x.txt` and
commits without ever holding the bytes. B's merge binds **the same entity**. Keyed by the entry alone, B finds it
admitted and serves `S` to every reader of the shared repository, A included.

- **[MUST]** The proof is keyed by **(the versioned prefix, the record)**. It still answers for that record in every
  version of that repository, which is what 13f.2 was for (*not by the path*).
- **The same holds wherever one handler serves several principals' prefixes.** FILES A18-3's *"the entry's hash is
  enough"* is true for a handler that serves one person's folders, and not for a host that serves several people's
  through one `app/files`. The FILES proposal carries the pointer.
- Rows: **C30** gains its mutation: keyed by the entry alone, it is red.

*Two kernels built this key independently, one from the other's report and one from the case itself, and both found
the entry-only key red under C30.*

### 13g.2 A directory's commit goes in as one act `[MUST]` (A10-2; corrects 13e.5's realization)

13e.5 realized 13e.1 as *a branch at the base, a commit on it, the merge*. **Built with a checkout, that leaves a window
in which a standing follow's pull merges into the checked-out branch;** the directory's commit then reverts that edit
there, and the merge carries the revert back: the silent revert Amendment 8 exists to stop. `EXTENSION-REVISION` §7.2
condition (f) already says a merge is one act.

- **[MUST]** The host builds the directory's version itself, `{root: <what a commit over the base records, deletion
  markers included>, parents: [base]}`, and merges it into the head in **one** `merge`, carrying the version as its
  own act's supplied entity (`ENTITY-CORE-PROTOCOL` §6.8 *Supplied*). Nothing is checked out.
- 13e.5's realization reads: `EXTENSION-REVISION` §2.1 (the version entry), §4.4.4–§4.4.5 (the merge and its
  conflicts), §4.4.10 (the merge base). The branch (§4.4.11) and the commit on it (§4.4.1) are struck.

### 13g.3 A host that builds a repository's versions holds the bundles it builds `[MUST]` (A10-3; §7)

*⚠ Its MUST is withdrawn by §13h.3 where the supervisor builds WORKLOAD 23; its derivation stands.*

A build input is named by the version's bundle name (§7), and the supervisor admits an input bound at the held prefix
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.3; WORKLOAD §4.2). A version bound under its repository prefix is not
held, so a host that offers builds of its repositories had no input to give.

- **[MUST]** A host that offers builds of a repository holds the bundle of each version it offers to build, at the held
  prefix, as its own act. The bundle is the version's trie with deletion markers removed, every byte already in the
  store: one binding per version, no copy.
- **Not taken now:** admitting a version readable under a repository prefix as an input (a second anchor in WORKLOAD's
  admission). It is the right authority for a host that builds for **several** principals, because the held prefix is
  one namespace for all of them (13g.1's shape). Filed for when a host serves more than one person's builds.

### 13g.4 Realization

13g.1 rests on `ENTITY-CORE-PROTOCOL` §6.8 and 13f.2. 13g.2 rests on `EXTENSION-REVISION` §2.1, §4.4.4, §7.2 (f) and
core §6.8 *Supplied*. 13g.3 rests on `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2–§2.3 and WORKLOAD §4.2. **No new
record, field or operation.**

## §13h Amendment 11 — 2026-12-18: a repository's builds live under its id, the id avoids every fixed name in the namespaces it keys, and a host holds no bundle for a build's sake

**From `PROPOSAL-APP-CONVENTION-BUILD-FILE-A-REPOSITORY-NAMES-ITS-BUILD-AS-STEPS-AND-A-PRESS-RESOLVES-IT-TO-A-PLAN-BY-CONTENT`
§13 (Amendment 5) and `PROPOSAL-SYSTEM-WORKLOAD-WHAT-A-PEER-HOSTS-A-DESCRIPTION-BY-HASH-AN-INSTANCE-UNDER-A-SUPERVISOR-AND-DEPLOYING-IS-REPLACING-IT`
§23 (Amendment 15).** Those two moved every path a build writes under the repository's `repo_id`, and gave the
supervisor a road to admit a version as an input without a held bundle. Three sentences here still state the earlier
model. This amendment brings them into line, and adds nothing of its own.

### 13h.1 What a build hands back is found under the repository (A11-1; corrects §7, *What it hands back*)

A builder binds every run it keeps at **`app/builds/{repo_id}/inputs/{input_hex}/{run_hex}`**, for each input it was
handed (WORKLOAD 23.4, with the repository's id as the group: build-file 13.2). A reader holding a version computes
its bundle name and lists that prefix **within the repository** at a builder. One repository's runs are never in
another's index, and a reader finds them only where it may read the repository's builds.

### 13h.2 A `repo_id` avoids the fixed names of every namespace it keys `[MUST]` (A11-2; extends 13b.1)

13b.1's rule is that a namespace mixing fixed names with caller-chosen ids reserves the fixed ones. **A `repo_id` is a
segment in three namespaces now**: `app/repos/` (§2), `app/builds/` (build-file 13.2), and `host/workload/` as a group
(WORKLOAD 23.1). The rule applies in each, so the reserved set is the union of their fixed names.

§2's sentence becomes: ***`repo_id` MUST NOT be `commits`, `listings`, `catalog` or `offered`.*** `offered` is
`host/workload/offered/{kind}` (WORKLOAD §13), which 23.1 already refuses as a group. `app/builds/` has no fixed name
beside the repositories since build-file 13.2. **A namespace that gains a fixed name beside the `repo_id`s it keys
adds it to this list in the same amendment.**

*Row.* **C23** gains `offered`: creating a repository named `offered` is refused.

### 13h.3 A host holds no bundle for a build's sake (A11-3; withdraws 13g.3's MUST, keeps its derivation)

13g.3 made a host hold each offered version's bundle at the held prefix, because the supervisor admitted an input only
there. WORKLOAD 23.2 takes what 13g.3 left *not taken now*: an input is `{prefix, version}`, admitted where the caller
may `get` the repository's versioned prefix, with **the bundle derived by the supervisor**, as 13g.3 derives it: the
version's trie with deletion markers removed.

- **13g.3's MUST is withdrawn** for a host whose supervisor builds WORKLOAD 23. A bundle bound at the held prefix
  would make every version readable to every reader of that prefix, which is what 23.2's road exists to avoid.
- **13g.3's derivation stands** and is the one WORKLOAD 23.2 cites.
- **Until a host's supervisor builds WORKLOAD 23**, 13g.3 is what that host does (build-file §12.1's posture). That
  keeps several principals apart only where each has a host of its own.

### 13h.4 Realization

Rests on WORKLOAD 23.1, 23.2 and 23.4, and build-file 13.2. **No new record, field or operation**: one name joins a
list, and one path gains a segment.

## §13i Amendment 12 — 2026-12-18: a build is keyed by the prefix's `{H}`, a kept repository is held at its author's address, and a repository is one versioned prefix among the others

**From the first host to keep and build another peer's repository** (AR-18c-1..3). 13h keyed a build by
`repo_id`, which §2 makes unique only within its publisher. Build-file §15 re-keys it by `{H}`. This amendment carries
that into this document and states two things the corpus already holds and never said in one place.

### 13i.1 A build's runs are indexed under `{H}` `[MUST]` (corrects 13h.1, withdraws 13h.2's `offered`)

- **13h.1's path is `app/builds/{H}/inputs/{input_hex}/{run_hex}`**, `{H}` the prefix hash of §3.2. A reader holding a
  version already holds the repository's prefix, so it computes `{H}` as it does to read refs.
- **13h.2's `offered` addition is withdrawn.** `repo_id` keys only `app/repos/` now; `{H}` keys the build and workload
  namespaces, and a hex hash meets no fixed name there. **§2's sentence is back to *`repo_id` MUST NOT be `commits`,
  `listings` or `catalog`*.** 13h.2's rule stands for any namespace a `repo_id` keys in future. Row **C23** loses
  `offered`.

### 13i.2 A kept repository is held at its author's address `[MUST]` (answers AR-18c-2)

A keeper holds a repository it keeps **where its author bound it**: the `repo` record, the commit records, their
detached signatures and the refs at `/{publisher}/…`, and the versions, tries and blobs by hash. This is the address
space's own rule (core §1.4: an absolute path passes through unchanged), and it is what keep §8.5 says of a `feed`.

- **Live**, by §4.1's `fetch` and `fetch-entities`. **Statically**, by §4.1's refs-walk from the publisher's published
  root, every body checked against its hash (`EXTENSION-SUBSTITUTE` §7.1 Mechanism A). **The two roads bind the same
  paths.**
- **Nothing is re-signed, and nothing is written in the keeper's namespace.** Holding a copy is not a fork (§4.3): a
  fork is an import into the forker's prefix, and only a fork has a `{H}` of its own.
- **The keeper serves it under the keeper's grants** (keep §7.2), as any holder of an entity does.

### 13i.3 A repository is one versioned prefix among the others (answers AR-18c-3)

**A repository, a shared folder and an application's releases are one thing with different records beside it.** Each is
a versioned prefix (`EXTENSION-REVISION`), named by its absolute path and so by `{H}`, exchanged by the same roads
(`fetch`, or a refs-walk over content-addressed objects), and read by anyone under the grants of whoever holds it.
**Each is held in one of two shapes, and the shape is the holder's choice, not the subject's:**

| shape | what it is | a repository | a folder | releases |
|---|---|---|---|---|
| **a copy** | held at its author's address, the author's signatures as they are, nothing written in the holder's namespace (13i.2) | keep kind `repository` | — | keep kind `catalog` |
| **a prefix of your own that follows others** | your versions in your namespace, others' coming in by `fetch` and `merge` | a team's repository on each member's peer (build-file 13.1) | keep kind `folder`: merged into `/{keeper}/files/{id}/` | — |

A fork, of any of them, is a one-time import into a prefix of your own (§4.3). **What differs between the three is only
the records beside the prefix**: this convention's `repo` and commit records, `APP-CONVENTION-FILES`' folder records,
and `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`'s release and catalog.

**[MUST]** Anything this convention keys by a repository, beyond `app/repos/` itself, is keyed by `{H}`, as
`EXTENSION-REVISION` keys a prefix's state. A key that holds only for the host's own repositories is the defect 13i.1
corrects.

### 13i.4 Realization

Rests on `EXTENSION-REVISION` §3.1 · core §1.4 · `EXTENSION-SUBSTITUTE` §7.1 · keep §7.2, §8.5 · build-file §15. **No new
record, field or operation**: a key changes, a reserved name is withdrawn, and two statements are written down.
