# PROPOSAL — a person's device tells another of their peers what to keep, and reads how it is going

**Status:** DRAFT 0 — 2026-11-26; §4 gains K-6 and K-7, 2026-12-07; K-3 gains how each field is known, 2026-12-08; K-6 gains its third subject and K-8 (serving is a grant), 2026-12-08. **The question, stated and walked down the ladder. Not designed, and not for build.**
It is designed when file sync's second increment starts, from the shapes the hosts already run. Until then a peer
with no application is configured locally, which is a first step and not the answer.

**Proposes:** two record types (a keep record and its status), the paths they live at, and the grant set that lets one of a person's devices write the first and read the second at another of their peers, in `APP-CONVENTION-FILES` or a companion convention. DRAFT 0 states the question only.

**Tier:** applications (`specs/applications/`), as a part of `APP-CONVENTION-FILES` or its own convention. Which one is
decided at DRAFT 1.

**Answers:** `APP-CONVENTION-FILES` Amendment 10, A10-8 Q10.

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`

---

## §1 The question

A person works in a browser and wants *"my home peer keeps this folder too."* The home peer has no application. Three
things are needed and nothing specifies them:

1. **Authority:** what lets one of the person's devices set what another of their peers keeps, and nothing more.
2. **The keep record:** one shape for *this peer keeps folder F in step with peers P, and keeps these bytes*, readable
   and writable by any of the person's hosts. Today each host has its own, and none is portable.
3. **Status:** one shape a device reads from another peer to say how a folder is going: in step, behind, which files
   are unavailable and why (F-14's sentences, and A10-1's *too large for this connection*).

**Why it matters:** this is where *easy to understand and configure* is decided. A peer configured only from a shell
on its own machine is a peer the person has to visit.

## §2 What exists — three keep shapes and two status shapes, one per seat

| | keep record | status |
|---|---|---|
| a browser host | a per-app kept-folder record under its own `app/{app-id}/` | a per-folder sync-status record, shown on a card |
| a desktop host | a per-app folder-follow record under its own `app/{app-id}/` | a run record and per-file byte state, on its CLI |
| a kernel's follow | a stored continuation at the follow's inbox | none |

Each is host-private by construction (under the host's own app-id, or the kernel's own inbox), so no other host can
read or write it. **That is the defect in kind:** the record is correct for one host and invisible to every other.

## §3 The ladder, walked (`PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0)

- **Step 1, the core and the extensions:** a record at a path on another peer is written by core tree `put` under a
  core capability grant, and read by tree `get`. A change is observed by `system/subscription` `subscribe`. **So
  writing another peer's keep record, and reading its status, need no new operation.**
- **Step 2, the authority:** the keeping peer issues the person's other devices a grant for `tree` `put` on its keep
  record's path, and `get` on its status path, by core `system/capability` `configure`, exactly as F-12 issues a
  share's grants. **No new authority mechanism.** What is open is only *which path*, so that the grant names nothing
  else.
- **Step 3, the hole:** **the two record shapes and the paths they live at.** That is a convention's job, and nothing
  above it decides them.

**So the design is narrow:** two types, two paths and one grant set, all resting on operations that exist.

## §4 What DRAFT 1 has to decide

| | decision | constraint already ruled |
|---|---|---|
| K-1 | the keep record's path: not under `files/{id}/` (F-14: what may differ per device never travels with the folder), and not under any one host's `app/{app-id}/` | F-14 · GUIDE-PEER-CONCERNS §4.1 |
| K-2 | the keep record's fields: the folder id, its local prefix (A7-2: the keeping peer's own), the peers it keeps in step with and their prefixes, and what bytes it keeps (F-14's choice) | A7-2 · F-14 |
| K-3 | the status record: per folder, and per file only where a file is unavailable, with F-14's reasons and `too_large`. `[12-08]` **Each field says how it is known: declared (this peer wrote it), observed (it happened), or unknowable (it lives in another peer's tree).** Whether another peer still authorizes this one is always unknowable, and no field states it as a fact | F-14 · the deferred proposal's D-5 |
| K-4 | the grant set: `put` on one keep record, `get` on its status, and nothing on the folder itself, which a share's own grants already govern | F-12 · A5-1 |
| K-5 | whether the keeping peer must accept a keep it cannot serve (no grant at the named peer) or refuses it, and how that shows in status | — |
| K-6 `[12-07]` | **a folder's keep record, or any subject's.** One shape (a subject, the sources it is kept from, and the act that withdraws it) would serve a followed feed, an installed app's catalog and a folder alike. A peer reconciling every one of a person's declarations would then read one record type, not one per convention | data exchange §6.6: intent is a durable declaration with a withdrawal act. `[12-08]` **Three subjects already want it: a folder, an installed app's catalog, and a conversation.** A conversation's genesis is the subject and a member's own share is another act, so neither can be the keep (data exchange §20-6) |
| K-7 `[12-07]` | **how a device chooses which peer to tell.** Where a peer can be reached is its signed transport set. What its host is (storage free, idiom) is `host/platform/`, read under a grant. Neither holds **that a peer will carry background work for the person**. That is a declaration with an undo, not a platform fact, so it belongs beside the keep record, readable only under the person's grant. It never restates the transport set or the host facts | `EXTENSION-NETWORK` §6.5.1c · `PROPOSAL-SYSTEM-DEVICE` Am. 2 and §5 (coarse by default, gated by path) · `PROPOSAL-APP-CONVENTION-CHAT` §7a (why an activity fact is not published) |
| K-8 `[12-08]` | **serving is not a field of the keep.** *I serve this to this audience* is a grant on the namespace the copy is bound in, withdrawn by revoking it; a keep with no grant is a private copy. So a seed is a keep plus a grant, each withdrawn without the other | data exchange §20-6 · `EXTENSION-CONTENT` §6.4.2–§6.4.3 |

## §5 What a check set will drive (requirements, sketched)

A device writes a keep record at a second peer that has no application; that peer then keeps the folder in step with a
third peer, records and bytes; the first device reads the second's status and sees the folder in step. A device
without the grant is refused, and the folder is unchanged.
