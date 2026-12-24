# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project aims to follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

Development lands on `dev`; `master` carries the last release.

## [0.11.0] — 2026-12-22

### Added

- **`specs/extra-extensions/EXTENSION-HOST-FILESYSTEM.md` v0.8 — the host filesystem at `host/filesystem/{root}/`.**
  It carries `DOMAIN-LOCAL-FILES`' surface under the new prefix, reviewed. **Since v0.6, so that a lost event or a
  restart never rolls a file back or brings a deletion back:** a handler that cannot show it received every tree change
  under a root reconciles the root from state, after a dropped event, a refused delivery and at every start; a write it
  missed is pending for nobody and guards its path, and a deletion it missed is applied as a reverse delete (§5.7).
  What this peer last saw on its disk survives a start (§5.6). An event for a directory is not evidence for each file
  under it: what it removes is reconciled as an enumeration, under the hold (§6.2, §6.4). A root's own state, including
  what a reverse delete keeps for recovery and an identity marker, is at `.entity/host-filesystem/` under the root, and
  no host serves that pair at any depth; `.entity` alone is not reserved, and a directory holding the pair is never
  empty (§2.5, §5.4, §8.4a). Rows `HFS-25` to `HFS-28` (§10.5). **Since v0.5:** an absence from an
  enumeration is evidence only against an entity this peer saw on its own disk at that path, so a delivery a read-only
  root never wrote is neither unbound nor counted toward a hold (§6.4). Unconfiguring a root unbinds nothing, and the
  root answers `404 root_mapping_not_found` from the removal, not from a restart; what a peer may collect is declared
  in the new §9a. Rows `HFS-23`, `HFS-24` (§10.5). **Since v0.4:** a request naming a path that
  is not NFC is `400 malformed_resource`, and one the disk cannot hold apart from another entry is `409 conflict`, never
  `404`; of two disk names that collide, the first in bytes order is bound (§8.5a). A pending reverse write runs once
  its bytes are admitted for its writer, signalled by whatever stores them; a pending entry restored after a restart
  guards its path and fails closed (§5.3, §5.6). A peer that omits `watch` passes `HFS-8` by answering `501` (§10.5).
  **Since v0.3, so that a root that comes up
  empty deletes nothing:** writing a root's configuration records the root's identity, and an enumeration of a directory
  of another identity (a mount point with nothing mounted, a directory recreated at the old path) unbinds nothing and
  reports `root_identity_changed`; `watch` on such a root answers `409 conflict` (§2.5, §4.5, §6.4). A completed rescan
  unbinds what is gone, and a walk that fails anywhere unbinds nothing (§6.4, §10.2). An enumeration that would unbind
  every file of a root, or more than `max_unbind_fraction` of them, is held until the owner writes `confirm_hold`
  naming the handler's `hold`; a re-hold of the same set keeps its `hold` (§2.6, §6.4). A deletion that arrives from
  another peer keeps the file for recovery, and only when the disk holds what the tree deleted; a file
  that differs, or that cannot be compared, stays and is reported as a conflict (§5.4). **Since v0.2:** a refusal by the operating
  system is `403 filesystem_refused`, never `404` and never silent (§4.0); `list` pages in a normative order (§3.4, §4.2);
  a write is atomic (§4.3); a reverse write waiting for bytes runs when they arrive (§5.3); a disk-state record that
  never travels holds pending writes, refusals and name collisions (§5.6); unchanged bytes are not a write, and nothing
  is unbound on a disk view that could not be completed, so an unplugged drive deletes nothing (§6.2, §6.4); names are
  bound NFC (§8.5a); `watch` reports `"active"` only after it enumerated the root (§4.5). It adds: a root is a named directory, one
  lowercase segment under `host/filesystem/`, and may be any directory, the filesystem root included (§2.5); a request
  is admitted by the core's check of its capability, and the extension adds no admission rule (§7.1); what no root
  serves is an exclusion list whose contents are chosen by whoever configures the peer, refused as a path outside the root (§8.4), with
  guidance on what to list, the peer's own state first (§8.5); `watch` names its root as its resource (§4.5); `exclude`
  and `include` filter listings and the watcher and refuse nothing (§2.5).

### Changed in ways that can break an existing caller

- **`EXTENSION-TREE` 4.21: `put` answers the hash now bound at the path** (§2.2), `ZERO_HASH` after a removal, as a
  `system/hash` (`ENTITY-CORE-PROTOCOL` 0.8.4.19 §6.3). The row read `→ ()`; an implementation that answered a map
  carrying the hash answers the `system/hash` itself.

- **`EXTENSION-TYPE` 1.5: `validate`'s request names its type in `type_name`, where it was `type_path`.** A caller that
  sends `type_path` has it ignored, and the entity's own type is used. `system/type/validate-request`, `validate-result`
  and `violation` are the core's types (`ENTITY-CORE-PROTOCOL` §3.10), and each section names that home (§8.3–§8.5).

- **A stored token is verified at each use on the same peer too** (`EXTENSION-CONTINUATION` 1.34 §3.6,
  `EXTENSION-INBOX` 5.17, `EXTENSION-SUBSCRIPTION` 3.24). A dispatch to a local target does not pass through the
  receiving peer's request verification, so the handler verifies the stored token itself, from what was persisted: its
  chain, every link's revocation and validity, and its root's issuance record. A revoked continuation, delivery or
  subscription token is now refused on the same peer as it is across peers. Rests on `ENTITY-CORE-PROTOCOL` 0.8.4.10.

- **`EXTENSION-ROLE` 2.11: a role mints only under a caller's capability, and refuses at issue what its holder could
  not use.** A role definition or assignment written by `tree:put`, or arriving by sync, mints nothing and triggers no
  cascade; the optional observer route is gone (§4, §8.2, §9.6). `delegate` refuses a delegation whose chain caveats
  would refuse its recipient at every use, `403 capability_denied`, or `403 capability_expired` where the chain's ttl
  leaves it no lifetime (§5.6 step 5a). A caveat on the caller's own chain that denies the mint refuses `define` and
  `re-derive` whole, before anything is written (§5.5). `define` answers an unreadable grant, a `peers` template among
  them, `400 invalid_request`, where it answered `403 scope_exceeds_authority` (§9.6). The handler declares the grant its
  own writes need, and writes revocation markers through `system/capability:revoke` (§4.1, §6.1). Rests on
  `ENTITY-CORE-PROTOCOL` 0.8.4.18's rule for a mint at a caller's request. `GUIDE-ROLE` 1.1 drops the observer route.

- **`EXTENSION-REVISION` 4.0: each path is decided by its own writes, going in decides nothing, and a conflict
  travels in the version.** The merge no longer combines two heads against a common ancestor. A path's state is a
  function of its frontier, the writes to it that no later write to it descends from (§3.5). Going in is the sync merge,
  whose version is `{root, parents: sorted(cover), derived: true}`: peers holding the same writes hold one version in
  any order and any topology, and no write is lost (§3.6). What breaks:
  - **The version entry gains `derived`** (§2.1), and a version's place in history is its cover (§3.4). Before going
    in, a peer checks each derived version's root and each version's records, and answers `409 derived_mismatch` on a
    difference; a receiver computes a derived version's tree instead of fetching it (§3.7).
  - **A conflict is a record inside the prefix**, at `.conflicts/{path}`, shaped `{path, frontier, shown}`, and every peer
    holding the version shows it (§2.2). The peer-local store at `system/revision/{H}/conflicts/`, the record's `base`,
    `local`, `remote`, `strategy`, `caller_side`, `version_local`, `version_remote` and `supersedes`, and a fast-forward's
    own conflicts are gone. `.conflicts` at a prefix's top level is reserved. A person closes a conflict by writing;
    `resolve` admits only an entity the conflict shows, ends what it shows and never an edit, and mints nothing (§4.4.5).
  - **The rule record is read from the merge's own state at `.merge-rule`**, not from a merge base (§2.3a). Peer-local
    merge configuration and handlers no longer decide inside a merge: a peer's own resolution is a separate version on
    top, and it never overrides a resolution (§5.1). The default field merge reads every concurrent write as a set (§5.2).
  - **A per-call strategy makes a merge a person asks for**: the sync merge, then that person's decisions, each a write.
    A per-call value never reaches a path the sync merge decided, and in sync or ahead nothing is decided (§5.1).
  - **`cherry-pick` and `revert` take `strategy`** (`source-wins` or `target-wins`), answer `undecided` with no version
    where a path needs a decision and none was given, record no conflict, and mint nothing where nothing changes
    (§4.4.16). `cherry_picked_with_conflicts` and `reverted_with_conflicts` are gone.
  - **`commit` keeps the live tree's records in step** with the version it answers, also when it finds the head already
    there, and is refused whole where the caller may not write a record; auto-version binds no record (§2.2, §6.1).
  - **Gone:** the merge base for `merge` (`find-ancestor` keeps it, §3.3), the order at a path and `merge_order`
    (config V4 retires), *Two heads with one root* as a separate rule and `converged_identical`, and §7.2's
    conditions (a)–(g). Rows: §11.2a retires or restates the rows that tested these, and adds the new design's.
- **`EXTENSION-REVISION` 3.23: `remote_prefix`'s default is `prefix` as the caller gave it, resolved at the remote.**
  A client-mode `fetch`, `pull` or `push` with no `remote_prefix` sends the caller's `prefix` unresolved. A peer-relative
  prefix names the remote's own subtree at that path, and an absolute one names that path as the remote holds it
  (§4.4.6, *The remote's prefix*). The `push` pseudocode had resolved it first, which named the remote's copy of the
  caller's subtree. New row `REV-REMOTE-PREFIX-AS-GIVEN` (§11.2a).
- **`EXTENSION-REVISION` 3.22: `since` names what the caller holds, a version asked for by name is served, and
  `checkout` leaves an uncommitted change in place.** `fetch`'s `since` now excludes each member and every version
  reachable from one by parent links. Read by *at or behind*, it withheld a cross-link whose content the caller held
  while the caller did not hold the cross-link itself, and the caller could recover it only by fetching the whole
  history again (§4.4.6). A version listed in `frontier` is returned even when it is behind `since`, and the walk from it
  still stops there (§4.4.6). `checkout` binds each path only where the live value is still the committed head's, so a
  write made before or during a checkout stands and the next version records it; it never refuses for uncommitted
  changes (§4.4.12). A caller that relied on checkout discarding uncommitted changes must now discard them itself.
  New rows `REV-SINCE-BEHIND` and `REV-FRONTIER-BEHIND-SINCE`, and a second arm of `REV-CHECKOUT-LEAVES-A-LIVE-WRITE`
  (§11.2a). `GUIDE-REVISION` 1.5 says the same; `SDK-EXTENSION-OPERATIONS` 0.19 marks its checkout-safety question
  answered.
- **`EXTENSION-REVISION` 3.21: a merge decides from content, never from a version hash, and a version is placed by the
  content versions under it.** With three or more peers, which edit kept a conflicted name, and the merge base on a
  criss-cross, depended on version hashes, which record the order merges ran in, so a mesh could keep flipping one
  path. Under `deterministic` the entity with the smaller content hash is now `local` at a path (§4.4.4, *The order at
  a path*); `source-wins` and `target-wins` are fixed picks from content. A criss-cross merges against a virtual base
  whose inner merges decide nothing (§3.3). A delete against an edit left open binds the edit, and `keep-both` never
  ranks a deletion marker (§2.3). A transcription's check and binding at a path are one step (§4.4.4 invariant (2)).
  **Wire change:** `fetch-params.since` is a list; a member the responder cannot place is dropped alone, and `pull`
  passes the content versions under its remote pointer, so a follower is no longer re-sent history it holds (§3.4,
  §4.4.6, §4.4.8). §7.2 states what a pairwise merge costs under `manual`. New rows in §11.2a. `GUIDE-REVISION` 1.4 and
  `GUIDE-REVISION-AUTO-VERSION` 1.4 teach it.
- **`EXTENSION-REVISION` 3.20: two heads with one root go in by one version named by the content versions under
  them.** Two peers following each other used to keep minting versions with identical files when each read the
  other's head one merge late, or, in the other reading of the text, to keep the higher head and drop one side's
  versions from the history. A merge of two diverged heads with one root now moves head to the content versions under
  both that nothing else under them descends from: their one member, or one version whose parents are exactly those.
  Two peers covering the same content hold the same head, and a head moves only when new content arrives
  (§4.4.4). `converged_identical` names `version`, the head after (§4.5). `commit` writes no version for an unchanged
  root (§4.4.1). New rows `REV-SAME-ROOT-ONE-CROSS-LINK`, `-STALE`, `-KEEPS-LINEAGE`, `-RING`,
  `REV-MUTUAL-FOLLOW-SETTLES`. `GUIDE-REVISION` 1.3 and `GUIDE-REVISION-AUTO-VERSION` 1.3 teach it.
- **`EXTENSION-REVISION` 3.19: a stale transcription applies nothing, and the oscillation branch is gone.** A merge,
  `pull`, `cherry-pick` or `revert` whose head moved first answers `stale_local_head_retry` with **nothing applied**;
  before, its bindings landed and the next unrelated write versioned them. Every writer of a prefix's head is
  serialized against the others, without deadlocking across nested prefixes. `fetch` returns versions in topological
  order. A delete against an edit is always decided by `deletion_resolution` (default `preserve-on-conflict`: the edit
  is kept and no conflict is written), including where a rule record matches nothing. A revert of a deletion binds the
  path again. **Removed:** `status: "oscillation_detected"`, the config member `oscillation_depth` (a config carrying it
  is not refused; the member is not read) and the error `config/oscillation-depth-below-minimum`. `503
  no_open_connection` is no longer a `pull` answer.

- **A handler answers a request with the first grant entry that admits what the request asks for** (`EXTENSION-QUERY`
  1.13, `EXTENSION-COMPUTE` 3.42, `EXTENSION-SUBSTITUTE` 1.6, with `ENTITY-CORE-PROTOCOL` 0.8.4.16). Each extension now
  states, for each grant term it reads, what a request asks for and whether the term refuses or narrows, and **a present
  limit above the handler's default reads as the default.** What an existing grant answers changes in five ways:
  - **QUERY:** a query names its `scope`. A grant carrying `allowances.scope: "content_store"` no longer makes a query
    that names no `scope` a content-store query: it is a tree query. A content-store grant writes the types it opens to
    pathless reads in the new allowance `content_store_types`, and one that writes them only in `type_scope` is refused
    `403 content_store_requires_types` (which replaces `content_store_requires_type_scope`). A `max_results` above
    `MAX_QUERY_LIMIT` answers `MAX_QUERY_LIMIT`. A named glob `type_filter` that `type_scope` partly excludes is
    refused, where it was filtered. New codes: `400 invalid_scope`, `403 scope_not_authorized`, `501
    unsupported_scope` (a peer that keeps no content-store index).
  - **COMPUTE:** an `eval` or `install` that wants the content-store tier names `content_store_access: true`, and one
    that does not gets no content-store tier, whatever its grant carries; a named ask no entry admits is `403
    capability_denied`. `eval` gains `max_depth`. A grant that set `max_compute_operations` or `max_compute_depth`
    above the peer's default now gets the default, and an entry granting more than the default no longer raises an
    evaluation that does not ask for more.
  - **SUBSTITUTE:** each source the chain consults is its own access. The handler declares `source_peer_id` and
    `substitute_types` as constraint keys, so an entry carrying either is readable, and a grant for several publishers
    writes an entry for each.

- **`DOMAIN-LOCAL-FILES` is superseded by `EXTENSION-HOST-FILESYSTEM` and frozen.** A caller addressing `local/files`
  addresses `host/filesystem/{root}/`; a root's configuration moves from `system/config/local/files/{name}` (with a
  `prefix` field) to `system/config/host/filesystem/root/{root}` (none), and its watcher's to
  `system/config/host/filesystem/watch/{root}`. `watch` takes its root from its resource, not a `root_name` field.
- **`EXTENSION-REVISION` 3.18 — following is `fetch`, going in is `merge`, and two peers merging one pair of heads make
  one version.**
  - **Following binds nothing** (§6.3, now normative): `fetch` with `remote` is client mode, authorized as `pull`, and
    writes only the content store and the remote pointer `system/revision/{H}/remotes/{peer_id}`, keyed by the
    responder's peer id and written only on evidence the remote holds the version. `push` writes it only after the
    remote confirms, and a `push` that cannot send answers `501`. Going in is the follower's `merge`, never the
    remote's choice.
  - **One merge base** (§3.3): the smallest-hash maximal common ancestor. A merge, `pull`'s merge or `find-ancestor`
    that meets a deciding shallow boundary answers `409 shallow_history`; `pull` deepens. `find-ancestor` takes `prefix`.
    `check_relationship` answers `diverged` only from a complete walk, and `status` walks nothing.
  - **A prefix carries its merge rule** in `system/revision/merge-rule` at `.merge-rule` (§2.3a), read from the merge
    base, deciding every path where it exists (no peer-local fallback), and never naming a handler.
  - **A transcription is one act and records one version** (§4.4.4): `merge`, `pull`, `cherry-pick` and `revert` bind
    conditionally with auto-version suppressed for their prefix and advance head last; a stale head is `200
    stale_local_head_retry` with no `version` (`cherry-pick-result.version` and `revert-result.version` become
    optional); an unfinished apply is completed from `system/revision/applying` only under the capability it ran with,
    only for a record the apply wrote, and the proof ends with the record.
  - **`pull` declares `system/revision/pull-params`** (§4.4.8): per-call `strategy`, `deletion_resolution` and the
    three `keep_both_*` fields, also on `merge-params`, validated at call time. It reads every page through
    `fetch-params.frontier`, starts from its remote pointer, and answers a remote-leg failure by party:
    `502 remote_refused` (with `remote_status`, `remote_code`), `502 incomplete_walk`, `503 no_open_connection`, or the
    transport's own code. `remote_fetch_failed` is gone.
  - **`keep-both`** merges field by field first, ranks by `keep_both_order` (optionally read beside the entry), and names
    its copy `{stem}.keep-both-{hex8}{ext}` with `hex8` from the digest (§2.3). The field merge compares a key's
    presence with its value and runs only within one type (§5.2). The conflict entity gains `caller_side` (§2.2), and a
    fast-forward over a merge of one's own head records one's own conflict (§4.4.4).
  - **A config `delete` names its `prefix`** (§4.4.17). The required auto-version excludes are local subtrees, checked
    in the prefix's frame (§6.1): `exclude: ["system/*"]` under `/` is refused. A prefix in another namespace versions.
  - **A retained version is retained whole** (§8.6); `version_retention_window` is gone.
- **`EXTENSION-TREE` 4.20 — a tracked root is keyed by its absolute prefix** (§3.4.1): a peer-relative `project/` is
  stored at `system/tree/root/{self}/project`, and `normalize_prefix_key` is defined there. A prefix not ending in `/` is
  refused where it is configured.
- **`EXTENSION-CONTENT` 3.10** cites a retained REVISION version's closure as live in §6.6, replacing
  `version_retention_window`. `GUIDE-GC` 1.1, `GUIDE-REVISION` 1.1 and `GUIDE-REVISION-AUTO-VERSION` 1.1 follow, and the
  guides' example configs drop the `system/*` exclude that excluded nothing on an application prefix.

### Changed

- **Published documents cite a commit only where a reader can resolve it.** A short commit hash in a specification, a
  guide, a proposal or an exploration that no published history holds is gone: in `specs/` and `guides/` the sentence
  says what was built, and in the design record the hash is replaced by its commit date. Commits in other projects are
  written `project@hash`, and a truncated content hash ends in `…`. `GUIDE-CONFORMANCE` 1.2.1 and `GUIDE-SHELL-FRAMING`
  1.0.1 change no obligation.
- **`EXTENSION-NETWORK` 1.24–1.26.** `minted_capability` names the latest handshake token, not every live one: a mint
  revokes nothing, so overwriting the field ends nothing, and a withdrawal does not read it (1.24, §6.6). A dispatcher
  mode that only took an existing connection (1.25) was withdrawn in 1.26; which of a peer's own dispatches may dial is
  that host's choice.
- **`EXTENSION-QUERY` 1.12** names the authorizing grant entry as the core does: the first entry, in `grants` order,
  that passes the permission check.
- **`APP-CONVENTION-SHARE` 0.3.1.** §3.1 step 2 points at the core for where a member's roots are found, and a naming
  that reports itself incomplete leaves the withdrawal incomplete.
- **`SDK-OPERATIONS` 1.18–1.19.** §2 names the `ext/` namespace; §11.3 follows `EXTENSION-COMPUTE` 3.41: an entity-native
  handler is replaced by registering it again.
- **`SYSTEM-ARCHITECTURE` 0.14** follows the move to `specs/extra-extensions/` (informative; no normative text moved).

- **`EXTENSION-REVISION` 4.2: at a shallow boundary a walk answers only where the history it holds settles the
  state, and a merge handler's answer is one of three.** Of the history below a boundary a walk knows two things: every
  version there is the boundary's ancestor, and where the boundary binds a path, the writes to it at or below the
  boundary are one write binding that, or several. A descent test across a boundary answers yes, no or nothing, and an
  unanswered test is never no. A walk finds a path's state in three cases only; elsewhere it answers
  `409 shallow_history`, naming a boundary chosen from the history alone, so a shallow peer's answer is a deep peer's or
  none (§3.4, §3.5, §8.6). In a peer's own resolution, a handler's `resolved: false` hands the path to the next
  configured entry; any other answer that is not a resolution the peer holds, including a handler the peer does not
  serve, ends the cascade there (§5.1). Rows `REV-SHALLOW-BASE-AT-A-BOUNDARY`, `-DESCENT-UNKNOWN`,
  `-FRONTIER-CUT-AT-A-BOUNDARY`, `-MAXIMAL-PAST-ITS-LAST-MEMBER`, `REV-OWN-RESOLUTION-WHICH-CONFIG`;
  `REV-SHALLOW-RELATION-3` restated.
- **`EXTENSION-REVISION` 4.1: a merge with nothing coming in writes nothing, and an open `.merge-rule` gives no rule to
  any reader.** 4.0 said in one place that the next `merge` keeps the live tree's conflict records in step whether or
  not it moves the head, and in two others that a merge answering `already_in_sync` or `already_ahead` changes nothing.
  It changes nothing: its answer names no version, and going in answers it on most follows. The next `commit` or
  `checkout` keeps the records in step either way, and so does a `merge` that moves the head (§2.2, §4.4.4, §5.1, §6.1).
  While `.merge-rule` is itself held open, the sync merge, a merge a person asks for and a peer's own resolution all
  take the default rule (§2.3a). `GUIDE-REVISION-AUTO-VERSION` 2.1 says the same. Row
  `REV-NOTHING-COMING-IN-WRITES-NOTHING`.
- **`specs/bridge-extensions/` is now `specs/extra-extensions/`** — the directory of every extension outside the core
  set. A bridge (an extension that reaches across to a foreign technology) is one kind there, beside extensions that
  reach the peer's host and any extension that is part of no tier. `DOMAIN-LOCAL-FILES.md` moves with it, unchanged at
  v1.5. Members are named for the namespace they reach: `EXTENSION-HOST-<THING>` (`host/<thing>/`) and
  `EXTENSION-BRIDGE-<TECHNOLOGY>` (`ext/<technology>/`). `SYSTEM-ARCHITECTURE.md` v0.14 §7.1, §13.1.
- **The tree prefix for a bridge's bookkeeping is `ext/`**, where it was `bridge/`
  (`guides/GUIDE-PEER-CONCERNS-AND-NAMESPACES.md` §4.1a; `SDK-OPERATIONS.md` v1.18's pointer). No published
  specification wrote under `bridge/`.

## [0.10.0] — 2026-12-03

### Fixed — ROLE says one thing about a role-derived token's parent, and its examples run

- **`EXTENSION-ROLE` 2.9** (Draft). A role-derived token is a root; the role handler's own grant bounds its lifetime and
  is never its parent. Five sections said otherwise, and a literal reading minted a chain the core cannot link. The
  race mitigation in §6.6 revokes by marker, since unbinding a cap that was readable revokes nothing. An excluded peer at
  first contact receives the core's floor and nothing derived. §10's examples carry the role segment, and §10.5
  excludes and cleans up through the handler. The notice now also lists the delivery and assigner-revocation defects.
  `GUIDE-ROLE` follows. No type, path, operation or error code changes.

### Changed — the identity cluster returns to Draft, and says what is known to be wrong with it

`PROPOSAL-THE-IDENTITY-CLUSTER-RETURNS-TO-DRAFT-AND-SAYS-WHAT-IS-KNOWN-TO-BE-WRONG-WITH-IT`.

- **`EXTENSION-IDENTITY` 3.14, `-QUORUM` 1.6, `-ATTESTATION` 1.9, `-GROUP` 1.6** go to `Status: Draft`, and
  **`EXTENSION-ROLE` 2.8** stays Draft. Each carries a notice before its first section naming its known defects, several
  of them exploitable by a remote party who holds or once held a key. They share one structural source, so they are not
  corrected one at a time: the cluster is under redesign. `SYSTEM-IDENTITY-COMPOSITION` 1.1,
  `ARCHITECTURE-IDENTITY-INFRASTRUCTURE` 1.1, `SDK-IDENTITY-INFRASTRUCTURE` 0.7 and the six cluster guides follow.
- **Removed: a false statement about the core.** IDENTITY §9.5 and §13.4, GROUP §6.5, §7.5 and §12.5, and
  `GUIDE-IDENTITY` §14.3 and §14.5 said that retiring an agent or dissolving a group makes another peer's capability
  chain fail. A capability verdict is a function of its chain and its revocation markers only
  (`ENTITY-CORE-PROTOCOL` §5.10), so it cannot. They now say what does end such a capability.
- **No algorithm, type, path, operation or error code changes.** The core protocol is unaffected.

### Changed in ways that can break an existing caller

A normative obligation moved under an implementation built against the 0.9.0 text: the three changes below.

#### Changed — RL2 is judged in each side's frame, the attestation walk's bound is a MUST, and a retired quorum set cannot sign as the quorum

With core `ENTITY-CORE-PROTOCOL` `0.8.3.32`, under which a mint at a caller's request reads the minted side in the minting
peer's frame and the presented capability in its granter's, and a path is absolute iff it begins with `/`.
`PROPOSAL-POST-0.8.3.31-A-A-MINT-IS-JUDGED-IN-THE-FRAME-ITS-GRANT-WAS-WRITTEN-IN-AND-KEEP-ANSWERS-ONLY-WHAT-THE-CALLER-COULD-READ`,
in `entity-core-protocol`.

- **`EXTENSION-ROLE` 2.6 — RL2 reads each side in its own frame, and its refusal is `403 scope_exceeds_authority`** at
  `assign` and at `define`. Reading both sides locally admitted a role wider than the assigner held.
  `assigner_authority_insufficient` is withdrawn. `GUIDE-ROLE` and `GUIDE-CAPABILITIES` follow.
- **`EXTENSION-ATTESTATION` 1.7 — the chain walk is bounded `[MUST]`:** at most 32 attestations, the start included, and
  an attestation is explored again only at a smaller depth.
- **`EXTENSION-QUORUM` 1.4 — an old update's set judges only that update's successor or its revocation.** Any other
  statement that names an own event in `supersedes` is judged by the current set, and the update walk reads only
  `quorum-update` statements at every link.
- **Path templates carry their leading `/`.** The invariant pointer and head paths in `EXTENSION-IDENTITY`,
  `EXTENSION-TREE`, `EXTENSION-NETWORK`, `EXTENSION-CONTINUATION` and the semantic content site convention were written
  `{peer_id}/…`, which the core reads as a local path. Notation only.

#### Changed — a reader that does not find a signature asks for it, and the verifier is the signer's `key_type`

With core `ENTITY-CORE-PROTOCOL` `0.8.3.31`, under which carrying a signature persists nothing, a signature means
what its math says, and `system/signature:keep` is how a party stores one it needs later.
`PROPOSAL-A-READER-THAT-DOES-NOT-FIND-A-SIGNATURE-ASKS-FOR-IT-AND-THE-VERIFIER-IS-THE-SIGNER-S-KEY-TYPE`.

- **Every reader of a signed statement applies the core's read recipe.** A candidate counts as S's signature over H
  only if its bytes verify over H under S's key, dispatched from S's `key_type`; no field of the signature entity
  decides it, and the `algorithm` field is gone everywhere. A reader finds candidates in `included`, then at S's
  invariant pointer, then by asking S or a holder. `EXTENSION-ATTESTATION` 1.6 §4.0, `-QUORUM` 1.3 §4.1,
  `-ENCRYPTION` 1.4, `-REGISTRY` 1.28, `-ROUTE` 1.1, `-RELAY` 1.9, `-SUBSTITUTE` 1.4, `-SIGNALING` 1.3.
- **A statement that changes whether another counts is verified as its entitled party's.** Liveness counts a
  successor or revocation only when it verifies (`EXTENSION-ATTESTATION` §4.3); the chain walk is existential and
  bounded (§5.1); `find_live_head` follows a successor that heads a branch (§5.3); a quorum's statement verifies as
  the quorum's at every reader through a verifier QUORUM registers with ATTESTATION (`EXTENSION-QUORUM` §4.4).
- **The party that needs a signature later keeps it, through `keep`.** A creating operation keeps its statement's
  entitled signers' signatures and nothing else; a synced statement's are kept by the receiving side, independent
  of the order one write binds in (`EXTENSION-QUORUM` §4.2.2, `-IDENTITY` 3.12 §5.2, `-GROUP` 1.5); a handler that
  stores authority for later keeps its chain's signatures and releases them when that authority ends
  (`EXTENSION-CONTINUATION` 1.30, `-COMPUTE` 3.36, `-SUBSCRIPTION` 3.21, `-INBOX` 5.12); a publisher keeps its own
  (`EXTENSION-TREE` 4.15 §3.3a, `-REGISTRY`, `-ROLE` 2.5 §5.1, `-NETWORK` 1.19).
- **QUORUM (1.3):** a signer set is resolved once and its cache is optional and holds only the unresolved set; the
  walk counts only a verified update; a forked chain determines no set and answers `409 quorum_chain_forked`; a
  quorum's revocation of its own event is final; a `quorum-publish` names keys and has one head; an operation names
  the quorum it acts on; §6.6 is its error-code table.
- **IDENTITY (3.12):** a lifecycle event and a quorum's revocation are judged by the reader's own anchor for the
  identity, never by a chain's root; a recovery passes both the current set and the cached anchor; a handle names
  its quorum, and the cached anchor is seeded only with the handle's signature and moves only along its chain; an
  applied recovery ends its target; a statement that does not verify is `400 attestation_not_verified`; *handle-bearing*
  is defined; §6.5 is its error-code table.
- **`EXTENSION-TREE` 4.15:** a `put` that removes a path with no binding is `404 not_found` and changes nothing.
- **`EXTENSION-NETWORK` 1.19:** a transport profile lives at `system/peer/transport/{peer_id_hex}/{profile-id}`.
- **Guides:** `GUIDE-EXTENSION-DEVELOPMENT` §4.6 *Signatures: look them up, verify them, keep what you need*, and
  §3.6's ninth GC question, mirrored in `GUIDE-GC` §9; `GUIDE-ATTESTATION`, `GUIDE-QUORUM` and `GUIDE-IDENTITY`
  follow.

#### Changed — handlers that serve callers beyond their own work declare how far

The core protocol (`0.8.3.1`–`0.8.3.3`) gives the caller-path check an algorithm, `check_caller_path`:
the caller's capability **and** the handler's **serve bound** — its manifest `max_scope` when declared,
its own grant otherwise. The extension specifications follow:

- **`EXTENSION-COMPUTE` 3.33, `-TRANSACTION` 0.3, `-REVISION` 3.15, `-SUBSCRIPTION` 3.20 declare a
  serve bound.** Each serves callers well beyond its own bookkeeping, and each keeps its own grant
  narrow; the bound only narrows the caller's capability and never authorizes on its own.
- **Every handler-level check on a caller-serving path uses `check_caller_path`** — `EXTENSION-TREE`
  4.13 (merge, the operation mapping, and view-tree scope compilation, whose effective grants are now
  the caller's capability intersected with the serve bound), `-CONTENT` 3.8, `-HISTORY` 1.12, `-QUERY`
  1.9, and the four above.
- **`EXTENSION-CONTINUATION` 1.26:** an advance's path checks run against its `dispatch_capability` as
  the principal's capability, with the target handler's serve bound as the ceiling.
- **`EXTENSION-NETWORK` 1.10:** the static serving surface evaluates its published capability as the
  sole authority; no handler runs there, so no serve bound applies.
- The handler-level path check is no longer described as defense-in-depth anywhere; it is the
  enforcement for the path the handler touches.
- **`EXTENSION-REVISION` 3.16:** the write-authorization table listed `push` as writing bindings into
  the local tree. Push's algorithm makes one local write, the remote-tracking pointer under
  `system/revision/`, and the table now says so.

### Changed — the proposal corpus names its not-adopted state `declined/`

- `docs/proposals/deferred/` is now `docs/proposals/declined/`, the home of a proposal that was not adopted; as with
  every corpus path, cite the spec rather than this location.

### Fixed

- **`EXTENSION-ATTESTATION` 1.4 — `find_signature_by_signer` read a `peer_id` field a `system/peer`
  does not have.** It now derives the signer's `peer_id` with the core protocol's `peer_id_of`
  (`ENTITY-CORE-PROTOCOL` §7.4, `0.8.3.1`), the same derivation the core's signature ingestion binds
  with. A lookup that derives differently from the binding misses silently. No behaviour change for
  an implementation that already derives.
- **`GUIDE-CONFORMANCE` §5.3a.1** states how a core change that touches no cell of the conformance
  scope table discloses that: a sourced `No cell:` statement in place of the rows.

## [0.9.0] — 2026-09-21

**Measured against the published tree on 2026-09-20: 91 of the 217 published paths differ.**
Seventy were rewritten in place — 26 extension specs, 15 guides, 3 application conventions, 2 SDK
specs, `SYSTEM-ARCHITECTURE`, both authoring standards and all three roadmaps, plus the agent
guidance and the design record — and 21 no longer answer at the address a reader holds: 18
proposals promoted from `active/` to `implemented/`, plus the three retirements below. The 0.8.2
entry describes the tree as it stood on 2026-08-24, and the specification has not stopped moving
since; read this section as the delta against it.

_This section said "Nothing yet." while those 91 paths had already moved. The count is what a
reader downloads, not what the commit log says, and the two are not the same measurement._

**What "breaking" means for a repository whose product is prose, and the surface it is measured
against.** There is no API here and no binary. **The public surface is `specs/` and `guides/`** —
the normative extension, SDK, bridge-extension and application-convention text, and the implementer
guides that teach it, each document versioned by its own header. **Out: everything under `docs/`**,
including the proposal and exploration corpus. That corpus publishes, because this repo's authoring
rule keeps rationale out of normative text and sends it there — but a design document is dated, is
superseded as the corpus moves, and travels between `active/`, `implemented/`, `superseded/` and
`deferred/` as the ordinary lifecycle, so **its path is not promised. Cite the spec; a proposal is
rationale, never authority.** Also out: `ENTITY-CORE-PROTOCOL`, published separately on its own
number.

So a break here is one of exactly two things — **a published `specs/` or `guides/` address stops
answering, or a normative obligation inside that text moved under an implementation already built
against it.** Both happened in this window, which is why what follows is a breaking heading rather
than an all-additive one.

### Changed in ways that can break an existing caller

- **Three published addresses stop answering at this cut.**
  - `specs/applications/CHARTER.md` → folded into **`guides/GUIDE-APPLICATION-DEVELOPMENT.md`
    v2.0**. The applications tier is now taught in one document rather than split between a
    charter and a guide.
  - `specs/domains/DOMAIN-LOCAL-FILES.md` → **`specs/bridge-extensions/DOMAIN-LOCAL-FILES.md`**
    (v1.5). Bridge extensions — those that project a non-entity system into the entity address
    space — now have their own directory and their own development guide.
  - `specs/ENTITY-SYSTEM-REFERENCE.md` → **retired, and not replaced.** It was a condensed
    restatement of the specs; a restatement with no declared authority drifts silently from what
    it restates, and every spec it condensed is published here in full.

  **A citation survives all three; a link does not.** Nothing normative was withdrawn — the text
  is still published, at a different address or inside a different document — but a reader holding
  one of these URLs loses it at this publish.

- **The normative surface moved under anything built against the 0.8.2 text.** Twenty-six
  extension specs advanced their own version headers in this window — `EXTENSION-TREE` 4.3 → 4.12
  on its own — and fifteen guides changed with them. **Each spec's own header and its conformance
  section remain the source of truth for what it requires**; this changelog records that the text
  moved, never what any individual obligation now says. An implementation that was
  conformance-green against the 0.8.2 corpus is not thereby conformant to this one, and a green
  result is scoped to the check set that produced it. Re-read the spec you implement.

### Moved outside the surface — not breaking, and recorded because a reader cannot tell

Under the surface above these are not breaks, and a file that quietly stops being published is
indistinguishable from a mistake, so they are written down rather than left to inference.

- **Eighteen proposals moved from `docs/proposals/active/` to `docs/proposals/implemented/`.** The
  documents are unchanged and still published; only the path differs, and a citation into `active/`
  is now dead. This is the proposal lifecycle working exactly as designed — a proposal folds most
  weeks — which is why proposal paths are excluded from the surface rather than promised and then
  broken.
- **`docs/DISCIPLINE-CHARTER.md` is no longer published.** It is this team's internal rulebook and
  it stays in the tree, gated and authoritative for that rule set; it stopped being addressed to a
  reader outside this ecosystem. The contributor-facing half was always its own document —
  `CONTRIBUTING.md`, which is unchanged.

### Known limitation, re-measured — commit citations that do not resolve

The 0.8.2 entry below reports **82** unresolvable commit citations. **That number is now 705, and
none of the growth is new citations.** Published history is authored fresh at the release boundary
([ADR-0027]), so an internal commit hash has never been reachable from public `master` — and the
measurement is scoped to what this repo *declares*, which grew from 88 documents to 324 when the
design record was declared as a published tree. Publishing the surface rather than the count alone,
since the count inherits the shape of the search that produced it:

| Where | Citations a reader cannot resolve | Files |
|---|---|---|
| `docs/proposals/` | 569 | 71 |
| `docs/research/explorations/` | 57 | 17 |
| `specs/` | 40 | 12 |
| root prose + `docs/` | 23 | 3 |
| `guides/` | 16 | 2 |

**Fifty-six of the 705 are on the surface this repo promises to keep**; the rest are in the design
record, where a dated internal hash is native to the genre and the fix is a rewrite, not a sweep.
**None is load-bearing for implementing a spec** — they are rationale pointers. Anchors on content
digests are stable across the boundary and are what the sweep converges on. Measured with
`spec pins`.

### Added

| Document | At |
|---|---|
| `specs/SYSTEM-DATA-EXCHANGE.md` | v0.3 |
| `specs/applications/APP-CONVENTION-FEED.md` | v0.3.1 |
| `specs/applications/APP-CONVENTION-REFERENCE.md` | v0.1 |
| `guides/GUIDE-APPLICATION-DEVELOPMENT.md` | v2.0 — absorbed the applications-tier charter |
| `guides/GUIDE-BRIDGE-EXTENSION-DEVELOPMENT.md` | — |

### Changed — the extensions that moved most

`EXTENSION-TREE` 4.3 → **4.12** · `EXTENSION-COMPUTE` 3.27 → **3.32** · `EXTENSION-REGISTRY`
1.21 → **1.26** · `EXTENSION-HISTORY` 1.7 → **1.11** · `EXTENSION-RELAY` 1.2 → **1.5** ·
`EXTENSION-ROLE` 2.0 → **2.3** · `EXTENSION-CONTINUATION` 1.23 → **1.25** · `EXTENSION-REVISION`
3.12 → **3.14** · `EXTENSION-QUERY` 1.7 → **1.8** · `EXTENSION-NETWORK` 1.8 → **1.9** ·
`EXTENSION-SUBSCRIPTION` 3.18 → **3.19** · `EXTENSION-TYPE` 1.2 → **1.3** · `EXTENSION-CONTENT`
3.6 → **3.7** · `EXTENSION-DISCOVERY` 1.1 → **1.2** · `EXTENSION-SIGNALING` 1.1 → **1.2** ·
`EXTENSION-TRANSACTION` 0.1 → **0.2**.

Also `SYSTEM-ARCHITECTURE` 0.4 → **0.9**, `SPECIFICATION-FORMAT` 1.1 → **1.5**, `SDK-OPERATIONS`
1.11 → **1.13**, `APP-CONVENTION-SHARE` 0.1 → **0.2.1**, `APP-CONVENTION-SEMANTIC-CONTENT-SITE`
0.5 → **0.5.2**.

**Each spec's own header remains the source of truth for its version** — this list is a copy of
those headers, and where the two ever disagree, the header wins.

### Note on maturity, restated because it matters more at this size than at the last cut

The corpus is **current, not final**, and it is deliberately published in that state. The core
protocol it layers on is at **0.8.2.32** and revisions are still landing against text that is days
old. Two specific things a reader should weigh before depending on a number:

- **Conformance results trail the specification text, and a passing result is scoped to the check
  set that produced it.** Checks are written against a pinned revision of the spec, so a green
  result is silent about any obligation that set does not drive. A spec's conformance section
  states what is exercised; the version header does not.
- **The normative surface grew substantially across this window.** Between 0.8.2 and 0.8.2.25 the
  core protocol's count of MUST / MUST NOT obligations rose by roughly 45%, and the extension text
  layered above it moved with it. Text that was reviewed against the earlier surface has not
  necessarily been re-reviewed against the later one.

## [0.8.2] — 2026-08-24

**Prepared for the research-preview publication alongside `entity-core-protocol` 0.8.2.** This repo is
the **optional capability layer above the core** — it does not carry the core protocol, which is
published separately and is upstream of everything here.

### What is published

| Surface | Count | Notes |
|---|---|---|
| `specs/extensions/EXTENSION-*.md` | 26 | Independently versioned; the spec header is source of truth |
| `specs/sdk/SDK-*.md` | 3 | Restate extension schemas so an SDK author reads one document |
| `specs/applications/` | 4 | L5 application conventions |
| `specs/domains/` | 1 | |
| `guides/` | 35 | User-facing developer how-to, discipline docs, and two operator runbooks |

_**This table describes the 2026-08-24 tree and four of its rows have since moved.** It is left as
written rather than corrected in place: this entry is the record of what that cut contained, and
editing a shipped count to match a later tree is how a changelog stops being one. The current
surface is `specs/applications/` **5**, `guides/` **37**, `specs/domains/` **retired** in favour of
`specs/bridge-extensions/` **1** — see `[Unreleased]` above. The directory listing is the arbiter
for any of these counts._

Plus the normative authoring standards (`SPECIFICATION-FORMAT.md`, `STYLE-NAMING-CONVENTIONS.md`) and
three living roadmaps.

### Maturity — read this before depending on anything here

**Extension maturity is per-spec and is not uniform.** Some extensions are implemented and
conformance-green across three independent implementations; others are specified and built nowhere.
**The spec's own version header and its conformance section are the source of truth for which** — a
document existing in `specs/` is not a claim that it ships.

- **Conformance is the contract, not the version number.** Every published conformance figure is
  reproducible and oracle-pinned; a bare percentage is not a claim this project makes.
- **`EXTENSION-REGISTRY` v1** is the surface with the most cross-implementation exercise — its v1
  release line, what is in it and what is deferred to v2, is stated in the spec and on the cohort
  ledger rather than implied by the version.
- Several backends named in the resolution model (`dns-txt`, `well-known-url`, `did-web`,
  `consensus-anchored`) are **paper** and say so where they are defined.

### Changed on the published surface

- **Four documents landed after the last release and appear here for the first time:**
  `EXTENSION-SIGNALING` (the NAT-traversal extension, 2026-07-31),
  `APP-CONVENTION-SHARE` (v0.1 DRAFT — read the version header),
  `GUIDE-REFERENCE-DEPLOYMENT` and `RUNBOOK-CDN-BROWSER-DEPLOYMENT`. All four are now also
  declared in `CANONICAL-DOCS.toml`, which had gained no document since 2026-06-30 — so the
  counts in the table above, which this file had been publishing, finally match the
  declaration.
- **Five community-health documents are declared for the first time** — `CHANGELOG.md`,
  `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `CLAUDE.md`. They were already
  public and declared nowhere, which meant a release would have **removed** them. Verified by
  running the publication filter over an exported tree, before and after.
- **The `egui` name is gone from the specs and guides.** It was this project's browser peer
  under an earlier internal name, and `egui` is an unrelated third-party Rust GUI library
  this project no longer uses — so the name pointed a reader at the wrong thing entirely.
  It now reads `entity-browser-rust` throughout. The four places where `egui` genuinely
  means that library, as one example among raylib and game loops, are unchanged.
- **The status document moved to `docs/STATUS.md`** (was `docs/status/STATUS.md`), per [ADR-0031].
  `docs/status/` now publishes nothing: the dated snapshots there are internal working memory, and
  separating the two kinds by **path** rather than by filename is the point of the move.
- **`AGENTS.md`, `AGENTS-STANDARD.md` and `METHODOLOGY.md` are published**, by operator ruling. They
  are written for any agent, not only Claude, and they carry this repo's working discipline.

### Known limitations at publication

- **Commit citations in published documents may not resolve for a reader of this repo.** Published
  history is authored fresh at the release boundary ([ADR-0027]), so an internal `dev` commit hash
  has never been reachable from public `master` — it is not degraded by the release, it was never
  valid for this reader. **82 such citations remain**, concentrated in `AGENTS.md`, `GUIDE-CONFORMANCE`
  and `EXTENSION-NETWORK`; the sweep is in progress and anchors on content digests, which are stable
  across the boundary. Measured with `spec pins`. **No such citation is load-bearing for implementing
  a spec.** Four of them, in `AGENTS.md`, are quoted *because* they are dead — they are the worked
  example of this exact failure and are not defects to fix.
- **Guides cite authoring documents that are not published here.** The proposal and exploration
  corpus lives in the authoring workspace; **255 citations across `specs/` and `guides/` resolve to
  115 documents a reader of this repo cannot open** (86 recoverable from the legacy corpus, 29 are
  renames or forward references). Measured with `spec address`; the worklist is on the board. **No
  citation is load-bearing for implementing a spec** — they are rationale pointers — but they are
  dead links until that migration lands.
- **Process narrative in normative text** is being paid down file by file under a ratcheted baseline
  (`.spec-baseline.json`, which only ever lowers). `EXTENSION-NETWORK` carries the largest remaining
  share.

### Tooling

The spec linter and gates ship separately in `entity-system-arch-tools` — stdlib-only Python, no
third-party dependencies. `spec check` (style + standards + coherence), `spec address` (citation
integrity), `spec pins` (does a citation resolve for the reader it ships to), `spec ledger`,
`spec sdksync`, `spec coverage`, `spec provenance`.
