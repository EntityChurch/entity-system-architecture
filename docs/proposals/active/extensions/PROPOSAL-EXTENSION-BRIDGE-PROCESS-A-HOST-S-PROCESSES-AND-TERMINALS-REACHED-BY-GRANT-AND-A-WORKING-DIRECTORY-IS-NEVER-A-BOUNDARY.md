# PROPOSAL — `EXTENSION-BRIDGE-PROCESS`: a host's processes and terminals, reached by grant, and a working directory is never a boundary

**Status:** **Amendment 14 — 2026-12-20 (§25): 22.4's promise is made to a reader that implements the set; `PROC-31`'s reader implements every function its program writes; 24.2's last sentence withdrawn; 24.7 corrected, and the GC declaration is met.** **Amendment 13 — 2026-12-20 (§24): a cut character or sequence ends the screen's bytes; new-line mode joins the set; the bytes leave no fill to the reader; `PROC-31` reads a drop as a held range and checks every screen against the set; 23.5 corrected.** **Amendment 12 — 2026-12-20 (§23): a screen's bytes use a named set of control functions in their 7-bit form; an erase fills with the background alone; `PROC-31` rebuilds in a terminal other than the bridge's own and compares cells as seen; a screen carries the pending wrap and the saved cursor.** **Amendment 11 — 2026-12-19 (§22): a terminal has one screen, kept by the bridge; a resize is an item in the log; the bridge answers the program's questions and a client answers none; 32 live checks.** **Amendment 10 — 2026-12-16 (§21): the live checks (28) and the fold condition.** DRAFT 1 — 2026-11-20 · PLACEHOLDER (DRAFT 0) 2026-11-20. **DRAFT 1's evidence is an earlier
implementation:** the pre-split design shipped a handler that ran programs, an interactive-shell handler and a
full-screen remote terminal over them, and its source was read against this design (§9). Every rule DRAFT 1 adds
answers a defect that implementation had.
A host may build against this draft; operation names and fields are settled by the first build of it.
**Amendment 9 — 2026-12-14 (§20):** a record's `id` is the segment the bridge minted, never the prefix with it; a record's path is where it is listed. **Amendment 8 — 2026-12-14 (§19):** a process's output log moves to `host/process-output/{prefix}{id}/output`, so `get` over `host/process/*` lists processes and reads no terminal; no path is both a record and a prefix; a workload's terminals sit at `host/process/workload/{name}/`. 18.5 closed. **Amendment 7 — 2026-12-14 (§18):** `run` and `spawn` name a prefix under `host/process/` that the caller's grant covers, and the process is created beneath it, so a grant over `host/process/bob/*` is exactly Bob's terminals; 17.1 is replaced by what a request asks of an entry under core `-P` DRAFT 2, and its hold is lifted; open: whether a grant can list processes without reading their output. **Amendment 6 — 2026-12-14 (§17):** 16.2's authorizing entry follows core `-P`: an entry whose `allowances` start nothing never hides a later entry that names the program; 13.2's *terminal pane* is restated as any client attaching to the process record; what a peer may collect (`GUIDE-GC` §9). **Amendment 5 — 2026-12-13 (§16):** the grant is read as the core reads it: §4.1's wildcard rule, §14, §15.1 and §15.3 are withdrawn; `run` and `spawn` name `host/process/` as their resource; a process is reached by the grant that covers its path; `allowances.programs` takes `"*"`; `owner` is `author`; worked grants. **Amendment 4 — 2026-12-13 (§15):** ⛔ **consent is checked at every link of a chain**, not at the presented leaf; a caller other than the owner needs a grant naming that process's own path; input is sequenced per caller; this extension's output never pauses; how a process ends, and how one that never started is recorded; and §5.1's names, settled by two builds.
**Amendment 3 — 2026-12-13 (§14):** where the host account can read the peer's own state, a grant that admits a shell is shown as acting as this peer.
**Amendment 2 — 2026-12-13 (§13):** `run` and `spawn` are keyed on the caller's `idempotency_key`, never the envelope's `request_id` (B-463); **one terminal surface wherever the program runs**: a terminal a workload run binds, on any runner, is a process record with `within`, admitted by the workload grant and never by this extension's own; a grant names the programs it admits literally; a browser peer serves no `host/process/`; who builds it.
**Amendment 1 — 2026-12-05 — name, home, and who may be granted:**
- **The extension is `EXTENSION-HOST-PROCESS`**, in `specs/extra-extensions/` (`SYSTEM-ARCHITECTURE` §13.1 *Extra
  extensions*: a member is named for the namespace it reaches, and this one reaches `host/process/`). *Bridge* in the
  body below names the discipline this extension follows (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT`), of which it is the
  stood-on kind; the stem of this file keeps the old name because citers name it.
- **Installing it and granting it are two separate acts by the peer's owner, and neither is implied.** A peer has no
  process interface until its owner installs this extension, and nobody may use it until the owner grants it, under
  §4.1's literal-grant rule. **The protocol does not distinguish a caller on this machine from one across the network:
  the grant is the only authority**, so a grant to a remote peer is the same act as a grant to a local one, and it is
  remote code execution. **Configuration (§7) adds one choice:** whether the peer issues grants over `host/process/` to
  identities other than its owner's own peers. The default is that it does not.
- §11's `system/workload` is now `host/workload` (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a).
**Target:** a new extension, `specs/extra-extensions/EXTENSION-HOST-PROCESS.md` v0.1.
**Tier:** extra extensions — the host kind, *assumed-present* (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2).
**Proposes:** the extension; the namespace `host/process/` (§3); no change to any landed specification.
**Configuration space:** adds four choices a peer makes — the install mode, the host account the bridge runs as,
whether `run` and `spawn` accept any program the grant admits or only a declared list, and the bounds it allows a
caller to request (§7). Entered in `docs/CONFIGURATION-SPACE.md` when the extension is folded.
**Rests on:** core §5–§6 grants and their scope (the only authority) · core §4.2a (every authored request carries its
own capability and signature, whoever carries it) · core §6.8 (a handler acts with its caller's authority) ·
`EXTENSION-CONTENT` (output beyond a page's inline bound, as blobs) · `EXTENSION-SUBSCRIPTION` §4.4 and §5.5 (watching
output) · `PROPOSAL-AN-APPEND-LOG-IS-THE-FEED-INDEX-WRITTEN-ONCE-WITH-A-CUT-AND-AN-END` (the output's shape) ·
`EXTENSION-RELAY` §3.1.1 and `EXTENSION-INBOX` §3.2a (reaching a host that cannot be dialled) ·
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §3–§6 · the filesystem bridge's v1.6 draft,
`PROPOSAL-A-READ-DOES-NOT-COPY-THE-FILE-…` §9, as the family's prior art for a grant intersected with what the host allows.
**Term:** host account — the operating-system account the bridge runs its processes as; a process's reach is the
grant intersected with it (§4.2)
**Term:** append log — as `PROPOSAL-AN-APPEND-LOG-IS-THE-FEED-INDEX-WRITTEN-ONCE-WITH-A-CUT-AND-AN-END` §1 defines it
**Term:** process record — the entity at `host/process/{id}` that says who started a process, what it is, and how it
ended (§4.5, §5.1)
**Term:** screen — a terminal process's one screen, as the entity that records it at a position in its output log: VT
bytes that rebuild it in a fresh terminal, the size, and what they do not carry (22.4)
**Term:** emulator — the terminal emulator with no display that the bridge keeps per terminal process, which answers the
program's questions and produces its screen (22.3)
**Companion:** `EXPLORATION-WORKLOADS-AND-THEIR-DISKS-…` §7, which places this bridge first in the order.

---

## 1. What it bridges, and why one extension

**The technology is the host operating system's process model:** starting a program with arguments, a working
directory and an environment; its standard streams; its exit status; signals; and the pseudo-terminal device that makes
an interactive program behave as it does at a keyboard.

**One extension, with the terminal as a mode of starting a process.** An interactive shell is a process whose standard
streams are attached to a pseudo-terminal instead of pipes. The trust model, the capability flow, the failure surface
and the identity rules are the same for both; only the attachment differs. Two extensions would be the umbrella-or-split
error `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §2 rejects, one axis down. *The pre-split design had two handlers, one for
programs and one for shells, and they duplicated the start path, the authority check and the record.*

**Its kind is assumed-present.** The system runs on a host's processes; this bridge is substrate as well as adapter.
That decides its namespace (§3) and that it is not an optional integration in the sense a registry bridge is.

**"Session" is not this extension's word.** The core's session is an authenticated connection (core §4.1). A process
here outlives any connection that started it, which is the property §5.3 depends on, so it is called a *process* and
its entity a *process record*.

## 2. The ladder

| step | what it rests on |
|---|---|
| an extension operation | none exists for processes. This is the hole, and this extension fills it |
| a composition a spec describes | a long-lived process watched by a caller: `EXTENSION-SUBSCRIPTION` with `include_payload` over the process's output |
| a missing binding | the output's behaviour as it grows: `PROPOSAL-AN-APPEND-LOG-…` (§2.6 of `SYSTEM-DATA-EXCHANGE` once folded) |
| a convention's record | none: the process record and the output's tags are this extension's own types |
| the host↔app contract | a terminal pane in a host, which renders the output and sends the input; the host's choice |

## 3. Namespace: `host/process/`

`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.1 asks the first bridge of its kind to choose and say why. **This one chooses
`host/process/`:**

- `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1 declares `host/` for *machine resources: filesystem, processes, network,
  hardware*, and it has no occupants. Processes are named in its declaration.
- **A prefix naming whose machine stays true** under every deployment shape; one naming how near the resource is does
  not (§4.1a caveat 2). A process runs on this host, whatever reached it.
- `bridge/` is for integrations reached across a boundary (§4.1a). A process bridge is not one.
- **Nothing is renamed.** The filesystem bridge keeps `local/files` as a recorded holdover; a successor for the general
  filesystem case is additive (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.3). This choice does not move it, and the two
  prefixes stay unreconciled until that successor is written.

**The layout:**

```
host/process/{id}           the process record (§5.1)
host/process/{id}/output    the output's head (§5.2)
host/process/{id}/output/N  output page N
```

## 4. Security — the section the rest depends on

**Remote execution is remote code execution.** This bridge is the largest authority surface a peer can expose.

### 4.1 Nothing is ambient

- **[MUST] No grant, no process.** A peer with this bridge installed and no grant over `host/process/` runs nothing for
  anyone.
- **[MUST NOT] No grant implies this one.** A grant over a folder, a share, an app's slot or any other prefix never
  reaches a process. A host **MUST NOT** offer a grant profile that includes this bridge's operations under a general
  name (*trusted*, *full access*, *admin*) without naming process execution in the words the person reads.
- ⛔ **[MUST] A wildcard never reaches this bridge.** Its operations are admitted only by a grant entry that names
  `host/process/` (or a path beneath it) and the operation literally. A wildcard handler, resource or operation scope —
  `*`, `/*/*` — does not admit them, and the bridge checks which entry authorized the request. **The reason is
  consent:** a wildcard granted before this bridge was installed was granted by someone who could not have meant an
  authority that did not exist yet. Without this rule, every broad grant a host has already issued — a development
  profile, a *trusted* device — becomes remote execution the day the bridge is installed, with nobody asked. This is a
  constraint the extension adds on top of the core's matching; it changes no core rule.
- **[MUST] A spawned process holds no capability** on this peer or any other unless the caller delegates one to it (§7,
  `both` mode). Its OS permissions never become a grant.

### 4.2 Authority is the grant intersected with the host account

A process runs as the host account the bridge runs as, never as a more privileged one. **A grant is an upper bound,
never a promise:** what a process can do is what the grant allows intersected with what that account can do, the same
rule the filesystem bridge's v1.6 draft states for disk access (§9 there). **[MUST]** An OS refusal is the bridge's own
domain error (`os_refused`, carrying the OS's reason), never a capability denial.

### 4.3 ⛔ A working directory is where a process starts, never a boundary it cannot leave

**Folder scope is a real boundary for file access** — the filesystem bridge and the person's files enforce it on every
read and write. **A process changes that:** a grant to run a shell is the host account's authority, the same as
granting SSH access as that account. A grant may scope `cwd` to a subtree, and that scope constrains where a process
starts. **It constrains nothing the process does.** A shell started in a project directory can read any file the host
account can read, and so can any program that opens a path.

- **[MUST NOT]** The bridge presents a directory scope as containment, and a host tells a person that a process "can
  only see" a folder on the strength of `cwd`.
- **A program scope bounds only what is started.** `run` limited to an exact program with fixed arguments is a real
  bound. A shell, an interpreter, or any program that runs what it is given is the host account's whole authority, and
  a grant that admits one is that authority. *The earlier implementation ran every non-interactive request through the
  system shell, so every grant to run anything was a grant to run everything.* **[MUST]** `program` is executed directly,
  with `args` as its argument vector; the bridge never passes a request through a shell it did not name.
- **Containment is an isolation mechanism**, and isolation is a property of the workload driver that runs the process
  (`EXPLORATION-WORKLOADS-AND-THEIR-DISKS-…` §2.3): a container, a microVM, an OS sandbox. A deployment that needs
  *only this folder* runs the process under one; this bridge alone cannot provide it.

### 4.4 The environment is declared, not inherited

**[MUST]** A process receives only the environment variables its request names, plus `PATH`, `HOME`, `USER`, `LANG`
taken from the host account, and `TERM` when it has a terminal. **The peer's own environment is never inherited**: it
may carry the peer's credentials. *Before, the handler that ran programs set no environment, and so passed the
peer's own to every program it ran.*

### 4.5 Every run is recorded

**[MUST]** A process record is written before the process starts and is never removed by the process's ending: who
asked (the caller's identity and the capability it presented), what was run, where, when, and how it ended. **A host
that cannot write the record does not start the process.** Retention of records is the peer's policy; their existence
is not. **[MUST]** The record's end fields are written when the process ends, from what the OS reports. *In the
earlier implementation a record never left its starting state, and the exit status it reported was a constant.*

### 4.6 Input is authorized per request

**[MUST]** `input`, `resize` and `signal` on a process are admitted only for the process's owner — the caller whose
capability started it — or for a caller holding a grant that names that process's path and the operation. Each is an
ordinary authored request and carries its own capability (core §4.2a). **A connection never authorizes input.** *The
earlier implementation authorized a terminal's input by the connection the terminal was opened on, so input could not cross a relay,
survive a reconnect, or come from a second device.* Sharing a terminal is a grant over its path, revocable like any
other.

## 5. The extension

### 5.1 Operations

| operation | params | does | answers |
|---|---|---|---|
| `run` | `program`, `args`, `cwd`?, `env`?, `timeout_ms`, `max_output_bytes`?, `request_id` | start a program with pipes, wait for it | the process record, ended, with its output |
| `spawn` | `program`, `args`, `cwd`?, `env`?, `terminal`? (`cols`, `rows`, `term`), `cut`?, `retain`?, `idle_hangup_ms`?, `request_id` | start a long-lived program; with `terminal` it is attached to a pseudo-terminal | the process record, running, and its output's prefix |
| `input` | `seq`, `bytes`?, `close`? | bytes to the process's standard input, or end of input | `accepted`, the next expected `seq`, or the process's state if it has ended |
| `resize` | `cols`, `rows` | a terminal process's size | `accepted` |
| `signal` | `signal` ∈ `interrupt · terminate · hangup · kill` | deliver a signal, named by meaning | the process's state |
| `get` / `list` | — | process records under `host/process/` the caller may read | the records |

**The process record:**

```cddl
process-record = {
  id:          tstr,                 ; at least 128 random bits; never the host's process id
  owner:       peer_id,              ; whose capability started it
  capability:  hash,                 ; the capability it presented
  program:     tstr,
  args:        [* tstr],
  ? cwd:       tstr,
  env_names:   [* tstr],             ; the names given, never the values
  ? terminal:  { cols: uint, rows: uint, term: tstr },
  started_at:  uint,
  state:       "starting" / "running" / "exited" / "signalled" / "lost",
  ? ended_at:  uint,
  ? exit_code: int,                  ; present when state is "exited"
  ? signal:    tstr,                 ; present when state is "signalled"
  ? ended_by:  "process" / "timeout" / "caller" / "hangup" / "bridge"
}
```

### 5.2 Output is an append log

**A process's output is an append log** (`PROPOSAL-AN-APPEND-LOG-…` §2–§3) at `host/process/{id}/output`. An item is a
byte segment naming its channel:

```cddl
output-item = { channel: "stdout" / "stderr" / "terminal", bytes: bstr / hash }
```

- **[MUST] Bytes, never lines.** Output is carried as the program wrote it. A segment is inline up to the page's
  bound and a blob by hash beyond it. *The earlier implementation read output line by line as text, so it
  held back anything without a newline and stopped at the first byte that was not valid text.*
- **[MUST] Pipes are drained concurrently.** A process with pipes has both drained as they fill, and items are
  appended in the order they were read. *The earlier implementation read standard output to its end before
  reading standard error, which stops for good when a program fills its error pipe first.* A terminal has one channel.
- **The cut is declared per process**, within bounds the peer sets. A terminal needs a time limit of tens of
  milliseconds; a build log can take seconds.
- **Retention and backpressure are declared per process** with the append log's `retain`. A terminal sets
  `drop-oldest`: scrollback is bounded and nothing stalls. A build or a deployment sets `pause`: at the bound the
  bridge stops reading the process's output, the operating system's pipe fills, and the program waits. **That is the
  end-to-end backpressure a live connection gives, kept without a connection.**
- **The end.** When the process ends, the bridge binds its last page, then ends the log with the process record's end
  fields as its `end` record (rule 6 there). A watcher holding every page and an ended head holds all of the output
  that was retained.
- **Watching** is a subscription on `host/process/{id}/output/` with `include_payload`. Each page reaches the watcher
  in one delivery; a missed page is fetched by its number.
- **`run`** answers once the process has ended, with its output inline when the total is under `max_output_bytes`
  and as the log's prefix otherwise.

### 5.3 Input is ordered by the caller

- **[MUST] `seq` orders input.** A caller numbers its `input` requests on a process 0, 1, 2 … The bridge applies them
  in that order; a repeated `seq` is answered `accepted` and not applied again; an `input` ahead of the next expected
  `seq` is held for a bounded time and then refused `input_gap`, naming the `seq` expected. **A retried keystroke
  types once**, which a new request id alone would not give (core §4.2a: a resend is a new request).
- **`close: true`** ends standard input for a process with pipes. A terminal has no end of input separate from its
  bytes: end-of-file at a terminal is a byte, and a host sends it like any other and **MUST NOT** treat it as a request to
  close the terminal. A terminal ends when its process does, or when the person closes it by the host's own control.
- **One input sequence per process.** Two callers sharing a terminal interleave on it; ordering between them is
  arrival order at the bridge.

### 5.4 Ending, and what nobody is watching

- **[MUST] A timeout ends the process.** `run`'s `timeout_ms` is required; when it passes, the bridge terminates the
  process and its process group, waits a bounded grace period, kills what remains, and records `ended_by: "timeout"`.
  *Before, a caller was told "timed out" and the program kept running.*
- **`idle_hangup_ms`.** A spawned process with no input and no live subscription on its output for this long is sent
  `hangup` and recorded `ended_by: "hangup"`. A process may run detached by setting none, within the peer's bounds.
  **There is no disconnect to end a process on**, because no connection owns it (§4.6).
- **[MUST] `lost` is a state, not an inference.** A peer that restarts and cannot account for a process records it
  `lost` and ends its log open (append log rule 7). Nothing is asserted about the process after that.

### 5.5 Reaching a host that cannot be dialled

Every operation here is an ordinary authored request, and output is ordinary content. **So everything this extension
does crosses a relay as any request does:** `EXTENSION-RELAY` Mode F carries `input` to a destination that admits it
by carried admission (`EXTENSION-INBOX` §3.2a), and output reaches the watcher by subscription. A terminal behind
address translation needs no mechanism of its own; it needs both ends to implement relayed delivery. *The pre-split
stream lived inside one connection and was refused by its relay, so its terminal reached only a machine that could be
dialled directly.* A circuit relay, when specified, carries the same requests with fewer hops.

### 5.6 Listing the host's other processes is not part of this extension

It discloses what every other account on the host is running. If it is specified, it is read-only sensing under its
own grant, beside `system/device`.

## 6. The seven questions

| question | answer |
|---|---|
| **1. Authority assignment** | every process runs for the caller whose capability started it, as the bridge's host account; the record names both (§4.2, §4.5) |
| **2. Capability translation** | protocol → host: a grant over an operation, a program scope, a `cwd` scope, an environment allowance, a terminal allowance and the bounds of §7. Host → protocol: **none**; a process's permissions never become a grant (§4.1) |
| **3. Namespace** | `host/process/{id}` — the record at the path, its output beneath it (§3) |
| **4. Sync-state visibility** | `starting · running · exited · signalled · lost`. **`lost` is a state, not an inference** (§5.4) |
| **5. Cache invalidation** | the record is authoritative while the bridge holds the process; after `lost`, nothing about the process is asserted |
| **6. Hash-identity translation** | a host process id is reused, so it is never the identity: `id` is opaque, at least 128 random bits. Output is content |
| **7. Idempotency on egress** | starting a process is not repeatable: `run` and `spawn` take a caller-chosen `request_id`, and a repeat answers the existing record rather than starting a second. Input is idempotent per `seq` (§5.3) |

## 7. Modes and configuration

- **`egress-only`** — the system starts host processes for callers. This draft specifies only this.
- **`both`** — a started process may also act on the system, holding a grant the caller delegated to it (an attenuated
  child of the caller's own). This is how a command-line client inside a remote terminal reaches the peer. Deferred to
  a later draft; until then a process holds no capability (§4.1).
- **Configuration a peer declares:** the mode; the host account; whether `run` and `spawn` accept any program the grant
  admits or only a declared list; and the bounds it allows — the largest `timeout_ms`, `retain.max_bytes`,
  `idle_hangup_ms` (including whether *none* is allowed) and the smallest `cut.max_ms`.

## 8. What this rests on that does not exist

1. **The append log** — `PROPOSAL-AN-APPEND-LOG-…`, DRAFT 1 beside this one. §5.2 is written against it.
2. **Delegation into a process** (`both` mode).
3. **Reconciling `host/` and `local/`** for the filesystem successor (§3).

## 9. The prior design, and what carries forward

The pre-split design put a peer on every machine with a filesystem handler, an interactive-shell handler and a process
handler, and gave each machine specific grants instead of shared keys. Both process handlers were built and run, with a
full-screen remote terminal over the shell handler. Its source was read for this draft:

| it had | it lacked, and this draft's answer |
|---|---|
| a grant per machine and per operation | a program scope: every non-interactive run went through the system shell (§4.3) |
| a record per terminal, with its owner, size and timestamps | an end: the record never left its starting state, and the exit status was a constant (§4.5) |
| channels for input, output and resize, with a sequence per channel | input authorized by request rather than by connection (§4.6), and a stream that could cross a relay (§5.5) |
| end-to-end backpressure through bounded queues | the same property without a connection: `pause` (§5.2) |
| a required timeout on a non-interactive run | a timeout that ends the process (§5.4) |
| a terminal handled in the remote host's terminal mode | a client that does not end the terminal on a byte: its client quit on end-of-file, so ending a program inside the shell closed the shell (§5.3) |
| — | bytes rather than lines, and pipes drained concurrently (§5.2) |
| — | an environment that is declared rather than inherited (§4.4) |
| — | an identity that is not the host's process id (§6) |

**And one property it had that this draft keeps on purpose:** a page reaches a watcher in one delivery, as a frame did.
With `include_payload` the latency of a keystroke's echo is one request and one notification, the same count as before.

## 10. Conformance — checks to come

`PROC-1` no grant → refused · `PROC-2` a grant over a folder does not admit `run` · `PROC-2a` a wildcard grant (`*`
handler, `/*/*` resource, `*` operation) does not admit `run` · `PROC-3` a repeated `request_id` starts one process ·
`PROC-4` the record exists before the process starts and survives its end · `PROC-5` a process does not receive a
variable it was not given, nor one of the peer's own · `PROC-6` an OS refusal is `os_refused`, never a capability denial
· `PROC-7` a restarted peer reports `lost` for a process it cannot account for · `PROC-8` an `egress-only` deployment
refuses a request to delegate into a process with a capability error · `PROC-9` a `run` past its `timeout_ms` leaves no
process and records `ended_by: "timeout"` · `PROC-10` the recorded `exit_code` is the program's (a program exiting 3
records 3) · `PROC-11` `args` reach the program as its argument vector, unexpanded by any shell · `PROC-12` a program
that fills its error pipe before writing output completes · `PROC-13` output bytes that are not valid text arrive
byte-identical · `PROC-14` an `input` from a caller that is neither the owner nor granted the process's path is refused
· `PROC-15` a repeated `seq` is applied once · `PROC-16` under `pause`, output is not lost and the program is held at
the bound.

## 11. Not in this proposal

- **Containment.** It is the workload driver's (§4.3).
- **Listing the host's other processes** (§5.6).
- **A terminal's rendering**, which is a host's.
- **Scheduling, services and restart policy.** A supervised long-running process is a workload, not a process record;
  `host/workload` (placeholder) owns it.

## 12. Review — the seven questions

1. **Rules added and removed.** A new extension. DRAFT 1 adds, over the placeholder: per-request input authority
   (§4.6), direct execution with no implied shell (§4.3), output as an append log with declared backpressure (§5.2),
   ordered and idempotent input (§5.3), a timeout that ends the process and an idle hangup (§5.4), and the relay path
   (§5.5). It renames *session* to *process*. Nothing is removed.
2. **Remove-one.** Without §4.1's wildcard rule, installing the bridge silently widens every broad grant already issued
   into remote execution. Without §4.3, a host tells a person a process is confined to a folder when it is not. Without
   §4.6, input is authorized by whatever carries it. Without §5.3's `seq`, a retried keystroke types twice. Without §5.4's
   timeout rule, a caller is told a program stopped that did not.
3. **Derivation.** Grants, content, subscription and the append log carry everything except the operations, which
   cannot be derived: the host's process model is not an entity operation.
4. **Defect first.** No landed text is wrong. The absence is real, and the earlier implementation shows what each rule
   costs when it is missing.
5. **The ledger.** About twenty normative sentences at the fold, half of them in §4.
6. **Reduction verdict.** *One extension for processes and terminals; output is an append log; input is a request.*
7. **Band and regime.** Band A for §4 and §5.3, argued from what a process can reach and from at-most-once delivery.
   The operation names and fields of §5.1 are Band C, settled by the first build.

## 13. Amendment 2 — 2026-12-13: an operation keyed on the caller's intent, one terminal surface wherever the program runs, and who builds it

**Why now.** Three things changed since DRAFT 1. `host/workload`'s first slice has been built, and WORKLOAD Amendment 4
(12.2, 12.5) binds a `terminal` *device* to a run. A shell on the host is wanted, so that agents connected through the
entity shell can drive live peers. And a desktop host is ready to build against this draft once its one known defect
(13.1) is fixed.

### 13.1 `idempotency_key`, never `request_id` `[MUST]` (B-463)

§5.1's `run` and `spawn` take **`idempotency_key`**, chosen by the caller, in place of `request_id`. Core §4.2a makes
every resend a new request under a new `request_id`, so an operation keyed on that name starts a second process per
resend. **A repeated key starts nothing and answers the record it caused. A repeat with different parameters is refused
`invalid_params`.** This is WORKLOAD §4.1's rule, word for word. The process record gains `idempotency_key: tstr`,
because a peer that restarts still has to answer a repeat. §6 question 7 and `PROC-3` read `idempotency_key`.

### 13.2 One terminal surface, wherever the program runs `[MUST]`

**The question.** A person or an agent attaches a terminal to one of three things:

1. a shell on the host (§5.1 `spawn` with `terminal`);
2. a program a **native** workload run starts with `terminal` bound (WORKLOAD 12.5: a spawned process);
3. a program inside a **container or VM** run with `terminal` bound.

WORKLOAD 12.2 binds the device and 11.1 says the runner presents it, but for case 3 nothing names how the bytes reach a
party on another peer. Without a rule, every runner invents a road, and every host builds one terminal pane per runner.

**The rule.** A terminal device a workload run binds, **on any runner**, is presented as a process record at
`host/process/{id}`, with §5.2's output log and §5.3's `input`, plus `resize` and `signal`. The record gains
**`? within: tstr`**, the path of the run it belongs to (`host/workload/{name}/runs/{id}`).

- **Authority.** The supervisor writes such a record at `apply`, under the workload grant that bound `terminal`
  (WORKLOAD 12.3). **No grant over `host/process/` is needed for it, and the workload grant implies none.** `run` and
  `spawn` stay admitted only by §4.1's literal grant. The owner is the caller that applied, and §4.6 is unchanged:
  input comes from the owner, or from a caller holding a grant that names the record's path.
- **Containment is the run's.** A terminal inside a container reaches what the container's isolation leaves (RUNNER
  12.3, 14.1). This is §4.3's last bullet, which now has a consumer. The process record claims nothing about isolation.
  The run record says it.
- **Ending.** The process ends when its program does. A hangup (§5.4) releases the device, and WORKLOAD 12.4 decides
  whether the run ends with it.

**So a host builds one terminal pane.** It attaches to a process record, whatever started it.

*Remove-one.* With two surfaces, each runner carries its own input authority and its own output shape, and a host
needs a pane per runner. A remote terminal and a recorded session are already one process at two layers (WORKLOAD
12.5). This extends that to every runner.

### 13.3 A grant names the programs it admits, literally `[MUST]`

§7's *only a declared list* becomes a grant field. **`allowances.programs`** lists the programs `run` and `spawn` may
start. **`allowances.terminal: true`** admits `spawn` with `terminal`. Both follow core's reading of `allowances`:
expanding, and absent means the most restricted mode. **A grant that names no program starts none.** No wildcard is
defined, because a grant that admits a shell already admits everything the host account can do (§4.3). A host shows
such a grant in those words. This matches WORKLOAD's `allowances.payload_kinds` (WORKLOAD §13.1).

### 13.4 Who reaches it, and from where

*No new rule here. This is the shape hosts build to.*

- **Every caller is a caller.** Any party holding a grant reaches the record the same way, direct or over a relay
  (§5.5):
  - the desktop's terminal window, over the desktop's connection to its backend peer;
  - an agent, through a command-line client;
  - a person's second device.
- **An agent uses `run`, not a terminal**: pipes, a required `timeout_ms`, and the output answered whole. A terminal is
  for a person.
- **The entity shell is a protocol client, not a process.** It runs wherever an SDK runs (in a page, against the page's
  own kernel or a remote peer, or as a command-line binary), and it reaches `host/process/` on a native peer as any
  caller does.
- **A browser peer serves no `host/process/`.** It has no host account. A program run inside a page is a workload on
  the page's runner (RUNNER 13.1). Whether such a run can bind `terminal` is open (B-554).

### 13.5 Who builds it

**One native kernel first**, as a desktop's backend peer, and **a second, independent kernel next**, so the draft gets
the two builds that settle §5.1's names (Band C). A desktop's terminal window and a command-line host are its first
callers. **Prior art to read:** the pre-split implementation (§9) and existing out-of-peer runners. Each is read for what it lacked, never copied.

### 13.6 New checks

- **`PROC-3`** reads `idempotency_key`. Its arm: a resend under a new `request_id` and the same key starts one process.
- **`PROC-17`** an `apply` binding `terminal` writes a process record with `within` that the applier can send `input`
  to. A `spawn` under that workload grant alone is refused.
- **`PROC-18`** a grant naming `/bin/sh` in `allowances.programs` refuses `run` of any other program, and a grant naming
  none refuses `run` entirely.
- **`PROC-19`** a caller holding the workload grant who is not the applier, and holds no grant naming the record's path,
  is refused `input`.

**Realization.**
- 13.1 rests on core §4.2a and WORKLOAD §4.1.
- 13.2 rests on WORKLOAD 11.1, 12.2–12.5, RUNNER 12.3 and 14.1, and §4.6, §5.2–§5.4 here.
- 13.3 rests on core §5 `allowances` (expanding, absent is most restricted) and §4.1, §4.3 here.

**No landed change.**

## 14. Amendment 3 — 2026-12-13: the host account's authority includes the peer's own

*From the same review that bounded the filesystem's roots (`DOMAIN-LOCAL-FILES` v1.6 draft §11c, L-10).*

**A process cannot be kept out of the peer's own state.** The filesystem extension refuses a path into the peer's key
material, store and configuration (L-10), because it resolves every path and can bound it. This extension resolves
nothing: a program opens what it likes, as the host account (§4.3). The host account is normally the account the peer
runs as, so it can read the peer's key and write its store.

- **[MUST]** Where the host account can read the peer's own state, a host presents a grant that admits a shell, an
  interpreter, or any program that runs what it is given as **acting as this peer**, not only as *"everything the host
  account can do"* (13.3). The two differ: the second is a grant over a machine, and the first is also a grant over the
  peer's identity on every other peer that trusts it.
- **A host that runs this extension as an account that cannot read the peer's own state** (§7's *the host account the
  bridge runs as*) is the deployment that separates them. It is the only way to separate them, and it is configuration,
  never something the grant can say.

**Realization.** Rests on §4.3, §7 and 13.3 here and on v1.6 §11c. No check is added: what a host shows a person is not
observable on the wire.

## 15. Amendment 4 — 2026-12-13: consent at every link, input per caller, an output that never pauses, and the names two builds settled

*From two builds of DRAFT 1 and Amendments 1–3, written apart and then compared. They agreed on almost everything,
and each place they had to choose is ruled here. 15.1 is a security ruling: both builds admitted the attack it
describes until it was found.*

### 15.1 ⛔ Every question is asked at every link of the chain `[MUST]`

§4.1 says the bridge *"checks which entry authorized the request"*. Read at the presented capability alone, that
check can be manufactured. Delegation narrows, and a literal entry is a valid narrowing of a wildcard one. So a holder
of `{*, /*/*, *}` delegates itself `{host/process, /{peer}/host/process/{id}, input}` and types into another person's
shell. In the same way, the holder of a grant over the namespace delegates itself an entry naming another owner's
process path. Each link is a valid child of its parent, and the leaf looks literal. **§4.1's reason is consent, and
the person who granted the root consented to neither.**

**The rule.** The bridge walks the presented chain from the leaf to its root. **Every link must hold one entry that, by
itself, answers every question the bridge asks:**

1. it names the handler `host/process`, the operation, and a resource under `/{this peer}/host/process/`, all
   literally (§4.1);
2. for `run` and `spawn`, the same entry names the program in `allowances.programs` and, for a terminal, carries
   `allowances.terminal: true` (13.3);
3. for `input`, `resize` and `signal` by a caller who is not the owner, the same entry's resource is that process's
   own path (15.3).

**An entry is judged alone.** One entry's programs never combine with another entry's `terminal`, and the bridge does
not stop at the first entry that matches: if any one entry answers every question, the link answers. An entry that
core §5.6 skips (a constraint this extension does not declare) answers nothing. §4.1's last sentence stands: core's
matching is unchanged, and this is a check the extension makes on top of it.

*Remove-one.* Judged at the leaf only, every broad grant on a peer (a trusted device, a development profile) can
reach every terminal on it, and §4.1 holds only against callers who do not know how to delegate. Allowances cannot be
widened by delegation (core §5.6), so with this rule a wildcard holder can neither start a program nor reach one.

### 15.2 Where `run` and `spawn` are judged

`run` and `spawn` name no process, because the bridge mints the `id`. Their resource is absent, or the namespace
written with its slash, `/{peer}/host/process/`. A grant over `/{peer}/host/process/*` covers that path and does not
cover `/{peer}/host/process` without the slash (core §5.4: a subtree pattern is a prefix match on `…/`). Dispatch
reads no resource for an operation that names none, so **15.1 is the bridge's check, made at the path the record will
have**, `/{peer}/host/process/{id}`.

**The peer's own act is a caller like any other.** It presents a capability and is judged by 15.1; with none, it runs
nothing (§4.1). So the record's `capability` is always present.

### 15.3 Who may act on a process `[MUST]` — replaces §4.6's first sentence

- **The owner is the request's author** (core §4.2a), resolved to its peer id. It is never the connection that carried
  the request: across a relay (§5.5) that is the relay. A request whose author cannot be resolved is refused, and
  nothing else is recorded in its place.
- **A caller who is not the owner is admitted only by an entry whose resource is the process's own path,**
  `/{peer}/host/process/{id}`, exactly. A grant over the namespace serves its holder's own processes only, or *owner*
  would restrict nothing. A grant over `…/{id}/*` does not cover `…/{id}` (core §5.4). It covers the output, which is
  read through the tree in any case (15.7). Sharing a terminal is a grant over its path, and revoking that grant ends
  the sharing.

### 15.4 Input is sequenced per caller `[MUST]` — replaces §5.3's third bullet

- **One sequence per caller per process.** Each caller numbers its own `input` from 0. As §5.3 said, input from
  different callers interleaves in order of arrival. With one sequence per process, a second device's first `seq` 0
  is taken as a repeat and dropped, and so is the first keystroke after a pane reloads.
- **An `input` with neither `bytes` nor `close` is a sequenced no-op.** It takes its place in the caller's sequence and
  is answered like any other. A caller that has lost its count sends `seq` 0 with nothing else, reads `next_seq` from
  the answer, and continues from there.
- **An ended process's `input` is answered, not refused:** `{accepted: false, next_seq, state}`.

### 15.5 This extension's output never pauses `[MUST]`

`run` and `spawn` accept `retain.overflow: "drop-oldest"` only. `pause` is refused `400 invalid_params` before any
record is written. The append log's `pause` stops the writer *"until a reader or the instance releases it"*, and here
nothing can: the process is the instance and never releases its own output, and this extension defines no operation
by which a reader does. A paused process would wait at the bound until its timeout. **§5.2's sentence about a build or
a deployment that sets `pause` belongs to a workload run's live log**, whose supervisor can release it. `PROC-16` is
replaced (15.8).

### 15.6 How a process ends

- **`signal` reaches the process group the bridge started**, the same group §5.4's timeout ends. A person's interrupt
  key in a terminal is the byte `0x03`, sent as `input`. The terminal delivers it to whatever is in front, which a
  bridge cannot know. Ending the program closes its terminal.
- **A live subscription** (§5.4's idle hangup) is one on this peer whose pattern covers `host/process/{id}/output/`,
  whose record is still the one `subscribe` wrote, which no limit has ended, and whose capability has not expired. It
  grants nothing. It only keeps a process from being hung up.
- **An orderly stop is not `lost`.** A bridge that stops with its peer ends what it holds (`terminate`, the grace
  period, then `kill`), records `ended_by: "bridge"`, and ends each log.
- **`lost` asserts nothing.** On start, every record still `starting` or `running` that this bridge does not hold
  becomes `state: "lost"`, with no `ended_at` and no `ended_by`. Its log is left `open` (append log rule 7).
- **A program the OS refused to start** is answered `403 os_refused`, the family's code for a refusal by the host
  (the filesystem's is `403 filesystem_refused`). Its record keeps `state: "starting"` and gains `ended_at` and
  `ended_by: "bridge"`, with no `exit_code` and no `signal`: it never ran, so nothing about a run is recorded. A
  repeat of its `idempotency_key` answers that record and starts nothing.

### 15.7 The surface — Band C, settled by two builds

| | settled |
|---|---|
| params | `host/process/run`, `…/spawn`, `…/input`, `…/resize`, `…/signal` |
| `run`, `spawn` answer | `host/process/result = {record, log, ? output}`. `log` is the output log's path, always present. `output` is inline, on `run` only, when the total is under `max_output_bytes` |
| `input` answer | `host/process/input-result = {accepted: bool, next_seq: uint, ? state}` |
| `resize`, `signal` answer | the record as it now stands |
| reading | **`get` and `list` are not operations.** A record and its output are entities, read through the tree under ordinary read grants. §5.1's last row is removed |
| `terminal` | `cols` and `rows` in 1..65535 and `term`, **all three required**. The process gets `TERM` = `term` |
| output tags | `host/process/output-head`, `host/process/output-page` |
| where `{id}` travels | the request's resource target, `/{peer}/host/process/{id}` |
| codes | `os_refused` `403` · `input_gap` `409` · `400 invalid_params` for `close` on a terminal, `resize` of a process with no terminal, an unknown signal, `pause`, and a repeated key with different params · an `id` naming no record `404 not_found` |
| defaults | `max_output_bytes` and every other bound are the peer's configuration (§7). A check that depends on inline output states its own `max_output_bytes` |

### 15.8 Checks

- **`PROC-2b`** a literal leaf delegated under a wildcard parent admits nothing; a leaf naming another owner's process,
  delegated under a namespace grant, is refused. Control: the same leaf under a parent that names the path literally
  is admitted.
- **`PROC-14`** reads 15.3 and 15.4: a namespace grant is refused another owner's `input`; a grant naming the path
  admits it, and that caller's `seq` 0 is applied.
- **`PROC-16`** (replaced) `pause` on `run` or `spawn` is refused before any record is written.
- **`PROC-20`** an ended process's `input` answers `accepted: false` with its state; an `input` carrying only `seq`
  takes its place.
- **`PROC-7`** reads 15.6: `lost` carries no end fields; an orderly stop is never `lost`.

**Realization.** 15.1 rests on core §5.5 (the chain), §5.6 (allowances never widen; skipped entries), §4.1 and 13.3
here. 15.2–15.3 rest on core §4.2a and §5.4. 15.4 rests on §5.3. 15.5 rests on the append log's rule 8. 15.6 rests on
§5.4 and the append log's rule 7. 15.7 rests on §5.1–§5.3. **No landed change.**

## 16. Amendment 5 — 2026-12-13: the grant is read as the core reads it, and a process is reached by the grant that covers its path

*An audit of every authorization rule here against the core. Four rules decided something the grant, or whoever configures
the peer, already decides. `PROPOSAL-A-GRANT-IS-READ-ONE-WAY-AND-NO-PATH-FAMILY-IS-REFUSED-REGARDLESS-OF-ITS-GRANT` had
ruled this line for every extension: what a principal may do at a path is what its grant says, read the one way the
core reads every grant.*

### 16.1 Withdrawn `[MUST]`

- **§4.1's third bullet** (*"A wildcard never reaches this bridge"*), and Amendment 1's *"under §4.1's literal-grant
  rule"*.
- **§4.1's second bullet from *"A host MUST NOT offer a grant profile"*** to its end, and **§14 (Amendment 3) whole.**
  Each tells a host how to word a grant; nothing on the wire can check either. The bullet's first sentence stands: a
  grant over another prefix does not match `host/process/` (core §5.4).
- **Amendment 1's last sentence** (whether the peer issues grants beyond its owner's own peers). Which grants a peer
  issues, and to whom, is the configuration of the peer (core §6.9a).
- **§15.1 whole.** It had the bridge walk the chain and match grant fields itself, which core §5.2 forbids (*"never by
  matching grant fields itself"*), and stop at no particular entry, where core §5.2 applies the first entry that
  passes. The "attack" it named, a holder of `{*, /*/*, *}` delegating itself a narrower entry, gains nothing the
  holder did not already hold.
- **§15.3 whole, §4.6's first sentence, and 13.2's owner clause.** *"A grant over the namespace serves its holder's own
  processes only"* narrows a grant to something it does not say. Authority from having started a thing is the
  producer-authority pattern `GUIDE-EXTENSION-DEVELOPMENT` §6.3 names as a design error; it is routed through the grant
  (16.3).
- **15.2's *"is judged by 15.1; with none, it runs nothing"*** and **13.2's *"`run` and `spawn` stay admitted only by
  §4.1's literal grant"***.

A grant that reaches further than its author meant is fixed in the grant: an `exclude`, a narrower `include`, or a
grant not issued (core §3.6). An implementation that refuses more than its grants allow does so as local policy (core
§5.10, Layer 2), never as a conformance requirement.

### 16.2 Admission is the core's, and every operation names its resource `[MUST]`

A request is admitted by the core's check of the capability it presents (core §5.2, `check_permission`), and the
bridge applies the terms of the entry that authorized it, `allowances` included (core §5.2: *"A handler applies the
terms of the grant entry that authorized the access"*). The bridge adds no admission rule.

| operation | resource target |
|---|---|
| `run`, `spawn` | `host/process/`, the namespace with its slash. A grant over `host/process/*` covers it (core §5.4). Absent, or any other path: `400 invalid_request` |
| `input`, `resize`, `signal` | `host/process/{id}` (15.7) |

A peer acting through its own executor presents its capability like any caller, and the core judges it the same way.

### 16.3 A process is reached by the grant that covers its path `[MUST]`

- **Whoever holds a grant covering `host/process/{id}` with an operation may perform it,** the caller that started the
  process included. A grant over `host/process/*` with `spawn` and `input` starts a process and types into it.
- **Sharing one process is a grant whose resource is `host/process/{id}`.** Revoking it ends the sharing.
- **A terminal a workload run binds (13.2)** is reached the same way: the workload grant implies no grant over
  `host/process/`, and `input` to the record needs a grant covering its path.
- **The record's `owner` field is renamed `author`:** the request's author (core §4.2a), resolved to its peer id,
  never the connection that carried the request. It records who asked, and authorizes nothing.

### 16.4 `allowances` say which programs a grant starts `[MUST]`

13.3 stands, read as core reads `allowances` (core §3.6: expanding, handler-interpreted, absent is the handler's most
restricted mode):

- **`allowances.programs`** lists the programs `run` and `spawn` may start, each matched as the exact string the
  request's `program` carries. **`"*"` admits any program.** It is the grant writer's to say.
- **`allowances.terminal: true`** admits `spawn` with `terminal`.
- **Absent, the entry starts no program and binds no terminal.** It still admits whatever else it covers: `input`,
  `resize` and `signal` on the processes its resources cover.
- **Delegation keeps or drops a key and never changes its value** (core §5.6). A narrower program list is a new entry
  from the granter, not a narrowed delegation.

13.3's *"No wildcard is defined"* and *"A host shows such a grant in those words"* are withdrawn.

### 16.5 Writing a grant for this extension (informative)

```
; everything this extension does, any program, terminals included
{handlers: {include: ["host/process"]}, resources: {include: ["host/process/*"]},
 operations: {include: ["run", "spawn", "input", "resize", "signal"]},
 allowances: {programs: ["*"], terminal: true}}

; run one tool, nothing else
{handlers: {include: ["host/process"]}, resources: {include: ["host/process/*"]},
 operations: {include: ["run"]}, allowances: {programs: ["/usr/bin/git"]}}

; share one running terminal: type into it, resize it, and read it
{handlers: {include: ["host/process"]}, resources: {include: ["host/process/{id}"]},
 operations: {include: ["input", "resize"]}}
{handlers: {include: ["system/tree"]}, resources: {include: ["host/process/{id}", "host/process/{id}/*"]},
 operations: {include: ["get"]}}
```

A grant `{*, /*/*, *}` with no `allowances` reaches every process for `input`, `resize` and `signal`, and starts
nothing. Records and output are entities, read through the tree under ordinary read grants (15.7). A subscription to
the output needs a grant on `system/subscription` over the same paths.

### 16.6 Three readings, ruled

- **`retain` is `spawn`'s.** 15.5's first sentence reads: *"`spawn` accepts `retain.overflow: "drop-oldest"` only."*
  `run` has no `retain` (§5.1): its output is answered whole, under `max_output_bytes`. A `retain` on `run` is an
  unknown member, ignored. The bound on a `run`'s log is the peer's (§7).
- **`log` is an absolute path** `[MUST]`: 15.7's `log` is `/{peer}/host/process/{id}/output`. A peer-relative path
  resolves to a different peer at a reader on another peer (core §1.4: absolute at every layer).
- **§7's bounds include `max_output_bytes`**, as 15.7 says it is the peer's, and the bound on a `run`'s log.

### 16.7 Checks

- **`PROC-2a`, replaced:** a grant `{*, /*/*, *}` with no `allowances` is refused `run`; the same grant with
  `allowances: {programs: ["*"]}` admits it.
- **`PROC-2b`, replaced:** a literal entry its holder delegated under `{*, /*/*, *}` admits `input`.
- **`PROC-14`, replaced:** a grant over `host/process/*` admits `input` on any process; a grant whose resource is one
  process's path admits `input` on it and is refused on another (`403 capability_denied`, by the core).
- **`PROC-17`:** its second sentence stands (a `spawn` under the workload grant alone is refused). Its first reads:
  the record's path is reached by a grant that covers it.
- **`PROC-18`** gains an arm: `programs: ["*"]` admits any program.
- **`PROC-19`, withdrawn.**
- **`PROC-21`, new:** `run` with no resource, or with one other than `host/process/`, is `400 invalid_request`.

**Realization.** 16.6 rests on §5.1, §7, 15.5 and 15.7 here and core §1.4. 16.1–16.3 rest on core §5.2 (`check_permission`; the authorizing entry), §5.4, §3.6, §4.2a, §5.10,
and `GUIDE-EXTENSION-DEVELOPMENT` §2 and §6.3. 16.4 rests on core §3.6 and §5.6 `allowances`. No core change.

## 17. Amendment 6 — 2026-12-14: an entry that starts nothing never hides one that does, and a terminal is a record any client attaches to

### 17.1 The authorizing entry is the first that admits the access `[MUST]`

**Replaced by 18.1 (Amendment 7); the hold is lifted.** 17.2 and 17.3 stand.

16.2 applies the terms of the entry that authorized the request. Under core
`PROPOSAL-POST-0.8.4-P-AN-ENTRY-THAT-GRANTS-NOTHING-FOR-AN-ACCESS-NEVER-HIDES-ONE-THAT-DOES` that entry is the first one
that passes the check **and whose `allowances` admit the access**. For `run` and `spawn`: the first passing entry whose
`programs` name the program (and, for a terminal, whose `terminal` is `true`). An entry with no `allowances` that covers
`run` does not refuse it while a later entry names the program.

So a capability holding `{*, /*/*, *}` with no `allowances` and, after it, an entry naming `programs: ["X"]` starts `X`.
This is what a peer delivers at the handshake under open access with a policy entry for this extension. 16.2's
*"only the first covering entry's `allowances` apply"*, as both builds read it on 12-13, is withdrawn.

### 17.2 A terminal is the process record; any client attaches to it

13.2's *"So a host builds one terminal pane"* is restated: **a terminal is the process record — its output log,
`input`, `resize` and `signal`. Any client attaches to it the same way, whatever started the program:** a window in a
graphical host, a command-line client putting its own terminal in raw mode, an agent reading the log. How a client
draws it is that client's own choice (§2's last row). Nothing in this extension assumes a graphical host.

### 17.3 What a peer may collect (`GUIDE-GC` §9)

§4.5 stands: retention of records is the peer's policy. This is what it implies.

- **Entities:** the process record at `host/process/{id}`, and its output log under it (15.7), which follows the append
  log's own posture (its Amendment 2, §10.2).
- **Functional state:** a record `starting` or `running`, and its log. A peer does not collect them.
- **Historical:** a record that has ended or is `lost`, and its log. A peer may remove one **whole, the log's head
  first, then the record**.
- **The one coupling:** the record is what answers a repeated `idempotency_key` (13.1). Once a peer removes it, a
  repeat starts a new process. How long a peer keeps ended records is how long a repeat is recognized, and that choice
  is the peer's.
- **Cross-peer:** none beyond the append log's. **Signatures kept after the request:** none.

### 17.4 Checks

- **`PROC-2c`, new:** a capability `[{*, /*/*, *}, {host/process, host/process/*, run, programs: ["X"]}]` admits `run`
  of `X`; the same two entries in the other order admit it; `run` of `Y` is refused.

**Realization.** 17.1 rests on core §5.2 as `-P` amends it and §3.6. 17.2 rests on §5.2–§5.3 and 15.7 here. 17.3 rests on §4.5, 13.1, 15.6 and `GUIDE-GC` §9. No other
core change.

## 18. Amendment 7 — 2026-12-14: a process is started under a prefix the caller's grant names, so a grant can be one peer's own terminals

*Two findings. 17.1 was held because core `-P` DRAFT 1 decided by `allowances` only; DRAFT 2 states the rule for every
term, and this extension's terms are restated against it (18.1). And a grant could say "list processes", "share this
one process" or "every process", but not **"start and drive your own terminals, and nothing else"**: `run` and `spawn`
named `host/process/` exactly and the bridge chose `{id}`, so typing into your own shell needed a grant over
`host/process/*`, which reaches every process (`BR-13m-2`).*

### 18.1 What a request asks of an entry `[MUST]` — replaces 17.1

17.1's hold is lifted; this replaces its text. Core `PROPOSAL-POST-0.8.4-P-AN-ENTRY-THAT-GRANTS-NOTHING-FOR-AN-ACCESS-NEVER-HIDES-ONE-THAT-DOES`
DRAFT 2 makes the authorizing entry the first that admits everything the request asks for. For this extension:

| term | the request asks for | the entry admits it when | kind |
|---|---|---|---|
| `allowances.programs` | `run` and `spawn`: the `program` the request names | the list holds that exact string, or `"*"` | refuses |
| `allowances.terminal` | `spawn` carrying `terminal` | `terminal` is `true` | refuses |

No term narrows. `input`, `resize` and `signal` ask for no term, so the first passing entry authorizes them, as 16.4's
third bullet says. When no passing entry admits a `run` or `spawn`, the answer is the first passing entry's: `403
capability_denied`. `PROC-2c` (17.4) stands as written and is no longer held.

### 18.2 `run` and `spawn` name the prefix the process is started under `[MUST]` — replaces 16.2's first row

| operation | resource target |
|---|---|
| `run`, `spawn` | **a prefix**: `host/process/`, or a path under it ending in `/` (`host/process/{prefix}`, `{prefix}` one or more path segments each followed by `/`). A grant over `{that path}*` covers it (core §5.4). Absent, not ending in `/`, or not at or under `host/process/`: `400 invalid_request` |

- **The process is created at `host/process/{prefix}{id}`**, `{id}` chosen by the bridge as §5.1 says. `host/process/`
  itself is the empty prefix, so today's paths are unchanged.
- **A prefix that is, or lies under, a process record's path is refused `400 invalid_request`.** A record's subtree is
  its output, and a grant shared over it (16.5's third example) must not reach another process.
- **The prefix is one of the parameters 13.1 compares.** A repeated `idempotency_key` naming another prefix is `400
  invalid_params`.
- **§3's layout** reads `host/process/{prefix}{id}`, `…{id}/output`, `…{id}/output/N`. 15.7's *where `{id}` travels*
  reads *the record's path, `/{peer}/host/process/{prefix}{id}`*, and 16.6's `log` is that path followed by `/output`.
- **What the prefix means is the grant writer's.** The bridge reads nothing into a segment. A host that hands each peer
  its own terminals may use the peer's id as the segment; that is its choice, and nothing checks it.
- **13.2's terminal records** (bound by a workload run, written by the supervisor) stay at `host/process/{id}`.

### 18.3 The grants this makes expressible (informative)

*Replaced by §19.4, which writes each read as one entry per handler. An entry naming two handlers here reaches the grantee as nothing.*

```
; Bob's own terminals: start bash under host/process/bob/, type into it, resize it, signal it, read it, watch it
{handlers: {include: ["host/process"]}, resources: {include: ["host/process/bob/*"]},
 operations: {include: ["spawn", "input", "resize", "signal"]},
 allowances: {programs: ["/bin/bash"], terminal: true}}
{handlers: {include: ["system/tree", "system/subscription"]}, resources: {include: ["host/process/bob/*"]},
 operations: {include: ["get", "subscribe"]}}

; list every process and read it; start nothing, type into nothing
{handlers: {include: ["system/tree"]}, resources: {include: ["host/process/*"]}, operations: {include: ["get"]}}

; every process (16.5's first example, unchanged)
```

Bob's grant reaches no process outside `host/process/bob/`, Bob's own included only when started there. A grant over
`host/process/*` still reaches every process, which is that grant working.

### 18.4 Checks

- **`PROC-21`, replaced:** `run` with no resource, with a resource not ending in `/`, or not at or under
  `host/process/`, is `400 invalid_request`; `run` naming `host/process/a/` creates its record under
  `host/process/a/`.
- **`PROC-22`, new:** a grant over `host/process/a/*` with `spawn` and `input`: `spawn` naming `host/process/a/` is
  admitted, and `input` to the record it creates is admitted; `spawn` naming `host/process/` or `host/process/b/` is
  refused `403 capability_denied`; `input` to a record under `host/process/b/` is refused.
- **`PROC-23`, new:** `spawn` naming a prefix under an existing record's path is `400 invalid_request`.
- **`PROC-24`, new:** a repeated `idempotency_key` naming another prefix is `400 invalid_params`.

### 18.5 Open — for the reviewing implementations

**Can a grant list processes without reading their terminals?** Not today, and not under 18.2. Output lives under its
record (§3), core §5.4 patterns match only a trailing `/*`, and a listing reads each child through `get` (core §6.3).
So `get` over `host/process/*` reads every record **and** every output. Separating them means moving the output log
to its own subtree (`host/process-output/{prefix}{id}/…` or similar). A grant for one's own terminals then names two
subtrees, and 15.7's `log` moves. **Asked:** what moving the log costs in your build, and whether any client you know
needs records without output.

**Realization.** 18.1 rests on core §5.2 as `-P` DRAFT 2 amends it, core §3.6, and 13.3 and 16.4 here. 18.2 rests on
core §5.4 (a trailing `/*` covers the prefix path), §5.2 `check_permission` over the resource target, and §3, §5.1, 13.1,
15.7 and 16.6 here. 18.3 rests on 16.3 and 16.5. No new mechanism and no core change beyond `-P`.

## 19. Amendment 8 — 2026-12-14: a process's output is its own subtree, so listing processes reads no terminal

*18.5 asked whether a grant can list processes without reading their terminals. It cannot while the output log lives
under its record: `get` over `host/process/*` reads both. A review by an implementation answered it: move the log, at
the cost of one path, the record's `log`, the collection declaration and the rows. The precedent is Kubernetes RBAC,
which grants `pods`, `pods/log` and `pods/exec` separately, inside a namespace the creator names. 18.2's prefix is
that namespace. This amendment adds the separation.*

### 19.1 The output log moves to `host/process-output/` `[MUST]` — replaces §3's output rows and 18.2's layout bullet

| path | holds | reached by |
|---|---|---|
| `host/process/{prefix}{id}` | the record, with nothing beneath it | `system/tree` `get`: listing and inspecting |
| `host/process-output/{prefix}{id}/output` | the output log's head (§5.2) | `system/tree` `get`, `system/subscription`: reading and watching |
| `host/process-output/{prefix}{id}/output/N` | output page N | the same |
| `host/process/{prefix}{id}`, as resource | `input`, `resize`, `signal` | `host/process`: driving |
| `host/process/{prefix}`, as resource | `run`, `spawn` | `host/process`: starting (18.2) |

- **The log's shape is unchanged** (§5.2, the append log). Only where it sits moves.
- **15.7's `log`** is `/{peer}/host/process-output/{prefix}{id}/output`, absolute as 16.6 says. **Watching** (§5.2) is
  a subscription on `host/process-output/{prefix}{id}/output/`. **§5.4's idle hangup** counts a live subscription
  whose pattern covers that path.
- **17.3's collection posture is unchanged in substance:** the entities are the record and its log at the two paths
  above, and a peer removes an ended one whole, the log's head first, then the record.
- **A record lists its command line.** Records carry `args`, so a grant that lists processes shows what each runs,
  as `ps` does. Noted; nothing proposed.

### 19.2 No path is both a record and a prefix `[MUST]` — 18.2's second bullet, on new grounds

A record no longer has a subtree, and a grant over `host/process/a/*` does not cover the record `host/process/a`
(core §5.4: a subtree pattern matches paths that begin with `host/process/a/`). **The output tree still collides:**
the output of record `a` is under `host/process-output/a/`, and so is the output of every process started under the
prefix `a/`. A grant to watch record `a`, `host/process-output/a/*`, would read theirs. So:

- **A prefix that is, or lies under, a record's path is refused `400 invalid_request`** (`PROC-23`, kept).
- **The bridge never mints an `{id}` equal to a segment in use as a prefix at that level**, where a segment is in use
  while any record is kept under it.

### 19.3 A workload's terminals sit under its name `[MUST]` — replaces 18.2's last bullet

13.2's terminal records are written at `host/process/workload/{name}/{id}`, `{name}` the instance's
(`host/workload/{name}`, WORKLOAD §3.5), with their output at `host/process-output/workload/{name}/{id}/output`. A grant
over `host/process/workload/{name}/*` and `host/process-output/workload/{name}/*` reaches that instance's terminals and
no other process. At the bare namespace the only grant reaching a workload's terminal reached every process. The
segment `workload` is a prefix like any other: a caller whose grant covers it may start a process there, and its
record's `within` (13.2) says which ones the supervisor wrote.

### 19.4 The grants this makes expressible (informative) — replaces 18.3

```
; Bob's own terminals: start bash under host/process/bob/, drive it, read and watch its output
{handlers: {include: ["host/process"]}, resources: {include: ["host/process/bob/*"]},
 operations: {include: ["spawn", "input", "resize", "signal"]},
 allowances: {programs: ["/bin/bash"], terminal: true}}
{handlers: {include: ["system/tree"]},
 resources: {include: ["host/process/bob/*", "host/process-output/bob/*"]}, operations: {include: ["get"]}}
{handlers: {include: ["system/subscription"]},
 resources: {include: ["host/process/bob/*", "host/process-output/bob/*"]}, operations: {include: ["subscribe"]}}

; list every process; read no output, start nothing, type into nothing
{handlers: {include: ["system/tree"]}, resources: {include: ["host/process/*"]}, operations: {include: ["get"]}}

; watch one process, and nothing else
{handlers: {include: ["system/tree"]}, resources: {include: ["host/process-output/{prefix}{id}/*"]},
 operations: {include: ["get"]}}
{handlers: {include: ["system/subscription"]}, resources: {include: ["host/process-output/{prefix}{id}/*"]},
 operations: {include: ["subscribe"]}}

; drive one process without reading it
{handlers: {include: ["host/process"]}, resources: {include: ["host/process/{prefix}{id}"]},
 operations: {include: ["input", "resize"]}}
```

**One entry per handler (2026-12-15).** Each read is two entries: one names `system/tree` with `get`, the other
`system/subscription` with `subscribe`. Two builds advertise a grant one entry per handler, and keep an entry only if a
single advertised entry covers it. So an entry naming both handlers reached the grantee as nothing at both builds.
Copy the two-entry form.

### 19.5 Checks

- **`PROC-25`:** a grant of `get` over `host/process/*` lists every record; a `get` of any path under
  `host/process-output/` is refused `403 capability_denied`.
- **`PROC-26`:** a grant over `host/process-output/a/x/*` reads process `a/x`'s output; reading the output of a process
  under `a/y` is refused.
- **`PROC-27`:** a workload run with `terminal` bound writes its record under `host/process/workload/{name}/`; a grant
  over that prefix and its output prefix attaches to it, and `get` of a process at `host/process/` under the same grant
  is refused.
- **`PROC-23`** stands. The bridge side of 19.2 is the bridge's own choice and is not driven from outside; `PROC-23`
  drives the caller side.

**18.5 is closed** by this amendment.

**Realization.** 19.1 rests on §3, §5.2, §5.4, 15.7, 16.6 and 17.3 here, the append log's shape, and core §5.4 and
§6.3 (a listing reads each child through `get`). 19.2 rests on core §5.4's subtree pattern. 19.3 rests on 13.2 here and
WORKLOAD §3.5. No new operation, mechanism or grant field; one namespace, this extension's own.

## 20. Amendment 9 — 2026-12-14: a record's `id` is the segment the bridge minted

*18.2 puts a record at `host/process/{prefix}{id}` and says the bridge chooses `{id}`. The record carries `id` (§3), and
nothing said whether that is `{id}` or `{prefix}{id}`. Asked by an implementation's build.*

### 20.1 `id` is the minted segment `[MUST]`

- **A record's `id` is the one segment the bridge minted** (§5.1), never the prefix with it. Its **path** is
  `host/process/{prefix}{id}`, the path it is listed at and the one 15.7's *where `{id}` travels* names.
- **The `run` and `spawn` answer adds nothing.** The caller named the prefix; 15.7's `log` is absolute and names it.
- **A client that reads a record by hash** and needs its path reaches it through the path it found the hash at (a
  listing, a subscription event). The record does not carry its prefix: a prefix is where the grant writer put the
  process, and a record that restated it would be a second home for a fact its path already holds.

### 20.2 Check

- **`PROC-28`:** `spawn` under `host/process/bob/` answers a record whose `id` has no `/` and whose listed path is
  `host/process/bob/{id}`; `log` is `/{peer}/host/process-output/bob/{id}/output`.

**Realization.** 20.1 rests on §3, §5.1, 15.7 and 18.2 here. No new field, operation or mechanism.

## 21. Amendment 10 — 2026-12-16: the live checks and the fold condition

**The live checks:** `PROC-1` to `PROC-28` and `PROC-2a`, as last amended, **except `PROC-19`** (withdrawn, §16);
`PROC-17` reads as restated. **28 rows.**

**The target** is unchanged: `specs/extra-extensions/EXTENSION-HOST-PROCESS.md`, v0.1.

**The fold condition:** two kernels run every live row, each red under its mutation, and the extension's GC
declaration (`GUIDE-GC` §9) is written (backlog B-560). Measured 2026-12-16, by the row ids cited in each kernel's
tests: one kernel cites every live numbered row but `PROC-8`, `PROC-17` and `PROC-27`, the other every one but
`PROC-8` and `PROC-17`. **This is the closest of the host drafts to its fold.**
- **`PROC-8`** (an `egress-only` deployment, which is every deployment this draft specifies, refuses a delegation into
  a process) is owed at both.
- **`PROC-17` and `PROC-27`** need a workload with `terminal` bound, so a kernel runs them once it hosts
  `host/workload`. This fold therefore comes **with or after** `EXTENSION-HOST-WORKLOAD`'s first two builds, not
  before.

**Realization.** Rests on §9 and every amendment's checks. No field, operation or code.

## 22. Amendment 11 — 2026-12-19: a terminal has one screen, kept by the bridge; a resize is placed in the log; the bridge answers the program's questions

*A terminal is a byte stream and the screen those bytes build. The output log carries the bytes. Three facts about the
screen lived in no shared place, so each client derived them from its own view: the size each byte was written at,
the answer to a question the program asked the terminal, and the screen's state at the point a reader starts. That
holds while one client watches from the first byte. It comes apart when a second client attaches, at the same time
or later, which is the use a terminal host exists for: several sessions, a list, one picked back up on another
computer, one shared by grant. Read against an independently built terminal host:
`REVIEW-2026-12-17-KAIROS-READ-AGAINST-HOST-PROCESS-A-TERMINAL-IS-BYTES-PLUS-A-SCREEN-AND-OUR-LOG-CARRIES-ONLY-THE-BYTES`
§3. Backlog B-589, B-590.*

**The invariant.** A terminal process has one screen. Whatever a client needs from that screen (its size at each
byte, the answer to a question the program asked, its state at a position in the log) comes from one source, the
bridge, and is ordered in the log. No client derives any of them from its own view. **The bridge is that source
because it is the one party present for the process's whole life**, the reason it already holds the record (§4.5).

### 22.1 The record's `terminal` is the size the process started at `[MUST]`

`resize` does not rewrite the record, and 15.7's *"the record as it now stands"* is unchanged: the record's
`terminal` is what `spawn` was given. **The size in effect at a point in the log is the last `resize` item before it
(22.2), else the size of the screen the reader started from (22.4), else the record's `terminal`.** One home for a
size that changes, and it is ordered with the bytes. *The review's §3.1 says `resize` changes the record's
`terminal`. Neither build does: both apply the size to the pseudo-terminal and answer the record as `spawn` wrote it
(go `ext/hostprocess` `handleResize`; rust `bindings/sdk-conventions/process` `Bridge::resize`).*

### 22.2 A resize is an item in the output log `[MUST]` — replaces §5.2's `output-item`

```cddl
output-item = byte-item / resize-item
byte-item   = { channel: "stdout" / "stderr" / "terminal", bytes: bstr / hash }
resize-item = { channel: "resize", cols: uint, rows: uint }   ; a terminal's log only
```

- **The bridge appends a `resize` item when it applies a size to the terminal**, and every byte it reads from the
  terminal after that moment follows the item in the log (the append log's rule 5). Bytes read before it precede it,
  even where the program had not yet seen the change: a program redraws after it learns of a resize, and those
  bytes follow the item.
- **A `resize` to the size already in effect appends nothing**, and answers as any `resize` does. A client that sends
  its size on every attach therefore writes nothing to the log.
- **Who sets the size when two clients' windows differ is the clients' to settle.** The terminal has one size, the
  last one applied. A client draws a size other than its window's however it chooses. This is a client's policy, as
  who types is (§5.3, 15.4).

### 22.3 The bridge answers the program's questions to the terminal; a client answers none `[MUST]`

- **The bridge keeps an emulator for each terminal** with no display, fed every byte it reads from the terminal in
  log order, and at every size the log records.
- **A question the program writes is answered once, by the bridge, from that emulator,** written to the terminal as
  the program's input. **At least:** primary and secondary device attributes (`CSI c`, `CSI > c`), the status report
  (`CSI 5 n`) and the cursor position report (`CSI 6 n`). Others are answered as the emulator answers them; a
  question it does not answer goes unanswered.
- **A client sends no automatic reply.** Its own emulator's answers to queries in the log are never sent as `input`.
  With none attached the program is still answered; with two attached it is answered once.
- **An answer is not a caller's input.** It takes no `seq` and is ordered with callers' input by arrival at the
  bridge (15.4).

### 22.4 The screen `[MUST]`

A terminal process has one more entity, **`host/process-output/{prefix}{id}/screen`**, tagged `host/process/screen`:

```cddl
process-screen = {
  page:       uint,          ; with item: the screen is the state after this item of this page
  item:       uint,
  cols:       uint,          ; the size in effect after it
  rows:       uint,
  bytes:      bstr / hash,   ; VT bytes that rebuild the screen in a fresh terminal of cols × rows
  scrollback: uint,          ; lines above the screen the bytes carry
  ? omitted:  [* tstr],      ; from 22.5's list, what the bytes do not carry
  whole:      bool,          ; the emulator read every byte from the process's start
  written_at: uint
}
```

- **The bytes are VT bytes**, the terminal's own language, never a format of ours. No emulator's internal structure
  crosses the wire, and *bytes, never lines* (§5.2) holds.
- **When it is bound.** ① **Before the bridge raises the log's `oldest` past the screen's `page`** (the append log's
  rule 8), it binds a screen at the last item of the newest page it has bound. So a screen's page is always held,
  and a reader who starts from it misses nothing. ② **When the log ends**, before the head's end write (rule 6),
  it binds a screen at the log's last item, so an ended terminal shows how it was left. A bridge **MAY** bind one
  more often. Until the log first drops a page none is required: the log from page 0 rebuilds the screen.
- **`whole: false`** says the emulator did not read every byte: a bridge that lost its emulator and re-adopted a
  running process (15.6) started a new one mid-stream. Its answers to questions (22.3) are from that emulator too.
- **The screen is rebound in place.** It is a current state, not a page: an older screen is not kept.

### 22.5 What a screen carries

The bytes rebuild, in a fresh terminal: **`alternate-screen`** (which buffer is showing, and with the alternate
showing, the normal buffer beneath it) · **`cursor`** (position and visibility) · **`pen`** (the colours and
attributes in effect) · **`scroll-region`** · **`modes`** (cursor keys and keypad, wraparound, origin, insert) ·
**`mouse`** (reporting and encoding) · **`bracketed-paste`** · **`charsets`** · **`tab-stops`** · **`title`** · the
visible cells and **`scrollback`** lines above them. An item its emulator does not keep is named in `omitted`, from
this list and no other. How much scrollback a screen carries is the bridge's configuration (§7).

### 22.6 Attaching to a terminal

1. Read the record and, if bound, the screen.
2. **With a screen:** in a fresh terminal of its size, write its bytes, then the log's items after `(page, item)`.
   **With none:** in a fresh terminal of the record's size, the log's items from page 0.
3. Write `byte-item`s as they come, and on a `resize` item take the new size.
4. Follow the log as §5.2 and the append log's rule 9 say. **A reader that finds the screen's page below `oldest`
   reads the screen again**: the bridge bound a newer one.
5. Answer no question (22.3).

A watcher from the first byte, a client reloading its window, a second computer and a recorded session's player all
take these five steps, and all of them see one screen.

### 22.7 Who reaches it

**The screen sits beside the log, under `host/process-output/{prefix}{id}/`, so a grant that reads the output reads
the screen, and no other grant does.** 19.4's grants are unchanged. A screen can show what was written before
`oldest`: a grant over the output was a grant over all of it, and dropping a page is retention, not a boundary.
19.2's argument covers `screen` as it covers `output`: no other process's output is at
`host/process-output/{prefix}{id}/screen`.

### 22.8 What a peer may collect (`GUIDE-GC` §9) — extends 17.3

The screen is functional state while the process runs, and part of the ended process afterwards. A peer removes an
ended process whole: **the log's head first, then the screen, then the record.**

### 22.9 What it costs

**An emulator with no display, per terminal, in every kernel that serves `host/process`.** Each kernel's language has
one to choose. A browser peer serves no `host/process/` (13.4), so it does not arise there. A pipe process has no
screen, no `resize` item and no emulator.

### 22.10 Checks

- **`PROC-29`:** a terminal spawned at 80×24 and resized to 100×30 has one `resize` item `{100, 30}` in its log,
  before the bytes the program writes once it reads its new size; a second `resize` to 100×30 appends nothing; the
  record's `terminal` is 80×24 throughout.
- **`PROC-30`:** a program writes `CSI 6 n` and prints what it reads back. With nothing subscribed to its output, one
  reply arrives, naming the cursor position; with two subscribers, still one.
- **`PROC-31`:** a terminal with a small `retain` switches to the alternate screen, turns on bracketed paste, then
  writes past the bound. Once `oldest` is above 0, a screen is bound, its `page` is at or above `oldest`, and a fresh
  terminal given its bytes and then the items after its position shows the same cells, cursor and modes as one given
  every byte from the start, save what `omitted` names.
- **`PROC-32`:** an ended terminal's screen names the log's last item.

### 22.11 The live checks and the fold

**The live checks** are 21's and `PROC-29` to `PROC-32`: **32 rows.** The fold condition is 21's, over these rows.
The client half (22.3's last bullets, 22.6) is checked at the client that builds it; it is not a bridge row.

**Configuration space:** adds one choice a peer makes, how much scrollback a screen carries (22.5). Entered in
`docs/CONFIGURATION-SPACE.md` with §7's at the fold.

### 22.12 Review — the seven questions

1. **Rules added and removed.** A `resize` item; one answerer; the screen, when it is bound and what it carries; the
   attach procedure. Nothing removed. §5.2's `output-item` is restated as a choice.
2. **Remove-one.** Without the `resize` item, a reattach draws every byte before the last resize at the wrong width.
   Without one answerer, two clients answer twice and none answers not at all. Without the screen, a reattach after a
   drop misses every mode set before `oldest`. Without ①'s timing, a screen can name a page already dropped. Without
   `whole`, a rebuilt emulator's screen reads as faithful.
3. **Derivation.** The order is the append log's rule 5; the screen's timing is rule 8 read backwards; the reach is
   19.1's layout. What cannot be derived is that the bridge interprets the bytes at all: until now it carried them
   blind, and a screen is a reading of them.
4. **Defect first.** Two defects in this draft (B-589, B-590): the log cannot say where the size changed, and no
   party owns the screen. No landed text is wrong; this extension is unfolded.
5. **The ledger.** About fifteen normative sentences at the fold.
6. **Reduction verdict.** *One screen per terminal, kept where the process is; the log orders it, a grant reaches it,
   and a client reads it.*
7. **Band and regime.** Band A for 22.2's order, 22.3's single answerer and 22.4's timing, each argued from a second
   client. Band C for the field names and 22.5's list, settled by the first two builds.

**Realization.** 22.1 rests on §5.1 and 15.7. 22.2 rests on §5.2 and the append log's rule 5. 22.3 rests on §5.2 and
15.4; an answer is the bridge's own write to the pseudo-terminal it holds, as its drain is its own read, and
no caller's grant is asked for it. 22.4 rests on the append log's rules 6, 8 and 9, core tree `put`, and 19.1's layout. 22.6 rests on §5.2 and the
append log's rule 9. 22.7 rests on 19.1, 19.2 and core §5.4. 22.8 rests on 17.3. **No new operation, no landed
change:** one item kind, one entity and one tag in this extension's own namespace.

## 23. Amendment 12 — 2026-12-20: a screen's bytes are a named set, and one reading `[MUST]` (22.4, 22.5, `PROC-31`)

**Origin.** The first build of §22 (R-20c-1 to R-20c-3). Its screen rebuilt a fresh copy of its own emulator, and
failed in another terminal four ways that an emulator-to-itself check passes: a cursor placed by a sequence most
terminals drop, an alternate buffer by a mode only one terminal has, tab stops by a sequence most lack, and a character
a read had cut. Each was rewritten from sequences every terminal reads. Two more things a rebuild can lose were found:
a pending wrap and the saved cursor.

**Why this is a rule and not a build note.** *"VT bytes that rebuild the screen in a fresh terminal"* is met by two
bridges each faithful to its own emulator, and each fails the other's reader. The screen is read by terminals the
bridge never sees, so what the bytes may contain has to be fixed where both ends read it.

### 23.1 What a screen's bytes may contain `[MUST]` — amends 22.4's `bytes`

A screen's `bytes` are **text in UTF-8, and control functions in their 7-bit form only** (introduced by `ESC`, never
the C1 bytes `0x80`–`0x9F`), drawn from this set and no other:

| kind | functions |
|---|---|
| C0 | CR, LF |
| `ESC` | SCS (designate G0 or G1), SI, SO, HTS, DECSC (`ESC 7`), DECKPAM (`ESC =`) |
| `CSI` | CUP, DECSTBM, SGR (parameters separated by `;`), SM and RM of mode 4 (insert), TBC, REP, and DECSET and DECRST of modes 1, 6, 7, 25, 1049 and 2004 and the mouse modes 9, 1000 to 1003, 1005, 1006, 1015 and 1016 |
| `OSC` | 2 (the title), ended by ST written as `ESC \` |

- **A character a read cut** is not written: the bytes end on a whole character, and the cut bytes of the log follow
  the screen as the items after it.
- **A cursor waiting to wrap** is made by printing its row's last cell again, never by a sequence that places a cursor
  past the last column.
- A bridge whose emulator keeps state this set cannot rebuild names that item in `omitted` (22.5).

### 23.2 One reading of an erase `[MUST]` — amends 22.4

**A screen rebuilds what a terminal given every byte shows, read as erasing, scrolling in and switching buffers fill
with the background colour alone**, never the rest of the pen. Terminals differ here. That reading is the one the
terminals readers use share, and a screen written under another shows an underline or an inverse on blanks that the
same terminal, given every byte, does not show. A bridge whose emulator reads otherwise writes the screen in this
reading. It is not an `omitted` item: the cells are carried, in the floor's reading.

### 23.3 22.5's list — two items

- **`cursor`** is position, visibility **and a pending wrap** (a cursor past the last column, so the next character
  wraps first).
- **`saved-cursor`** is added: what DECSC saves (position, pen, charsets, origin mode), which leaving the alternate
  screen restores.

### 23.4 `PROC-31`, restated

**`PROC-31`:** a terminal with a small `retain` switches to the alternate screen, turns on bracketed paste, then
writes past the bound. Once `oldest` is above 0, a screen is bound and its `page` is at or above `oldest`. **In a
terminal emulator other than the bridge's own**, a fresh terminal given the screen's bytes and then the items after
its position shows the same cells, cursor and modes as one given every byte from the start, save what `omitted` names.
**Cells are compared as seen:** a character by its glyph, colours and attributes; a blank by its background and
whatever is drawn across it. **Mutations:** the screen written in its own emulator's private sequences; an erase
carried with the whole pen; a pending wrap dropped.

*Why another emulator:* a check that rebuilds in the bridge's own emulator measures that emulator against itself, and
passes every sequence the readers drop.

### 23.5 What moves

At the first build, 23.2 only: its emulator carries the whole pen, so its screen writer writes the floor's reading.
Its `PROC-31` already rebuilds in another emulator, and 23.1 and 23.3 are what it built. At the second build:
build to this text. The live checks stay 32; the fold condition is 21's.

**Realization.** 23.1 to 23.3 constrain the bytes of 22.4's entity, and add no operation, field or item kind. The set
is ECMA-48's and DEC's, as the terminals that read a screen implement them.

## 24. Amendment 13 — 2026-12-20: a cut character ends the screen's bytes, new-line mode joins the set, and the bytes leave no fill to the reader `[MUST]` (23.1, 23.2, 23.4, 23.5, 22.5)

**Origin.** The second build of §22, to §23's text, and the first build's rebuild to it. Each kernel's screen is now
rebuilt by the other kernel's rows, in a terminal neither bridge uses, and read green both ways. Building it found one
sentence of 23.1 that contradicts 22.4, one mode the set cannot write, one claim of 23.2 a common reader does not
bear out, a race in `PROC-31`'s wording, and that 23.5 recorded a build that was not yet the text.

### 24.1 A cut character or sequence ends the bytes `[MUST]` — replaces 23.1's first bullet

> **A character or control sequence a read cut ends the bytes**, so the items after the screen's position complete
> it. The cells never hold part of one. Everything before it is text and functions from the set.

*Why.* A screen is the state after an item (22.4), and the bytes that start a cut character are in that item, before
the screen's position. The items after it hold only the bytes that complete it. 23.1's sentence (*"the bytes end on a
whole character"*) dropped the lead bytes, so a reader starting from the screen got continuation bytes with nothing
to continue, against 22.4's *"a reader who starts from it misses nothing"* and `PROC-31`'s *"the same cells"*. Both
builds reached this reading independently, from 22.4, and each rows it for a cut character, a cut `CSI` and a cut
`OSC`. A set check over the bytes allows the cut prefix only last.

### 24.2 New-line mode joins the set `[MUST]` — amends 23.1's `CSI` row and 22.5's `modes`

23.1's `CSI` row adds **SM and RM of mode 20** (LNM), and 22.5's `modes` adds **new-line**. LNM moves a cell (under
it, LF also returns the carriage), so a program that sets it before the screen is read differently by a reader
starting from the screen than by one given every byte. Without it in the set a bridge can only name the whole `modes`
item in `omitted`, which gives up every other mode for one. A reader that does not implement LNM ignores it in both
streams alike.

### 24.3 23.2's reading is the text's, and the bytes leave no fill to the reader `[MUST]` — amends 23.2

23.2's sentence *"That reading is the one the terminals readers use share"* is withdrawn. **Measured:** a common
terminal multiplexer clears the alternate buffer on entering it with the default background, whatever the pen. The
reading stays as 23.2 states it, and is fixed by this text, not by what readers share. **23.2 gains:**

> **The bytes leave no fill to the reader.** A cell an erase, a scroll or a buffer switch filled under a background is
> written as a blank under that background, so the screen shows 23.2's reading in a reader whose own reading differs.

Both builds already write so: one repaints each filled cell, the other writes every row of a buffer whole.

### 24.4 `PROC-31`: a drop is a held range, and every screen is read against the set — amends 23.4

- *"Once `oldest` is above 0"* reads **once the log has dropped a page: `oldest` above 0 and at or below `current`.**
  The append log's empty head (`current: 0, oldest: 1`, its rule 10) holds no page and owes no screen. A poll that read
  it as a drop asked for a screen 22.4 does not promise, and failed intermittently at both kernels.
- **Every screen `PROC-31` and `PROC-32` take is read back against 23.1's set** by a checker that knows only the set.
  **Mutation:** a function outside the set written (a tab stop placed by CHA, an erase after 1049, LNM written by its
  private form).
- **A final-state comparison sees only what survives the replay.** The row's program writes, after the cells it
  compares, more than `retain` without scrolling them away, or keeps them in a scroll region the replay scrolls
  beneath, so an error in the screen's bytes is still on the screen when it is compared.

### 24.5 23.5 corrected

23.5 said 23.1 and 23.3 are what the first build built. **They were not:** its bytes held CHA (tab stops), ED (after
1049) and could hold LNM, all outside the set. Its list came from what it believed its bytes held, never from reading
them back. Each is gone, and a set check (24.4) reads every screen. That is why 24.4's second bullet is a requirement
of the row and not a build note.

### 24.6 Noted, no change

- **A cursor waiting to wrap is read two ways** by emulators: past the last column, or on it with a flag. ECH and
  `ED 1` at a waiting cursor then erase nothing in one and the last cell in the other. 23.3 makes the pending wrap part
  of the cursor, and 23.1 rebuilds it by reprinting the cell, so the screen carries it. What a later ECH does there is
  the reader's. No program is known to depend on it, and no row drives it.

### 24.7 What moves

| | |
|---|---|
| 24.1 | nothing: both builds write the cut bytes last |
| 24.2 | each bridge, one line: write `SM 20` while new-line mode is on (one names `modes` in `omitted` today, the other writes nothing) |
| 24.3 | nothing: both builds paint the fills |
| 24.4 | each kernel's `PROC-31` poll, if it still reads `oldest > 0` alone; both rows' set checks exist |

The live checks stay 32. **The fold condition is 21's:** `PROC-8` at both kernels, `PROC-17` and `PROC-27` once a kernel
hosts `host/workload`, and the GC declaration (backlog B-560).

**Realization.** Constrains 22.4's bytes and 23.4's check. No operation, field or item kind is added; one mode joins a
set.

## 25. Amendment 14 — 2026-12-20: a screen's promise is made to a reader that implements the set, and a rebuild row reads with one that implements what its program writes `[MUST]` (24.2, 24.7, 23.4)

**Origin.** Both kernels built §24, and each now reads every screen its wire rows take against 23.1's set. Two
sentences of §24 were wrong.

### 25.1 24.2's last sentence is withdrawn, and 22.4's promise is scoped

24.2's *"A reader that does not implement LNM ignores it in both streams alike"* is withdrawn. **Measured:** given
`one`, `CSI 20 h`, LF and `two`, a common terminal multiplexer without LNM draws `two` at column 3 from every byte
and at column 0 from the screen. It ignores the mode's own bytes in both streams, but the screen's bytes place each
cell where the bridge, which applied the mode, put it. The same holds for every mode of the set that moves a cell:
insert, origin, wraparound and the alternate buffer as much as new-line.

> **22.4's promise, that a reader who starts from the screen misses nothing, is made to a reader that implements every
> function of 23.1's set the stream writes.** A reader that lacks one is shown the bridge's layout by the screen and
> its own by every byte, and the two can differ.

This asks nothing new of a client. The set is what a reader implements to be owed the promise.

### 25.2 A rebuild row's reader `[MUST]` — amends 23.4

> **The terminal `PROC-31` rebuilds in implements every function of 23.1's set that the row's program writes.**

It is stated for every mode, not new-line alone: a rule naming one mode leaves the same gap open for the next mode a
reader lacks. A row whose reader lacks a mode does not set it, or reads in a terminal that has it.

### 25.3 24.7 corrected

- *"Both rows' set checks exist"* was not so when it was written. One kernel's checker read the screens its in-process
  rows took, and its wire `PROC-31` and `PROC-32` took screens unchecked. The sentence came from that kernel's account
  of what its check covered, not from the rows. This is 24.5's error again, in the amendment that recorded the first.
  Both kernels' wire rows now read every screen against the set, and 24.4's named mutations are red there through it.
- *"And the GC declaration"* is met: 17.3 and 22.8 are the extension's `GUIDE-GC` §9 declaration. **The fold condition
  is 21's rows:** `PROC-8` at both kernels, and `PROC-17` and `PROC-27` once a kernel hosts `host/workload`.

### 25.4 What moves

Nothing at either kernel. One kernel's `PROC-31` sets new-line mode and rebuilds in a terminal that implements it. The
other's rows set no mode its reader lacks. The live checks stay 32.

**Realization.** Scopes 22.4's promise and constrains 23.4's check. No operation, field or item kind is added.
