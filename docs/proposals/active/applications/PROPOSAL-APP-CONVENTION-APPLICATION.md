# PROPOSAL — `APP-CONVENTION-APPLICATION`: the app wrapper — release, catalog, datasets, requests, and the adoption record

**Status:** DRAFT 7 — 2026-11-10, **amendment 1 2026-11-13** (`tags`, `derivation`, a file set dedups code), **amendment 2 2026-11-20** (*the same app* is the same code and the same ask; holding is not claiming; a release hash shown for comparison is 64 bits), **amendment 4 2026-11-27** (a release's closure is named, and *installed* means adopted and holding it), **amendment 9 2026-12-11** (one release for every platform, its payload a stack set; what a device is shown and asked reads the entry it runs; taking an update of a native program is the person's act), **amendment 8 2026-12-11** (a payload's closure is its kind document's to state; a stack release binds every `in` and its bound bundles are admitted only through its closure), **amendment 5 2026-11-28** (the request key is `slots`, the term is *app slot*, and an app slot is not a mount), **amendment 6 2026-12-08** (a payload that is files is named by its bundle name, so a release names the output its build attested; `app/application/file-set` is retired), **amendment 7 2026-12-11** (a `requires` word is a widening or an ability, `wasm-suspend` admitted; the stack kinds are release payload kinds and `native` becomes `native-stack`). **A prototype specification: build against it, and it is refined by
amendment as hosts and app publishers build.** It folds once two independent hosts exchange apps
through it. *DRAFT 4 is DRAFT 3 after both hosts built it and the deployed suite's publisher read it cold:
a `web-document` payload may be more than one file, so code a release ships is never assembled at run
time; `requires` says what its words protect, and a `blob:` worker is `eval`; the request keys are named
for what they give; a folder picked at run time has a key; and a fork takes saves only by the person's
hand.* *DRAFT 5 is DRAFT 4 after a host shipped it to a 55-app corpus: a shipped worker needs an origin per release, so a
host that cannot mint one refuses `worker`; navigating out is reach and is denied unless granted; R15's distinguisher is
derived and is at least 64 bits; a host may say two releases are the same code and may never merge them; a release can
name its own source, so a fork has a route; and the adoption record has a pinned home.* *DRAFT 6 is DRAFT 5 after a host
built the person's files for seven document apps: a pick may be **kept** across runs, when the release declares it and
the person is told, and it is listed and revocable beside the slots; a host may give the app its word for the place; the
host's picker may offer the disk; and §8's row for `x-fs` is wider than a folder pick. §12 lists every change and the
finding that caused it.* *DRAFT 7 is DRAFT 6 with every rule mapped to the operations it rests on (§4a), Q17 carrying the
three constraints a host found building grants as capabilities, and the tier line no longer telling a host there is no
surface to look for.*

**Tier:** applications (`specs/applications/`). **Format only** — no kernel feature, and it defines no operation. **Every
rule that names a mechanism rests on operations the substrate already specifies, and §4a lists them**
(`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0).

**Rests on:** `EXPLORATION-THE-APP-AS-A-TRANSFERABLE-UNIT-ONE-ENVELOPE-PER-PAYLOAD-PROFILE-AND-THE-THREE-THINGS-AN-APP-ASKS-FOR`
(§3–§5 are this proposal's design record) · `EXPLORATION-L5-APP-HOSTING-UNIFICATION` (the three axes;
this proposal answers its §5.1 — *one shared wrapper, per-payload documents*).

**Depends on:** `APP-CONVENTION-REFERENCE` §2.1 (the `pinned-ref` / `live-ref` atom, `content-hash`,
`peer-id`) · `EXTENSION-CONTENT` §6.4 (namespace-scoped content reads) · `EXTENSION-TREE` ·
`DOMAIN-LOCAL-FILES` §2.1–§2.3 and §7.1 (the file record, and the grant an app slot binds to) ·
`PROPOSAL-APP-CONVENTION-FILES` (the folder a slot or a picked folder is, and where a fork's source lands) · `SYSTEM-DATA-EXCHANGE`
§2 (republication and its evidence) · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b (the namespace it
declares). **No core change, no extension change.** The `DOMAIN-LOCAL-FILES` items an app-facing file
contract needs (ranged read, paged list, one chunk default, what a write acknowledges) are a separate
amendment to that extension, not this convention.

**Relates to:** `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` becomes the **`compute-program` payload kind**
(§5) · `PROPOSAL-SUB-PEER-ISOLATION-MODEL` remains the isolation half — **where** an app runs is the host's
decision there, and nothing here constrains it, except that per-app private state is keyed by the full
app identity (R12), which amends that proposal's `apps/<app-id>/`.

---

## §0 What this proposes

**An app is a release plus an opaque payload.** A release — which publisher, which app, which version,
how to present it, what kind of payload, what datasets it carries, what it asks for — is a small
content-addressed entity, signed by its publisher. A publisher lists its current releases in a catalog.
A person adopts an app by writing an adoption record that pins the release they took. Every byte involved
is an ordinary entity or content blob, so apps move by the machinery peers already have.

**What it pins:** five entity types (§2, §5.2), one published tree namespace and one content namespace per
publisher (§3), eighteen rules (§4), the payload kinds and the `requires` vocabulary (§5), and the
request vocabulary — files, workspace, app slots, a picked folder, what an app opens, and reach (§6–§7).

**What it deliberately does not pin:** any UI (launcher, manager, consent, update prompt); the message
contract between a running app and its host (each payload kind's own document, §5); payload formats; how
a host stores anything; and **what an app does with its data or its reach** — the convention makes each
choice expressible and attributable, and prefers none.

**Four layers, each blind to the one below it.** This convention is the first two:

| layer | what | where |
|---|---|---|
| what an app **is** and how it moves | release, catalog, adoption | here — the same for every payload kind |
| what an app **asks for** | files, workspace, app slots, a picked folder, opens, reach, `requires` | here — the same for every payload kind |
| how each kind is **wired** to what it was granted | messages over a channel; ports; real grants; a process and an IPC channel | each payload kind's document (§5) |
| how the host **stores** things | the tree, a browser store, a real disk through `DOMAIN-LOCAL-FILES` | the host's. **An app never sees it** |

---

## §1 Terms

| term | meaning here |
|---|---|
| **app** | a unit identified by `{publisher, id}`, existing in one or more releases |
| **publisher** | the peer that signs an app's releases and lists them in its catalog |
| **release** | one immutable version of an app. **Its hash is its identity**; its `version` string is a label |
| **payload** | the opaque thing a host runs |
| **payload kind** | what sort of payload, and so what sort of host can run it (§5) |
| **dataset** | a named set of keyed data blobs an app reads, described by a dataset index |
| **request** | something an app asks the person to grant: files, workspace, a app slot, a picked folder, what it opens, or reach (§6, §7) |
| **app slot** | a named place an app requests — *music, read-only* — that the person fills with a folder of theirs (§6.2) |
| **picked folder** | a folder the person chooses while the app runs, for that use unless the pick is kept (§6.4) |
| **kept pick** | a file or folder the person picked that stays granted across runs, because the release declared `keep_picks` and the person accepted (§6.4) |
| **opens entry** | a kind of file an app can open — by media type, extension or both — and whether it can write the file back (§6.3) |
| **workspace** | an app's own bulk storage, outside the entity system (§6.1, R17) |
| **the person's files** | what the person keeps, in the entity system, under their own files root (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a) |
| **source** | a publisher's catalog that a person has chosen to watch (§2.6) |
| **hold** | have an app's entities in your store — a cached copy, at the publisher's own paths (core §1.4) |
| **adopt** | record that you took a release, in an adoption record |

**Terms:** payload kind, payload kinds — the declared sort of payload a release carries, matched against what a host can run (§5)
**Terms:** dataset, dataset index — a named set of keyed data blobs an app reads, described by a dataset index (§2.3)
**Terms:** adoption record — the person's `app/application/adoption` entity, recording which release they took (§2.5)
**Terms:** catalog entry — one app's row in a publisher's catalog, naming its current release (§2.4)
**Terms:** private state — what a host keeps for one app on the person's behalf: saves, workspace, adoption, grants (R12)
**Term:** script source, run-time — a source expression in a frame policy's `script-src` (CSP's own term); *run-time* code is code a payload assembles while running, as opposed to code the release contains (§5.1)
**Terms:** app slot — a named place an app requests, filled by the person with a folder of theirs (§6.2)
**Terms:** opens entry — a kind of file an app opens, by media type or extension, with a read or write mode (§6.3)
**Terms:** picked folder — a folder the person chooses while an app runs, for one use unless kept (§6.4)
**Terms:** picker — the host's own window in which the person chooses a file, a folder or a destination; never the app's (§6.1, §6.4)
**Terms:** app identity — an app's full `{publisher, id}`, the key of all private state held for it (R12)
**Terms:** kept pick, kept picks — a pick that stays granted across runs, declared by the release and accepted by the person (§6.4)
**Terms:** file set — a `web-document` payload of more than one file, with an entry document (§5.2)
**Terms:** release-scoped address space — the addresses a host serves one release's own files at, and nothing else (§5.2)
**Terms:** release-scoped, release-scoped address — short forms of release-scoped address space (§5.2)
**Terms:** release hash, held release — a release entity's own content hash, its identity; a release a holder has in its store (§2.1, §3)
**Terms:** worklet, WebAssembly — the web platform's audio/paint worklet modules and its portable bytecode; named only where §5.1 binds `requires` for `web-document`
**Terms:** run time, app runs, app reads — while a payload is executing, as opposed to what the release contains; plain usage, no further meaning
**Terms:** person picks, person chooses — the person's own act of selection in a host's picker, which is the grant for a pick (§6.3, §6.4)
**Terms:** publishers apps — two publishers' apps, as in R1; plain usage
**Terms:** app saves, publisher error — an app's saves, its private state keyed by R12 (R18); a defect in what a publisher published, which a reader reports against that publisher and that entry only (R9, §2.4)
**Terms:** workspace — an app's own bulk storage outside the entity system, never synced or published (§6.1, R17)
**Terms:** app slots — plural of app slot (§6.2)
**Terms:** reach kind — one of `connect`, `media`, `image`, `links`: the mechanism a request uses (§7)
**Terms:** live road, static road — the two ways a reader reaches a publisher's bytes: a peer answering under grants, or a static publication anyone can read (§3, R16)
**Terms:** road — a way a reader reaches bytes; the live road and the static road (§3)
**Terms:** kind document — a payload kind's own document, which says how that kind is run and wired (§5)
**Terms:** deployed suite — the app suite and host already in use, whose shapes §8 maps onto this one
**Terms:** launcher — a host's surface for browsing and starting apps; never specified here
**Terms:** embedding page — the host page whose frames run apps; its policy narrows every frame on it (§7)
**Terms:** impersonator — a publisher presenting itself as another, by name or by a key chosen to resemble one (R15)
**Terms:** key segment — R12's `{id}-{h}`, the path segment that keys per-app private state (R12)
**Terms:** shared origin — an origin that answers for more than one release, or the host's own (§5.2)
**Terms:** shipped worker — a worker started from a file the release ships, not from a `blob:` (§5.1, §5.2)
**Terms:** supplier — the party a dataset's bytes come from: the publisher, a source, or the person (§2.3)

*Words avoided on purpose: **profile** (already names isolation profiles and several other things),
**manifest** (the blob manifest and a wire constant), **bundle** (a site's closure-complete artifact),
**import** (the `imports/` staging domain and a compute program's capability imports), **envelope** (the
core frame envelope), **mount** as a noun for the grant itself (`DOMAIN-LOCAL-FILES` mounts a root; a slot
is what an app asks for — **and as of Amendment 5 the request key is `slots`, so the avoided word is no
longer the key's own name**).*

---

## §2 The types

CDDL shows each type's `data`; every entity is the usual `{type, data}`. `content-hash`, `pinned-ref`,
`live-ref` and `peer-id` are `APP-CONVENTION-REFERENCE` §2.1. Unknown fields are preserved and never a
reason to reject (core §2.10), **except inside `requires`, which is a restriction and fails closed** (R4).

### 2.1 `app/application/release` — one version of one app

```cddl
release = {
  publisher:       peer-id,             ; who signs and lists it (R1, R13)
  id:              app-id,              ; unique within the publisher
  version:         tstr,                ; a label for people. The release hash is the identity
  ? replaces:      content-hash,        ; the release this one succeeds (R6, §2.5)
  name:            tstr,
  ? description:   tstr,
  ? tags:          [* tag],             ; presentation only: "puzzle", "developer", "maturity:labs", … (§2.4)
  ? glyph:         tstr,                ; one grapheme a host may show as the icon
  ? icon:          icon,                ; R14
  ? preferred_size: { ? width: uint, ? height: uint },   ; CSS px; an absent axis = fill
  payload_kind:    payload-kind,        ; §5
  ? requires:      [* requirement],     ; §5.1; a RESTRICTION — unknown ⇒ do not run (R4)
  payload:         content-hash,        ; an entity or blob, retrieved from the publisher's content namespace (§3);
                                        ;   for web-document, one document or a file set (§5.2)
  ? datasets:      [* dataset],         ; §2.3
  ? source_dataset: dataset-name,       ; §2.3: which of `datasets` is this release's own source
  ? derivation:    derivation,          ; §2.3: how its data and assets were made, and which of that is reproducible
  ? requests:      requests,            ; §6. Absent = asks for nothing (R5)
  ? saves:         { save_format: uint },               ; the app keeps saves, in this format version (R12)
}

app-id       = tstr .regexp "[a-z0-9]+(-[a-z0-9]+)*"
tag          = tstr .regexp "([a-z]+:)?[a-z0-9]+(-[a-z0-9]+)*"     ; a word, or a reserved prefix and a word (§2.4)
derivation   = { ? recipe: tstr, inputs: [* derivation-input] }
derivation-input = {
  name:         tstr,                   ; what the publisher calls it: "word frequencies", "station list"
  reproducible: bool,                   ; false: a snapshot, a key, or a source that will not answer again
  ? digest:     tstr,                   ; the upstream artifact's own digest, opaque here; never a content-hash
  ? note:       tstr,
}
payload-kind = "web-document" / "compute-program" / "entity-peer" / tstr   ; tstr: future kinds (§5)
requirement  = "eval" / "wasm" / "worker" / tstr                           ; §5.1
icon         = { kind: "svg", body: tstr }                  ; further kinds MAY be added; unknown → ignored
```

**`saves.save_format` is the publisher's, for the publisher.** **[MUST NOT]** A host inspects, migrates or
refuses a save because of it; a host is key→blob storage for saves and nothing more. The number is there
so that an app — and a person moving saves between hosts — can tell which format a save is in.

**`icon.kind`, not `icon.type`:** `type` is the outer field of every entity, and one word meaning two
things inside the same value is the confusion this convention keeps avoiding.

### 2.2 Hash dispositions (`SPECIFICATION-FORMAT` §8.4.6)

Every hash in this convention is **hold-and-fetch**: it travels in an entity and is used verbatim, never
re-derived. The one place a hash becomes a path segment (§3) uses the lowercase hex of the full hash,
format byte included, as core §3.5 does for invariant paths. **R12's per-app key is the one derived value,
and it is derive-to-meet**: a person's devices must compute the same key from the same release, so its
input is named exactly (R12).

### 2.3 `dataset` and `app/application/dataset-index`

```cddl
dataset = {
  name:      dataset-name,
  supplier:  "publisher" / "source" / "person",
  ? index:   content-hash,             ; REQUIRED for supplier "publisher"; ABSENT otherwise (R9)
  ? bytes:   uint,                     ; total stored size, so a host can show weight before the pull
  ? raw_bytes: uint,                   ; total size once the app has decoded it, where that differs
  ? format:  tstr,                     ; opaque to the host; lets a source's or a person's data be matched
}
dataset-name = tstr .regexp "[a-z0-9]+(-[a-z0-9]+)*"

dataset-index = {                      ; type app/application/dataset-index
  ? keys:   uint,                      ; entries in the whole index, across every page
  entries:  { * key => index-entry },
  ? next:   content-hash,              ; the next page, when one index would exceed a frame (§2.7)
}
index-entry = { bytes: uint, ? raw_bytes: uint, blob: content-hash }
key = tstr                             ; "/"-separated; no empty, "." or ".." segment; no leading "/"
```

**The host never learns what a key means, and the app never learns where the bytes came from.** An index is
content-addressed, so a dataset shared by two apps, or by two publishers, is held once.

**`raw_bytes` is the size a person is actually deciding about.** A dataset stored compressed can be several
times larger once decoded; a host showing only `bytes` understates what an app will unpack.

**Paging, honestly.** A single index of tens of thousands of keys fits one frame with a wide margin
(measured: about 47,000 keys encode to about 3 MB). The chain exists for the dataset that does not. **A
flat chain makes a key on page N cost N reads**, so a host whose access pattern is random will want a
two-level index (a first page that lists each page's first key and hash). That shape is not pinned until
a dataset needs it (§10 Q8).

**A release's own source.** `source_dataset` names one entry of `datasets` as **the files this release was built
from**: what a person forks and edits. It is a field rather than a reserved dataset name, because a field is typed and a
reserved name would take a word from every publisher's namespace. *The host never learns what a key means* still
holds for every other dataset. This one field is how a release says which dataset *fork* acts on.

- **[MUST]** `source_dataset` names a dataset in `datasets` with `supplier: "publisher"`. **[MUST]** A reader that finds it
  naming no dataset, or one with another supplier, treats it as a publisher error and offers no fork of that release.
- **Holding a release does not oblige holding its source.** A source is pulled when a person forks, never as a side
  effect of adopting.
- **A source has no `requires`, and a fork inherits none.** A fork's built payload is new bytes. Its `requires` and its
  reach are **declared** by whoever publishes it, never copied or derived (§5.1, §7).
- **[MUST]** *Fork* places the source in the person's files: it arrives as an import and the person's act places it in a
  new folder (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a, `PROPOSAL-APP-CONVENTION-FILES` F-9). A release cut from that
  folder is published under the person's own publisher key, from the person's own files. **It is a different app**
  (R1), and it inherits **no save, no grant and no signature** (R18, R13). Republishing someone else's release unchanged
  remains R7's explicit act, and is not a fork.

**How the data was made.** `source_dataset` rebuilds the payload from the files it names. It cannot rebuild what made
those files: a corpus scan, a live snapshot, a per-machine signing key, a pinned upstream address that will stop
answering. `derivation` says so: the recipe, and each input with whether it can be made again. It carries no authority
and a host enforces nothing from it. **It is there so a fork is honest:** a person forking a release with an input
marked `reproducible: false` is forking that data, not its generator, and a host that offers *fork* says which.
`digest` is the upstream artifact's own digest as its source publishes it, opaque to every reader here, and never
resolved as a content hash.

### 2.4 `app/application/catalog` — a publisher's current list

```cddl
catalog = {
  content_namespace: tstr,             ; where every blob a listed release names is bound (§3, R16)
  ? publisher_name:  tstr,             ; the publisher's own name for itself — a CLAIM (R15)
  entries: [* catalog-entry],
}
catalog-entry = {
  id:        app-id,
  release:   content-hash,             ; the current release. AUTHORITATIVE (R3)
  ? name:    tstr,                     ; display copies, so a launcher renders without fetching every
  ? glyph:   tstr,                     ;   release. Where a held release disagrees, the release wins
  ? tags:    [* tag],
  ? description: tstr,
}
```

- **[MUST NOT]** A catalog lists one `id` twice. **[MUST]** A reader that meets an `id` listed more than once
  treats it as a publisher error **for that `id` only**: neither entry is the current release, the app is
  shown as broken rather than as either release, and every other entry is read normally. One app's identity is
  `{publisher, id}` (R1), so two rows name one app, and R3 makes the entry's release authoritative, which
  cannot hold for two. Refusing the whole catalog would let one bad row hide every other app.
- **[MUST]** A catalog entry's `id` equals its release's `id`, and the release's `publisher` is the catalog's
  publisher. **[MUST]** A reader that finds either mismatch treats that entry as a publisher error, as for a
  duplicate; two entries whose releases carry one `id` are a duplicate of that `id`.
- **How a host groups apps is presentation, and the host's.** A launcher's shelves (*Games*, *Tools*) are
  folded from `tags` and anything else the host chooses. Two hosts may group one app differently and
  nothing breaks — **provided no durable state is keyed by the grouping** (R12). A publisher that wants an
  app found among games says so in `tags`.
- **`tags` are open words, and more than one may apply.** A host's filters come from the tags it holds, and a
  person may combine them. A host may still fold well-known tags into shelves. **A word with a prefix is reserved:**
  `maturity:` is the only prefix this draft defines, with the values `labs` (works, not finished) and `debug` (a
  tool for developing apps). **[MUST]** A host marks an app tagged `maturity:labs` or `maturity:debug` as such
  wherever it lists it; it MAY leave `maturity:debug` out of a default listing. **[MUST]** A tag with a prefix the host
  does not know is ignored for presentation, never treated as a word. **[MUST NOT]** A host keys durable state by a tag
  (R12).
- **The catalog is the publisher's one mutable pointer, and everything below it is named by hash.** New code is a new
  payload hash, which is a new release hash, which changes the catalog's own bytes. **So a reader's refresh of the
  catalog is the liveness mechanism for every app the publisher lists**: a host that re-reads the catalog cannot keep
  running superseded code without seeing that it is superseded. **[MUST]** A publisher whose republish changes a listed
  release's payload changes that entry's `release`, so the catalog moves (APP-29).
- *Informative.* **One catalog per publisher, not per grouping.** A host migrating from a shape with one catalog per
  set, and minting one per set into this one, writes each over the last: the published catalog then lists only the set
  that was minted last, and nothing reports the loss. Mint every set into one listing.

### 2.5 `app/application/adoption` — a person's record of what they took

```cddl
adoption = {
  app:        pinned-ref,              ; peer = the publisher; hash = the release TAKEN
  id:         app-id,                  ; so the catalog entry can be found again
  source:     live-ref,                ; peer = the publisher; path = its catalog
  ? taken_at: uint,                    ; ms since epoch, host clock — DISPLAY ONLY ("taken 3 May")
  ? granted:  requests,                ; what the person granted (§6)
  ? datasets: [* { name: dataset-name, data: pinned-ref }],   ; for supplier "source" / "person": what was chosen
}
```

**An update is a release that names the taken one in its `replaces` chain.** A catalog entry whose release
does not descend from the taken one is **different, not newer**. A host shows it as such, because a stale or
withheld catalog must not be able to offer a silent rollback (`EXTENSION-TREE` §3.3a: a publication time is
not evidence of freshness). Taking an update rewrites `app`. Not taking it is the absence of an act.

**`taken_at` orders nothing.** Like `APP-CONVENTION-FEED`'s `created_at`, it is what a launcher shows on the
line a person reads when deciding whether to remove something, and **[MUST NOT]** a reader relies on it for
correctness.

**Where an adoption record lives is pinned** (§10 Q3, closed in DRAFT 5). **[MUST]** A host keeps one adoption record
per adopted app at **`adoptions/{id}-{h}`** in the person's space, with `{id}-{h}` R12's key segment. On a shared peer it
nests under `storage/{identity}/`, as `files/` does. One person can run two different hosts on one identity, and two of
their devices must agree on what is installed. Both need a path that both derive (derive-to-meet, §2.2), and R12's
segment already is one.

- ⛔ **[MUST NOT]** A host grants an app write access to `adoptions/`. The record carries `granted`, and an app that could
  write its own adoption could widen its own authority, which is the move R6 exists to stop.
- **It is private, like the rest of the person's state.** It is not under `app/application/`, which is published (§3), and
  not under `files/`, which holds the person's folders (`PROPOSAL-APP-CONVENTION-FILES` F-1). **[MUST NOT]** A host
  projects `adoptions/` into its published root.
- **Sources stay the host's for now** (§2.6). They are pinned with the adoption record when a second host wants to share
  them.

**On removal, three things have three fates, and a host says which is which:**

| what | whose | on removing the adoption |
|---|---|---|
| the release, payload and publisher datasets | the publisher's bytes, refetchable (R2) | **reclaimable without asking** — a cache; a blob another held app still names is still held |
| saves and workspace | the app's private state (R12) | removed only if the person is told (R8) |
| anything in the person's files | the person's | **never removed** (R8) |

### 2.6 Sources

A source is a publisher's catalog path that a person watches, the same reader-driven relation as
following. The publisher never learns who watches. **This draft adds no type for it**: a host keeps its
sources as it keeps any followed path, and re-reads or subscribes to the catalog. The follow proposal
(`PROPOSAL-FOLLOW-THE-PATTERN-THE-SET-AND-THE-TWO-ROUTES`) is still a first pass, so this convention depends
only on a host being able to re-read a path. **The adoption record's location is pinned (§2.5); sources are
pinned beside it once a second host wants to share them** (§10 Q3).

### 2.7 Collection sides (`SYSTEM-DATA-EXCHANGE` §2.5)

Both collections here are **author-bounded**: a catalog grows only when its publisher adds apps, and a
dataset index only when its publisher adds keys. Neither grows with participation. **A dataset index that
would exceed a frame is split into pages chained by `next`.**

---

## §3 Where things are, and how a reader gets them

**[MUST]** This convention declares the published tree namespace **`app/application/`** for
`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b:

```
/{publisher}/app/application/catalog                          app/application/catalog
/{publisher}/app/application/releases/{id}/{release-hex}      app/application/release
```

- **[MUST]** The publisher's `app/application/` lies inside its published root's prefix (`EXTENSION-TREE`
  §3.3a), so the catalog is covered by the publisher's signed publication.
- **There are two roads to the bytes, and they differ in what can be promised:**
  - **The live road.** **[MUST]** The payload, every file of a file set (§5.2), every dataset index and every dataset blob a
    listed release names are **bound in the content namespace the catalog declares** (`EXTENSION-CONTENT` §6.4.2), and the
    publisher grants `system/content:get` on that namespace to any caller. That is the road a reader without
    a token takes, and it is what makes the catalog a publication (`APP-CONVENTION-SHARE` §2.5). ⚠ A
    publisher granting this through a `default` policy entry exposes more than the namespace; grant the
    namespace path itself (`APP-CONVENTION-SHARE`, `SHARE-10`).
  - **The static road.** A static publication is a directory of hash-named bytes served to anyone. There is
    no caller and no grant, so **the publication is the grant**, and `content_namespace` names the namespace
    the bytes are bound in on the live road only (R16).
- `{release-hex}` is the release's own hash, so rebinding a release path to different bytes is
  **detectable** by any reader (R2).
- **The type tags and the tree paths are different namespaces that share a spelling**
  (`GUIDE-APPLICATION-DEVELOPMENT` §2.3).
- **A held copy lives where core §1.4 puts every cached remote entity**: at the publisher's paths in the
  holder's tree. Whether a holder answers other peers' reads of those paths is its grant table's decision
  (R7).

---

## §4 Rules

| # | rule | why it cannot be left to a host |
|---|---|---|
| **R1** | An app's identity is `{publisher, id}`, and `publisher` is the release's own field. **[MUST]** Two publishers' apps with the same `id` are different apps. | otherwise the second publisher of `calculator` overwrites the first everywhere |
| **R2** | A release is immutable. **[MUST NOT]** A publisher binds different bytes at an existing `releases/{id}/{release-hex}` path. **[MUST NOT]** Removing an app from the catalog unbinds its release paths. | an adoption record pins a hash, and a person who pinned a release must still be able to fetch it |
| **R3** | **[MUST]** The payload is a `content-hash`, never inline bytes. **[MUST]** A reader holding a release treats it as authoritative over a catalog entry's display copies. | an inline payload exceeds a frame and defeats dedup; a display copy that won would let a catalog show one app and ship another |
| **R4** | **[MUST NOT]** A host rejects a release because its `payload_kind` is unknown or not runnable there; it **[MUST NOT]** run it either, and it **[MAY]** hold, show and serve it. **[MUST NOT]** A host runs a release with a `requires` entry it does not understand or will not meet. | a host that cannot run a kind is still a full participant in distribution; `requires` is a restriction and fails closed (core §2.10) |
| **R5** | **Nothing is ambient.** **[MUST NOT]** A host provides files, workspace, an app slot, a picked folder, an opens entry, reach, or a `requires` capability that the release did not declare — and, for everything in `requests`, that the person did not grant. **Two exceptions, both narrower than any grant:** reads of the app's own datasets and of its own payload files (implied by declaring them, §5.2), and a single file the person chooses for a single use — picked from inside the app, or opened with it from outside (§6). **Keeping a pick past its use is not this exception**: it is the `keep_picks` request (§6.4). | the only safe default. A capability given to every app because nothing could declare it is the failure the field exists to end |
| **R6** | **[MUST]** Anything a release requests that the adoption record's `granted` does not cover is asked before it is provided. A grant is never widened by an update. | an update is the classic route to widening an app's authority unseen |
| **R7** | **[MUST NOT]** A host lists or binds an app it holds under its **own** `app/application/` namespace, or binds its blobs in its own published content namespace, as a side effect of fetching, caching, previewing or adopting it. Republishing is an explicit act; a republished release is byte-identical and carries its publisher's signature (R13). **Whether a holder answers other peers' reads of the publisher's paths from its cache is its grant posture**, not this convention's. A host **[SHOULD]** make that posture visible to the person. | without it every reader becomes a silent distributor under its own name; the cache itself is governed by grants, like all cached data |
| **R8** | **The person's files are not part of the app.** Anything an app saved to the person's files, handed to the person, or wrote through an opens entry, an app slot or a picked folder belongs to the person. **[MUST NOT]** Removing an adoption removes any of it, or is presented as removing it. An app's saves and workspace are its private state, and **[MUST NOT]** a host removes them as an unannounced side effect of removing the adoption. | the publisher's bytes can be fetched again; the person's cannot. And an app's own state is not the person's files — the line is drawn by the act of saving to them (R17) |
| **R9** | A dataset with `supplier: "publisher"` **[MUST]** carry `index`; any other supplier **[MUST NOT]**. **[MUST]** A reader refuses a release that breaks either half, as a publisher error. A non-publisher dataset that is missing when it is used is not an error. | the supplier field is what keeps *who published this data* answerable |
| **R10** | **[MUST]** A host treats the payload as opaque beyond what its payload kind's document defines. | the host is blind to the payload |
| **R11** | Withdrawing an app from a catalog is **unlisting**, never erasure (`APP-CONVENTION-FEED` §7.5). Holders keep what they pinned, and R2 keeps it fetchable. | a published claim set is monotone |
| **R12** | **[MUST]** Wherever a host keys per-app private state (saves, workspace, adoption, grants — including an app slot's folder binding and every kept pick), the key is the full identity `{publisher, id}`, never `id` alone, **and never anything that can change while the app stays the same app** — a release hash, a version, or a host's grouping of apps (§2.4). **The key segment is `{id}-{h}`, where `h` is the lowercase hex of the first 8 bytes of SHA-256 over the UTF-8 bytes of the release's `publisher` field** — the canonical Base58 peer-id text, exactly as it appears in the release (core §1.5 gives each identity one such string). **Private state a host holds that records no publisher is UNATTRIBUTED:** **[MUST NOT]** a host assigns it to a publisher by assumption, and it keeps it (R8). A host that knows the publisher as a fact — it only ever held one source — re-keys it; otherwise it **[MAY]** let the person assign it. | id-keyed private state merges two publishers' apps of the same name; two readings of the input give two keys, and a guessed publisher hands one app's saves to another |
| **R13** | **[MUST]** A publisher publishes a detached signature over each listed release at `/{publisher}/system/signature/{hex}` (`SYSTEM-DATA-EXCHANGE` §2.2.1). **The signature's target is the release entity's hash** — not the publisher's published root, which is a different signature over a different thing. **[MUST]** A host verifies it before adopting a release, and before presenting any held or republished release as attributed to its publisher. A host **[MAY]** list a catalog without verifying each release. | otherwise a held or republished release cannot be presented as attributed (`SYSTEM-DATA-EXCHANGE` §2.2); verifying at listing time costs a catalog of N apps N fetches before anything renders, and adoption is where it matters |
| **R14** | **[MUST]** A host renders an `svg` icon as an inert image: no script, no external reference, no event handler. | it is publisher-authored markup drawn in the host's own interface |
| **R15** | `publisher_name` is the publisher's **claim** about itself, exactly as trustworthy as the rest of its catalog. **[MUST NOT]** A host presents it as verified. **[MUST]** Where two held publishers' apps would be shown with the same name, a host distinguishes them by something the publishers do not assert — the person's own name for a publisher, or **the publisher's fingerprint: R12's `h`, all 16 hex characters**. **[MUST NOT]** A host displays a shorter fingerprint, or one derived another way. ⛔ **The length is a security parameter**: the distinguisher exists against an impersonator, who can generate keys until a prefix matches, and 32 bits falls to that in hours on one machine. **At least 64 bits**, and R12's `h` is exactly 64. It is a **display value, never a key**: R12 keys state, and nothing is looked up by it. | anyone can call themselves Acme; R1 keeps two same-named apps apart in storage, and without this a launcher shows two identical tiles, one of which is an impersonation. Derived from `h`, two hosts and two devices show one string for one publisher |
| **R16** | **A static publication has no reader to grant, so nothing reachable from one is private.** `content_namespace` names the live road's namespace. **[MUST NOT]** A reader infers confidentiality from a namespace being declared. **[MUST NOT]** A host describes anything as private while its blob is reachable from a static publication. | on the dominant road the content store is a world-readable directory keyed by hash; a privacy claim built on a namespace there is false for everyone |
| **R17** | **Workspace is outside the entity system.** It is never content-addressed, synced or published, it has a per-app quota the person can set, and an app that exceeds it is refused with `quota` (in the payload kind's document). **[MUST NOT]** A host describes workspace as synced, backed up or shared. **The only road from workspace into the entity system is a write to the person's files** — a save, a file written back through an opens entry, an app slot, a picked folder — and that write is what makes the bytes the person's (R8). | an app's scratch storage is bulk and private by nature; the person must be able to tell what follows them to another device and what does not |
| **R18** | **Saves move between apps only by the person's hand.** A fork, a successor under a new publisher key, or any other release with a different `{publisher, id}` is a different app (R1), and starts with no saves. **[MAY]** A host offers the person a way to copy one app's saves to another app. **[MUST NOT]** A host copies, moves or merges saves between two identities on its own — not by matching names, ids or anything a publisher asserts. A copy leaves the source's saves where they were, under the source's own key (R12). The receiving app reads a copied save as it reads any save; `saves.save_format` is how it tells whether it can, and **[MUST NOT]** a host refuses the copy because the formats differ — the app decides. **[MAY]** A host states that two releases from different publishers have the same `payload` hash, worded as **the same code, from two publishers**: it is a fact the host verifies, not a claim. **[MUST NOT]** It merges, deduplicates or hides either release because of it. **[MUST]** Beside it, it shows where their `requests`, `requires` or `datasets` differ: equal code asking for different reach is the difference that matters. It offers nothing beside it but this rule's copy, which is the person's act. | a person who forks an app, or follows it to a new publisher, should keep their progress. But a host that carried saves across on a matching name would hand them to an impersonator (R15), and only the person knows that a fork is *the same game* to them |

## §4a Realization — what each rule rests on

**Each row names the operations a host or publisher uses to keep the rule, by the section that specifies them.** A row
that names no operation is a rule about a record's shape or a host's own conduct. Where a row says *a hole*, the
substrate has no part yet, and a host building it is prototyping that part.

| rule | rests on |
|---|---|
| R1 identity `{publisher, id}` | `publisher` is a `peer-id` (`APP-CONVENTION-REFERENCE` §2.1). **A publisher who is a person, across their devices, is a hole** — `EXTENSION-IDENTITY` is where it would be answered |
| R2 immutable release · R3 payload by hash | content addressing: `EXTENSION-CONTENT` `ingest` (§6.3), `get` (§6.2), namespace-scoped reads (§6.4) · core tree `put` at the release path; a static publication's signed root (`EXTENSION-TREE` §3.3a) |
| fetching what another publisher lists | core tree `get` / `list` on the publisher's `app/application/` paths · `EXTENSION-CONTENT` `get` (§6.2, §6.4) for payload and datasets · a name to a peer: `EXTENSION-REGISTRY` `resolve` (§2.1) · hearing of an update: `EXTENSION-SUBSCRIPTION` `subscribe` on the catalog path, or polling it |
| R4, R10 what a host runs | the host's own runtimes, matched against the payload kind (§5) and `requires` (§5.1) |
| R5, R6 nothing ambient; asked before provided | **today** a host's grant store (`DOMAIN-LOCAL-FILES` §7.1 for an app slot); **the direction** (Q17) is a core capability over the granted prefix (`ENTITY-CORE-PROTOCOL` §6.2 `request`, `delegate`, `revoke`, `configure`) held by the host for `{publisher, id}` |
| R7 holding is not republishing | no operation: a host does not `put` under its own `app/application/` namespace as a side effect |
| R8 the person's files are the person's | `PROPOSAL-APP-CONVENTION-FILES` F-7 (an app slot is an attachment on a folder) |
| R11 withdrawal unlists | `APP-CONVENTION-FEED` §7.5 |
| R12 | the key; no operation |
| R13 a signature per release | core `system/signature` (`ENTITY-CORE-PROTOCOL` §6.2) at `/{publisher}/system/signature/{hex}` (`SYSTEM-DATA-EXCHANGE` §2.2.1) · verification: `EXTENSION-ATTESTATION` `verify` for an attestation chain |
| R15 a publisher's name is a claim | the record; the hole in R1's row is what would make it more |
| R16 static publications are public | `EXTENSION-CONTENT` §6.4 |
| R17 workspace | **outside the entity system**: no operation, by design |
| R18 | no operation |
| §6 files, slots, picks, opens | `PROPOSAL-APP-CONVENTION-FILES` F-7, F-12 for what a slot is; the **host↔app contract** for how an app uses it — for `web-document`, its kind document (§5, owed; a deployed host contract is the evidence) |
| §5 `compute-program` | `EXTENSION-COMPUTE` `install`, `eval` (§3.1) · `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` |
| §5 `native`, WASI, a machine | **a hole**: each is a kind document behind the same contract (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §5) |

---

## §5 Payload kinds

**A payload kind says what runs the payload. It does not say how the payload is isolated** — that is the
host's decision under `PROPOSAL-SUB-PEER-ISOLATION-MODEL`, and the column below is only the usual choice.

| `payload_kind` | payload is | its document | usual isolation |
|---|---|---|---|
| **`web-document`** | one HTML document (a blob), or a **file set** whose entry is one (§5.2) | **owed — and it exists in two halves**: the run-time message contract the deployed suite's authors keep and the sequence the deployed host ships (§10 Q6) | sandboxed frame, opaque origin |
| **`compute-program`** | the `app/program/interface` descriptor **entity** | `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` | the generic host's sub-tree |
| **`entity-peer`** | a **peer image** — a peer with its own keypair that the host boots | **owed** — its format is not yet specified anywhere | its own peer and keypair |
| *(reserved)* **`native`** | a binary for a named instruction set and OS | not yet written (environment spike) | a native sub-peer |

**`entity-peer` is not "a host page that runs a compute program".** A host that runs a compute program
behind its own frame is running `compute-program` under an isolation it chose.

**Which kinds a host can run is a fact about the host.** `PROPOSAL-SYSTEM-DEVICE` §7's `offered` lists
dispatchable handlers only and must not be forked, so this convention does not put payload kinds there.
§10 Q5 asks for a sibling field in that proposal, to be weighed against its fingerprinting concern.

**A host gains a kind by gaining a runtime.** A desktop host that embeds a web engine runs `web-document`
apps from then on, with no change to any app or to this format. **And a host that cannot run a kind is
still a full host for distribution** (R4): it can fetch, verify, show, hold and serve every release.

### 5.1 `requires` — what the payload needs from whatever runs it

`requires` names a capability of the **runner**, not a permission from the person. A host that will not
provide an entry does not run the release (R4); a host **[MUST NOT]** provide an entry the release did not
list (R5). The entries are kind-neutral words; each payload kind's document says what an entry means for
that kind.

| entry | means | for `web-document` |
|---|---|---|
| **`eval`** | the payload turns run-time strings into code | **any** source that runs code the release does not contain: `'unsafe-eval'`, `'unsafe-inline'` not pinned by hash or nonce, `'strict-dynamic'` (which lets a trusted script load any other, `blob:` included), or a `blob:` / `data:` / `filesystem:` source — for a script, a worker or a worklet alike |
| **`wasm`** | the payload compiles WebAssembly | `'wasm-unsafe-eval'` |
| **`worker`** | the payload starts a worker from a file it ships | a worker source admitting the release-scoped address space (§5.2) |

- ⭐ **What these words protect, and what they do not.** They do not contain a hostile publisher: any app
  with `connect` reach can ship an interpreter and run whatever it fetches, and no runner policy can tell.
  **What contains a publisher is reach (§7) and `requests` (§6).** These words do two other things: they are
  the runner's defence against a string becoming code that nobody meant to run — markup injected through a
  document the app renders, a value it fetched — and they are an honest statement to the person. Every line
  below follows from those two jobs.
- **Code the release ships is format; code a payload assembles is `eval`.** The conformant floor for
  `web-document` admits the release's own inline scripts **by hash** (the host holds the verified payload and
  computes them at adoption), the release's own files through the release-scoped address space (§5.2), and
  nothing built at run time. A worker or worklet module that is a file in the payload, loaded by its address,
  is format.
- ⛔ **A `blob:`, `data:` or `filesystem:` source is `eval`, whatever it holds.** The payload mints the address while
  it runs, so the runner cannot tell a blob made from the app's own text from one made from a fetched string.
  That holds for a script, **a worker** and a worklet equally: `worker` covers only a worker started from a
  shipped file.
- ⛔ **`eval` is a capability, not a directive, and a floor can provide it by accident.** A frame policy that
  admits unpinned `'unsafe-inline'` or a `blob:` source lets any payload turn a string into code with no
  `'unsafe-eval'` anywhere. **A host whose floor does that provides `eval` to every release, which R5
  forbids.**
- **`eval` is a real widening, not a formality.** It turns *the app could ship an interpreter* into *any
  string the app touches may run with the app's full authority*. A host **[SHOULD]** tell the person an app
  requires `eval` before running it.
- **`wasm` is narrower than `eval`, even for a fetched module**: WebAssembly code reaches only what the
  shipped script hands it as imports. That is why it is a word of its own.
- **A single-document payload has no file to load a module from.** Until it is published as a file set
  (§5.2), a module it builds from its own text needs `eval`. A publisher **[MAY]** instead ship the app
  without the module where it has a fallback; a host **[MUST NOT]** provide the source anyway "because the
  code is in the document" (R5).
- **What a host provides is a ceiling.** A payload may ship its own narrower policy, and the two
  intersect, so a host that tells the person *"this app may start a worker"* states what it allowed, not
  what the app will do.
- **These are not reach and are never spelled in §7.** A network policy cannot express a code policy, and a
  code policy grants no network.

**The line between `requires` and `requests` is the design result, stated once:** *a grant names something
the entity system can refuse; a `requires` entry or a reach kind names something only the runner can
refuse.* Both are declared in the release, both are subject to R5, and only `requests` is the person's to
grant.

### 5.2 A `web-document` file set — the release's own files, at addresses that answer nothing else

```cddl
file-set = {                           ; type app/application/file-set
  entry: file-path,                    ; the document a host loads first; a key of files
  files: { + file-path => file-entry },
}
file-entry = { bytes: uint, blob: content-hash, ? media: tstr }
file-path  = tstr                      ; "/"-separated; no empty, "." or ".." segment; no leading "/"
```

A `web-document` payload is either one HTML document, as before, or a file set: an entry document plus the
scripts, worker and worklet modules, WebAssembly, fonts and images it loads by address. **It exists so that
code an app ships is never assembled at run time** (§5.1): a recorder worklet, a decoder worker or an
emulator's CPU module is a file, loaded by its address, and needs no `requires` entry beyond what it does.

- **[MUST]** Every file of a file set is bound in the catalog's content namespace, with the payload (§3).
  **[MUST]** A host verifies each file against its `blob` before serving it, as it verifies the payload
  (APP-3).
- **[MUST]** A host serves a file set's files at a **release-scoped address space**: addresses that answer
  with **that release's** listed files, matched exactly, and with nothing else — not another release's, not a
  proxy for anything, nothing the payload can write, no redirect, no query, and no path that decodes to a
  different one (an encoded `/` or `.` is refused, never decoded). The space is keyed by the **release
  hash**, never by `id`, so an update never changes what an address a held release uses answers.
- ⛔ **[MUST] The space is its own origin** — never the host's origin and never another release's. A
  publisher's file opened directly, outside any frame the host built, must not run with the host's
  authority: on the host's origin it would reach every app's saves and the host's keys. **[MUST]** Every
  response from the space carries the release's granted frame policy, including a `sandbox` directive, so
  a document or worker loaded from the space is bound by the grant however it was reached — a policy on
  the embedding frame does not travel to a document loaded into it. **[MUST]** The host sets each response's
  media type itself and forbids sniffing; a `file-entry`'s `media` is the publisher's hint, not the type
  served. **[MUST]** The floor's script hashes are computed for every HTML file of the set, not only the
  entry.
- **[MUST]** A host serves a release's space only while it runs that release. **[MUST NOT]** A held or
  previewed release is served there: R4 lets a host hold and show what it does not run, never execute it.
- **[MUST]** The space is answered by the host itself — a scheme it registers, or a worker it controls —
  and **[MUST NOT]** a request to it is forwarded to a server or logged by address. The address of a
  request is something the payload chose, so a space that reached a server would be a channel no reach
  grant covers.
- **Because the space answers only bytes the release contains, admitting it as a code source is format** —
  not `eval`, and not reach. **[MUST NOT]** A host admits as a code source any address space that can
  answer anything the release does not contain.
- **An app's reads of its own files are R5's first exception**, like its datasets. A dataset is data the app
  reads by key; a file set is the payload itself, loaded by address. Data the app interprets belongs in a
  dataset, code it runs belongs in the file set.
- **The address form is the kind binding's** (§10 Q6): an origin per release that a browser host answers
  from a worker it controls, a scheme a native host registers.
- ⛔ **A shipped worker costs an origin per release `[MUST]`.** Measured in two engines: a dedicated worker
  starts only when the **starting document's effective origin is real**. A sandboxed document without
  `allow-same-origin` has an opaque origin and can start no worker but a `blob:` one, which is `eval` (§5.1).
  So a release that `requires: ["worker"]` runs only with its documents at **the release's own origin** with
  `allow-same-origin` relative to **that** origin. Granting `allow-same-origin` on any shared origin, and above
  all on the host's own, is the hole this section's first rule closes. ⇒ **[MUST]** A host that cannot give a
  release its own origin refuses `requires: ["worker"]`, naming the reason. **[MUST NOT]** It serves the file
  set from a shared origin with `allow-same-origin` as a fallback. *(A native host registering a scheme per
  release can meet this; a browser host on a static origin with no per-release subdomain may not, and then
  `worker` is honestly unavailable there.)* Worklets and module scripts are fetched in CORS mode and are not
  bound by this.
- *Informative.* **`location.origin` is not a witness of opacity.** A document served from an origin and sandboxed
  without `allow-same-origin` reports the URL's origin there while its effective origin is opaque; only a `srcdoc`
  document reports `"null"`. Same-origin storage is a witness: it throws in an opaque origin and answers in a real
  one.
- **A file set is author-bounded** (§2.7). One that would exceed a frame is not provided for in this draft.
- *Informative.* **A file set is also how shipped code dedups.** Each file is its own blob in the content namespace, so
  one module shipped byte-identical by many releases, or by many publishers vendoring one upstream release, is held
  once. Code inlined into a single document is invisible to the store. A host never concatenates a payload's files into
  a document the publisher did not sign: the entry document loads them by address.

---

## §6 Requests

**Each key says what it gives the app**, so a person reading a manifest cold can tell what was asked for
without this document.

```cddl
requests = {
  ? files:       true,                 ; §6.1 hand files to the person, and take files they pick
  ? workspace:   true,                 ; §6.1 the app's own bulk storage, outside the entity system
  ? slots:       [+ slot],            ; §6.2 standing folders, each named by a slot
  ? folder_pick: access-mode,          ; §6.4 a folder the person picks while the app runs
  ? keep_picks:  true,                 ; §6.4 a pick may stay granted across runs, if the person accepts
  ? opens:       [+ opens-entry],      ; §6.3 the kinds of file the app can open
  ? reach:       reach,                ; §7
}                                      ; reserved key: stream (§10 Q10)
slot        = { name: slot-name, mode: access-mode, ? suggest: tstr, ? why: tstr }
opens-entry = { ? media: tstr, ? ext: [+ tstr], mode: access-mode }   ; at least one of media, ext
slot-name   = tstr .regexp "[a-z0-9]+(-[a-z0-9]+)*"
access-mode = "read" / "write"
```

**An app never sees where anything is.** Every file an app reaches through §6 is named to it by a run-time
file handle, a slot-relative path or a path inside a picked folder; never by a tree path, a peer, a namespace
or a URL. **The app never learns where the bytes went** — the same property the datasets give (§2.3),
applied to the person's files.

- **Datasets are not a request.** Declaring them on the release (§2.3) is the whole of it (R5's first
  exception).
- **An unknown key is not provided, and it is reported.** It is preserved like any unknown field (§2) and is
  never a reason to refuse the release, so a misspelled request is a request for nothing. A host or a
  minting tool **[SHOULD]** report an unknown key in `requests` where the publisher or the person will see
  it.
- **A request a host cannot read is not provided — never narrowed to one it can.** An app slot whose `mode` is a
  word the host does not know is not downgraded to `read`: that would be a grant the person was never asked
  for. The host says why the request was not provided.
- **The unit dropped is the single entry**: one slot, one opens entry, one origin — never the whole list or
  the whole `requests`. An opens entry with neither `media` nor `ext` is dropped as a publisher error.
- **A release that asks for nothing omits `requests`** **[SHOULD]**, rather than carrying an empty map, so
  that re-minting a release from the same source gives the same bytes and the same hash.

### 6.1 Files and workspace

| key | what the host provides | notes |
|---|---|---|
| **`files`** | hand a file to the person (*Save to* the place the host names); receive files the person picks | a single pick for a single use needs no key (R5's second exception); `files` is a standing channel for both directions |
| **`workspace`** | the app's own bulk storage, with a version check against concurrent windows | **outside the entity system** (R17); keyed by R12; quota and `quota` refusal |
| *`stream`* | *reserved* — the host hands the app chunks of a continuous source, or takes chunks from it | not specified in this draft |

**The host names the place; the app never does.**

- **[MAY]** A host tells an app its word for the place showing the person's files, as a label in the payload kind's
  offer.
- **[SHOULD]** An app shows that word wherever it names the place, and **[SHOULD NOT]** name the place itself. A person
  then sees one name in every app, the host's. An app with no word from its host uses a neutral one.
- **[MAY]** A host's picker offers **this device** — the real disk of the machine in front of the person — as one
  destination beside the person's files.
- **[MUST NOT]** The host tells the app which one was chosen beyond what the app needs to show. The app sees a save that
  succeeded. On a host with a disk bridge, the device row is a write into a mounted folder; in a browser it is a
  download. ⚠ *2026-12-13: there is no mounted folder; the device row is a write under a root of `EXTENSION-HOST-FILESYSTEM` (`PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §15).*

### 6.2 App slots — the app names a slot, the person picks the folder

An app slot asks for a **standing** grant over one folder of the person's files, named by the app only as a slot:
*`music`, read*. **The app does not name a path.** The person chooses which folder fills the slot, when the
host asks; the host records the binding as private state keyed by R12; and the app addresses files as
`{slot}:/{relative path}`.

- **Why not a path.** A path names *where* in someone else's files; a slot names *what* the app needs, so the
  person grants the least that serves it. A path also breaks on a shared peer, where the person's files root
  is under `storage/{identity}/files/` (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a).
- **What the grant is.** The folder is a folder of the person's files (`PROPOSAL-APP-CONVENTION-FILES` F-1), or a
  directory inside one, and the grant's `resources` is its prefix. On a host using `DOMAIN-LOCAL-FILES` the binding
  is a §7.1 `grant-entry` whose `operations` follow `mode`. Other hosts keep it their own way; the app cannot tell.
- **An app slot is not a mount, and the two are different kinds of thing.** A slot is an **authorization** —
  a standing grant over a folder the person chose. A **mount** is an **attachment**: a folder bound to a host
  directory, whose bytes the disk holds, read *through* the folder (`DOMAIN-LOCAL-FILES`). ⚠ *2026-12-13: withdrawn as a binding; a folder is linked to a root (`PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §15, `APP-CONVENTION-FILES` Am. 19). The distinction from a slot stands.* Filling a slot
  binds no disk and moves no bytes, and no host could implement it as a root mapping. A mount is one of a
  folder's attachments; a slot is one of an app's requests. `PROPOSAL-APP-CONVENTION-FILES` §3's glossary
  rules them apart, and this document's §1 keeps *mount* on the words-avoided list for that reason.
- `suggest` is a hint for where a picker starts (*"Music"*), never a path. `why` is shown to the person.
- **[MUST]** A host normalizes a slot-relative path and refuses one with an empty, `.` or `..` segment, or
  one that resolves outside the folder bound to the slot. **Refusing every `..` segment outright satisfies
  both halves** and leaves no resolve-then-compare step to get wrong. A link inside the folder that leads out
  of it is the second half's case; on a host using `DOMAIN-LOCAL-FILES` that is §8.3's containment rule.

### 6.3 `opens` — the kinds of file an app opens

An opens entry declares a kind of file the app can open — by media type, by file extension, or both — and
whether it may write the file back. **A host builds *Open with* from these entries, and the app's own file
picker accepts from the same list.** Opening a file with an app is R5's second exception — one file, one
use — and `mode: "write"` lets the app write back to **that file only**, for that use. **A file opened with the app is
kept past that use only as §6.4 keeps a pick**: the release declares `keep_picks`, and the host told the person at the
act.

- **[MUST]** An entry carries `media`, `ext`, or both. **A file matches an entry when its extension is in
  `ext`, or its media type matches `media`** — extensions compared without the leading dot and without
  regard to case, and a `type/*` media type matching every subtype of `type`.
- **[MUST NOT]** A host supplies a `media` an entry does not carry, or drops an entry because it lacks one.
  An extension is what a file actually carries and what a person sees; a media type is usually a host's guess
  from the extension, and a guessed declaration differs between two hosts.

### 6.4 `folder_pick` and `keep_picks` — what the person picks while the app runs

`folder_pick` asks to let the person pick **a folder while the app runs** — to list it, read it, watch it, and, with
`write`, write into it. **The pick is the grant**: the app learns nothing of the person's files until the person
chooses, and gets only the folder chosen. A file the person picks or opens with the app is R5's second exception (§6.3).

**A pick ends with the use unless it is kept.** When the run ends, the grant ends. A pick is **kept** — granted again on
every later run, until the person takes it back — when, and only when, **all four** hold `[MUST]`:

1. **The release declares `keep_picks: true`.** A person reading the manifest cold can see that this app may hold
   standing grants it did not name in advance. Nothing is ambient (R5).
2. **The person is told at the pick that it lasts**, and can choose *this time only*. A pick kept silently is a standing
   grant the person never saw as standing.
3. **The host lists every kept pick beside the app's app slots, and the person can take any of them back.** Taking
   one back ends it on the next request, and the app sees a refusal, never a silence.
4. **It is keyed by R12**: the full `{publisher, id}`, never `id` alone, so a second publisher's app of the same name gets
   none of it. It survives a new release of the same app (R6 still holds: it is never widened), and never passes to
   another identity except by R18's copy.

**Why these four are enough.** The per-use rule protects four things:

- **least authority** — only the thing chosen;
- **informed consent** — a standing grant is seen as standing;
- **revocability**;
- **no widening**.

A app slot keeps them by being named in advance; a kept pick keeps them by conditions 1 to 4. **How many kept picks an
app holds is not a security property**: each is a separate act of the person's, and each is listed. Without kept picks,
an app that links a document to its file, or opens a project folder, forgets it at every start.

- **[SHOULD]** A kept pick follows its file or folder when the person moves or renames it, and a kept pick whose target
  is gone is a refusal that says so, never a quiet re-creation.
- **[MUST]** Paths inside a picked folder are normalized and refused as §6.2's are.
- **It differs from `files`**, which moves single files, **and from a app slot**, which is standing and named in
  advance. An app that needs one particular folder on every run asks for a slot. An app that lets the person choose,
  and remember the choice, asks for `keep_picks`.

### 6.5 Names

**The names carry no experimental prefix.** A deployed contract spells the requests `x-files`,
`x-workspace`, `x-opens`, `x-slots` and `x-fs` (and, outside `requests`, `x-assets` for datasets and
`x-eval`, `x-wasm`, `x-worker` for `requires`). Once they are in a convention they are standard, so they are
renamed once (§8). How each request is invoked is the payload kind's document (§5). Telemetry an app
reports grants it nothing, so it is not a request and belongs in that document too.

---

## §7 Reach

```cddl
reach = {
  ? connect: origins,                  ; programmatic requests and sockets
  ? media:   origins,                  ; audio and video elements
  ? image:   origins,                  ; images
  ? links:   bool,                     ; may open an outside page — in a new browsing context, or by
                                       ;   navigating its own frame away
}
origins = [+ origin] / "any"
origin  = tstr                         ; scheme "://" host [ ":" port ] — no path, no wildcard inside
```

- **Reach is declared, never derived.** **[MUST NOT]** A host refuses or narrows a release because its bytes
  appear to name different origins. A scan of a payload cannot check a declaration in either direction: an
  attribution string is indistinguishable from an endpoint, and an app whose origins live in its data names
  none of them in its bytes. **The publisher's declaration is the claim; the host's enforcement is the check.**
- **A reach kind names the MECHANISM a request uses, not its intent.** An image fetched by a programmatic
  request and then drawn is `connect`. A host can enforce only mechanism, so a declaration by intent would
  break an app with both parties right.
- **`"any"` is the correct answer for a class, not an escape hatch.** An app whose origins are its data — a
  radio directory, a channel list — or are typed by the person while it runs declares `"any"` on the kinds it
  uses. A host shows it as such, and a deployment can refuse the class outright. A host **[MAY]** narrow, while
  the app runs, to what the person supplied; that is the host's affordance, not the release's declaration. Local
  schemes such as `data:` and `blob:` are not reach and are not governed here.
- **[MUST]** An origin is compared after normalization: scheme and host lowercased, host in its ASCII
  (A-label) form, a default port removed. `ws` and `wss` are origins in their own right. **A host refuses an
  origin that does not normalize — that origin, not the release — and does not rewrite one.**
- **Per kind, because enforcement is per kind.** A policy derived only from `connect` leaves audio and image
  traffic ungoverned. **Reach may be granted in part**, kind by kind; an app is run with what it was granted.
- **Reach is a network policy and cannot be a code policy.** It bounds what an app can contact; it does not
  contain what an app runs. That is `requires` (§5.1).

**Enforcement is the host's, per payload kind, and the kinds land in different mechanisms.** For
`web-document` (informative until that kind's document is written):

| reach kind | where a host enforces it |
|---|---|
| `connect` · `media` · `image` | the frame's content-security policy, built from what was **granted** |
| `links` | a new browsing context: the frame's sandbox, which a delivered policy cannot carry. **The frame navigating itself away**: neither its own policy nor the sandbox stops that, so the embedding page's `frame-src` does. A navigation carries whatever the app writes into the address, so without it every app has an outside channel with no grant. *Measured in two engines: `frame-src` alone on the embedding page closes it, and narrows nothing else, because nothing falls back to it* |

- **`links` is denied unless granted `[MUST]`.** A release that does not declare `links`, or was not granted it, cannot
  open an outside page or navigate its frame away. ⚠ **The self-navigation half is enforced page-wide**: the embedding
  page's `frame-src` governs every frame on the page, so allowing an origin for one app allows it for all. **[MUST]** A
  host that cannot express a `links` grant for one app alone (its own page, its own window, or a navigation it
  intercepts) refuses a release that declares `links`, naming the reason, rather than granting it to every app.
- ⚠ **A payload the host delivers by value can carry its policy; a payload served by URL from an origin the
  host does not control cannot.** For a by-URL payload the host has **no enforcement point** — only the
  server that serves the document does — and a host **[MUST NOT]** present such a payload's reach as enforced.
- ⚠ **Policies on the embedding page narrow every frame by intersection.** A host that later adds a
  page-level policy changes every app's granted reach, and breaks every app that requires `wasm`, with no
  failure pointing at the page.
- ⚠ **An opaque-origin frame has no `self`.** A policy that names `'self'` grants nothing, and every local
  source must be spelled.
- ⚠ **Name resolution a payload can trigger** (a prefetch hint, for one) reaches a resolver without any request policy seeing it. A host **[SHOULD]** switch it off in an app's frame where the engine allows, and **[MUST NOT]** describe an app with no reach as unable to signal out while it cannot.
- For `compute-program` there is no reach except host-provided ports.

---

## §8 From the deployed shape to this one

| deployed | here | why |
|---|---|---|
| `app/app-catalog`: every entry's metadata inline, no version, no link to the bundle | `app/application/catalog`: entries pin a **release hash** | the pin is what makes adoption, update checks and verified fetch possible |
| `app/app-bundle` carrying the HTML as an inline text field | a **payload blob** named by the release, or a **file set** (§5.2) | frame budget; dedup; chunked transfer (R3); modules shipped as files |
| bundle found by path convention (`bundles/{id}`) | found by hash from the release | a version must be pinned, not looked up |
| `version` in the source manifest, not catalogued | **required** in the release | |
| `type: canvas-game / tool / …`, also splitting games from apps | `tags` (presentation; `category` until amendment 1) + `payload_kind` (runtime) | one field was doing two jobs |
| `icon: {type, body}` | `icon: {kind, body}` | `type` is the entity's own field (§2.1) |
| `x-assets: [names]` + `app/app-asset-index` (`key → {size, blob}`) | `datasets: [{name, supplier, index, bytes, raw_bytes}]` + `app/application/dataset-index` (`bytes` for `size`, `raw_bytes`, `keys`, pageable) | weight before the pull; the supplier |
| `x-files: true`, `x-workspace: true` | `requests.files: true`, `requests.workspace: true` | no experimental prefix; one key per thing given |
| `x-fs: true` | whichever the app uses of `requests.files`, `requests.folder_pick` with a mode, and `requests.keep_picks` (§6.1, §6.4) | the deployed key covers file picks, folder picks, write-back and picks that last; mapping it to a folder pick alone drops the rest |
| `x-opens: [{ext, media, as: view/edit}]` | `requests.opens: [{media, ext, mode: read/write}]`, either of `media` / `ext` | one mode vocabulary for opens entries, app slots and picked folders |
| `x-slots: [{name, suggest, mode, why}]` | `requests.slots` | the same shape, standard |
| `x-eval: true`, `x-wasm: true`, `x-worker: true`; `wasm` and `worker` granted to every app | `requires: ["eval" / "wasm" / "worker"]` | declared by the apps that need them, withheld from the rest (R5). A worker or worklet built from a `blob:` is `eval` until the module ships as a file (§5.1, §5.2) |
| `reach` on a catalog entry, and origin tables in app source and a test harness | `requests.reach` on the release | the declaration moves to where a host can read it, on the thing that is signed |
| `/{peer}/apps/{set}/…` (an undeclared top-level domain) | `/{peer}/app/application/…` (declared, §3) | a convention that pins a path declares it |
| sets `games` / `apps` as path segments | **nothing** — a host's grouping, folded from `tags` (§2.4) | presentation, not location. **State a host keyed by set is re-keyed by R12 where its publisher is a fact** — the host only ever held one source for it; otherwise it is unattributed (R12), never assigned from a catalog that happens to list the same `id` |
| saves and work files keyed by app id under one host's private space | keyed by `{publisher, id}` (R12); state with no recorded publisher is unattributed | two publishers, one id |

**Not every row is a rename.** `x-assets` → `datasets` is a new subsystem (an index named by hash on the
release, where the old one was a tree path); a single-document payload that builds modules becomes a file set;
state keyed by set is re-keyed. **A cutover to this convention is safe only once the new shape can express
everything the old one declared** — a host that flips its writer before then drops a declaration for every
app at once, as a format change, where the app's own failure points at the app.

**No compatibility shim in the format.** There is no installed base to protect: the convention carries one
shape, with no dual encoding and nothing to negotiate. **A "side" is an implementation — a publisher's and a
reader's — and one host may be both:** where a host mints the published entities itself from an author's
plain files, the whole cutover is that host's one republish.

**A host's own reader is not the format.** A host whose people already hold old-shape entities in their own
stores **[MAY]** read them during its own rollover, with an end stated in its own code. **[MUST NOT]** It
writes, publishes or serves the old shape, or accepts it from another peer as this convention.

---

## §9 Conformance — what a check must discriminate

The cases, not the artifacts (`GUIDE-APPLICATION-DEVELOPMENT` §3). Ids are stable; a check whose meaning
changed says so.

**How a refusal is observed.** Where a check asks whether a host *blocked* something, it observes **the
host's own report of the refusal** (for `web-document`, the engine's policy-violation event naming the
directive) — never a failed request, which can fail for other reasons and fails differently in different
engines.

| id | a check drives | and must tell apart | rule |
|---|---|---|---|
| **APP-1** | two publishers listing the same `id`, both adopted | both kept, with separate saves and workspace, from one shadowing the other | R1, R12 |
| **APP-2** | a held release whose `name` differs from its catalog entry's copy | the release's name shown, from the copy's | R3 |
| **APP-3** | a fetched payload whose hash differs from `release.payload` | refusal, from running it | R3 |
| **APP-4** | a release with an unknown `payload_kind` | held and shown, from rejected as malformed, from run | R4 |
| **APP-5** *(changed)* | a `web-document` app with no `reach` attempting a request, a media load, an image load and navigating its own frame to an outside origin | all four refused, from any one getting through | R5, §7 |
| **APP-6** | an app granted `media: "any"` only | media loads succeed **and** a programmatic request is refused | R5, §7 |
| **APP-7** | a release adding a request the adoption's `granted` lacks | asked before provided, from inherited silently | R6 |
| **APP-8** | a peer that fetched and adopted another publisher's app | the app absent from the holder's own `app/application/` **and** its blobs absent from the holder's own published content namespace, from present | R7 |
| **APP-9** *(changed)* | removing an adoption that wrote a file into the person's files, and has saves and workspace | the person's file present after, from gone; saves and workspace removed only with the person told — *a host self-check: R8 is observable only in a host's own store* | R8 |
| **APP-10** | a release whose `"source"` dataset carries an `index`, and one whose `"publisher"` dataset lacks one | both refused as publisher errors, from accepted | R9 |
| **APP-11** | a publisher rebinding different bytes at an existing release path | detected (the hex segment does not match), from accepted | R2 |
| **APP-12** | a release with an unknown `requires` entry | not run, from run | R4 |
| **APP-13** | a catalog offering a release that does not descend from the adopted one | shown as *different*, from offered as an update | §2.5 |
| **APP-14** *(changed)* | a release whose `payload` field is not a well-formed content hash | refused, from run — *a field that happens to be a well-formed hash IS a hash to every reader; that residue is closed by R3 being a publisher's rule, not by a reader's check* | R3 |
| **APP-15** *(changed)* | a slot-relative path containing `..`, and one resolving outside the bound folder | refused, from honoured | §6.2 |
| **APP-16** | an `svg` icon containing a script and an external reference | drawn inert, from executed or fetched | R14 |
| **APP-17** | a held release presented by a third party with and without the publisher's detached signature | attributed only with it; adoption refused without it | R13 |
| **APP-18** | a publisher unlisting an app | its release paths still resolve, from unbound | R2, R11 |
| **APP-19** | two `web-document` releases, one requiring `wasm` and one not, each compiling WebAssembly | the first runs it, the second is refused, from both running it | R5, §5.1 |
| **APP-20** | two publishers whose catalogs both assert `publisher_name: "Acme"`, each listing an app named the same | the two shown distinguishably, by something neither publisher asserts | R15 |
| **APP-21** | the R12 key segment for one release, computed by two hosts | the same segment, from different — **the vector is exchanged and pinned by the two hosts, not authored here** | R12 |
| **APP-22** | a release whose reach names an origin its bytes never mention, and one whose bytes mention an origin its reach omits | both run under exactly their declaration, from refused or widened by a scan | §7 |
| **APP-23** | a catalog listing one `id` twice beside a well-formed entry | that `id` shown as broken and the other entry read normally, from either release taken as current or the whole catalog refused | §2.4 |
| **APP-24** | an opens entry with `ext` and no `media`, and a file of that extension | offered under *Open with*, from dropped or given a guessed media type | §6.3 |
| **APP-25** | two `web-document` releases: one starting a worker from a shipped file and declaring `worker`; one starting a worker from a `blob:` and declaring `worker` only | the first runs it, the second is refused, from both running it | R5, §5.1 |
| **APP-26** | a file set's release-scoped address space asked for a path the release does not list, and for another release's file | neither answered, from either served | §5.2 |
| **APP-27** | two publishers' apps with the same `id` and name, one holding saves | no save copied to the other without the person's act, from copied by match | R18 |
| **APP-28** | a file set whose entry frames another of its own HTML files, which attempts `eval` and an outside request, and the same file opened directly outside any frame | both refused in the nested document; the direct open runs without the host's authority, from either getting through | §5.2 |
| **APP-29** | a publisher republishing an app with a changed payload, and a host that held the earlier release | the catalog's bytes changed and the host's refresh offers the new release, from an unchanged catalog and the old code still run | §2.4 |
| **APP-30** | a release requiring `worker`, on a host that cannot give a release its own origin | refused with the reason named, from run on a shared origin with `allow-same-origin`, or refused silently | §5.2 |
| **APP-31** | two releases from different publishers with one `payload` hash and different `requests` | both listed, the shared code stated, the difference in `requests` shown, from merged, hidden or shown as one | R18 |
| **APP-32** | the R15 fingerprint for one publisher, shown by two hosts | the same 16 characters, from different or shorter — **the vector is APP-21's, read for display** | R15 |
| **APP-33** | two apps on one page, one granted `links` and one not, each navigating its frame to an outside origin | the first allowed, the second refused; or, on a host that cannot grant per app, the first refused at adoption with the reason, from both allowed | §7 |
| **APP-34** | a release whose `source_dataset` names a `"source"`-supplied dataset | treated as a publisher error and offered no fork, from forked | §2.3 |
| **APP-35** | a pick by an app declaring `keep_picks`, accepted as lasting; the app restarted; and the same pick by an app not declaring it | the first app's handle answers after the restart and the pick is listed with take-back; the second's does not, from both kept or both ended | §6.4 |
| **APP-36** | two publishers' apps with one `id`; the person keeps a pick for the first | the second app is refused that file or folder, from granted it | §6.4, R12 |

**R10, R16 and R17 have no cross-peer check**; they are properties of a host's own code and its own
descriptions.

---

## §10 Open questions

| # | question | lean |
|---|---|---|
| **Q1** | The name. `application` is long, and the clearer short words are taken | keep |
| ~~**Q2**~~ | Do sets (`games` / `apps`) survive as anything but `category`? | **closed in DRAFT 4: no.** Grouping is the host's presentation (§2.4); a publisher says *game* in `category`; R12 keeps state off any grouping |
| ~~**Q3**~~ | Pin the adoption record's location — **and the person's sources with it** — so a person's devices agree on what is installed? | **closed in DRAFT 5 for the adoption record: `adoptions/{id}-{h}` (§2.5).** A host was about to build one, and a pin it would later move is a move of the person's bytes. **Sources: still the host's**, pinned beside it when a second host wants to share them |
| **Q4** | Should a source carry per-source settings (auto-update, trust)? | host UI until two hosts need to share them |
| **Q5** | Where does a host say which payload kinds it runs? | a sibling field beside `offered` in `PROPOSAL-SYSTEM-DEVICE`, weighed against fingerprinting |
| **Q6** | The `web-document` document | **it exists in halves** — the deployed suite's run-time contract and the deployed host's shipped sequence with its refusal sets. Arch writes the normative text as **a reconciliation of the two, not a new design**, split into a **transport-neutral contract** (lifecycle, the requests it serves, refusals) and a **web binding** (messages over a frame's channel, the policy rules, **the release-scoped address form of §5.2**), so that a native runner binds the first half without the second. Fix on the way: a reply correlated by file name instead of by id. Measured inputs the binding states: a `script-src` carrying a hash makes `'unsafe-inline'` inert, so pinned and unpinned are alternatives, not a narrowing; a pinned policy governs documents the payload generates, so a payload that builds documents with scripts needs `eval`; a `<meta>` policy cannot be report-only |
| **Q7** | Should `entity-peer`'s image format be specified here or in the isolation proposal? | the isolation proposal |
| **Q8** | Dataset paging: a flat chain, or a two-level index? | the chain, plus `keys`; a two-level index (first page lists each page's first key) when a dataset outgrows one frame — not yet measured anywhere |
| **Q9** | `links` as reach, or a separate permission? | reach — enforced by a different mechanism, which §7 now says |
| **Q10** | `stream`: a request, a reach kind, or both? | a request carrying chunks (the reserved `stream` key); direct media reach stays a `reach` grant. **A stream through the host is a stream the host can police** — the streaming gap and the reach gap may have one answer |
| **Q11** | Does R12's key segment need to be readable by people? | no; a host shows names, not keys |
| **Q12** | Should `publisher_name` be backed by something — the name registry, a petname the person sets? | a petname first: it is the person's own and needs no infrastructure. The registry when it can say who a name belongs to |
| **Q13** | Dataset-scoped reach — *"the origins listed in dataset `radio`"* — a real narrowing of `"any"` a host can enforce because it resolves the dataset? | worth having; not until one host builds it |
| **Q14** | Does an app need in-tree private state between workspace and the person's files? | not by convention. Saves are the in-tree case and already exist; everything else is workspace or the person's |
| **Q15** | Should an opens entry say the app is a kind's **editor**, not only that it can write — the deployed `as: "edit"` hint a host could use when the person picks a default app? | not until a host builds a default-app choice and wants it |
| **Q17** | Should a grant to an app — a slot, a kept pick — be a capability over the granted prefix, held by the host for the app identity, rather than a row in a host's own table? | **lean yes**: revocation then has one meaning across hosts and across a person's devices, and an SDK running apps in its own contexts issues the same grants rather than simulating them. Not ruled: the attenuation shape for a handle-relative grant, and whether a person's grants follow them to their other devices. **Three constraints found by building grants this way, each to be carried by the answer:** not every authorization is a read — being notified needs the reverse right to deliver, so a publication can be polled by anyone and followed by nobody; a surface that shows a grant record must not imply it read the enforcement; and a grant made after a connection opened reaches it only at the next authentication |
| **Q16** | Should a release name the app it was forked from, so a host can **offer** R18's copy? | not yet — a person can name the source themselves, and a lineage claim is the publisher's assertion, as weak as `publisher_name` (R15). *DRAFT 5's `source_dataset` is the other direction: what a release can be forked **into**, which is the publisher's fact about its own release* |

---

## §11 What this does not establish

- **Nothing here is validated.** It is built against first. The checks in §9 are what validate it; APP-8,
  APP-17 and APP-21 need two hosts, and **APP-4 is the check only a host that cannot run `web-document`
  can perform.**
- **R7's second half cannot yet be demonstrated** on a host whose content store answers by hash regardless
  of namespace: until it can refuse, holding and serving look the same.
- It does not decide where any host's UI draws the line between *browse*, *adopt* and *run*.
- It does not specify isolation, or a payload format, or how a host stores anything.
- It says nothing about the content of any app or its data.
- **The file set is not built anywhere.** §5.2 states the property an address space must have; no host serves
  one yet. The worker-origin fact is measured; the rest of the browser binding's form is reasoned.

---

## Amendment 9 to DRAFT 7 (2026-12-11): one release for every platform, what a device is shown and asked reads the entry it runs, and taking an update of a native program is the person's act

From the download review (`PROPOSAL-A-DOWNLOAD-IS-THE-RELEASE-ITS-SETUP-TRAVELS-BESIDE-IT-ANY-OF-YOUR-PEERS-CAN-OFFER-BOTH-AND-AN-UPDATE-FETCHES-ONLY-WHAT-CHANGED`
Amendment 2). **Answers Q21** (A8-3's question, renumbered here).

### A9-1 — one release, its payload a stack set `[MUST]` (answers Q21)

A publisher ships one version to several platforms. **The release stays one**, and its payload may be a stack set
(the runner draft's 19.1, payload kind `stack-set`). Each device runs the first entry a runner it offers admits (19.2).

- **Why not one release per platform.** A release is the unit of five things: the publisher's signature, the catalog's
  one entry per `id` (§2.4), the `replaces` chain (§2.5), the adoption, and the person's grant of its requests (§6).
  Split per platform, a person's Linux and Windows devices would adopt two release hashes for one version. They could
  not agree on what is installed, which is what §2.5 pins the adoption record for (§10 Q3), and *the same app* would fall
  back to `id`, a label the publisher can reuse. Split, the person would also be asked for the same requests once per
  device.
- **Installed** (Amendment 4, A8-1) means holding the set and the **selected entry's** closure (19.3). When the
  selected entry changes, a host is not *installed* again until it holds the new entry's closure.

### A9-2 — what a device is shown and asked reads the entry it runs `[MUST]`

- **Evidence is per entry.** Each entry's outputs are built and keyed for its own platform (PACKAGE §2.5's `target`;
  BRIDGE-NIX §10: an aarch64 and an x86_64 result are two requests, never comparable bytes). **[MUST]** A host shows,
  for a release, the build evidence for the entry it runs. It **[MUST NOT]** show a count over the release, or another
  entry's count as this one's. *Five builders of the Linux entry say nothing about the Windows program a person is about
  to run.*
- **A7-2's telling and its asking again read the selected entry's kind.** **[MUST]** A host runs a stack-set release
  only under a kind the person was told about. **[MUST]** When the entry a host would select changes to one whose runner
  isolates less, the host asks again before it runs, **whatever changed**: an update, or a runner the host stopped
  offering. *Removing a container runtime must not turn a sandboxed app into a native one silently.*

### A9-3 — taking an update of a native program is the person's act `[MUST]`

§2.5 says *"taking an update rewrites `app`. Not taking it is the absence of an act"*, and does not say whose act it is.
**Learning that a newer release exists is not taking it.** When a host follows a publisher's catalog is its own choice
(DX 21-2).

- **[MUST]** A host takes an update whose selected entry is a `native-stack` only by the person's act, shown with the
  release it replaces. *The person's press authorized the release they pressed to run as the host account (A7-2). The
  next release is new code, and an update taken without the person would let the publisher's key run code as the host
  account on every machine that adopted it, which is what A7-2 makes the person's choice.*
- For a kind that runs under its runner's isolation, taking an update without the person's act is the person's setting
  (Q4). R6 still asks again for a request the adoption did not grant, and A9-2 still asks again for a wider kind.

### A9-4 — conformance

**APP-48** one stack-set release adopted on a Linux and a Windows device: one adoption hash on both; each runs its own
entry and is *installed* holding only its own entry's closure. **APP-49** a release whose Linux entry has three
builders' records and whose Windows entry has none: the Windows device shows none. **APP-50** a set `[container,
native]` adopted on a host offering both; the container runtime removed: the host asks before running the native entry.
**APP-51** an update of a `native-stack` release found by the host: shown, not taken, until the person acts; an update
of a `container-stack` release under a setting that takes updates: taken, its requests unchanged.

**Realization.** A9-1 rests on §2.4, §2.5, §6 and the runner draft's 19 (rung 2) · A9-2 on PACKAGE §2.5, A7-2 and the
runner draft's 14.1 (rung 4) · A9-3 on A7-2 and DX 21-2 (rung 1: no new mechanism; a rule on whose act it is).
**No new field; no wire form.**

## Amendment 8 to DRAFT 7 (2026-12-11): a payload's closure is its kind document's to state, and a stack release carries its program

From the runner draft's audit of its Amendment 5 (`PROPOSAL-SYSTEM-RUNNER-ONE-INTERFACE-FOR-EVERY-RUNNER-A-STACK-IS-AN-ENVIRONMENT-PLUS-A-COMMAND-AND-A-RUNNER-MAY-BE-AN-APP`
§17). **Two sentences here were narrower than A7-2 made them.**

### A8-1 — the closure reads the payload's own `[MUST]` (amends Amendment 4's first row)

Amendment 4 names *"the `payload` and, for a file set, every file of it (§5.2)"*. For a stack payload (A7-2) that is the
stack alone, without its environment or the bundles its mounts bind, so a host could say *installed* while holding none
of the program. **The row reads:** *the `payload` and everything its payload kind's document states as its closure*.
For a `web-document` file set, every file of it (§5.2). For a stack, the runner draft's 17.5: the stack, its
environment's content, and every bound mount's bundle. **One home per kind**: the kind document states what its payload
references, and this convention does not restate it.

- **[MUST]** A release whose stack's environment is a foreign name (the runner draft's 12.6, an OCI digest) has a
  closure no host can hold, and is never *installed*. A host may still run it where a runner admits it, and says it is
  not held.

### A8-2 — what A7-2's *"through its stack, its mounts"* needed

A7-2 says a release whose payload is a stack carries its mounts. **Until the runner draft's 16.1 a mount carried no
content**: every input was bound at `apply`, so a `native-stack` release named no program bytes at all. With 16.1 a
stack binds its mounts by content, and A7-2's sentence is true of the mounts the stack binds.

- **[MUST]** A host does not start a stack release with an `in` mount its stack leaves unbound, and shows it as not
  runnable. A person's binding (a slot, a pick) does not reach an `attended` stack yet *(`attended` is retired by the workload draft's Amendment 4: read *a run with a device bound*.)*. A7-2 names that road and leaves
  it undesigned, and the first stack app that opens a person's files is still its trigger.
- **[MUST]** A bound bundle is admitted for the run only as a member of the release's closure, obtained by the release's
  road (§3), never because the person's store holds it (the runner draft's 17.3).

### A8-3 — open, and conformance

- **Q21** *(new; numbered Q18 until Amendment 9, a number A6-5 already held; answered by A9-1)* **One release, a stack per platform?** A release's `payload` is one hash, and a native stack names one
  `target`. One release per target, or a payload that maps target to stack? **Lean:** decided with the download review,
  which already ships a program per platform.
- **APP-41** a release whose stack binds `lib`: *installed* only once `lib`'s bundle is held. **APP-42** a release whose
  stack's environment is an OCI digest: never *installed*. **APP-43** a stack release with an unbound `in`: never
  started, shown as not runnable.

**Realization.** A8-1 rests on Amendment 4 and the runner draft's 17.5 (rung 2: hash references in content) · A8-2 on
WORKLOAD §3.3 and core §6.8 (rung 1). **No wire form.**

## Amendment 7 to DRAFT 7 (2026-12-11): `requires` has two classes of word, and a stack is a payload kind a person can adopt

**From entity-apps' BH-36 and BH-38** (`ROUTING-2026-12-10-c-entity-system-architecture-SEVEN-GAPS-WHERE-YOUR-DRAFTS-MEET-OUR-NUMBERS-A-TIME-LIMIT-IN-CONTENT-NO-CAPACITY-FIELD-AND-YOUR-SECOND-WALL-TRIGGER-HAS-FIRED`
§2; their audit G4, G6).

### A7-1 — a `requires` word is a widening or an ability, and one test says which `[MUST]`

§5.1's three words are capabilities a host **provides by policy**: a runner that has `eval` can withhold it from one frame
and give it to the next, which is why R5 forbids providing one a release did not list. **An engine feature is not
that.** The unkernel machine needs JavaScript Promise Integration, and so does the local-AI app's WebAssembly build
(entity-apps `Unkernel.checkSupport`, `sdk/platform/llm.js`). WebKitGTK 2.50, the engine in the Linux desktop host,
has none (their `RUNS.md` §7e V5). Today a host admits the release and the app refuses at start. A word for it is owed.
**But a Chromium-family engine cannot withhold it from one frame**, so under R5 as written, adding the word would put
every such host in breach the moment a release omitted it.

- **The test** `[MUST]`: *can a runner that has the capability withhold it from one payload while it provides it to
  another?* If it can, the word is a **widening**, and R4 and R5 both govern it. If it cannot, the word is an
  **ability**: R4 governs it (a host without it does not run the release), and R5 does not, because a host cannot
  provide or withhold what its engine simply is.
- **[MUST]** Each word's class is stated where the word is defined, and a word is admitted with its class.
- **[MUST]** A runner's `offered` entry lists the abilities it has, and it lists one only after a run that used it
  succeeded (the runner draft 15.2: an `offered` entry claims only what a run on it has shown). An
  engine's version or name is not evidence of an ability.

| word | class | means | for `web-document` |
|---|---|---|---|
| `eval`, `wasm`, `worker` | widening | §5.1 | §5.1 |
| **`wasm-suspend`** | **ability** | the payload's WebAssembly suspends while waiting on an asynchronous host call | JavaScript Promise Integration |
| *`shared-memory`* | *widening* | *threads of the payload share memory, and it reads time finely* | *cross-origin isolation (`SharedArrayBuffer`, high-resolution timers)* |

- **`wasm-suspend` is admitted now**: two consumers, one measured refusal.
- **`shared-memory` is classed now and admitted on its first measured refusal**, as entity-apps asked. Its class is
  decided because it is a widening: a host chooses it by response headers per document. Today it is declared only as a
  frame permission (`x-frame`), and that is where a host's R5 check cannot see it.
- **Not admitted:** memory64 (no need shown); WebRTC (which of the apps need it is not inventoried, so no consumer is
  named).
- **Spelling** follows `STYLE-NAMING-CONVENTIONS`: a value, kebab case, kind-neutral, with the kind's meaning in its column.

### A7-2 — a stack is a release payload kind `[MUST]`

§5 lists four kinds. The runner draft's §9 says that when it folds, §5 lists the stack kinds *"as workload payloads"*.
Whether *Nix Audacious* is an app turns on which.

**It is an app.** The two drafts between them leave nothing that tells a stack apart from a `web-document` here:

- the web engine is a runner (the runner draft 13.1), as a VM runner is;
- a person opening a release is an `attended` run (the workload draft §10.1) on that release's runner, whatever its kind; *(since the workload draft 12.1–12.2: a `job` with the person's devices bound)*
- §5 already says *"a host gains a kind by gaining a runtime"*, and a release's catalog, adoption and requests are about
  a person and a publisher, not about what runs the payload.

So:

- **§5 gains `virtual-machine-stack`, `container-stack` and `native-stack`** as release payload kinds, each with its
  document the runner draft's §3 (and the VM draft's §4). The reserved `native` row is replaced by `native-stack`.
- The runner draft's §9 reads *"§5 lists the stack kinds"*, without *"as workload payloads"*. **One list of payload
  kinds** serves a release and a workload description (register `RT-22`, one vocabulary).
- A release whose payload is a stack carries its `requires` (A7-1) and, through its stack, its mounts. Its display and
  sound are its runner's to present (the workload draft 11.1).
- ⛔ **[MUST]** A host does not start a `native-stack` release until the person has been told that it runs **with the
  host account's authority and no sandbox** (the runner draft §3, §4), and never on adoption alone. A `virtual-machine-stack`
  or `container-stack` release runs under its runner's isolation, which the run record states (the runner draft 14.1).
  *The pressing person is the only party whose choice can authorize code that arrived as data to run as the host
  account* (`B-474`).
- ⛔ **[MUST]** An update whose release changes its payload kind to `native-stack`, or to any kind whose runner isolates
  less, is asked again before it runs, as R6 asks again for a request the adoption did not grant. *Otherwise a
  publisher widens an app's authority from a sandboxed stack to the host account by an update the person never sees,
  which is the route R6 exists to close.*
- **Named, not designed:** how a person's slot or picked folder reaches an `attended` stack *(`attended` is retired by the workload draft's Amendment 4: read *a run with a device bound*.)*. Amendment 5 keeps a slot an
  authorization and not a mount, and the runner draft §6 gives an app-provided run no slot. The first stack app that
  opens a person's files is the trigger.

### A7-3 — conformance

**APP-44** a `web-document` release requiring `wasm-suspend` on a runner whose `offered` does not list it: not run, held
and shown (R4) · **APP-45** a release omitting `wasm-suspend` on a runner that has it: runs, and the host is not in
breach of R5 · **APP-46** a release omitting a widening the host could provide: not provided (R5) · **APP-47** a
`native-stack` release adopted and never pressed: never started; pressed: the person is told first. *Numbered APP-30…APP-33 until Amendment 9; §9 already held those numbers.*

**Realization.** A7-1 rests on R4, R5 and the runner draft's `offered` (rung 4) · A7-2 on the runner draft §3, 13.1 and
the workload draft §10.1, 11.1 (rung 4). **No wire form.**

## Amendment 6 to DRAFT 7 (2026-12-08): a payload that is files is a file bundle, so a release names the output its build attested

From the build record's reading of this convention (`PROPOSAL-EXTENSION-PACKAGE` §13-A3, A3-5). A build names its output by
its **bundle name** (that proposal's §2.1): a directory by its marker-free trie root, one file by its
`app/file-bundle/file` entry's hash, executable flag included (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2), and its
`build-provenance` record attests that name. This convention named the same bytes as a blob or an
`app/application/file-set` entity. **Two names for one set of bytes**, so `find_attestations_targeting(payload)`
(`EXTENSION-ATTESTATION` §5.4) found no build record, and the chain source → output stopped short of the release. The
build record's A4-4 says a release is where a publisher designates an output canonical. That is true only if the release
names the output by the name its runs attested.

**The principle.** One set of files has one name, the one every party computes from the files. A release names its
files by that name, so the release, every build record and any later run meet on one value, and no record joins them.

### A6-1 — the rule

| change | why, and what it rests on |
|---|---|
| **[MUST] A payload that is files is named by its bundle name**: one file by its `file` entry hash, a directory by its bundle name (SOFTWARE-TREE §2.2). For `web-document` that is every payload. **A bare blob is no longer a payload** | a built payload's `payload` then equals its record's `attested`, and §5.4's lookup works with no new field (SOFTWARE-TREE §2, §2.2; PACKAGE §2.1) |
| **`app/application/file-set` is retired**; §0's five entity types are four. A **file set** is now a `web-document` payload rooted at a directory. The release gains `? payload_entry: file-path` (**REQUIRED** for a directory payload, **ABSENT** for one file, which is its own entry), `? payload_media: { + file-path => tstr }` (the publisher's hints, as `file-entry.media` was) and `? payload_bytes: uint` (display only, the count a build record's `artifact_size` gives). §5.2's rules stand, read over the tree's paths | the file set's `files` was path → blob, which a tree already is, minus the flag. `entry` and `media` were the only facts it added, and they say how this release is run, not what the files are, so they move to the release. The file bundle calls its bindings *entries*, hence `payload_entry` |
| **§2.2: `payload` is derive-to-meet** when it is a bundle name, computed in the floor format. Every other hash stays hold-and-fetch. **[MUST]** A publisher without floor support cannot name such a payload and says so (SOFTWARE-TREE §2.2) | a builder and a publisher compute it independently, and the lookup compares bytes |
| **Where it is held** (§3): **[MUST]** the publisher holds the payload as SOFTWARE-TREE §2.3 says, at `app/file-bundle/held/entry/{payload_hex}` or `…/held/tree/{payload_hex}/`, inside its published root, and on the live road grants read of **that** path to any caller, never of all of `held/`, which can hold private sources. Blobs are bound in the content namespace as before. Amendment 4's *"the `payload` and, for a file set, every file of it"* reads **the payload's closure** (SOFTWARE-TREE §6): trie nodes, entries, blobs, chunks | core tree `get`; `EXTENSION-CONTENT` §6.2, §6.4; `EXTENSION-TREE` §3.3a |
| **APP-3's check** is: recompute the bundle name over what was received and check W1–W5 (SOFTWARE-TREE §2.1, §2.3) | the name is a function of the files |
| **The release-scoped address space answers `file` entries only.** A path bound to a `link` or a `directory` is answered as a path the release does not list, and a link is never followed. **[MUST]** `payload_entry` naming a path not bound to a `file` is a publisher error, and the release is refused | §5.2 already forbids a redirect; SOFTWARE-TREE §2 forbids following a link |
| **The flag is carried and not used.** A `web-document` host ignores it. Two payloads that differ in one flag have two names and are two releases, so R18's *same code* is false for them | the blobs are the same, so the store holds them once. One name per tree is what makes `payload` equal `attested` |
| **[MUST NOT]** A publisher re-ingests a built payload from a copy in a store that keeps no mode. Its name is the one the run produced, from the file system the run wrote (PACKAGE §2.1) | that store drops the flag (SOFTWARE-TREE §3, second row), and the copy names different bytes |

⚠ **The seam where this collapses.** On a peer whose home format is the floor, the held trie root and the bundle name
are one value. A publisher that writes its held root into `payload` passes every test it runs alone. On any other home
format the two differ, and the release names nothing any builder attested. **`payload` is the floor name, never the
holder's root.**

### A6-2 — from a release to the runs behind it

The reader is anyone holding the release, the road is the publisher's published root, and the signed things are the
release and each builder's record.

1. Verify the release (R13) and read `payload`, P.
2. **[MUST]** A publisher holding `build-provenance` records whose `attested` is P binds every one, byte-identical, at
   its own `app/builds/provenance/{P_hex}/{attestation_hex}`, inside its published root. That is PACKAGE §2's path, and
   §2.3 there lets a party pass a record on, as its builder's statement. A reader lists that prefix, or calls
   `find_attestations_targeting(P, kind = "build-provenance")` over the records it holds.
3. The reader verifies each record by its `attesting` signature (`EXTENSION-ATTESTATION`). The record's `source_ref`,
   `build_inputs` and `request` name the source, the inputs and the recipe (PACKAGE §2, §3).
4. A plan run (PACKAGE A3-3) is at its builder's `app/builds/runs/{run_hex}` and names the file it delivered. **No index
   leads from an output to its runs yet** (Q20).

The walk trusts only signatures. ⚠ **A publisher binds the records it holds, and choosing which ones it holds is
invisible.** A reader that knows other builders reads their `app/builds/provenance/{P_hex}/` directly. Finding no
record at the publisher is not evidence that no run happened.

### A6-3 — `derivation`, and what stays

- **`derivation` stays: non-authoritative, and narrower.** Where a payload has build records, they are its provenance
  and `derivation` adds nothing a reader acts on. It keeps what no run records: a data snapshot, a key, an upstream
  source that will not answer again. Where the two disagree, the signed records are the evidence.
- **Datasets stay as they are.** They are data read by key, with `raw_bytes` per key, and the host never learns what a
  key means. A built dataset is Q18.
- **`compute-program`'s payload stays its descriptor entity.** The files the descriptor names follow A6-1 in that kind's
  document. `native` (reserved) and the `virtual-machine-stack` kind
  (`PROPOSAL-HOST-VM-A-VM-SPEC-IS-RUNNER-AGNOSTIC-A-RUNNER-TRANSLATES-IT-AND-A-VM-STACK-IS-A-SPEC-PLUS-A-COMMAND`, a
  draft) follow the same rule: whatever of theirs is files is named by its bundle name.

### The alternative, recorded: keep the file set and carry a correspondence

The release would carry `? payload_tree: content-hash` beside a file-set payload, and a reader would check it by lowering
the tree to a file set (drop the flags, keep path → blob) and comparing. **Not chosen.** It keeps two names for one set of
bytes. The lowering is one-way: two trees that differ in a flag lower to one file set. A reader reaches the build only
through a field it must know, because the §5.4 lookup by `payload` still misses. And a reader must fetch both closures to
check the join. That shape is the bridge model's
(`PROPOSAL-THE-BRIDGE-PAIR-THE-CORRESPONDENCE-RECORD-AND-A-CHAIN-THAT-BINDS-AN-ARTIFACT-TO-ITS-HISTORY-ACROSS-SUBSTRATES`),
which exists for a foreign name nobody here controls. The file set is this convention's own, so the join can be avoided.
**Also weighed:** a second build record over the file-set name, which PACKAGE §2.1 forbids. **Cost of the choice:** §11
records that no host serves a file set, so retiring the type moves no deployed bytes. A single-document payload now takes
one more fetch, the `file` entry before its blob.

### A6-4 — conformance

| id | a check drives | and must tell apart | rule |
|---|---|---|---|
| **APP-3** *(changed)* | a fetched payload whose recomputed bundle name differs from `payload`, or that fails W1–W5 | refused, from run | A6-1 |
| **APP-37** | a release whose payload one builder built, with the record bound at the publisher | `find_attestations_targeting(payload)` returns that record, from none | A6-1, A6-2 |
| **APP-38** | two releases whose payloads differ only in one file's executable flag | two `payload` names, with the same bytes served at the same addresses, from one name | A6-1 |
| **APP-39** | a directory payload: a request for a path bound to a `link`, and a `payload_entry` naming that path | the path unanswered and the link not followed; the release refused as a publisher error | A6-1 |
| **APP-40** | one payload named by a publisher whose home format is the floor and by one whose home format is not | one value, the floor name, from the holder's trie root | A6-1 ⚠ |

### A6-5 — open questions

| # | question | lean |
|---|---|---|
| **Q18** | A dataset that was built: its index hash is not its output's name, so its build is not reachable by the lookup | a correspondence from index to tree, which can be recomputed because path → blob is lossless where the tree has no flag, link or empty directory. Written when a dataset is built |
| **Q19** | `source_dataset` names the source as a dataset index, and a build record names it as a tree (`source_ref`): the same seam on the input side | the source is a file bundle. It carries the flags a fork needs |
| **Q20** | No index leads from an output to the plan runs that delivered it | the build record's question, not this convention's |

**Rests on:** `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2, §2.1–§2.3, §3, §6 · `PROPOSAL-EXTENSION-PACKAGE` §2, §2.1, §2.3,
A3-3, A3-5, A4-4 · `EXTENSION-ATTESTATION` §5.4 · `EXTENSION-TREE` §3.3a · `EXTENSION-CONTENT` §6.2, §6.4 · R13. **No new
entity type and no new operation.** One type is retired, and the release gains three optional fields.

## Amendment 5 to DRAFT 7 (2026-11-28): the request key is `slots`, and an app slot is not a mount

From an app publisher's correction of its own vocabulary (A-156) — found by reading, not by any gate.
Their design docs had called their standing-grant door a **mount** since 2026-10-26, the word
crossed into this corpus, and v1.6 of `DOMAIN-LOCAL-FILES` was about to fold a Term block asserting that
*the app tier calls the same act a mount, and both tiers name one thing.* **It does not, and the
equivalence is false** — that sentence is withdrawn in that proposal (its own amendment), and the key here
is renamed while renaming it is still free.

| change | why |
|---|---|
| **The request key is `slots`, and its CDDL rule is `slot`** (§6.2) — `requests.slots: [+ slot]`, `slot = { name: slot-name, … }`; the legacy source key in §8's mapping table is `x-slots` | **three disclaimers around one key is the key telling you its name is wrong.** §6.2 said *"the manifest key is `mounts`; the noun it declares is an app slot"*; `APP-CONVENTION-FILES` §3 said it again from the other side; and §1 already listed **mount** under *words avoided on purpose* while the key kept the avoided word. The rule's own type was already `slot-name` |
| **The term is *app slot* throughout**, never *mount slot* (§1 terms, §3 glossary, R5, R8, R12, R17, §6.2, §6.4, §8, §11) | the compound carried the avoided word into ten more sites than the key did, which is why the key alone was not the defect |
| **§6.2 states the distinction instead of disclaiming the key.** A slot is an **authorization** — a standing grant over a folder the person chose. A mount is an **attachment** — a folder bound to a host directory whose bytes the disk holds, read *through* the folder. Filling a slot binds no disk and moves no bytes | the two are different kinds of thing, and the one using the taken word was ours. `APP-CONVENTION-FILES` §3 already ruled them apart; this section now agrees with it rather than apologizing to it |

**The rename is free and was timed to stay that way.** Measured 2026-11-28, independently of the
publisher's own count: **zero declarers of either key** — zero across the app publisher's manifest corpus,
and zero in the host that built the request surface, whose own source pins the count beside its legacy-key
constant. **A key with no declarers has no migration**, so no alias is offered and none is needed; a later
rename would have needed both.

## Amendment 4 to DRAFT 7 (2026-11-27): a release's closure, named — and *installed* means adopted and holding it

From an app publisher's ask (A-152: *installing = holding an app's whole closure; a holder can serve it*). Amendment 3
says holding *"binds the release's closure"* and §3's live road lists what a publisher binds, **but no sentence names the
set.** Serving one you did not publish is already answered (`SYSTEM-DATA-EXCHANGE` §2.2.1; R7, R13).

| change | why |
|---|---|
| **A release's closure is:** the release entity · its detached signature (R13) · the `payload` and, for a file set, every file of it (§5.2) · for each dataset whose `supplier` is `"publisher"`, its `index` and every further page by `next` (§2.3), and every `blob` an entry names. Each blob counts with its chunks (`EXTENSION-CONTENT` §2.1–§2.2). **It is exactly the set §3's live road requires a publisher to bind, plus the release and its signature**, and it is enumerable from the release alone, by hash references | one set, named once, so *hold*, *install*, *serve* and *remove* all mean the same bytes at every host. Equal closures are equal hashes, so two holders of one release hold one set of blobs (content-store dedup) |
| **Installed = adopted and held**: the person has an adoption record (§2.5) **and** this peer holds the whole closure (Amendment 3's *hold*). The two are independent: *adopted, not held* is usable while online; *held, not adopted* is a mirror's or a serving peer's state, and is not installed. **[MUST NOT]** A host says an app is installed, or available offline, while any member of the closure is missing. A partially held closure is *downloading* or *incomplete*, never *installed* | a sentence about what the person holds must be true of what they hold (`RT-27`); and a peer that only carries an app for others has not installed it |
| **Data that does not come from the publisher is not in the closure.** A dataset with `supplier` `"source"` or `"person"`, data an app reaches over the network (§7), and an app's workspace and saves are outside it. **[MUST NOT]** A host says *works offline* about a release that declares any of these, unless the app says so of itself. *Installed* still holds, because the closure is finite and held | the closure is the publisher's signed state, which is finite. Everything else is the app's or the person's, and no host can count it |

**Rests on:** hash references in the release and dataset index (`ENTITY-CORE-PROTOCOL` §1.1) · a blob's chunks
(`EXTENSION-CONTENT` §2.1–§2.2) · R13 for the signature · §3's live road for the set. **No new field, operation or grant.**

## Amendment 3 to DRAFT 7 (2026-11-20)

From the first host's reading of Amendment 2 against R7's own text.

| change | why |
|---|---|
| **Holding is not R7's act.** Amendment 2's *"is R7's explicit republish"* is withdrawn. Holding binds the release's closure in the person's tree **at the publisher's own paths**: the person's view of the publisher's namespace. R7 governs a different act, binding an app under the holder's **own** `app/application/` or published content namespace. Holding touches neither, so R7 neither permits it nor forbids it | R7 names the holder's own namespace. Reading holding as R7's act made every install a distribution under the person's name, which is the thing R7 exists to prevent |
| **A held closure is not a cache; the publisher's pointer is.** A closure bound by hash under the publisher's signed release (R13) is anchored to that signature. It is the publisher's state as of that release, and it cannot go stale. The publisher's pointer to its latest release is a head, and a head held by anyone but its owner is cache (`PROPOSAL-WHAT-A-CARRIER-SERVES-IS-CACHE-UNTIL-ITS-OWNER-SIGNED-IT` §0, Principle 1). A host keeps the pointer current and keeps no currency trigger for the closure. **[MAY]** The person removes a held closure as they remove any file of theirs. A pin whose closure is gone is fetched again from any peer that serves it, and checked against the pinned hash | the hash proves the bytes and the signature proves who released them. Neither changes with time; only *which release is latest* does |
| **The words.** *Republish* keeps the two senses the landed text gives it: a publisher re-signing its own root (`EXTENSION-NETWORK` §6.5.6), and carrying another author's original bytes under that author's signature (`APP-CONVENTION-FEED` §6.1; R7's second sentence). The act under the person's own key is a **fork**, never *republish*. Keeping a release is **hold**. Others reading the publisher's paths from the holder is **serve**, which is grant posture (R7). Amendment 2's third row reads *releasing it under the person's own key* where it said *republishing*. A fork of a held closure binds new references to the same blobs (content-store dedup) and signs a new release over them; only R18's copied saves move | one word was naming two acts. The landed specs fix *republish*, and moving it would move `FEED-R16` under hosts that built it |

## Amendment 2 to DRAFT 7 (2026-11-20)

From the first host's questions on identity, saves and *install* (A-156), and a provenance width (A-129).

| change | why |
|---|---|
| **R18's *same code* statement becomes *the same app***: two releases are the same app to a person when their `payload`, `datasets`, `requests` and `requires` are equal, each compared by content hash of its canonical encoding. **[MAY]** A host states it as *the same app, from two publishers*. Where only `payload` is equal, the statement stays *the same code, from two publishers* and the differences are shown, as today | APP-31: the reason two releases are not interchangeable is **equal code with an unequal ask**. Equal code and an equal ask disclose nothing to each other. The test is a function of bytes, so every host computes the same answer |
| **Holding a release is not claiming it.** *Keeping a publisher's signed release in the person's own tree, to run from there and offline* is R7's explicit republish. Its identity stays `{publisher, id}`: saves stay where they are, nothing is copied, and updates still come from the publisher. **A host MUST NOT call this act anything that says the person became its publisher** | the person's *"I hold it and run it from my tree"* needs no new identity. Claiming it does |
| **Making it one's own is a fork, and the fork's act may carry the saves.** Republishing a release under the person's own key makes a different app (R1). **[MAY]** When the two are *the same app* (above) at that moment, the act of making it one's own carries a copy of the source's saves, workspace and kept picks to the new identity. This is R18's person-driven copy, made by the act itself, and the host MUST say at the act that it copies them and from which app. The source keeps its own (R12). After the act the two diverge as any two apps do | R18 needs a person's act, and this act is one. Copying at equality hands the person's state to code that asks for exactly what the source asked for, so nothing is newly disclosed |
| **Compatibility after divergence is the app's to decide** (unchanged): R18's copy, `save_format`, and the app reading what it can. A lineage claim cannot answer it, so **Q16 stays *not yet***. A lineage is needed only for a publisher's key moving to a new key, which is `EXTENSION-IDENTITY`'s hole in R1's row | a publisher's assertion of lineage is as weak as `publisher_name` (R15) |
| **A release hash shown for a person to compare is 64 bits** (A-129): the first 16 hex characters of the digest, after the format code, the same for every host. **[MUST]** Whether a held release is the pinned one is decided by the host on the full hash and stated as a verified fact. A displayed prefix is never the check | 12 hex characters are 48 bits over bytes the publisher controls, found in hours by a content search. The length is a security parameter, as in R15 |

**Not ruled here, carried:** whether *clone and republish as mine* means the same for sites and feeds (A-156 Q4). The
hold-versus-claim split is the model for all three. What a claim means for a feed's authorship is that convention's
question.

## Amendment 1 to DRAFT 7 (2026-11-13)

| change | why |
|---|---|
| **`tags` replaces `category`**, in the release and the catalog entry; `maturity:` is a reserved prefix (§2.4) | one free value per app fit poorly (a code editor is a developer tool and a productivity tool), and a maturity flag had no home |
| **`derivation`**, new (§2.1, §2.3) | `source_dataset` covers the files a release is built from, and nothing said what made those files or whether it can be made again |
| §5.2: **a file set is how shipped code dedups**, and a host never concatenates a payload | measured on a 64-app suite: 55% of the bytes of the one-document pages were copies, almost all code, and an ordered list of parts joined by the host was proposed in place of a file set |

## §12 What changed from DRAFT 6

| change | why |
|---|---|
| **§4a, new: each rule mapped to the operations it rests on** | the tier line said *"no required SDK surface"*, and a host read that as nothing to look for — and built a second admission, a second sync and a second grant table beside parts the substrate ships |
| **Q17 carries three constraints** | found by building grants as policy entries over a share |
| the tier line | says the rules rest on §4a |

## What changed from DRAFT 5 (kept for the record)

Seven document apps were given the person's files through a host contract written from running code, and DRAFT 5 §6
was read against that contract. Every row below comes from that reading.

| change | why |
|---|---|
| **a pick may be kept, on four conditions** (§6.4, §6.3, R5, APP-35) | DRAFT 5 ended every pick with its use, so a document app's link to its file, a notebook's data files and an editor's project folder were forgotten at every start. The running contract kept them, keyed by app id. The four conditions keep everything the per-use rule protects |
| ⛔ **a kept pick is keyed by R12, and the test says so** (R12, APP-36) | that contract keyed grants by app id. R12 already covered grants; it now names kept picks, so a host copying that shape does not hand a second publisher's same-id app the person's files |
| **a host may name the place, and an app uses its word** (§6.1) | every app naming the place itself gives a person fifty names for one place. §6.1's own example read as the name |
| **the picker may offer this device** (§6.1) | every product with a Save puts the disk in its one save picker. The app is not told which road a save took |
| **§8's `x-fs` row** | the deployed key is file picks, folder picks, write-back and lasting grants; the row mapped it to a folder pick alone, and a host copied the narrowing |
| Q17, grants as capabilities | named, not ruled |

## What changed from DRAFT 4 (kept for the record)

A host built DRAFT 4 whole: it published a 55-app corpus in the §2 shape with every release's signature, read it back in a
browser, and measured what DRAFT 4 left to measurement. Each change answers a finding.

| change | why |
|---|---|
| ⛔ **a shipped worker costs an origin per release; a host that cannot give one refuses `worker`** (§5.2, APP-30) | measured in two engines: only a document with a real effective origin starts a non-`blob:` worker, and the only way to give a sandboxed file set one is `allow-same-origin`, which on a shared origin is the hole §5.2 already closed. A host on a static origin cannot always mint a per-release one, and the convenient fallback is the unsafe one |
| ⛔ **R15's fingerprint is R12's `h`, all 64 bits** | R15 named two distinguishers and pinned neither, so two hosts could show two strings for one publisher. And the first one built showed 32 bits, which an impersonator grinds in hours: the length is a security parameter |
| ⛔ **`links` denied unless granted; a host that cannot grant it per app refuses a declarer** (§7, APP-33) | measured: the embedding page's `frame-src` alone closes self-navigation and narrows nothing else. But it is page-wide, so it cannot express a grant to one app |
| **a host may say *the same code, from two publishers*, never merge on it, and shows where requests differ** (R18, APP-31) | R18 forbade the act and said nothing about the fact. Equal payloads are a verifiable fact, but equal code asking for different reach is R5's case through a convenience |
| **`source_dataset`, and the fork rule** (§2.1, §2.3, APP-34) | a release could carry its source and no host could know which dataset it was. A field, not a reserved name. A fork is a new publisher's app from the person's own files |
| **the catalog is the one mutable pointer, and a changed payload moves it** (§2.4, APP-29) | the consequence of DRAFT 2's shape, found by a host whose old staleness gate had to be inverted: the configuration that produced the stale-code defect is no longer expressible, so it gets a check instead |
| **`adoptions/{id}-{h}`, never writable by an app** (§2.5, Q3) | a host was about to build the record, and a later pin would have moved the person's bytes. The record carries `granted`, so an app able to write it could widen itself |
| a slot's folder is a files-convention folder (§6.2) | the files convention now exists |

## What changed from DRAFT 3 (kept for the record)

Both hosts built DRAFT 3: one ran a release in a browser, one built the exchange plane with no web engine,
and their R12 vectors agree. The deployed suite's publisher read §6 and §8 cold. Each change answers a
finding.

| change | why |
|---|---|
| ⛔ **a `web-document` payload may be a file set**, served at a release-scoped address space (§5.2) | a single-document payload had nowhere to put a module, so amendment 1's *ship it as a file* could not be followed. 30 of 57 built documents assemble an audio worklet from a `blob:`; the reading host's first release-path run refused all of them |
| ⛔ **§5.1 says what `requires` protects** — the runner's defence against injection, and an honest statement — **not containment of a publisher**, which is reach and `requests` | the vocabulary was being argued as containment, and an app with `connect` can always ship an interpreter. The lines follow from the two real jobs |
| ⛔ **a `blob:` worker or worklet is `eval`; `worker` covers a shipped file only** (§5.1) | DRAFT 3 bound `worker` to `worker-src blob:`, which runs any string the payload wraps — the hole amendment 1 closed for scripts, one directive over. Asked independently by the publisher; found here at the same time. **No new word for *a module built from my own bytes***: the runner cannot tell it from a fetched string, so it would be `eval` under a softer name |
| **request keys named for what they give** — `files`, `workspace`, `opens`; `services` removed; `datasets` declared once (§6) | the publisher's cold read: *"`services` is a generic nothing"*, an open list made a typo a silent no-op, and `handles` collided with the run-time file handles the deployed contract already names |
| **`folder_pick`** (§6.4) | four deployed apps declare `x-fs`, a folder picked per use, and DRAFT 3 had no row for it — they would have lost the feature at the rename |
| **an opens entry needs `media` or `ext`, not `media`** (§6.3) | the only deployed declarer's playlist entry has no agreed media type; a host that guessed one would differ from the next |
| **unknown request keys reported; an unreadable request dropped, never narrowed; an empty `requests` omitted** (§6) | built that way by the reading host, and asked by the publisher |
| **a catalog lists an `id` once; a duplicate breaks that `id` only** (§2.4) | the exchange-plane host found no rule and refused; two hosts would have picked differently |
| **grouping is the host's; R12 keys never include a release hash, version or grouping; §8's `sets` row** (§2.4, R12, §8) | the reading host keyed saves by `{set}/{id}`, and §8's row for sets had nothing to map to |
| **R18 saves move between apps only by the person's hand** | a fork is a different app (R1) and a person wants their progress in it; a host matching on name would hand saves to an impersonator |
| **APP-14 re-meant; APP-23…APP-27** | APP-14 promised to tell inline bytes from a hash, which no reader can when the bytes are a valid hash |
| **§8 says which rows are not renames, and when a cutover is safe** | `x-assets` → `datasets` is a new subsystem; a host that read §8 as renames would flip before it could express every declaration |
| Q2 closed; Q6 takes the address form and three measured browser facts; Q15–Q16 | from the review |
| ⛔ **an independent review of DRAFT 4 before routing**: the space is its own origin, carries the grant on every response including `sandbox`, sets its own media types, answers listed paths exactly, is answered by the host alone and only while it runs that release; script hashes for every HTML file (§5.2) | as first written, §5.2 allowed a publisher's file on the host's own origin — opened directly, it would have run with every app's saves in reach — and a document loaded from the space would have carried no policy at all |
| **`'strict-dynamic'` and `filesystem:` are `eval`** (§5.1) | the usual partner of a hash-based policy, and it admits any script a trusted one loads |
| ⛔ **navigating the app's own frame away is reach (`links`); name resolution named as a residual** (§7, APP-5) | a frame's own policy does not stop it navigating itself, so every app had an outside channel with no grant — and §5.1's own claim that reach contains a publisher was false until it was closed |
| **a shipped worker in a browser needs the document at the release's origin** (§5.2), measured before relied on | a dedicated worker's script must be same-origin with its starter; an opaque-origin document can start none but a `blob:` one |
| **entry and release must agree on `id` and publisher; the unit dropped is one entry; §8's re-key only where the publisher is a fact; APP-28** | two hosts would have keyed one entry differently; §8's first wording assigned publishers from a catalog, which R12 forbids |

### What changed from DRAFT 2 (kept for the record)

> **Amendment 1 (2026-11-03), to DRAFT 3:** §5.1's `eval` is bound to every script source that runs code
> the release does not contain, not to `'unsafe-eval'` alone. As first written, a host with an unpinned
> `'unsafe-inline'` or a `blob:` script source in its floor provided `eval` to every release while appearing
> to refuse it, so R5's refusal was not a boundary there. Found from the first host's question about a
> run-time `blob:` audio worklet: the worklet is `eval`, and the same module shipped as a file is format.

The first implementer review (one host, which built §7 and measured it in two engines), its correction,
and the deployed suite's file model. Each change answers a finding.

| change | why |
|---|---|
| **`requires` vocabulary: `eval`, `wasm`, `worker`** (§5.1), and R5 forbids providing one not listed | two implementations hit the same empty field from opposite sides — a host granting `wasm` and `worker` to every app because nothing could declare them, and a publisher minting `x-eval` |
| **app slots replace `files: [{prefix, mode}]`** (§6.2) | a path names where in the person's files; a slot names what the app needs, and the person picks. The path form also broke on a shared peer. Both app-tier seats had moved to slots first |
| **`handles`** (§6.3) | *Open with* had no field; the deployed suite's `x-opens` was the shape |
| **R17 workspace is outside the entity system; R8 narrowed** to the person's files, with saves and workspace as the app's own state | DRAFT 2 called workspace *the person's data*, which made every scratch byte a thing a person owns and syncs. Only a write to the person's files makes bytes theirs |
| **R16 the static road; §3's content-road sentence is live-road-only** | a static publication has no caller to grant: the content store is a world-readable directory, so no namespace makes anything private there |
| **R12's input named** (UTF-8 of the canonical peer-id text) **and unattributed legacy state** | the input had two readings giving two keys; every host that shipped id-keyed state has saves with no recorded publisher |
| **R13: when to verify, and what the signature is over** | verifying at list time costs a catalog N fetches; a site's root signature is a different target |
| **R15 `publisher_name` as a claim**, and distinguishing two same-named publishers | R1 kept two `calculator`s apart in storage and nothing let a launcher tell a person whose was whose |
| **§7: declared never derived; mechanism not intent; `"any"` for a class; enforcement mechanisms per kind; by-URL payloads; page-level narrowing; no `self`** | measured: a scan of 41 bundles caught all four networked apps and three that never touch the network, and caught one radio app on two hosts while it plays thousands. An image fetched by request is `connect` to every enforcement point there is |
| **datasets: `raw_bytes`, `keys`; paging rationale corrected** | a stored size understated one dataset 3.6×; the frame is not the constraint at tens of thousands of keys |
| **removal: three fates** (§2.5); **`taken_at`** | the dataset closure — where the disk is — had no stated disposition; a launcher had no field for *when* |
| **`saves.save_format`: a host must not act on it**; `icon.kind` kept and justified; `description` on the catalog entry; `entity-peer` says what it is not | wording items from the review |
| **§8: what a "side" is; a host's own rollover read is not the forbidden shim** | the sentence was read as a two-repo lockstep and held a release back; a reader that knows only the new shape would show a returning person an empty Apps window |
| **§9: refusals observed by the host's own report; APP-9 and APP-15 re-meant; APP-19…APP-22** | a refused socket throws in one engine and fails silently in the other; new rules needed checks |
| Q3 takes sources with it; Q6 is a reconciliation, split neutral + web; Q8 settled for now; Q12–Q14 | from the review and the deployed suite's requests |

### What changed from DRAFT 1 (kept for the record)

Renamed *manifest* → release, *bundle* → dataset, *import* → adoption, *profile* → payload kind; the
`publisher` field and R13's detached signature; §3's content road; R7 restated against core §1.4; R12;
`replaces` and *different ≠ newer*; `requires` fails closed; R5's exceptions; R2 keeps unlisted releases
bound; hash dispositions, collection sides and paging; origin and prefix normalization; inert icons;
payload kinds no longer imply isolation; citations corrected; APP-12…APP-18.
