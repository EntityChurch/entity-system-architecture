# Guide: Persistence

**Version**: 1.0
**Status**: Active
**Source:** A three-impl response surfaced the persistence-grounding gap; this guide is rewritten to defer to the existing specs rather than redefine.

---

## What this guide covers

How peers persist on disk. The on-disk layout for entity-core peers is **already normatively specified** by `SDK-OPERATIONS.md` §15 (Configuration Directory) and extended for identity-aware peers by `SDK-IDENTITY-INFRASTRUCTURE.md` §8.4 (identity bundle layout). This guide reads those specs back into developer-readable form, fills small alignment gaps (storage filename, env-var name), and elevates the dispatch-index re-registration callout from spec footnote to first-class guidance.

In scope:

- The three-layer mental model — configuration directory, per-peer state, runtime state in the tree.
- Platform mappings for the configuration directory (Linux / macOS / Windows / Godot).
- Storage backend selection (memory / SQLite / future).
- What survives restart vs what's recomputed, and what a restart does to authority.
- Identity-aware vs V7-only modes.
- Application state on disk — there isn't any direct representation.
- Application startup sequence including handler re-registration.

Out of scope:

- **Redefining the on-disk layout.** SDK-OPERATIONS §15 is normative; this guide reads it back.
- Specific SQLite schema design (implementation detail of `core/store/sqlite.rs`).
- Cross-peer sync at startup (handled by sync engines).
- Backup / disaster recovery beyond "back up the configuration directory" and what a restore does to authority (§4a).
- Cross-impl entity-tree exchange formats (covered by V7 wire-format).

---

## 1. The three layers

Persistence sits in three layers, each with a clean responsibility.

### 1.1 Configuration directory — where stuff lives on disk

`~/.entity/` (SDK-OPERATIONS §15 default; env-var/CLI-overridable per §15.3).

```
~/.entity/
├── identities/{name}/          Keypair material (V7-only) or identity bundle (identity-aware)
└── peers/{name}/               Per-peer state
    ├── keypair                 Runtime peer keypair
    ├── config.toml             Startup config (listen addr, storage backend, extensions)
    ├── identity.toml           OPTIONAL — present iff peer is identity-aware
    └── store.db                The peer's tree (when storage_backend = "sqlite")
```

The configuration directory is **per-user**, not per-app. Multiple apps coexisting on a machine share `~/.entity/` the same way they share `~/.ssh/` or `~/.gnupg/` — by convention, by user filesystem permissions, and by per-peer naming inside the directory.

### 1.2 Per-peer state — one peer, one tree

Peers are indexed by **name** (a local user-chosen alias) inside `~/.entity/peers/{name}/`. The peer-id is derived from `peers/{name}/keypair` and is not the directory name.

A peer is one tree (one DB), one keypair, one optional identity binding, one config. There is no separate "app peer" vs "network peer" at the persistence layer — there are just peers. Whether a peer's tree happens to host application namespaces (`app/workbench-01/...`, `app/calculator/...`) or only system + protocol state is a property of the tree's contents, not a property of the on-disk structure.

If a user runs multiple impls of the same conceptual application (Go workbench, entity-browser-rust workbench, Godot workbench), they spin up peers under different names — `peers/workbench-go/`, `peers/workbench-entity-browser-rust/`, `peers/workbench-godot/`, or whatever the user picks. Different names = different keypairs = different peer-ids = no interference. They can also share, by pointing multiple impls at the same `peers/{name}/`, but that means running the same peer through different impls — uncommon and not generally recommended (concurrent live runs of the same peer-id is not supported behavior).

### 1.3 Runtime state lives in the tree, not on disk

Once a peer is up, its operational state — known peers, transports, configuration parameters, peer aliases, active connections — lives **in its own tree** as entities under `system/transport/*`, `system/config/*`, `system/peer/*`, `system/connection/*` (per `proposals/PROPOSAL-OPERATIONAL-STATE-TYPES.md`). Active connections are the exception to recovery: a `system/connection` entry lives exactly as long as its session and is never persisted (ENTITY-CORE-PROTOCOL.md §3.13), so it is swept at boot (§4b). A handler that needs the keepalive interval reads `system/config/connection`. On crash restart, the peer reads its own tree to recover known peers and their transports — **the tree is the recovery mechanism.**

What's on disk, then, is:

- **Bootstrap state** — keypair, minimal `config.toml` with enough to start the peer (storage backend, listen addr, extensions list). Read once at startup.
- **The tree itself** (`store.db`) — once the peer is up, all further state changes go through the tree, persisted by the storage backend.
- **Identity bundle** (when identity-aware, per SDK-IDENTITY-INFRASTRUCTURE §8.4) — controller/agent/quorum keypairs, identity manifest. Loaded at startup, referenced by `peers/{name}/identity.toml`.

Application state (`app/{app-id}/...`) is part of the tree, persists with it, and isn't a separate concern at the on-disk layer.

---

## 2. Platform mappings for the configuration directory

`~/.entity/` is the SDK-OPERATIONS default; deployments often want platform-native data dirs. SDK-OPERATIONS §15.3 MUSTs env-var/CLI override support; the recommended env-var is `ENTITY_DATA_DIR`.

| Platform | Typical resolution | Mechanism |
|---|---|---|
| Linux native | `$XDG_DATA_HOME/entity/` (default `~/.local/share/entity/`) | XDG Base Directory; `directories` crate / equivalent |
| macOS native | `~/Library/Application Support/entity/` | Apple HIG; `directories` crate |
| Windows native | `%APPDATA%\entity\` | Known-folder API; `directories` crate |
| Godot project | `user://entity/` | Godot's `user://` resolves per-OS |
| Server / containerized | `/var/lib/entity/` or env-var-set path | Operator deployment choice |
| Test / hermetic | `$TMPDIR/entity-test-{n}/` | Per-process, cleaned up |

The default `~/.entity/` is fine for development; production deployments override.

---

## 3. Storage backend selection

| Backend | When | Caveats |
|---|---|---|
| **In-memory** | Tests, ephemeral workers, library embedding where the host owns persistence. | Lost on shutdown, and with it every issuance record: after a restart the peer honors nothing it issued before, and its holders re-establish (§4a). |
| **SQLite** | Native desktop apps, server peers, anything user-persistent. | Single-process write access; WAL mode handles concurrent readers. Recommended `store.db` filename. |
| **Future backends** | (Reserved) — RocksDB, FoundationDB, browser IndexedDB for WASM, custom. | The store trait is normative; backends are implementation-defined per SDK-OPERATIONS §16.4. |

Per peer, picked at construction time via `config.toml` `storage_backend = "memory" | "sqlite" | ...` (current Rust convention) or equivalent.

Decision flow:

- Native desktop apps → SQLite by default.
- Server peers → SQLite.
- CLI tools → memory unless persistence is meaningful for the use case.
- Tests → memory; hermetic temp dir for SQLite tests.
- Library embedding → ask the host application.

---

## 4. What survives restart, what's recomputed

| State | Persists? | Notes |
|---|---|---|
| Entity tree (the peer's data) | Yes (with persistent backend) | The whole point of persistence. App state, system/operational state, identity bindings — all in here. |
| Keypair | Yes (file in `peers/{name}/keypair`) | Independent of the tree's storage backend. |
| Identity bundle | Yes (files in `identities/{name}/...`) | Per SDK-IDENTITY-INFRASTRUCTURE §8.4. |
| Bootstrap config | Yes (`peers/{name}/config.toml`) | What's needed to start the peer; not the same as runtime `system/config/*` entities. |
| Runtime operational state (`system/transport/*`, `system/config/*`, `system/peer/*`) | Yes (lives in the tree) | Per PROPOSAL-OPERATIONAL-STATE-TYPES; recovered on restart by reading the tree. |
| Active connections (`system/connection/*`) | **No** | Never persisted; a durable store that still holds an entry after a crash is swept at boot (ENTITY-CORE-PROTOCOL.md §3.13; §4b). |
| Issuance records (`system/capability/issued/*`) and revocation markers (`system/capability/revocations/*`) | With the tree — but see §4a | Which of the two restart readings a peer is in decides what it may keep. |
| Query indexes | Implementation-defined per EXTENSION-QUERY | Some persist, some always-rebuild. |
| Subscription state | No | `subscribe()` is per-process; re-establish at startup. |
| `watch()` sessions | No | L0 watch is in-memory pattern matching. |
| **Dispatch index (handler bodies)** | **No** | Manifest in tree survives; in-memory callable doesn't. **Application MUST re-register at startup** per SDK-OPERATIONS §11.6.6. |
| In-flight continuations | If persisted via EXTENSION-CONTINUATION | Without that extension, restart loses in-flight work. |
| TCP listeners / sync engines | No | Re-established by peer construction. |

The dispatch-index row is the callout: **register your handlers in your startup path**, not just at install. The manifest in the tree is the *declaration* (handler exists, this op, this grant); the language-native callable that actually runs is held in the dispatch index in memory and is gone at restart.

### 4a. What a restart does to authority

Most state is **positive**: a policy entry, a stored grant, an issuance record. Losing it narrows what the peer honors. The core has one **stored negative**, whose presence refuses: revocation markers (ENTITY-CORE-PROTOCOL.md §5.1). A peer that installs `EXTENSION-ONCE` holds a second, its records (EXTENSION-ONCE §4.2). Losing either would widen what the peer honors, and the core rules that losing state never widens it (core §1.12 P-12).

The rule that keeps that true is ENTITY-CORE-PROTOCOL.md §5.1 *Across a restart, one of two*: **either every revocation marker the peer wrote survives the restart, or none of the authority a marker can end does** — no issuance record, and no stored entry carrying `minted_under` (core §6.2). It works because a peer honors a root it signed only while it holds that root's issuance record at `system/capability/issued/{hex(h)}` (core §5.1, §5.5). A peer with no records honors nothing it issued before, so a lost marker has nothing left to protect. `EXTENSION-ONCE`'s records have the same shape, at a peer that installs it (EXTENSION-ONCE §4.5): every admitted record survives, or the peer waits out the quiet period.

How each kind of store reads it:

| Store | Branch | What the peer does at start |
|---|---|---|
| **Memory-only** | the second, by construction | Nothing. It starts with no records, so it honors nothing it issued before the restart, and its holders re-establish: a handshake token is re-minted at the next `authenticate`; a longer-lived root, or a delegated chain under one, has to be issued again. Every token it mints carries a fresh random `nonce` (core §3.6, §5.1), so nothing minted after the start reproduces a token minted before it, whatever the clock reads. |
| **Durable**, every write on its medium when acknowledged (SQLite with a synchronous commit, for example) | the first | Nothing for authority. Records and markers are in one store, and a marker that was acknowledged is still there. |
| **Mirrored** — a memory store serving, a durable mirror behind it | the first only if it can show that every marker write completed at the mirror | Otherwise the second branch (below). A mirror that halted answers the write `207` (core §6.10), which is exactly the case where it cannot show it. |
| **Acknowledges before the write is on its medium** — write-behind, a relaxed-durability commit, a browser store such as IndexedDB or OPFS that buffers | treated as mirrored | The same as mirrored. Committing records and markers in order in one store is not enough: a record is written at mint and its marker later, so losing the unflushed tail loses the marker and keeps the record. |

**The second branch, at start.** Before the peer accepts external EXECUTEs, it holds no issuance record and no stored entry carrying `minted_under`: it removes every binding under `system/capability/issued/`, and every policy entry or handler grant minted at a caller's request (core §6.2 *Mints at a caller's request*). It keeps whatever markers it has; they only refuse. Authority the peer derives from its own configuration at every start — the seed policy (core §6.9a), the handlers it installs itself — is issued again by that act, under new records. Holders of anything else re-establish.

**Restore from an earlier state is a restart.** A backup, a snapshot or a rolled-back volume comes back with markers only as of its own point. A root issued before that point and revoked after it returns with its record and without its marker. So *survives* is measured against every marker the peer **wrote**, never against the markers in the state it restored, and restoring records and markers together does not by itself meet the first branch (core §5.1). The procedure:

1. **Show what was written after the restored point.** The peer may take the first branch only if it can show that no marker it wrote was lost: that it wrote none after the restored point, or that every one it wrote then is in the restored state. That evidence has to come from somewhere the snapshot does not hold — a marker-write log kept on another medium, for example. A snapshot cannot vouch for what happened after it.
2. **Otherwise take the second branch** as above: no issuance records, no stored `minted_under` entries, markers kept, configured authority issued again, holders re-establish.
3. **`EXTENSION-ONCE`'s records the same way** (EXTENSION-ONCE §4.5), at a peer that installs it: unless every record it admitted survived, refuse `execute` through the quiet period.

Whether a deployment offers restore at all is its own choice. What a restored peer may keep is not.

### 4b. The boot sweep of `system/connection/*`

A `system/connection` entry is a record of a session, and it lives exactly as long as its session (ENTITY-CORE-PROTOCOL.md §3.13). It is never persisted: **a peer holds no `system/connection` entry at boot.** A clean shutdown closes every session and removes its entry. A crash runs no close, so a durable store can come back holding entries for sessions that no longer exist. Remove every entry under `system/connection/` at start, before the peer accepts connections or EXECUTEs, so nothing reads a stale session as live. No session survives a restart; a remote peer re-authenticates.

---

## 5. Identity-aware vs V7-only modes

Both modes are valid per SDK-OPERATIONS §15.1 / §15.2 / §15.4.

### 5.1 V7-only mode

No identity extension. Flat keypair files under `identities/{name}/{public_key, private_key}`; `peers/{name}/` with `keypair` + `config.toml` + `grants.toml`. Suitable for development, simple deployments. Absence of `peers/{name}/identity.toml` signals V7-only.

### 5.2 Identity-aware mode

Identity extension installed. `identities/{name}/` becomes the bundle directory (controllers, agents, quorum constituents, `identity.toml`). `peers/{name}/identity.toml` references the bundle. See SDK-IDENTITY-INFRASTRUCTURE §8.4 for the full layout.

### 5.3 Migration

`BootstrapFromExistingKeypair` (SDK-IDENTITY-INFRASTRUCTURE §8.1) promotes a V7-only peer to identity-aware without changing the peer-id. Bundle is created in `identities/{name}/`, `peers/{name}/identity.toml` is added pointing at the bundle, the peer's keypair is unchanged. No retroactive migration of contacts.

---

## 6. Application state on disk — none directly

Worth saying explicitly because it counters a natural misconception:

**Application state has no direct on-disk representation.** When an application writes to `app/{app-id}/workspace/windows/3/state`, that's a write into the host peer's tree. The on-disk effect is "the peer's `store.db` got an updated row." There is no `app-peer.db` separate from any other peer's DB; there is no per-app filesystem directory. Apps live inside peer trees.

Implications:

- **Sync property** (per `GUIDE-ENTITY-WORKBENCH-APP.md`): pulling `app/{app-id}/*` out of the peer's tree gives you the app's portable state, regardless of where the tree is stored.
- **Multi-app on one peer** (workbench + calculator coexisting) shares one DB because they share a peer.
- **Multi-impl on one machine** (Go workbench + Godot workbench) means two different peers, two different DB files under different `peers/{name}/`.

---

## 7. Application startup sequence

Concretely:

1. **Construct the peer** — load keypair, open DB, replay operational state from tree.
2. **Re-register handlers** — for each handler the application provides, call `register_handler` so the in-memory dispatch index is populated. Steps 1 and 2 together produce a peer that's ready to serve requests.
3. **Re-establish subscriptions** — the application's panels / watchers re-subscribe to the paths they care about.
4. **Open listeners** (if the peer accepts incoming connections).

Steps 1 and 4 are SDK + peer-construction responsibility; steps 2 and 3 are application responsibility. Forgetting step 2 means handlers are silently unreachable until re-registration.

---

## 8. Operational notes

### 8.1 Filesystem permissions on Unix

Keypair files **MUST** be `0600` (existing convention; user-private). DB files: `0600` recommended (may contain identity-bound private data). Identity bundle files inherit the `0600` standard.

### 8.2 Backup and restore

Simple form: back up `~/.entity/` (or whatever the configuration directory resolves to). Restore by copying back; preserve the `0600` permissions on keypair files. Don't back up while the peer is live unless the storage backend supports hot backups (SQLite WAL mode does support this with the right flags; consult backend documentation).

**A restore is a restart**, and the peer comes back up under §4a's restore procedure: unless it can show that no revocation marker it wrote after the backup's point was lost, it starts with no issuance records and no stored `minted_under` entries, and its holders re-establish.

Richer backup tooling (incremental backup, encrypted backup, off-machine custody) is operator territory and not specified here.

### 8.3 Web (entity-browser-rust) persistence

The configuration-directory abstraction maps to IndexedDB / OPFS / LocalStorage on browser WASM rather than a filesystem path. SDK-IDENTITY-INFRASTRUCTURE §8.0 covers the computation/I/O separation for identity bundles; the same pattern applies to the tree's storage backend — pure logic + platform-specific persistence layer. Specific WASM persistence specifics land when an impl commits to an approach. Browser stores commonly acknowledge a write before it is on the medium, so a browser peer reads §4a's restart rule as the mirrored case.

### 8.4 Multi-peer per app

Per `GUIDE-PEER-CONCERNS-AND-NAMESPACES.md` §3 multi-peer-per-app variant: a native application **MAY** run multiple peers in one process (an internal app peer for UI state plus zero-or-more user-managed network peers for data). All those peers live under `peers/{name}/` with different names; nothing special at the on-disk layer.

---

## 9. References

External:

- `entity-core-rust/core/store/sqlite.rs` — SQLite backend implementation reference.
- XDG Base Directory Specification.
- Apple HIG — Application Support directory.

Internal (this repo):

- `SDK-OPERATIONS.md` §15 (Configuration Directory — load-bearing on-disk layout); §11.6 / §11.6.6 (handler registration and re-registration); §16.4 (implementation-defined sections).
- `SDK-IDENTITY-INFRASTRUCTURE.md` §8.0 (computation/I/O separation); §8.1 (`BootstrapFromExistingKeypair`); §8.4 (on-disk identity bundle layout).
- `GUIDE-PEER-CONCERNS-AND-NAMESPACES.md` §2.5 (storage dimension); §3 (archetypes — including multi-peer-per-app variant).
- `GUIDE-ENTITY-WORKBENCH-APP.md` — companion guide; cross-references this for the persistent-vs-ephemeral line on application state.
- `ARCHITECTURE-IDENTITY-INFRASTRUCTURE.md`.
- `proposals/PROPOSAL-OPERATIONAL-STATE-TYPES.md` — `system/transport`, `system/config`, `system/peer/*` types in the tree.
- `proposals/implemented/PROPOSAL-GUIDE-PERSISTENCE.md` — proposal-track artifact this guide graduated from.
