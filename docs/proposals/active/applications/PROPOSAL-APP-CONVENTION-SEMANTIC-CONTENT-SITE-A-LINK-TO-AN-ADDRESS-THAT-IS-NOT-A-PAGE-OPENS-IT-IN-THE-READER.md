# PROPOSAL — `APP-CONVENTION-SEMANTIC-CONTENT-SITE`: a link to an address that is not a page opens what it names in the reader, and a static page carries a form a plain browser can follow

**Status:** DRAFT 1, Amendment 3 — 2026-12-23 (§7.3: a reader with no road to the peer a link names hands it on at the form the static copy projects it to, else says it cannot follow, and never shows the address as read; Amendment 2, §7.2: a reader reads its own form back at the page's base or at a base it already holds for the peer the link names; §7.1: a link to another peer is projected to that peer's own origin, page or not; a producer names a road for a peer that is not its own; which spelling a page carries). **For build.** Hosts build from this draft; it folds when validated (§6).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** applications, an amendment to an L5 convention. **Six reader rules (one a `MAY`; LR-10 from Amendment 3), one producer rule and one
projection rule. No new type, no operation, no new string form.**
**Proposes:** an amendment to `APP-CONVENTION-SEMANTIC-CONTENT-SITE` (*SITE*) v0.5.2 → v0.5.3: §3.1's link paragraph
gains what following a fully-qualified link does (§2.1–§2.4 of this draft), §11 gains the projection of a link that
names no page (§2.5–§2.6), §9 gains six rows (§3).
**Rests on:** `APP-CONVENTION-REFERENCE` (*REFERENCE*) §3.1 (the string form, live and pinned), §3.2 (round-tripping),
§3.4 (the relative form; a string that parses as no form leaves the system), §4 (a producer emits `entity+ref://` in a
link position) · SITE §2 (a site's placement is free), §3.1 (a link in a page body is a reference string), §4
`link-ref` (a nav target is one), §11 (the URL projection) · `ENTITY-CORE-PROTOCOL` §1.4 (paths; the universal address
space; a reader's copy of another peer's data is cached remote data) · `system/tree` `get` (core §6.3) · `EXTENSION-TREE` §3.3a (the signed
published root) · `EXTENSION-CONTENT` `get` (a pinned reference's bytes).
**Configuration space:**
- **Added:** a reader chooses what shows an address that is not a page, and how it shows a refusal. An exporting host
  chooses the form it projects such a link to, or projects it as text.
- **Unchanged:** who may read the named address (the named peer's grants and its published root); how a relative,
  root-absolute or `site:` link resolves (REFERENCE §3.4).

---

## §0 The question

**A site page links to something a peer publishes that is not a page** — a repository, a build record, an
application release. A person reading that page in an entity-aware reader expects the link to show what it names, in
the reader they are using. **Nothing says what a reader does with such a link.**

**What the corpus already settles.** The link can be written, and what it denotes is fixed:

- REFERENCE §3.1 defines `entity+ref://{peer}/{tree-path}` (live) and `entity+ref://{peer}/?hash={hash}` (pinned).
- SITE §3.1: a link in a page body *"is a reference string and it resolves by `APP-CONVENTION-REFERENCE` §3.4 — … 
  `entity+ref://` when fully qualified."* SITE §4's `link-ref` says the same of a nav target.
- REFERENCE §4: a conformant producer **MUST** emit `entity+ref://` in a link position.

So `entity+ref://{peer}/app/repos` in a page body is a conformant link to that address on that peer today.

**What is not settled is what follows the click.** SITE's resolution text is written for pages. A reader's link
outcomes, as SITE describes them, are a page in this site, a page in another site of this peer, a page of a site on
another peer, and a string that leaves the system. **None of them is *an address that is not a page*.**

**What goes wrong without a rule** (each observed in a deployed reader; stated here as the general failure):

1. **A classifier written for pages does not recognise the fully-qualified form at all** and reads it as a
   directory-relative path to a page. The reader then shows a missing page in the current site: REFERENCE §3.4's
   failure, *a well-formed wrong location*, with no error.
2. **Authors work around it with a host's own `https` start URL**, one that boots the reader that host runs on the address.
   Inside the reader that link leaves the system, by REFERENCE §3.4. It opens a second instance of the reader in a new
   browsing context, or, where the click is not intercepted, loads the reader's own shell into the frame that renders
   the page.
3. **The workaround ties the page to one host and one domain.** The URL names one host's query syntax and one
   domain's peer, so the same page published under another peer still points back at the first.

## §1 The ladder

`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0, walked for each thing a link to an address needs:

| a link to an address… | rests on | rung |
|---|---|---|
| is written | REFERENCE §3.1's string form | 4 — a convention's format, landed |
| is the form a producer emits | REFERENCE §4 `[MUST]` | 4 — landed |
| is recognised in a page body or a nav target | SITE §3.1, §4 `link-ref`; REFERENCE §3.1's grammar | 4 — landed, and **not checkable**: no row drives it (§2.1) |
| has its target read | `system/tree` `get` at the path (core §6.3, live) · `EXTENSION-CONTENT` `get` of the hash (pinned) | 1 — nothing built |
| is read under the right authority | the named peer's grants; its signed published root (`EXTENSION-TREE` §3.3a) | 1 — nothing built |
| that names a page shows the page | SITE §3–§4, as any cross-site page | 4 — landed |
| that names anything else is shown | the reader's own way of showing an address | 6 — the host's choice of surface. **What every host must do, and not do, is unstated: 7 — a hole (§2.2)** |
| that cannot be shown says so | nothing | **7 — a hole (§2.3)** |
| carries no authority | nothing states it for a link | **7 — a hole (§2.4)** |
| is followed from a browser alone | SITE §11 projects pages only | **7 — a hole (§2.6)** |
| is opened from outside any page (typed, scanned, shared) | the host's own start URL | 6 — the host's choice, not a page's business |

Design happens at the four holes and nowhere else.

## §2 The SITE amendment

### §2.0 Rules added and removed

| rule | replaces | kind |
|---|---|---|
| LR-1 | none. SITE §3.1 already lists the form; LR-1 makes the recognition a `[MUST]` a row can drive | a restated obligation |
| LR-2 | none | an addition (§0 items 1–2) |
| LR-3 | none | an addition |
| LR-4 | none | an addition |
| LR-5 | none. REFERENCE §4's `[MUST]` stands | an addition, `[SHOULD NOT]` (§0 item 3) |
| LR-6 | none | an addition to §11 |
| LR-7 | none | an addition, `[MAY]` |

**Nothing removed.**

### §2.1 LR-1 — a fully-qualified link is a reference `[MUST]`

A reader **MUST** classify a link in a page body, or a nav target, whose string parses as REFERENCE §3.1's form, live
or pinned, as a reference to that address. It **MUST NOT** resolve it as a directory-relative or root-absolute page
path, and **MUST NOT** treat it as leaving the system. A string that begins `entity+ref:` and fails §3.1's grammar is
malformed and refused by REFERENCE §3.1, never re-read as a path.
*The failure it prevents:* §0 item 1.
*Remove it and what is lost:* the one obligation a check set can drive. SITE §3.1 states the meaning of the form but
no row holds a reader to recognising it, so a reader that never does passes every page row.

### §2.2 LR-2 — following a reference shows what it names, in the reader the page is read in `[MUST]`

When the person follows a link that LR-1 classifies:

- **if the address is a page of a site**, the reader shows that page, as it shows any cross-site page (SITE §3.1);
- **otherwise** the reader shows the address with whatever it uses to show an address of that kind, **in the reader
  the page is being read in.** It **MUST NOT** load the address, or anything else, into the frame that renders the
  page, and **MUST NOT** hand the link on as one leaving the system. REFERENCE §3.4's *leaving the system* is for a
  string that parses as no form, and this one parses.

**Which surface shows a repository, a build record or an application is the reader's** (rung 6). So is whether the
page stays visible beside it. This rule binds only that the address is shown, by this reader, and that the page's frame
is never the place it is loaded.
*The failure it prevents:* §0 item 2. A second instance of the reader holds a second session and a second view of the
person's state. A page frame given the reader's shell shows that shell, with none of the person's state, in place of
the page.
*Remove it and what is lost:* the reason to write the link at all. Each reader would choose between a new browsing
context, the frame and nothing, and a page author could not say what their link does.

### §2.3 LR-3 — a link that cannot be followed says so `[MUST]`

If the reader has nothing that shows the address, or the read is refused or fails, the reader **MUST** tell the
person that the link was not followed and **MUST NOT** fail silently. A refusal by the named peer is shown as a
refusal, distinct from *nothing here shows this kind of address*.
*The failure it prevents:* a click that does nothing reads, to the person, as a broken page, and to the author as a
broken link. Neither is true, and neither can find out what is.
*Remove it and what is lost:* the person's ability to tell *not allowed* from *not supported* from *not there*.

### §2.4 LR-4 — a link shapes what is shown and carries no authority `[MUST NOT]`

Following a link **MUST NOT** mint, widen or request a grant, add a publisher or a follow, change a setting, or run
anything. The reader reads the named address under the authority it already holds, as it reads any address. The named
peer's grants and published root decide what the read returns.
**Who runs what, walked twice.** The read runs on the reader's peer and goes to the named peer, under whatever that
peer has granted the reader or published. ① The named peer is the page's own publisher and has published the address:
the read is admitted by its published root, and the address is shown. ② The named peer is run by someone else who
granted the reader nothing and published nothing at that address: the read is refused, and LR-3 shows the refusal.
**It holds in both walks, and neither needs the reader to write to, configure, or ask anything of the named peer.**
*The failure it prevents:* a page is written by its publisher, not by its reader. A link that could act would make
every page a set of commands the reader runs for the publisher.
*Remove it and what is lost:* the property that reading a page is safe, whoever wrote it.

### §2.5 LR-5 — a page carries the reference, not a host's start URL `[SHOULD NOT]`

REFERENCE §4 already requires `entity+ref://` in a link position. A producer **SHOULD NOT** emit, in a page body or a
nav target, a host-specific `https` URL whose meaning is *open address X in this host's app*. Such a URL leaves
the system in every reader, that host's included (REFERENCE §3.4). It also names one domain's peer, so the page
published under another peer keeps pointing at the first. A browser alone is served by LR-6, from the
reference.
*Remove it and what is lost:* one link that serves every reader. With it removed, each publisher writes the start URL
of the host it tested with.

### §2.6 LR-6 — the static projection of a link that names no page `[MUST]`

SITE §11 projects a link to a page as `{base}/sites/{peer_id}/{site_id}/…`. **A reference to an address that is not a
page has no projection there.** An exporter that writes the static surface **MUST** project such a link to one of:

- **(a)** an `https` form the exporting host defines that opens the address in the reader that host runs, at the export's
  own base, carrying the reference **unchanged** (REFERENCE §3.2: it parses back to an equal atom); or
- **(b)** the link's text, with no link.

It **MUST NOT** project the link to the path of a page, and **MUST NOT** emit a target that names an address other than the
one the reference names.
*The failure it prevents:* the same page read through the static surface links nowhere, or somewhere else.
*Remove it and what is lost:* the person reading the page in a browser alone. LR-5 tells the author not to write the start
URL, and without LR-6 nothing writes it for them.

### §2.7 LR-7 — a reader may read its own projection back `[MAY]`

A reader whose host defines LR-6 (a)'s form **MAY** recognise that form in a page it shows and follow it as the
reference it carries, by LR-2. **Only its own form, at a base it knows to be its own.** A reader **MUST NOT** infer a
reference from another host's URL by its shape.
*Why it is allowed:* pages already published with a host's start URL, and a statically exported page brought back as a
live one, keep working in the reader that host runs.
*Why it is bounded:* guessing at a URL's shape is REFERENCE §3.4's *tolerant re-anchoring*, and it produces a
well-formed wrong location.

### §2.8 What SITE §3.1 and §11 gain, verbatim

**§3.1**, after the paragraph beginning *"One exception, and it is a scoping rather than an addition"*:

> **Following a fully-qualified link.** A link in a page body, or a nav target, that parses as
> `APP-CONVENTION-REFERENCE` §3.1's form, live or pinned, **MUST** be classified as a reference to that address: never
> as a page path, and never as leaving the system. When the person follows it, a reader shows a page of a site as it
> shows any cross-site page. It shows **any other address** with whatever it uses to show an address of that kind, in
> the reader the page is read in. It **MUST NOT** load the address into the frame that renders the page, and **MUST
> NOT** hand the link on as leaving the system. A link that cannot be followed — nothing shows that kind of address,
> or the read is refused or fails — **MUST** be reported to the person, and a refusal is reported as a refusal.
> Following a link **MUST NOT** mint, widen or request a grant, add a publisher or a follow, change a setting, or run
> anything: the address is read under the authority the reader already holds. A producer **SHOULD NOT** emit a
> host-specific `https` URL that opens an address in that host's app. It leaves the system in every reader,
> and it names one domain's peer. §11 projects the reference for a browser instead. A reader **MAY** recognise
> its own host's projection (§11) in a page and follow the reference it carries, but **MUST NOT** infer a reference
> from another host's URL by its shape.

**§11**, after *Projection semantics*:

> **A link that names no page.** A reference to an address that is not a page has no projection under `sites`. An
> exporter **MUST** project it either to an `https` form its host defines that opens the address in that host's
> reader, at the export's own base, carrying the reference unchanged (`APP-CONVENTION-REFERENCE` §3.2), or to the
> link's text with no link. It **MUST NOT** project it to the path of a page, or to a target naming any other address.

## §3 Rows

What a check set for this amendment must drive. The fixtures, bytes and runs are the implementations'.

| row | drives | a reader passes when |
|---|---|---|
| **SITE-LINK-1** | LR-1 | a page body holding `entity+ref://{P}/app/x` (live) and `entity+ref://{P}/?hash={H}` (pinned) classifies both as references to those addresses. **Mutations:** the live form resolved as a directory-relative path to a page; the pinned form treated as leaving the system; `entity+ref:x` (no authority) re-read as a path instead of refused |
| **SITE-LINK-2** | LR-2 | a followed reference whose address holds an `app/site-page` shows that page. One whose address holds anything else shows that address in the same reader, and afterwards the page's frame still holds the page's own document. **Mutations:** the frame navigated to the address or to the reader's shell; a new browsing context opened |
| **SITE-LINK-3** | LR-3 | a followed reference to an address the reader has nothing to show, and one the named peer refuses, each reports to the person, and the two reports differ. **Mutation:** the click does nothing |
| **SITE-LINK-4** | LR-4 | a followed reference leaves the reader's grants, publishers, follows and settings as they were. Only a cached copy of what was read is new. Run twice: once against the page's publisher, which has published the address, and once against a peer that granted nothing. **Mutation:** a follow or a grant request issued on click |
| **SITE-LINK-5** | LR-6 | the static export of a page holding a reference to a non-page address yields either a target in the host's form whose carried reference is byte-identical to the original (REFERENCE §3.2), or the link's text with no target. **Mutations:** a path under `sites`; the reference re-serialized differently |
| **SITE-LINK-6** | LR-7 | a reader that recognises its own form follows the carried reference exactly as SITE-LINK-2 does. A URL of the same shape at a base that is not its own is left as leaving the system |

**SITE §9 gains** these six rows. They are exercised with §9's existing cases, jointly with EMBED's.

## §4 Not decided here

- **How a reader tells a page from any other address.** SITE §2 leaves a site's placement free, so a path segment
  spelled `sites` is not by itself evidence that an address is a page. The type of the entity read at the address
  is. Whether a reader must read the type before it chooses, or may also go by a path a convention pins, is settled
  after two readers have built LR-2 and can compare what each did.
- **A link that opens several addresses, or arranges what is shown.** The host's, as with its own start URL.
- **Short forms some hosts accept for an application** (an `app:` spelling). The address of an application release is
  a reference, and the producer rule is REFERENCE §4. Short forms are host spelling, typed by a person, and not a
  page's.
- **Whether a reader reads the target before the click** (prefetch). Not constrained. LR-4 binds what following does,
  not when a read is made.
- **`entity://` in a link position.** REFERENCE §4, unchanged.

## §5 Realization

| § | rule | rests on |
|---|---|---|
| LR-1 | the link is recognised | REFERENCE §3.1's grammar; SITE §3.1, §4 `link-ref` |
| LR-2 | the target is read | `system/tree` `get` at the path (core §6.3, live); `EXTENSION-CONTENT` `get` of the hash (pinned) |
| LR-2 | a page is shown as a page | the type tag `app/site-page` at the address (SITE §4) |
| LR-2 | any other address is shown | the reader's own way of showing an address, chosen by what it read there |
| LR-3 | a refusal is told apart | the named peer's answer to the read, as the core returns it |
| LR-4 | the read carries the reader's authority only | the named peer's grants to the reader; its signed published root, `EXTENSION-TREE` §3.3a |
| LR-6 | a browser with no entity-aware reader can follow it | SITE §11's projection; REFERENCE §3.2's round-trip |
| LR-7 | the host's own form read back | REFERENCE §3.1's parser, applied to the reference the form carries |

**No new operation and no new type.** A reader that already shows addresses does one more thing with a link it
already parses.

## §6 The fold

**SITE v0.5.3**, when two readers each follow the links of one published page, holding a page target, a non-page target
and a refused target, with `SITE-LINK-1` to `SITE-LINK-4` run in both, and one exporter shows `SITE-LINK-5`. §2.8's text is the
fold. Until then, hosts build from this draft.

## §7 Amendments

### §7.1 Amendment 1 — 2026-12-23: a link to another peer goes to that peer's own front door

**What a first build and a walk of the published sites found.**

1. **LR-6's base was wrong for another peer.** LR-6 (a) projects a reference *"at the export's own base"*. For a
   reference to the exporting site's own publisher, that is right. For a reference to **another** peer, the export's
   own domain is the wrong front door: a reader with no entity-aware reader lands on a domain whose deployment may
   have no road to that peer. **The same defect already exists for pages:** SITE §11 writes
   `{base}/sites/{peer_id}/{site_id}/…` with `{base}` the exporter's own, so a link to a page on another peer becomes
   a path on the current domain that the current domain does not serve. That's a `404` under per-domain publishing,
   which one exporter already detects at publish time and cannot fix.
2. **A reference names a peer and nothing about where it is served.** A reader holding only a peer id has three
   roads: a cached transport, a `via` hint (REFERENCE §2.3), and a signed transport set from any party that holds one
   (`EXTENSION-NETWORK` §6.5.1c). A published page that names a peer other than its own publisher, and carries no hint,
   can be followed only by a reader that already knows that peer.
3. **One link was being spelled three ways.** A start URL with the reference in its query, a named layout, and the
   reference itself, with nothing saying which belongs in a page.

**The rules, amending §2.**

- **LR-6, replaced.** An exporter writing the static surface **MUST** project a reference in a page as follows:
  - **to a page of the publisher's own sites:** SITE §11's static path, at the export's own base
    (unchanged);
  - **to any other address of that publisher:** an `https` form, defined by the exporter's host, that opens the
    address in that host's reader, at the export's own base, carrying the reference unchanged (REFERENCE §3.2);
  - **to an address of another peer, page or not:** the same kind of form, **at an origin known to serve that peer**:
    one the exporter has on record for it, or the reference's own `via` `origin` hint. With none, the words of the link, unlinked.

  It **MUST NOT** project a reference to another peer onto the export's own base unless that base is known to serve
  that peer. It **MUST NOT** emit a target naming an address other than the reference's.
- **LR-8 — a producer names a road for a peer that is not its own `[SHOULD]`.** A producer emitting a reference to a
  peer other than the page's own publisher **SHOULD** carry a `via` hint of tag `origin` naming where that peer
  serves its bytes, when it knows one. The hint is advisory and droppable (REFERENCE §2.3): a reader that ignores it
  reaches the same answer or fails, and a stale one is a slow path. A reference to the page's own publisher needs
  none, because the reader came from there.
- **LR-9 — the reference is what goes in the page `[MUST]`.** In a page body or a nav target, a link to an entity address is the
  reference (REFERENCE §3.1), never the start URL of a host and never a layout a host names. Those are host spellings for a
  link typed, shared or bookmarked outside a page, where a host-specific form is the only one a plain browser can
  follow. LR-5's `SHOULD NOT` becomes this `MUST`, because the static projection (LR-6) now writes the host form
  wherever one is needed. Nothing is lost by not writing it into the page.
  *Remove it and what is lost:* the page's meaning in every reader that is not the host whose spelling it carries.

**Rows, amending §3.** **SITE-LINK-5** gains: a reference to another peer with a known origin projects to that
origin's form, carrying the reference byte-identical. A reference to another peer with no known origin and no `via`
hint projects to the words of the link. **Mutations:** another peer's reference projected onto the export's own base; another peer's
page projected to a `sites/` path on the export's own base. **SITE-LINK-7** (LR-8): a reference to another peer
carrying `via=origin:{o}` round-trips byte-identical (REFERENCE §3.2), and a reader that drops the hint reaches the
same address or reports it unreachable, never another address.

**Not decided here, adding to §4.**

- **A same-publisher spelling for an address that is not a page.** `site:` names a page of another site of the same
  publisher without its peer id (REFERENCE §3.4). Nothing does the same for `app/repos` or a build record, so a page
  that links its own publisher's repositories names the peer id and is re-rendered when it is published under
  another peer. A REFERENCE amendment, after two readers have built this draft.
- **Presenting a site read without verifying it.** SITE §7 lets a reader show a site it can read and not verify. Nothing
  says whether such a site may be shown under its publisher's identity as if verified. A SITE question of its own.

### §7.2 Amendment 2 — 2026-12-23: a reader reads its own form back at the bases its own projection writes

**What a first build found.** Amendment 1 sends a reference to another peer to an origin known to serve that peer.
LR-7 still lets a reader recognise its form only *"at a base it knows to be its own"*. Read as the reader's own host,
the two rules disagree: an exporter writes `{that peer's origin}/?open={ref}`, and the same host's reader, meeting that
link in a live page, hands it on as leaving the system. The page that was exported and brought back no longer works in
the reader that exported it. LR-7 exists to prevent exactly that.

**LR-7, replaced.** A reader whose host defines LR-6's form **MAY** recognise that form in a page it shows and follow it
as the reference it carries, by LR-2, when **both** hold:

- the value the form carries parses as a fully-qualified reference (REFERENCE §3.1), live or pinned. Anything else, a
  host's short form included, is not a reference and is left as leaving the system;
- the form's base is **the base the page was read from**, or a base the reader **already holds as serving the peer the
  carried reference names**: from its own host's configuration, or from a record signed for that peer, such as its
  transport set (`EXTENSION-NETWORK` §6.5.1c). It knows this before it reads the link, and not because of it.

**A `via` hint does not make a base known** (REFERENCE §2.3: a reader that ignores every hint reaches the same answer).
A hint that decided whether a link opens in the reader or leaves it would be load-bearing. A reader **MUST NOT** infer
a reference from another host's URL by its shape, unchanged.

*Why this bound and not a narrower one.* The base is the only part of the URL the reader does not already parse as a
reference, so it is the only part that could be misread. Tying it to the peer the reference names, through a record the
reader held already, accepts exactly the bases LR-6 projects to and no others. Following the link still reads the named
address under the reader's own authority (LR-4). A base wrongly recorded as serving a peer therefore shows the
address the link literally carries. It cannot show a different one.
*Remove the second base and what is lost:* every exported link to another peer, read back live.

**Rows, amending §3.** **SITE-LINK-6** becomes: a reader that recognises its own form at the page's base, or at a base
it held for the peer the carried reference names, follows the carried reference exactly as SITE-LINK-2 does.
**Mutations:** the same form at a base held for a different peer, followed; the same form at a base named only by the
reference's own `via` hint, followed; a carried value that is not a fully-qualified reference, followed.

**§2.8 gains**, in §3.1's last sentence: *"A reader **MAY** recognise its own host's projection (§11) in a page, at the
page's base or at a base it already holds as serving the peer the carried reference names, and follow the reference it
carries, but **MUST NOT** infer a reference from another host's URL by its shape."*

**§5 gains:** LR-7, the base is known | the reader's own host configuration, or a record signed for the named peer
(`EXTENSION-NETWORK` §6.5.1c), held before the link is read.

### §7.3 Amendment 3 — 2026-12-23: a reader with no road to the peer a link names sends it where the static copy sends it, or says it cannot follow

**What a deployment split found.** Once a site is published under one peer and the addresses its pages link to are
served under another, on another domain, **every such link names a peer the reader on the site's domain may hold no
road to.** LR-2 has the reader follow the reference in place. Read with no road, the reader opens the right window
over nothing and shows it empty. That is LR-3's failure: the click appears to work and shows *not there* when the
truth is *not reachable from here*. Amendment 1 already answered this for the static copy (LR-6: another peer's
reference goes to an origin known to serve that peer). It did not say what the live reader does.

**LR-10 — a reference the reader cannot reach is handed to its projection `[MUST]`.** A reader following a reference
(LR-2) whose peer it holds **no road to** (not the page's own publisher, not a peer its host's configuration or a
record signed for that peer places, `EXTENSION-NETWORK` §6.5.1c) **MUST** do one of two things, and **MUST NOT** show
the address as if it had been read:

- **hand the link on as leaving the system, at the form LR-6 projects it to**: the host's form at an origin known to
  serve that peer, or at the reference's `via` `origin` hint, carrying the reference unchanged (REFERENCE §3.2). The
  person reaches the address at that peer's own front door;
- **or, with no such origin, tell the person it could not be followed** (LR-3), as distinct from *nothing here shows
  this kind of address* and from a refusal.

*Why the hint may be used here and not in LR-7.* LR-7 bars a hint from deciding that a foreign URL is followed **in
place**, because that would make the hint the reason the reader reads an address at a base it never held. Here the
reader reads nothing: it hands on a link to the same address, at the origin the static copy already uses. Drop the
hint and the result is LR-3's report, never another address. REFERENCE §2.3's *"reaches the same answer or fails"*
holds.
*Remove it and what is lost:* a cross-domain link in a live page shows an empty view, read by the person as a site with
nothing in it.

**Rows, amending §3.** **SITE-LINK-8** (LR-10): a reader on a domain whose deployment places only its own peer follows
`entity+ref://{Q}/app/repos?via=origin:https://{q}` and hands on `https://{q}/?open=entity+ref://{Q}/app/repos`, the
carried reference byte-identical to the original; the same reference without the hint reports *could not be
followed*; a reference to the page's own publisher opens in place, as SITE-LINK-2. **Mutations:** the window opened in
place over no road (empty); the hint's origin read from in place; the reference re-serialized.

**One correction, to a ruling outside this draft.** A path in a page (`/sites/`) is a page of this site (SITE §3.1),
read as one by every reader. A link meaning *the static copy*, which lives at one domain, is that domain's `https` URL,
leaving the system like any other.
