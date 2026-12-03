# PROPOSAL — `APP-CONVENTION-FEED`: the response edge — quote, repost, reaction and edit are one typed reference

**Status:** DRAFT 1 (2026-11-11)
**Proposes:** one optional field on `app/feed/entry`, `response: { kind, target }`, with four kinds (`quote`,
`repost`, `reaction`, `edit`), the rendering and counting rules each kind needs, and the closing of F-9.
**Target:** `specs/applications/APP-CONVENTION-FEED.md` 0.3.1 → 0.4:
- §2.3 (the field, its CDDL);
- a new §2.3.3 (the four kinds);
- §7.5 (edit names its reference);
- §10 (new requirements);
- §11 (new checks);
- §12 (F-9 closed).

Additive: a reader that ignores the field still renders every response correctly, as an ordinary entry.
**Rests on:** `APP-CONVENTION-FEED` §1.1 (the author is the namespace), §1.2 (entries reference, never embed;
`FEED-R5`), §2.2.1 (pinned and live references), §2.3, §3 (reply notification is grant-scoped), §7.5, §9.1
(selection does not converge) · `APP-CONVENTION-REFERENCE` §2 · `APP-CONVENTION-EMBED` §3 (the mandatory fallback)
· `SPECIFICATION-FORMAT` §8.9 · the reply routes of
`EXPLORATION-THE-READERS-LOOP-THREAD-RECONSTRUCTION-THE-IDENTIFIER-ON-SCREEN-AND-FORKING-A-SITE` §3.
**Term:** response edge — the `response` field: an entry's one typed reference saying what it does to another entry; FEED has `reply` and no general edge
**Term:** response kind — one of `quote`, `repost`, `reaction`, `edit`; each names a consumer behaviour
**Term:** coverage count — a count over the responses this reader holds, presented as such
**Term:** repost — the `repost` response kind: someone else's entry shown in my stream, attributed; *reposted* is its rendering
**Term:** reactions — plural of *reaction*, below
**Term:** reposted — the rendering of a repost (*reposted by …*)
**Term:** reaction — the `reaction` response kind: a short token counted against its target, not rendered as a post
**Configuration space:** none. Which responses an author publishes, and which a reader fetches, are already their own choices (§9.1).
**Rationale:** `SYNTHESIS-THE-L5-SOCIAL-PRIMITIVES-ONE-FLOOR-ONE-MISSING-EDGE-FAMILY-AND-WHERE-CHAT-AND-THE-FORUM-SIT` §3.

---

## 0. The hole

**The research had all four.** The six-shape taxonomy (`EXPLORATION-THE-KEY-AS-HUB-*` §4) held quote and repost as
kinds of Reference, and Reaction as a shape of its own. When the floor narrowed to four content shapes, Reaction was
set aside as *"thin"* and repost went with it. Quote survived only as an open item:

> **F-9** *A quote — render that entry inside this one — is expressible two ways and assigned neither … picking one
> is cheap.*

So **FEED has `reply` and nothing else an entry can say about another entry**, and *"edit"* in §7.5 (*"publish a
new entry referencing the old"*) names no reference. Two hosts building any of these today will build two
incompatible answers. This is ladder step 4 (a record two hosts must agree on), and it is a hole.

---

## 1. The reduction: four kinds, one edge, no new type

Each of the four is **an entry whose defining content is a typed reference to another entry**. By the floor's own
test (*a new type only if a conformant consumer must behave differently*), what varies is **what the reader does
with the reference**, not the shape of what it holds:

| kind | what the reader does | what `body` holds |
|---|---|---|
| `quote` | renders the target **inside** this entry, by reference (never by copy, `FEED-R5`) | the quoter's own words |
| `repost` | shows the target **in the reposter's stream**, attributed to its author and marked as reposted | a fallback line (*"reposted"*), optionally a comment, which makes it a quote |
| `reaction` | **counts** it against the target; does not render it as a post | the reaction itself: one short token (an emoji, `+1`) |
| `edit` | shows **this** entry **in place of** the target, when both have the same author | the new version |

**So one field on the type we already have, not four types.** `reply` stays as it is (landed, with its own
`root`/`parent` semantics). A reply MAY also carry `response`: a quote-reply is both.

---

## 2. The field

```cddl
; added to feed-entry.data (APP-CONVENTION-FEED §2.3)
? response: {
    kind:   "quote" / "repost" / "reaction" / "edit",
    target: pinned-ref           ; APP-CONVENTION-REFERENCE §2.2 — the exact entry responded to
}
```

**`target` is pinned, MUST** (as `reply` is, `FEED-R6`). A quote or reaction is about *that* version. An edit
supersedes *that* version. A live reference would let the target change under the response.

**`body` MUST stand on its own.** A reader that does not understand `response`, or an unknown `kind`, ignores the
field (MUST-ignore) and renders the entry as an ordinary post. Every kind's `body` is written so that this is
correct: a reaction reads as *"♥"*, a repost as *"reposted"* with a link. **No reader is ever shown nothing.** That
is also why `body` stays required.

---

## 3. The four kinds, rule by rule

### 3.1 `quote`
- The renderer SHOULD resolve `target` and render it inside the quoting entry. If it cannot, it renders the reference
  as a link.
- **MUST NOT** inline the target's bytes into the quoting entry (`FEED-R5`, unchanged).
- **F-9 is closed by this kind.** `attachments` stays for things that are not entries; an entity-reference embed in
  `body` remains legal for rich layout, and does not replace the edge.

### 3.2 `repost`
- An author reposts by publishing the entry **and listing it in their own stream**, the index that §4 already owns.
  The stream lists the *repost*, never the target directly. That keeps the stream a list of its author's own
  entries (§2's table: every page is *its author's*), and it is what gives the repost a time and an author.
- A renderer SHOULD show the target's author and content, attributed as *reposted by* the repost's author.
- A repost with a non-fallback body is a **quote**, and SHOULD be published as `quote`.

### 3.3 `reaction`
- The aggregation key is `(target, body payload)`. **One author counts once per key**, whatever number of reaction
  entries they published.
- **Un-reacting is unpublication** (§7.3): remove the binding. No *"un-like"* record exists. A reader holding the
  old entry still counts it until it learns otherwise, and that is the honest model (§7.5).
- **A count MUST be presented as a coverage count**: over the reactions this reader holds, never as a global total
  (`EXPLORATION-THE-INTERACTION-LANDSCAPE-*` §5.2). Combining views can only raise it.
- An author SHOULD NOT list reactions in their stream. A stream is what followers read, and a reaction is not a post.
  Where they live otherwise is the author's choice, like any entry's binding.

### 3.4 `edit`
- **Effective only when `target`'s `author` equals this entry's `author`**; a renderer MUST NOT apply an `edit` from
  a different author. It MAY render such an entry as a quote. It is still a signed entry and still means something;
  it just cannot replace anyone's words.
- A renderer SHOULD show the newest same-author edit it holds (`FEED-R22`, which now names its reference). Edits
  chain, because the target of an edit may itself be an edit. **Two edits of the same target** are resolved by
  `created_at`, which is the display heuristic §2.3.2 already names. Nothing better exists without an order across
  entries, and nothing needs one.
- **A retraction is an edit whose body says so.** There is still no delete (§7.5, `FEED-R21`), and this changes
  nothing about it.

---

## 4. Discovery: no new mechanism

**A response is found the way a reply is found.** A reaction to your post is an entry in the reactor's namespace
that references yours, exactly as a reply is. So the four routes are unchanged:
1. from people you follow;
2. from mirrors;
3. from the author's own index of responses;
4. from an aggregator's backlink index.

**And notification is unchanged:** a response notifies nobody without a delivery grant (`FEED-R9`, which this
extends by name to every kind).

---

## 5. Requirements and checks (added at the fold)

| id | requirement | level |
|---|---|---|
| `FEED-R36` | `response.target` is a pinned reference | MUST |
| `FEED-R37` | a response's `body` renders correctly for a reader that ignores `response` | MUST |
| `FEED-R38` | apply an `edit` whose author differs from its target's | MUST NOT |
| `FEED-R39` | present a reaction count as a count over the reactions held | MUST |
| `FEED-R40` | count one author more than once per `(target, payload)` | MUST NOT |

| check | drives |
|---|---|
| `FEED-RESP-1` an entry of each kind, canonical ECF + expected hash | the field's byte-stability across implementations |
| `FEED-RESP-2` a cross-author `edit` is not applied | `FEED-R38` |
| `FEED-RESP-3` two reactions by one author, same payload, count once | `FEED-R40` |
| `FEED-RESP-4` a reader with no `response` support renders each kind from `body` | `FEED-R37` |

**Arch owns these requirements, not the vectors** (`GUIDE-EXTENSION-DEVELOPMENT` §7).

---

## 6. Realization — what each rule rests on

| rule | rests on |
|---|---|
| publishing a response | core tree `put` (`ENTITY-CORE-PROTOCOL` §6.2) · `system/signature` `keep` for the detached signature (FEED §1.1) |
| a repost in the stream | core tree `put` of the index page (FEED §4); no operation beyond it |
| resolving `target` | core tree `get` at the target's peer · `EXTENSION-CONTENT` `get` for an embed's pointer payload |
| finding responses to an entry | the reply routes: `system/subscription:subscribe` (§3.1) on a followed author's index · mirrors (FEED §6) · `EXTENSION-QUERY` `find` (§5.1) where an aggregator serves a backlink index |
| counting, rendering, applying an edit | the reader's own; no operation |
| ⚠ keeping responses current *(owed)* | the data-exchange entry point, with the responders' streams and any walk at the target as its sources — `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` §6.0 (the one entry point), §6.5 (the authority class) |

---

## 7. Open items

- **O-1 Are `repost` and `quote` one kind?** A repost with a comment is a quote. Kept apart because the renderer's
  behaviour differs (the target *is* the post vs the target is *inside* the post). Merge if both application seats
  render them identically.
- **O-2 A reaction vocabulary.** Free text up to a short bound, or a registry of tokens? **Lean: free text, ≤ 32 bytes,
  one grapheme cluster RECOMMENDED.** A registry makes someone own the vocabulary.
- **O-3 Where chat uses this.** The CHAT revision reuses `response` for message edits and reactions, if the message
  becomes an entry (FEED F-5). If it does not, CHAT copies the field's shape. Either way, one shape.
- **O-4 Site pages.** A site page's body is a text string, not an embed node, so a site page can be the *target* of
  a quote or repost (`target` is any pinned entity) but cannot *be* one. Nothing here needs it to.
