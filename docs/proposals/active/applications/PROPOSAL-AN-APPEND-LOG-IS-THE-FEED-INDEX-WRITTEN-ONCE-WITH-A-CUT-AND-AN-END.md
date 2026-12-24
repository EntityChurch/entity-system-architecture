# PROPOSAL — an append log is the feed index, written once, with a cut and an end

**Status:** DRAFT 1 — 2026-11-20. Composed from landed parts and checked against three consumers (§6); a host may
build against it.
**Amendment 2 — 2026-12-14 (§10):** the cut's limits are upper bounds, so a writer may close a page sooner; what a peer may collect (`GUIDE-GC` §9). **Amendment 1 — 2026-12-13 (§9):** a log that holds no page has a head from the moment it opens, `current: 0, oldest: 1`; `pause` is offered only by an instance that names what releases it.
**Target:** `specs/SYSTEM-DATA-EXCHANGE.md` — a new §2.6, *the growth rule for one writer*. No other landed text changes.
**Proposes:** `SYSTEM-DATA-EXCHANGE` §2.6, the append log: its head and page fields (§2) and nine rules (§3.1).
**Rests on:** `SYSTEM-DATA-EXCHANGE` §2.5 (a growing set is a bounded head plus key-addressed pages) ·
`APP-CONVENTION-FEED` §4.2–§4.4 (the head, the page, the rules and the cursor — reused, not restated) ·
`EXTENSION-SUBSCRIPTION` §4.4 (`include_payload`: the changed entity rides the notification) and §5.5–§5.6 (delivery
is at-most-once; a reader reconciles by reading) · core tree `put`.
**Term:** append log — a growing set with one writer, whose pages are each written once, in order, and which ends
**Term:** cut — the moment a writer closes the page it is filling, at a size or a time limit, whichever comes first

---

## 1. The problem, and why it is one problem

Three things in the corpus grow while someone watches them: **a running program's output, a service's log, and one
participant's messages in a conversation.** Each has one writer, each is read while it is still being written, and a
reader of each needs the same four answers — *where does it start, what is new since I last looked, did I miss
anything, and is it finished.*

`SYSTEM-DATA-EXCHANGE` §2.5 already fixes the shape any growing set takes: a bounded head plus key-addressed pages.
`APP-CONVENTION-FEED` §4 already instantiates it, with a head that names the highest and lowest pages in use, pages
that carry their own number, rules that forbid renumbering, and a reader cursor. **What none of them says is how a
set behaves when it has exactly one writer, is never edited, must reach a watcher quickly, and stops.** Left
unstated, each consumer decides for itself, and a watcher written for one cannot read another.

**This proposal adds that once.** It is FEED's index with four differences, each of which a stream needs and a feed
does not.

## 2. The shape — FEED's, reused

An append log lives under one prefix chosen by the specification that uses it (its *instance*). It has a head at the
prefix and pages beneath it:

```cddl
append-log-head = {
  current:    uint,          ; the highest page written — FEED §4.2's field
  ? oldest:   uint,          ; the lowest page still held (default 0) — FEED §4.2's field
  state:      "open" / "ended",
  cut:        { max_bytes: uint, max_ms: uint },
  ? retain:   { max_bytes: uint, overflow: "drop-oldest" / "pause" },
  ? end:      any,           ; the instance's end record, present only when state is "ended"
  updated_at: uint
}

append-log-page = {          ; at {prefix}/{page} — page is a decimal uint
  page:       uint,          ; MUST equal its key — FEED §4.2's rule
  items:      [+ any],       ; in write order; the item type is the instance's
  written_at: uint
}
```

The **type tags are the instance's**, under its own namespace, as FEED's are `app/feed/index-head` and
`app/feed/index-page`. This section fixes fields and behaviour, never a tag.

## 3. The four differences from a feed index

| | a feed index (`APP-CONVENTION-FEED` §4) | an append log |
|---|---|---|
| a page after it is bound | edited in place when an entry is removed | **never rebound** |
| page numbers | any key the publisher chooses to use | **dense from 0** |
| order inside a page | newest first | **write order** |
| the head | names where to read | **also says whether it has ended** |

### 3.1 The rules

1. **[MUST] One writer.** An append log has exactly one writer. Two writers are two logs. *(FEED §2.3.1: one sequence
   is a single-writer commitment, and two writers on it either fork it or coordinate on every write.)*
2. **[MUST] A page is written once.** After its binding a page is never rebound, so a notification of the binding is
   the page's whole content, and with `include_payload` a watcher has it in one delivery.
3. **[MUST] Pages are numbered 0, 1, 2 … with no gaps, and page `n + 1` is not bound before page `n`.** A watcher
   that receives page 7 after page 5 knows page 6 exists and fetches it by key. **Density is what makes an
   at-most-once delivery recoverable**: without it a missed page is indistinguishable from one never written.
4. **[MUST] The cut.** A writer closes the page it is filling when its items reach `cut.max_bytes`, or when
   `cut.max_ms` has passed since its first item, whichever comes first, and it **MUST NOT** hold an item longer than
   `cut.max_ms`. Both limits are declared on the head, so a reader knows the latency the writer promises. An interval
   with nothing written produces no page.
5. **Order.** Items are totally ordered within a log, by page and then by position in the page. **There is no order
   across logs**, and this section does not invent one (FEED §4.5, the conversation convention's ordering floor).
6. **[MUST] The end.** A writer ends a log with one head write, after the last page is bound: `state: "ended"`,
   `current` naming that page, and the instance's `end` record. Nothing is written under the prefix afterwards. A
   reader holding every page from `oldest` to `current` of an ended log holds all of it that was retained.
7. **[MUST NOT] Silence is not an end.** A reader **MUST NOT** conclude a log has ended because nothing arrives. A
   writer that stops without ending — its host restarted, its peer is unreachable — leaves the log `open`, and what a
   reader may then assert is the instance's to say.
8. **Retention.** A writer **MAY** raise `oldest`, dropping pages from the low end, and **MUST NOT** remove a page at
   or above `oldest` or renumber any page (FEED §4.3 rule 3). When the head declares `retain`, the writer keeps at most
   `max_bytes` of pages and, at that bound, either raises `oldest` (`drop-oldest`) or stops producing until a reader
   or the instance releases it (`pause`). **Which one is the instance's choice, and it is declared so a reader knows
   whether it can miss anything.**
9. **The reader.** On a notification of page `k` while holding pages up to `j < k − 1`, a reader fetches `j + 1` to
   `k − 1` by key. On reconnecting it reads the head and fetches from its cursor to `current`. Its cursor is FEED
   §4.4's, local reader state, never published. **The head is authoritative for `state`, `oldest`, `cut` and `end`;
   the pages are authoritative for content.**

## 4. What this does not do

- **A live, transport-level stream.** Bytes carried between two running peers over a connection they hold are a
  separate track; an append log is what is stored. A later transport may carry the same pages faster without changing
  this shape.
- **Order across writers.** A merged view of several logs is a presentation choice.
- **Many writers.** Two devices of one person writing one conversation are two logs.

## 5. The ladder

| step | what it rests on |
|---|---|
| an extension operation | none needed: pages and the head are ordinary tree bindings |
| a composition a spec describes | a watcher is a subscription on the prefix with `include_payload` (`EXTENSION-SUBSCRIPTION` §4.4) plus a keyed read for a missed page (§5.5) |
| a missing binding | **this one**: the single-writer, write-once behaviour of §2.5's shape |
| a convention's record | the head and the page of §2, whose tags each instance owns |
| the host↔app contract | how a watcher renders items; the host's |

## 6. The consumers

| instance | items | cut | retain | end record |
|---|---|---|---|---|
| a process's output — `EXTENSION-BRIDGE-PROCESS` DRAFT 1 | byte segments, each naming its channel | short: a terminal needs tens of milliseconds | declared per process: a terminal drops oldest, a build pauses | how the process ended |
| a workload run's log — `host/workload`, WORKLOAD §3.6 and Amendment 13 (§21) | `{bytes}` | the writer's | the writer's; the whole log is the run's `log` at the end | the run's final status: `{state, ? exit_code, ? ended_by, ? log}` |
| one participant's messages — `APP-CONVENTION-CHAT` | references to messages | one message per send | none | none: a conversation does not end for a participant |

**The conversation convention is not changed by this proposal.** Its per-participant log is found by enumerating the
participant's prefix, and its signed head pin names the latest message. Adopting §2 there would add an index of
references under the participant's prefix, with the head pin's `latest` becoming the head's `current`. That is a
change to a shape the convention has locked, so it is that convention's own amendment, triggered when a reader needs
to resume a long conversation without enumerating it.

## 7. Conformance — checks to come

`LOG-1` a page, once bound, is never rebound · `LOG-2` page numbers are dense; a reader given page `k` after `j < k − 1`
recovers the pages between by key · `LOG-3` no item is held longer than the declared `cut.max_ms` · `LOG-4` nothing is
bound under the prefix after `state: "ended"` · `LOG-5` raising `oldest` renumbers nothing and removes nothing above it
· `LOG-6` a reader does not report a log ended that is `open` and silent.

## 8. Review — the seven questions

1. **Rules added and removed.** Nine rules in §3.1, six of them MUST or MUST NOT, all over §2.5's existing shape.
   Nothing removed.
2. **Remove-one.** Rule 2 is what lets a notification carry the whole page; otherwise every watcher re-reads.
   Rule 3 makes an at-most-once delivery recoverable; otherwise pages are lost silently. Rule 4 bounds latency;
   otherwise a writer can buffer a terminal into uselessness and still conform. Rule 6 tells finished from slow, and
   rule 7 keeps a crashed writer from reading as a finished one.
3. **Derivation.** The shape is §2.5's and FEED's; the delivery is the subscription extension's. The four differences
   are what remains, and each answers a property a feed does not have: a feed is edited, a stream is not; a feed is
   read occasionally, a stream is watched; a feed never ends, a process does.
4. **Defect first.** No landed text is wrong. The absence is that three consumers need a single-writer growing set and
   no specification says how one behaves.
5. **The ledger.** About ten normative sentences at the fold.
6. **Reduction verdict.** *Reuse FEED's index; add only what a single, write-once, ending writer requires.*
7. **Band and regime.** Band B: the rules follow from at-most-once delivery and from one writer. The field names are
   FEED's where FEED has one, and new only for `state`, `cut`, `retain` and `end`.

## 9. Amendment 1 — 2026-12-13: a log with no page, and a pause something can release

*From the first two builds of an instance, a process's output (`EXTENSION-BRIDGE-PROCESS` DRAFT 1).*

10. **[MUST] A log has a head from the moment it opens.** Before any page, the head is `current: 0, oldest: 1`. The
    held range `oldest..current` is then empty, and a reader reads it as *no page held*. Binding page 0 sets `oldest`
    to 0. A log that ends with no page ends with the same two values. *An instance gives its readers the log's path
    when it opens the log (a process answers it at start). A reader that finds nothing at that path cannot tell an
    empty log from a wrong path.*

**Rule 8, `pause`, gains one condition `[MUST]`.** An instance offers `pause` only if it names what releases the
writer, whether a reader's operation or the instance's own act. An instance that names nothing offers `drop-oldest`
only. Otherwise a writer at the bound waits for a release that cannot come.

**Realization.** Rule 10 rests on §2's head (`current`, `oldest`) and rule 9 (*the head is authoritative for
`oldest`*). Rule 8's condition rests on rule 8 itself. No landed change.

## 10. Amendment 2 — 2026-12-14: the cut is an upper bound, and what a peer may collect

### 10.1 A writer may close a page sooner `[MAY]`

Rule 4's limits are upper bounds. A writer **MAY** close a page before either is reached, for example when its source
has nothing more to read. A reader relies on nothing more than the two limits: no page is larger than `cut.max_bytes`
and no item waits longer than `cut.max_ms`. Nothing depends on where pages break: a log has one writer (rule 1) and the
pages are authoritative for content (rule 9).

### 10.2 What a peer may collect (`GUIDE-GC` §9)

Retention is the peer's policy. This is what the shape implies, so a peer's GC does not have to derive it.

- **The head** is rebound at each page and at the end. **A head it replaced is referenced by nothing**, so a peer's GC
  may collect it as ordinary unreferenced content (`GUIDE-GC` §3.1–§3.2). Nothing in this shape keeps it.
- **Pages** are bound once (rule 2). A page below `oldest` is no longer held (rule 8).
- **An ended log** is historical. Its instance may remove it whole, **head first**, then its pages, so that a reader
  never finds a head naming a page that is gone. A reader that finds no head treats the log as gone.
- **An open log** is functional state while its writer is writing. An open log whose writer is gone (rule 7) is the
  instance's to say.
- **Cross-peer:** a reader on another peer may hold pages it fetched. Removing them here does not reach it, and nothing
  here requires that it should.
- **Signatures kept after the request:** none.

**Realization.** 10.1 rests on rules 1, 4 and 9. 10.2 rests on rules 2, 6, 7, 8 and 9 and `GUIDE-GC` §3.1–§3.2 and
§9. No landed change.

