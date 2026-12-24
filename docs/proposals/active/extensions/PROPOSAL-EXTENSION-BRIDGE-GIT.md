# PROPOSAL — `EXTENSION-BRIDGE-GIT`: the version-control bridge, both directions, and the determinism that makes a re-emitted commit id checkable

**Status:** DRAFT 5 — 2026-12-04 (DRAFTs 2–4 the same day; DRAFT 1 — 2026-11-28; what changed: §10). **Preliminary** — authored so the
connection to `entity-repo` and `entity-builds` is designed rather than sketched. **It folds when a peer
imports a repository and a second peer re-emits it to the same commit id.**
**Amendment (namespace) — 2026-12-05:** ⛔ **read every `bridge/…` tree path below as `ext/…`** — `bridge/<technology>/`
is now `ext/<technology>/` (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a), with the same rules: bookkeeping only, one
owner per segment, the next segment a technology and never a peer. The body is re-spelled at the next numbered draft.
The target directory is `specs/extra-extensions/` (`SYSTEM-ARCHITECTURE` §13.1 *Extra extensions*); a bridge is one kind
there.
**Amendment — 2026-12-04:** the software tree and the build record are L5 conventions again
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §1a); placement wording only.

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever imports from or publishes to git.
**Tier:** extra extensions, the bridge kind (`specs/extra-extensions/`). **Reached-across, not stood-on**
(`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2).

**Proposes:** a new `specs/extra-extensions/EXTENSION-BRIDGE-GIT.md`. **It replaces the sketch in
`EXTENSION-REVISION` §10.2, which names this document as *planned — not yet authored* and says the first
bridge specification authored settles the namespace.**

**Rests on:** `PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES`
(**the model; read it first** — the pair, the correspondence record, the two-digest rule, the chain) ·
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §4 (the seven questions, answered in §3 below) ·
`review REVIEW-2026-11-28-A-GIT-CLONE-OFF-A-CDN-IS-TWO-STATIC-MECHANISMS-THE-NIX-GRAFT-POINT-IS-A-SHA1-AND-A-GIT-READER-IS-A-SEPARATE-CONSUMER`
(`SC-21`…`SC-23`).

**Depends on:** `EXTENSION-REVISION` §2.1, §3.1, §4.4.4, §4.4.12, §6.1, §10.1 (the DAG, the refs, deletion markers,
what transcribes, the mapping table) and `PROPOSAL-REVISION-MERGE-DELEGATION-AND-CASCADE` R18 (markers of a version with several parents) ·
`EXTENSION-TREE` · `EXTENSION-CONTENT` · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2, §2.1, §2.2, §3, §3.2, §4 (what a git
tree lowers to, when it is well-formed, its name, the report, a lossless lowering, markers on every version) ·
`PROPOSAL-EXTENSION-PACKAGE` §3 (an input is a tree name) · git's own `gitprotocol-http`, `bundle-uri`, `git-init`
documents, each fetched and grepped first-hand. **It reads no repository convention's records**: it lowers to revision
versions holding software-tree entries (the L5 convention it rests on), keeps git's metadata in its own records, and
takes what egress needs in the request to emit.

**Namespaces:** `bridge/git/` (§3.3).

**Configuration space:** adds the install mode (`ingress-only` · `egress-only` · `both`) and, on egress,
the object format (§4.4). A header line is owed on fold.

**Terms:** git witness — the original git object bytes, retained so a re-emission is exact; §5.2
**Terms:** equivalence — a signed correspondence between a version entry and a git commit id; §5.1

---

## §1 What this bridges, and what it does not

**Git is a reached-across integration.** The system does not run on it, no part of the protocol depends on
it, and a deployment without it is complete. ⇒ `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2's second category.

**Three things this is not**, stated because each has been conflated in this corpus already:

1. ⛔ **Not a repository convention.** What a repository *is* is a convention's to say. **This bridge lowers to
   revision versions holding software trees and raises them back; it does not define the noun.**
2. ⛔ **Not a reader's view.** A git reader — in a browser, a tool, anywhere — is **an additional,
   separate consumer** of a foreign form. **How any consumer presents it is not this specification's
   business**, and nothing here constrains it.
3. **Not a transport.** The bytes it moves are **not** entity-encoded; that is the disambiguation question
   `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §1.1 says to ask before authoring anything that fetches.

## §2 Modes

**[MUST]** One extension, three install modes: `ingress-only` (import from git), `egress-only` (publish to
git), `both`. **[MUST]** A mode-restricted deployment **refuses** the other direction with a capability
error — never a generic failure, and never by silently succeeding.

⇒ **Half this bridge is a conformant deployment, not a partial install.** The two directions have different
threat models, opposite capability flow and different idempotency, and they are still one specification
(`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §3).

## §3 The seven questions

### 3.1 Authority assignment

**[MUST]** An import is attributed to **the peer that performed it**, never to the git author. The git
author's name and email are **data the bridge keeps**, verbatim, in the retained commit object (§4.2) and the
ingress record (§4.2); they are not a principal in this system and **[MUST NOT]** be treated as one, or written into
any record that attributes them to anyone.

**[MUST]** Egress acts as whatever identity the deployment configures toward the git remote (an SSH key, a
token, or nothing at all for a static publication). **[MUST NOT]** A protocol capability be inferred from
the ability to push, or the reverse.

⛔ **The asymmetry to state plainly:** git commits carry an author field that **anyone can write**. Authorship
in this system is established by a **detached signature at the invariant pointer**, never by a field. ⇒ **an
imported commit is UNATTRIBUTED in our sense**, with the git author
recorded as a claim the importer carries. **[MUST NOT]** An imported git author field be presented as an attributed
authorship.

### 3.2 Capability translation, both directions

| direction | translation |
|---|---|
| protocol → git | **none.** A protocol capability grants nothing on a git remote; the remote's own authentication is unrelated and is configured, not derived |
| git → protocol | **none, and this is deliberate.** Push access to a git remote is not evidence of anything in this system |

⇒ **Both directions are "none, and here is why"**, which §4.2 of the bridge guide explicitly allows and
requires to be stated rather than omitted.

### 3.3 Namespace convention

**[MUST]** Bridge state lives under **`bridge/git/…`**, per the model proposal §1.3, which decides the
prefix from `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1's reservation.

| path | holds |
|---|---|
| `bridge/git/remotes/{remote_id}` | a remote's descriptor: its URL, its object format, its mode |
| `bridge/git/remotes/{remote_id}/sync` | **sync state** (§3.4), one record, mutable |
| `bridge/git/correspondence/{entity_hex}/{correspondence_hex}` | the correspondences (model §1.2) for one of our names — found from our name |
| `bridge/git/by-oid/{git_oid_hex}/{correspondence_hex}` | the same correspondences, found from a git object id |
| `bridge/git/witness/{git_oid_hex}` | the git witness bytes: **every imported commit, tag and tree object** (§4.2) |
| `bridge/git/ingress/{version_hash_hex}` | **the ingress record** (§4.2): every git commit id imported as this version |
| `bridge/git/equivalence/{version_hash_hex}` | the signed version↔commit equivalence **on egress** (§5.1) — never written by ingress |

**[MUST]** `remote_id` matches `[a-z0-9]+(-[a-z0-9]+)*` and is unique within the peer. **A reader holding a
git oid, or one of our names, can construct the path without being told it.** `{git_oid_hex}` is the foreign id,
verbatim; `{entity_hex}` has the disposition of the correspondence's `entity` (model §1.2: a tree name is
derive-to-meet, floor); `{version_hash_hex}` and `{correspondence_hex}` are hold-and-fetch.

⛔ **The imported CONTENT does not live here.** It lands as ordinary entities: software-tree entries, content, and
version entries in whatever revision-versioned prefix the import targets. **`bridge/git/` holds only the bridge's own bookkeeping**
— which is what keeps a repository that happens to have been imported indistinguishable, in use, from one
authored natively.

### 3.4 ⭐ Sync-state visibility — the question most often skipped

**[MUST]** A bridge introduces a third state beyond *have* and *do-not-have*, and it **[MUST]** be
observable rather than inferred:

```cddl
sync = { type: "bridge/git/sync", data: {
  remote:   tstr,
  state:    "never-fetched" / "fetching" / "current" / "stale" / "unreachable" / "refused",
  ? at:     uint,           ; when the state was taken
  ? head:   tstr,           ; the remote ref values last seen, verbatim
  ? reason: tstr,           ; for "refused" and "unreachable": the mapped foreign failure
} }
```

**[MUST]** A consumer can distinguish **"this commit is not in the repository"** from **"this commit has
not been fetched yet"** from **"the remote could not be reached."** **[MUST NOT]** The three collapse into
one absence.

⛔ **This is the one rule in this document whose omission produces a wrong answer rather than a missing
one:** a consumer that cannot tell *absent* from *not yet fetched* **will invent an answer**, and the
invented answer is *"that commit does not exist."*

### 3.5 Cache invalidation

**[MUST]** A held git object is **never invalidated** — git objects are content-derived and immutable, so a
fetched blob, tree or commit is an answer forever.

**[MUST]** A held **ref value** is invalidated by: an explicit refresh, the remote's own advertisement
differing, or the deployment's configured staleness window elapsing. **[MUST]** Expiry moves the sync
record to `stale`; **[MUST NOT]** it delete the held value — *stale* and *absent* are different answers
(§3.4).

⇒ **Objects immutable, refs mutable, and the trigger stated for the mutable one.** The bridge guide §4.5
asks for the trigger, not for the existence of one.

### 3.6 Hash-identity translation — and the hard constraint

**[MUST]** A git object id is recorded as a **correspondence** (model §1.2) with `substrate: "git"`,
`foreign` carried **verbatim in hex**, and `foreign_kind` one of `commit` / `tree` / `blob` / `tag` **with the object
format**: `commit/sha1`, `tree/sha256`, … (below).

**[MUST NOT]** A git object id be used as a name in the chain, as a build input, or as the identity of a
version.

**[MUST]** Each kind of git object corresponds to one kind of our name (model §1.2):

| git object | `entity_kind` | `recomputable` |
|---|---|---|
| tree | `software-tree` — its tree name (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2) | **true iff its lowering was lossless** (that proposal §3.2): a consumer holding the entries raises them (§4.1a) and compares. A tree with a non-canonical spelling or a gitlink is **false** |
| commit | `version` | **false**: checked against the retained object (§4.2) |
| tag | `version` | **false**, likewise |
| blob | `content` | **true**: a blob id is git's hash over the blob's bytes, which we hold. *A blob that is a link's target has no correspondence: its bytes live inside the `symlink` entry* |

⇒ **model §4.2's rule, and the reason is the hash:** git's default object format is **sha1**, and this system names
content by sha256. **A git name is correspondence. Never the name.** The format rides in `foreign_kind`
because a bare 64-hex git oid and one of ours are indistinguishable by shape.

**[MUST]** A ref is recorded with `mutable: true` and **[MUST NOT]** be cited as a stage input until
resolved (model §1.4).

**What happens when the foreign system changes the bytes under a stable identifier** — the second half of
the bridge guide's seventh question: **for an object id, it cannot** (content-derived). **For a ref, it is
expected**, and the answer is §3.4's `stale` plus the §3.5 trigger. **For a force-push that makes a
previously-advertised commit unreachable, the held objects remain valid and the ref moves** — and
**[MUST]** the sync record retain the prior ref value so that *"the remote rewrote history"* is observable
rather than silent.

### 3.7 Idempotency on egress

**[MUST]** Emitting the same version entry twice produces **byte-identical git objects** (§5) and is
therefore idempotent at the object layer.

**[MUST]** A ref update on a remote is **not** claimed exactly-once. What is offered: a **fast-forward-only
ref update**, refused when the remote's current value is not the expected predecessor. **[MUST NOT]** The
bridge force-update a remote ref. ⇒ *"Exactly once is rarely available across a foreign boundary; say what
you actually offer"* — what is offered is a compare-and-swap that refuses.

## §4 Ingress — import

### 4.1 The mapping — moved here from `EXTENSION-REVISION` §10.1

**This bridge takes over §10.1's git mapping**, as it already supersedes §10.2: REVISION naming a software-tree entry
would make the two depend on each other. **[MUST]** git commit → a `system/revision/entry`; commit parents →
`parents`, **mapped, then sorted by hash** (REVISION §2.1's determinism rule); git ref → REVISION's refs; git tree →
software-tree entries (below); **`root` → the trie of those entries with the version's deletion markers**, which equals
the git tree's tree name only when nothing was ever deleted (below).

**[MUST] What an import writes, and what it does not.** It writes **version entries and refs** into the target prefix's
revision state, and **never `head`, the active branch's pointer, or the live tree**. **[MUST]** An imported version
reaches the live tree only by `merge` (three-way or fast-forward) or `checkout` with that version as the one
integrated (REVISION §4.4.4, §4.4.12), which transcribe it and advance `head` together. **The import is therefore not a
head writer:** it is a non-site as `revision:push` is (REVISION §4.4.4), which leaves a pushed version for the recipient
to integrate. *Git's answer is the same: `git fetch` writes remote-tracking refs, refuses to update the branch that is
checked out, and leaves the merge to the user.*

⚠ **Why `head` is excluded.** A `head` advanced past the live tree loses the import: a checkout diffs from `head`
(§4.4.12), so it never transcribes it, and the next write to the prefix auto-versions the live tree against the imported
parent (§6.1), binding a deletion marker at every path the import added.

**[MUST] A shallow import.** A commit whose parents were not imported is written with those parents **dropped**, and
its ingress record says `shallow: true`. Its version hash then differs from the same commit's in a full import —
**it is a different history** — and a later deepening writes the full version beside it; the ingress record of each
lists the commit. The tree name is the same.

**[MUST]** Each git tree is lowered to **software-tree entries** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2), checked
well-formed (§2.1 there), with the report §3.2 there requires:

| in git's tree object | entry |
|---|---|
| `100644` | `file` |
| `100755` | `file` with `executable` |
| `120000` | `symlink`, the blob's bytes as `target` |
| `40000` pointing at the empty tree | `directory` |
| `40000` pointing at any other tree | nothing: inferred from the paths below |
| `160000` (a gitlink) | refused or reported per item (O3) |
| a non-canonical spelling — a legacy `100664`, a zero-padded `040000`, unsorted entries | the canonical entry, **reported**; the original object retained (§4.2), so the lowering is not lossless |
| two entries with one name in one tree | **refused**: neither is canonical |
| a name `ENTITY-CORE-PROTOCOL` §1.4 does not admit | refused or reported per item |

*Git's object bytes spell a subtree's mode `40000`; `git ls-tree` displays it zero-padded. A zero-padded mode inside
an object is the non-canonical spelling.*

**[MUST] An imported version carries deletion markers like any version** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §4;
`EXTENSION-REVISION` §4.4.4: *"mere absence is not deletion"*). An importer writes versions directly, with no live
tree to diff, so it marks what §6.1 would: against **each** mapped parent, every path bound there and absent from this
commit's tree is marked deleted, and each parent's markers at paths this tree does not bind are carried forward
(`PROPOSAL-REVISION-MERGE-DELEGATION-AND-CASCADE` R18). ⛔ *Without them, merging an imported commit that deleted a
file with any descendant of its parent restores the file.* **So an imported version's root is its tree name only when
its history deleted nothing; the tree name is what meets a native commit of the same files.**

### 4.1a Raising a software tree to git

**[MUST]** A tree is raised from the bindings its name is computed over (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2):
a version's deletion markers and redundant `directory` entries are never raised, so a version and its tree name raise
to one git tree id.
**[MUST]** `file` → `100644`, or `100755` with `executable`; `symlink` → `120000`, its `target` bytes as the blob;
`directory` → `40000` pointing at the empty tree, **reported** (O4); entries in git's tree order. Modes are spelled as
git's object bytes spell them.

⚠ **`EXTENSION-REVISION` §10.1's *"Version hash ↔ Commit SHA"* row is not one-to-one**: two git commits with one tree
and one set of parents and different messages are one version. §4.2's ingress record keeps every commit id.

### 4.2 ⛔ Where commit metadata goes: with the bridge, verbatim

**[MUST] Ingress retains the bytes of every commit, tag and tree object it imports** at
`bridge/git/witness/{git_oid_hex}`. Blobs need no witness: their bytes are our content. *This is what makes Form W
(§5.2) exact, and what a `recomputable: false` correspondence is checked against.*

**[MUST]** An imported commit's author, committer, message, timestamps and signature stay **with the bridge**: in the
retained commit object and in the **ingress record**:

```cddl
ingress = { type: "bridge/git/ingress", data: {
  version:  hash,                         ; the system/revision/entry, hold-and-fetch
  commits:  [+ { git_oid: tstr,           ; verbatim hex
                 object_format: "sha1" / "sha256",
                 remote: tstr }],         ; the remote_id it was fetched from
  ? shallow: true,                        ; a parent was not imported and was dropped (§4.1)
  lossless: bool,                         ; whether this version's tree lowered with an empty report
  ? report: hash,                         ; the lowering report (PROPOSAL-APP-CONVENTION-SOFTWARE-TREE §3.2), when not lossless
} }
```

at `bridge/git/ingress/{version_hash_hex}`, listing **every** git commit id imported as that version. **[MUST NOT]**
Ingress write the egress equivalence (§5.1): that record is a publisher's claim about a commit it emitted, and an
import is not one.

**A reader showing an imported version** shows its git author line as a claim the importer carries, read from the
ingress record or the witness.

⚠ `EXTENSION-REVISION` §10.1 step 4 points imported commit metadata at *"application convention paths (e.g.
`.meta/{version_hash}/{peer_id}/`)"*. **This bridge writes none there**: imported metadata is the bridge's, at its own
paths. A one-sentence fix to §10.1 is owed, phrased without naming any application convention
(`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §7).

### 4.3 The lane of imported content is the walker's

**A walker computes an edge into imported git content as Lane B** — foreign bytes this system did not evaluate (model
§4.4) — **unless** the git content is itself entity-native; no record declares it (model §4.4: a record carries no
lane). **[MUST NOT]** Imported git content appear on a path presented as Lane A.

### 4.4 Object format

**[MUST]** A remote descriptor records its object format: `sha1` or `sha256`. ⭐ **A sha256 git repository
exists today** — `git init --object-format=sha256` — and in one it the weak link of §3.6 disappears, because
the foreign names are sha256 over git's own object encoding.

⚠ **At a cost git states plainly:** *"At present, there is no interoperability between SHA-256 repositories
and SHA-1 repositories."* The same document has since softened its warning — *"Today, we only expect
compatible changes"*, and sha256 repositories made with today's git *"will be usable by future versions of
Git without data loss."*

⇒ **[MUST NOT]** A deployment assume a remote's format; **[MUST]** it read it. **And every record naming a git oid
carries the format** — the ingress and equivalence records in a field, a correspondence in `foreign_kind` (§3.6) —
because a bare 64-hex git oid and one of ours are indistinguishable by shape and would otherwise be confused on sight.

## §5 Egress — raise, and the determinism that makes it checkable

### 5.1 The equivalence record

**[MUST]** A publisher that emits a git form of a version signs an **equivalence**:

```cddl
equivalence = { type: "bridge/git/equivalence", data: {
  version:      hash,      ; the system/revision/entry
  git_oid:      tstr,      ; the commit id, verbatim hex
  object_format: "sha1" / "sha256",
  layout:       tstr,      ; "objects" | "bundle" | … — the emitted shape (§5.3)
  ? witness:    hash,      ; the git witness, when the objects were retained rather than recomputed
} }
```

**[MUST]** It is signed by the publisher. ⇒ **a consumer who arrived by `git clone` holds something
attributable, even though the git object names cannot carry our chain.**

### 5.2 ⛔⭐⭐ Determinism is CONDITIONAL, and the condition is the real finding

**The attractive claim:** since a commit's tree id is computed from the entries its tree name is computed over
(§4.1a), and git object
construction is canonical, **two independent publishers emitting the git form of one repository produce
byte-identical objects and the same commit id** — a conformance check rather than an argument.

⛔ **That holds only if every byte git hashes is carried, and some of them have nowhere to live.** Named
explicitly, because an emitter that drops any one of them produces a *different* commit id and the property
silently dies:

| what git hashes | where it lives here |
|---|---|
| the tree's entry **modes** — `100644`, `100755`, `120000`, **`160000` gitlinks** | **the software-tree entry** (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2): `executable`, `symlink`, `directory`. A gitlink has none and is refused or reported (§5.4) |
| entry **ordering** in a tree object | derivable — git's own sort order, stated in §10.1's *"expand trie root bindings into Git tree objects"* |
| the commit header's **exact field order and encoding** — `tree`, `parents` in original order, `author`/`committer` lines with timezone spelling, optional `encoding`, gpg headers | **nowhere in the entity records** — for Form C it arrives in the emit request (below) |
| **parent ORDER** | ⛔ **lost by construction** — §2.1 **sorts parents by hash** so two peers performing one merge agree. **Git's parent order is semantic** (first parent is the mainline) |

⇒ **[MUST]** The bridge offers **two egress forms, and they make different claims:**

- **Form W — witnessed, exact.** The original git object bytes are retained as content
  (`bridge/git/witness/{oid}`) and re-emitted verbatim. **[MUST]** The equivalence cite the witness.
  ⇒ **exact by retention**, round-trips any repository, and **the only form valid for history imported from
  git.**
- **Form C — canonical, computed.** Objects are constructed from the entity records by a canonical emission
  **[MUST]** specified before this folds: a declared mode source, a declared first-parent, and a declared
  commit-header spelling. ⇒ **deterministic by construction, and two publishers agree** — but **[MUST
  NOT]** be claimed to reproduce an imported repository's original ids.

⛔ **[MUST NOT]** The two be conflated in one claim. **"Two publishers produce the same commit id" is true
of Form C. "The published repository is byte-identical to the one we imported" is true only of Form W.**
Presenting one as the other is the equivalence-collapse shape this corpus already keeps in the foreground.

**Modes are carried** (the software-tree entries), **so a tree's id is now computable from entries alone** (§4.1a) — Form C
holds for trees. **For commits, Form C takes the header fields and the parent order from the emit request** (§5.3's
descriptor), supplied by whoever asks to publish. **[MUST NOT]** The bridge read them from any application's records:
a convention that wants its repositories published hands them over, and whether its records carry enough to do so is
that convention's question. ⚠ **The descriptor's fields are owed** before Form C is specified for commits.

### 5.3 The static layouts — two, and both need no server

**[MUST]** An emit target is reached through `bridge/git/emit:produce` (model §3) with an opaque
descriptor. Two layouts are specified; others may be added as conventions.

**Layout `objects` — git's dumb HTTP.** `HEAD` · `info/refs` (plain `<sha>\t<ref>`, sorted, **no `HEAD`
row**) · `objects/<xx>/<38-hex>` · `objects/pack/pack-<hash>.{pack,idx}` · `objects/info/packs` · and
**[MUST]** `objects/info/alternates` and `objects/info/http-alternates` **present and empty** — a shipped
deployment's measured note is that *"a 404 on them can livelock the dumb walker of git."* Git's own
protocol document: *"Dumb HTTP clients MUST make a `GET` request to `$GIT_URL/info/refs`, without any
search/query parameters."*

**Layout `bundle` — git's bundle URIs.** Git's own documentation: *"To provide a server-side implementation
of bundle servers, no other parts of the Git protocol are required. This allows server maintainers to use
static content solutions such as CDNs in order to serve the bundle files."* A bundle list carries
`bundle.version`, `bundle.mode` (`all` | `any`) and `bundle.heuristic = creationToken` for incremental
fetches.

⚠ **[MUST]** A `bundle`-only publication **not** be presented as a clone source on its own: git's own text
says *"The remote Git server is the ultimate source of truth, not the bundle URI."* **Bundles bootstrap;
`objects` is what makes a bare `git clone <url>` work.** The two compose on one origin.

⛔ **[MUST NOT]** Either layout be registered as an `EXTENSION-SUBSTITUTE` `content_layout`. That set is
closed, and Mechanism A's contract is **GET, then hash-verify the body against H** — which a sha1-named git
object cannot satisfy. ⇒ **two parallel surfaces on one origin, two readers, no shared verify path**, and
the git surface is **outside** the entity verify path by construction.

### 5.4 Refuse or report

**[MUST]** Model §3.1 applies. The instances git produces on the way **out** of this system, each refused
or reported per item, never dropped: a gitlink with no submodule to point at · a path a git tree cannot
represent · an entity whose type has no blob form. **[MUST]** The loss be enumerated per item.

## §6 How it connects to `entity-repo` and `entity-builds`

| | |
|---|---|
| **`entity-repo`** | The bridge **populates** a revision-versioned prefix with software-tree entries and version entries on ingress (§4), and **reads** them on egress (§5). ⛔ **It adds no repository semantics, and reads no repository record**: a publisher hands §5.2's header fields over in the emit request |
| **`entity-builds`** | A git-sourced build input is the version's **tree name** (`PROPOSAL-EXTENSION-PACKAGE` §3). **The git oid is a correspondence found from that name** (model §1.2), recomputable when the lowering was lossless (§3.6); a walker computes the edge as **Lane B** (§4.3) |
| **the chain** | A git import is a **source** of a chain: its tree name is the root (model §4.3), Lane B (§4.3) |

## §7 Conformance — what a check must discriminate

| # | check |
|---|---|
| C1 | an `ingress-only` deployment asked to emit — **a capability refusal**, not a generic failure and not a silent success (§2) |
| C2 | *absent* vs *not yet fetched* vs *unreachable* — **three answers, never one** (§3.4) |
| C3 | a held ref past its staleness window — **`stale`, with the value retained**, never deleted (§3.5) |
| C4 | an imported git author field presented as attributed authorship — **non-conformant** (§3.1) |
| C5 | a git oid in a build-input position — **refused** (§3.6) |
| C6 | a ref (`mutable: true`) cited as a stage input — **refused** (model §1.4) |
| C7 | ⭐ **Form W: a repository imported and re-emitted produces the ORIGINAL commit ids** (§5.2) |
| C8 | ⭐ **Form C: two independent publishers emitting one natively-authored repository produce byte-identical objects** (§5.2) |
| C9 | Form C claimed to reproduce an imported repository's ids — **non-conformant** (§5.2) |
| C10 | an emitted `objects` layout cloned by **stock git**, with the alternates keys present and empty (§5.3) |
| C11 | a gitlink raised into a target with no analog — **refused or reported per item** (§5.4) |
| C12 | a remote ref update where the remote moved underneath — **refused**, never forced (§3.7) |
| C13 | ⭐ a git import and a native commit of the same files: **one tree name**, two version hashes (§4.1) |
| C14 | an import writes the ingress record with **every** commit id mapping to the version, and **no** commit record and **no** egress equivalence (§4.2) |
| C15 | a tree correspondence **recomputed** from the entries matches the git tree id, for a fixture with an executable file, a symlink and an empty directory; a fixture with a `100664` entry says `recomputable: false` (§3.6) |
| C16 | ⭐ an imported commit that deletes a file carries a deletion marker against its parent, and merging it with another descendant of that parent **does not restore the file** (§4.1) |
| C17 | an imported two-parent commit that drops a path present only in its second parent marks it deleted (§4.1) |
| C18 | emitted tree objects spell a subtree `40000`; an imported tree spelling `040000` is lowered, reported as non-canonical, and re-emitted exactly by Form W (§4.1, §5.2) |
| C19 | after an import, every commit, tag and tree object is retained at `bridge/git/witness/…`, and the ingress record says whether the lowering was lossless (§4.2) |
| C20 | an import writes version entries and refs and moves neither `head`, the active branch nor the live tree; a write to the auto-versioned target prefix afterwards binds no deletion marker at a path the import added; a `merge` of the imported version transcribes it (§4.1) |
| C21 | a shallow import of a commit and a full import of it: two version hashes, one tree name, the shallow one marked in its ingress record (§4.1) |
| C22 | a version binding `d → directory` and `d/g` raises to the git tree id of the tree with only `d/g` (§4.1a) |

⛔ **Not ratifiable on prose.** C7, C8 and C10 are claims about what bytes a mechanism produces and what a
foreign client accepts. **The honest state of this draft is: authored; not yet exercised.** C10 in
particular needs a real git client against a real origin, and nobody has run one.

## §8 Out of DRAFT 1, deliberately

- ⛔ **Form C's canonical emission for commits** — blocked on the emit descriptor's fields (§5.2: header spelling, parent order). **Form C for trees and Form W are complete.**
- **Smart protocol, push over HTTP, partial clone, `git gc` policy, pack generation strategy.** *(A shallow
  import's mapping is §4.1's.)*
  Implementation, not specification — except that §5.3's `objects` layout **requires** packs or loose
  objects to be present, and says nothing about which.
- **Submodules as a first-class notion.** A gitlink is a refusal case (§5.4) until something needs it.
- **Issues, pull requests, reviews.** Not git objects; not this bridge; not any bridge.
- **Signed git commits (gpg/ssh).** They are header bytes a witness retains. **Verifying them is out
  of scope** — a git signature attests to a git identity, which §3.1 says is not a principal here.
- **LFS, filters, `.gitattributes` transforms.** Each is a lowering that is *not* byte-preserving;
  **[MUST NOT]** be enabled silently on ingress, and otherwise untouched here.

## §9 What this does not establish

- **No implementation exists.** Not of the bridge, not of either layout.
- **No clone has been served.** §5.3's mechanism is read out of git's documents plus one third party's
  shipped deployment; **nothing of ours has been exercised by a client.**
- **The sha256-object-format option is read from `git-init`'s documentation**, not tried.
- **No claim about any sibling's build state**, and no work order on any seat.

### Open questions

| # | question | settled by |
|---|---|---|
| O3 | A gitlink: refused (as drafted), or an entry naming another repository's version (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` O3)? | a repository that needs one |
| O4 | **An empty directory raised to git.** The object model holds it (`40000` → the empty tree), but git never writes one from a working directory and a checkout may not create it, so a git user's recommit drops it and its tree id moves. Raised and reported (as drafted), or refused? | the first native repository with an empty directory published to git |
| O5 | **Where an imported ref lands** — a REVISION branch beside the person's own, never the active one (as drafted), or a remote-tracking pointer as git keeps under `refs/remotes/`, and where an imported tip for the active branch waits until it is merged | the first importer that follows an upstream branch the person also commits to |
| O6 | **Deepening a shallow import.** The deepened commit is written beside the shallow one (§4.1); whether the versions already imported on top of the shallow one are rewritten onto it, and where the refs point afterwards, is unsaid | the first deepening of a repository someone has committed on |
| O7 | **A git working directory committed natively against the same repository imported.** The working directory holds `.git/`, ignored files, and an empty directory for an uninitialized submodule; the import has none of these. What a producer reading a git working directory excludes, so C13's *one tree name* holds for an ordinary repository | the first host that commits from a git checkout and imports the same repository |
| O8 | **One version emitted twice by Form C with different header fields** collides at `bridge/git/equivalence/{version_hash_hex}`, which holds one commit id where the ingress record keeps a list. A list here too? | blocked on Form C for commits (§8) |

## §10 What DRAFT 5 changed, and why

| finding | DRAFT 5 |
|---|---|
| ⛔ **an import that advanced `head` without transcribing was lost**: a checkout diffs from `head`, so it never transcribed the import, and the next auto-version bound a deletion marker at every imported path | §4.1: an import moves neither `head` nor the active branch; it reaches the live tree by `merge` or `checkout`, as a pushed version does. Not a head writer. C20 restated; O5 |
| ⛔ **a version holding a redundant `directory` raised two entries with one name** | §4.1a: a tree is raised from the bindings its name is computed over. C22 |
| duplicate entries were lowered to "the canonical entry", and neither is | refused |
| deepening, a git working directory beside an import, and a second Form C emission each had a builder's choice and no rule | O6–O8, open for whoever builds them |
| `foreign_kind` had two MUST spellings in §3.6; §5.2 still argued from REVISION §10.1's `root` row; §8 called the shallow clone implementation beside §4.1's rule | one spelling, with the format; §5.2 argues from §4.1a; §8 says partial clone only |

## §10a What DRAFT 4 changed, and why

| finding | DRAFT 4 |
|---|---|
| ⛔ **§4.3 required a stage record to declare a lane it has no field for** | the walker computes it (model §4.4) |
| §4.1 told readers to follow REVISION §10.1's `root` row, three paragraphs above the marker rule that contradicts it | §10.1's git mapping moves here; `root` is the entries' trie with markers |
| the importer writes heads and refs and was in no writer enumeration; whether it touched the live tree was unsaid | §4.1: versions and refs only, never the live tree; a head writer, named through R18. C20 |
| a shallow import gave one commit two version hashes with no rule | §4.1: parents dropped, `shallow` recorded, both versions listed. C21 |
| a link-target blob's correspondence; the object format "in the correspondence", which has no field for it; `system/emit/` | none for a link target; `foreign_kind` carries the format; `bridge/git/emit:produce` |
| the blob row's table cell carried the next paragraph | split |

## §10b What DRAFT 3 changed, and why

| finding | DRAFT 3 |
|---|---|
| ⛔ **imports skipped deletion markers**, so a file an imported commit deleted came back on merge (REVISION §4.4.4) | §4.1: markers against each mapped parent, carried forward. C16, C17 |
| ⛔ **the bridge depended on the repository convention** — two bridges and the conventions sit side by side (`SYSTEM-ARCHITECTURE` §2) | lowers to revision versions and software-tree entries; no `app/repos/` rule here; Form C's commit header fields arrive in the emit request |
| ⛔ **"recomputable" was claimed for every tree correspondence** | §3.6: true only over a lossless lowering; per object kind |
| git's object bytes spell a subtree `40000` | §4.1's table and note. C18 |
| object retention was a MUST in another document | §4.2: ingress retains every commit, tag and tree object. C19 |
| the ingress record had no shape; namespaces undeclared | §4.2's CDDL with `lossless` and the report; a **Namespaces** header line; correspondences found from our name and from a git oid (§3.3) |
| the git lowering and raising tables lived in the tree model's document | §4.1 and §4.1a |
| an empty directory raised to git is a tree git never writes | reported; O4 |

## §10c What DRAFT 2 changed, and why

| change | why |
|---|---|
| **§4.1: a git tree lowers to software-tree entries**; an import carries no deletion markers, so its root is its tree name | the model git converged on is adopted at L5 (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`); a native commit of the same files must meet the import |
| **§3.1, §4.2: imported metadata stays with the bridge**, in the witness and a new **ingress record** at `bridge/git/ingress/{version_hash_hex}`; no `app/repos/commit` by the importer; the egress equivalence is never written by ingress | a commit record's `author` must be its signer; DRAFT 1 carried the git author into one and placed it at a path REPOS DRAFT 2 no longer uses |
| §4.1: REVISION §10.1's version↔commit row is not one-to-one | two commits differing only in message are one version |
| **§3.6: a tree correspondence is recomputable; a commit's only from the witness** | a correspondence is confirmable only if both sides can be recomputed from bytes held |
| **§5.2: modes are carried**; Form C holds for trees; first parent and header spelling still owed | the software-tree entries carry exactly git's tree modes |
| **§6: a build input is a tree name**; `subgraph_type: "git"` removed | DRAFT 1 cited a PACKAGE rule PACKAGE had already removed |
| C13–C15 | each new rule has a check |
