# PROPOSAL — the encryption registries called "reserved" the codes their own mechanisms use

**Proposes:** `EXTENSION-ENCRYPTION` §3's three registries take the core's `Status` vocabulary and force
(`ENTITY-CORE-PROTOCOL.md` §1.2), and every row whose algorithm and use this document specifies is
**Allocated**, not *reserved*.

**Status:** **FOLDED 2026-10-01 as `EXTENSION-ENCRYPTION` 1.1.**
**Depends:** `EXTENSION-ENCRYPTION.md` §3.1–§3.3, §5.3, §7.3; `ENTITY-CORE-PROTOCOL.md` §1.2.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of `EXTENSION-ENCRYPTION`.

---

## §1 First principles

§3 says its registries follow *"the v7.65 – v7.69 multikey-style discipline"* — the core's. The core's
`Status` column now has stated force: **Reserved** is *held, not allocated* — a peer MUST NOT emit a
reserved code and MUST refuse one. **Allocated** is a final assignment that a peer MAY support.

Read with that force, §3 contradicts its own mechanisms. It labels codes *reserved* that §5.3 and §7.3
specify how to use:

- `enc_key_type` `0x02` X448, `0x03` ML-KEM-768, `0x04` X25519+ML-KEM-768 — each has an ECDH/encapsulation
  arm in §7.3 step 3.
- `aead_id` `0x02` AES-256-GCM — its row says *"ALLOWED in peer mode"*; §5.3 gives its nonce rule. `0x03`
  ChaCha20-Poly1305 (IETF) — §5.3, same rule.
- `kdf_id` `0x02` HKDF-SHA-512, `0x03` HKDF-SHA-384 — §7.3 step 4 derives under `HKDF(kdf_id, …)`, and
  HKDF over a named hash is fully determined (RFC 5869).

A code whose algorithm is fixed and whose use the specification defines is not *held*: its assignment is
final. These are **Allocated** — optional, negotiable through §3.4's advertisement, exactly as §1's
*"other suites are negotiable"* intends. Rows with no mechanism here — ML-KEM-512, ML-KEM-1024, AEGIS-256,
and Argon2id as a `kdf_id` (Argon2id's use in self mode is the passphrase path of §6.2, not this
registry) — stay **Reserved**.

## §2 The delta

| # | site | change |
|---|---|---|
| **D1** | §3, before §3.1 | the `Status` column has the core's §1.2 force; that paragraph is its home |
| **D2** | §3.1 | `0x02`–`0x04` → **Allocated** |
| **D3** | §3.2 | `0x02` → **Allocated — peer mode only in v1**; `0x03` → **Allocated — peer mode only in v1** |
| **D4** | §3.3 | `0x02`, `0x03` → **Allocated**; `0x04`'s note says the self-mode use is §6.2's passphrase path, not this code |

## §3 Searched

This corpus (`specs/`, `guides/`), the core corpus (`ENTITY-CORE-PROTOCOL` §1.2, §1.5), and this
document's own §5–§8, for every use of each code. No guide states a status for these rows.

## §4 Conformance

1. A peer that advertises an **Allocated** suite (e.g. `aead_id 0x02` in peer mode) and a sender that
   selects it interoperate; a peer that does not advertise it is conformant.
2. A **Reserved** code (`aead_id 0x04`) in a received `system/encrypted` entity is refused
   `400 encryption_unsupported_suite` (§15).

## §5 Impact

- **Wire:** none — every code that was usable stays usable, and the ones that were never specified stay
  unusable. **Implementations:** none that implemented what the document meant. The label now agrees with
  the mechanism, so a reader applying the core's `Status` force does not conclude that peer-mode AES-GCM
  is forbidden.
