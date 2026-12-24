# entity-system-architecture — status

_Updated: 2026-12-22 · this release: **0.11.0**_

## What this is

The specification of the optional capability layer above the Entity Core Protocol: the extensions
(`specs/extensions/`, `specs/extra-extensions/`), the SDK conventions (`specs/sdk/`), the application
conventions (`specs/applications/`) and the guides that teach them (`guides/`). The core protocol itself
is published separately, in `entity-core-protocol`, under its own version.

**What this repository promises to keep is `specs/` and `guides/`.** Each document's header carries its
own version and status, and the header is the authority for that document. Everything under `docs/` is
working material: design proposals, research and reviews. It is published as the design record, but its
paths are not promised.

## This release: 0.11.0

**It contains changes that can break an existing caller.** `CHANGELOG.md` lists each one and what a caller
must do. The largest:

- **`EXTENSION-REVISION` 4.x — the per-file merge.** Each path is decided by its own writes, peers holding
  the same writes hold one version whatever order they received them in, and an open conflict is a record
  inside the versioned prefix that every peer holding the version sees.
- **`EXTENSION-HOST-FILESYSTEM` (new, 0.8)** — a host's directories as named roots, with the guards that
  keep an unplugged drive or a lost event from deleting or rolling back anyone's files. A file missing from
  a listing counts as gone only if this peer saw it on its own disk, and removing a root's configuration
  unbinds nothing. After a lost event or a restart the peer reconciles the root from what it last saw, so
  no file rolls back and no deletion comes back. What the peer keeps about a root, including files a
  deletion from elsewhere would have destroyed, is in `.entity/host-filesystem/`, which no host serves. It
  supersedes `DOMAIN-LOCAL-FILES`, which is frozen.
- **`EXTENSION-TREE` 4.21** — `put` answers the hash now bound at the path.
- **`EXTENSION-ROLE` 2.11** — a role mints only under the capability its caller presented, and refuses at
  issue a delegation its recipient could never use.
- **Stored tokens are verified at each use on the same peer** as they are across peers (`EXTENSION-CONTINUATION`,
  `EXTENSION-INBOX`, `EXTENSION-SUBSCRIPTION`).
- `specs/bridge-extensions/` is now `specs/extra-extensions/`: every extension outside the core set.

## Where the specification stands

**Current, not final.** Several extensions are converging, and the core they rest on is still being refined
in small, numbered steps. What a reader gets at this release is a consistent, versioned state, not a frozen one.

- **The identity cluster** (Identity, Quorum, Attestation, Group, and Role where it consumes Identity) is a
  draft under redesign, with known defects listed in each specification's notice. Do not rely on it for
  authority decisions. The core protocol's capability system does not depend on it.
- **The application conventions for repositories, builds and downloads** are design proposals under
  `docs/proposals/`, being built against. They are not yet specifications.
- **Conformance is measured by the implementations, not here.** This repository states what a conforming
  implementation must do. Each reference implementation publishes its own results, anchored on content
  digests. Where those implementations have not yet built a change in this release, their results say so.

## Known issues in this release

Each of these is a defect in the text as released, and a correction is planned for a later release. Where
two texts disagree, the one named here governs.

- **`EXTENSION-COMPUTE` §4.1 and §10.1 limit an entity-native handler's own reads too much.** When a
  handler defined by an expression runs, its reads on its own behalf (its own program, for example) are
  judged by its own grant alone (`ENTITY-CORE-PROTOCOL` §6.8, the row for a path a handler touches on its
  own behalf). §4.1's `compute/lookup/tree` also applies the handler's serve bound to them, and §10.1
  repeats this as a MUST. So a handler that declares a `max_scope` not covering its grant is refused reads
  the core allows. **Follow the core:** the serve bound limits only what a caller directs, such as a
  `compute/apply` under a capability the caller supplied.
- **`EXTENSION-REVISION` §5.1's first per-call bullet says *"the cover has one member"* when the local head
  is behind.** That is false when the remote head is a sync merge, whose cover has two members. The
  pseudocode is the rule: behind, with the remote as target, fast-forwards (§4.4.4).
- **`EXTENSION-REVISION` §2.2's *"Under `keep-both`"*, read alone, suggests a per-call `keep-both` produces
  kept copies.** It does not. Kept copies follow the rule the sync merge read (§2.3a); a per-call value
  outranks the rule record only at paths left open, and decides only where a rule with that value in it
  would decide without leaving a record (§5.1).
- **`APP-CONVENTION-SHARE` does not say who writes a grantee's policy entry.** The core's `configure`
  replaces the entry at a key whole (`ENTITY-CORE-PROTOCOL` §6.2). So two writers granting the same peer
  separately overwrite each other. Until the convention says so, write each grantee's entry once, as the
  union of every share that names that grantee, and rewrite it whole when any of them changes.

## Where to look

`README.md` (what this is) · `CHANGELOG.md` (what changed, and what breaks) · `ROADMAP-EXTENSIONS.md`,
`ROADMAP-SDK.md`, `ROADMAP-APPLICATIONS.md` (each family by maturity) · `guides/GUIDE-EXTENSION-DEVELOPMENT.md`
(how an extension is written) · `guides/GUIDE-CONFORMANCE.md` (how conformance is checked).
