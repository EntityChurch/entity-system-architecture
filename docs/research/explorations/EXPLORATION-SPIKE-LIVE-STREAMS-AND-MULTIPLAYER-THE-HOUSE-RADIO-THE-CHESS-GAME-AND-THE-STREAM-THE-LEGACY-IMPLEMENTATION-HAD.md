# EXPLORATION (SPIKE) — live streams and multiplayer: the house radio, the chess game, and the stream the legacy implementation had

**Status:** SPIKE (2026-10-20). Questions, what exists, a hypothesis each, and the smallest prototype that
would test it. **Nothing here is ruled.** The goal is incremental. Each spike stands alone, and none
waits for a general design.

**Rests on:** `EXPLORATION-THE-APP-AS-A-TRANSFERABLE-UNIT-…` §8 (streams: finite vs unbounded, host
port, segmented stream as content) · `PROPOSAL-APP-CONVENTION-APPLICATION` §6 (the reserved `stream`
service) · `PROPOSAL-APP-CONVENTION-CHAT` (per-author logs, a genesis hash as a shared id) ·
`EXTENSION-SIGNALING` (rendezvous by pair / tag / secret / lobby; WebRTC data channels) ·
`EXPLORATION-THE-INTERACTION-LANDSCAPE-…` (turn-based fits; the real-time contended world does not).

---

## §0 The short version

**Three things are missing everywhere, and every scenario below needs at least one:**

1. **a way to ask whether a peer runs a given app, or speaks a given format** — nothing in the protocol
   answers it, and deployed chat code guesses;
2. **a stream from an app to its host** — an app's audio stays inside its frame;
3. **a transport for live media** — WebRTC here is one ordered data channel carrying entity frames, with
   no media tracks.

**And one thing is already present in all of them: connect, chat-shaped shared activity, and pull-based
file transfer work today.** The spikes build on those.

---

## §1 What the legacy implementation had

The earliest Rust implementation had **streams and a real terminal**, and both worked.

- **A stream was an extension of a request, not a separate mechanism.** A request carrying
  `stream: true` either got an ordinary response (the handler cannot stream) or a *stream created* entity
  naming channels with directions (to client, to server, both). It was followed by numbered *data*
  entities per channel, and then a *close* (exit code, reason: completed / cancelled / timeout) or an
  *error*. Many streams were multiplexed on one connection by stream id, and dropping the connection closed
  them all.
- **A stream inherited the capability of the request that opened it.** There was no separate stream
  permission. That is still the right answer: authority is checked once, where the stream is opened.
- **On top of it ran a PTY shell**: spawn a session, stream stdin, stdout and stderr, and resize on a
  side channel. It also carried live process output and `tail -f`.
- **Flow control was deferred** (an ack with a window), and the design was dropped after the fourth core
  revision. A later study proposed modelling a stream as a continuation chain of content-addressed chunks
  instead. That is closer to §2.2 below.

**What carries forward:** the channel model (named, directional), *capability inherited at open*, and the
close reasons. **What does not:** base64 payloads inside entity frames, and streaming as a core message
type. The current core deliberately has exactly two message types. A stream belongs at the transport seam
or in the content model, never in the request envelope.

---

## §2 Spike 1 — the house radio: one source, several receivers

**The scenario.** On one device a radio app plays. On three or four other devices around the house, a small
*receiver* utility app plays the same stream live. The person connects the devices once, and the hosts
handle the rest.

### 2.1 The pieces

| piece | exists? | note |
|---|---|---|
| devices find each other | **yes** — rendezvous plus WebRTC; on one LAN, host candidates suffice | `EXTENSION-SIGNALING` |
| *these are my devices* | **partly** — one identity with several attested device keys is modelled; no host keeps a "my devices" set as a shared record | identity guides; register AT-73 (two devices are two writers) |
| app → host audio out | **no** — the deployed audio engine connects its master output to the frame's speakers and nothing else; **the tap point is that master node** | needs the `stream` service |
| host → host live audio | **no** | §2.2 |
| receiver app | **no** — a few hundred lines on either route | |
| *what is playing now* | **pattern exists** — a small record in the source device's tree, followed by receivers, as chat follows a log | chat proposal §4 |

### 2.2 Two routes for the live audio — one model, two transports

| | **A — segmented, as content** | **B — a live media track** |
|---|---|---|
| how | the source host cuts the app's audio into short encoded segments; each segment is a content blob; a growing index (head + pages) lists them; receivers follow the index and play in order | the source host adds an audio track to the WebRTC connection; receivers play it |
| latency | segment length plus one fetch (≈2–6 s) | ≈100–300 ms |
| one-to-many | **free** — any holder of the segments can serve them | one track per receiver, or a relay that forwards |
| recording | **free** — the segments already held are the recording | separate |
| new mechanism | **none** — content, a growing index, subscription | a media section in signaling: **an extension change in someone else's lane** |
| works through a relay | yes, as content | needs the relay's circuit mode (deferred) |

**A is the model and B is a transport optimization for it.** Every stream is chunks: bytes accumulate with their timestamps and a chunk closes at a time limit or a size limit, whichever comes first. **Build A first.** It needs no new primitive. It gives one-to-many and recording without extra
work, and a few seconds of latency is acceptable for whole-house radio. **B is the answer when the latency
matters** (a call, a duet, a game), and A will have shown where it does.

**Spike 1 also tests the open lead in the app exploration** (§8.4, *a segmented stream is feed-shaped*). If
it works, a peer can broadcast with no stream primitive at all.

### 2.3 The spike

1. a host exposes the `stream` service *output* direction: the app hands its master audio to the host;
2. the host encodes fixed-length segments, stores each as a blob, and appends to an index under its own
   tree;
3. a receiver app on a second device follows the index and plays segments in order;
4. add a third and a fourth receiver; measure what the source serves and what the receivers serve each
   other.

**It answers:** what segment length is tolerable? Does the growth rule's head-plus-pages shape survive a live
edge that grows every few seconds? What should the app → host stream message look like (the input for the
`stream` service)?

---

## §3 Spike 2 — two people, one chess game

**The scenario.** Both people have the chess app. One invites the other, and they play.

### 3.1 The pieces

**Turn-based play needs no live rung** (interaction landscape §2). It reuses the chat proposal's shape
directly:

| chat has | a game would have |
|---|---|
| an immutable genesis whose hash is the conversation id | an immutable game record (app, players, rules version) whose hash is the game id |
| each author's messages in their own tree | each player's moves in their own tree |
| a reader's view = the union of the logs | the board = the moves of both logs, replayed in order |
| subscription for delivery | subscription for the opponent's next move |
| rendezvous by tag (the signaling spec's example tag is literally `chess`) | the same |

**Nothing new except the question nobody can answer today: *does the other peer have this app?*** Asked
naively it is a privacy leak: *"which apps do you have?"* should not be a public question. Two shapes:

- **an invitation names the app and format** (the manifest hash, or a format id the app declares), and the
  invited host answers *can run / can't run* to the inviter only;
- **an app declares the formats it speaks** in its manifest (`speaks: [format ids]`), so a host can
  match an invitation to any installed app that speaks the format, not only the same app.

**Hypothesis: invitation-scoped matching**, with the format declared in the manifest. Nothing is ever
broadcast, and two different chess apps that speak the same move format can play each other.

### 3.2 The spike

1. a move format: one entity per move, `{game, ply, move, ? clock}`;
2. a game record as genesis; each player's moves under their own tree; subscription for the opponent's;
3. an invitation carrying the game record and the format id, delivered the way a chat invitation is;
4. two hosts, two installed chess apps, one game; then one host plays a *different* app that speaks the
   same format.

**It answers:** does chat's shape generalize to a "joint activity" pattern? What does the app → host contract
need for an app to publish moves and receive the opponent's? Is `speaks` a manifest field (app wrapper §10)?

**Real-time multiplayer** — a shared world that changes many times a second — is the live rung, and it is
not in this spike. It comes after the transport of Spike 1 route B exists.

---

## §4 Spike 3 — a terminal into an environment

**The scenario.** A VM app's console, or a shell on another of my machines, in a window on this one.

The legacy design already answers the shape: **a bidirectional stream with named channels (stdin, stdout,
stderr, resize), opened by one authorized request, closed with a reason.** The environment spike (sibling
document) names the console as an environment device.

**Hypothesis:** the same host `stream` service as Spike 1, in both directions, between an environment
driver and a terminal app. Across machines it rides the entity session as an ordered data channel, which
is exactly what the current WebRTC transport already is.

**The spike:** a terminal app attached to one VM's serial console through the host, then to a shell on a
second machine through a peer connection. **It answers:** is the session's ordered channel enough, or does a
terminal need its own flow control (which the legacy design deferred)?

---

## §5 What would become specification, if the spikes hold

| from | what | where |
|---|---|---|
| Spike 1 | the `stream` host service, both directions | the app wrapper's request vocabulary and the web-document profile document |
| Spike 1 | *a stream is a growing set of time-or-size chunks* — the chat shape with one author | the extracted joint-activity pattern (§3.2), with a stream vocabulary on top |
| Spike 1 route B | a media section in signaling | an extension amendment — another lane's |
| Spike 2 | a joint-activity pattern (genesis + per-participant logs) | a generalization of the chat proposal |
| Spike 2 | `speaks` and invitation-scoped matching | the app wrapper |
| all | a person's device set as a shared record | an identity-tier question; route it, do not decide it here |

---

## §6 What this does not establish

- Latencies in §2.2 are typical figures for the two mechanisms, not measurements here.
- Nothing here addresses rights in any stream. The spikes move bytes that one of the person's own devices
  is already playing.
- Whether a person's device set belongs at the identity tier or at L5 is not decided.
