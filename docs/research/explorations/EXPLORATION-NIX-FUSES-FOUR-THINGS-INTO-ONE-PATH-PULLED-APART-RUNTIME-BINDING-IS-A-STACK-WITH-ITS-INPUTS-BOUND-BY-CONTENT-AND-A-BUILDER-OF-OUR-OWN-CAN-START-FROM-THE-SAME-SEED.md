# EXPLORATION — Nix fuses four things into one path. Pulled apart, runtime binding is a stack with its inputs bound by content, and a builder of our own can start from the same seed

**Kind:** exploration — a design-space study. **Authority:** none; the specifications govern.
**Date:** 2026-12-11.

**The question.** Nix and Guix give a program properties that are worth having in any build system: it runs against
exactly the libraries it was built with, whatever the host has installed; two versions of a library sit side by side;
the set of things a program needs is known; and the whole stack grows from a small declared seed. **Which of those
properties belong to the Nix model in general, and which are a consequence of one implementation choice?** Then:
how does a content-addressed system that treats Nix and Guix as two builders among many get the same properties
for programs built by *neither* of them, including by a builder of its own? Where would the present design stop it?

**Why it matters.** If the properties come only from Nix, the system works only as long as Nix does, and every other
build is second-class. If they decompose into parts the system can name, Nix becomes one way of supplying them, the
existing stores are grafted on as they are, and nothing has to be rebuilt from a bare compiler to benefit.

**Reading order.** §1 is the decomposition, and everything else follows from it. §4 is the model. §8 runs the
model through cases. §10 answers *is anything here a wall*.

**Ground rule carried through.** *Determinism is shown by running, never declared.* That is how Nix treats its own
builds (`nix build --check`; nixpkgs measures roughly 69–91% reproducible, Guix about 75%). §4 and §5 apply the same
rule to runtime binding: **a program running in a binding is evidence, and so is its failing to.**

---

## §1 What one Nix store path does: four jobs

`/nix/store/5jq6…-openssl-3.0.13/lib/libssl.so.3` written into a binary's `RUNPATH` is doing four separate jobs.

| job | what it answers | how the path does it |
|---|---|---|
| **identity** | *which bytes are these?* | the hash names the request that produced them (input addressing). Content-addressed derivations make it name the output instead (RFC 0062, experimental) |
| **pin** | *which exact dependency does this program use?* | the path is written **into the program's bytes** at build time: rpath, the ELF interpreter, rewritten shebangs, wrapper scripts (Dolstra 2006, §7.1) |
| **lookup** | *how does the program find it at run time?* | the kernel and `ld.so` read paths, and this is one |
| **closure** | *what must be present for it to run?* | Nix **scans** each output for the hash parts of store paths. A runtime dependency exists exactly when its hash appears literally in the bytes, which the thesis calls *an analogue of conservative garbage collection* (§3.4, §5.1) |

**Fusing them is what makes Nix simple, and each cost of Nix traces to the fusion:**

- **The prefix is fixed forever.** The store directory is part of every path's hash, *"to prevent any possible mix-up
  through the substitute mechanism"* (thesis §6.1); a store object *"cannot be copied to a store with a different store
  directory … it has to be rebuilt, together with all its dependencies"* (Nix manual, *store path*). Every binary
  cache assumes `/nix/store`.
- **A change cascades.** The pin is in the bytes, so a new dependency rehashes every dependent, transitively. *"A
  change to a fundamental package like glibc can affect 50,000+ packages"* (nixpkgs release wiki). Early cutoff (RFC
  0062) removes only rebuilds whose outputs are byte-identical, so it does not help a real security patch.
- **The closure is a guess.** A dependency loaded by a computed name (`dlopen` of a soname) is invisible to the scan.
  A path that merely appears in a string (a compiler in a debug section) is kept. Both happen in practice. A tray library
  loaded with `dlopen` was missing from a measured desktop closure, and a Python and a Perl that never load were present
  (202 MB).
- **Relocation is refused.** It would break the scan and the cache together.

## §2 Where a pin can live: three places, and the consequence of each

Systems differ less in *how exact* their binding is than in **where they record which bytes satisfy a dependency.**

| the pin lives | systems | a dependency changes ⇒ | side by side | dedup |
|---|---|---|---|---|
| **in the dependent's bytes** | Nix, Guix, distri | every dependent rebuilds (or is byte-rewritten: Guix grafts) | unlimited | per store path; whole files identical across versions are hard-linked by `nix-store --optimise` (25–35%) |
| **in a manifest outside the bytes** | 0install selections, a Flatpak runtime ref, Bazel's runfiles `MANIFEST`, an OSTree or OCI commit | the manifest changes; the program's bytes do not | unlimited | by content, across everything (OSTree: one copy of a file shared by every app and runtime) |
| **nowhere: a compatibility class** | Debian, Fedora (the soname) | one package ships; dependents unchanged; restart | only across sonames | not needed: one copy per soname |

**Two observations follow.**

1. **Exactness does not require the pin in the bytes.** 0install binds exactly with no fixed path: an implementation
   is stored by the digest of its manifest, a *selections document* records each chosen implementation's digest and
   *"contains all the information needed to launch a program"*, and bindings deliver the location through environment
   variables. Binaries locate their own files relative to themselves, because 0install *"doesn't allow binaries to
   include hard-coded paths"*.
2. **Every way of changing a dependency without rebuilding its dependents is a compatibility claim.** A Debian
   backport claims the soname contract still holds. A Flatpak runtime update claims every app on it still runs. A Guix
   graft rewrites the old store path to the new one inside every dependent's bytes and requires *"the same SONAME and
   binary-compatible"* (Guix manual, *Security Updates*): an unverified ABI assertion layered over an exact model.
   **The claim is unavoidable. The question is only whether anyone checks it.** In the system studied here, checking
   it is a run, and a run is a record.

## §3 Is a fixed path required for exact binding?

**No. It follows from the lookup interfaces, plus one design choice.**

- The kernel resolves an ELF's `PT_INTERP` and a script's `#!` as **paths** (execve(2)). A relative one resolves
  against the caller's working directory, which is useless.
- `ld.so` resolves `DT_NEEDED` **names** through `DT_RPATH`, `LD_LIBRARY_PATH`, `DT_RUNPATH`, `/etc/ld.so.cache`, then
  `/lib` and `/usr/lib`. `$ORIGIN` is the one built-in way to say *relative to me* (ld.so(8)).
- Programs built with `configure --prefix` bake their data directories in as paths.

So **something in the program names a path or a name, and something at run time must make that path or name resolve
to the right bytes.** Nix chose to make the path the bytes' identity, which is what lets it scan. That choice is not
required by the interfaces. The alternatives on the record, by what they ask of the host and whether the program's
bytes depend on where it is installed:

| mechanism | examples | host must provide | bytes depend on install location |
|---|---|---|---|
| **A** soname + search path | Debian, Fedora | `ld.so`, FHS layout | no (names only) |
| **B** absolute path, global prefix | Nix, Guix, distri | that exact prefix | yes, but the prefix is the same everywhere |
| **C** relative to self | `$ORIGIN`, AppImage, Bazel runfiles, 0install's own files | nothing beyond `ld.so` | no |
| **D** rewrite the prefix at install | Spack, conda | a rewrite tool, padded build prefixes | **yes, and differently per host** |
| **E** namespace mount at a canonical path | Flatpak (`/usr`, `/app`), `guix pack -R`, Snap layouts, a closure bundle under bubblewrap | user namespaces, or a ptrace or libc-interception fallback | only a canonical virtual path |
| **F** environment injection | 0install bindings, Nix wrappers, Bazel `RUNFILES_DIR` | a wrapper or runner that sets them | no (0install); yes when the wrapper is itself baked (Nix) |
| **G** content-addressed filesystem, verified on read | composefs (overlayfs + EROFS + fs-verity), OSTree checkouts | kernel support | the tree is location-free; files inside still use A–F |

**D is the one to avoid.** Rewriting a prefix inside binaries makes the installed bytes differ per host, which breaks
naming by content, and it is fragile at the compiler level. Spack must build under padded prefixes so a rewrite never
grows a string, and a pending change proposes moving its padding from 128 to 256 bytes because GCC splits shorter string literals into vector
constants that relocation cannot patch.

**E is measured working in this ecosystem's own builds, end to end.** A closure of whole Nix store paths, packed as a
squashfs, was mounted at `/nix/store` by bubblewrap, with PRoot where user namespaces are refused. It ran a desktop
application on a clean Debian with neither `/nix` nor `/gnu`. Under bubblewrap and under PRoot it drew identical pixels, and the
controls failed as they should. `guix pack -R` does the same with a static C wrapper, and Flatpak does it for every app it runs.

## §4 The model: a stack whose inputs are bound by content

Pulled apart, the four jobs land in four places. **All four already have a home here, and two small pieces are
missing.**

| job | here |
|---|---|
| **identity** | content names: every output is named by its bytes, every file and chunk held once (`EXTENSION-CONTENT`) |
| **pin** | **a stack whose input mounts are bound to bundle names**, carried with the release (missing piece 1, below) |
| **lookup** | **a runner**, which places each mount at its path by whichever of C, E, F and G the host supports (missing piece 2) |
| **closure** | the stack's bound inputs: **declared**, and **shown** by running the program in exactly them. Never scanned: scanning is a guess that fails both ways (§1) |

**A stack is already a runtime binding.** The runner interface's unit is a stack: an environment, a command, and
mounts. Each mount says where it appears in the environment (an absolute path), and a store of many paths can be
presented beneath one directory by declaration, which is how a Nix closure appears at `/nix/store`. A job's inputs are
each bound to a bundle name, and a run reads exactly that tree. So *run this program with exactly these libraries at
exactly these paths* is a stack whose input mounts are those libraries' bundles at the paths the program's bytes name:

- **a Nix-built program**: one mount, its closure, presented at `/nix/store`. Nix's scanned references are carried
  beside it as a foreign claim, never as its authority;
- **a program built with `--prefix=/opt/app`**: a mount at `/opt/app`, and one at each library path its bytes name;
- **a program built relative to itself (C) or reading variables (F)**: its mounts anywhere, and the paths passed in
  the stack's environment variables.

**The two missing pieces:**

1. **A release cannot carry its inputs already bound.** Today a stack's inputs are bound to bundle names when someone
   applies it. That is right for a build step, whose inputs are the requester's. For a program that must run against
   what it was built with, the binding is part of the release: the same program with other libraries is a different
   thing to run. What is missing is a stack whose input mounts are bound **in the content-named object itself**, so the
   release names them. It is the selections document of §2, and it is the only new shape.
2. **A native stack cannot place a mount at an absolute path.** On the host itself a mount appears under the run's
   working directory. Mechanism E needs a mount at `/nix/store` or `/opt/app` in a **private view of the host**: the
   host's own root visible, the declared mounts placed over it, nothing else changed. The measured bubblewrap road is
   exactly that. It is a property of the native environment, and the run records which view it was given.

**Which mechanism a host uses is the runner's translation.** On Linux with user namespaces it is E. Without them, the
ptrace or interception engines `guix pack -RR` uses. Where no namespace exists at all, a program built for C or F runs
as it is, and a program built for B needs a guest. **What fills each path is not the host's choice.** It is visible
across hosts, because the same release must run on a stranger's machine, so it is specified, in the stack.

**What a binding claims, and how it is checked.** *"This program runs with these bundles at these paths"* is a claim,
exactly as *"this request produces these bytes"* is. It is checked the same way: a run, recorded with its settings,
and the run is evidence. A stack whose inputs match what the program was built against carries the build's evidence.
A new stack that binds a different bundle at one path (a patched library in place of the built one) is a **rebind**:
a compatibility claim like a graft or a backport, shown by running the program in it. Grafts, backports and runtime
updates have this shape; the difference is that here the check produces a record anyone can read.

**What this gives back, property by property:**

- **exactly the library it was built with**: the stack names each input by content, and the runner places those bytes
  and no others at its path;
- **side by side**: two programs, two stacks, two views; nothing global to collide;
- **dedup**: every bundle is held once by content, files and chunks included, **whichever builder made it**;
- **knowing the closure**: the bound inputs are the closure. One that is missing fails the run, and the failure is a
  finding, not a silent fallback to the host's library;
- **no fixed prefix**: required only by programs whose bytes name one (B), and supplied virtually by the runner.

## §5 Hermetic and sandbox, re-read

A run record carries `sandbox` (the isolation observed) and `hermetic` (whether everything the run read was named).
**Neither implies the output is deterministic.** A sandbox removes environment variation; a deterministic tool
ignores it; neither implies the other. What they buy is **the resolution of a disagreement.** Two runs under one key
that reach two outputs, both hermetic and sandboxed, point at the tool itself: timestamps, ordering, randomness. The
same disagreement with an unsandboxed run points first at the environment. So they are diagnostic settings. They
never qualify a run, and never certify one. The same holds when a program runs: whether it was given only its declared
mounts (E, G) or could also reach the host's libraries (A) is a setting of the run, recorded, and it is what lets a
failure be located.

## §6 A builder of our own, as a parallel to Nix and Guix

Guix is a second implementation of Nix's model: its own store, its own language, its own package set, the same
derivation format. **A builder of this system's own could stand beside both the same way.** What it needs, and what
already exists:

| part | Nix / Guix | here |
|---|---|---|
| **a seed** | both now root x86 in the same `stage0-posix` hex0 seed (181 bytes in nixpkgs, which merged `minimal-bootstrap` into its standard environment; 357 bytes in Guix's 2023 full-source bootstrap). What remains trusted: the kernel, the build daemon, and Guix's 25 MiB static Guile driver | a seed is a content-named input like any other; **the same seed can root this builder**, which makes the seed the one point the three share |
| **a package set** | one nixpkgs commit; a set of Guix channel commits | requests as entities, pinned by content |
| **requests** | derivations (`.drv`, one ATerm format shared by both) | a request is an entity; a foreign request is held as its bytes |
| **inputs named by content** | fixed-output derivations; otherwise input addressing | the convergence key's input names; outputs by content |
| **runs, compared** | `--check`, `guix challenge` | run records; agreement is evidence under a key |
| **a store layout and a binding** | `/nix/store`, `/gnu/store`, pin in bytes | **the choice below** |

**The one real choice is what prefix the builder bakes into what it builds.** Three options, each with its price:

1. **Input-addressed prefixes, as Nix does.** Exactness in the bytes; the full cascade (§1).
2. **Content-addressed prefixes.** The prefix is the output's own hash, which the output contains, so it needs
   hashing modulo self-references (thesis §6.3.2, RFC 0062). The cascade remains, because the dependents' bytes still
   name it.
3. **A stable path per package name** (`…/openssl-3`), filled per process by the stack's bound inputs. distri's
   per-package paths are the nearest precedent, though distri pins name and version rather than content. **No
   cascade:** a patched library changes the stack, not the dependents. **Exactness** comes from the stack plus the
   runner, and a rebind is a claim checked by running (§4).

**Lean: 3, with 1 kept possible.** Option 3 is the one that gives Nix's qualities without Nix's cascade, and it is
what a stack with bound inputs already describes. Option 1 is what a builder emitting Nix-compatible outputs would
use, and the same stack covers it.

**Where option 3's path is anchored depends on the platform.** macOS and Windows have no unprivileged way to give one
process its own view of the file system: no mount namespaces, `chroot` for root only, a new root directory only through
an administrator's one-time setup. Both platforms' own norm is lookup relative to the program (`@rpath` and
`@loader_path`; the executable's folder and private side-by-side assemblies). So the stable path is anchored **relative
to the program everywhere**, which a native stack already provides by placing its mounts under the run's directory,
and **at an absolute path only where a private view exists** (Linux, or a guest). Code signing adds one rule on both:
rewriting a signed binary breaks its signature, so an output is named by its signed bytes and nothing after the build
rewrites it.

**If Nix went away.** What this system holds survives it: the requests as entities, every output by content, the run
records, and the seed. Rebuilding from those needs a builder that can execute the requests. Nix's own evaluator and
builder are themselves content-named inputs that can be kept. Beyond that, a parallel builder from the same seed is
the road, as Guix showed it can be walked. **Its cost is the package set, not the mechanism:** Guix's bootstrap graph
alone is more than 22,000 nodes. Reusing Nix's and Guix's outputs while they exist, and keeping their requests, is
what makes that cost optional rather than up front.

## §7 Dedup against predictability, made precise

The trade between storage and predictability is real, but most of it is in the rebuild, not in the bytes.

- **What Nix pays.** In the JFP 2010 measurement, a one-character change at the root of a NixOS configuration
  changed every path, yet **77,702 of 89,150 files were identical** to the old ones, and `nix-store --optimise` saved
  57%. Without it, keeping two generations costs about twice the space. Within one configuration, Nix generally holds
  one version of each dependency; the duplication accumulates **between** generations and **across package-set
  snapshots** (one measured case held glibc four times, from packages taken on different days).
- **What a content store recovers.** Files and chunks are held once by content, automatically, across every producer.
  So most of the **storage** cost of the cascade disappears: unchanged files are not stored or fetched twice, and a
  changed file shares every chunk the change did not reach. In 2005 Nix measured a glibc fix at 188.6 MB as whole
  files against 598 KB as binary patches. Nix 2.0 removed the patch mechanism, so a channel bump today fetches whole
  store objects. **Chunk-level content addressing is the general form of that patching. That is an inference here,
  and a measurement is owed.**
- **What it does not recover.** The **rebuild and verification** cost of the cascade. A dependent whose bytes name a
  new store path is a new output, built and checked again. Only moving the pin out of the bytes (§6 option 3) removes
  that. In exchange, exactness becomes a compatibility claim checked by running.
- **What Nix's model buys that the traditional one does not**: the dependency structure is explicit and queryable
  (`nix why-depends`, `nix path-info -rS`). A stack's bound inputs keep that property without a scan.

## §8 Cases: what happens when something changes

| case | Nix | Guix | Debian / Fedora | Flatpak | image OS (bootc, Silverblue) | here |
|---|---|---|---|---|---|---|
| **C1 a security patch to a core library** | every dependent rebuilds (≥ 1,000 rebuilds goes through `staging`); one glibc fix measured 9 days from merge to rebuild; users fetch whole store objects | graft: build the fix, rewrite the old path in every dependent's bytes, same length required | one backported package; dependents unchanged; restart | one runtime update fixes every app on it (one current runtime branch serves about 1,087 apps) | a new image; per-file or per-layer download | **rebuild** (exact; content store keeps the unchanged files and chunks) **or rebind** (a new stack binding the patched library; program bytes unchanged; shown by running) |
| **C2 the compiler changes** | rebuild the world | rebuild the world | rebuild selectively, by policy | runtime SDK rebuild | new image | rebuild: outputs really change, and no layout avoids that. Only early cutoff saves the unchanged ones |
| **C3 two programs need two versions of one library** | fine | fine | only if their sonames differ | different runtimes | one version per image | fine: two records, two views |
| **C4 one application updates** | its closure differs | same | one package | one app | new image | a new release; fetch what is not held |
| **C5 the whole system updates, then rolls back** | a new generation; `/etc` swapped atomically; services and state are not atomic, and a database migration does not roll back | same | not atomic | per app | a new image; `bootc rollback` reorders boot entries; `/var` is shared and not versioned | a release pointer and its previous release; state is the open part, as it is everywhere |
| **C6 Nix goes away** | n/a | unaffected | unaffected | unaffected | unaffected | requests, outputs and records survive; Nix's binaries are kept by content; a parallel builder from the same seed is the long road |

**C5 is the same finding in every system:** code is atomic and rollback is cheap, and **state is never versioned with
it.** No system studied solves that, and none should be expected to here.

## §9 The verbs, translated

| Nix / Guix / others | here |
|---|---|
| `nix build`, `guix build` | run a request; the output is named by content; a run record |
| `nix build --check`, `guix challenge` | another run under the same key, compared |
| substitute from a binary cache | fetch by content from any holder; a cache is transport, not authority |
| `nix copy` | offer a release's closure to a peer |
| `nix profile install`, `flatpak install` | adopt a release |
| generation, `--rollback`, `bootc rollback` | the release pointer and its previous release |
| `nix-collect-garbage` | collect what no adopted release reaches |
| `nix-store --optimise` | nothing to do: the store already holds each file and chunk once |
| `nix why-depends`, `nix path-info -r` | walk a stack's bound inputs |
| flake lock, channel, `guix describe` | a package set pinned by content |
| `guix time-machine` | re-run a pinned package set's requests |
| Guix graft, `replaceDependencies`, a backport | a rebind: a new stack binding a different bundle at one path, shown by running |
| `guix pack -R`, `nix bundle`, AppImage | a runner placing a stack's mounts in a private view (E) |
| 0install selections, Flatpak runtime ref | a stack with its inputs bound |

**The verb that looked missing, *start this program with exactly its inputs*, is running a stack** (with a person
present, the attended lifecycle). Every system above has one: Nix's wrappers, Flatpak's `run`, Guix's pack wrapper,
0install's runner. What is missing is not the verb but the two pieces of §4.

## §10 Walls: what in the present design could stop this

Each item below is something a reader of this system's drafts would meet. None is fundamental.

1. **An earlier scope note put *"sandbox filesystem layout"* and the sandbox backend outside the specification.** The
   backend (which tool makes the namespace) is rightly a host's choice. **What fills each path is not**: it is visible
   across hosts. The note needs that split stated, or it reads as excluding §4.
2. **The software-tree convention refuses or reports an entry that names another bundle (its open question O3).**
   A stack's bound inputs are exactly references to other bundles, so they must not be built as bundle entries. They
   belong in the stack, beside the payload. O3 should be answered with that in view.
3. **The build record's cache key is input-addressed** and so forecloses early cutoff by construction. The correction
   (key the request and the output content separately) is already identified and not yet applied.
4. **A release's payload is defined as its installed files.** That is right for the bytes. The stack that runs them, with its
   inputs bound, is a second part of a release, and nothing yet says so.
5. **The base of the build family names no term only one operating system has.** `ld.so`, `PT_INTERP`, sonames and
   namespaces are Linux and ELF terms, so they belong in a kind document for ELF programs, not in the base. The base
   says only *a mount appears at a path, and is bound to content*, which it already says. Not a wall, but a placement rule the design must keep.

**Is anything fundamentally wrong?** Not found. Naming by content, records of runs, a declared closure checked by
running, and a cache as transport are each what the analysis above arrives at independently. The gap is one record
shape and one environment property, not a change of model.

## §11 Open, and what would settle each

| # | question | settled by |
|---|---|---|
| R1 | Does chunk-level dedup recover what Nix's removed binary patches did, across a package-set move? | the update size between two closure bundles of one program at two package-set revisions, at file and chunk level |
| R2 | Does a path-per-name builder (§6 option 3) break programs that re-execute themselves by absolute path (distri found meson does)? | one such program run in a private view |
| R3 | Where user namespaces are refused (some distributions restrict them), which fallback holds: ptrace, interception, or a guest? | a run on such a host |
| R4 | macOS and Windows have no unprivileged per-process view (§6). C is each platform's norm; F is fragile on macOS (`DYLD_*` is purged across protected binaries). Does every program our builder targets build for C there, and what of one that cannot? | a program built for C run on each, and one that cannot be |
| R5 | Should a stack also say which mechanism a program was built for (B, C, F), so a runner can refuse a host that cannot supply it? | the first runner on a second platform |
| R6 | Can a content-named artifact from an ordinary container build enter a Nix closure as a fixed-output input and keep the consumer reproducible? It is proposed and the mechanism is measured for Nix sources, but the experiment itself is not recorded | that experiment |

## §12 What this does not establish

- **Neither missing piece is drafted.** §4 is a model, not a specification; the private view is measured, as a tool, not as a runner.
- **It does not make a rebind safe.** It makes the compatibility claim checkable, and the check is a run that can
  pass on a path the program did not exercise.
- **It does not solve state.** C5 holds here as everywhere.
- **The dedup claim in §7 is an inference until R1 is measured.**
- **The field numbers quoted are others' measurements**, read from the sources below.

## References

- E. Dolstra, *The Purely Functional Software Deployment Model*, PhD thesis, 2006 — https://edolstra.github.io/pubs/phd-thesis.pdf (§2, §3.4, §5.1, §6.1, §6.3.2, §7.1)
- E. Dolstra, *Efficient upgrading in a purely functional component deployment model*, CBSE 2005 — https://edolstra.github.io/pubs/eupfcdm-cbse2005-final.pdf
- E. Dolstra, A. Löh, N. Pierron, *NixOS: A purely functional Linux distribution*, JFP 2010 — https://edolstra.github.io/pubs/nixos-jfp-final.pdf
- Nix manual: store paths, `nix-store --optimise`, `nix why-depends`, `nix path-info`, release notes 2.0 — https://nix.dev/manual/nix/latest/
- RFC 0062, content-addressed paths — https://github.com/NixOS/rfcs/blob/master/rfcs/0062-content-addressed-paths.md
- nixpkgs: `CONTRIBUTING.md` (staging), `pkgs/stdenv/linux/`, `minimal-bootstrap`, `replace-dependencies.nix`; release wiki — https://github.com/NixOS/nixpkgs · https://nixos.github.io/release-wiki/Release-Process.html
- Guix manual: The Store, Invoking guix pack, Security Updates (grafts), Full-Source Bootstrap — https://guix.gnu.org/manual/
- Guix blog: *The Full-Source Bootstrap* (2023), *Tarballs, the ultimate container image format* (2018), seed reductions (2019, 2020) — https://guix.gnu.org/en/blog/
- stage0 seeds — https://github.com/oriansj/bootstrap-seeds · live-bootstrap — https://github.com/fosslinux/live-bootstrap · bootstrappable.org · D. A. Wheeler, Diverse Double-Compiling — https://dwheeler.com/trusting-trust/
- Spack binary caches and relocation — https://spack.readthedocs.io/en/latest/binary_caches.html · https://github.com/spack/spack/pull/53348
- conda-build, making packages relocatable — https://docs.conda.io/projects/conda-build/en/latest/resources/make-relocatable.html
- 0install: manifest, feed, selections specifications; FAQ; comparison — https://docs.0install.net/
- Flatpak: basic concepts, under the hood, conventions — https://docs.flatpak.org/ · OSTree — https://ostreedev.github.io/ostree/
- composefs — https://github.com/composefs/composefs · fs-verity — https://docs.kernel.org/filesystems/fsverity.html
- bootc — https://bootc.dev/bootc/ · rpm-ostree — https://coreos.github.io/rpm-ostree/ · Universal Blue — https://universal-blue.org/
- M. Stapelberg, distri — https://michael.stapelberg.ch/posts/2019-08-17-introducing-distri/ · https://michael.stapelberg.ch/posts/2020-05-09-distri-hermetic-packages/
- Bazel runfiles — https://bazel.build/extending/rules#runfiles · AppImage — https://docs.appimage.org/ · Snap — https://snapcraft.io/docs/the-snap-format
- Debian Policy §8 (shared libraries) — https://www.debian.org/doc/debian-policy/ch-sharedlibs.html · the 64-bit `time_t` transition — https://lists.debian.org/debian-devel-announce/2024/02/msg00000.html
- ld.so(8), execve(2) — https://man7.org/linux/man-pages/
