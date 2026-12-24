# PROPOSAL — `EXTENSION-COMPUTE`: the content-store allowance is `true`, and `install` admits what it allows

**Status:** **IMPLEMENTED — folded at `EXTENSION-COMPUTE` 3.41 (2026-12-09; §9).** Was: DRAFT 1 — 2026-12-08. **For build.** Correction (C1), behaviour (C2). It folds when two implementations
have built C2 and row CR-4 is driven at them.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension.
**Target:** `EXTENSION-COMPUTE` 3.40: §1's `compute/lookup/hash` row, §3.3 Phase 2b, §4.2's resolution table, §10.1.
**Requirement:** the allowance that opens the content-store tier has one value that carries it; and an installation
whose authorizing entry carries it is not refused for an expression every evaluation of which that allowance
authorizes.
**Rests on:** `ENTITY-CORE-PROTOCOL` §5.2 (*A grant the verifier cannot read grants nothing*; `allowances` are
handler-interpreted, absence most restricted) · §6.8 *A handler applies the terms of the grant entry that authorized
the access* · `EXTENSION-COMPUTE` §3.3 (install's audit, Phase 2b), §4.2 (Tier 0, the resolution table), §7.2 (a
re-evaluation reads the allowance from install's authorizing entry, 3.40).
**State:** no new type, field, operation or code.
**Configuration space:** none — no choice a peer makes moves.

---

## §0 The verdict

| id | change | home | what moves at a peer | kind |
|---|---|---|---|---|
| **C1** | **The allowance is the boolean `true`.** `allowances.content_store_access` carries the tier only when its value is CBOR `true`; any other value, an absent key, or `allowances` that do not decode carry nothing | §4.2, the *Content store (allowance)* row | nothing: two kernels read `true` only, the third never opens the tier | correction |
| **C2** | **`install` admits a hint-less `compute/lookup/hash` when install's authorizing entry carries the allowance.** Phase 2b's `no_authorization_path` stays for an entry without it | §3.3 Phase 2b; §1's row | `install`'s answer for that input, at three kernels | behaviour |

---

## §1 The defects

**C1.** 3.40 reads the allowance with `carries_allowance(entry, "content_store_access")` and says nowhere what value
carries it. Core gives `allowances` to the handler to interpret (§5.2), so the value is this document's to name, and
it names none. Two kernels read `true` only; a third read truthiness until 2026-12-08, so `1`, `"yes"` and `[true]`
opened the tier there. An allowance that some peers read from a value others ignore is the same grant meaning two
things across a peer boundary.

**C2.** Three sentences of 3.40 say the allowance admits a hash lookup at install, and the pseudocode refuses it:

- §1, the `compute/lookup/hash` row: *"Requires install-time authorization via path hint (§3.3) or
  `content_store_access` allowance."*
- §3.3 Phase 2b's own refusal message: *"compute/lookup/hash without path hint requires reverse index or
  content_store_access"*.
- §4.2: *"The `content_store_access` allowance is opt-in — the installer explicitly grants it at installation time."*

Phase 2b's `else` branch returns `400 no_authorization_path` without reading the allowance, and all three kernels
built that branch. So an installer holding the allowance cannot install an expression that uses it, although every
re-evaluation of that expression reads the same allowance from the same entry (3.40, §7.2) and would resolve the hash
at Tier 0. The refusal refuses an expression that is authorized every time it runs.

---

## §2 From first principles

1. **An allowance expands, so what is not plainly it grants nothing.** Core §5.2 makes an unreadable grant entry grant
   nothing, and *"absence means most restricted"* for `allowances`. A value the handler does not recognise is not a
   grant of the expansion. One value, the boolean `true`, is the smallest name that cannot be misread.
2. **An install-time audit checks what the installation will be able to do.** Phase 2b exists because, without the
   allowance, a hash resolves only through `authorized_data_hashes` or a tree read (§4.2), and install is where the
   first is filled. With the allowance, Tier 0 resolves the hash at every evaluation, so install has nothing to
   authorize. Refusing then is a check whose condition another tier already satisfies.
3. **The allowance is read from install's authorizing entry, at install and after.** 3.40 already reads it from that
   entry for a re-evaluation (§7.2's `install_entry_of`). Phase 2b reads the same entry, so install and every later
   evaluation decide on one term.

---

## §3 The alternatives

| | reading | verdict |
|---|---|---|
| **a** | install admits under the allowance (C2) | **adopted**: the three sentences above already say so, and only the pseudocode's branch says otherwise |
| **b** | install always refuses; §1 and §4.2 change to match | **rejected**: the allowance is granted *"at installation time"* and could then be used by no installed expression. The only road to it would be rebinding the root path after install, which runs an expression install never audited (backlog `B-474`) |
| **c** | presence of the key carries the allowance | **rejected**: `content_store_access: false` would open the tier |

---

## §4 Proposed text

**C1 — §4.2, the resolution table's *Content store (allowance)* row,** after *"(ENTITY-CORE-PROTOCOL.md §5.2)"*, add:

> The allowance is carried only by the value `true`; any other value, an absent key, or `allowances` that do not decode
> carry nothing.

**C2 — §3.3 Phase 2b.** The `else` branch becomes:

```
    else if carries_allowance(install_entry, "content_store_access"):
      ; install_entry: the entry of the caller's grants that install's
      ; check_permission matched (ENTITY-CORE-PROTOCOL.md §6.8), the one
      ; §7.2's install_entry_of re-derives for every re-evaluation.
      ; No path hint, but install's authorizing entry carries the allowance:
      ; every evaluation of this installation resolves the hash at Tier 0
      ; (§4.2), reading the same entry (§7.2). Nothing to authorize here.
      continue
    else:
      ; No path hint and no allowance — implementation-defined (reverse index,
      ; scan, or reject)
      return error(400, "no_authorization_path",
        "compute/lookup/hash without path hint requires reverse index or content_store_access")
```

**C2 — §1, the `compute/lookup/hash` row.** *"Requires install-time authorization via path hint (§3.3) or
`content_store_access` allowance."* becomes *"Requires install-time authorization via path hint, or the
`content_store_access` allowance on install's authorizing entry (§3.3, §4.2)."*

**§10.1** gains: *"`install` admits a `compute/lookup/hash` with no path hint when its authorizing entry carries
`content_store_access: true` (§3.3, §4.2)."*

---

## §5 Read, and unchanged

| home | what it says | here |
|---|---|---|
| §3.3 Phase 2b, the path-hint branch | read the entity, compare its hash, check the caller's read | unchanged |
| §3.3 the no-hint branch without the allowance | implementation-defined: reverse index, scan, or reject | unchanged. A peer that resolves by reverse index still checks the caller's read. Whether this freedom diverges across peers is its own question, not this proposal's |
| §4.2 Tier 0 | the allowance bypasses the resolution checks | unchanged |
| §7.2 | the allowance is read from install's authorizing entry | unchanged; C2 reads the same entry |

**Regions searched** for a stated value of the allowance and for install's treatment of it: `EXTENSION-COMPUTE`
(every `content_store_access` site), `guides/GUIDE-COMPUTE`, core §5.2, and the design register by the family
*allowances*. None names a value. The pre-split archive and the paper corpus were not searched.

---

## §6 Conformance — requirements a check set must meet

| row | input | expected | control |
|---|---|---|---|
| **CR-4** (unchanged, from `PROPOSAL-EXTENSION-COMPUTE-A-REACTIVE-RE-EVALUATION-VERIFIES-THE-AUTHORITY-IT-RUNS-UNDER-AND-ITS-BUDGET-IS-THE-AUTHORIZING-ENTRY-S` Am. 1) | an installation token whose first entry authorizes `system/compute` `install` with no allowance, and whose second entry, for another resource, carries `allowances.content_store_access: true`; an installed expression resolves a non-compute hash with no path hint; a dependency changes | `install` answers `400 no_authorization_path` (the authorizing entry carries no allowance) | the allowance on the first entry → install admits, and on the change the entity resolves |
| **CR-5** the value | as CR-4's control, with the allowance's value `1`, then `"yes"`, then `false` | each: `install` answers `400 no_authorization_path` | the value `true` → admitted |

CR-4's input now installs, as written, under its control. Its expected arm moves from *"`not_found` at the result
path"* to install's `400`, because with C2 the entry that authorized install is the one whose allowance decides at
both points. **Satisfaction mode:** in process at the installing peer, or on the wire through `install`.

---

## §7 What moves, per peer

| | C1 | C2 |
|---|---|---|
| install's Phase 2b | — | read the authorizing entry's allowance before refusing a hint-less lookup |
| resolution (§4.2) | `true` only | — |
| a check set | CR-5 | CR-4 as restated |

---

## §8 Review — the seven questions

1. **Rules added and removed.** C1 adds a value to an existing rule; C2 removes one refusal. None removed otherwise.
2. **Remove-one.** Without C1 the tier opens on a value some peers ignore. Without C2 the allowance granted at install
   reaches no installed expression.
3. **Derivation.** Nothing new: core §5.2's unreadable-grants-nothing and §6.8's authorizing entry, applied to one key.
4. **Defect first.** §1.
5. **The ledger.** `[MUST]`s: ±0.
6. **Reduction verdict.** §5 names the regions searched.
7. **Band and regime.** Band A: what a grant entry's term means, read at two points of one installation.

---

## §9 Folded — 2026-12-09

**C1 and C2 fold at `EXTENSION-COMPUTE` 3.41**, together with
`PROPOSAL-EXTENSION-COMPUTE-CODE-THAT-ARRIVES-AS-DATA-RUNS-WITH-NO-AUTHORITY-AND-AN-INSTALLATION-RUNS-THE-EXPRESSION-IT-AUDITED`
(K1–K3, Amendment 1), whose §9.4 states at §4.2's Tier 0 what this proposal's reading already implies: an entity-native
dispatch reads no allowance. The same cut folds `entity-core-protocol`'s
`PROPOSAL-POST-0.8.4-J-AN-ENTITY-NATIVE-HANDLER-RUNS-THE-EXPRESSION-REGISTER-RECORDED` at `ENTITY-CORE-PROTOCOL` 0.8.4.13.

| item | site |
|---|---|
| C1 | §4.2, the *Content store access model* table's *Content store (allowance)* row |
| C2 | §3.3 Phase 2b, the `else if carries_allowance(install_entry, …)` branch; §2.1 `compute/lookup/hash`, the sentence on install-time authorization (§4's *"§1's row"*: the sentence lives in §2.1's type description, not a §1 table) |
| §10.1 | one line, after the Phase 2b line |

**The fold condition, as met: built at three kernels** — go oracle (2026-12-08), rust (2026-12-08), py (2026-12-08). CR-4
(as restated in §6) and CR-5 pass at each.

**What the fold carries that no kernel has built:** nothing.
