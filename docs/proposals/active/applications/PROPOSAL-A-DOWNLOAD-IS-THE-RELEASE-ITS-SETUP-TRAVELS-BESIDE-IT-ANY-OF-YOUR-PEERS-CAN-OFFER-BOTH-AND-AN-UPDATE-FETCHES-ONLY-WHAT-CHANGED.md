# PROPOSAL — a download is the release, its setup travels beside it, any of your peers can offer both, and an update fetches only what changed

**Status:** DRAFT 0 — 2026-12-11. **Amendment 1 2026-12-11: ⛔ an update skips only what the device holds as a member of a closure it obtained by a release's road, never what it holds for any other reason** (a held hash is not an admission, and skipping it discloses it). **Amendment 2 2026-12-11: the rebuild step** (a person reruns the publisher's request on their own runners, its inputs admitted only through the release's road), **signed platform outputs** (compared before signing), **the builders a person accepts** (a set they configure and may adopt, never transitive; answers Q3), and the update read for a release with an entry per platform. **A prototype specification: build against it, and it is refined by amendment as hosts
build.** It folds once two hosts install a program from a setup one of them offered (§8, S1–S4) and update it across two
releases (S5).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever ships a program a person downloads; whoever runs a peer that offers it to a person's other
devices; whoever writes the program's first start and its updater.
**Tier:** applications (`specs/applications/`), an amendment to `APP-CONVENTION-APPLICATION` when it folds. **One new
record. No operation, no wire change.**

**Proposes:** the `app/application/setup` record (§2); how a peer offers a release and a setup (§3); what a program's first
start does with them (§4); and the composition, from rules already drafted, of an update (§5) and of a host that adds
what it lacks (§6).

**Answers, in part:** B-460 (the self-seeding download: its floor of trust, §4.2), B-488 (an update is keeping a release
current, §5), B-359 (the stranger case's first source is the registry setting, §2). **Rests on:**
`PROPOSAL-APP-CONVENTION-APPLICATION` §2.1, §2.5, Amendments 4, 6, 7 · `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2.2,
§2.3, §6 · `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` §6.6,
20-5, 20-6 · `GUIDE-IDENTITY` §4.1 (pairing) · `EXTENSION-DISCOVERY` §3 (finding a peer on the local network) ·
`EXTENSION-CONTENT` §3.6.3 (content-defined chunks) · `EXTENSION-SUBSTITUTE` §7.1 ·
`PROPOSAL-SYSTEM-RUNNER-ONE-INTERFACE-FOR-EVERY-RUNNER-A-STACK-IS-AN-ENVIRONMENT-PLUS-A-COMMAND-AND-A-RUNNER-MAY-BE-AN-APP`
§15.2 (a runner is offered after a run on it passed).

**Configuration space:** no change. A setup is a person's proposal to their own device, not a choice a peer makes for
another.

**Terms:** setup — a signed record that accompanies a release and says how one installation should start: where to
resolve names, which peer to pair with, what to offer the person (§2). **Not the *seed*** of B-460 and meta's pipeline
§3.5, which is what a download needs in order to rebuild itself (a runner, the package set, the source, the plan)
**Terms:** offer — a peer serving a release's closure and a setup to an audience it grants (§3)

---

## §0 The case this is written from

A person has the desktop on one computer. They walk to a second computer on the same network, open the first one's
address, and download the program from it. On the second computer it starts already knowing their registry. It offers
to join their devices, and to keep the folders and apps the first computer keeps. A month later a release comes out, and
the second computer fetches the files that changed, not the whole program again.

Every step but one is already drafted. A held release can be served by any holder and verified by hash (APPLICATION
Amendment 4, DX 20-5). Serving it to an audience is a grant (DX 20-6). Joining a person's devices is pairing
(`GUIDE-IDENTITY` §4.1). An update is a release that names the installed one in its `replaces` chain (APPLICATION §2.5).
**The step with no home is the setup that travels with the download**, and how to carry it decides whether the rest still
works.

## §1 The program is content; the setup is a setting `[MUST]`

**What two parties must agree on is content. What may differ between two installations is a setting of that
installation** (the rule `PROPOSAL-SYSTEM-RUNNER-…` §15 applies to a run, and B-540 states for every family). The
program's bytes are the first kind: the release names them (APPLICATION Amendment 6), its builders attest them, and every
holder serves the same ones. Which registry a person uses, which of their peers a device pairs with and what it should
keep are the second kind.

- **[MUST NOT]** A holder alters a release's payload to configure an installation: no setting written into the program,
  appended to it, or compiled into a per-person build. **[MUST]** Setup travels beside the payload, as a setup record (§2).
- **[MUST]** A program reads any setting a setup can carry from the setup or the person, and treats a value built into it
  only as the default when neither gives one.

**Why it is a MUST.** A configured copy is a different file. Its name is not the release's, so it verifies against no
release, no builder's record names it, it deduplicates with nothing, and the download stops being a witness of anything.
Kept beside the program, the setup costs a few hundred bytes and the program stays the publisher's release, byte for
byte, whichever of the person's peers served it.

## §2 The setup record

```cddl
setup = {                                   ; type = app/application/setup
  release:    pinned-ref,                   ; peer = the publisher; hash = the release this setup accompanies
  ? registry: { peer: peer-id, origin: tstr },     ; where to resolve names: the registry's key and its origin
  ? holders:  [+ tstr],                     ; origins that hold the release's closure, in the offerer's order
  ? pair:     { peer: peer-id, endpoint: tstr },   ; the peer to pair with, and where to reach it
  ? offers:   [+ setup-offer],              ; what to put in front of the person after the start
}
setup-offer = { kind: "adopt", release: pinned-ref }      ; another release: an app, a stack, a runner
            / { kind: "keep",  subject: live-ref }         ; something the offering device keeps
```

- **[MUST]** It is signed by the peer that offers it, by a detached signature at
  `/{offerer}/system/signature/{setup_hash_hex}`, and bound by that peer at `app/application/setups/{setup_hash_hex}`. It is
  immutable: a changed setup is a new record.
- ⛔ **[MUST NOT]** A setup carries a key, a capability, a token, a password or any other secret, under any field. **It is
  served to whoever can read the offer (§3), which on a home network is everyone on it.** A field a reader does not know
  is ignored, and a setup whose known fields carry a secret is refused.
- **[MUST NOT]** A setup grants anything, and a program acts on none of its `offers` without the person's act. Each is
  shown and taken or not, as an adoption is (APPLICATION §2.5). *A setup is what one of the person's devices proposes to
  another. Authority to act for the person reaches the new device only by pairing (§4.1).*
- `registry` is the setting the desktop holds as a build-time constant today (B-359; meta's C14). **[MUST]** A program
  that has a built-in registry uses a setup's `registry` over it, and shows the person which one it uses.
- `holders` adds places to fetch from. It authorizes nothing, because every byte fetched is checked against its hash
  (DX 20-5). The publisher's own origin needs no listing: the release names its publisher, and the registry resolves it.
- `keep` uses the keep record of `PROPOSAL-A-PERSON-S-DEVICE-TELLS-ANOTHER-OF-THEIR-PEERS-WHAT-TO-KEEP-AND-READS-HOW-IT-IS-GOING`
  K-6, and is acted on as that proposal says once it is built. Until then a program shows it and may ignore it.

## §3 An offer — any of your peers can serve the release and its setup

**[MUST]** A peer offers a release by holding its closure (APPLICATION Amendment 4, payload included per Amendment 6)
and its setup, and **granting both to the offer's audience** (DX 20-6: serving is a grant, withdrawn by revoking it).
On a home network the audience is usually *whoever reaches this address*, and the peer serves a static origin
(`EXTENSION-SUBSTITUTE` §7.1, Mechanism A) with a page for the person.

- **[MUST]** The page shows the release's publisher, its version label and its release hash, and offers the setup's hash
  in a form the program can take at its first start (a link, or a code to scan; §9 Q1).
- **[MUST]** The offering peer serves exactly the publisher's payload (§1). *A home peer is one more holder, and its bytes
  are checked as any holder's are.*
- A peer already running finds the offering peer by `EXTENSION-DISCOVERY` §3 (mDNS) and needs no page. **The page is for
  a computer that has nothing yet.**
- **Plain HTTP on a home network is enough for the closure and the setup**, because the closure verifies by hash and the
  setup by signature, so the channel adds nothing to either. (`EXTENSION-SUBSTITUTE` §7.2's HTTPS SHOULD is for a
  manifest's path index, which is neither.) Nothing checked by neither may ride on it, and the one such thing is the
  first download itself (§4.2).

## §4 The first start

### 4.1 What the program does, in order

1. **Read the setup**, if it was given one: fetch it by the hash it was given, check the hash, check the signature
   against the offerer the person meant (§4.2), and refuse it otherwise.
2. **Check itself against its release.** Compute its own payload's bundle name (SOFTWARE-TREE §2.2), fetch the
   release record and its signature from the publisher (resolved through the registry), and compare. Show one of three
   results: **the publisher's release** (the names match and the release verifies); **not the publisher's release**
   (they differ); **not checked** (the publisher could not be reached). **[MUST NOT]** Show *verified* for the third.
   Builders' records found for the payload are shown as *found*, a count from this reader's sources, never as
   *witnessed* (B-460, papers' trace).
3. **Pair**, if the setup names a peer to pair with and the person chooses to: `GUIDE-IDENTITY` §4.1, with this device
   as the new one and `pair.peer` as the device that approves. **[MUST]** Both devices show the new device's peer id in a
   short comparable form, and the person approves on the offering device only after comparing them. *The setup was read
   over a network anyone on it can write to; the comparison is what makes the pairing the person's.*
4. **Put each offer in front of the person** (§2), and do what they take.

### 4.2 The floor of trust, stated

**The first download is trusted as far as the channel it came over, and nothing in this document changes that.** A
computer with nothing installed cannot check the program it is about to run. Step 2 turns that trust into a comparison
with the publisher's signed name as soon as the program runs. A program altered in transit can lie about step 2, so the
comparison that counts is one made by a program the person already trusts: **[SHOULD]** the offering peer, which already
holds the release, shows the same release hash on its own screen, so the person can compare it with the page and with the
new device.

Below that floor are the kernel, the hardware and the toolchain's binary seed, as B-460 records from meta's pipeline
§3.5. A rebuild (Amendment 2, A2-1) moves trust from the publisher's binary to the person's own run of the publisher's plan. It does not
move it below the runner's binary.

## §5 An update fetches only what changed

**Nothing here is new. It is written down because the parts are in four documents.**

1. **The installed program is an adopted release** (APPLICATION §2.5, Amendment 4), the desktop's own included.
2. **Its release pointer is a subject the device keeps current** (DX §6.6), never on a timer unless the person chose a
   cadence (DX §21). A catalog entry that does not descend from the taken release through `replaces` is **different, not
   newer**, and is shown so (APPLICATION §2.5).
3. **Taking the update fetches the new release's closure, minus what is held.** The content store holds each file once
   by its entry and each chunk once by its hash (SOFTWARE-TREE §6; `EXTENSION-CONTENT` §3.6.3), from any holder (DX 20-5),
   a peer on the same network included. *Corrected by Amendment 1: a member is skipped only as a member of a closure
   the device already obtained by a release's road, never because the store holds it for another reason.*
4. **The previous release stays held until the new one has started**, so a failed update goes back to it. Then it is
   reclaimable as any release the person no longer has adopted (APPLICATION §2.5's removal table).

**[SHOULD] A program's payload is its installed files as a file bundle, not a compressed image.** The saving in step 3
happens at two levels: a file that did not change is not fetched, and a changed file shares every chunk the change did
not reach (the chunker resynchronizes after an edit). A compressed image defeats both: one changed byte in the input
changes most of the output. A single-file form for a stranger (an AppImage) may be published beside the release; it
is a packaging of the payload, not the payload.

> **What this predicts for a Nix-built closure, unmeasured.** A Nix store path is named from its inputs, and its name
> is written into the files that depend on it. Moving the package set changes names that are written into many files,
> even where the code did not change. Each such change is a fixed-length substitution, so with files as files and
> content-defined chunks it should cost the chunks the names sit in, not the files. **That is an inference.** The
> measurement that settles it is the update size between two closure bundles of one program at two package-set
> revisions, at file level and at chunk level. Moving the package set rarely, and on purpose, bounds the cost either
> way.

## §6 A host starts bare and adds what it lacks

**A host offers what it has shown it can do, and fetches the rest by name when the person chooses.**

- **[MUST]** A runner is offered only after a run on it passed (RUNNER §15.2). Rootless podman on Linux is the first
  driver built. **It is where this starts, not a requirement:** a host without it offers what does pass, and says what
  it cannot do (*can use and verify; cannot rebuild*).
- **[MUST]** What a host lacks and could fetch (a virtual machine monitor, a guest, a runner image by its digest) is
  another release, adopted by the person's act (APPLICATION Amendment 7, A7-2: a stack is a payload kind), and fetched by
  hash like any other. What the host already provides is not downloaded.
- A setup's `offers` can propose those releases, so a person's second machine is offered what the first one uses.

## §7 What each rule rests on

| § | rule | rests on |
|---|---|---|
| §1 | the payload is never altered; settings beside it | APPLICATION Amendment 6 (`payload` is the attested name); SOFTWARE-TREE §2.2 |
| §2 | the setup: signed, no secret, grants nothing | the detached signature at the invariant pointer; core tree put at a keyed path; APPLICATION §2.5 (the person's act) |
| §3 | an offer is a held closure plus a grant | APPLICATION Amendment 4; DX 20-6; `EXTENSION-CONTENT` §6.4; `EXTENSION-SUBSTITUTE` §7.1; `EXTENSION-DISCOVERY` §3 |
| §4.1 | the first start: setup, self-check, pairing, offers | SOFTWARE-TREE §2.2; APPLICATION R13 (the release's signature); `EXTENSION-REGISTRY` §6a.4 (resolve); `GUIDE-IDENTITY` §4.1 |
| §5 | an update | APPLICATION §2.5, Amendment 4; DX §6.6, §21, 20-5; SOFTWARE-TREE §6; `EXTENSION-CONTENT` §3.6.3 |
| §6 | a host adds what it lacks | RUNNER §15.2; APPLICATION A7-2 |

**One new record, at rung 4 of `PROPOSAL-GUIDE-APPLICATION-COMPOSITION` §0: a record two hosts must agree on.** Every
other rule composes operations already drafted.

## §8 Conformance — what a check must discriminate

| # | check |
|---|---|
| **S1** | ⭐ a release's payload fetched from the publisher's origin and from a person's peer offering it has **one bundle name**; a copy with a setting written into it has another, and its first start shows *not the publisher's release* |
| S2 | a setup with a field carrying a key or a capability is refused; a setup whose signature does not verify against the offerer is refused |
| S3 | a program given a setup with `adopt` and `keep` offers does nothing with them until the person acts |
| **S4** | ⭐ after reading a setup and before pairing, the new device holds **no capability** at the offering peer; after the person approves on the offering device, it holds what `GUIDE-IDENTITY` §4.1 gives |
| **S5** | ⭐ an update from R1 to R2, where R2 changes one file: the device fetches that file's changed chunks and R2's records, and nothing else; R1 stays held until R2 has started |
| S6 | the publisher unreachable at first start: the result shown is *not checked*, never *verified* |
| S7 | a host with no rootless podman offers no container runner, and says the host cannot rebuild |

⛔ **Not ratifiable on prose.** S1, S4 and S5 are claims about what bytes a route returns and what a fetch costs. **The
honest state: authored; not yet exercised.**

## §9 Open questions

| # | question | settled by |
|---|---|---|
| Q1 | **How the setup's hash reaches a program with nothing installed:** in a link the program is opened with, a code scanned on first start, or a small file saved beside the program? Each platform opens a downloaded program differently | the first host that offers one, on Linux first |
| Q2 | **The comparable form of a peer id** shown on both devices at pairing (§4.1 step 3): how many characters, which alphabet. `GUIDE-IDENTITY` §4.1 scans a code and states none | the first pairing over a network, not a scanned code |
| ~~Q3~~ | *Answered by Amendment 2, A2-3.* **A set of builders the person accepts**, as a setup offer: the same object as DX's source set for *who built this* (B-460, papers' trace). An offer kind waits for that object | B-460's design review |
| Q4 | **How long the previous release stays held** after an update (§5 step 4): until the next start, a period, or the person's choice? **And the program that is a peer:** bringing a new version up beside the running one, switching, and rolling back, when both open one store (B-543; `PROPOSAL-SYSTEM-WORKLOAD-…` §4.3, §4.5) | the first updater; B-543 |
| Q5 | **A setup for a device that will run no person's identity**, a fleet machine that only builds or serves: is pairing the right road, or does it take a narrower grant from one of the person's devices? `GUIDE-IDENTITY` §11.9 covers one machine running two identities, not one running none | the first build machine added this way |

## §10 What this does not establish

- **No host has built any of it.** Every rule is authored and none is exercised (§8).
- **It does not make a download trustworthy.** It says what the first start can check and states the floor below that
  (§4.2).
- **It designs no updater.** §5 writes down a composition the drafts already hold; the program that swaps itself is a
  host's.

## Amendment 1 — 2026-12-11: ⛔ an update skips only what the device holds as part of a closure, never what it holds privately

**§5 step 3 opens a confirmation oracle.** *"Fetches the new release's closure, minus what is held"*: a device that
skips a file or a chunk because its store holds it tells the source which hashes it holds. The source is the publisher
or any holder it fetches from. A publisher can name any hash in a release, including the hash of a document it has and
suspects the person also has. It then watches whether the device asks for it. The device never reads anything it should
not. **It discloses possession, by not asking.** This is the shape the content-lookup study found on both sides of a
lookup (publishing *"I hold H"*, and asking *"who has H"*), here on the fetch. The core's rule decides it: **that the
content store holds an entity admits it for no one** (`ENTITY-CORE-PROTOCOL` §6.8), and skipping a fetch because the
store holds something treats holding as admission.

**§5 step 3 reads:**

3. **Taking the update fetches the new release's closure, minus what the device holds as a member of a closure it has
   already obtained by a release's road**: a release it adopted or one it serves (APPLICATION Amendment 4), its previous
   release included. **[MUST NOT]** A member is skipped, as a file or as a chunk, because the store holds it for any
   other reason: a person's file, a folder's content, another principal's data. Such a member is fetched like any
   other. Once fetched, the store still holds it once.

- **What it costs.** The saving §5 exists for is kept: the previous release is a closure the device obtained by a
  release's road, so an update still fetches only what changed between releases. What is lost is the wire saving on a
  file that the person happens to hold privately and that also appears in a release. That case is rare, and it is
  exactly the oracle.
- **The run reads the same rule.** A stack release's bound bundle is admitted for its run only as a member of the
  closure obtained this way (the runner draft's 17.3, APPLICATION Amendment 8). So the fetch and the run make one
  decision.
- **S8** *(new)* a device holding a private file `F` takes a release whose closure names `F`'s hash: the device asks
  the source for `F` exactly as for a member it does not hold. A device taking R2 after R1, where both name one file,
  does not ask for it.

**Realization.** Core §6.8 (*Readable*: structure admits only hops whose admission was guaranteed when written; a
closure obtained by a release's road is such a structure) · APPLICATION Amendment 4. **No new field, operation or
grant.**

## Amendment 2 — 2026-12-11: the rebuild step, signed platform outputs, the builders a person accepts, and an update read for a release with an entry per platform

**The design review this draft left open** (its Q3 and §4.2's rebuild). It answers B-460's rebuild half and closes
B-488's review. It reads `PROPOSAL-EXTENSION-PACKAGE` (§2.4, §2.5, §7, A1-3, A2-3, A3-3, A4), the scheduling draft
(§2.2, §3.3), the runner draft (§4, 15.2, 17.3, 17.6, §19), APPLICATION (A6-2, A7-2, Amendment 9) and DX (§6.2.4, D17,
21-2). **One new record, one new setup offer kind; no operation.**

### A2-1 — the rebuild step `[MUST]`

§4.2's *"a rebuild (§6)"* pointed at a section that has no rebuild. This is the rebuild.

**The road, from what is already drafted.** For the entry this device runs (APPLICATION A9-1), each bundle the entry
binds is an output. A build record about it sits at `app/builds/provenance/{attested_hex}/…`: at the publisher, which
binds the records it holds (APPLICATION A6-2), and at each builder the person accepts (A2-3). Each record names its
request (`request.format`, `request.hash`). **A rebuild runs that request** on the person's own runners, placed by the
person's policy (the scheduling draft §3.3) among the runners the host offers after a passing run (the runner draft
15.2). It produces its own records under the person's key, one more run under the key (PACKAGE A4-1), and an outcome
per output: `agreed`, `differs` or `did not run` (PACKAGE A2-3). *An index from an output to the runs that delivered it
(APPLICATION Q20) is not needed: the road goes output → record → request.*

- **The release does not name its plan.** Which request made which output is what a build record says, signed by its
  builder. A plan field on the release would be a second home for that fact, and the two could disagree.
- **A rebuild with the publisher unreachable.** **[MAY]** An offer (§3) also holds the build records about the offered
  entries' outputs, and each record's request and the closure of its inputs. Then a person who reached the offering peer
  holds everything a rebuild reads. *This is the seed B-460 names: the runner, the request by name, the source and the
  inputs by name.* The records are checked by their signatures and everything else by hash, as for any holder.

- **[MUST] The rebuild's inputs are admitted only through the release's road.** The request and every input it names
  are fetched as members of what the publisher's records name, from the publisher or a holder of them. **The person's
  store holding a hash admits it for no one.** *Otherwise a request naming the hash of a person's private file builds
  that file into an output the person may later publish, and the rebuild's outcome tells the request's author whether the
  person holds it.* This is the runner draft's 17.3 and this draft's Amendment 1, read for a rebuild.
- **[MUST] A rebuild runs code the publisher wrote, under the person's authority.** A step whose stack is a
  `native-stack` runs with the host account's authority and no sandbox (the runner draft §4), so it runs only after the
  person is told, as APPLICATION A7-2 says for a release. A host offers a rebuild without asking only on runners that
  isolate.
- **[MUST NOT]** A rebuild's records are published without the person's act. Publishing them grants read to an
  audience (DX 20-6), and makes the person a builder whom others may accept (A2-3). Unpublished, they tell nobody that the
  person holds the program.
- **A runner of the person's own.** A person may run a step in an environment they already hold wherever the step's
  output is claimed not to depend on it (PACKAGE §2.5's runner; the runner draft 18.4). Their run is still under the same
  key, because the key is the request and its inputs and not the stack that ran it.
- §4.2 stands: a rebuild moves trust from the publisher's binary to the person's own run of the publisher's request. It
  does not move it below the runner's binary.

### A2-2 — signed platform outputs, and the `.dmg` and the `.msi` `[MUST]`

**On macOS and Windows a shipped program carries its publisher's signature inside its bytes** (the runner draft 17.6:
the Hardened Runtime's seal, Authenticode). The signing step's input is the publisher's key, a secret that no record
names (the workload draft §6), so no one else can run it. A rebuild of a signed output therefore differs by construction,
and a comparison against it says nothing about the build.

- **[MUST]** A publisher whose shipped output is signed inside its bytes publishes the record of the step **before**
  signing, and the signing step's record names that unsigned output as its input. A rebuild compares the unsigned
  output, and the signing step is shown as the publisher's own act.
- Whether a reader can also check the signed output, by moving the publisher's signature onto its own unsigned output and
  comparing, depends on the platform's format (Q6).
- **A `.dmg` and a `.msi` are packagings of the payload for a first download**, as §5 says of an AppImage, and not the
  payload. The files they package build only on their own operating system: a `native-stack` step, recorded `hermetic:
  false` (the runner draft §4), under A2-1's telling rule. A host on another platform cannot rebuild them, and says so
  (S7's form).

### A2-3 — the builders a person accepts (answers Q3) `[MUST]`

Q3 called the set a person accepts and DX's *who built this* the same object. **They are two.**

| | what it is | who decides | in the count? |
|---|---|---|---|
| **the accepted set** | the builders whose records the reader reads: a source set, DX §6.2.4's given set, read for build records | **the person**: configuration (PACKAGE §2.4, §7) | **yes**: it is what is counted |
| **who has built an output** | DX index A, `coordinate → who`, the coordinate an output's name | anyone who answers. It can omit and cannot forge (§6.2.4) | **no**: a lead to read from, never a member |

```cddl
accepted = {                      ; type = app/builds/accepted
  builders: [* peer-id],          ; the builders whose build records this person counts
}
```

- **[MUST]** A person may publish their set and another may adopt it. An adopted set is an acquired subject owned by its
  publisher, which bounds the recursion (DX D17): **adopting a set reads its members, never the sets they adopt.** *No
  transitive trust* (`EXTENSION-SUBSTITUTE` §4's rule, read for builders).
- **[MUST]** The number a host shows is computed over the records it found from the accepted set, for the entry it
  runs (APPLICATION A9-2), under one key, and is shown as *found* (§4.1). PACKAGE §2.4's witness count is this number,
  computed by this reader over what it found.
- **[MUST NOT]** A builder found only through index A is counted. A host may show such builders apart, as *found, not in
  your set*. Index A is absent from the corpus today (DX §6.2.4), so until it exists a host finds builders only through
  the set.
- **A setup may offer a set**: `setup-offer` gains `/ { kind: "accept", set: live-ref }`. Like every offer, it is taken
  only by the person's act (§2), so a person's second machine is offered the builders the first one counts.

### A2-4 — the update, corrected and read for a stack set

- **§5 step 2 reads:** the release pointer is a subject the device keeps current (DX §6.6). When a pass runs is the
  host's (DX 21-2). *The timer rule it cited was withdrawn by DX 21-1.* **Learning of a release is not taking it**
  (APPLICATION A9-3): taking an update whose selected entry is a `native-stack` is the person's act.
- **§5 step 3, with Amendment 1, reads for the entry the device runs:** the update fetches the new entry's closure,
  minus the members of a closure obtained by a release's road. An update that leaves this device's entry unchanged
  fetches the new release record and its set, and nothing else.
- **§4.1 step 2 reads for the entry:** the program compares the bundles it runs from against the release's entry for
  this device.

### A2-5 — conformance, and open

- **S9** a request whose inputs name the hash of a person's private file: the input is fetched from the publisher's road
  or cannot be obtained, and the rebuild records `did not run`, never `agreed` off the person's copy. **S10** a rebuild
  with a `native-stack` step: the person is told before it runs; its records stay unpublished until the person acts.
  **S11** a person adopts a set naming `B` and `C`, where `C`'s own set names `D`: records from `B` and `C` are counted,
  `D`'s are not. **S12** a signed macOS output: the rebuild compares the unsigned output named by the signing step's
  record, and reports `agreed` when that matches. **S13** an update that changes only the Windows entry: a Linux device
  fetches the release record and the set, and nothing else.
- **Q6** *(new)* **Checking a signed output.** For each platform's format: can a publisher's signature be moved onto a
  rebuilt unsigned output, so that a reader checks the shipped bytes and not only the step before? Settled by the first
  rebuild of a signed output on its own platform.

**Realization.** A2-1 rests on PACKAGE §2, A2-3, A4-1, the scheduling draft §3.3, the runner draft 15.2 and 17.3, and
APPLICATION A6-2 and A7-2 (rung 1: no new mechanism) · A2-2 on the runner draft §4 and 17.6 and the workload draft §6 ·
A2-3 on DX §6.2.4 and D17, PACKAGE §2.4 and §7, and `EXTENSION-SUBSTITUTE` §4 (rung 4: one record two hosts agree on,
so that a set one person publishes is read by another) · A2-4 on DX 21 and APPLICATION Amendment 9.
