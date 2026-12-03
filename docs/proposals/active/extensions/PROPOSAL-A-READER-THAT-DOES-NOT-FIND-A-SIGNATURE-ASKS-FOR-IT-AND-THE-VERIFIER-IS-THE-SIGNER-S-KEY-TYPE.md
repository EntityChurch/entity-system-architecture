# PROPOSAL — a reader that does not find a signature asks for it, and the verifier is the signer's `key_type`

**Proposes:** revisions of `EXTENSION-ATTESTATION`, `EXTENSION-IDENTITY`, `EXTENSION-REGISTRY` and
`EXTENSION-NETWORK` that follow core `PROPOSAL-POST-0.8.3.30-C-A-SIGNATURE-MEANS-WHAT-ITS-MATH-SAYS-AND-THE-INVARIANT-POINTER-IS-WHERE-YOU-LOOK`.
**Status:** DRAFT 1, 2026-10-23. Not built. Items 1 to 3 were read at source by the author. Item 4 is the
`{peer_id_hex}` form that the three reference builds write.
**Depends:** core C, and `PROPOSAL-POST-0.8.3.30-B-ONE-FLOOR-PEER-REACHES-EVERY-OTHER-AND-THE-CORE-STABILIZES-ON-IT` §3a item 2. These land after them.
**Configuration space:** no change.
**Research:** none. The design is core C's.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of attestation, identity K-of-N, registry ownership proofs and transport profiles.

---

## §0 The verdict first

Core C says a signature means what its math says, and that a reader that does not find a verifying signature at the
invariant pointer has not found it **there**. That is not a finding that the signer did not sign. Two extensions read
the pointer as if it were the final answer, and one picks its verifier from the wrong field.

## §1 Ruled

1. **`EXTENSION-ATTESTATION` §4.0** (version 1.5):
   - `verify_signature` dispatches *"under the algorithm named in `sig_entity.algorithm`"*. That contradicts core
     §7.3, under which the verifier is dispatched from the signer's `key_type`. It becomes `key_type`, and
     `algorithm` is informative.
   - `find_signature_by_signer` returns `ctx.entity_tree.get(path)`, the pointer's occupant and nothing else. It
     becomes: candidates from the request's `included` (target and signer match) and the pointer's occupant, and the
     first one that verifies is returned. When none verifies, the result is *not found*, and the operation's own
     specification says whether it fetches the signature from the signer or answers that it could not verify.
2. **`EXTENSION-IDENTITY`** (version 3.11):
   - **§6.2 *Signature ingestion (delegated to V7)*.** *"Signatures arriving in `envelope.included` are ingested by the V7
     dispatcher and bound … BEFORE any handler op is dispatched"* has been false since core `0.8.3.26` (*"carrying
     persists nothing"*). It becomes: a handler looks a signature up through `find_signature_by_signer`, which reads
     the request's `included` and the tree.
   - **§8 *Async signature gathering*, the K-of-N lookup.** It looks each constituent's signature up *"at its expected path"*. The lookup changes the
     same way.
3. **`EXTENSION-REGISTRY` §6a.9**, the ownership-proof paragraph: *"V7 §3.5 keys a signature slot by its signer"* →
   *"V7 §3.5's invariant pointer is keyed by its signer"*. Wording. *"Signature slot"* leaves the corpus.
4. **`EXTENSION-NETWORK` §6.5.1a:** `system/peer/transport/{peer_id}/{profile-id}` → `{peer_id_hex}`, the hex of the
   identity entity's content hash (core §3.5). Wording, matching what every reference build writes.

## §2 What a check set must drive

- An attestation whose signature is carried in `included` and absent from the tree → verified. **Control:** neither
  carried nor stored → not verified.
- An attestation whose stored signature has `algorithm` rewritten → verified, because the verifier is the signer's
  `key_type`.

## Amendment log

- **DRAFT 1, 2026-10-23.** Replaces the declined
  `PROPOSAL-A-MERGE-WRITES-AN-INVARIANT-POINTER-ONLY-THROUGH-THE-PREDICATE-AND-TWO-SIGNATURES-THERE-ARE-NOT-A-CONFLICT`
  with the items that survive core C.
