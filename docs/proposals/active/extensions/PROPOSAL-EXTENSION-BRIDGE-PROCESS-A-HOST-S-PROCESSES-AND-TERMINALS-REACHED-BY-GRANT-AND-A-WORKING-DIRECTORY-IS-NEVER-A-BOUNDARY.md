# PROPOSAL — `EXTENSION-BRIDGE-PROCESS`: a host's processes and terminals, reached by grant, and a working directory is never a boundary

**Status:** DRAFT 1 — 2026-11-20 · PLACEHOLDER (DRAFT 0) 2026-11-20. **DRAFT 1's evidence is an earlier
implementation:** the pre-split design shipped a handler that ran programs, an interactive-shell handler and a
full-screen remote terminal over them, and its source was read against this design (§9). Every rule DRAFT 1 adds
answers a defect that implementation had.
A host may build against this draft; operation names and fields are settled by the first build of it.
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
