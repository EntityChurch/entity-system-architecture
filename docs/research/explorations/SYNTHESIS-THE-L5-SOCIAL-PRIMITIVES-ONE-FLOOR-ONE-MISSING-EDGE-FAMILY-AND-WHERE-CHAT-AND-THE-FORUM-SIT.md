# SYNTHESIS — the L5 social primitives: one floor, one missing edge family, and where chat and the forum sit

**Status:** Synthesis (design record). Not a proposal, not normative. **Date:** 2026-11-11.
**Question.** What are the primitives of feeds, sites, chat and forums? Are they shared or distinct? What did the
research already conclude, and what fell through between the research and the specs?
**Method.** No new design until §8. Everything before it is a reading of what the corpus already holds, with the
status of each conclusion stated.

| status word | means |
|---|---|
| **LANDED** | in a spec under `specs/` |
| **DRAFTED** | in an active proposal |
| **RESEARCH** | concluded in an exploration or a register row; in no spec or proposal |
| **OPEN** | named and not answered |

**Read for this:**
- the landed conventions: `APP-CONVENTION-FEED` 0.3.1, `-SEMANTIC-CONTENT-SITE`, `-REFERENCE`, `-EMBED`, `-SHARE`;
- `SYSTEM-DATA-EXCHANGE` 0.3;
- the CHAT draft;
- the taxonomy arc:
  - `EXPLORATION-THE-KEY-AS-HUB-NAMING-TOPOLOGY-AND-THE-REPUBLICATION-NETWORK` §4;
  - `EXPLORATION-THE-PUBLIC-SOCIAL-STACK-THE-COMPLETE-MAP`;
  - `EXPLORATION-THE-L5-CONTENT-TAXONOMY-AND-THE-FLOOR-THAT-STOPS-THE-EXPLOSION`;
  - both falsification tests;
  - `EXPLORATION-THE-INTERACTION-LANDSCAPE-*`;
  - `EXPLORATION-THE-READERS-LOOP-*`;
  - `EXPLORATION-THE-REPLY-PACKAGE-*`;
  - `EXPLORATION-THE-TWO-LEVEL-INDEX-*`;
  - `EXPLORATION-THE-DATA-MODEL-LADDER-*`;
  - `EXPLORATION-THE-CONVERGENT-DESIGNS-*`;
  - `EXPLORATION-WHAT-CONVERGES-WHAT-CANNOT-AND-THE-ORDER-TO-BUILD-IT`;
  - `EXPLORATION-MANY-GROUPS-ONE-PERSON-*`;
  - `EXPLORATION-SPIKE-LIVE-STREAMS-AND-MULTIPLAYER-*`;
- `ARCH-RULINGS-CONNECTIVITY-AND-CHAT-BUILDABILITY`;
- the design register's AP, DM, F, SL, AT, GA and TU rows;
- the paper corpus. It adds nothing here: its application paper lists site, feed, share, embed and reference, and
  names no chat or forum model.

---

## §0 The answer, first

**One floor of content shapes serves feeds, sites, forums and chat messages, and it is landed.** On top of that floor
sit two kinds of thing that are *not* content:

1. **edges**: the typed references one entry carries to another. Some are landed. **The family people mean by
   "interactions" (quote, repost, reaction, and edit as supersession) fell through between the research and the
   spec.**
2. **machinery**: the conversation (chat) and the community (forum). These are where the products really differ.

So **chat, feeds and forums share their atoms and their message, and differ only in their machinery**. That was the
research's conclusion (*"the message unifies, the container does not"*), and nothing read here overturns it.

---

## §1 The primitives, in four layers

### §1.1 Atoms: what every convention is written in (LANDED)

| Atom | What it is | Home |
|---|---|---|
| **the signed entity in its author's namespace** | the author is the namespace, and a detached signature proves it | FEED §1.1 · `SYSTEM-DATA-EXCHANGE` §2.2 |
| **the reference** | `pinned` (this exact hash) or `live` (whatever is at this path now), with advisory hints | `APP-CONVENTION-REFERENCE` §2 |
| **the embed node** | the body of anything: text, image, video, any media type, with a mandatory fallback | `APP-CONVENTION-EMBED` §3 |
| **head + key-addressed pages** | how anything unbounded grows without rewriting what it already published | FEED §4 · `SYSTEM-DATA-EXCHANGE` §2.5 |

### §1.2 Content shapes: the floor (LANDED as FEED's types)

The taxonomy study's test: **two things are different types only if a conformant consumer must behave differently.**
A different body, presentation or discovery route is not enough. Applied to ten products, it leaves four shapes:

| Shape | FEED type | What it is |
|---|---|---|
| **entry** | `app/feed/entry` | a thing someone published: body + optional `reply`, `context`, `attachments` |
| **stream** | `app/feed/index-head` / `-page` | the author's own, unbounded, newest first |
| **authored set** | `app/feed/collection` | the author's own, bounded, complete, in the author's order |
| **gathered view** | `app/feed/mirror` / `-page` | assembled by a reader; claims nothing about completeness |

There are also **follow** (`app/feed/follow`, a private subscription, not content) and the reference.

**The products people name are combinations:** blog / vlog / microblog = entry + stream · album / playlist =
entry + authored set · **forum thread / timeline / digest = entry + gathered view** · comment = entry with `reply`
· **chat message = entry, plus the conversation machinery** (§4).

### §1.3 Edges: what an entry says about another thing

| Edge | Consumer behaviour it drives | Status |
|---|---|---|
| `reply {root, parent}` | show it under its parent; the root's hash *is* the thread | **LANDED** (FEED §2.3) |
| `context` | "part of" a topic, album or event, never who it is for | **LANDED**; whether it carries too much is OPEN (F-11) |
| `attachments` | show the referenced things with it, never inlined | **LANDED** |
| `prev` | an opt-in append-only commitment | **LANDED** |
| **edit / supersedes** | show the newest version by **the same author** in place of the old | **named, no field.** FEED §7.5 says *"publish a new entry referencing the old"* and does not say which reference |
| **quote** | show the quoted entry *inside* this one, by reference, never by copy | **OPEN**: F-9, *"expressible two ways and assigned neither … picking one is cheap"* |
| **repost** | show someone else's entry in my stream, attributed to them and reposted by me | **absent** from every spec and proposal |
| **reaction** | **count it**, don't render it as a post | **absent**; counting is RESEARCH (`INTERACTION-LANDSCAPE` §5.2) |

### §1.4 Machinery: what is not content

| Machinery | What it adds | Status |
|---|---|---|
| **the conversation** | a roster, expected delivery, membership-gated reading, completeness | DRAFTED (CHAT); rulings C1–C3 not folded |
| **the community** | a group peer that curates a stream over an ownerless topic | RESEARCH (`SECOND-FALSIFICATION` §3.2) |
| **the walk / reverse index** | who replied to this, who posted under this topic | DRAFTED (`PROPOSAL-THE-PUBLISHED-WALK`, `-THE-COORDINATE-AND-WALK-DISCOVERY`) |
| **live signals** | typing, presence, *raise hand*, call state: sent while connected, never stored | named in CHAT §11 as deferred tiers |
| **moderation** | exclusion, never removal: what I fetch, render and republish | LANDED as a principle (FEED §9.1); published block lists are RESEARCH |

---

## §2 Feed versus site: the difference, stated once

**Same atoms and the same substrate.** `ROADMAP-SOCIAL-TIER-CLOSEOUT` §0d puts it as *"A site and a feed differ
only in the author surface,"* and that is true of the substrate. **The difference a consumer acts on is how it is
read:**

| | **site** | **feed** |
|---|---|---|
| what is signed | **one root** over a whole subtree (`app/site-root`), a snapshot | **each entry**, separately |
| how you read it | **navigate**: by path, by the curated `nav`; you want *the current version* | **follow**: newest first, from where you left off; you want *what is new* |
| order | name-sorted, plus a curated cover order | authored, by time |
| a page / an entry | `app/site-page`: a text body with directives, *navigable, not published at a time* | `app/feed/entry`: an embed body, published at a time |

**A blog can be built either way, and that is fine.** It is a site if people navigate it and a feed if people follow
it. The two conventions do not compete, because they answer different reader questions. **One divergence is worth
fixing someday**: a site page's body is a text string with directives while an entry's body is an embed node, so a
page cannot be quoted or reposted through the edge family without a wrapper. Not urgent.

---

## §3 What happened to quotes, reposts and reactions

**The research had them.** `KEY-AS-HUB` §4's six shapes were Entry · **Reference** (reply, *quote*,
*repost/announce*, link, mention) · Collection · **Reaction** (like, favourite, upvote) · Relation (follow, block)
· Context.

**They fell out at the narrowing, not by a ruling.**

1. `PUBLIC-SOCIAL-STACK` §4: *"the other two of the six (Reaction, Relation) are thin or already owned elsewhere"*.
   No further work followed.
2. The taxonomy study's product table never tested a reaction or a repost, so neither entered the floor.
3. FEED took the floor. It has **zero** occurrences of *reaction*, *repost* or *boost*, and the register has no row
   for either.
4. Quote alone survived, as an open item with no trigger (F-9).

**One apparent contradiction dissolves on reading.** `PROPOSAL-FOLLOW-THE-PATTERN-*` §3.3 lists *"mute/block/boost"*
as application data with no interoperability requirement. That sentence is about **the reader's own settings**: who I
mute, what I boost in my own ranking. A **published** repost or reaction is something other people read, so it does
need a shared format. Both are true; they describe different things.

**The reduction (RESEARCH → a proposal, §8).** Every one of the four missing edges is **an entry whose defining
content is a typed reference to another entry**:
- **quote** = an entry with a body, plus "show that one inside me";
- **repost** = an entry with no body of its own, plus "this one, by me";
- **reaction** = an entry with a tiny body (an emoji or a vote), plus "count me";
- **edit** = an entry by the same author, plus "show me instead of that one".

**By the taxonomy's own test they are not new entity types.** The consumer behaviour differs by *relation kind*,
not by shape, so **they are one optional typed edge on the entry we already have.** And they cost **no new
discovery mechanism**: a reaction to your post is found exactly the way a reply to it is found (the four routes of
`THE-READERS-LOOP` §3). **A count is a coverage count**, *"12 of the reactions I hold"*, never a global number,
which is the research's ruling on counters (`INTERACTION-LANDSCAPE` §5.2; Discourse's counters in
`SECOND-FALSIFICATION` §3.1).

---

## §4 Chat: the message is an entry, the conversation is machinery

> **Updated 2026-11-11, same day:** the F-5 lean below is withdrawn. The message stays `app/chat/message` and shares
> the atoms; see `SYNTHESIS-THE-FEDERATED-DATA-TIER-ONE-EXCHANGE-LOOP-UNDER-EVERY-PRODUCT-AND-WHERE-IT-WAS-DROPPED` §5.4,
> which also maps this whole family onto the data-exchange layers this document did not use.

**What the research concluded (`L5-TAXONOMY` §5.2; `FALSIFICATION-TEST` §6 against a Matrix room):** *"reuse the
entry as the message atom, and let the chat convention contribute the conversation identity, the roster log and the
delivery model."* A conversation differs from a gathered view in four things a consumer must do:

| | gathered view (feed thread) | conversation |
|---|---|---|
| membership | none | a roster, which evolves |
| delivery | pull | **expected**: its absence is a failure |
| who may read | anyone it is published to | the members |
| completeness | never claimed | **missing a message is a bug** |

**And a fifth, from the real-time side:** chat has **live signals** (typing, presence, read receipts) that
are sent while connected and never stored. The same holds for streams: whatever rides a live connection is between
the two ends.

**Why the message has not been unified yet (F-5, OPEN).** One seat argued no: a message from a `closed`
conversation MUST NOT be republished, and that policy lives on the conversation, which does not travel with the
message. **That argument produced the rule that resolves it** (`SPECIFICATION-FORMAT` §8.9, register SL-28): *a
property governing what a consumer may do with an entity lives on the entity, never on its container.* Put the
disposition on the message and the objection is met **by the rule it produced**. That is the lean the CHAT revision
should carry (§8). **It is not a ruling.** F-5 is recorded as needing both application seats.

**Also unfolded, and owed:**
- **C1** policy semantics and the role names `chat-participant` / `chat-admin`;
- **C2** add-wins membership with explicit `revokes`;
- **C3** canonical genesis encoding.

**Delivery** is INBOX + CONTINUATION with RELAY Mode S as fallback (CHAT §5). It is eventual, never bounded
(register AT-69).

**Private groups** are `EXTENSION-GROUP` + `EXTENSION-ROLE`; encryption is ENCRYPTION §8, best-effort. Every study
agrees this is the hardest part and it comes last: *"the expensive part is not encryption, it is membership."*

---

## §5 The forum: no new type, two named holes

**RESEARCH, held against Discourse and Lemmy (register DM-4, MEASURED):**
- a forum post is an entry with `reply` + `context`;
- a thread is a **gathered view**;
- *"different discovery is not a different type"*.

A thread is a **grow-only set of signed entries**, merged by union: *"you never have a wrong view, only a short
one."* A topic is an **ownerless coordinate**: its hash, carried in `context` (`PROPOSAL-THE-COORDINATE-AND-WALK-DISCOVERY`
§2, DRAFTED).

**A community is a group peer that publishes a curated stream over the topic's union**, moderated K-of-N. Curation
*is* moderation, and readers choose whose curation to read.

**A third hole, found while writing the forum draft: the topic cannot be written down today.** The research
says a topic hash is *"carried in `context`"*, but `context` is a reference, and every landed reference names a peer
(`APP-CONVENTION-REFERENCE` §2.1). **An ownerless topic has no peer, so landed text cannot express *"this post is
about X"*.** The forum draft adds a separate `topics` field of coordinates. That also takes the topic meaning out of
`context`, which is most of FEED F-11.

**The two holes, named in the roadmap (stage 3, "hard") and unchanged:**
1. **navigation**: the reverse index, *coordinate → who posted* (register F-10, F-11);
2. **retention**: how far back anyone keeps a topic, which every forum system ends up pricing.

---

## §6 Blocks, mutes and moderation

- **Landed:** an exclusion is *"the absence of a reference"*. Selection MUST NOT converge; a merged view MUST
  declare its exclusions (FEED §9.1, FEED-R23).
- **A private mute or block** is the reader's own setting (composition ladder step 6). It needs nothing shared.
- **A published block list** is a record other people read (step 4). The research calls it *"ordinary data"*. The
  nearest landed shape is an authored set (`app/feed/collection`) whose members reference the identities excluded.
  **Whether it needs its own marker** (a consumer *applies* a block list rather than *rendering* it, which is a
  behaviour difference by the taxonomy test) **is OPEN.** It is the gap `PUBLIC-SOCIAL-STACK` §9 said *"needs its
  own document"*.

---

## §7 Shared or distinct: the verdict

| | feed | site | forum | chat |
|---|---|---|---|---|
| atoms (§1.1) | ✔ | ✔ | ✔ | ✔ |
| entry as the unit | ✔ | — (its own page) | ✔ | ✔ (lean; F-5) |
| edges (§1.3) | ✔ | — | ✔ | ✔ |
| stream / authored set / gathered view | stream | its own manifest | gathered view | per-author streams, unioned |
| machinery | — | site root | community · walk | conversation · delivery · live signals |

**Shared:** the atoms, the entry, the edges, and the discovery of responses. **Distinct:** the site's navigation
model, the conversation, the community. **What may fold later:** the conversation's genesis and FEED's *"the root
entry is the thread"* are the same idea with a policy attached. Once chat lands they may be one shape, but nothing
here forces it.

**On streams** (the direction recorded for them): a stream-setup extension establishes the connection; beneath it
sit a byte-stream connection and a chunk stream (*"every stream is chunks"*, `SPIKE-LIVE-STREAMS` §2.2); voice and
video are extensions built on top. **Not a priority.** It sits beside this work and does not change it.

---

## §8 The documents this produces, in order

1. **FEED: the response edge** (DRAFT, new). One optional typed edge on `app/feed/entry` covering quote, repost,
   reaction and supersedes. It closes F-9, and it is the one piece every other surface reuses.
2. **CHAT: DRAFT 2** (revision). Fold C1–C3. Align the message with the entry and the reference shape, with the
   disposition on the message (§4's lean, for both seats to answer F-5). Name live signals as non-records. Reuse the
   response edge for edits and reactions. Add the Realization section.
3. **FORUM: DRAFT 1** (new, short). No new type, and one new field (`topics`, §5's third hole). The gathered thread,
   the community peer, and the two older holes stated as holes, with their owning proposals. A Realization section.

**On the shelf, unchanged, each with its home:** reply package (`EXPLORATION-THE-REPLY-PACKAGE-*`) · published
rankings (`ROADMAP-SOCIAL-TIER-CLOSEOUT` §0c) · attestation labels and endorsements (`INTERACTION-LANDSCAPE`
§2.2a) · the multi-party record, i.e. co-authored posts and mutual follows (FEED F-10) · profile (F-6, ruled in
principle) · content warning (F-7) · retention (F-3).
