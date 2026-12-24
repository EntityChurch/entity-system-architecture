# PROPOSAL — `EXTENSION-NETWORK` §6.6: `minted_capability` names the latest handshake token, and a withdrawal reads the issuance records

**Status:** **IMPLEMENTED — folded at `EXTENSION-NETWORK` 1.24 (2026-12-08; §6), with Amendment 1.** Was: DRAFT 1 — 2026-12-07. **For build, with the core proposal it follows.** Correction. It folds with
`entity-core-protocol` `PROPOSAL-POST-0.8.4-F-A-MINT-REVOKES-NOTHING-AND-A-WITHDRAWAL-REVOKES-EVERY-ROOT-ISSUED-TO-THE-IDENTITY`,
and not before it. **Amendment 1 — 2026-12-07 (§5): the withdrawal sentence points at core §6.2 rather than restating it.**
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-NETWORK` `1.23`, §6.6 (*Field semantics*: `minted_capability`; *Lifecycle*: *Grants change*).
**Rests on:** core `-F` F1 (*a mint revokes nothing*, `ENTITY-CORE-PROTOCOL` §4.2) and F3 (a withdrawal names every
root issued to the identity from the issuance records, §6.2 *Withdrawal reaches live connections*) · §5.1 there
(every root recorded at mint).
**State:** no new type, field or wire shape. One sentence corrected, one added. No rule of this extension's changes.
**Term:** none new.

---

## §1 The defect

§6.6 says of `minted_capability`: *"**A fresh mint revokes the token it replaces** (`ENTITY-CORE-PROTOCOL.md` §4.2,
0.8.3.38), so when this field is overwritten the token it named is already revoked, and this one field names every live
handshake token this peer delivered to the remote."* Core `-F` withdraws the core rule that sentence restates. After it
folds, a fresh mint revokes nothing, the token the field named before it was overwritten is still live, and the field
names one of the remote's live tokens. **An implementation that withdraws a peer by revoking what `minted_capability`
names misses the rest.**

*Grants change → mint fresh + overwrite in place* reads, beside it, as though overwriting retires the old token.

## §2 The edits

**§6.6 `minted_capability`.** Replace *"**A fresh mint revokes the token it replaces** (`ENTITY-CORE-PROTOCOL.md` §4.2,
0.8.3.38), so when this field is overwritten the token it named is already revoked, and this one field names every live
handshake token this peer delivered to the remote."* with:

> **It names the latest handshake token this peer delivered to the remote, not every live one.** A mint revokes nothing
> (`ENTITY-CORE-PROTOCOL.md` §4.2), so a token this field no longer names can still be live. A withdrawal names the
> remote's roots from the issuance records (`ENTITY-CORE-PROTOCOL.md` §6.2 *Withdrawal reaches live connections*,
> §5.1), never from this field.

**§6.6 *Lifecycle*, *Grants change → mint fresh + overwrite in place*.** Append:

> Overwriting ends nothing: the token the field named stays live until it expires or is revoked
> (`ENTITY-CORE-PROTOCOL.md` §4.2).

**Changelog**, at the fold, the next version: *§6.6 — `minted_capability` names the latest handshake token, not every
live one; a withdrawal reads the issuance records (`ENTITY-CORE-PROTOCOL.md` §4.2, §6.2). Core floor: the version that
folds `-F`.* The header's `Depends` moves to that core version.

## §3 Read, and unchanged

| home | why it stands |
|---|---|
| §6.6 `minted_capability`, *"recorded for revocation and for reuse"* and the reuse conditions | reuse is unchanged; *for revocation* still holds for the token it names |
| §6.6 *"It is an index beside the issuance record, not the record"* | unchanged, and now also the reason a withdrawal does not read it |
| §6.6 *Renewal is on the live session*, *"a renewal never implies revocation"* | already true, and now without an exception |
| §6.6 `held_capability`; the symmetric-establishment carve-out (`EXTENSION-SIGNALING` §6.5 (b)) | no mint's revocation is involved |

## §4 Conformance

None new on this extension's surface: nothing reads `minted_capability` to decide whether a token is honored. Core
`-F` §6 F-5 drives the withdrawal it points to.

## §5 Amendment 1 — 2026-12-07: point at the naming, do not restate it

Core `-F` Amendment 1 (§10.2 there) widens F3: a withdrawal also names the roots a stored `minted_under` entry rests on,
because a root whose issuance record was dropped is otherwise unnamed while what was built under it stays live. §2's
sentence *"A withdrawal names the remote's roots from the issuance records (…), never from this field"* would then be
narrower than its home. It becomes:

> A withdrawal names the remote's roots as `ENTITY-CORE-PROTOCOL.md` §6.2 *Withdrawal reaches live connections* says,
> never from this field.

The changelog line drops *"a withdrawal reads the issuance records"* for *"a withdrawal does not read this field"*.
The rest of §2 stands.

---

## §6 Folded — 2026-12-08

**§2 as Amendment 1 restates it folds at `EXTENSION-NETWORK` 1.24**, with core 0.8.4.10, which folds `-F`. `Depends`
moves to 0.8.4.10. Nothing reads `minted_capability` to decide whether a token is honored, so no row moves; core `-F`
F-5 drives the withdrawal the field no longer stands for.
