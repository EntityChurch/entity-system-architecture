# Entity System Architecture

**The optional capability layer above the core protocol.** This repo holds everything that is
*not* the irreducible protocol: the extension family, the SDK conventions, the application-layer
(L5) conventions, and the developer guides. The model is **"agree with us → you interoperate"** —
each extension is a contract you opt into; divergence is allowed, convergence is offered.

**This README describes release 0.11.0**, written against Entity Core Protocol 0.8.5. What changed
in it is in `CHANGELOG.md`; where the project stands is in `docs/STATUS.md`.

The mandatory protocol floor lives separately in the `entity-core-protocol`
repository; the publishable tooling in `entity-system-arch-tools`.

> **Conformance:** this repository states what a conforming implementation must do. The Go, Rust and
> Python reference implementations each publish their own results, anchored on content digests, and say
> which changes of the current release they have not yet built.

## What's here

- **Extensions** (`EXTENSION-*`) — the capability library. The v1 set (Content, Type, Revision,
  Subscription, Continuation, Inbox, History, Query, Compute, Clock) is mature; the
  network/resolution family (Network, Relay, Route, Substitute, Registry, Discovery, Encryption)
  is converging. See the roadmap for stages.
  ⚠ **The identity cluster (Identity, Quorum, Attestation, Group, and Role where it consumes
  Identity) is Draft, under redesign, with known security defects.** Do not rely on it for
  authority decisions; each specification's notice lists what is known. The core protocol's
  capability system is unaffected.
- **SDK** (`SDK-*`) — cross-impl binding conventions over the type surface.
- **Applications** (`applications/`) — L5 content-format conventions (Embed, Semantic Content
  Site) that let web / Godot / terminal front-ends render the same bytes.
- **Guides** (`GUIDE-*`) — developer-facing how-to and discipline docs, including
  `GUIDE-CONFORMANCE` (the conformance methodology + vector index) and
  `GUIDE-EXTENSION-DEVELOPMENT`.

## Roadmaps

Three living, canonical roadmaps — the content/papers projects pull from these:
- **`ROADMAP-EXTENSIONS.md`** — all extensions by stage (the v1 set / the network frontier /
  the forward-feature backlog).
- **`ROADMAP-SDK.md`** — the binding layer.
- **`ROADMAP-APPLICATIONS.md`** — the L5 conventions (be precise: SITE read ships at preview;
  REPOS is a design proposal, not yet a specification; SPACES is future).

Each domain's M0–M6 maturity ladder lives in its roadmap above. **Note:** a spec's own
`Status:` header is not a reliable maturity signal (many converged extensions still read
"Draft") — use the M-level in the roadmap.

## Relationship to core

Extensions cite core protocol sections. Post-split those are cross-repo references (form: see the
citation convention). The one core→here dependency: the `--profile core` floor exercises
`EXTENSION-TREE` get/put, which ships in core; the rest of TREE's feature set and all other
extensions are here.

## Checking a change

There is nothing to build: this repository is prose. Its editorial and consistency checks
(naming, structure, pseudocode coherence, cross-references) live in a separate tool repository,
and they also read the core protocol text. **They do not run from this repository alone.** Check
out all three side by side, under one parent directory:

```sh
git clone https://github.com/EntityChurch/entity-system-architecture
git clone https://github.com/EntityChurch/entity-system-arch-tools
git clone https://github.com/EntityChurch/entity-core-protocol
cd entity-system-architecture
make check                                               # what changed in your working tree
python3 ../entity-system-arch-tools/spec-tool/cli.py check   # the whole corpus
```

Requires `python3` and `make`. `make help` lists the targets; the tool's location can be
overridden with `make check TOOLS=<path to spec-tool/cli.py>`.

## Versioning & license

Each spec's version header is authoritative for that document. **Dual-license:** prose
CC-BY-ND-4.0; schemas / IDL / test-vectors Apache-2.0.

---

## Supporting the project

This project is developed in the open. If it's useful to you, the best support is
to use it, report issues, and contribute back — see
[CONTRIBUTING.md](CONTRIBUTING.md).

To support the work directly, see the project's funding page.
