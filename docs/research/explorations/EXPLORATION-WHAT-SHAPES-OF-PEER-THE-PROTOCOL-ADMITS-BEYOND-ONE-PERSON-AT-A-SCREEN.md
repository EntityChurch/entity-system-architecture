# EXPLORATION — what shapes of peer the protocol admits, beyond one person at a screen

**Status:** Exploration (design record). Not a proposal, not normative. **Date:** 2026-11-19.
**Question.** The application conventions written so far describe one shape: a person, at a graphical host, over one
personal peer. Does the protocol admit other shapes, or have its rules quietly come to assume that one? For each shape,
does the corpus **support** it (text makes it work), stay **silent** (nothing addresses it, and nothing breaks it), or
**preclude** it (a rule makes it impossible, or forces it to break a rule)?
**Method.** Read from the text, not from any implementation. **Regions searched** for every *silent* below: all of
`specs/` and `guides/`; the design register (all families); `docs/proposals/` and `docs/research/`; the core
specification; the pre-split design archive, full text; the paper corpus's notes.

---

## §1 The finding

**The core is shape-neutral.** A peer is a keypair, and its authority is whatever its declared policy grants to an
identity (core §1.5, §6.9a). Nothing at the core distinguishes a person from a service, a sensor or a tenant. §6.9a's
*"a declared wide policy is conformant and a hardcoded one is not"* is neutral between them.

**The assumptions sit above the core, in five rules (§3).** Each excludes some shape the core admits. None is a defect
in the core. Each is an extension or convention written with one shape in view.

## §2 The shapes

| shape | verdict | the text | what is missing |
|---|---|---|---|
| **A headless service** (daemon, relay, archive peer) | supports | GUIDE-PEER-CONCERNS §2.2 (*autonomous, starts on boot, server peer*), §3; GUIDE-REFERENCE-DEPLOYMENT §1 (*every infra role is an ordinary peer running one system handler*); GUIDE-PEER-COMPOSITIONS §5; EXTENSION-ENCRYPTION §9.1 (headless key storage) | admission without a person (§3, R1); an app host with nobody to ask (R2). *Archive peer* as a named role: silent |
| **A server application serving many people** | supports in outline, **two answers** | GUIDE-PEER-CONCERNS §7 (grants scoped to `storage/{identity}/` on one peer); GUIDE-PEER-COMPOSITIONS §9 (one peer with tenant paths, **or** one peer per tenant); GUIDE-IDENTITY §11.9 (one host, N agents); EXTENSION-CONTENT §6.4.1 | SYSTEM-ARCHITECTURE §12 lists per-identity grant resolution as *"not yet designed"*. ROLE forbids one of the two answers (R3) |
| **A CLI or script on the raw wire** | supports | core §4.1 (an EXECUTE at a peer that serves nothing is refused like any other); NETWORK §6.5.5 Mode A2 (*a standalone tool … not a peer*); GUIDE-SERVING-MODE §1 | no conformance class for a party that serves nothing (R4) |
| **An embedded or constrained peer** | supports, with conditions | core §9.0 `core` profile; §1.6 frame limits negotiated per transport; the store proposal's memory-only composition; the restart rule's second branch | the restart rule needs every root minted after a restart to differ from those minted before. The draft meets that with a random nonce in each runtime root, so the device needs a random source, not a trusted clock. Earlier wording relied on a clock, which a device with no real-time clock cannot meet |
| **A bridge to the filesystem** | supports | DOMAIN-LOCAL-FILES; EXTENSION-REVISION §10; GUIDE-BRIDGE-EXTENSION-DEVELOPMENT | — |
| **A bridge to other protocols** (HTTP APIs, mail, federated social, other content networks) | silent at the spec tier | `bridge/` is reserved with no occupants (GUIDE-PEER-CONCERNS §4.1a); the first bridge decides the namespace (GUIDE-BRIDGE §6.1) | only archive drafts exist |
| **An app that is its own peer, vs one hosted in a person's peer** | both supported, at draft level | GUIDE-PEER-CONCERNS §3 (library, connected, native; the multi-peer variant); the sub-peer isolation draft (a hosted app has its own unit and its own key) | the application convention's grant model assumes a person (R2) |
| **Machine to machine** (machine principals, sensors, pipelines) | core supports; identity tier silent | core §1.5, §6.9a; GUIDE-IDENTITY §11.8 (a service-account identity), §11.9 (a CI host); GUIDE-PEER-COMPOSITIONS §5.2, §5.7 | no principal kind for a machine (R5); the register measures a sensor stream failing at the collection model |

**Further shapes the text admits:** a static publication with no live peer (GUIDE-REFERENCE-DEPLOYMENT §2, NETWORK §6.5
mechanism A); an ephemeral task peer (GUIDE-PEER-CONCERNS §2.1); a composite of many peers presenting one identity
(GUIDE-PEER-COMPOSITIONS §1); a group or organization as a service (EXTENSION-GROUP); a gatherer or mirror tier (the
register's federated-data family); a live peer as its own content origin (GUIDE-SERVING-MODE §1).

## §3 The rules written for one shape

- **R1 — admission is a human act.** EXTENSION-DISCOVERY §2: *"nothing is admitted without an explicit human choice"*;
  §4; §8.1 requires an explicit `decision`. The security property is that **a candidate never authorizes itself**. A
  person's presence is one way to get that property, not the property itself. A fleet that admits *"any peer a pinned
  group attests"* has it too. The `decision` is an ordinary entity, so a declared policy could write one, but the text
  binds it to a person. **Excludes:** headless services, machine meshes.
- **R2 — the application convention asks a person.** Its draft's R5 (*nothing is ambient that the person did not
  grant*), R6 (*anything not covered is asked before it is provided*) and R18. On a headless host *"asked"* has nobody to
  answer it, and there is no road by which a non-interactive principal grants through declared policy. **Excludes:** a
  server running an app for a service, CI, part of an app-as-peer.
- **R3 — delegation is local to the delegator's runtime peer.** EXTENSION-ROLE §5.6 item 0, whose own answer to
  multi-tenancy is one runtime peer per identity. That rules out the one-peer, per-identity-storage form that two guides
  describe. **The corpus gives two answers to multi-tenancy, and one extension forbids the other's form.** On one peer,
  the host's key is the authority over every tenant's data. Whether that is intended is undecided.
- **R4 — every conformance class serves.** Core §9.0 defines `core` and `full`, and both register the core handlers. A
  client that only speaks the wire is legal in a session (§4.1) and has no class to claim.
- **R5 — principals are people, signer sets and groups.** The principal draft lists those three. A sensor's key, its
  custody and its recovery have no shape; the draft calls a single-key log *"a documented no-recovery shape"*.

Two smaller ones:
- The store proposal gives *"a browser tab, a phone"* as its constrained devices. A sensor was not in view, though nothing breaks.
- *"A person's own content is addressed under `files/`"* (GUIDE-PEER-CONCERNS §4.2a) does not say where a service's or sensor's own output goes.

## §4 Where these belong

A shape is a **configuration**, not a role (GUIDE-PEER-COMPOSITIONS §1: *"a peer is not a role; it is a
configuration"*). Each one differs along four axes:
- the install set;
- the storage composition (memory-only, persistent, mirrored);
- the admission policy;
- the principal kind.

The register's SB-4 asks for named deployments with *"an exact extension set, a config and one verb"*. That is the
right question, but an install set is only the first axis. **The deployment list belongs with the archetypes and the
composition catalog, carrying all four axes**, and SB-4 should point there.

## §5 Open

1. DISCOVERY: should admission read *"an explicit decision by the granting peer"*, which a person or a declared policy can make, keeping it fail-closed?
2. APPLICATION: should R5 and R6's *person* become *the adopting principal*, with a declared-policy grant for non-interactive hosts?
3. Multi-tenancy: which answer is the system's? And per-identity grant resolution is still undesigned.
4. A conformance class for a party that serves nothing.
5. A machine principal: does the principal kinds list need a fourth entry, and what is a sensor's custody shape?
6. Bridges to other protocols: none has left the archive. The first one decides `bridge/`.
