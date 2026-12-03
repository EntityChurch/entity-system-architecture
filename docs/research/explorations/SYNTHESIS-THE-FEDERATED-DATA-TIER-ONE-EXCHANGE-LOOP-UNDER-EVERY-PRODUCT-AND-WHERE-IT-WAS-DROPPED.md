# SYNTHESIS — the federated data tier: one exchange loop under every product, and where it was dropped

**Status:** Synthesis (design record). Not a proposal, not normative. **Date:** 2026-11-11.
**What this is.** The map of the **second family** of the application tier: the data that peers publish, follow,
republish and gather (feeds, sites, collections, forums, chat), plus the clusters that ride the same machinery
(repositories and builds, the content network, discovery). It is the counterpart of
`PROPOSAL-GUIDE-APPLICATION-COMPOSITION`, which maps the first family (the person's files and apps) and says in its
own §0 that the two families share one substrate.
**Question.** Is the federated data model right? Is the stack one layered system, or a grab bag of extensions? And
what fell out between the research and the drafts?
**Method.** No new design. Everything is read from the corpus, with each conclusion's status:

| status word | means |
|---|---|
| **LANDED** | in a spec under `specs/` |
| **DRAFTED** | in an active proposal |
| **RESEARCH** | concluded in an exploration or a register row; in no spec or proposal |
| **OPEN** | named and not answered, and some of it can only be answered by people running it |

**Read for this:**
- `SYSTEM-DATA-EXCHANGE` 0.3;
- `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`, revision 5:
  §5.1, §5.3, §6.0–§6.7, §15, §16;
- `SYNTHESIS-THE-L5-SOCIAL-PRIMITIVES-ONE-FLOOR-ONE-MISSING-EDGE-FAMILY-AND-WHERE-CHAT-AND-THE-FORUM-SIT`, and the
  three drafts it produced (response edge, CHAT DRAFT 2, FORUM DRAFT 1);
- `APP-CONVENTION-FEED` §1.3, §2, §5, §6, §7, §9.1;
- `PROPOSAL-GUIDE-APPLICATION-COMPOSITION`, `PROPOSAL-APP-CONVENTION-FILES`;
- `SYSTEM-ARCHITECTURE` §2, §13.5a, §13.5b;
- the repo and build spikes, the content-lookup arc and the discovery arc (each named in its section);
- the design register's AT, DM, F, LK and SC rows.

---

## §0 The answer, first

1. **The model is right, and its spine is already written. The drafts stopped using it.** The data-exchange
   proposal specifies one loop for *keeping a copy of someone else's data current*, in five layers, with one entry
   point and one property, **closure**: whatever a peer gathers, it may publish as the same kind of object, so an
   aggregator can be aggregated. Only closure has landed (`SYSTEM-DATA-EXCHANGE` 0.3). The other layers (subject,
   source, witness, position and intent), the authority axis and the entry point are **settled and buildable**
   (§16.3 of the proposal), and **unfolded**. None of the three social drafts written today cites them, and neither
   does the files map. That is the loss (§2).
2. **The distributed, converging forum is the model's own worked case.** The data-exchange proposal traces a forum
   thread end to end (§15.3), and the recursion it finds is the federation property. A topic is `ownerless`; each
   author's posts are `owned`; whoever gathers publishes a walk, and that walk is `owned` by its gatherer. Whatever
   you gather, you can serve, and whoever reads you can serve it again (§3).
3. **Delete and edit are already right, and they are why there is no mandatory hash chain.** You control what your
   tree says now; you cannot recall what someone else holds; anyone holding your signed entry can still show it,
   attributed to you. `APP-CONVENTION-FEED` §2.3.1 and §7 (LANDED) say exactly this (§4).
4. **It is not a stack and not a grab bag. It is rings.** The core extensions are flat because they are orthogonal.
   The outer ring has exactly **two real families: connectivity and data**, and everything a product does crosses
   one of them. Products are **vocabularies over the data family plus their own machinery**, and they do not have to
   share a type to share the family (§6). **The federated data exchange is not an application convention.** It sits
   at the system tier, as `SYSTEM-DATA-EXCHANGE`'s header already says, so calling all of it "L5" is the misnomer
   suspected (§6.2).
5. **Chat stays its own convention.** It shares the atoms (signed entity, reference, embed, response edge) and the
   data loop. It does not have to be a feed entry. CHAT DRAFT 2's lean toward unifying is **withdrawn**, for the reason
   in §5.4.
6. **Collections were ruled, not lost.** A collection is part of FEED (`app/feed/collection`, LANDED), the second of
   three answers to *who assembled this list, and what does it claim?*. It was deferred because nothing produces media
   entries yet (register AT-129) (§5.2).
7. **Repositories and builds ride the same family, and almost nothing about them is designed** (§7). **The content
   network** is landed at the transfer layer, and its holes are the files map's holes (§8). **Discovery** has a
   concluded shape: forward traversal is free, a published walk handles the reverse, registries handle the cold start,
   and global search is not offered. The open questions here need deployments rather than more analysis (§9).
8. **Triage.** Nothing in this family blocks the file hub or the apps except one thing. **The file hub's sync road
   is a data-exchange subject and does not say so**: one person's two devices make a `shared` subject, and the
   proposal names the defect that omitting this produces (§2.3, §10).

---

## §1 What a person does — the scenarios that must work

Each scenario is done only when **two independent hosts run it against each other**. The *rests on* column follows
`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0's ladder. **DX** means the data-exchange proposal.

| # | the person | rests on | status | not yet specified |
|---|---|---|---|---|
| **P1** | starts a topic, *chess*, that nobody owns, and posts under it | a `name-coord` coordinate (`PROPOSAL-THE-COORDINATE-AND-WALK-DISCOVERY` §2.2) · the entry's `topics` field (FORUM §2) · core tree `put`, `system/signature` · DX §6.5 `ownerless` | DRAFTED | aliasing two spellings of one topic is a walk, not a rule (by design) |
| **P2** | meets a new peer and grants them *you may read my forum posts* | `EXTENSION-DISCOVERY` §2 (candidate → decision → grant) · core capabilities V7 §6.2 · `APP-CONVENTION-SHARE` (titled grant) · `GUIDE-CAPABILITIES` §4a | LANDED (parts) | no named "read my social subtree" grant: it is expressible as a prefix grant, and nothing tells two hosts to fill it the same way |
| **P3** | reconnects and asks *what's new?* | **DX §6.0 entry point** (`current` / `updated` / `unavailable`) over DX §6.3 witness (the signed root) and §6.4 position · today: `EXTENSION-SUBSCRIPTION` §5.5 gap detection + reading FEED §4's index down from its head to the held position | entry point DRAFTED; parts LANDED | `SDK-DATA-EXCHANGE`, the one operation, is unwritten |
| **P4** | sees their reply, and their new forum | entries in their own namespace · forward traversal: every entry carries its outbound edges (DX §15.3 step 1) · a community is an `EXTENSION-GROUP` peer publishing a stream (FORUM §4) | LANDED + DRAFTED | — |
| **P5** | replies, and hosts the post they replied to so their own followers can read it | `SYSTEM-DATA-EXCHANGE` §2.3 (republish original bytes, carry the author's signature, attribute to the author) · `EXPLORATION-THE-REPLY-PACKAGE-*` §1 (reply + mirror of the cited entry + locator) | republish LANDED; reply package RESEARCH | the reply package as a convention rule |
| **P6** | edits an old post; deletes another | FEED §7.5 (edit = a new entry referencing the old; removal is unpublication) · response edge §3.4 `edit` | LANDED + DRAFTED | — |
| **P7** | quotes, reposts, reacts | response-edge draft §3; counts are coverage counts | DRAFTED | O-1: does repost merge into quote? |
| **P8** | an aggregator crawls every chess post it can find; the person browses it, or re-hosts it | DX §5.1 (gathering is an act, not a tier) · closure `gathered → gathered` (`SYSTEM-DATA-EXCHANGE` §1.1, `DX-C3`) · `PROPOSAL-THE-PUBLISHED-WALK` · `EXTENSION-QUERY` `find` | closure LANDED; walk DRAFTED | **what a walk contains** (raw participants, digests, condensed search): register F-26, "the honest gap" |
| **P9** | blocks someone; subscribes to someone else's block list | FEED §9.1 (exclusion, never removal; selection does not converge) | private block LANDED | a published block list's marker (L5 synthesis §6) |
| **P10** | keeps a chat with three people | CHAT DRAFT 2: genesis, roster, delivery via INBOX + CONTINUATION + RELAY Mode S, per-message `disposition` · DX §6.7 (eventual, not bounded) | DRAFTED | the conversation as a DX subject (§5.4) |
| **P11** | publishes a site; a reader navigates it | `APP-CONVENTION-SEMANTIC-CONTENT-SITE` (one signed root over a subtree) · `EXTENSION-TREE` §3.3a | LANDED | — |
| **P12** | clones and forks a repository from a peer; builds it; checks a second builder got the same bytes | `EXTENSION-REVISION` §10.1 (git mapping) · `EXTENSION-ATTESTATION` (build provenance) · `EXTENSION-SUBSTITUTE` (the cache) | parts LANDED | repo record, recipe entity, environment type, git bridge (§7) |
| **P13** | fetches a large file a dozen peers hold | `EXTENSION-CONTENT` §2, §6.2, §7 · `EXTENSION-SUBSTITUTE` | LANDED (transfer) | batch presence, ranged reads, a prefix fingerprint operation (§8) |
| **P14** | finds a peer, a topic or a community they have never met | forward traversal · published walk · `EXTENSION-REGISTRY` (cold start) · shareable reference | mixed | which of these a network actually uses at scale (§9) |

---

## §2 The spine — data exchange, and where it was dropped

### 2.1 What it says, in one table (DRAFTED, settled)

The proposal's design rule is **make absence attributable**: each layer earns its place by naming an absence that
would otherwise look like its opposite.

| layer | what it is | without it, these look the same |
|---|---|---|
| **subject** | the source-independent name of the thing kept current, its kind, and its **authority class** | *nothing changed* and *everything changed* |
| **source** | an ordered, plural set of places that may answer: the author's live peer, the author's published origin, **any peer republishing the author's walk** | *could not ask*, *asked and nothing there*, *refused* (eight outcomes, §6.2.1) |
| **witness** | what compares equal if and only if the subject is unchanged | **authentic and stale**, and **authentic and current** |
| **position** | how far *this reader* has read *this subject*; droppable | *I stopped following* and *I have not read it lately* |
| **intent** | the follow, as a durable record, plus a loop that reconciles to it | declared, and merely attempted |
| *seam:* **lowering** | what an arriving change means to the application; the convention's job | *not offered*, *declined*, *broken* |

**The authority axis**, declared and never inferred (§6.5):

| | owned | shared | ownerless |
|---|---|---|---|
| writers | one | many, each over its own edits | many, none authoritative |
| two readers must converge | yes | yes, by a **declared** reconciliation rule | **no: their differing is the design** |
| examples | an author's stream, a published walk, a game board | **one person's folder across two devices**, a wiki article | a forum topic |

**The entry point** (§6.0) is one operation: subject + intent in, `current` / `updated` / `unavailable` out, with
`truncated` and `disagreement` qualifiers. A consumer **MUST NOT** read a source directly for a subject it acquires,
and **holding a copy is never a reason not to ask**.

**The guarantee is eventual, not bounded** (§6.7). A convention that needs a latency bound states it itself.

### 2.2 The cycle is the federation

Publish → propagate → consume → gather → publish. **The same peer does every step, on the same rails.**
*Publisher*, *consumer*, *gatherer* and *tracker* are acts, not tiers. No act is required, none is privileged, and
none has its own output type (§5.1). Dedicated always-on operators are a legitimate deployment shape. They are not
part of the mechanism.

Put plainly: **peers read registries and aggregators, follow, connect to new
peers, build their own copy of the shared data, and become carriers of it**. As you browse you may cache; as you
cache you may serve; nobody has to hold the whole thing, and someone who wants to hold all of one topic can. The
closure property is what makes "someone who holds all of one topic" a peer like any other rather than a platform.

### 2.3 Where it was dropped

| document | cites the data-exchange layers? | what it does instead |
|---|---|---|
| CHAT DRAFT 2 | **no** | its own catch-up: `.list` + subscribe per participant, a head pin as "sync anchor" (§4) |
| FORUM DRAFT 1 | **no** | FEED mirrors and the walk drafts; calls the topic "nobody owns" without the word `ownerless` |
| response-edge DRAFT 1 | **no** | finds responses by subscription, mirrors and `find` |
| the L5 social synthesis | only `SYSTEM-DATA-EXCHANGE` §2.2 and §2.5 | — |
| `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` (the files map) | **no** | the sync road is `REVISION` `pull` + subscription + inbox + continuation |
| `PROPOSAL-APP-CONVENTION-FILES` | **no** | — |
| the repo, build and supply-chain explorations | **no** | mirrors and caches argued from dedup and SUBSTITUTE |

**The proposal's own layer map (§15.5) says what a convention should be: *"the vocabulary only: type tags, field
names, lowering. They register against the mechanism instead of containing it."*** Every draft above contains a
piece of the mechanism instead. This is how a host comes to build sync three times.

**The case that matters this week is the files row.** DX §6.5.2 rules that **two devices under one identity are two
writers, so the subject is `shared`** and must declare its reconciliation rule. The rule is part of the subject, not
the reader, and a reader that cannot obtain it holds only the colliding change and reports it as `declined`. The
proposal records a real instance of the failure: a per-folder rule stored *per peer*, so two peers declared different
rules for one folder and **never converged, with nothing noticing**. The files map's S2 and S6 (keep a folder the
same; both edits survive) are this case, and the map cites neither the rule nor the defect.

### 2.4 Why it was not folded

**No blocker is recorded.** The proposal's §16.3 lists what is settled and buildable, and its four open questions
are marked *not blocking anyone*. What is open is **placement**: whether the mechanism is an extension handler or an
SDK composition pattern. That was left open deliberately on 2026-09-14 (*build it, then see whether anything
extracts to the core tier*; ledger TR-9). **Placement being open is a reason not to fold the extension half. It is not
a reason for a convention to omit the layers**, because a convention's realization names the operations it rests on
whichever document ends up owning them.

---

## §3 The forum as a converging distributed database

**This is DX §15.3 plus FORUM DRAFT 1, and the two fit.**

```
acquire(topic "chess")                       subject: ownerless — readers differ, by design
  └─ acquire(participant set)                subject: owned by whoever published that walk
       └─ union across every walk I can read
  └─ for each participant: acquire(stream)   subject: owned by that author
  └─ merge, order, render                    lowering: the forum convention's
```

- **The recursion terminates** because a published walk is always `owned` by its publisher (DX §15.3, delta D17).
- **"You never have a wrong view, only a short one."** A thread is a grow-only set of signed entries merged by union
  (register DM-4, MEASURED against Discourse and Lemmy).
- **A community is a group peer that curates.** Curation is moderation; it can stop listing an entry and can never
  remove one. Two communities over one topic compete and neither wins by protocol (FORUM §4).
- **An aggregator is a walker publishing at its highest setting.** A search provider is the same object and is not
  structurally privileged (register F-20).
- **Counts are coverage counts:** "I hold 40 replies", never "there are 40" (DX-R14 forbids a completeness field).

**What the forum draft owes the spine** (an amendment, not a rewrite):

1. name the topic's authority class `ownerless`, and each author stream and walk `owned`;
2. cite `SYSTEM-DATA-EXCHANGE` §2.5 for the community stream, which grows with participation, and state which side
   of the growth test it falls on (DX-R17 requires it);
3. replace "gather from whoever you can reach" with the entry point and its three source legs.

---

## §4 Delete, edit, and why there is no mandatory chain (LANDED)

- **There is no delete.** Removing an entry from your tree leaves the tree byte-identical to one that never held it:
  no tombstone, no gap, no marker (FEED §7.3).
- **You control your presentation; you cannot forge your past.** Your signed-root chain is append-only; what the
  current root contains is yours to change freely (FEED §7.4).
- **Edit** is a new entry referencing the old one, by the same author; a reader shows the newest it holds (FEED §7.5;
  the response edge's `edit` kind gives it the reference §7.5 never named).
- **Nobody's held copy is affected.** Removal is unpublication, not erasure. There is no global takedown (FEED-R21).
  A "please forget" marker would be a promise the architecture cannot keep.
- **`prev` is opt-in** (FEED §2.3.1). A mandatory chain turns one local edit into republishing everything since, and
  it forces a deletion mechanism. The convergent-designs study checked this against SSB, which paid for a mandatory
  chain, and Willow, which declined one.

**This does not conflict with republication.** Disposition (`SYSTEM-DATA-EXCHANGE` §1.4) governs whether an object
*may* be republished at all. Nothing obliges a republisher to drop an entry its author later unbound. *Once it is out,
it is out*, and the signature still says who wrote it.

---

## §5 The products, and what each adds

### 5.1 One floor of atoms (LANDED)

The signed entity in its author's namespace · the reference (`pinned` / `live`) · the embed node · head + key-addressed
pages. Every product below is written in these.

### 5.2 Feed, collection, site

| | what is signed | how it is read | status |
|---|---|---|---|
| **stream** (feed) | each entry | followed: newest first, from where you left off | LANDED |
| **collection** | each entry, plus a bounded list the author orders | as given: *"a collection re-sorted is a different collection"* | LANDED (FEED §5); unbuilt because nothing produces media entries (AT-129) |
| **gathered view** | each entry, by its author; the view by its gatherer | union, claims nothing | LANDED (FEED §6) |
| **site** | one root over a subtree | navigated: you want the current version | LANDED |

**Collections are a top-level thing in the sense that matters**: there are exactly three answers to *who assembled
this list and what does it claim?* (the author, unbounded; the author, bounded and complete; a reader, claiming
nothing), and a collection is one of them. **They are not a separate convention**, and the register ruled the
nesting question away: three indexes over one set of atoms, no hierarchy (AT-129). The open items are the order field
(F-8) and whether `context` carries too much (F-11, mostly closed by FORUM's `topics`).

### 5.3 The forum

§3. No new type; one new field (`topics`).

### 5.4 Chat — its own convention

**The direction recorded today: chat is its own thing.** That holds by the corpus's own test:

- **Necessity, not consistency** (`AP-24`). Unifying the message with the entry would be justified only if something
  *fails* while they are separate. Nothing does. CHAT DRAFT 2 already gives its message the same fields as an entry,
  so the two can share a reader by choice.
- **The containers really differ.** A feed is an author's chronological stream; the topic is, in a sense, the
  author. A conversation has a roster, expected delivery and members-only reading, and **missing a message is a bug**.
  The research's own summary was *"the message unifies, the container does not"*, and the container is what a person
  experiences.
- **Unifying costs FEED something every feed reader pays:** a `disposition` on every entry, and a mirror that must
  refuse some entries. That is a cost to the common case paid for the sake of the rarer one.
- **Convergence later stays possible.** If two hosts build both and find the reader code identical, that is the
  evidence that would justify folding the message into the entry. **Recorded as a deferral with its trigger** (per
  `SYSTEM-ARCHITECTURE` §13.5b): *revisit when two hosts ship both chat and feed and report one renderer.*

**What chat does share:** the atoms, the response edge (edits and reactions), `disposition` on the message, and the
data loop. **What it owes the spine:** the conversation is a `shared` subject (many writers, convergence required),
its catch-up is the entry point rather than its own `.list` + subscribe recipe, and its delivery is DX §6.7's
eventual guarantee, which CHAT §5 already matches (register AT-69).

---

## §6 Stack or grab bag

### 6.1 Rings, and two families

`SYSTEM-ARCHITECTURE` §13.5b already answers this, and the answer holds when tested against these products:

```
            ·  applications                       (anyone's)
         ·  application conventions               vocabularies + their own machinery
      ·  the outer families                       CONNECTIVITY · DATA (exchange, location)
   ·  the core extensions                         flat, orthogonal, minimally connected
·  the core protocol
```

- **The core extensions are a grab bag, honestly**, because they are orthogonal. CONTENT, COMPUTE, HISTORY and CLOCK
  depend on nothing but the core. Flat is their correct shape.
- **The outer ring is where the families are real**, and there are two. **Connectivity** is reaching a peer:
  discovery, signaling, network, relay, route. **Data** is getting, keeping, republishing and finding what peers
  publish: data exchange, plus data location (the locator table, walks, the registry as a cold-start index). **Every
  product in §1 crosses both**, and that is the unifying bind: it lives in these two families, not in a shared
  product type.
- **The products are not one thing, and forcing them to be is the over-engineering risk.** Feed, chat, forum, site,
  files, repos and builds each contribute a vocabulary and, where they really differ, machinery: the conversation,
  the community, the site root, the repo record, the build recipe. **They share families and atoms, never a cookie
  cutter.**

### 6.2 L5 is a misnomer, and the fix is a name rather than a new layer

`SYSTEM-ARCHITECTURE` §2's six-layer stack puts *applications* at L5 and **does not draw the outer families at all**:
L2.5 is "system extensions", and the data-exchange family, whose own header says *system composition*, has no row.
So "L5" has been carrying two things: **application conventions** (cross-implementation formats) and **the federated
data machinery** that every convention uses. The second is not L5.

**Do not add another numbered layer.** The radial frame already names the right rings, and the cost of renumbering falls on every
document that cites a layer number. **Recommendation, recorded as a deferral with its reason:** when §2 is next
revised, draw the outer families as their own band between system extensions and the SDK, and call L5 *application
conventions and applications*. That is ours to decide (an organizational choice, Regime II), it is cheap now, and
nothing in this family waits on it.

---

## §7 Repositories, builds and forges (mostly RESEARCH; little designed)

**The model the spikes concluded:**

| thing | what it is | status |
|---|---|---|
| commit, branch, ref | `EXTENSION-REVISION` (entry = commit, snapshot = tree, head = ref, §10.1) | LANDED |
| repository | a REVISION prefix + a small **repo record** (name, default branch, readme, license, source) | RESEARCH (repo spike §1.2) |
| clone, fork | a fetch of the prefix; a new prefix whose first revision names the original | composition of LANDED parts |
| build output | `artifact = build(source_snapshot, environment, recipe)` | RESEARCH |
| build record | a `build-provenance` attestation | DRAFTED (`PROPOSAL-EXTENSION-PACKAGE` §2) |
| build cache | `EXTENSION-SUBSTITUTE` (the Nix-substituter model) | LANDED; peer-to-peer and nix-cache backends named, unbuilt |
| the recipe, as an entity you can ask for | so *"has anyone built this triple?"* has an answer before anyone builds | RESEARCH, new |
| environment | a description (engine, image-as-tree, devices) and an instance | RESEARCH, new: zero occurrences in specs |
| reproducibility | entity-native content needs no build; a COMPUTE build is reproducible by construction; `make` + containers only by hermetic discipline plus a second builder | RESEARCH (register SC-2) |
| git interop | a bridge extension | named, unwritten (`REVISION` §10.2) |

**The lesson from the federated forges is already ours.** Two Radicle CVEs (a graft and a replay) reduce to *a
signature proves who, not where or when; those must be fields*. Absolute, peer-rooted paths make the first
impossible for us; `supersedes` and `predecessor` answer the second (register S-13 to S-15).

**How it rides the families, and this has not been written down anywhere:**

- **A repository is a data-exchange subject.** It is `owned` by one maintainer, or `shared` with a REVISION merge
  strategy as its declared rule, which is exactly DX §15.2's finding D15: *the rule must name a REVISION strategy, not
  a two-value enum*.
- **A mirror of a repository, and a build cache, are republication.** Closure applies: carry the bytes, carry the
  signature, omit but never substitute. The supply-chain explorations argue the same thing from dedup and SUBSTITUTE
  and never cite closure.
- **Issues, reviews and discussion are forum entries** whose `context` or `topics` is the repository. The federated
  forges study already names ForgeFed's vocabulary as *"the map for a forum tier"*. A forge is a repository plus a
  forum, not a third product.
- **Two builders agreeing is two attestations over one artifact hash**, which is the verification ladder applied to
  builds.

**Order, from the spikes:** the environment image-as-tree spike (cheapest) → build twice and compare → clone through
§10.1. `ROADMAP-APPLICATIONS` still lists REPOS as *a named direction with zero design*. This is the cluster this
project would use itself, which makes it the best second consumer of the data family after the file hub.

---

## §8 The content network (LANDED at transfer; holes shared with the files map)

- **Landed:** content-defined chunks, `get` over a list of hashes, `ingest`, transfer, substitution
  (`EXTENSION-CONTENT`, `EXTENSION-SUBSTITUTE`).
- **The converged design, in one line:** *there is no content lookup; there is a set you would serve, a digest of
  it, and a reconciliation loop, after which "who has H" is a local query* (the five-lookups synthesis §0). The served
  set is `serve_scope` (landed); the digest is the trie's subtree hash (landed).
- **A hash is a terminal, never a coordinate you move through.** You reach content through the thing that cited it,
  and the first and usually only holder is the peer the manifest came from.
- **Trust decides where you look; verification decides what you accept.** Only the first is transitive, so a bad hint
  wastes a fetch and is an abuse problem rather than a security one.

**Holes, identical to the files map's §8 item 5:**

- a batch *which of these do you hold* exchange;
- ranged chunk reads (`PROPOSAL-THE-BLOB-CARRIES-ITS-CHUNK-SIZES-*`, DRAFTED);
- **an operation to ask a peer for a prefix fingerprint** (register LK-61), which is also what makes set
  reconciliation, and therefore cheap "what's new?", possible between peers;
- the stranger case: a bare hash with no locator and no peer to reconcile with.

**One fix closes most of three maps.** The prefix-fingerprint operation is the content network's reconciliation, the
data-exchange witness for a prefix, and the files map's sync check.

---

## §9 Discovery and navigation (concluded shape; scale questions OPEN)

| how a person finds | mechanism | status |
|---|---|---|
| what the people they follow touch | **forward traversal**: every entry carries its outbound edges. Free, and most of the work | LANDED (by construction) |
| who else posted at a topic or replied to a post | the **published walk** at a coordinate | DRAFTED |
| a peer they hold a citation for | citations carry locators: *"solved with no registry"* | RESEARCH (F-32, F-33) |
| a name | `EXTENSION-REGISTRY`: the cold-start entry point, never a step on the traversal path. Many registries, no meta-registry: *"routing is in the name, discovery is a published opinion, aggregation is transport"* | LANDED |
| a peer nearby, or by a shared key | `EXTENSION-DISCOVERY` (LAN, rendezvous), always through a person's decision | LANDED |
| anything, by its content | **not offered**, and the corpus says to say so plainly. A search provider is a walker at its largest setting and is not privileged | RESEARCH (F-20, F-24) |

**What only deployment can answer**, and should be left open rather than designed further: which mechanisms a real
network leans on; how large walks get; how far back anyone keeps a topic (retention, FEED F-3, which *"became a
market"* everywhere it was tried); and whether a published locator table is valuable before the second publisher
exists (LK-114: consuming one pays off from the first peer, publishing one only from the second).

**Two leads found while reading, filed rather than fixed:**

- **`GUIDE-NETWORKING-MODEL` §4a.3 and its capability table** still call the peer transport set *DRAFT, not ruled*
  and say `peer_id → reachable` needs a name or a prior relationship. The proposal is implemented and
  `EXTENSION-NETWORK` §6.5.1c specifies the record. The guide is stale at least on rung 1; whether rungs 2 and 3 are
  also covered needs reading.
- **Two proposals still sit in `active/` with their text folded:** the republisher-carries-the-signature proposal
  (into `SYSTEM-DATA-EXCHANGE` 0.3) and the gathered-view proposal (into FEED 0.3 and `SYSTEM-DATA-EXCHANGE` 0.2).

---

## §10 Triage

| | what | why now, or why not | owner |
|---|---|---|---|
| **now** | the files map and FILES draft cite DX §6.5.2: a synced folder across one person's devices is a **`shared`** subject, and its reconciliation rule is the subject's, obtained from the named party | it is the file hub's correctness, and the defect it prevents is recorded | arch, as an amendment to both drafts |
| **next** | the three social drafts carry a short *data-exchange trace* (subject, authority, sources, witness, intent) in their Realization sections, and stop containing their own catch-up | cheap; it stops a host building sync per product | arch |
| **next** | `SDK-DATA-EXCHANGE`: the one entry point, plus the bind-obtained-bytes operation `DX-R8` already requires | the layer a developer touches; ledger BY-4 calls it the sharpest unbuilt item | arch, then the SDK seat |
| **when built** | fold the subject, source, witness, position and intent layers into `SYSTEM-DATA-EXCHANGE`; decide extension versus SDK placement | TR-9: build first, then place | placement left open by decision (TR-9) |
| **when someone builds it** | repo record, recipe, environment; a git bridge | the project's own CI is the natural first consumer | — |
| **leave open** | discovery at scale, retention, walk contents, global search | answered by deployments, not by analysis | — |
| **done today** | chat stays its own convention (§5.4) | the decision was the seats'; it is now a recorded deferral with a trigger | — |

---

## §11 What this does not establish

- **No rule.** Every MUST quoted belongs to the document quoted.
- **Not a placement ruling.** Whether data exchange is an extension, an SDK pattern or both is TR-9's, and it is open.
- **Not completeness of the scenarios.** Fourteen are the ones this family is judged by today.
- **The reading is of documents, not of hosts.** No claim is made here about what any implementation builds.
