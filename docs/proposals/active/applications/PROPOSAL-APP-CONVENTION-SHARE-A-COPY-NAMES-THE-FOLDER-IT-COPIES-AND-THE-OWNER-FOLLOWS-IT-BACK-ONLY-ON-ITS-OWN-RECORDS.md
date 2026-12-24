# PROPOSAL — `APP-CONVENTION-SHARE`: a copy names the folder it copies, and the owner follows it back only on its own records

**Status:** DRAFT 1 — 2026-11-19. Built at one host before it was written (the field below is that host's, adopted as
is). It folds when a second host emits and honours it, and the two follow a folder back between them.
**Amendment 1 — 2026-12-13 (§6):** `app/share/record` gains `settled_at`, the head at which its owner settled the folder's open conflicts, so a member can carry a settlement that was made, never one that was not yet reported.
**Tier:** application convention.
**Proposes:** one optional field on `app/share/record` (`APP-CONVENTION-SHARE` §2.2), and the rule for reading it. Version
0.2.2 → 0.2.3.
**Configuration space:** adds none.
**Rests on:** `EXTENSION-REVISION` `pull` (§4.4.8), which is how a folder is kept current in either direction
(`APP-CONVENTION-FILES` F-11) · core tree `get` (`ENTITY-CORE-PROTOCOL` §6.3) to read the counterpart's share record ·
the owner's own `app/share/record`s and the policy entries derived from them (core §6.2 `configure`) · `APP-CONVENTION-FILES`
F-1 (a folder is an id), F-12 (the versions grant, and two-way sync lets the other person's changes in).

## 1. The problem

Two-way sync between two people is each side pulling the other (`APP-CONVENTION-FILES` F-11). The kernel needs nothing
new: measured at one host, each side's edit fast-forwards into the other's folder, and later pulls answer
`already_in_sync`.

**One fact is missing.** When B keeps a copy of A's folder, the copy gets a new folder id on B (F-1, and
`FILES-FOREIGN-ID`: a folder arriving from another person always gets a new id). B publishes the copy back to A. A then
has to know **which of A's own folders** B's copy is a copy of, and nothing in B's records says so.

## 2. The ladder

| step | answer |
|---|---|
| 1. an extension operation? | the follow-back is `pull` (step 2); the fact it needs is not an operation |
| 2. a composition? | yes: A reads B's share record, checks its own share records, and pulls |
| 3. a binding missing? | no |
| 4. **a record two hosts must agree on?** | **yes. B writes the link, A reads it. This proposal is that field** |
| 7. a hole? | no |

## 3. The change

**§2.2, `app/share/record`**, gains one optional field:

```cddl
    ? copy_of:   copy-source,        ; this share's target is a copy of another peer's folder (§2.2a)

copy-source = { peer: peer-id, folder: tstr }   ; the owner's peer id and the owner's folder id (APP-CONVENTION-FILES F-1)
```

**New §2.2a, *A copy and its source* `[MUST]`:**

> `copy_of` is **the sharer's claim** that the share's target is its copy of the folder `folder` on peer `peer`. It is a
> claim and nothing more: it grants nothing, and a consumer MUST NOT infer authorization from it (§2.2).
>
> **The peer it names follows the copy back only when both hold, read from its own records:**
> 1. `folder` is one of its own folders; **and**
> 2. one of its own `app/share/record`s shares that folder with the claimant, with the versions grant
>    (`APP-CONVENTION-FILES` F-12).
>
> Otherwise the claim is ignored. In particular, a peer that was never let sync a folder cannot write into it by claiming
> to be a copy, and a peer that was let sync one folder cannot reach another by naming it.
>
> **A `copy_of` missing either member, or with a member of the wrong type, is absent.** Emit it only when the share's
> target is such a copy.
>
> Following back is `pull` (`EXTENSION-REVISION` §4.4.8) under the person's own act. That person is the owner, who
> consented by condition 2, and `APP-CONVENTION-FILES` F-12 says what they are told. No share carries a write grant.

**§8, *Required checks*.** Add:

| check | drive | expect |
|---|---|---|
| `SHARE-COPY-FOLLOWED` | B shares its copy of A's folder X back to A with `copy_of: {A, X}`; A shares X with B with versions | A follows B's copy back: B's edit reaches A's X after A's pull |
| `SHARE-COPY-UNCONSENTED` | the same, but A's share of X with B has no versions grant | A ignores the claim; nothing of B's reaches X |
| `SHARE-COPY-WRONG-FOLDER` | B's `copy_of` names A's folder Y, which A never shared with B | ignored; Y is unchanged |
| `SHARE-COPY-HALF` | `copy_of: {peer: A}` with no `folder` | decoded as absent |

## 3a. Realization — what each rule rests on

| rule | rests on |
|---|---|
| B writes `copy_of` on its share record | core tree `put` (`ENTITY-CORE-PROTOCOL` §6.3) |
| A reads B's share record | core tree `get` (`ENTITY-CORE-PROTOCOL` §6.3) |
| condition 2: A's consent | A's own `app/share/record`s and the policy entries derived from them (`ENTITY-CORE-PROTOCOL` §6.2 `configure`) |
| following back | `EXTENSION-REVISION` `pull` (§4.4.8), under the folder's rule (`APP-CONVENTION-FILES` F-13) |

## 4. Not in this proposal

- **Between one person's own devices** `copy_of` exists only because a kept folder gets a new id when nothing declares
  *these peers are mine*. The device proposal (`PROPOSAL-SYSTEM-DEVICE`) is where that is fixed. Once it is, a person's
  own devices can keep one folder id, and `copy_of` remains the road between people.
- **Whether a head holds unsettled paths** is a fact about a version, not a share. It is research in the REVISION pass,
  not this field.

## 5. Review — the seven questions

1. **Rules added and removed.** One optional field, and one reading rule. No landed sentence is replaced. It is an
   addition, argued in §1.
2. **Remove-one.** Without the field, A cannot tell which folder B's copy copies, and two-way sync between people has no
   road. Without the reading rule, the field is a write grant by claim.
3. **Derivation.** The follow-back is `pull`. The consent is A's existing share record. Only the link is new, and it is
   a record (step 4).
4. **Defect first.** Two-way sync between people is not expressible at landed text. Shown at one host, which built the
   field because nothing else could carry the link.
5. **The ledger.** +1 MUST (the reading rule), +4 checks.
6. **Reduction verdict.** Searched `APP-CONVENTION-SHARE`, `APP-CONVENTION-FILES` and `APP-CONVENTION-REFERENCE` for a
   field that already links a copy to its source: none. `app/share/follow` names a share record, not a folder, and it
   lives on the follower's side.
7. **Band and regime.** Band A for the reading rule (an authority question). The field's shape is the first host's,
   adopted.

## 6. Amendment 1 — 2026-12-13: a share says where its owner settled

**Why.** A member of a folder may carry another member's settlement of a conflict both recorded
(`PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX` §3s.1, as §3t.1 corrects it).
To do that it needs a record that says the other member **settled**, at a named head. *Nothing open* cannot say it.
The first host to build this kept it in a provisional field. This amendment adopts that field.

**§2.2, `app/share/record`**, gains one optional field:

```cddl
    ? settled_at:  hash,   ; the version at which this share's owner went from open conflicts on the folder to none
```

**New §2.2b, *Where the owner settled* `[MUST]`:**
- **Who writes it.** Only the share's owner, at the moment its own open conflicts on the folder go from some to none.
  It names the version the owner's head was at.
- **When it is removed.** When a conflict on the folder opens again at the owner, `settled_at` is removed.
- **What it is.** A claim about the owner's own conflicts. It grants nothing.
- **Reading it.** A missing `settled_at`, or one that does not decode as a hash, is absent. A peer carries the owner's
  settlement only when `settled_at` is the head it is at itself.

| check | drive | expect |
|---|---|---|
| `SHARE-SETTLED-AT-CARRIED` | A and B both record one conflict at head H. A settles it, and A's share says `settled_at: H` | B, at H, carries it: B's conflict closes with nothing rebound |
| `SHARE-SETTLED-AT-NOT-YET` | the same, but A has not written `settled_at` | B carries nothing, and B's conflict stays open |
| `SHARE-SETTLED-AT-OTHER-HEAD` | A's `settled_at` names H′ ≠ B's head | B carries nothing |

**Realization:** core tree `get` of the counterpart's share record; REVISION `resolve` for B's own conflict. **No
operation is added.**
