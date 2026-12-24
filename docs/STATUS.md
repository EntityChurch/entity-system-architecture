# entity-system-architecture — status

_Updated: 2026-12-21 · this release: **0.11.0**_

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
- **`EXTENSION-HOST-FILESYSTEM` (new, 0.5)** — a host's directories as named roots, with the guards that
  keep an unplugged drive or a lost event from deleting or rolling back anyone's files. It supersedes
  `DOMAIN-LOCAL-FILES`, which is frozen.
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

## Where to look

`README.md` (what this is) · `CHANGELOG.md` (what changed, and what breaks) · `ROADMAP-EXTENSIONS.md`,
`ROADMAP-SDK.md`, `ROADMAP-APPLICATIONS.md` (each family by maturity) · `guides/GUIDE-EXTENSION-DEVELOPMENT.md`
(how an extension is written) · `guides/GUIDE-CONFORMANCE.md` (how conformance is checked).
