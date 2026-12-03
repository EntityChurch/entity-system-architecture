# PROPOSAL — APP-CONVENTION-FORUM — a forum is entries, a topic nobody owns, and communities that curate

**Status:** DRAFT 1 (2026-11-11)
**Target:** `specs/applications/APP-CONVENTION-FORUM.md` (new), governed by `guides/GUIDE-APPLICATION-DEVELOPMENT.md`.
Companion: `APP-CONVENTION-FEED` §2.3 gains one optional field, `topics` (§2). That field is the only new wire in
this document.
**Rests on:** §8 (the Realization section).
- `APP-CONVENTION-FEED` §2.3 (the entry, `reply`, `context`), §6 (the mirror), §9.1 (selection does not converge)
  and the response-edge draft (`PROPOSAL-APP-CONVENTION-FEED-THE-RESPONSE-EDGE-QUOTE-REPOST-REACTION-AND-EDIT-ARE-ONE-TYPED-REFERENCE`).
- `PROPOSAL-THE-COORDINATE-AND-WALK-DISCOVERY` §2.2 (`name-coord`), §3.1 (the walk path). Both DRAFT.
- `PROPOSAL-THE-PUBLISHED-WALK` §2 (the object). DRAFT.
- `EXTENSION-GROUP` §3, §5, §6.3 · `EXTENSION-ROLE` §2.3, §6 (exclusion).

**Term:** topic coordinate — a `name-coord` (`PROPOSAL-THE-COORDINATE-AND-WALK-DISCOVERY` §2.2) carried on an entry to say *this is about X*, where X has no owner; the landed reference atom always names a peer and cannot carry it
**Term:** community — a group peer that publishes a curated stream of entries it accepts under its topics
**Term:** topics — the entry field carrying topic coordinates (§2)
**Term:** community stream — a community's published index of the entries it accepts (§4)
**Configuration space:** none new. Which topics a person posts under, which communities a reader follows, and which a community accepts are all choices their owners already make.
**Rationale:**
- `SYNTHESIS-THE-L5-SOCIAL-PRIMITIVES-ONE-FLOOR-ONE-MISSING-EDGE-FAMILY-AND-WHERE-CHAT-AND-THE-FORUM-SIT` §5;
- `EXPLORATION-THE-SECOND-FALSIFICATION-THE-WIKI-THE-FORUM-THE-MARKETPLACE-AND-THE-COLLABORATIVE-DOCUMENT` §3, held
  against Discourse and Lemmy (register DM-4, MEASURED);
- `EXPLORATION-THE-L5-CONTENT-TAXONOMY-AND-THE-FLOOR-THAT-STOPS-THE-EXPLOSION` §5.1.

---

## 0. What this document is, and why it is short

**The research's strongest result is that a forum needs no new entity type.** A post is an entry. A comment is an
entry with `reply`. A thread is a gathered view over its root. *"Different discovery is not a different type."* A
forum convention therefore has three jobs:

1. **Say how a post declares its topic** when nobody owns the topic. That is the one wire change (§2).
2. **Say what a community is**, in parts the substrate already has (§4).
3. **Name the two holes** the roadmap already names, navigation and retention, and point at where each is being
   answered (§6). They are not solved here.

---

## 1. The parts, mapped

| forum word | what it is here | home |
|---|---|---|
| post | `app/feed/entry` | FEED §2.3 |
| comment | an entry with `reply {root, parent}` | FEED §2.3 |
| thread | a gathered view over the root (`app/feed/mirror`), merged by union | FEED §6 |
| vote / score | a `reaction` response, counted as a coverage count | the response-edge draft §3.3 |
| quote / crosspost | a `quote` / `repost` response | the response-edge draft §3.1–§3.2 |
| board / subreddit / category | a **topic coordinate** (§2), and optionally a **community** that curates it (§4) | this document |
| moderator | a community's governance: who may add to its curated stream | `EXTENSION-GROUP` §5 |
| ban | the community stops curating that author; ROLE exclusion where the community gates posting | `EXTENSION-ROLE` §6 |
| front page / ranking | a reader's gathered view, or a published ranking someone subscribes to | FEED §9.2 (direction only) |

---

## 2. The topic: the one wire change

**The landed reference atom always names a peer** (`APP-CONVENTION-REFERENCE` §2.1: `pinned-ref` and `live-ref` both
carry `peer`). **So `context` cannot carry a topic nobody owns.** The research's *"a topic is a content hash,
carried in `context`"* (`L5-TAXONOMY` §5.1) is not expressible in landed text. That is the hole.

**The move:** one optional field on the entry, separate from `context`.

```cddl
; added to feed-entry.data (APP-CONVENTION-FEED §2.3)
? topics: [1*8 content-hash]    ; each a name-coord coordinate (PROPOSAL-THE-COORDINATE-AND-WALK-DISCOVERY §2.2)
```

**Why a separate field and not a new reference tag:**
- **It also closes most of FEED F-11.** F-11 asks whether `context` is doing too much (*part of a topic, part of an
  album, part of an event*). Topics move out, so `context` keeps the peer-owned meanings, which are the ones a
  reference can express.
- **A coordinate is not a reference.** It names a subject, not a thing a peer published. A reader does nothing with
  it except **ask peers for their walk at it** (`PROPOSAL-THE-COORDINATE-AND-WALK-DISCOVERY` §3.1). Making it a
  reference variant would put a peer-less arm into every reference site in the corpus.
- **The bound of 8** stops one entry from spamming every topic. The number is a placeholder (O-3).

**What a coordinate does not do** is make *"the same topic"* match: two spellings are two topics, by the
coordinate proposal's own refusal (§2.2). Aliasing is a walk, not a normalization.

---

## 3. The thread

**A thread is the root entry's hash.** Any gathered view of it is a mirror over that root. Views merge by set union:
*"you never have a wrong view, only a short one."* Nothing here changes FEED §6. **Counts in a thread (posts, votes)
are coverage counts:** the view says how many it holds, never how many exist.

---

## 4. The community: a group peer that curates

**A community is an `EXTENSION-GROUP` peer that publishes a stream** (FEED §4) **of entries it accepts under its
topics.** Its moderators are the group's governance (`EXTENSION-GROUP` §5: founder-K-of-N, admin set, all members).

- **Curation is moderation.** The community's stream lists what it accepts and omits what it does not. **It cannot
  remove anyone's entry from anywhere**, because nobody can (FEED §7.5). It can only stop listing it.
- **The union is underneath the community, not replaced by it.** Every entry posted under a topic still exists in
  its author's namespace, and anyone may gather the topic unfiltered. **Readers choose whose curation to read, and
  that choice is the reader's moderation policy** (FEED §9.1). Two communities over one topic compete, and neither
  wins by protocol.
- **Gated posting is optional.** A community that wants *members only* lists only members' entries. Where the gate
  must hold at write time rather than curation time, that is `PROPOSAL-MEMBERSHIP-CONDITIONED-GRANTS` (DRAFT), and
  not this document.

**A community's stream is an index, not a collection:** it is unbounded and newest first, so FEED §4 is the shape.

---

## 5. What a host must do — the floor

- **Posting:** publish an entry in your own namespace, with `topics` and optionally `reply`.
- **Reading a topic:** gather from whoever you can reach (FEED §6, mirrors, the walk in §6), and show the union. Or
  read a community's stream.
- **Showing counts:** as coverage counts.
- **No host-side moderation is implied by this convention.** What a host hides from its own user is step 6, the
  host's choice.

---

## 6. The two holes, named and owned elsewhere

1. **Navigation: *who has posted under this topic?*** That is the reverse index, *coordinate → who*. Its object is
   `PROPOSAL-THE-PUBLISHED-WALK`; its address is `PROPOSAL-THE-COORDINATE-AND-WALK-DISCOVERY` §3.1
   (`/{walker}/system/walk/{hex(coordinate)}`). Both are DRAFT. **A community's stream is one answer today**: if you
   know the community, you can read the topic. A reader with only the coordinate asks the peers it can already
   reach. **This convention depends on those two drafts and does not restate them.**
2. **Retention: how far back anyone keeps a topic.** FEED F-3. Every forum system ends up pricing it. No answer here.

---

## 7. Open items

- **O-1 Does `topics` belong in FEED or here?** It is a field on FEED's entry, so it folds into FEED. This
  document carries it until the forum is built by two seats.
- **O-2 Does a community need a marker record** (*this peer is a community for topics T*), or is its stream enough?
  **Lean: its stream is enough**, with a `context` on the stream's head naming the topics. Decide when someone
  builds a community directory.
- **O-3 The bound on `topics`.** 8 is a placeholder; Lemmy allows one community per post, and hashtag systems
  allow many.
- **O-4 Ranking.** A published ranking is a subscribable artifact (`ROADMAP-SOCIAL-TIER-CLOSEOUT` §0c), and FEED §9.2
  records only the direction. Not specified here.

---

## 8. Realization — what each rule rests on

| rule | rests on |
|---|---|
| posting, commenting, voting | core tree `put` (`ENTITY-CORE-PROTOCOL` §6.2) · `system/signature` `keep` (FEED §1.1) |
| reading a thread | core tree `get` at each author's peer · a mirror (FEED §6) · `system/subscription:subscribe` (§3.1) for a live thread |
| reading a topic | a walk at the coordinate (`PROPOSAL-THE-COORDINATE-AND-WALK-DISCOVERY` §3.1, DRAFT): core tree `get` at `/{walker}/system/walk/{hex(coordinate)}` · or a community's stream: core tree `get` (FEED §4) |
| a community's moderators | `system/group` `add_member` / `remove_member` / `change_role` (`EXTENSION-GROUP` §6.3) |
| a community gating posts | `system/role` `exclude` (`EXTENSION-ROLE` §4.1) where posting is grant-gated |
| an aggregator's search | `EXTENSION-QUERY` `find` (§5.1) |
| ⚠ keeping a topic or thread current *(owed: replaces "gather from whoever you can reach" in §5)* | the topic is `ownerless`, each author stream and each walk is `owned` (the walk recursion, §15.3); acquired through the data-exchange entry point — `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` §6.0 (the one entry point), §6.5 (the authority class) · the community stream grows with participation, so `SYSTEM-DATA-EXCHANGE` §2.5 applies (`DX-R17`) |
