# PROPOSAL — a reader that does not find a signature asks for it, and the verifier is the signer's `key_type`

**Proposes:** revisions of `EXTENSION-ATTESTATION`, `EXTENSION-QUORUM`, `EXTENSION-IDENTITY`, `EXTENSION-GROUP`,
`EXTENSION-ENCRYPTION`, `EXTENSION-REGISTRY`, `EXTENSION-ROUTE`, `EXTENSION-RELAY`, `EXTENSION-TREE`,
`EXTENSION-NETWORK`, `EXTENSION-SUBSTITUTE`, `EXTENSION-COMPUTE`, `EXTENSION-SUBSCRIPTION`, `EXTENSION-INBOX`,
`EXTENSION-HISTORY` and `EXTENSION-SIGNALING`, and of `GUIDE-EXTENSION-DEVELOPMENT`, `GUIDE-ATTESTATION`, `GUIDE-IDENTITY` and `GUIDE-QUORUM`. They follow
core `PROPOSAL-POST-0.8.3.30-C-A-SIGNATURE-MEANS-WHAT-ITS-MATH-SAYS-AND-THE-INVARIANT-POINTER-IS-WHERE-YOU-LOOK`.
**Status:** **DRAFT 13, 2026-11-03.** DRAFT 13 says that a `quorum-publish` names keys and nothing resolves it,
and that a first publish is judged by the current set (item 41); makes what a keeper keeps independent of the order one
write binds in (item 42); and says why a quorum's successor is judged inside the walk without walking (item 43)
(amendment log). DRAFT 12 restates `find_live_head` over branches, which its own vector already
needed (item 32); makes a quorum's revocation of its own event final (item 33); states what a sync keeper orders and
for which set (item 34); verifies a controller candidate itself (item 35), and an enumerated controller (item 36);
makes the signer-set cache optional (item 37); names a forked chain's answer on the wire (item 38); resolves a
signer set once (item 39); and says what an ambiguously claimed party decides (item 40) (amendment log). DRAFT 11 fixes the set that judges a statement about a quorum's own event, carries the resolution bound across every hop, and voids a failing member's slot (item 29); counts only a verified `quorum-update` (item 30); and refuses to choose between the branches of a forked chain (item 31) (amendment log). DRAFT 10 makes a quorum's statement verify as the quorum's at every reader, by
a verifier QUORUM registers with ATTESTATION (item 26); keeps a quorum's resolved signer set out of its cache (item
27); names `configure`'s answer when no controller is live (item 28); decides a retention per target (item 6); and
states the satisfaction mode of *reachable after it verifies* (§4) (amendment log). DRAFT 9 orders a keep before the binding that makes its statement reachable,
under a retention that binding ends, and says a retention ends when its authority is no longer bound, a replacement
included (amendment log). DRAFT 8 makes items 20–22 and §2a obey item 6's rule: every site that stores a
signature at a pointer does it through `keep`, and every retention item 20 declares names the event that ends it
(amendment log). DRAFT 7 follows core C DRAFT 7: a carried signature is located by its type,
`target` and `signer`, and a relabel carried in `included` is not found (amendment log). DRAFT 6 rules that REGISTRY's ownership proof travels with the request and is
read from `included` only (item 11), and follows core C DRAFT 6's definition of *held* (amendment log). DRAFT 5 follows core C DRAFT 5: every `keep` supplies the signer's identity,
and `keep` stores it, so item 20 no longer stores the chain's identities itself (amendment log). DRAFT 4: DRAFT 3's items 1 and 15–18 are built at the reference implementation, which
held items 19–23 because no extension could make their writes honestly. DRAFT 4 rewrites those items around core C
DRAFT 4's `system/signature:keep` and corrects item 18 (amendment log). DRAFT 2's item 1 and creating-operation bound
are built at the reference implementation; DRAFT 3 is the amendment from that build and the conformance anchor's
review. Every
site in §2 was read at source by the author at this draft.
**Absorbs:** item A-1 of `PROPOSAL-A-SIGNED-STATEMENT-COUNTS-ONLY-WHEN-ITS-SIGNATURE-DOES` (liveness counts only
verified statements, drafted 2026-10-06 and not built), as items 15–18, widened to the chain walk and IDENTITY's
revocation step. That proposal's remaining items are unchanged.
**Lands with:** core C, at the same time and not after. Removing the core's write rule exposes the lookup in item 1
(F178). Also depends on `PROPOSAL-POST-0.8.3.30-B-ONE-FLOOR-PEER-REACHES-EVERY-OTHER-AND-THE-CORE-STABILIZES-ON-IT`
§3a item 2 for item 12.
**Configuration space:** no change.
**Research:** none. The design is core C's.
**Term:** entitled signer — a signer that a signed entity's type specification names as the one whose signature
makes the entity its statement (an attestation's `attester`, a quorum's listed members); core §3.5's wording, not a
new term.
**Term:** creating operation — the operation that binds a signed statement; plain English, not a term of the spec.
**Term:** entitled signers — plural of *entitled signer*.
**Term:** creating — as in *creating operation*.
**Term:** genuine, genuine chain, correctly signed — ordinary words for a signature or chain whose every link verifies
under its entitled signer's key; not terms of the spec.
**Term:** successor — an attestation whose `supersedes` names another (`EXTENSION-ATTESTATION` §3.1); plain English.
**Term:** amendment log, implementation build — this document's closing section, and a reference implementation's build of a draft; ordinary words, not terms of the spec.
**Term:** signed statement — core §3.5's wording for a signed entity counted as its signer's; not a new term.
**Term:** sync surface — an extension's declared set of synced subtrees (`GUIDE-EXTENSION-DEVELOPMENT` §3.3's
dependency contract); not a new term.
**Term:** signature ingestion, chain signatures — the quoted landed wording of IDENTITY §6.2 and §6.3, and the
signatures over a capability chain's links; not terms of the spec.
**Term:** keep, kept — core C's `system/signature:keep` and a signature stored through it.
**Term:** keeps signature, receiving side, synced statement, core item — plain English: a party that keeps a
signature, the peer a sync delivers to, a statement that arrived by sync, and an item of core C; not terms of the spec.
**Term:** kept already, stale wording — §2a's column values; ordinary words.
**Term:** relabel — a signature entity whose unsigned `signer` or `target` was rewritten (core C F173).
**Term:** quorum statement, quorum revocation — a statement, or a revocation, whose `attesting` is a quorum;
not terms of the spec.
**Term:** keeper, signer keeps, authority ends — a party that keeps a signature, item 21's title, and
item 20's end-of-retention clauses; not terms of the spec.
**Term:** forked — a supersedes chain in which more than one successor of one event is live, ATTESTATION §5.3's
ambiguity case; named by item 31's `quorum_chain_forked`, not a new concept.
**Term:** branch, heads a branch — a successor together with everything reachable forward from it, and a successor
whose branch contains a live attestation; plain words for the walk item 32 states, not terms of the spec.
**Term:** final, undecidable, keeper on the sync path — plain words: a revocation nothing reverses (item 33), a
statement whose party two verifiers claim (item 40), and item 22's keeper where a sync binds; not terms of the spec.
**Term:** judges, retired set, quorum back, forked chain, resolved set, genuine controller, statement signed, signers signatures, verifier runs, bound spans, item rule, anchor review, ordinary words — plain
words for what items 29–40 describe (a set that judges a statement; a set an update replaced; a quorum returned to it;
a chain item 31 refuses; a signer set after §5's resolver; a controller whose cert verifies; and the rest as
written); not terms of the spec.
**Term:** road, party entitled, statement verifies — plain words: a way a value reaches a reader, the party a
type entitles (core §3.5), and a statement verified as its party's; not terms of the spec.
**Term:** superseding publish, write binds, keeper keeps, takes effect, implementations builds, plain words — plain
words for what items 41–43 and the amendment log describe (a `quorum-publish` with `supersedes`; the bindings one
write makes; a keeper's stored signatures; an update that changes the set; a draft built at several implementations;
this block's own phrase); not terms of the spec.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers and authors of any extension that reads, stores or relies on a signature.

---

## §0 The verdict first

Core C makes two things true that several extensions were written against the opposite of:

1. **The core stores no carried signature for anyone.** Since core `0.8.3.26` carrying has persisted nothing, and
   after C it persists nothing without exception. Six specification sites and four guide sites still tell an
   extension author that the dispatcher binds carried signatures before the handler runs. The guide is where the
   model is taught, and the specifications copied it.
2. **Where a signature came from confers nothing.** A reader that lacks a signature asks the signer, or anyone that
   holds the signer's tree. Once that is an ordinary road, the bytes at a pointer are as good as their verification
   and no better, and a reader that skips any of the read recipe's checks counts whatever a holder serves.

So there is one rule, and every item below applies it rather than restating it:

> **Every reader of a signed statement applies core §3.5's read recipe: the fields locate, the math judges.** A
> candidate counts as signer S's signature over H iff its bytes verify over H under S's key, dispatched from S's
> `key_type`. No field of the signature entity decides it. A reader finds candidates in the request's `included` (a
> `system/signature` whose `target` and `signer` name H and S, and nothing else carried), then at S's invariant pointer for H, then by asking S or a holder. A candidate that does not
> verify is *not found here*. If none verifies, S's signature was not found, and the reader's own operation says
> whether that is a refusal or a fetch.
>
> **A statement that changes whether another statement counts is itself a signed statement, and is read the same
> way.** A revocation, a successor, an authorizing link: each counts only when verified as the statement of a party
> entitled to make it. Presence in a tree or an index is neither (core §3.5). **Liveness is not validity:** a reader
> that relies on a statement it found by a lookup verifies that statement itself, not only the statements that change
> whether it is live.
>
> **Who keeps a signature is the party that needs it later** (core §6.5, *who keeps a signature*), and it keeps it
> through `system/signature:keep` (core §6.2), which verifies before it stores. An operation that creates a signed
> statement keeps, as its own effect, the signatures of that statement's **entitled signers**, and nothing else from
> `included`. That is bounded by the type's own definition: the caller cannot add
> signers. **The entitled signers are the set in effect for the statement**: for an attestation, its `attesting`
> party; when that party is a quorum, the signer set the quorum's specification says validates this statement, which
> for a superseding `quorum-publish` is the **previous** publish's `properties.signers` (`EXTENSION-QUORUM` §3.3), not
> the current set.

## §1 Why the creating operation chooses what is kept, and the core does not

Core C removes auto-binding because it wrote at paths the caller's capability does not reach: a signature by any key
the caller mints lands in that key's namespace, outside every bound keyed to the caller's grant. A creating operation
is different on both axes:
- **who:** only the signers the statement's type entitles, which the caller does not choose;
- **what:** only signatures over the statement the operation binds, under the caller's capability to create it.

One statement brings at most its entitled signers' signatures, so the growth is bounded by the capability to create
statements. That is the same bound as the statements themselves. **The extension chooses what to keep, and `keep`
does the storing.** `keep` cannot tell an entitled signer from any other, so the bound on *who* is the extension's.
What `keep` guarantees is that nothing stored at a pointer fails to verify, and that a signature lasts as long as its
target is held, so the extension's lifetime for a target is its signature's lifetime too.

## §2 Ruled — the edits

**The shared lookup (F178).**

1. **`EXTENSION-ATTESTATION` §4.0** (version 1.5):
   - `find_signature_by_signer(target_hash, signer_hash, ctx)` returns the first candidate, from `included` (located
     by `target` and `signer`) and then the pointer `/{signer_peer_id}/system/signature/{hex(target_hash)}`, whose
     bytes verify over `target_hash` under the signer's key, dispatched from `key_type`. **At the pointer no field is
     compared** (core C §2 item 2). If none qualifies, the result is *not found*.
   - `verify_signature(sig_entity, peer_entity, target_hash)` verifies `sig_entity.signature` over `target_hash`,
     the hash the caller asks about, **never over `sig_entity.target`**, and dispatches from the signer's `key_type`.
     `lookup_signature_verifier(sig_entity.algorithm)` is removed with the field.
   - **F178, the case:** P's genuine signature over X, placed at P's pointer for T by a caller with `put` there or by
     a `merge` with `source-wins`, counts today as *P attested T*. After this item it is *not found here*, because its
     bytes do not verify over T. A relabel of P's signature over T (its `signer` or `target` rewritten) **is** P's
     signature over T.
   - Every caller of the lookup inherits this: QUORUM §4.1, IDENTITY (through ATTESTATION and QUORUM), GROUP (through
     QUORUM).

**"Bound by the dispatcher" — every site.**

2. **`EXTENSION-ATTESTATION` §9.1** and **`EXTENSION-QUORUM` §9.1**: *"signatures arriving in `envelope.included` are
   bound at V7 invariant pointer paths by the dispatcher per … §6.5 (envelope-unwrap ingestion)"* → *"`attestation:create`
   (`quorum:create`) keeps the signatures of the statement's entitled signers (core §6.2, `system/signature:keep`) as
   part of its effect. Any other reader carries the signature or fetches it (§4.0)."* ATTESTATION §9.1 then agrees with
   its own §4.0, which already says carrying writes nothing.
3. **`EXTENSION-IDENTITY`** (version 3.11): §6.2 *Signature ingestion (delegated to V7)*, the §10 conformance item
   that restates it, and §8 *Async signature gathering* (which says the handler binds, contradicting §6.2's
   dispatcher). Each becomes the §0 rule: a K-of-N lookup is `find_signature_by_signer` per constituent, and the
   operation that completes the claim stores its entitled signers' signatures.
4. **`GUIDE-EXTENSION-DEVELOPMENT` §4.6**, retitled *Signatures: look them up, verify them, keep what you need*: the
   §0 rule, and a pointer to `EXTENSION-ATTESTATION` §4.0 for the lookup. The §1 line naming *"§6.5
   envelope-included signature ingestion"* becomes *"§6.5, who keeps a signature"*.
5. **`GUIDE-ATTESTATION`** (*"dispatcher binds it at the V7 invariant pointer path"*) and **`GUIDE-IDENTITY`**
   (*"dispatcher-level signature ingestion"*): the same correction.

**The extension standard.**

6. **`GUIDE-EXTENSION-DEVELOPMENT` §3.6**, *Declare your GC posture*: a ninth question, mirrored in `GUIDE-GC` §9.
   *"Which signatures does this extension rely on after the request that carried them? For each: who keeps it, over
   which target it holds, and how a reader that does not hold it finds it."* An extension that relies on none says
   so. **How long is not a separate answer:** a kept signature lasts while its target is held (core §6.2), so the
   extension's existing answer for the target is the answer for the signature. This is how the rows the core cannot
   state get stated (core C §2 item 3a): by the extension that knows what they mean. **And the standard's rule
   `[MUST]`: an extension stores a signature at an invariant pointer only through `system/signature:keep`, its own
   signatures included, and declares no scope that writes under any `system/signature/` path.** A signature an
   extension holds in its own state and never stores at a pointer (SIGNALING's minted-and-delivered ledger, §6.5) is
   not a write this rule governs. **An extension that declares a retention names the event that ends it `[MUST]`:**
   a retention with no end is a target held forever, and so is every signature over it. **The event is that the
   authority the retention serves is no longer bound `[MUST]`** (core C DRAFT 10 §2 item 3c states it for every
   retention, the core's own included; this restates it for an extension), however that happens: the extension's own ending
   operation, a plain removal of the authority's binding, or a write that replaces it (a re-install, a renewal that
   replaces a token). The release follows the write that ends the binding, never precedes it, so a write that fails
   leaves the bound authority holding what it held. A target the replacing authority also retains stays held.
   **Whether a target stays held is decided per target, never by the bound entity's hash:** a target stays held while
   some authority the extension still binds relies on it. A rebinding that changes only the authority's state (a frozen
   subgraph, a decremented `remaining_executions`, a renewal that keeps the chain) relies on the same chain and
   releases none of it; a rebinding that no longer relies on a target releases that target after the rebinding
   commits.
   **A statement is not reachable before it is verifiable `[MUST]`.** A keeper keeps a signature before the binding
   that makes the statement reachable to readers, and holds the statement until then under a retention that the
   binding ends: retain, keep, bind, release. A reader that finds a statement whose signature is not yet kept treats
   it as unsigned, and one that memoizes what it found stays wrong until the statement moves. An extension that keeps declares the signature handler as a dependency. **Every
   `keep` supplies the identity the signature's `signer` names** (core C §2 item 3c); the extension obtains it where
   it obtained the signature (carried with it, or a `get` of the signer's identity), and `keep` stores it, so a
   SHA-256-form signer's key is still found by every later reader.

**`algorithm`.**

7. **`EXTENSION-QUORUM` §4.1**: *"algorithm dispatched per sig_entity.algorithm"* and *"`verify_signature` performs
   Ed25519 verification"* → *"dispatched from the signer's `key_type`"*. **`EXTENSION-ENCRYPTION` §7.4**: the signature
   shape's `algorithm` line is **removed** (core C §2 item 7a removes the field). So is every other spelling of a
   `system/signature`'s `algorithm` in `specs/` and `guides/` (§2a lists the sites).

**Readers that skip the recipe.**

8. **`EXTENSION-ENCRYPTION` §7.4 and §7.5**: the pointer is `/{sender_peer_id}/system/signature/{hex(target)}`, in the
   claimed sender's namespace. The signer checked is the sender the message claims, never the one the signature names.
   The lookup is `find_signature_by_signer`.
9. **`EXTENSION-ENCRYPTION` §4.4 Tier B**: a candidate counts only if its attestation's `attester` is the recipient
   **and the attestation is verified as the recipient's** (§4.0's lookup over the attestation's content hash). Tier A
   already verifies, and Tier B must not be weaker than the tier below it. The reason it matters is the §0 one: a
   sender may read the recipient's tree from a holder, and `attester` is a field anyone can write.
   **§4.2.b**: the inline `signature:` member on the attestation is removed. `system/attestation` defines no such
   member, and the signature lives where every other signature does.
10. **`EXTENSION-ROUTE` §3** and **`EXTENSION-RELAY` §4.1**: a consumer uses a route entity or relay advertisement only
    after verifying it as its stated signer's (`EXTENSION-RELAY` §3.5 already says this for inbox-relay declarations,
    and is the model).
11. **`EXTENSION-REGISTRY` §6a.9** `[MUST]`: **the ownership proof travels with the request, and the issuer reads it
    from `included` only.** The proof is a signature over the `register-request` (and over each `renew-request` and
    `revoke-request`), and the issuer holds none of these before it arrives. So `keep` cannot store the proof ahead of
    the request (core C: the target is not held), and a pointer copy at the issuer exists only if a registrant was
    granted a write under `system/signature/`, which core C item 3c says a peer SHOULD NOT grant. The proof is
    consumed within the operation, like the envelope's own signature, and nobody needs it afterwards, so nobody keeps
    it. The issuer finds candidates in `included` by `target` and `signer` and verifies each under `target_peer_id`'s
    key over the request's hash (§0). A request that carries none → `401`, as an unverifiable proof is today. **One
    road, not two:** an issuer that also read its pointer would accept a request that another issuer refuses. The
    sentence *"invariant-pointer at `/{target_peer_id}/system/signature/{hex(request.content_hash)}` … an issuer reads
    the proof there, never in its own namespace"* → *"carried in the request's `included` (core §6.5); the issuer
    reads it there and nowhere else"*. A registry's seed grants to registrants include no write under
    `system/signature/`. **§6a.6 is unchanged:** a revocation that
    does not verify is not the registry's revocation, so it revokes nothing. Ignoring it is the correct direction, and
    honouring it would let anyone revoke any binding.

**Wording.**

12. **`EXTENSION-NETWORK` §6.5.1a**: `system/peer/transport/{peer_id}/{profile-id}` → `{peer_id_hex}`, the hex of the
    identity entity's content hash (core §3.5), as every reference build writes it.
13. **`EXTENSION-GROUP`**: the citation of `verify_k_of_n_signatures` at *`EXTENSION-IDENTITY` v3.0 §3.5* → `EXTENSION-QUORUM`
    §4.1, where it lives.
14. **`EXTENSION-TREE` §5.4**, after the merge pseudocode, informative: *"A merge is a write under the caller's
    capability. It does not verify a signature it writes at an invariant pointer, and it does not need to: a reader
    verifies what it reads there (core §3.5). Two peers can hold different entities at one pointer that both verify,
    for example two copies differing only in an unsigned field. Their roots and `diff` then differ, and that is not a
    disagreement about what was signed."*

**Liveness counts only verified statements (absorbed A-1, widened).**

15. **`EXTENSION-ATTESTATION` §4.3** `[MUST]`. `is_attestation_live(att, ctx, as_of?, admissible?)`: a successor or a
    revocation **counts toward liveness only if `admissible` holds for it.** The default `admissible(x)` is
    `verify_attestation_signature(x, ctx)`, which verifies the statement as its `attesting` party's by that party's
    kind (item 26: a `system/peer` through §4.0's lookup, a quorum K-of-N). A consumer MAY add requirements to it; it
    MUST NOT count a statement that is not verified as its `attesting` party's. In addition, at every caller:
    - **a successor counts only if it is verified as the statement of the party entitled to supersede**: by default
      the superseded attestation's own `attesting` (as `:supersede`'s wrapper already requires, §6.2); a consumer
      names any other (QUORUM's previous signer set, §3.3);
    - **a self-revocation counts only if it is verified as `att.attesting`'s**; `rev.attesting == att.attesting` is a
      field comparison and decides nothing on its own.
    *"Signature validation is not part of liveness"* is deleted, and replaced: **the substrate does not choose the
    authority policy, and it never counts an unverified statement.** `has_live_transitive_descendant` and
    `is_self_revoked` take the same `admissible`. **The case it closes:** an unsigned entity naming `supersedes: X`
    kills X; an unsigned self-revocation of a successor kills it, and the normative predecessor-revival rule then
    brings the rotated-away predecessor, and its key, back to life. Predecessor revival itself stays: only the party
    entitled to revoke the successor can now trigger it.
16. **`EXTENSION-ATTESTATION` §5.1, the chain walk** `[MUST]`. `default_find_authorizing` returns **every**
    admissible live head that targets the peer, in ascending `content_hash` order, not the lowest one alone, and
    `walk_attesting_chain` tries them **in that order, depth-first, and returns the first chain that reaches
    `terminate_predicate`** (a visited set on `content_hash`, and `max_depth`, bound it). **A chain is valid if one
    exists; the walk does not get to pick a candidate that cannot terminate.** The note at step 2 (*"liveness does NOT
    include signature validation … SHOULD pass a custom `find_authorizing_fn`"*) is deleted. **The case it closes:**
    under a single lowest-hash pick, any party able to bind its **own correctly signed** attestation about a
    controller, with a lower hash, makes that controller's genuine chain fail. Verification alone does not stop that;
    only the existential walk does. The **multi-context peers note** is resolved rather than advised around: the walk
    through the wrong identity does not terminate, and the walk moves to the next candidate. **TV-A3, TV-A5 and
    TV-A11** become: the walk returns the chain through the lowest-hash candidate **that terminates**; TV-A11's
    expected chain is the one that reaches the expected quorum, under the default. **TV-A8** becomes: an attestation
    whose signature does not verify is not a candidate (`null`).
17. **`EXTENSION-ATTESTATION` §6.4 `:verify`** passes the default `admissible`, and **§6.1's** *"The handler does NOT
    validate the signature"* stays: `:create` writes; a reader verifies. **§5.7 I1** is unchanged: the index holds
    what the tree holds, and liveness filters it.
18. **`EXTENSION-IDENTITY` §3.6** `[MUST]`. Step 2 calls `is_attestation_live` with identity's `admissible`: steps 1
    and 4 of `identity_verify_cert` applied to the candidate (structure, then topology-appropriate signature). Step 3
    counts a revocation only if it is **verified as its `attesting` party's statement** (ATTESTATION's default
    `admissible`, which is K-of-N under QUORUM §4.1 when that party is a quorum, by item 26) **and**
    `identity_is_authorized_revoker` holds. A revocation is not an identity kind, so steps 1 and 4 do not apply to it,
    and identity adds no topology for it: the authorized revoker is the quorum at the root of the chain, which signs
    K-of-N as its own `attesting`. Step 5's walk passes identity's `admissible`, so the walk can only traverse links
    identity would accept. **The
    case it closes:** step 3 today accepts a live revocation whose signature nobody checks, from a revoker named by a
    field.

**SUBSTITUTE.**

19. **`EXTENSION-SUBSTITUTE` §2 and §4**: an entry's signature is checked at consultation time, long after the request
    that configured it, which carries nothing. Under item 6: **the party that configures an entry keeps the source's
    signature over it** (`system/signature:keep`, which stores it at `/{source_peer_id}/system/signature/{hex(...)}`),
    as the configuring operation's own effect; carrying it on the configuring request stores nothing. The peer-relative path *"`system/signature/{hex(...)}`,
    signed by `source_peer_id`"* is corrected to that absolute path: at the consulting peer, the relative path is the
    slot that claims the consulting peer signed it. §7.2's manifest path, resolved at the source's own tree, is right
    and unchanged.

**Every other reader that relied on a carried signature being stored** (found by §2a's sweep).

20. **Authority stored for later keeps its chain's signatures** `[MUST]` (core §6.5's second bullet). A handler
    that stores a capability to wield or present after the request binds, as its own effect, every link, and then
    keeps each link's signature with its granter's identity (`system/signature:keep`, which stores the identity). The
    links are retained for as long as the authority is, so their signatures last exactly that long, and **each site
    names the operation that ends its authority** (item 6). Each list below names operations; by item 6 a removal or
    replacement of the authority's binding by any other write ends it too:
    - **`EXTENSION-CONTINUATION` §3.2 step 5** persists each link, its signature and the granters' and grantees'
      identities to the content store. Content-store presence is not held (core C §2 item 3c), and the step reaches
      no pointer. Install keeps the links' signatures as above. The authority ends when the continuation does: `abandon`,
      or its last execution when `remaining_executions` reaches zero.
    - **`EXTENSION-COMPUTE` §3.3** stores only the leaf (`ctx.content_store.put(ctx.caller_capability)`), and **§7.2**
      re-evaluation dispatches through `verify_request`, which needs the chain. Install stores the chain as above. The
      authority ends at §3.4's uninstall.
    - **`EXTENSION-SUBSCRIPTION` §3.1 step 2b** (*"Persist deliver_token + chain"*) stores the chain's signatures as
      well, and **§4.2** carries them in the delivery's `included`. §4.2's `algorithm: "ed25519"` line is removed. The
      authority ends when the subscription does: `unsubscribe`, or any end §3 specifies for it.
    - **`EXTENSION-INBOX` §4.1** `construct_delivery` reads `deliver_token` from the *original* request's `included`
      after that request has ended. Accept stores the token, its chain and their signatures, and `construct_delivery`
      reads what accept stored. The authority ends when the delivery is constructed and sent (§4.1), or fails
      (§4.4).
    - **`EXTENSION-NETWORK` §6.6**, informative: a granter that mints a capability it expects to be presented back
      keeps its own signature over it at its own pointer, through `keep`, until the capability expires or is
      revoked.
21. **A published statement's signer keeps its own signature, and a holder serves it with the statement** `[MUST]`
    (`EXTENSION-REGISTRY` §6a.3a is the model). The signer keeps its signature through
    `system/signature:keep` before the binding that makes the statement reachable, holding the statement until then
    under a retention (item 6), which stores it at `/{signer_peer_id}/system/signature/{hex(H)}`,
    its own namespace; a holder that serves the statement keeps the
    signature with it (`system/signature:keep`) and serves the two together. Every peer-relative `system/signature/{hex(...)}` in these sites becomes the absolute form:
    - **`EXTENSION-ROUTE` §2**: the route's configuring authority; RELAY §3 consumes the route later.
    - **`EXTENSION-RELAY` §3.0, §3.5, §4.1**: the declaring peer and the advertising relay; a holder that serves a
      declaration (REGISTRY, the relay, a cache) serves its signature.
    - **`EXTENSION-ENCRYPTION` §7.3 step 8, §7.4**: the sender; a decrypt at rest finds it at the sender's pointer or
      asks the sender (items 8, 9 already fix the lookup).
    - **`EXTENSION-SUBSTITUTE` §2.4, §7.2 step 2**: the manifest's signature is at the source's pointer, and the
      origin that serves the manifest serves it with it (item 19 covers §2 and §4).
22. **A synced statement's signatures are kept by the side that receives it** `[MUST]`. **`EXTENSION-IDENTITY` §5.2**,
    **`EXTENSION-GROUP` §4.2** and **`EXTENSION-QUORUM`**'s sync-arrived updates (§4.2.1) name only their own
    subtrees, while the signatures sit at `/{signer}/system/signature/…`; IDENTITY §8's *"Sync propagates the
    binding"* is false today. The surfaces are **not** widened to other peers' signature paths, because a sync write
    there is the every-namespace write core C §2 item 3c rules out. Instead, the receiving extension, for each synced
    statement it relies on, obtains its entitled signers' signatures and identities (carried with the sync, or a `get`
    at the signer's invariant pointer on the peer it synced from) and keeps them. A target that only the `keep`
    request carries is not held (core C §2 item 3c), so the receiving side holds the synced statement under a
    retention, keeps its signatures, and then binds it, which ends the retention (item 6). It is not bound first:
    binding first makes it reachable before it verifies. IDENTITY §8's sentence becomes *"the
    receiving side keeps each synced statement's entitled signatures (core §6.2)"*.
23. **`EXTENSION-ATTESTATION` §6.1–§6.3** agree with §0: *"signature gathering is the caller's responsibility"*
    becomes: **`:create` (and `:supersede`, `:revoke`) keeps the signatures of the entitled signers carried with it,
    and nothing else; a signature gathered after create is kept by the operation that receives it**
    (IDENTITY §8's completing operation); each signer may also keep its own at its own pointer. *"The handler does
    NOT validate the signature"* stays: a create is not refused for lacking one. **Item 3 gains two IDENTITY sites:**
    §6.3 phase 2a (*"via `envelope.included` per … §6.5 dispatcher-level signature ingestion"*) and §8's second
    ingestion bullet (*"the receiving handler ingests them and binds at the same V7 paths"*).
24. **Stale wording, informative:** **`EXTENSION-HISTORY` §2.2 and §6.3** (*"signature bindings written while
    serving"*, *"two of them the peer's own signature bookkeeping"*) describe auto-binding and are rewritten without
    it: what the peer writes under `system/signature/` is its own signatures and what `system/signature:keep` stores; **`EXTENSION-SIGNALING` §6.3** (*"`envelope.included` ingestion"*) → *"carried in `included`, or fetched"*.

25. **The sites marked *kept already* keep through `keep`** `[MUST]` (item 6). Each named a keeper before DRAFT 3, and
    each keeper is the peer itself or a handler of the peer's own, which core C §2 item 3c says keeps through `keep` as
    well: **`EXTENSION-REGISTRY`** §6a.3a's issuer, over its bindings, revocations and service ads; **`EXTENSION-ROLE`**
    §5.1's local peer, over a role-derived token once it is persisted; **`EXTENSION-TREE`** §3.3a's publisher, over
    the published root **before** the head pointer is bound, the root held until then under a retention (item 6): the head
    binding is what makes a new root reachable. Each site's *"store the signature at the invariant pointer"*
    becomes *"keep it (`system/signature:keep`)"*. **`EXTENSION-SIGNALING`** §6.5 is unchanged: the minter resolves
    its reciprocal grant from its own ledger, and stores nothing at a pointer. CONTINUATION moves to item 20.

**A quorum's statement, its signer set, and `configure`** (from the reference implementation's build of DRAFT 9).

26. **A quorum's statement is verified as the quorum's, at every reader** `[MUST]`. `EXTENSION-ATTESTATION` §4.1's
    `verify_attestation_signature` verifies a statement as its `attesting` party's **by that party's kind**: a party
    `resolve_peer` resolves is verified single-sig, as today; any other is verified by the verifier registered for it,
    and a statement whose party no verifier claims is not verified. ATTESTATION §4.0 gains the hook, in
    `EXTENSION-QUORUM` §5.2's shape: `system/attestation:register_attesting_verifier(name, claims, verify)`, with
    `claims(attesting_hash, ctx) → bool` and `verify(att, ctx, as_of?) → bool`, both deterministic and side-effect-free.
    Registering a name twice is `error: verifier_already_registered`. A party that two verifiers claim is not
    verified; the reader does not pick. **`EXTENSION-QUORUM` registers one at install.** It claims a party for which
    `is_quorum_id` holds (§4.3), and verifies K-of-N (§4.1) over the signer set in effect for the statement: for a
    successor or a revocation of one of the quorum's own events, the set that event puts in effect (item 29, which
    covers §3.3's superseding `quorum-publish`); otherwise `current_signer_set(attesting, ctx, as_of)`, the set
    `EXTENSION-IDENTITY` §3.6's `identity_topology_for` already uses for a quorum's cert.
    **ATTESTATION gains no dependency on QUORUM.** QUORUM registers into ATTESTATION as IDENTITY registers into QUORUM
    (§5.2), and §2.1's three-parallel-mechanisms invariant holds: the dispatch reaches QUORUM's validator and merges it
    with no other.
    - **Why the default, and not each reader's own `admissible`:** a revocation that is not verified does not count,
      so a reader that cannot verify a quorum's revocation answers *live* for what the quorum revoked. Failing closed
      on the revocation fails open on the cert. Left to each reader, the quorum-aware check was missed at two
      independent implementations in two shapes: a single-signer check after the correct one, and a reader left on
      the default. With the default right, a reader that passes nothing is right.
    - Every caller of liveness inherits it with no edit of its own: IDENTITY §3.6 step 3, `walk_cert_chain_to_current_controller`,
      §6.0a phase 2's filter, ROLE's recognition through IDENTITY, and `attestation:verify` (§6.4), which answers a
      quorum's cert K-of-N rather than `invalid_signature`.
27. **`EXTENSION-QUORUM` §4.2.1: the cache holds the unresolved set, and resolution is not cached** `[MUST]`. Where
    an implementation caches (a cache is optional, item 37), a cache entry is the `(signers, threshold)` the quorum entity and its live `quorum-update` head give, before §5's resolver
    runs; `current_signer_set` applies the resolver at every call. A resolver's output depends on state the
    invalidation triggers cannot see, an `identity-resolved` member's controller, so a cached resolution keeps
    counting a controller its own quorum has revoked or rotated away. The resolver is already deterministic and
    side-effect-free (§5.2), so resolving per call changes no answer except the stale one. A trigger for the member's
    revocation is not the fix: the triggers would have to name every extension that can register a resolver.
28. **`EXTENSION-IDENTITY` §6.0a: no live controller is not an error** `[MUST]`. Phase 2's output may be empty, and
    phases 3 and 4 then do nothing: `configure` answers `200` with `caps: []` and persists `peer_config`. With bindings,
    phase 2's `400 binding_controller_not_live` applies, as written. The landed text already implies this (phase 1's
    empty-bindings clause; §6.0f's startup, which ends at the first `configure` that *succeeds and issues at least one*
    capability); this item states it, so a peer has one answer and no code the text does not name.
29. **`EXTENSION-QUORUM` §3.2, §4.2, §5.2 and §6.2: the chain fixes the set that judges a statement about a quorum's
    own event, the entitled party is tested before the math, and the resolution bound spans every hop** `[MUST]`.
    - **The set.** A successor or a revocation of one of a quorum's own events E is judged K-of-N over **the set E puts
      in effect, read from E's fields**: a `quorum-update`'s `new_signers` and `new_threshold`, a `quorum-publish`'s
      `signers` and `threshold` (§3.3's pinning, unchanged). A first `quorum-update` (`supersedes: null`) is judged over
      the quorum entity's own `signers` and `threshold`. Members are resolved as §4.2's historical rule says. The set is
      never `current_signer_set` at the reader's `as_of`: that answer depends on whether the statement being judged
      counts, and a judge cannot depend on its own verdict. §3.2's *"by the current effective quorum constituents (per
      `current_signer_set`)"* and §6.2's *"K-of-N from the current signer set"* become *"by the set the superseded
      update puts in effect"*, which is what §4.2's *"validated against the predecessor's signer set"* already says.
    - **What it decides.** A quorum's revocation of its own `quorum-update` counts when K of the set **that update
      installed** sign it, and predecessor revival (ATTESTATION §4.3) then restores the set before it. The current
      members hand control back, a power they already hold by signing a successor. **The set an update replaced cannot
      revoke it**: a retired set, removed because its keys were lost, does not get the quorum back that way. While a
      later update heads a branch above the revoked one, the walk passes through it (item 32), so a revocation by a set
      that no longer holds the quorum changes nothing until every later set has handed control back past it, and at
      that point the set holds the quorum again and could revoke anyway. A set that wants a particular earlier set in
      effect signs a successor naming it.
    - **Entitlement first.** A successor or a revocation whose `attesting` is not the party entitled to make it (item
      15) is not a candidate, and no verifier runs for it. A field comparison can exclude a statement and never admits
      one. A successor is verified once, as the entitled party's statement.
    - **The bound spans the hop.** §5.2's depth and its set of resolutions in progress are carried in `ctx` through
      every registered verifier (item 26), resolver and liveness check reached within one top-level call of the
      reader's operation. *Visited* means **in progress**: a resolution reached again after it finished is not a cycle.
      A finished resolution MAY be reused within the same top-level call, unless a slot in it was voided by meeting a
      resolution in progress.
    - **A member whose resolution fails contributes no signer**, replacing §5.2's error at the set. A member slot whose
      resolution meets a resolution in progress, exceeds `max_resolver_depth`, or resolves to nothing counts no
      signature, and the rest of the set resolves. `identity_resolver_cycle` and `identity_resolver_max_depth_exceeded`
      remain the slot's codes, MAY be reported as diagnostics, and are not `current_signer_set`'s answer. A member can
      always withhold its signature, so a void slot gives it nothing it lacks. An error at the set gives one member a
      veto over the whole quorum, including the `quorum-update` that would remove it, because that update is judged
      over a set that contains the member. **TV-Q-V-IDENTITY-2** and **TV-Q-V-IDENTITY-2-cycle** become: nothing
      verifies as Q_a. A new control: in `[A, B]`, K = 1, with A's resolution cyclic, B's statement verifies.
    - **The cases it closes.** (1) An unsigned `{attesting: Q, supersedes: U}` was judged over `current_signer_set(Q)`,
      which walks U's successors again. The recursion did not terminate, and an implementation's peer process crashed
      on one such statement. It is now judged over U's own set, with no walk. (2) An unsigned `{attesting: G,
      supersedes: C}`, where C is an identity-resolved member's controller cert, re-entered G's resolution. Entitlement
      now excludes it before any verifier runs. (3) A member that makes its own identity cyclic or over-deep no longer
      blocks every quorum it belongs to.
30. **`EXTENSION-QUORUM` §4.2 and §4.2.1: the walk counts only a verified update, and the cache never answers what
    the walk would not** `[MUST]`.
    - **The walk.** `current_signer_set` counts a `quorum-update` only if it is verified K-of-N over the set its
      predecessor puts in effect (item 29), forward from the quorum entity. An update that does not verify is not a
      link: it changes no set and supersedes nothing. A signature the walk does not find by §4.0's lookup is not
      counted, and the walk does not fetch. §4.2's *Trust model* and *Cold-start posture* paragraphs are deleted and
      replaced: **presence in the tree or an index validates nothing (core §3.5), and the cache is what makes the walk
      cheap.** The pseudocode passes `updates` through the verifier before `find_live_head`, and every successor
      `find_live_head` considers is judged by item 29.
    - **The cache.** §4.2.1 becomes a contract on answers: **a cached entry MUST be what a fresh walk returns at that
      call.** An implementation MUST invalidate or re-check on any binding under `system/quorum/{q}/event/`, on any
      signature over one of those events becoming findable, and on any revocation that targets one. Invalidating when
      nothing changed is permitted. Non-triggers 1 and 2 are deleted. They described acceptance at arrival, which no
      longer exists, and a correctly signed update bound by a plain `tree:put` counts, because where a statement came
      from confers nothing (§0). Non-trigger 3 becomes a MAY: activity on another quorum need not invalidate.
      Mechanisms (A) and (B) remain examples. A third is equally conformant: cache the verified prefix and re-check
      the unverified updates at every call.
    - **A late-signed update.** §6.2 binds an unsigned update and leaves gathering to the caller, so signing after the
      binding is the ordinary road, not an edge. An update takes effect at the first call after its K-th entitled
      signature is findable, with no other write. A cache is not observable, so **TV-QF12–TV-QF15** are restated on
      answers: QF13, a valid update arrives → the next call returns its set; QF14, an update that fails K-of-N → the
      set is unchanged; new **QF14a**, the same update with its K-th signature kept afterwards → the next call returns
      its set. §9.1's cache bullet and `GUIDE-QUORUM` §7's table follow.
    - **The case it closes.** An unsigned `quorum:update` naming a new signer N took effect at once, at three
      independent implementations: N's statements verified as the quorum's, and the members' did not. The landed
      premise was false. `attestation:create` and `:update` bind without verifying (§6.1, §6.2), and §4.2.1's first
      non-trigger says a failed update *"may sit in the tree"*, which §4.2's walk then counted.
31. **`EXTENSION-QUORUM` §4.2: a forked chain determines no set** `[MUST]`. QUORUM names its resolution for
    `find_live_head`'s ambiguity case (ATTESTATION §5.3, *consumer-defined*). If more than one verified update heads
    a branch from the same event at `as_of` (item 32), two first updates included, `current_signer_set`
    returns `error: quorum_chain_forked`, carrying `quorum_id` and the fork point, and nothing verifies as the quorum
    at that `as_of`. A revoked or expired update whose branch has no live attestation is not a branch. The wire
    answer is item 38's. ATTESTATION's default, the larger `(not_before, content_hash)`, is not used for a quorum. Both
    values are chosen by whoever signs, so the default hands the quorum to the branch that picked the larger value.
    After a key compromise that branch is the attacker's: a retired set whose K keys leaked signs a successor of its
    own last event with a later `not_before`, or grinds a larger hash. Failing closed turns that takeover into a
    denial. Recovering a forked quorum is the lifecycle question in §3. Members SHOULD NOT sign two successors of one
    event. **The case it closes:** once item 30 stops unsigned updates counting, this is the remaining road for a
    replaced set to take its quorum back, and the default tie-break opens it.

**The walk, the readers that keep what is live, and the wire** (from three implementations' builds of DRAFT 11).

32. **`EXTENSION-ATTESTATION` §5.3: `find_live_head` follows a successor that heads a branch, not only a live one**
    `[MUST]`. A successor that has a live successor of its own is never live (§4.3's transitive check), so the landed
    filter `is_attestation_live(s)` drops every link but the last, and from the start of any chain of three the walk
    returns `null`. **TV-A4** (*A → A′ → A″, all live → A″*) has been unsatisfiable on the literal text since §4.3
    became transitive. The filter becomes:
    ```
    heads_a_branch(s, ctx, as_of) = is_attestation_live(s, ctx, as_of)
                                    or has_live_transitive_descendant(s, ctx, as_of)
    successors = [s for s in find_attestations_with_supersedes(current.content_hash, ctx)
                  if admissible(s) and heads_a_branch(s, ctx, as_of)]
    ```
    `find_live_head` takes `as_of` and `admissible` and passes both to every liveness call. With no such successor it
    returns `current` if `current` is live, and `null` otherwise, as now. With more than one, the ambiguity case and
    its default are unchanged. **A revoked or expired link with a live branch above it is passed through**, which is
    what §4.3's `has_live_transitive_descendant` already does, so §4.3 and §5.3 now give one answer. TV-A4 stands as
    written.
    - **For a quorum**, `EXTENSION-QUORUM` §4.2's pseudocode starts at the quorum entity, not at `updates[0]`: the
      candidates are the first updates (`supersedes: null`) that verify over the entity's set (item 29) and head a
      branch. None → the entity's set; one → `find_live_head` from it, with item 29's set for each link as
      `admissible`; more than one at any event, the first included → `quorum_chain_forked` (item 31).
    - **What it decides.** Take Q = [S0] and U1 → U2 → U3, each verified, so S3 holds the quorum. S2 signs a revocation
      of U2, which item 29 verifies over U2's set. The walk passes through U2, because U3 heads a branch, and S3 still
      holds the quorum. On the landed filter, walked from U1 as item 30 requires, the same chain answered `null`, and `current_signer_set` fell back to the
      entity's set, S0: a retired set rolled the quorum back to the set it was created with, and any chain of three
      updates did so with no revocation at all.
33. **`EXTENSION-QUORUM` §4.2: a quorum's revocation of its own event is final** `[MUST]`. A revocation R by Q of
    one of Q's own events E, verified over E's set (item 29), counts for the walk by its own fields alone: its
    `not_before` and `expires_at`. No statement about R counts, neither a revocation of R nor a successor of R, and no
    verifier runs for one. **The invariant it keeps:** the quorum moves only by a statement of the set that holds
    it. A set that has handed control back by revoking its own update no longer holds the quorum, so a statement that
    reverses R would hand the quorum to a set its own members withdrew, which is item 31's takeover by another road,
    and the reason to hand back is usually that the set's keys are no longer trusted. The set that holds the quorum
    after R reaches any set it wants by a successor. Item 29's rule for a statement about an *event* names no set for a
    statement about a revocation, and the default there was `current_signer_set(Q)`, whose answer depends on whether R
    counts: the circularity item 29 removed.
34. **Item 22, the keeper on the sync path** `[MUST]`. Item 22's requirement is its order: no reader sees a synced
    statement before its entitled signers' signatures are kept. **The mechanism is the implementation's**: a keeper
    that runs in the write path before the sync's binding commits, or a sync that delivers the statement out of
    readers' reach and lets the extension bind it after keeping. The keeper keeps **the signatures of the set in
    effect for the statement**, as item 26 and item 29 name it, **resolved by the quorum's mode**: under
    `identity-resolved`, the members' controllers resolved as §4.2's historical rule says, not the member references.
    A keeper that keeps for the unresolved set keeps nothing a reader counts, and a synced update never takes effect.
    The satisfaction mode is §4's *reachable after it verifies*.
35. **`EXTENSION-IDENTITY` §3.6, `walk_cert_chain_to_current_controller`: a candidate counts only if it verifies**
    `[MUST]`. The walk keeps a candidate only if identity's `admissible` holds for it (item 18: structure, then the
    topology-appropriate signature, which for a top-level controller is K-of-N over the quorum by item 26) **and** it is
    live with that `admissible`. Both run with the reader's `ctx`, so §5.2's bound spans them (item 29); the walk does
    not call `identity_verify_cert` as a new top-level verification. **The case it closes:** one unsigned
    `{attesting: I, attested: X, function: controller}` made X the controller of I in every identity-resolved group I
    belongs to, and won over a genuine controller whenever its hash was lower, which the writer can grind for. The
    liveness filter checked what could change the cert's liveness (item 15) and never the cert. Every reader that
    keeps a live statement it found by a lookup verifies it (§0); ROLE §4.7 and IDENTITY's binding checker already say
    *signed* and need no edit.
36. **`EXTENSION-IDENTITY` §6.0a: phase 2 enumerates verified controllers, and phase 3 is removed** `[MUST]`. Phase 2
    keeps a controller cert only if it is live and identity's `admissible` holds for it (item 35). A cert that does not
    verify is not a controller: it is ignored, and a binding that chains to it gets phase 2's
    `400 binding_controller_not_live`. Phase 3's check moves into phase 2, and **`403 controller_invalid` is retired**.
    Under the landed order, one unsigned controller cert under the trusted quorum, which anyone able to write an
    attestation the index finds can bind, made phase 3 refuse the whole call: a presence-based veto over `configure`.
    Junk is ignored, never fatal, which is item 28's rule for *no live controller* applied to *no verified one*.
37. **`EXTENSION-QUORUM` §4.2.1: a cache is permitted, not required** `[MUST]`. *"Implementations MUST cache
    `current_signer_set` results"* → *"An implementation MAY cache `current_signer_set`; a cached answer MUST be what a
    fresh walk returns at that call (item 30)."* Once the contract is on answers, a cache is not observable, and an
    implementation with none satisfies it. The invalidation triggers apply to an implementation that caches. §9.1's
    cache bullet follows.
38. **`EXTENSION-QUORUM` §6: a forked chain's answer on the wire** `[MUST]`. QUORUM gains §6.6, an error-code table, with
    one row: **`409 quorum_chain_forked`**, carrying `quorum_id` and the fork point, answered by an operation that
    needs the quorum's set and finds the chain forked (item 31): `quorum:publish`'s initial check (§6.3) today.
    `quorum:verify` (§6.4) answers a read, not a refusal: **`200 {valid: false, signed_by: [], reason:
    "quorum_chain_forked"}`.** §6.4's result becomes `{valid: bool, signed_by: [hash], reason?: string}`; `reason` is
    present when no set is determined, and this revision defines one value for it. A fork is the one state a caller
    must tell apart from *too few signatures*, because only a fork needs the lifecycle action in §3. Every other
    refusal QUORUM's operations answer carries its status's default code (core §3.3, *default-code force*), until a
    row is added here. Under the landed text `quorum_chain_forked` was in no code set, so a seat that emitted it as a
    `code` was non-conformant without knowing it, and the three implementations answered the write three ways.
39. **`EXTENSION-QUORUM` §4.1 and §5.2: a signer set is resolved once** `[MUST]`. §5.2's *"The handler is invoked at
    signature-verification time per signer"* → *"`current_signer_set` invokes the handler once per signer, and returns
    the resolved set."* `verify_k_of_n_signatures` takes a resolved set and resolves nothing. A caller that hands it
    `current_signer_set`'s output and resolves again asks for the controller of a controller, finds none, and drops
    every slot under `identity-resolved`. Under `concrete` the resolver returns its input, so every concrete-mode check
    stays green and the defect looks like an identity one.
40. **`EXTENSION-ATTESTATION` §4.0: what an ambiguously claimed party decides** `[MUST]`. Item 26 reads in order:
    a party `resolve_peer` resolves is verified single-sig, and **no verifier's `claims` is consulted for it**: a peer's
    statement is judged by its key, and a verifier cannot take that over. QUORUM's `claims` is disjoint from it by
    construction, because a hash names one entity and `is_quorum_id` requires a `system/quorum` one. A party that two
    verifiers claim is **undecidable**, and nothing whose authority traces to it verifies: its own statements do not
    verify, so no chain terminates at it and no statement it attests is relied on. Its revocation not counting leaves
    live only what already fails verification, so the reading fails closed at every reader that verifies what it
    relies on (§0, item 35). Only an installed extension registers a verifier, so the ambiguity is the peer's own
    configuration, never a statement's. **A verifier is registered at install**, before any extension that depends on
    it is installed, so no reader of a dependent extension meets a party that no verifier yet claims.

**The publish, the keeper's order, and the walk's verifier** (from three implementations' builds of DRAFT 12).

41. **`EXTENSION-QUORUM` §3.3, §6.3 and `EXTENSION-IDENTITY` §9.4: a `quorum-publish` names keys, and nothing
    resolves it** `[MUST]`.
    - **The snapshot.** A `quorum-publish`'s `signers` are peer hashes, as §3.3's field already says: the set
      `current_signer_set` returns at publication, resolved by the quorum's mode. **No reader resolves a publish's
      `signers` again.** Item 29's *"Members are resolved as §4.2's historical rule says"* applies to a
      `quorum-update`'s `new_signers` and to the quorum entity's `signers`, never to a publish's.
    - **The initial publish** (§6.3, no `supersedes`). Its `signers` and `threshold` match `current_signer_set`'s
      resolved answer: the same signers as a set, and the same threshold. Order and repetition carry nothing, because
      K-of-N counts each signer once (§4.1). A mismatch is `400` with its default code (item 38). A fork is `409
      quorum_chain_forked`, which comes first because no set is determined to compare with.
    - **What judges a publish.** A superseding publish is judged K-of-N over its predecessor's `signers` and
      `threshold` as written (§3.3's pinning). **A first publish is not a statement about one of the quorum's own
      events:** it is judged by item 26's other branch, `current_signer_set` at the reader's `as_of`, which §3.3 calls
      *"the current quorum constituents."* Item 29's *"a first `quorum-update` is judged over the quorum entity's own
      `signers`"* names updates only. A first publish judged over the entity's set refuses every correctly signed
      first publish of a quorum that has been updated.
    - **Who reads it.** Item 34's keeper keeps, for a superseding publish, the signatures of the predecessor's
      `signers` as written. IDENTITY §9.4 checks a recovery K-of-N over the cached publish's `signers` as written:
      **the anchor needs no resolution mode, because it holds keys.**
    - **Why.** A publish exists for a reader that holds the publish and not the chain: §3.3's *"cached prior state,"*
      IDENTITY §9.4's *"the contact's prior cached signer set is the trust anchor."* Resolving a member needs the
      quorum's mode and that member's controller state, and that reader holds neither. An anchor that has to be
      resolved is not an anchor: it fails closed at every contact that lacks the state, and at one that has it, its
      trust comes from wherever that state came from rather than from the snapshot it cached. Under `concrete` nothing
      changes. **The cost:** after a member's controller rotates, the snapshot names the old controller until the
      next publish, which the previous snapshot's set signs. That is §5.1's property for every `concrete` member, and
      §3.3's invariant already accepts it.
42. **Item 34: what a keeper keeps does not depend on the order one write binds in** `[MUST]`. A keeper selects the
    entitled set from the bound state together with **the entities the same write binds**. The order in which one
    write binds its bindings MUST NOT change what is kept. A `tree:merge` can carry a quorum with its update, or an
    update with its predecessor, and binds them in no fixed order. A keeper that selects from bound state alone runs
    before the quorum or the predecessor is bound, selects nothing, and keeps nothing a reader counts, so the synced
    update never takes effect. This is selection only: `keep` still verifies every signature, and every reader still
    judges over bound state. **Binds, not carries.** An entity the write carries and does not bind is under no
    authority at this peer. Selecting from it would let a caller choose whose signatures are kept by carrying a
    predecessor it never binds, which is the every-namespace write core C §2 item 3c rules out. An entity the same
    write binds is bound under the caller's capability, as a bound predecessor is.
43. **`EXTENSION-ATTESTATION` §5.3 and item 32: a quorum's successor is judged inside the walk without walking**
    (informative; the rule is item 26's). For a quorum, `heads_a_branch`'s liveness calls ask whether a successor is
    admissible, and the default `admissible` is item 26's verifier. That verifier judges a successor of one of the
    quorum's own events over the set that event puts in effect, read from its fields (item 29), and never calls
    `current_signer_set`. So the predicate answers the same inside the walk and outside it. **A verifier that judges
    such a successor over `current_signer_set` does not conform to item 26.** It is not a limit of §5.3: it recurses
    into the walk in progress, and it answers `attestation:verify` of a quorum's own event differently from the walk.
    ATTESTATION §5.3 gains one sentence: *"A consumer whose `admissible` is K-of-N over a set the walk computes judges
    each successor over its predecessor's set, never over the walk's own answer (`EXTENSION-QUORUM` §4.2)."*

## §2a Every extension's answer to item 6

**Which signatures does each extension rely on after the request that carried them, and who keeps each?** Read at
source for this draft, every file in `specs/extensions/` and `specs/bridge-extensions/`, each searched for *signature,
signed, sign, verif, system/signature, included, invariant pointer, attest, carried, algorithm*, every hit opened.
**This list is the closing measurement for F179**: each row is an answer, and a row with no keeper before this draft
names the item that gives it one.

| extension | relies on a signature later | who keeps it | before DRAFT 3 |
|---|---|---|---|
| ATTESTATION | an attestation's, by its entitled signers | the creating operation, or the one that receives a later signature (item 23); its signer at its own pointer | gap: §6.1 named no keeper |
| CLOCK | none | — | — |
| COMPUTE | the installation grant's chain links, at re-evaluation | the installing handler (item 20) | gap |
| CONTENT | none (descriptors are authority-free) | — | — |
| CONTINUATION | the dispatch capability's links | the installing handler, through `keep` (item 20) | partly: persisted to the content store, which is not held |
| DISCOVERY | none (a signed SIGNALING deposit is discarded) | — | — |
| DURABILITY | none | — | — |
| ENCRYPTION | the sender's, at decrypt; Tier B's attestation | the sender at its own pointer (item 21); Tier B per item 9 | partly: path and lookup (items 8, 9) |
| GROUP | member and quorum attestations, at sync arrival and federation sync | the signers; the receiving side keeps them (item 22) | gap: sync scope |
| HISTORY | none | — | stale wording (item 24) |
| IDENTITY | certs and quorum publishes, at sync arrival and against cached state | the completing operation; the signers; the receiving side of a sync (items 3, 22, 23) | gap: sync scope, two ingestion sites |
| INBOX | the `deliver_token` chain, at async delivery | the accepting handler (item 20) | gap |
| NETWORK | the transport set, by its peer; a minted `held_capability`, by its granter | the peer at its own pointer; the granter (item 20, informative) | kept for the first; minor for the second |
| QUERY | none | — | — |
| QUORUM | updates and publishes, at validation and re-validation | the creating operation; the receiving side of a sync (items 2, 22) | gap: sync-arrived updates |
| REGISTRY | bindings, revocations, service ads, by the issuer | the issuer, published under §6a.3a, through `keep` (item 25) | kept already; the §8.2 aggregator is v1-deferred |
| RELAY | the inbox-relay declaration; the advertisement | the declaring peer and the relay; holders serve it (item 21) | gap at holders; peer-relative path |
| REVISION | none | — | — |
| ROLE | role-derived capabilities, by the local peer | the local peer, §5.1, through `keep` (item 25) | kept already, where unstated |
| ROUTE | the route entity, by its configuring authority | the configuring authority (item 21) | gap; peer-relative path |
| SIGNALING | the reciprocal grant, by the dialer | the minter's ledger, §6.5; no pointer write | kept already; stale wording (item 24) |
| SUBSCRIPTION | the `deliver_token` chain, at delivery | the subscribing handler (item 20) | gap; an `algorithm` line |
| SUBSTITUTE | a source entry's and a manifest's, by the source | the configuring party; the origin serves the manifest's (items 19, 21) | gap; peer-relative paths |
| TRANSACTION | none | — | — |
| TREE | the published root's, by the publisher | the publisher, through `keep` (item 25); `MANIFEST_GET` includes it, §3.3a | kept already |
| TYPE | none | — | — |
| DOMAIN-LOCAL-FILES | none | — | — |

**27 documents: 10 rely on none, 5 already named a keeper, 12 had a gap or a partial answer**, each closed by the
item named. CONTINUATION moved from the first count to the second at DRAFT 8: its keeper persisted to the content store, which is not held. **`algorithm` in the extension tier:** ATTESTATION §4.0, QUORUM §4.1, ENCRYPTION §7.4, SUBSCRIPTION §4.2;
all four go (items 1, 7, 20). **Field comparisons:** REGISTRY §3, §3.1, §6a.4 and SUBSTITUTE §7.2 step 3 compare
`target` or `signer` on a candidate they located by those fields in `included`, which the §0 rule permits for
locating; at a pointer they verify, so no change is needed beyond item 1's.

## §3 Open, not ruled here

- **Core §5.5 `check_creator_authority`**, single-signature branch: it compares `granter` to the writer and verifies
  no signature, while `EXTENSION-CONTINUATION` §3.2 step 5 then persists a signature it calls verified. Pre-existing.
  Either the install verifies the chain's signatures or step 5 stops calling them verified. Core text, a separate
  proposal.

- **A quorum's statement and a change of its membership** (pre-existing; not ruled here). Item 26 judges a quorum's
  revocation against the same signer set as the cert it revokes, `current_signer_set` at the reader's `as_of`, as the
  landed IDENTITY text judges the cert. After a `quorum-update` removes a member whose signature the revocation
  needed, the revocation can fall below K while the cert still verifies. The same update already invalidates certs
  the new set has not signed. Whether a quorum's statements carry forward across its own updates is a question about
  the quorum lifecycle, for a separate proposal.

- **Recovering a forked quorum** (item 31). A fork now determines no set, so a retired set that keeps K of its keys
  can deny its quorum, though it can no longer take it. Recovery needs an input this text does not have: a
  pre-committed next set, a witness, or a recovery authority outside the chain. That belongs to the same lifecycle
  proposal.

## §4 What a check set must drive

- **F178.** An attestation by P over T, with P's genuine signature over a different X at P's pointer for T → not
  verified. **Control:** P's signature over T at the pointer → verified.
- **A relabel is the signer's signature** (moved from core C §6). P's signature over T with `signer` or `target`
  rewritten, at P's pointer → `attestation:verify` valid.
- **A carried relabel is not found** (core C DRAFT 7 §6). The same relabel carried only in `included`, P's pointer
  empty → `attestation:verify` not valid. **Control:** the same signature with its fields intact, carried → valid.
- **Not found is not unsigned** (moved from core C §6). Junk at P's pointer for T and the genuine signature carried →
  valid. **Control:** junk alone → not valid.
- **Unsigned supersession does not kill.** A live A; an unsigned B with `supersedes: A` → A live. **Control:** B
  signed by A's `attesting` → A not live.
- **Foreign supersession does not kill.** B with `supersedes: A`, correctly signed by a party other than A's
  `attesting` → A live.
- **Unsigned self-revocation does not revive.** A0 superseded by A1; an unsigned revocation of A1 naming A1's
  `attesting` → A1 live, A0 not live. **Control:** the revocation signed by A1's `attesting` → A1 not live, A0 live.
- **IDENTITY authority revocation.** A live cert; a revocation from the authorized revoker's hash, unsigned →
  `identity_verify_cert` passes. **Control:** signed → `authority_revoked`.
- **A quorum's revocation counts at every reader.** A controller cert attested by a quorum of threshold K; the
  quorum revokes it with K of its members' signatures → the cert is not live, and **every reader that relies on it
  refuses it on liveness alone**: role recognition, the walk to the current controller, and `configure`. Each is
  driven, because a reader that asks again through a second path fails closed for the wrong reason and hides a
  liveness that says live. **One answer:** the refusal is the liveness refusal, never *either of two*. **Control:**
  K − 1 signatures → the cert stays live and every reader accepts it. **`configure`'s answer** with the revoked
  controller the only one: `200`, `caps: []` (item 28), so the row needs no second live controller.
- **A quorum's statement verifies by default** (item 26). `attestation:verify`, nothing passed, over an attestation
  whose `attesting` is a quorum of threshold K, with K of its members' signatures → valid. **Controls:** K − 1 → not
  valid; and with no verifier registered for the party → not valid.
- **A resolved signer set is not cached** (item 27). A group quorum in `identity-resolved` mode; `current_signer_set`
  called once; member M's controller C1 then revoked by M's quorum → a signature by C1 no longer counts toward K.
  **Control:** a signature by M's live controller counts.
- **An unsigned update changes nothing** (item 30). A 1-of-1 quorum Q = [F]; `quorum:update` to `[N]` with nothing
  signed → a statement signed by N does not verify as Q's, and one signed by F does. **Control:** the same update
  with F's signature carried → N's verifies and F's does not.
- **A late-signed update takes effect** (item 30). The same unsigned update, then F's signature kept at F's pointer
  with no other write → the next verification counts N, not F.
- **A correctly signed update counts however it was bound** (item 30). The update and F's signature, written by a
  plain `tree:put` and `keep` → N's statement verifies as Q's.
- **The walk terminates on a statement about its own update** (item 29). Q with one update U; an unsigned
  `{attesting: Q, supersedes: U}` in the index → the peer answers, and Q's set is U's. **Control:** the same
  successor signed by K of U's set → its set. **Run this row last** in its pass, because a peer that loops stops
  answering.
- **A foreign successor is not judged** (item 29). An identity-resolved group G = [I]; an unsigned `{attesting: G,
  supersedes: C}`, C being I's controller cert → the peer answers, and a statement signed by C verifies as G's.
- **A quorum revokes its own update** (item 29). Q = [F] updated by U to [N]; a revocation of U signed by N → Q's set
  is [F] again. **Control:** the revocation signed by F, the set U replaced → U stands, and Q's set is [N].
- **A diamond is not a cycle** (item 29). An identity-resolved group [I1, I2], K = 2, where I1's and I2's controller
  certs are each attested by an identity-resolved quorum that contains the same identity J → both members resolve,
  and the group's statement signed by both controllers verifies.
- **A failing member voids its slot** (item 29). `[A, B]`, K = 1, identity-resolved, A's resolution cyclic or nine
  deep → B's statement verifies as the quorum's, and nothing verifies as a quorum whose only member is A.
- **A fork determines no set** (item 31). Q = [F1, F2], K = 2; U1 to [N], signed by F1 and F2; then U1′, also a
  first update, to [F1, F2] with a later `not_before`, signed by F1 and F2 → at an `as_of` where both are live,
  neither N's nor F1 and F2's statement verifies as Q's. **Control:** U1 alone → N's verifies.
- **A fork's answer on the wire** (item 38). The same forked Q → `quorum:verify` answers `200`, `valid: false`,
  `reason: "quorum_chain_forked"`; an initial `quorum:publish` answers `409 quorum_chain_forked`. **Control:** U1
  alone → `quorum:verify` of N's statement is `valid: true` with no `reason`.
- **A chain of three is walked to its head** (item 32). Q = [S0], with U1 → [S1], U2 → [S2], U3 → [S3], each signed
  by the set before it → S3's statement verifies as Q's, and S0's, S1's and S2's do not.
- **A retired set cannot roll the chain back** (item 32). The same chain, plus a revocation of U2 signed by S2 → S3's
  statement still verifies as Q's, and S0's does not. **Control, on its own chain carrying no other revocation:** a
  revocation of U3 signed by S3 → S2's verifies.
- **Two handbacks on one chain** (items 32, 33). The previous row's chain, with S2's revocation of U2, then a
  revocation of U3 signed by S3 → **S1's** statement verifies as Q's, and S2's and S3's do not. S2's revocation of U2
  is final and counts once no later branch passes through it. A reader expects S2 here, which is why the row is
  stated.
- **A first publish is judged by the current set** (item 41). Q = [F], U to [N] signed by F; a first `quorum:publish`
  naming [N], signed by N → `quorum:publish` answers `200`, and `attestation:verify` of the publish is valid (item
  26's verifier, not `quorum:verify`, which reads `current_signer_set` for any entity). **Control:** the same publish
  signed by F → not valid.
- **The initial publish compares sets** (item 41). Q = [A, B], K = 2; `quorum:publish` with `signers: [B, A]`,
  `threshold: 2` → `200`. **Control:** `signers: [A]` → `400` with its default code.
- **A publish is not resolved again** (item 41). An identity-resolved group G = [I1, I2], K = 2, with controllers C1
  and C2; a first publish naming [C1, C2], then a superseding publish signed by C1 and C2 → `attestation:verify` of the
  successor is valid. **Control:** the successor signed by C1 alone → not valid.
- **A keeper does not depend on bind order** (item 42). One `tree:merge` that binds a quorum entity and its first
  update, with the update's signatures carried → at the receiving peer, a statement by the update's set verifies as
  the quorum's with nothing carried, **in either bind order**. In-process: the order is the implementation's, so each
  seat drives both orders. **Control:** the same update carried and its predecessor carried but not bound by the
  merge → nothing is kept for the update.
- **A quorum's revocation of its own event is final** (item 33). Q = [F], U to [N], a revocation R of U signed by N →
  F's statement verifies as Q's. Then a revocation of R signed by N → F's still verifies, and N's does not.
- **An unverified link carries nothing above it** (item 30). Q = [F]; an unsigned U1 to [X]; then U2
  `{supersedes: U1}` to [X], signed by X → X's statement does not verify as Q's, and F's does.
- **An unsigned controller cert controls nothing** (item 35). An identity-resolved group G = [I]; one unsigned
  `{attesting: I, attested: X, function: controller}` → X's statement does not verify as G's. **Control:** a statement
  by I's genuine controller verifies as G's.
- **Recognition counts only signed certs** (§0). An unsigned controller cert from the trusted quorum naming X, and an
  unsigned agent cert from X naming P → P is not recognized. **Control:** both signed → P is recognized.
- **`configure` ignores an unverified controller** (item 36). A genuine controller cert and an unsigned one under the
  trusted quorum → `200`, with a capability for the genuine controller only.
- **An identity-resolved quorum verifies once resolved** (item 39). `quorum:verify` over an identity-resolved group's
  statement signed by K members' controllers → `valid: true`. **Control:** signed by K − 1 → `valid: false`.
- **A synced update keeps for the resolved set** (item 34). An identity-resolved group's `quorum-update`, signed by K
  members' controllers, synced to a contact → at the contact, a statement by the new set verifies as the group's with
  nothing carried. In-process where the order is concerned, as *reachable after it verifies* says.
- **The walk is existential.** A controller with its genuine chain to the quorum, and a correctly signed attestation
  about it by an unrelated key with a lower `content_hash` → the walk returns the genuine chain. **Control:** the
  genuine link removed → `chain_to_quorum_not_found`.
- **Stored authority keeps its chain.** A COMPUTE install, a SUBSCRIPTION subscribe and an INBOX accept, each with a
  delegated chain carried and nothing stored beforehand → the later re-evaluation, delivery or async delivery
  verifies with nothing carried. **Control:** the chain's signatures deleted from the store → refused.
- **A synced statement arrives with its signature.** An IDENTITY cert synced to a contact → afterwards, the
  contact's `identity_verify_cert` passes with nothing carried. **Control:** the cert's signature deleted from the
  contact's store → not valid.
- **A kept SHA-256-form signer verifies later.** A COMPUTE install whose delegated link is granted by a SHA-256-form
  key type the peer verifies (Ed448, core §1.5), carried once with nothing stored beforehand → the later re-evaluation
  verifies with nothing carried. **Profile:** a peer that verifies no SHA-256-form key type passes as not declared.
- **Two keepers, one signature.** A COMPUTE install and a SUBSCRIPTION subscribe that rely on the same delegated link
  both keep its signature; then the COMPUTE installation is removed → the subscription's next delivery still
  verifies with nothing carried.
- **A retention ends at its event.** A COMPUTE install presents a delegated link L that nothing else holds →
  `keep` of L's signature `200`; §3.4 uninstall → the same `keep` `404 target_not_held`. **This row fails a peer
  that never releases**, which every other row here passes. **The binding, not the operation:** the same with the
  installation's binding removed by a plain `tree:put` instead of uninstall → `404 target_not_held`. **Replacement:**
  a re-install at the same path with a chain that does not contain L → `404 target_not_held`; a re-install whose
  chain contains L → `200`. **A rebinding that keeps its chain:** the installation rebound with a decremented
  `remaining_executions`, or a frozen subgraph → `200` (item 6).
- **Reachable after it verifies.** A TREE publish, observed by a reader that fetches the head and then the root's
  signature at the publisher's pointer with nothing carried → the signature is found on the first head the reader
  sees, under any publish timing. **Control:** the order reversed (bind the head, then keep) → a reader can see a head
  whose signature is `404`. Driven at the same site for an IDENTITY cert synced to a contact: every read of the cert
  verifies. **Satisfaction mode** (`GUIDE-CONFORMANCE` §5.2b.1, *no knob exists*): no conformance client can hold a
  peer between its keep and its bind, so a wire row passes a peer with the wrong order nearly every time. This row is
  in-process at each implementation, with a declared exclusion, and the reversed order (bind, then keep) executed as
  its mutation and dated. It is not a wire row.
- **An extension writes no signature path.** An extension that keeps a signature does so through
  `system/signature:keep`; its declared scope names no `system/signature/` path. Driven by reading the extension's
  declared scope at install.
- **SUBSTITUTE keeps its source's signature.** An entry configured with the source's signature carried → at a later
  consultation with nothing carried, the entry is used.
- **Carried, not stored.** An attestation whose signature is carried in `included` and absent from the tree →
  verified. **Control:** neither carried nor stored → not verified.
- **A leftover `algorithm` member is ignored.** An attestation whose stored signature carries an `algorithm` member,
  any value → verified.
- **REGISTRY's proof is carried.** A `register-request` with the registrant's proof carried in `included` and
  nothing at any pointer → accepted. **Control:** the same proof written at the issuer's pointer for the request and
  not carried → `401`, and nothing is published. The same pair for `renew-request` and `revoke-request`.
- **Creating stores the entitled signers only.** `attestation:create` carrying the attester's signature and a second
  signature over the attestation by a fresh key → afterwards the attester's signature is at its pointer and the fresh
  key's is not.
- **ENCRYPTION Tier B.** A Tier-B carrier whose attestation names the recipient as `attester` but is not signed by it
  → not a candidate, and resolution falls through.

## Amendment log

- **DRAFT 1, 2026-10-23.** Replaces the declined
  `PROPOSAL-A-MERGE-WRITES-AN-INVARIANT-POINTER-ONLY-THROUGH-THE-PREDICATE-AND-TWO-SIGNATURES-THERE-ARE-NOT-A-CONFLICT`
  with the items that survive core C.
- **DRAFT 2, 2026-10-25.** From the conformance anchor's review of core C (F178, F179) and a full sweep of `specs/`
  and `guides/` for every reader of a signature, every *"bound by the dispatcher"* sentence and every dispatch on
  `algorithm`. Item 1 now checks `target` and `signer` on every candidate, which DRAFT 1 did only for carried ones,
  and verifies over the asked hash rather than the signature's own `target`. New: the §0 rule, the creating-operation
  bound (§1), the guide sites, the extension standard (item 6), ENCRYPTION, ROUTE, RELAY, GROUP and TREE. REGISTRY §6a.6
  examined and left unchanged. *Lands with* core C.
- **DRAFT 3, 2026-10-25.** From the reference implementation's build and the conformance anchor's measurement and
  review. The §0 rule becomes **the fields locate, the math judges** (core C DRAFT 3), and gains its second
  paragraph: a statement that changes whether another counts is read the same way. **Absorbs A-1** of
  `PROPOSAL-A-SIGNED-STATEMENT-COUNTS-ONLY-WHEN-ITS-SIGNATURE-DOES` as items 15–18, widened to IDENTITY §3.6 step 3
  and to the chain walk, which becomes existential (a lowest-hash pick let a correctly signed foreign attestation
  break a genuine chain). Entitled signers are the set in effect for the statement (QUORUM §3.3's previous set for a
  superseding publish). Item 19: SUBSTITUTE, the reader DRAFT 2's sweep missed. Items 20–24, from §2a's sweep:
  stored authority keeps its chain (COMPUTE, ruled here rather than left open; SUBSCRIPTION; INBOX), a published
  statement's signer keeps its own (ROUTE, RELAY, ENCRYPTION, SUBSTITUTE's manifest), sync surfaces carry signatures
  (IDENTITY, GROUP, QUORUM), ATTESTATION §6.1–§6.3 agree with §0, stale wording. §2a: every extension's answer to item
  6, which is the closing measurement for F179. `algorithm` is removed, not ignored. The relabel and not-found rows
  move here from core C.
- **DRAFT 4, 2026-10-25.** From the reference implementation's build of DRAFT 3, which held items 19–23: each needs a
  write in the signer's namespace that no extension's capability can honestly make. Core C DRAFT 4 adds
  `system/signature:keep`. It verifies, stores at the pointer the fields name, and authorizes on the operation, and a
  kept signature lasts while its target is held. Items 2, 19–21 and 23 now **keep**. Item 22 no longer widens the
  sync surfaces into other peers' signature paths, because the receiving side keeps what it relies on. Item 6:
  *how long* is the target's lifetime, and an extension keeps only through `keep` and declares no scope under
  `system/signature/`. **Item 18** read literally refused every revocation (a revocation is not an identity kind,
  and `identity_topology_for` has no case for it). It now counts a revocation verified as its `attesting` party's
  statement, K-of-N for a quorum, from an authorized revoker. §4 adds the two-keeper and no-signature-path rows.
- **DRAFT 5, 2026-10-25.** From the reference implementation's build of core C's `keep`, and core C DRAFT 5. Every
  `keep` supplies the identity `signer` names, and `keep` stores it: item 6 says so for every extension, item 20 no
  longer stores the chain's `system/peer` entities as a separate step, and item 22's receiving side obtains the
  identities with the signatures and stores the statement before keeping them. §4 adds the row a SHA-256-form signer
  drives.
- **DRAFT 6, 2026-10-25.** From the reference implementation's build of DRAFT 4 (R-1). Item 11: REGISTRY's ownership
  proof travels with the request and is read from `included` only. The issuer cannot hold the request before it
  arrives, so the proof cannot be kept ahead of it, and the only pointer copy would be a write the core says not to
  grant. One road, so two issuers answer one request the same. §4 adds the carried-proof row and its control. Core C
  DRAFT 6's *held* (a binding or a declared retention) is what items 20 and 22 store into.
- **DRAFT 7, 2026-10-26.** Follows core C DRAFT 7 item 2 (F188): §0's rule says what a candidate in `included` is,
  and nothing else carried is one. §4 gains the carried-relabel row core C §6 assigns here.
- **DRAFT 8, 2026-10-26.** From the conformance anchor's review of DRAFT 7 (F193, F194). Item 6's rule is stated for
  what it governs, a signature stored at a pointer, and an extension that declares a retention names its end. Item
  20 no longer calls CONTINUATION the model: its §3.2 step 5 persists to the content store, which neither is held nor
  reaches a pointer, so CONTINUATION becomes a site, and each site names the event that ends its authority. Item 21:
  the signer keeps through `keep`. Item 22: *bound*, not *stored*. Item 25: the *kept already* sites keep through
  `keep`, and SIGNALING's ledger is not a pointer write. §2a follows.
- **DRAFT 9, 2026-10-29.** From the reference implementation's build of DRAFT 8. Item 25 kept TREE's root *"once the
  head pointer is bound"*, which is the order the reference implementation had measured as a defect and fixed: a
  reader that sees the head first memoizes a snapshot without the signature. Item 6 now states the rule once, a
  statement is not reachable before it is verifiable, and items 21, 22 and 25 follow it: item 22 had bound a synced
  statement before keeping its signatures. Item 6 also says what ends a retention: the authority is no longer bound,
  whether by its own operation, a removal or a replacement, with the release after the write. Retaining a replaced
  chain until the path's authority ends grows with every renewal. §4 adds *a retention ends at its event*, the row
  that fails a peer that never releases, and *reachable after it verifies*. §4 also adds *a quorum's revocation
  counts at every reader*: no row drove a quorum's own revocation past liveness, and a reader that refused it through
  a second path passed while its liveness said live.
- **DRAFT 10, 2026-11-01.** From the reference implementation's build of DRAFT 9 and the five readings it filed. Item
  26: a quorum's statement verifies as the quorum's by default, through a verifier QUORUM registers with ATTESTATION;
  item 15's *"narrow it, never widen it"* is restated as what it protects, because read literally it forbade the only
  correct check for a quorum's revocation, and a reader that cannot verify a revocation answers *live*. Item 27: a
  resolver's output is not cached, because a cached resolution keeps counting a revoked member controller. Item 28:
  `configure` with no live controller is `200`, `caps: []`. Item 6: a retention is decided per target, so a rebinding
  that keeps its chain releases nothing. §4: the satisfaction mode of *reachable after it verifies*, and four rows.
  §3: a quorum's statements across its own membership changes, pre-existing and open.
- **DRAFT 11, 2026-11-02.** From the reference implementation's build of DRAFT 10. Item 29: item 26 judged a
  statement about a quorum's own update over `current_signer_set`, whose answer depends on that statement, and the
  recursion did not terminate. The set is now read from the event the statement is about. Entitlement is tested
  before any verifier runs, §5.2's bound spans the hop with *visited* meaning *in progress*, and a failing member
  voids its own slot rather than the set, so no member holds a veto over its quorum. Item 30: §4.2 trusted every
  bound update as validated on arrival, and nothing validated it. The walk now verifies, and the cache is a contract
  on answers, which makes a late-signed update take effect. Item 31: with unsigned updates out, ATTESTATION's
  default fork tie-break was the remaining road for a replaced set to take its quorum back, so a fork determines no
  set. §4: nine rows. §3: recovering a forked quorum, open.
- **DRAFT 12, 2026-11-02.** From three implementations' builds of DRAFT 11 and the conformance anchor's review of items
  26 and 27. Item 32: `find_live_head` kept only a live successor, and a successor with a live successor is never
  live, so a chain of three answered `null` and the landed TV-A4 could not pass; it now follows a successor that heads
  a branch, which also keeps a retired set's revocation from rolling a quorum back. Item 33: a quorum's revocation of
  its own event is final, because reversing it hands the quorum to a set that withdrew. Item 34: item 22's keeper is
  defined by its order and keeps for the resolved set. Item 35: the walk to a current controller verified nothing it
  kept, and an unsigned cert named a member's controller. Item 36: `configure` ignores an unverified controller, and
  `403 controller_invalid` is retired. Item 37: a cache is optional. Item 38: `409 quorum_chain_forked`, and
  `quorum:verify` answers a fork with a reason. Item 39: a set is resolved once. Item 40: an ambiguously claimed party
  fails closed, and a peer is judged by its key. §0: liveness is not validity. §4: ten rows.
- **DRAFT 13, 2026-11-03.** From three implementations' builds of DRAFT 12 and their readings of items 32 and 34.
  Item 41: §6.3 compared an initial publish with a resolved set, and §3.3 pins a successor to the publish's
  `signers`, while item 29 resolved them again. A publish now names keys and nothing resolves it, so IDENTITY §9.4's
  cached anchor needs no mode. A first publish is judged by the current set, not the entity's, and the initial
  comparison is over sets. Item 42: a keeper selects from what the same write binds as well as what is bound, so one
  write's bind order changes nothing kept. Item 43: the walk's successor check does not recurse, because item 26
  judges a quorum's successor over its predecessor's set. §4: the control of *a retired set cannot roll the chain
  back* runs on its own chain, and five rows.
