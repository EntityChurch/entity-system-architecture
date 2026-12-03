# PROPOSAL — a static origin serves its own descriptor, and an absence nobody can read is not an answer

**Proposes:** the two obligations a **static** entity origin must meet that the corpus requires the existence of and
declines to specify. ① **The deployment descriptor**: §6.5.3 already makes a static publisher's transport profile
out-of-band **by MUST**, names three shapes for it and standardizes none — while a second MUST in the same section
forbids a consumer from synthesizing the `content_layout` that profile carries. So the corpus obliges a consumer to
obtain an object it never names. This gives it a well-known path, a schema, and a conformance check. ② **CORS on error
responses**: §6.5.6 spends a MUST making absence expressible and *identical* for out-of-scope and not-held, and at a
browser cross-origin seam an error response without `Access-Control-Allow-Origin` is not observable as an error at
all — so the taxonomy is unreadable by the one consumer class that needs it. ③ It also rules the `*`-versus-named
divergence two landed documents carry, and names the two-surfaces split no document currently states for a
deployment. **Both obligations are already enforced by a running cross-implementation check** (an edge-conformance
probe over three independently-implemented servers × seven fixtures) **and met by five live apexes** — so this is the
rare case where the META-RULE's exercise precedes the prose rather than chasing it.
**Status:** DRAFT 2 — 2026-11-27 (DRAFT 1 2026-11-21). **For build.** DRAFT 2 replaces §2 whole: the emitting
implementation measured that DRAFT 1 named the wrong file and that its JSON body was a second encoding of the profile
(§2 banner, §2.5). **The descriptor is now the peer's existing signed `system/peer/transport-set` at a fixed path keyed
by peer id — a path literal is the whole addition.** §3–§4 unchanged. Two parties must agree before it folds: the
implementation that emits it, and the verifier that measures the edge (§7).
**Rests on:** `EXTENSION-NETWORK` §6.5.1c (the record and consumer rules 1–8) · §6.5.4 (*no retrieval path is a trust
boundary*; refuse rather than guess) · `ENTITY-CORE-PROTOCOL` §1.1 (the `{root, included}` envelope) · RFC 8615.
**Target:** `EXTENSION-NETWORK` §6.5.3, §6.5.3.1, §6.5.6 (`4.x` → next) · `guides/GUIDE-SERVING-MODE.md` ·
`guides/RUNBOOK-CDN-BROWSER-DEPLOYMENT.md` §2.1.
**Depends:** nothing. **Required by:** nothing drafted. **Register:** `PB-1`, `PB-2`, `PB-3`, `PB-5`; extends `V-1`…`V-4`.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of a static publisher, of a consumer that reads one, and of an edge in front of either.
**Terms:** static origin — an origin that serves files uploaded ahead of time and resolves nothing at request time; the `freshness: "static-immutable+signed-pointer"` profile of §6.5.3
**Terms:** deployment descriptor — the out-of-band object by which a static origin states its own transport profile; in DRAFT 2, the publisher's signed `system/peer/transport-set` served at §2.2's path
**Terms:** the two surfaces — the entity routes and the site projection, served from one apex
**Terms:** entity routes — the request paths §6.5.3's route demux defines: the `content` and `manifest` literals, `peers{tree_listing_suffix}`, and a parseable-peer-id first segment
**Terms:** site projection — rendered documents published beside the entity routes on the same origin, addressed as ordinary web paths and read by a browser rather than by a resolver
**Terms:** apex — the bare registrable domain an origin is served at, as distinct from a path prefix beneath it
**Terms:** browser consumer — a consumer executing inside a web page's origin, so subject to the user agent's cross-origin rules; the class §3 is about
**Configuration space:** one new declared choice (§2.4, the set's presence on a content-only mirror); `PB-3` **removes** a choice two documents currently offer.

---

## §0 What forces this, in four sentences

A consumer that holds an origin and a peer id and nothing else **cannot conformantly read a static entity site.** It
needs the `content_layout`, the `tree_url_prefix`, the `content_url_prefix` and the leaf/listing suffixes, and
§6.5.3's own MUST forbids it from guessing any of them — *"a surface whose inputs cannot build a URL refuses rather
than guesses."* Those values live in a transport profile, which for a static publisher §6.5.3 places **out-of-band**
and **specifically forbids at `{manifest_url_prefix}`**, the one singular slot such a publisher serves. ⇒ **the
corpus specifies a consumer obligation whose discharge depends on an object the corpus does not define**, and the
three shapes it suggests — *"a well-known URL, a deployment descriptor, a pinned config"* — are not interoperable
with each other.

**This is not a theoretical gap.** It was filled, by an implementation, in the only way it could be: `/entity-deployment.json`,
whose format a browser implementation owns as part of owning the tree format and the signed root, whose presence a
publish driver declares and measures, which the edge-conformance probe enforces as **E2**, and which five public
apexes have served since 2026-08-20. ⛔ **An implementation is defining protocol surface because the specification declined
to** — which is the one thing *"the spec is upstream; implementations implement, they do not define it"* exists to
prevent, and it happened silently because no map carried this leg.

## §1 The rule, stated once

> **A static origin that advertises a `signed_pointer` MUST serve, for each peer whose tree it serves, that peer's signed
> `system/peer/transport-set` at `/.well-known/entity/{peer_id}/transport-set`; and every response from an entity route, including
> every error response, MUST carry `Access-Control-Allow-Origin: *`.**

The two halves are one rule from the consumer's side: **the first makes the routes addressable, the second makes
their answers readable.** Either alone leaves a browser consumer unable to distinguish *"not published"* from
*"I could not ask."*

## §2 The descriptor — the peer's signed transport-set, at a fixed path keyed by peer id

> **DRAFT 2 (2026-11-27) replaces DRAFT 1's §2 whole.** DRAFT 1 named `/entity-deployment.json` and gave it a JSON body
> carrying a profile. **Measured wrong by its emitting implementation**: that file is the deployer's *posture* document
> (which surface boots, kiosk, home site, the registry pin) and has never carried a profile; the profile is served
> today as an ECF `system/peer/transport/http-poll` entity under the publish prefix. **And DRAFT 1 contradicted
> itself**: a JSON body carrying a profile *is* the second encoding of it that the same section said it did not add.
> The three roads that measurement named, and why this draft takes none of them as stated, are in §2.5.

### §2.1 What is served — no new object

**The out-of-band object §6.5.3 requires of a static publisher is the publisher's `system/peer/transport-set`
(§6.5.1c), served with its signature.** That record already exists, already carries every profile **inline**, is
already the peer's *complete* signed statement of where it is, and already has consumer rules 1–8. §6.5.4 already
names it as the road a consumer may take, and already states the principle this draft rests on: ***a signature makes
the data valid; serving is not authority*** — so **no retrieval path is a trust boundary**, and a fixed path on an
origin is one more retrieval path.

⇒ **This proposal adds a path literal and nothing else.** No field, no record type, no encoding, no conflict rule.

### §2.2 Path — `/.well-known/entity/{peer_id}/transport-set`

- **Keyed by peer id**, because an apex may serve several peers (§6.5.3's multi-peer-shared-domain case, S3/S4) and a
  single per-origin document would have to become a directory of them. **Keying costs the consumer nothing**: it must
  already hold the peer id from somewhere other than the origin (`P-7` — a name handed to you by the host that served it
  is not a name), and §6.5.4's `(origin, peer_id)` is exactly the pair this section starts from.
- **Apex-relative and outside every publish prefix.** The emitting implementation measured the hole this closes: a
  profile written under `/{prefix}/` cannot be found by a consumer holding only the apex.
- **Under `.well-known`** (RFC 8615): reserved, cannot collide with a peer-id first segment in §6.5.6's demux, and
  cannot mean something else on an origin shared with unrelated content. ⚠ **The `entity` well-known name needs IANA
  registration before this is more than a convention**; the path is written as if registered.
- **No alias.** DRAFT 1 kept `/entity-deployment.json` as an alias so as not to invalidate running deployments. Read
  correctly, no running deployment serves a profile there, so the alias would preserve nothing.

### §2.3 Body, headers, cache

- **Body:** the set and its signature in the core's envelope shape `{root, included}` (`ENTITY-CORE-PROTOCOL` §1.1:
  `included` is the flat pool keyed by content hash, and *signatures are found by scanning `included` for
  `system/signature`*) — `root` the `system/peer/transport-set`, `included` its signature — so one `GET` obtains both,
  as §6.5.1c's *"a party that serves a set serves its signature with it"* requires. The core's receive-boundary rule
  applies unchanged: every `included` key is checked against its entity.
  `Content-Type: application/cbor`.
- **Cache:** a mutable binding, **never `immutable`** — the §6.5.3 tree-binding rule, for the same reason: the set is
  republished with a higher `seq`.
- **Consumer:** §6.5.1c rules 1–5 verbatim (verify, `seq` floor keyed on `peer_id` alone, `expires_at`, `published_at`
  is not freshness, a member with a foreign `peer_id` rejects the set). **Additionally, a set whose `peer_id` differs from
  the `{peer_id}` path segment is discarded entire** — the path selects, the signature decides. **No set, or no
  verifying set ⇒ the consumer holds no profile and refuses rather than guesses** (§6.5.4), exactly as today.

⭐ **What changed in the security reading.** DRAFT 1's descriptor was an unsigned hint, defended by *"a descriptor that
lies produces a failed verification, never a trusted wrong answer."* That held for the root and the content it led to,
**not for the profile itself**: an unsigned profile could point a consumer at a withholding origin, and §6.5.4 already
records that a wrong layout and a withholding origin are byte-identical at the consumer. **A signed set closes that** —
the publisher, not the host that served the file, states where its bytes are.

### §2.4 Who must serve one

| the origin | obligation |
|---|---|
| static, advertises `signed_pointer` | **MUST** serve a transport-set for every peer whose tree it serves |
| static, content-only mirror (no `signed_pointer`) | **MAY**. A mirror whose consumers arrive with a profile in hand needs nothing |
| live peer | **MAY**. It has a live surface and §6.5.1c's other retrieval paths |

**Declared choice (`docs/CONFIGURATION-SPACE.md`):** *does a content-only mirror serve a set?* — publisher's choice, no
interop consequence, because a consumer that finds none is where §6.5.4 already governs.

### §2.5 The three roads, and why none was taken as stated

| road | what it would do | ruling |
|---|---|---|
| ① the well-known path serves the **profile entity** | one encoding, fixed path | **the nearest, refined**: serve the **set**, not a member. A bare profile is unsigned and incomplete — a server handing over two of three profiles is indistinguishable from a peer that has two (§6.5.1c's DNSSEC note). The set is signed and complete |
| ② a normative **JSON** descriptor | a second encoding of a signed object | ⛔ **refused.** Two encodings of one object can disagree, which needs a conflict rule, which is the defect. And it would be an unsigned copy of something the core lets the publisher sign |
| ③ the descriptor is **posture**, `PB-1` splits | what runs | **the split is right; the posture document is not ours.** Which surface boots, kiosk lock and home site are **application-tier configuration of one implementation**, not protocol, and specifying them in `EXTENSION-NETWORK` would put an app's settings in a transport extension. ⇒ `PB-1` splits: **`PB-1a`** the set's path (this proposal) · **`PB-1b`** the posture document, the implementation's own, **unspecified by us** · `name_registry_pin` stays REGISTRY-family and is not in this proposal (§2.6) |

### §2.6 The registry pin — not in this proposal

DRAFT 1 admitted `name_registry_pin` as a MAY member of the JSON descriptor. With no JSON descriptor, it has no host
here. **Its emitting implementation keeps it in its posture document, and says it should stay there** (*the one string a
consumer holds a priori*, needed before any transport exists). That is consistent with §2.5 ③: a bootstrap pin is
configuration of the party that holds it. If the pin becomes cross-implementation surface, its home is
`EXTENSION-REGISTRY`.

## §3 CORS on every response, including every error

### §3.1 The rule and why it is a MUST rather than deployment guidance

**Every response to an entity route MUST carry `Access-Control-Allow-Origin: *` — on `200`, and on every `404`,
`410`, `4xx` and `5xx`.**

The corpus already treats absence as a first-class answer and spent precision on it: §6.5.6 makes an out-of-scope
prefix return a `404` **identical** to not-held (the T4 presence-oracle mitigation), §6.5.3 enumerates exactly which
conditions produce `404`, and the no-redirect rule exists so that no URL form depends on a trailing slash. **All of
that assumes the consumer can observe the status.** A browser cannot: an error response lacking the header is
surfaced to script as a network failure with no status and no body.

⛔ **So the failure is not that absence is reported badly — it is that the distinction the spec built collapses.** A
`404` meaning *"not held"*, a `404` meaning *"out of scope"*, a withholding origin and a broken network all arrive at
a browser consumer as one indistinguishable event. ⭐ **This is the cross-peer seam equivalence-collapse shape
exactly**: the taxonomy is true and readable for a native consumer and for the publisher's own tooling, and springs
apart at the browser boundary — masked because the native implementations' tests assert the native reading.

### §3.2 Why the existing text does not cover it

Three documents touch this and none of them reaches it:

| text | what it says | why it misses |
|---|---|---|
| `GUIDE-SERVING-MODE` | *"CORS + MIME are the deployment's job (not impl code, not ours to fix)"*; the runbook pins *"`Access-Control-Allow-Origin` on every route (wildcard if needed)"* | ⛔ **a route is not a status.** "Every route" is satisfied by an edge that decorates `200`s and strips headers from its error pages — which is the common default, and the exact defect |
| `RUNBOOK-CDN-BROWSER-DEPLOYMENT` §2.1 | a named origin **or** `*`; *"`*` is acceptable"* | permissive where `PB-3` shows one reading is wrong |
| `BRIDGE-HTTP` §8 `TV-BH-CORE-7` | asserts `CORS-blocked → network_error` | ⛔ **it tests the symptom as correct behavior.** The vector proves a consumer degrades gracefully when blocked; nothing asserts that a conformant origin does not block |

⇒ **The subject was classified as deployment configuration, which is right for CORS-as-access-control and wrong for
CORS-as-the-channel-absence-travels-on.** The reclassification is the proposal.

### §3.3 `PB-3` — `*`, and a named origin is not conformant

**Resolved in favour of `entity-system-hosting`'s reading, and their argument is the whole of it:** a peer's content
is read cross-origin by *arbitrary other peers'* clients, so an `Access-Control-Allow-Origin` naming one origin
permits exactly one other site to read yours. **That is not a restricted federation; it is the absence of one.**

- `guides/RUNBOOK-CDN-BROWSER-DEPLOYMENT.md` §2.1's named-origin option is **withdrawn for entity routes.**
- It remains correct for **the site projection** (§4) and for a deployment that is deliberately not federating, which
  is then not conformant as a static entity origin and should say so.
- ⭐ **There is nothing for CORS to protect on these routes**, and the runbook already says why: content is
  hash-verified, there are no cookies and no credentials, authority lives in the signed entity layer. **A wildcard
  that grants read access to bytes whose integrity does not depend on who asked is not a weakening.**
- **No `Access-Control-Allow-Credentials`**, unchanged.

## §4 `PB-5` — the two surfaces, stated for a deployment

One apex serves two things and **their rules differ, which currently reads as a contradiction between our text and a
deployment's:**

| | the entity routes | the site projection |
|---|---|---|
| what | `content/{H}`, `manifest`, a peer-id first segment, `{path}.bin` / `.list` | rendered `**.html`, `index.html`, the client bundle, the worker |
| directory index | ⛔ **never relied on.** §6.5.3.1 removed the trailing-slash listing form because *"it does not survive static CDNs"*; every read URL is a concrete object key and there are **no redirects** | **required** — `/{path}/` serves `index.html`, which is `E3` |
| CORS | `*` on every response including errors (§3) | the ordinary web answer; not an entity obligation |
| cache | §6.5.3's `Cache-Control` MUST: `immutable` on content, **never** on a tree binding | **unspecified by us today** — and the only production outage lived here (`PB-6`, not in this proposal) |
| SPA fallback | ⛔ **forbidden.** An edge answering unmatched paths with `index.html` returns `200` for everything, and **absence stops being expressible** | the normal single-page-app pattern |

⭐ **The two rows of the last line are the same configuration with opposite verdicts, which is why this table is
normative rather than explanatory.** A deployment operator who applies the standard SPA rule to one apex breaks `E2` and `E5`
simultaneously and nothing looks broken. **A static entity origin MUST NOT serve a catch-all fallback over the entity
route prefixes.** This is load-bearing invariant #5 (*the two HTTP mechanisms; a CDN is not a special category*) in
the form a deployment can fail.

## §5 Conformance

**This section is unusual and the reason is worth stating: the check set exists and runs, and the prose is what is
late.** `entity-system-hosting` `verify/edge-conformance-probe.sh` measures `E1`–`E5` against three independently
implemented servers (nginx, Caddy, Apache) with one conformant and six single-fault fixtures each, from **one
expectations table applied to all three** — which is what makes `E1`–`E5` a statement about deployments rather than
about whichever server it was written against first.

| cell | drives | state |
|---|---|---|
| set present at the path and decodes | §2.2–§2.3 | ⚠ **driven against DRAFT 1's target** — `E2` checks `/entity-deployment.json` parses as JSON. **Re-pointed by DRAFT 2**: the path, and a CBOR `{root, included}` decode. The JSON-parse check is what caught the SPA fallback; the decode catches it the same way (an `index.html` does not decode) |
| the set verifies against the path's `peer_id`, and its `http-poll` member carries the full field set | §2.3 | ⛔ **not driven** — the probe checks presence and parseability, not membership. **Owed, and it is the cell that matters**, because a descriptor missing `content_layout` fails at a visitor's browser indistinguishably from a registry being down |
| `*` on a success response | §3.3 | **driven** — `E4`, and it rejects a named origin |
| `*` on an error response | §3.1 | ⭐ **driven** — `E5`, against a deliberately absent path, and **a `200` there is scored a failure** rather than a pass |
| no catch-all fallback over entity routes | §4 | **driven**, as a side-effect of `E2`'s body check. **Should be its own cell** — a side-effect that happens to catch something is not a check for it |
| a consumer refuses when no verifying set is obtainable | §2.3 | ⛔ **not driven, and not the probe's job** — this is a consumer-side vector. **Owed by a reference implementation**, and it is the `CN-11` refusal path |

⛔ **Per the META-RULE, §2 and §3 are claims about what bytes a route returns and are NOT validated by this
document.** Two of the six cells are driven today by a single-author probe; `ONE ORACLE CANNOT MEASURE ITSELF`
applies, and the probe's own fixture matrix across three servers is the mitigation that makes it more than one
oracle. **Two parties' agreement would settle it: a browser consumer — the only place `E5`'s collapse is observable
at all — and the probe.**

## §6 What this does NOT propose

- **Not the version prefix or the atomic flip** (`PB-4`). The production mechanism — publish to `/v<N+1>/`, move one
  value, every reader crosses at once — is more than a deployment detail, because `GUIDE-SERVING-MODE`'s revocation
  guidance currently prescribes the **in-place** path (*"re-render every listing … AND invalidate the CDN"*) which the
  flip makes unnecessary. **Whether the flip is protocol or deployment must be ruled before either is written**, and
  that ruling is not in this document.
- **Not the published cache policy above the entity routes** (`PB-6`). §6.5.3's MUST reaches `CONTENT_GET` and
  `TREE_GET`; the site projection's `index.html` and fixed-name worker are where the only real outage happened.
- **Not `E1`.** HTTPS on an apex with a valid certificate is correct and already enforced by the probe, but the
  rationale given for it — *"a peer's identity is bound to its hostname"* — **is wrong in this model**: identity is a
  key, derived from a keypair and not a function of any hostname. ⇒ **A correction, not a spec change**: the real
  grounding is that `tree_url_prefix` and
  `content_url_prefix` travel inside `system/peer/transport-set`, which is **signed**, so a provider-owned hostname
  puts an address you do not control inside your own signed peer state, and moving it costs a re-signed transport-set
  plus every consumer that pinned the old one. Same conclusion, a mechanism behind it.
- **Not a change to any transport-profile field.** §2.2 carries §6.5.3's profile and adds nothing to it.

## §7 The ask

**Addressed by role.** Who holds each role is routing, and routing is not this document's business.

| # | ask | whose |
|---|---|---|
| ~~**1**~~ | ~~Is `/.well-known/entity-deployment.json` right, with the apex path as an accepted alias?~~ ✅ **answered by the emitter (2026-11-27): that file is posture, not a profile** — which is DRAFT 2 | — |
| ~~**2**~~ | ~~Is `name_registry_pin` in the right object?~~ ✅ **answered: it stays in the posture document** (§2.6) | — |
| **1′** | **Emit the signed transport-set at §2.2's path**, for every peer whose tree a publish serves. The signing half is the one you already run for the published root (`system/signature:keep`, §6.5.1c *Signature carriage*). Does keying by peer id fit every deployment you publish? | the implementation that emits it |
| **3** | **Re-point `E2`** at the path and a CBOR `{root, included}` decode, and **add the two owed cells** — the set verifying against the path's `peer_id` with a full `http-poll` member, and the fallback as its own check (§5). ⚠ The first needs a signature check, which a pure HTTP probe does not do today | the edge verifier |
| **4** | **`E1`'s requirement is right and its rationale is not** (§6). Re-ground it on the signed transport-set | the same |
| **5** | ⭐ **Is `E5`'s collapse reproducible?** Cross-origin, against an origin that strips CORS from error pages, request an absent path: does **anything distinguishable from a network error** reach the resolution layer? **If it does, §3 is wrong** | a browser consumer |
| **6** | Does any live deployment serve a **named** origin rather than `*` — i.e. does `PB-3` break anything running? | the publish driver |
