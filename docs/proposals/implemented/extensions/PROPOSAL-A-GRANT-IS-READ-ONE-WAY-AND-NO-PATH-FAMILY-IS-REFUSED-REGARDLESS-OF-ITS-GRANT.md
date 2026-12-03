# PROPOSAL — a grant is read one way, and no path family is refused regardless of its grant

**Proposes:** removing every rule in `EXTENSION-INBOX`, `EXTENSION-CONTINUATION`, `EXTENSION-SUBSCRIPTION`,
`EXTENSION-REVISION`, `GUIDE-CAPABILITIES` and `GUIDE-INSPECTABILITY` that refuses a path family to a grant that covers it.
**Status:** **FOLDED 2026-11-22** into EXTENSION-INBOX 5.15, EXTENSION-CONTINUATION 1.32, EXTENSION-SUBSCRIPTION 3.22,
EXTENSION-REVISION §12 (stays 3.16), `GUIDE-CAPABILITIES` §10 and `GUIDE-INSPECTABILITY` §3.4.1 and §9 #7. It removed rules
and added none, and the one build it undid had been measured (§4). It is now a design record.
**Tier:** extensions + guides. **Core:** untouched. Core §3.6 already gives every grant dimension `{include, exclude}`,
and nothing here needs a core sentence.
**Moves:** `EXTENSION-INBOX` §11 · `EXTENSION-CONTINUATION` §6.5 · `EXTENSION-SUBSCRIPTION` §7.4 ·
`EXTENSION-REVISION` §12 · `GUIDE-CAPABILITIES` §10 · `GUIDE-INSPECTABILITY` §3.4.1, §9 #7.

## §0 The ruling

> **What a principal may do at a path is what its grant says, read the one way the core reads every grant (core §5.2,
> §5.4).** No path family, under `system/` or anywhere else, is refused to a grant that covers it. A grant that
> reaches somewhere its author did not mean is fixed in the grant: an `exclude`, a narrower `include`, or a grant not
> issued. **"Operator-class authority" is withdrawn**, and so is every refusal that rests on it.

Broad grants stay a hazard, and the guides say so as guidance to whoever writes grants. A peer that refuses more
than its grants allow does so as local policy (core §5.10, Layer 2). It is never a conformance requirement and never
a check row.

## §1 The defect: a second permission system, in four specs and two guides

`GUIDE-CAPABILITIES` §10 defines a chain as *operator-class* for a path family when it roots at the bootstrap identity
and every link names the family literally. *"Wildcard tokens that happen to match a sensitive prefix via `*` are NOT
operator-class."* Six homes then refuse a subscription without it, **"regardless of granted scope"**:

| home | mood | families |
|---|---|---|
| `EXTENSION-INBOX` §11 | MUST refuse | `system/inbox/*` |
| `EXTENSION-REVISION` §12 | MUST refuse; a pattern MUST carve the subpaths out, or the grant MUST enumerate them | `system/revision/{H}/conflicts/*`, `remotes/*`, `config`, `system/revision/config/merge/*` |
| `EXTENSION-CONTINUATION` §6.5 | MUST NOT propagate; SHOULD refuse | `system/continuation/*`, `system/runtime/chain-errors/*` |
| `GUIDE-CAPABILITIES` §10 | MUST refuse; SHOULD refuse regardless of scope | `system/capability/*` |
| `GUIDE-INSPECTABILITY` §3.4.1 | SHOULD refuse | `system/runtime/*`, `system/continuation/*` |
| `GUIDE-INSPECTABILITY` §9 #7 | the vocabulary: *local-namespace* = MUST NOT propagate via subscriptions | every family declared with it |

`EXTENSION-SUBSCRIPTION` §7.4 declares `system/subscription/*` local-namespace and calls a subscription on it *"NOT a
sanctioned discovery mechanism"*, which reads as the same refusal without saying who refuses.

**So the same `*` grant means two things depending on the path it lands on.** That contradicts the corpus's own rule:
`EXTENSION-TREE` §8.7 says *"being registered under `system/*` grants no special tree privilege: the prefix is
organizational, and a handler's authority is its grant."* It also contradicts the reader's only road to knowing what
they may do. **A principal learns its authority by reading its grant.** Under these rules it also has to read six
documents to learn which paths read the grant differently.

§10 also disagrees with itself. Its prose admits a single-hop root grant that directly authorizes the operation on
the target, which an owner's root `*` grant is. Its pseudocode admits only literal naming at every link,
and that is what was built (§4).

## §2 From first principles: the threat is real and the carve-out does not answer it

The stated threat (`GUIDE-CAPABILITIES` §10): *"a `system/capability/*` subscription would let a downstream peer
harvest signatures + tokens that were never explicitly delegated to it."* The table above it calls a token a *"bearer
instrument … cross-peer leak via inspect = capability escalation."* Taken one step at a time:

1. **A token is not a bearer instrument.** Core §5.2 `verify_request` refuses any request whose author is not the
   leaf's `grantee` (step 3: *"the cap must be granted to whoever presents it"*). Holding a token's bytes authorizes
   nothing. **Reading one discloses its scope**, which is a confidentiality fact, and confidentiality is decided by
   the reader's grant.
2. **The carve-out does not stop the read.** Every one of the six homes refuses a *subscription*. Under the same `*`
   grant, `system/tree:get` on `system/capability/…` is authorized, because core §6.3 reads the grant and nothing else.
   A rule that refuses the change feed and serves the value closes nothing. It only makes the grant harder to read.
3. **The grant already expresses the intent.** Core §3.6: *"Grants may include `exclude` patterns within scope
   fields … to narrow scope."* A grant that reaches everything except a family is
   `resources: {include: ["*"], exclude: ["system/capability/*", "system/inbox/*", …]}`. Core §5.6 attenuation means
   every delegate of that grant inherits the exclusion, so the *"wildcards proliferate through delegation"* rationale is
   answered by the grant at its root. **And the exclude binds every operation, `get` included,** which the carve-out
   never did.
4. **The remedy for a grant that is too wide is the grant.** A peer that delegates `*` to a third party has granted
   everything. The protocol's job is to make that grant mean exactly that, everywhere, so the author can see what they
   did. Patching it for four families teaches the reader that `*` does not mean `*`, and leaves the other families as
   they were.

**Remove-one.** Take away the carve-out and the threat is answered by (1) and (3), at every operation instead of one.
Keep it and no hole closes (2), while the owner's own windows go dark (§4).

## §3 The text, verbatim

**`EXTENSION-INBOX` §11, the *Local-namespace* bullet, replaced:**

> - **Local-namespace** for stored write-ahead entities at `system/inbox/*` after arrival: they are this peer's
>   working state and no operation of this extension carries them to another peer. Reading or subscribing to them is
>   authorized by the reader's grant, as at every path. A grant meant to exclude inbound traffic says so with an
>   `exclude` (ENTITY-CORE-PROTOCOL.md §3.6). A grant over `system/inbox/*` reads every inbound delivery, so it is
>   issued with that in mind.

**`EXTENSION-CONTINUATION` §6.5, its second paragraph replaced:**

> Per §9 #7: **local-namespace** for both `system/continuation/*` and `system/runtime/chain-errors/*`. These path
> families are per-peer operational state: no operation of this extension or of `EXTENSION-REVISION` carries them in a
> version or a sync. Reading or subscribing to them is authorized by the reader's grant, as at every path.

The paragraph's *"canonical declaration"* sentence stays. The *"Per the privacy-and-cross-peer-observability audit"*
line goes, because it cites a document the reader cannot reach.

**`EXTENSION-SUBSCRIPTION` §7.4, the first *Per §9 #7* bullet replaced:**

> - **Local-namespace** for subscription entity state at `system/subscription/{id}`, held at the server peer. A
>   subscription on `system/subscription/*` is authorized by its grant like any other, and a grant over it discloses
>   every subscriber, so it is issued with that in mind.

The closing *"Per `proposals/implemented/AUDIT-…`"* line goes for the same reason.

**`EXTENSION-REVISION` §12, the *Local-namespace* bullet's last sentence replaced:**

> These MUST NOT be carried in version snapshots. Reading or subscribing to them is authorized by the reader's grant,
> as at every path.

The data-model rule stays: a version snapshot does not carry conflicts, remotes or configuration (§2.2). That is what a
version *is*. It is not a rule about who may read.

**Versions:** `EXTENSION-INBOX` 5.14 → 5.15 · `EXTENSION-CONTINUATION` 1.31 → 1.32 · `EXTENSION-SUBSCRIPTION` 3.21 →
3.22. **`EXTENSION-REVISION` stays at 3.16**: 3.17 is the number already announced for the kept-version fold, and this
edit removes a refusal that no seat built at a REVISION path.

**`GUIDE-CAPABILITIES` §10.** The *Local-namespace* bullet becomes the grant-writing guidance below. The
*Operator-class authority* definition, its pseudocode, its *Why this shape* and its *Implications* list are removed. The
two L3 rendering bullets lose the term and say what a viewer sees: what its grant reads. The token row's rationale is
corrected per §2 item 1.

> - **Local-namespace.** Capability state is this peer's: nothing propagates it except a chain carried in an
>   envelope. **Who may read or subscribe to `system/capability/*` is decided by their grant, as at every path.** A
>   grant that should not reach it says so: `resources: {include: ["*"], exclude: ["system/capability/*"]}`, and every
>   delegate inherits the exclusion (ENTITY-CORE-PROTOCOL.md §5.6). **Do not delegate a `*` grant that does not
>   exclude the families you mean to keep.** The same holds for `system/inbox/*`, `system/continuation/*`,
>   `system/runtime/*` and `system/subscription/*`.

**`GUIDE-INSPECTABILITY` §3.4.1:** the sentence *"Subscription handlers SHOULD refuse … operator-class authority"* and
the *"Substrate enforcement … reserved for v1.3+"* sentence become *"Observing them, by `get` or by subscription, is
authorized by the observer's grant, as at every path. A grant that should not reach them excludes them."*

**`GUIDE-INSPECTABILITY` §9 #7, the *local-namespace* row:**

> | **local-namespace** | Path family is per-peer working state. No operation of the declaring extension carries it to another peer in a version, a sync or a delivery. Who may read it, or subscribe to it, is decided by their grant, as at every path. |

## §4 What it did, measured

One reference kernel built §10's pseudocode, then widened it so that any pattern **covering** a family (`*`, `/*`,
`/*/*`, `/{P}/*`) answers `403 sensitive_path`. That code is declared nowhere in this corpus. An application host
measured the result at that kernel's release candidate: the SDK's owner self-cap (a root grant from the peer's own
identity, scoped `*`) is refused `/{P}/*` and served `/{P}/app/*`. **The owner's own windows cannot watch the owner's
own tree**, and seven of the host's subscriptions go dark. The other two reference kernels built no carve-out. No
check row drives one.

**What an implementer changes:** a seat that built a family refusal removes it. A subscription is authorized by
`check_grant_covers` over its pattern, the caller's excludes and the grant's excludes, as core §5.2 already says.
Nothing new is built.

## §5 This reopens no hole

Read against the release line *"every known confidentiality or authority hole at the tip, closed"*: removing the gate
reopens nothing, because it closed nothing (§2 item 2). A `*` grant that reaches `system/capability/*` is that grant
doing what it says. The hazard is the grant's, and the guidance in §3 is where it is named.

## §6 How it got in

The definition reached `GUIDE-CAPABILITIES` in the repository's initial import. Its source is a pre-split audit in
the legacy archive (`v7.0-core-revision/proposals/implemented/AUDIT-PRIVACY-AND-CROSS-PEER-OBSERVABILITY`), which is
not in this tree. The audit's own text shows three steps:

1. It starts from *"bearer instrument … would let a holder authorize EXECUTEs"*, which the core's grantee binding
   makes false.
2. It says the inbox refusal was already implied by the discipline of how capabilities are granted, which means the
   grant already answered it, and it lifts that implication into a separate refusal.
3. It reserves substrate enforcement *"for v1.3+ if convention proves insufficient"*. The MUST in `EXTENSION-INBOX`
   went further than its own source.

**The route was a guide definition cited as normative by four specs.** No proposal in this tree carried it, so no
review asked the question in §2. Two checks now stand in that road. `spec provenance` gates every edit under `specs/`
on a named proposal, which is why this document exists. And `EXTENSION-TREE` §8.7's *"a handler's authority is its
grant"* is the test any future family rule is read against: **a rule that refuses a covered path regardless of grant
contradicts §8.7 and does not fold.**

## §7 Conformance

**No row is added.** A check that a covered subscription is *served* is the ordinary positive half of subscription
authorization. A check that a family is *refused* under a covering grant is withdrawn wherever it exists. A seat may
keep a local refusal as Layer-2 policy. A conformance run against such a seat records it as a policy refusal, never
as a protocol answer.

## §8 Review — the seven questions

1. **Rules.** −1 MUST in `EXTENSION-INBOX` §11 · −2 MUST in `EXTENSION-REVISION` §12 (the data-model MUST stays) ·
   −1 MUST NOT in `EXTENSION-CONTINUATION` §6.5 (rewritten as a statement of what the extension carries) · −1 SHOULD
   there · −1 MUST and −1 SHOULD in `GUIDE-CAPABILITIES` §10 · −1 SHOULD in `GUIDE-INSPECTABILITY` §3.4.1 · one defined
   term removed. **No rule added.**
2. **Remove-one.** §2.
3. **Derivation.** Core §3.6 (`exclude`), §5.2 step 3 (grantee binding), §5.6 (attenuation), §5.10 (Layer 2 is local);
   `EXTENSION-TREE` §8.7.
4. **Defect first.** One seat built it and broke its own owner's subscriptions. A second seat measured that and filed.
5. **The ledger.** As item 1.
6. **Reduction.** One reading of a grant instead of two. Six documents fewer to consult to know what a grant does.
7. **Band.** A: authority invariants.
