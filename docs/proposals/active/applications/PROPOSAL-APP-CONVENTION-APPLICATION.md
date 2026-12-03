# PROPOSAL — `APP-CONVENTION-APPLICATION`: the app wrapper — release, catalog, datasets, requests, and the adoption record

**Status:** DRAFT 2 — 2026-10-20. **A prototype specification: build against it, and it is refined by
amendment as hosts and app publishers build.** It folds once two independent hosts exchange apps
through it. *DRAFT 2 is DRAFT 1 after an internal review against the landed text — §12 lists what
changed and why.*

**Tier:** applications (`specs/applications/`). **Format only** — no kernel feature, no required SDK
surface (`GUIDE-APPLICATION-DEVELOPMENT` §2).

**Rests on:** `EXPLORATION-THE-APP-AS-A-TRANSFERABLE-UNIT-ONE-ENVELOPE-PER-PAYLOAD-PROFILE-AND-THE-THREE-THINGS-AN-APP-ASKS-FOR`
(§3–§5 are this proposal's design record) · `EXPLORATION-L5-APP-HOSTING-UNIFICATION` (the three axes;
this proposal answers its §5.1 — *one shared wrapper, per-payload documents*).

**Depends on:** `APP-CONVENTION-REFERENCE` §2.1 (the `pinned-ref` / `live-ref` atom and `content-hash`) ·
`EXTENSION-CONTENT` §6.4 (namespace-scoped content reads) · `EXTENSION-TREE` · `SYSTEM-DATA-EXCHANGE`
§2 (republication and its evidence) · `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b (the namespace it
declares). **No core change, no extension change.**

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

**What it pins:** four entity types (§2), one published tree namespace and one content namespace per
publisher (§3), fourteen rules (§4), the payload kinds (§5), and the request vocabulary (§6–§7).

**What it deliberately does not pin:** any UI (launcher, manager, consent, update prompt); the message
contract between a running app and its host (each payload kind's own document, §5); payload formats; and
**what an app does with its data or its reach** — the convention makes each choice expressible and
attributable, and prefers none.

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
| **request** | something an app asks the person to grant: reach, a host service, or file access (§6) |
| **source** | a publisher's catalog that a person has chosen to watch (§2.6) |
| **hold** | have an app's entities in your store — a cached copy, at the publisher's own paths (core §1.4) |
| **adopt** | record that you took a release, in an adoption record |

**Terms:** payload kind, payload kinds — the declared sort of payload a release carries, matched against what a host can run (§5)
**Terms:** dataset, dataset index — a named set of keyed data blobs an app reads, described by a dataset index (§2.3)
**Terms:** adoption record — the person's `app/application/adoption` entity, recording which release they took (§2.5)
**Terms:** catalog entry — one app's row in a publisher's catalog, naming its current release (§2.4)
**Terms:** private state — what a host keeps for one app on the person's behalf: saves, workspace, adoption, grants (R12)

*Words avoided on purpose: **profile** (already names isolation profiles and several other things),
**manifest** (the blob manifest and a wire constant), **bundle** (a site's closure-complete artifact),
**import** (the `imports/` staging domain and a compute program's capability imports), **envelope** (the
core frame envelope).*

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
  ? category:      tstr,                ; presentation only: "game", "tool", "audio", …
  ? glyph:         tstr,                ; one grapheme a host may show as the icon
  ? icon:          icon,                ; R14
  ? preferred_size: { ? width: uint, ? height: uint },   ; CSS px; an absent axis = fill
  payload_kind:    payload-kind,        ; §5
  ? requires:      [* tstr],            ; kind-specific minimums; a RESTRICTION — unknown ⇒ do not run (R4)
  payload:         content-hash,        ; an entity or blob, retrieved from the publisher's content namespace (§3)
  ? datasets:      [* dataset],         ; §2.3
  ? requests:      requests,            ; §6. Absent = asks for nothing (R5)
  ? saves:         { save_format: uint },               ; the app keeps saves, in this format version
}

app-id       = tstr .regexp "[a-z0-9]+(-[a-z0-9]+)*"
payload-kind = "web-document" / "compute-program" / "entity-peer" / tstr   ; tstr: future kinds (§5)
icon         = { kind: "svg", body: tstr }                  ; further kinds MAY be added; unknown → ignored
```

### 2.2 Hash dispositions (`SPECIFICATION-FORMAT` §8.4.6)

Every hash in this convention is **hold-and-fetch**: it travels in an entity and is used verbatim, never
re-derived. The one place a hash becomes a path segment (§3) uses the lowercase hex of the full hash,
format byte included, as core §3.5 does for invariant paths. **R12's per-app key is the one derived hash,
and it is derive-to-meet** (it is pinned to the floor format so that a person's devices compute the same
key).

### 2.3 `dataset` and `app/application/dataset-index`

```cddl
dataset = {
  name:      dataset-name,
  supplier:  "publisher" / "source" / "person",
  ? index:   content-hash,             ; REQUIRED for supplier "publisher"; ABSENT otherwise (R9)
  ? bytes:   uint,                     ; total size, so a host can show weight before the pull
  ? format:  tstr,                     ; opaque to the host; lets a source's or a person's data be matched
}
dataset-name = tstr .regexp "[a-z0-9]+(-[a-z0-9]+)*"

dataset-index = {                      ; type app/application/dataset-index
  entries:  { * key => { bytes: uint, blob: content-hash } },
  ? next:   content-hash,              ; the next page, when one index would exceed a frame (§2.7)
}
key = tstr                             ; "/"-separated; no empty, "." or ".." segment; no leading "/"
```

**The host never learns what a key means, and the app never learns where the bytes came from.** An index is
content-addressed, so a dataset shared by two apps, or by two publishers, is held once.

### 2.4 `app/application/catalog` — a publisher's current list

```cddl
catalog = {
  content_namespace: tstr,             ; where every blob a listed release names is bound (§3)
  entries: [* catalog-entry],
}
catalog-entry = {
  id:        app-id,
  release:   content-hash,             ; the current release. AUTHORITATIVE (R3)
  ? name:    tstr,                     ; display copies, so a launcher renders without fetching every
  ? glyph:   tstr,                     ;   release. Where a held release disagrees, the release wins
  ? category: tstr,
}
```

### 2.5 `app/application/adoption` — a person's record of what they took

```cddl
adoption = {
  app:        pinned-ref,              ; peer = the publisher; hash = the release TAKEN
  id:         app-id,                  ; so the catalog entry can be found again
  source:     live-ref,                ; peer = the publisher; path = its catalog
  ? granted:  requests,                ; what the person granted (§6)
  ? datasets: [* { name: dataset-name, data: pinned-ref }],   ; for supplier "source" / "person": what was chosen
}
```

**An update is a release that names the taken one in its `replaces` chain.** A catalog entry whose release
does not descend from the taken one is **different, not newer**. A host shows it as such, because a stale or
withheld catalog must not be able to offer a silent rollback (`EXTENSION-TREE` §3.3a: a publication time is
not evidence of freshness). Taking an update rewrites `app`. Not taking it is the absence of an act.

**Where an adoption record lives is the host's choice** (it is private). §10 Q3 asks whether to pin it so a
person's devices agree on what is installed.

### 2.6 Sources

A source is a publisher's catalog path that a person watches, the same reader-driven relation as
following. The publisher never learns who watches. **DRAFT 2 adds no type for it**: a host keeps its
sources as it keeps any followed path, and re-reads or subscribes to the catalog. The follow proposal
(`PROPOSAL-FOLLOW-THE-PATTERN-THE-SET-AND-THE-TWO-ROUTES`) is still a first pass, so this convention depends
only on a host being able to re-read a path.

### 2.7 Collection sides (`SYSTEM-DATA-EXCHANGE` §2.5)

Both collections here are **author-bounded**: a catalog grows only when its publisher adds apps, and a
dataset index only when its publisher adds keys. Neither grows with participation. **A dataset index that
would exceed a frame is split into pages chained by `next`**; a dataset of tens of thousands of keys is
expected, not exceptional.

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
- **[MUST]** The payload, every dataset index and every dataset blob a listed release names are **bound in
  the content namespace the catalog declares** (`EXTENSION-CONTENT` §6.4.2), and the publisher grants
  `system/content:get` on that namespace to any caller. That is the road a reader without a token takes, and
  it is what makes the catalog a publication (`APP-CONVENTION-SHARE` §2.5). ⚠ A publisher granting this
  through a `default` policy entry exposes more than the namespace; grant the namespace path itself
  (`APP-CONVENTION-SHARE`, `SHARE-10`).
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
| **R4** | **[MUST NOT]** A host rejects a release because its `payload_kind` is unknown or not runnable there; it **[MUST NOT]** run it either, and it **[MAY]** hold, show and serve it. **[MUST NOT]** A host runs a release with a `requires` entry it does not understand or cannot meet. | a host that cannot run a kind is still a full participant in distribution; `requires` is a restriction and fails closed (core §2.10) |
| **R5** | **Nothing is ambient.** **[MUST NOT]** A host provides reach, a host service or file access that the release did not request and the person did not grant. **Two exceptions, both narrower than any grant:** reads of the app's own datasets (implied by declaring them), and a single file the person picks for a single use (§6). | the only safe default |
| **R6** | **[MUST]** Anything a release requests that the adoption record's `granted` does not cover is asked before it is provided. A grant is never widened by an update. | an update is the classic route to widening an app's authority unseen |
| **R7** | **[MUST NOT]** A host lists or binds an app it holds under its **own** `app/application/` namespace, or binds its blobs in its own published content namespace, as a side effect of fetching, caching, previewing or adopting it. Republishing is an explicit act; a republished release is byte-identical and carries its publisher's signature (R13). **Whether a holder answers other peers' reads of the publisher's paths from its cache is its grant posture**, not this convention's. A host **[SHOULD]** make that posture visible to the person. | without it every reader becomes a silent distributor under its own name; the cache itself is governed by grants, like all cached data |
| **R8** | **The person's data is not part of the app.** Saves, workspace files and files an app handed to the person belong to the person, wherever the host stores them. **[MUST NOT]** An application built on this convention presents removing an adoption as removing them. | the publisher's bytes can be fetched again; the person's cannot |
| **R9** | A dataset with `supplier: "publisher"` **[MUST]** carry `index`; any other supplier **[MUST NOT]**. **[MUST]** A reader refuses a release that breaks either half, as a publisher error. The absence at run time of a non-publisher dataset is not an error. | the supplier field is what keeps *who published this data* answerable |
| **R10** | **[MUST]** A host treats the payload as opaque beyond what its payload kind's document defines. | the host is blind to the payload |
| **R11** | Withdrawing an app from a catalog is **unlisting**, never erasure (`APP-CONVENTION-FEED` §7.5). Holders keep what they pinned, and R2 keeps it fetchable. | a published claim set is monotone |
| **R12** | **[MUST]** Wherever a host keys per-app private state (saves, workspace, adoption, grants), the key is the full identity `{publisher, id}`, never `id` alone. The key segment is `{id}-{hex of the first 8 bytes of SHA-256(publisher peer-id bytes)}`. | id-keyed private state merges two publishers' apps of the same name |
| **R13** | **[MUST]** A publisher publishes a detached signature over each listed release at `/{publisher}/system/signature/{hex}` (`SYSTEM-DATA-EXCHANGE` §2.2.1). | otherwise a held or republished release cannot be presented as attributed (`SYSTEM-DATA-EXCHANGE` §2.2) |
| **R14** | **[MUST]** A host renders an `svg` icon as an inert image: no script, no external reference, no event handler. | it is publisher-authored markup drawn in the host's own interface |

---

## §5 Payload kinds

**A payload kind says what runs the payload. It does not say how the payload is isolated** — that is the
host's decision under `PROPOSAL-SUB-PEER-ISOLATION-MODEL`, and the column below is only the usual choice.

| `payload_kind` | payload is | its document | usual isolation |
|---|---|---|---|
| **`web-document`** | one self-contained HTML document (a blob) | **owed** — the run-time contract a deployed suite already uses (message lifecycle, host services, sandbox and permission-policy rules), written jointly with its authors (§10 Q6) | sandboxed frame, opaque origin |
| **`compute-program`** | the `app/program/interface` descriptor **entity** | `PROPOSAL-APP-CONVENTION-COMPUTE-PROGRAM` | the generic host's sub-tree |
| **`entity-peer`** | a peer image | **owed** — its format is not yet specified anywhere | its own peer and keypair |
| *(reserved)* **`native`** | a binary for a named instruction set and OS | not yet written (environment spike) | a native sub-peer |

**Which kinds a host can run is a fact about the host.** `PROPOSAL-SYSTEM-DEVICE` §7's `offered` lists
dispatchable handlers only and must not be forked, so this convention does not put payload kinds there.
§10 Q5 asks for a sibling field in that proposal, to be weighed against its fingerprinting concern.

**A host gains a kind by gaining a runtime.** A desktop host that embeds a web engine runs `web-document`
apps from then on, with no change to any app or to this format.

---

## §6 Requests

```cddl
requests = {
  ? reach:    reach,                   ; §7
  ? services: [* service],
  ? files:    [* file_access],
}
service     = "datasets" / "files" / "workspace" / "stream" / tstr   ; unknown → not provided
file_access = { prefix: tstr, mode: "read" / "write" }
```

| service | what the host provides | notes |
|---|---|---|
| **`datasets`** | keyed reads from the app's own datasets | provided whenever datasets are declared (R5's first exception); listing it is optional |
| **`files`** | hand a file to the person; receive one file the person picks | a pick is one file for one use (R5's second exception); `files` adds a standing channel for both directions |
| **`workspace`** | a private per-app working directory, with a version check against concurrent windows | the person's data (R8), keyed by R12 |
| **`stream`** | *reserved* — the host hands the app chunks of a continuous source, or takes chunks from it | not specified in this draft |

**`file_access.prefix`** is a path **relative to the person's own files root** — `files/`, or
`storage/{identity}/files/` on a shared peer (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.2a). **[MUST]** It has
no empty, `.` or `..` segment and is compared after normalization. **[MUST]** A host refuses a request whose
prefix does not normalize.

**The names carry no experimental prefix.** A deployed contract spells these families `x-assets`, `x-files`
and `x-workspace`. Once they are in a convention they are standard, so they are renamed once, here (§8).
How each service is invoked at run time is the payload kind's document (§5). Telemetry an app reports
grants it nothing, so it is not a request and belongs in that document too.

---

## §7 Reach

```cddl
reach = {
  ? connect: origins,                  ; programmatic requests and sockets
  ? media:   origins,                  ; audio and video elements
  ? image:   origins,                  ; images
  ? links:   bool,                     ; may open an outside page in a new browsing context
}
origins = [+ origin] / "any"
origin  = tstr                         ; scheme "://" host [ ":" port ] — no path, no wildcard inside
```

- **[MUST]** An origin is compared after normalization: scheme and host lowercased, host in its ASCII
  (A-label) form, a default port removed. `ws` and `wss` are origins in their own right.
- **Per element kind**, because enforcement is per kind. A policy derived only from `connect` leaves audio
  and image traffic ungoverned.
- **`"any"` means any network origin.** It is a value, not an omission: an app whose origins are its data
  declares it, a host shows it as such, and a deployment can refuse the class outright. Local schemes such
  as `data:` and `blob:` are not reach and are not governed here.
- **Enforcement is the host's, per payload kind.** For `web-document` it is a per-frame content-security
  policy built from what was **granted**; for `compute-program` there is no reach except host-provided
  ports.
- **Reach may be granted in part**, kind by kind. An app runs with what it was granted.

---

## §8 From the deployed shape to this one

| deployed | here | why |
|---|---|---|
| `app/app-catalog`: every entry's metadata inline, no version, no link to the bundle | `app/application/catalog`: entries pin a **release hash** | the pin is what makes adoption, update checks and verified fetch possible |
| `app/app-bundle` carrying the HTML as an inline text field | a **payload blob** named by the release | frame budget; dedup; chunked transfer (R3) |
| bundle found by path convention (`bundles/{id}`) | found by hash from the release | a version must be pinned, not looked up |
| `version` in the source manifest, not catalogued | **required** in the release | |
| `type: canvas-game / tool / …`, also splitting games from apps | `category` (presentation) + `payload_kind` (runtime) | one field was doing two jobs |
| `x-assets: [names]` + `app/app-asset-index` (`key → {size, blob}`) | `datasets: [{name, supplier, index, bytes}]` + `app/application/dataset-index` (same entry shape, `bytes` for `size`, pageable) | weight before the pull; the supplier |
| `x-files: true`, `x-workspace: true` | `requests.services` | no experimental prefix |
| origin tables in app source and a test harness | `requests.reach` | the declaration moves to where a host can read it |
| `/{peer}/apps/{set}/…` (an undeclared top-level domain) | `/{peer}/app/application/…` (declared, §3) | a convention that pins a path declares it |
| sets `games` / `apps` as path segments | `category` | presentation, not location |
| saves and work files keyed by app id under one host's private space | keyed by `{publisher, id}` (R12) | two publishers, one id |

**No compatibility shim.** There is no installed base to protect; both sides move once.

---

## §9 Conformance — what a check must discriminate

The cases, not the artifacts (`GUIDE-APPLICATION-DEVELOPMENT` §3). Ids are stable; APP-1…APP-11 keep
their DRAFT 1 meaning where they still exist.

| id | a check drives | and must tell apart | rule |
|---|---|---|---|
| **APP-1** | two publishers listing the same `id`, both adopted | both kept, with separate saves and workspace, from one shadowing the other | R1, R12 |
| **APP-2** | a held release whose `name` differs from its catalog entry's copy | the release's name shown, from the copy's | R3 |
| **APP-3** | a fetched payload whose hash differs from `release.payload` | refusal, from running it | R3 |
| **APP-4** | a release with an unknown `payload_kind` | held and shown, from rejected as malformed, from run | R4 |
| **APP-5** | a `web-document` app with no `reach` attempting a request, a media load and an image load to an outside origin | all three blocked, from any one getting through | R5 |
| **APP-6** | an app granted `media: "any"` only | media loads succeed **and** a programmatic request is blocked | R5, §7 |
| **APP-7** | a release adding a request the adoption's `granted` lacks | asked before provided, from inherited silently | R6 |
| **APP-8** | a peer that fetched and adopted another publisher's app | the app absent from the holder's own `app/application/` **and** its blobs absent from the holder's own published content namespace, from present | R7 |
| **APP-9** | removing an adoption that has saves and workspace files | the person's records present after, from gone — *a host self-check: R8 is observable only in a host's own store* | R8 |
| **APP-10** | a release whose `"source"` dataset carries an `index`, and one whose `"publisher"` dataset lacks one | both refused as publisher errors, from accepted | R9 |
| **APP-11** | a publisher rebinding different bytes at an existing release path | detected (the hex segment does not match), from accepted | R2 |
| **APP-12** | a release with an unknown `requires` entry | not run, from run | R4 |
| **APP-13** | a catalog offering a release that does not descend from the adopted one | shown as *different*, from offered as an update | §2.5 |
| **APP-14** | a release whose payload is inline bytes instead of a hash | refused, from run | R3 |
| **APP-15** | a `file_access` prefix containing `..` | refused, from honoured | §6 |
| **APP-16** | an `svg` icon containing a script and an external reference | drawn inert, from executed or fetched | R14 |
| **APP-17** | a held release presented by a third party with and without the publisher's detached signature | attributed only with it | R13 |
| **APP-18** | a publisher unlisting an app | its release paths still resolve, from unbound | R2, R11 |

**R10 has no cross-peer check**; it is a property of a host's own code.

---

## §10 Open questions

| # | question | lean |
|---|---|---|
| **Q1** | The name. `application` is long, and the clearer short words are taken | keep |
| **Q2** | Do sets (`games` / `apps`) survive as anything but `category`? | no |
| **Q3** | Pin the adoption record's location so a person's devices agree on what is installed? | yes, inside the person's own space, once two hosts want to sync installs |
| **Q4** | Should a source carry per-source settings (auto-update, trust)? | host UI until two hosts need to share them |
| **Q5** | Where does a host say which payload kinds it runs? | a sibling field beside `offered` in `PROPOSAL-SYSTEM-DEVICE`, weighed against fingerprinting |
| **Q6** | Who writes the `web-document` document, and when? | jointly with the deployed suite's authors, immediately — it is the half with the most users and no text |
| **Q7** | Should `entity-peer`'s image format be specified here or in the isolation proposal? | the isolation proposal |
| **Q8** | Dataset paging: by key range, or a flat chain (`next`)? | a flat chain first; ranges when someone needs random access to the index itself |
| **Q9** | `links` as reach, or a separate permission? | reach |
| **Q10** | `stream`: a service, a reach kind, or both? | a service carrying chunks; direct media reach stays a `reach` grant |
| **Q11** | Does R12's key segment need to be readable by people? | no; a host shows names, not keys |

---

## §11 What this does not establish

- **Nothing here is validated.** It is built against first. The checks in §9 are what validate it, and
  APP-8 and APP-17 are the ones most likely to find something.
- It does not decide where any host's UI draws the line between *browse*, *adopt* and *run*.
- It does not specify isolation, or a payload format.
- It says nothing about the content of any app or its data.

---

## §12 What changed from DRAFT 1

An internal review read every citation and rule against the landed text. Each change below answers a
finding.

| change | why |
|---|---|
| renamed: *manifest* → **release**, *bundle* → **dataset**, *import* → **adoption**, *profile* → **payload kind**, `size` → `preferred_size` / `bytes`, `state.envelope` → `saves.save_format` | each old word already named something else in this corpus |
| **`publisher` field + R13 detached signature** | a held or republished release could not be presented as attributed |
| **§3 the content road**: blobs bound in a declared content namespace granted to any caller; `app/application/` inside the published root | DRAFT 1 required retrievability and gave no road |
| **R7 restated** | core §1.4 puts held copies at the publisher's paths; serving them is grant posture, and the rule now covers only the holder's *own* namespaces |
| **R12** per-app keys use `{publisher, id}` | id-keyed private state merged two publishers' apps |
| `replaces` + *different ≠ newer*; adoption carries `id`; R6 compares against `granted` | no ordering, no rollback protection, no way back to the catalog entry |
| `requires` fails closed (R4) | it is a restriction (core §2.10) |
| R5's two exceptions stated; R2 keeps unlisted releases bound; R9 tells a reader to refuse | rules and prose disagreed |
| hash dispositions (§2.2), collection sides (§2.7), dataset paging | owed by `SPECIFICATION-FORMAT` §8.4.6 and `SYSTEM-DATA-EXCHANGE` §2.5 |
| origin normalization, prefix normalization, inert icons (R14) | day-one gaps for any host |
| payload kinds no longer imply isolation; no fork of `offered` | the isolation proposal makes isolation the host's choice; `offered` lists handlers only |
| citations corrected: unknown fields are core §2.10, the reference atom is `APP-CONVENTION-REFERENCE` §2.1 | wrong section numbers |
| checks APP-12…APP-18 added; every rule but R10 has one | rules without checks |
