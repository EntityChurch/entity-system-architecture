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
**Status:** DRAFT 1 — 2026-11-21. **For build.** Authored from the live deployment and the probe, not from first
principles alone: §2's shape is what production serves today, and the proposal's job is to decide what of it is
normative. **Not yet reviewed.** Two parties must agree before it folds: the implementation that emits the
descriptor today, and the verifier that measures the edge. Both are asked in §7.
**Target:** `EXTENSION-NETWORK` §6.5.3, §6.5.3.1, §6.5.6 (`4.x` → next) · `guides/GUIDE-SERVING-MODE.md` ·
`guides/RUNBOOK-CDN-BROWSER-DEPLOYMENT.md` §2.1.
**Depends:** nothing. **Required by:** nothing drafted. **Register:** `PB-1`, `PB-2`, `PB-3`, `PB-5`; extends `V-1`…`V-4`.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of a static publisher, of a consumer that reads one, and of an edge in front of either.
**Terms:** static origin — an origin that serves files uploaded ahead of time and resolves nothing at request time; the `freshness: "static-immutable+signed-pointer"` profile of §6.5.3
**Terms:** deployment descriptor — the out-of-band object by which a static origin states its own transport profile, named here for the first time
**Terms:** the two surfaces — the entity routes and the site projection, served from one apex
**Terms:** entity routes — the request paths §6.5.3's route demux defines: the `content` and `manifest` literals, `peers{tree_listing_suffix}`, and a parseable-peer-id first segment
**Terms:** site projection — rendered documents published beside the entity routes on the same origin, addressed as ordinary web paths and read by a browser rather than by a resolver
**Terms:** apex — the bare registrable domain an origin is served at, as distinct from a path prefix beneath it
**Terms:** browser consumer — a consumer executing inside a web page's origin, so subject to the user agent's cross-origin rules; the class §3 is about
**Configuration space:** one new declared choice (§5, the descriptor's presence on a content-only mirror); `PB-3` **removes** a choice two documents currently offer.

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

> **A static origin that advertises a `signed_pointer` MUST serve a deployment descriptor at a fixed well-known path,
> carrying the transport profile a consumer needs to build a URL; and every response from an entity route, including
> every error response, MUST carry `Access-Control-Allow-Origin: *`.**

The two halves are one rule from the consumer's side: **the first makes the routes addressable, the second makes
their answers readable.** Either alone leaves a browser consumer unable to distinguish *"not published"* from
*"I could not ask."*

## §2 The descriptor

### §2.1 Path — `/.well-known/entity-deployment.json`, and the production path kept as an alias

**Normative path: `/.well-known/entity-deployment.json`.** RFC 8615's registry is the one place a stranger looks for
*"what does this origin claim about itself"*, it cannot collide with a peer-id first segment (§6.5.3's route demux
parses the first segment as a peer id, and `.well-known` fails that parse — as the reserved literals do), and it is
the only candidate that is already a convention rather than ours.

**`/entity-deployment.json` at the apex root is a conformant alias and MUST be accepted by a consumer that fails to
find the well-known path.** Five live apexes serve it and a probe measures it; a spec that invalidates a running
deployment to gain a tidier path has bought nothing. **A publisher MAY serve either or both; a consumer MUST try the
well-known path first and the alias second.**

⚠ **One ordering consequence, and it is the whole reason the alias is second rather than only:** an origin shared with
unrelated content can have `/entity-deployment.json` meaning something else. `.well-known` is reserved and cannot.

### §2.2 Body

A JSON object. **The transport profile it carries is §6.5.3's, unchanged** — this proposal adds no field to the
profile and no second encoding of it.

```
{
  "peer_id":    "<peer id, base-N as elsewhere>",         ; MUST
  "profile":    { <a §6.5.3 http-poll transport profile> },; MUST
  "name_registry_pin": { "peer_id": "...", "origin": "https://..." }  ; MAY (§2.4)
}
```

- **`profile` MUST carry `content_layout`, `content_url_prefix`, `tree_url_prefix`, `manifest_url_prefix`,
  `tree_leaf_suffix`, `tree_listing_suffix`, `freshness` and `supported_ops`** — the closed set a consumer needs and
  may not synthesize. A descriptor missing any of them does not discharge the consumer's obligation, and the consumer
  **refuses rather than guesses**, exactly as if no descriptor were served.
- **`freshness` MUST be `"static-immutable+signed-pointer"`** in a descriptor served by a static origin. The field is
  not informative here: it is the consumer's signal that the signed-pointer walk is available and that no EXECUTE
  route exists.
- ⛔ **The descriptor is NOT authority for anything it says about the peer.** It is an unsigned hint whose only job is
  to let a consumer *construct a URL*; every claim in it is then checked by the machinery it bootstraps — the
  `published-root` is verified against `peer_id`, and content is verified against its hash. **A descriptor that lies
  produces a failed verification, never a trusted wrong answer.** This is why it may be unsigned, and saying so is
  load-bearing: the obvious objection to a well-known JSON file is *"what signs it"*, and the answer is *nothing has
  to.*
- **A consumer MUST NOT accept a `peer_id` from the descriptor for any purpose other than selecting which signed root
  to verify.** `P-7`'s rule unchanged — a name handed to you by the host that served it is not a name.

### §2.3 Who must serve one

| the origin | obligation |
|---|---|
| static, advertises `signed_pointer` | **MUST** serve a descriptor |
| static, content-only mirror (no `signed_pointer`) | **MAY**. The §6.5.6 carve-out is unchanged, and a mirror whose consumers arrive with a profile in hand needs nothing |
| live peer | **MAY**. It has a live surface to answer on, and the descriptor is a static-origin construct |

**Declared choice (`docs/CONFIGURATION-SPACE.md`):** *does a content-only mirror serve a descriptor?* — publisher's
choice, no interop consequence either way, because a consumer that finds none is in exactly the position §6.5.3
already governs.

### §2.4 The registry pin rides along, and it is not ours to add

`name_registry_pin` is the emitting implementation's and already shipping. **It is admitted as an OPTIONAL member and not
specified here** — it is REGISTRY-family surface and belongs with `EXTENSION-REGISTRY`, not in a transport
descriptor's definition. ⚠ **It is named in the schema anyway, as MAY, because a schema that omits a field five live
deployments carry would be read as forbidding it.** Unknown members are MUST-ignore (`[ADR-0002]`), so this costs a
consumer nothing.

⇒ **An ask for the emitting implementation, not a ruling:** is `name_registry_pin` the right home, or does it want its own
object? Theirs to answer; `PB-1` does not block on it.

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
| descriptor present and parses | §2.1 | ⭐ **driven** — `E2`, and it checks the **body parses as JSON**, not just the status, which is what catches the SPA fallback |
| descriptor carries the full profile field set | §2.2 | ⛔ **not driven** — the probe checks presence and parseability, not membership. **Owed, and it is the cell that matters**, because a descriptor missing `content_layout` fails at a visitor's browser indistinguishably from a registry being down |
| `*` on a success response | §3.3 | **driven** — `E4`, and it rejects a named origin |
| `*` on an error response | §3.1 | ⭐ **driven** — `E5`, against a deliberately absent path, and **a `200` there is scored a failure** rather than a pass |
| no catch-all fallback over entity routes | §4 | **driven**, as a side-effect of `E2`'s body check. **Should be its own cell** — a side-effect that happens to catch something is not a check for it |
| a consumer refuses when no descriptor is obtainable | §2.2 | ⛔ **not driven, and not the probe's job** — this is a consumer-side vector. **Owed by a reference implementation**, and it is the `CN-11` refusal path |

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
| **1** | **Is `/.well-known/entity-deployment.json` right, with the apex path as an accepted alias?** | the implementation that emits the descriptor |
| **2** | **Is `name_registry_pin` in the right object?** (§2.4) | the same |
| **3** | **Add the two owed conformance cells** — profile field-set membership, and the fallback as its own check (§5) | the edge verifier |
| **4** | **`E1`'s requirement is right and its rationale is not** (§6). Re-ground it on the signed transport-set | the same |
| **5** | ⭐ **Is `E5`'s collapse reproducible?** Cross-origin, against an origin that strips CORS from error pages, request an absent path: does **anything distinguishable from a network error** reach the resolution layer? **If it does, §3 is wrong** | a browser consumer |
| **6** | Does any live deployment serve a **named** origin rather than `*` — i.e. does `PB-3` break anything running? | the publish driver |
