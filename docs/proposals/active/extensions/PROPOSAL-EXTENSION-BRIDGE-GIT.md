# PROPOSAL — `EXTENSION-BRIDGE-GIT`: the version-control bridge, both directions, and the determinism that makes a re-emitted commit id checkable

**Status:** DRAFT 1 — 2026-11-28. **Preliminary** — authored so the
connection to `entity-repo` and `entity-builds` is designed rather than sketched. **It folds when a peer
imports a repository and a second peer re-emits it to the same commit id.**

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever imports from or publishes to git.
**Tier:** bridge extensions (`specs/bridge-extensions/`). **Reached-across, not stood-on**
(`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2).

**Proposes:** a new `specs/bridge-extensions/EXTENSION-BRIDGE-GIT.md`. **It replaces the sketch in
`EXTENSION-REVISION` §10.2, which names this document as *planned — not yet authored* and says the first
bridge specification authored settles the namespace.**

**Rests on:** `PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES`
(**the model; read it first** — the pair, the correspondence record, the two-digest rule, the chain) ·
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §4 (the seven questions, answered in §3 below) ·
`review REVIEW-2026-11-28-A-GIT-CLONE-OFF-A-CDN-IS-TWO-STATIC-MECHANISMS-THE-NIX-GRAFT-POINT-IS-A-SHA1-AND-A-GIT-READER-IS-A-SEPARATE-CONSUMER`
(`SC-21`…`SC-23`).

**Depends on:** `EXTENSION-REVISION` §2.1, §3.1, §10.1 (the DAG, the refs, the mapping table) ·
`EXTENSION-TREE` · `EXTENSION-CONTENT` · `PROPOSAL-APP-CONVENTION-REPOS` §3.3 (where commit metadata binds)
· git's own `gitprotocol-http`, `bundle-uri`, `git-init` documents, each fetched and grepped first-hand.

**Configuration space:** adds the install mode (`ingress-only` · `egress-only` · `both`) and, on egress,
the object format (§4.4). A header line is owed on fold.

**Terms:** git witness — the original git object bytes, retained so a re-emission is exact; §5.2
**Terms:** equivalence — a signed correspondence between a version entry and a git commit id; §5.1

---

## §1 What this bridges, and what it does not

**Git is a reached-across integration.** The system does not run on it, no part of the protocol depends on
it, and a deployment without it is complete. ⇒ `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2's second category.

**Three things this is not**, stated because each has been conflated in this corpus already:

1. ⛔ **Not a repository convention.** What a repository *is* in this system is
   `PROPOSAL-APP-CONVENTION-REPOS`. **This bridge translates; it does not define the noun.**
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
author's name and email are **data** carried into a commit record; they are not a principal in this system
and **[MUST NOT]** be treated as one.

**[MUST]** Egress acts as whatever identity the deployment configures toward the git remote (an SSH key, a
token, or nothing at all for a static publication). **[MUST NOT]** A protocol capability be inferred from
the ability to push, or the reverse.

⛔ **The asymmetry to state plainly:** git commits carry an author field that **anyone can write**. A
commit record in this system is attributed by a **detached signature at the invariant pointer**
(`APP-CONVENTION-REPOS` §3.3.1). ⇒ **an imported commit is UNATTRIBUTED in our sense**, with the git author
recorded as a claim. **[MUST NOT]** An imported git author field be presented as an attributed authorship.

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
| `bridge/git/correspondence/{git_oid_hex}` | the correspondence (model §1.2) for one git object |
| `bridge/git/witness/{git_oid_hex}` | the git witness bytes (§5.2), when retained |
| `bridge/git/equivalence/{version_hash_hex}` | the signed version↔commit equivalence (§5.1) |

**[MUST]** `remote_id` matches `[a-z0-9]+(-[a-z0-9]+)*` and is unique within the peer. **A reader holding a
git oid can construct the correspondence path without being told it** — derive-to-meet, the same property
the repository convention's commit records have.

⛔ **The imported CONTENT does not live here.** It lands as ordinary entities: trees, content, and version
entries at the repository convention's own paths. **`bridge/git/` holds only the bridge's own bookkeeping**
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
`foreign` carried **verbatim in hex**, and `foreign_kind` one of `commit` / `tree` / `blob` / `tag`.

**[MUST NOT]** A git object id be used as a name in the chain, as a build input, or as the identity of a
version. ⇒ **model §4.2's rule, and the reason is the hash:** git's default object format is **sha1**, and
this system names content by sha256. **A git name is correspondence. Never the name.**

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

### 4.1 The mapping is already written

`EXTENSION-REVISION` §10.1 carries it and **[MUST]** be followed: git commit → `system/revision/entry`,
git tree (flattened) → `system/tree/snapshot`, git blob → a content-store entity, commit parents →
`parents` (**mapped, then sorted by hash**, per §2.1's determinism rule), git ref → the revision extension's
refs, **the git commit's tree hash → `root`**.

### 4.2 ⛔ Where commit metadata goes, and the correction §10.1 needs

**[MUST]** Author, committer, message and timestamps bind at
`app/repos/{repo_id}/commits/{version_hash_hex}` per `PROPOSAL-APP-CONVENTION-REPOS` §3.3 — **beside the
versioned prefix, never inside it.**

⛔ **`EXTENSION-REVISION` §10.1 step 4 says *"at application convention paths (e.g.
`.meta/{version_hash}/{peer_id}/`)"* and does not say in-tree or sibling. Read as in-tree it is circular**
— the record for version *N* lands in the tree *N* names, producing *N+1*. **[MUST]** It be read as a
sibling prefix. **A one-sentence hygiene fix to §10.1 is owed and is tracked separately.**

### 4.3 **[MUST]** An import declares its lane

**[MUST]** Every stage record naming imported git content as an input declares **Lane B** — foreign bytes
this system did not evaluate (model §4.4) — **unless** the git content is itself entity-native.
**[MUST NOT]** Imported git content appear on a path presented as Lane A.

### 4.4 Object format

**[MUST]** A remote descriptor records its object format: `sha1` or `sha256`. ⭐ **A sha256 git repository
exists today** — `git init --object-format=sha256` — and in one it the weak link of §3.6 disappears, because
the foreign names are sha256 over git's own object encoding.

⚠ **At a cost git states plainly:** *"At present, there is no interoperability between SHA-256 repositories
and SHA-1 repositories."* The same document has since softened its warning — *"Today, we only expect
compatible changes"*, and sha256 repositories made with today's git *"will be usable by future versions of
Git without data loss."*

⇒ **[MUST NOT]** A deployment assume a remote's format; **[MUST]** it read it. **And the correspondence
records the format**, because a bare 64-hex git oid and one of ours are indistinguishable by shape and
would otherwise be confused on sight.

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

**The attractive claim:** since `EXTENSION-REVISION` §10.1 maps a git tree hash to `root`, and git object
construction is canonical, **two independent publishers emitting the git form of one repository produce
byte-identical objects and the same commit id** — a conformance check rather than an argument.

⛔ **That holds only if every byte git hashes is carried, and some of them have nowhere to live.** Named
explicitly, because an emitter that drops any one of them produces a *different* commit id and the property
silently dies:

| what git hashes | where it lives here |
|---|---|
| the tree's entry **modes** — `100644`, `100755`, `120000`, **`160000` gitlinks** | ⛔ **nowhere.** `tree = path → hash` has no mode. **Must be carried, or a round-trip is lossy** |
| entry **ordering** in a tree object | derivable — git's own sort order, stated in §10.1's *"expand trie root bindings into Git tree objects"* |
| the commit header's **exact field order and encoding** — `tree`, `parents` in original order, `author`/`committer` lines with timezone spelling, optional `encoding`, gpg headers | partly in the commit record; **the exact spelling is not** |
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

⚠ **First-parent and mode carriage are therefore OWED to `APP-CONVENTION-REPOS` or to this document before
Form C can be specified.** They are one field each; **they are not designed here because the repository
convention is held for its first implementer's review**, and adding fields to a held draft from a second
document is how two sources of truth start.

### 5.3 The static layouts — two, and both need no server

**[MUST]** An emit target is reached through `system/emit/git:produce` (model §3) with an opaque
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
| **`entity-repo`** | The bridge **populates** the repository convention's own records on ingress (§4) and **reads** them on egress (§5). ⛔ **It adds no repository semantics.** The only field it wants in that convention is §5.2's mode/first-parent carriage, and that is routed as an ask rather than written here |
| **`entity-builds`** | A git-sourced build input is a `source_ref` with `subgraph_type: "git"` — **already specified** (`PROPOSAL-EXTENSION-PACKAGE` §3), and the model's §4.2 governs it: **the git oid rides as correspondence, the chain is keyed on the entity name, and the stage declares Lane B** (§4.3) |
| **the chain** | A git import is a **root** of a chain, and **[MUST]** be a *declared external root* (model §4.3) when the imported bytes have no attestation behind them. **An undeclared one is a chain claiming more than it has** |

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

⛔ **Not ratifiable on prose.** C7, C8 and C10 are claims about what bytes a mechanism produces and what a
foreign client accepts. **The honest state of this draft is: authored; not yet exercised.** C10 in
particular needs a real git client against a real origin, and nobody has run one.

## §8 Out of DRAFT 1, deliberately

- ⛔ **Form C's canonical emission** — blocked on §5.2's two owed fields. **Form W is complete.**
- **Smart protocol, push over HTTP, shallow/partial clone, `git gc` policy, pack generation strategy.**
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
