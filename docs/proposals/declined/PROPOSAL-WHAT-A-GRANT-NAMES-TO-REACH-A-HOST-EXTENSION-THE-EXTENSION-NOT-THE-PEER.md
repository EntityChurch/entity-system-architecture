# PROPOSAL — What a grant names to reach a host extension: the extension, not the peer

**Status:** ⛔ **DECLINED 2026-12-13, the day it was written.** It restated a rule that should not exist: that a host extension decides which grant entries count, beyond the core's check. Core §5.2 forbids a handler deciding from a caller's grants *"by matching grant fields itself"*, and `PROPOSAL-A-GRANT-IS-READ-ONE-WAY-AND-NO-PATH-FAMILY-IS-REFUSED-REGARDLESS-OF-ITS-GRANT` had ruled the line. The rule is withdrawn instead: HOST-FILESYSTEM Amendment 3 §14.1 and the process proposal's Amendment 5 §16.1. Kept as the record. (Was DRAFT 1.)
**Target:** `specs/extra-extensions/EXTENSION-HOST-FILESYSTEM.md` §4.5, §7.1, §7.2, §8.1 ·
`PROPOSAL-EXTENSION-BRIDGE-PROCESS-A-HOST-S-PROCESSES-AND-TERMINALS-REACHED-BY-GRANT-AND-A-WORKING-DIRECTORY-IS-NEVER-A-BOUNDARY`
§15.1 item 1 (the draft the process extension will fold from).
**Proposes:** one statement of the consent rule both host extensions share, in terms of the core's grant model; no
change to any core rule.
**Configuration space:** none added.
**Rests on:** core §3.6 (`system/capability/grant-entry`: four dimensions) · core §1.4 (the three dispatch classes;
where the `peers` dimension does work) · core §5.2 `check_permission` · core §5.4 `canonicalize`, `matches_pattern` ·
core §5.5 root trust (a presented chain roots at the verifying peer) · core §5.5a (a resource pattern canonicalizes in
its granter's frame) · core §6.5 (the address gate refuses a foreign namespace before verification) ·
`EXTENSION-HOST-FILESYSTEM` §5.1 (the reverse write subscribes at the root's peer-relative prefix).

---

## 0. The question

Both host extensions refuse a wildcard grant: an authority that did not exist when a broad grant was issued is not
covered by it. The filesystem text says the entry must name a resource *"under a literal peer"*; the process proposal says
*"a resource under `/{this peer}/host/process/`, all literally"*. Implementations of the process proposal admit a resource
written `/*/host/process/...`; the filesystem text, as written, refuses `/*/host/filesystem/...`. **One rule, two
answers.** To settle it, this proposal states what a grant is, where it is judged, and what the first segment of a
resource pattern does at each place it is judged, and then says what the rule must name.

## 1. What a grant entry is

A capability carries `grants`, an array of entries (core §3.6). **One entry has four dimensions, and a request is
admitted only when a single entry answers all four** (core §5.2: *"the same grant must match all four dimensions"*).

| dimension | scope type | read in which frame | answers |
|---|---|---|---|
| `handlers` | path-scope | the verifying peer's (local) | which handler may be invoked |
| `resources` | path-scope | **the granter's** (§5.5a) | which tree paths the request may touch |
| `operations` | id-scope, literal | — | which operations |
| `peers` | id-scope, literal; absent means `{include: [local peer]}` | — | **which peers a grant may be used *against* on an outbound sub-dispatch** (core §1.4) |

`constraints` and `allowances` ride on the same entry and narrow or widen it under the handler's own reading.

**A resource pattern's first segment is a peer** (core §5.5a). A pattern without a leading `/` is peer-relative and
canonicalizes to the **granter's** namespace: `host/filesystem/photos/*` written by peer `A` is
`/{A}/host/filesystem/photos/*`. A pattern with a leading `/` names the peer position explicitly, as a specific id or as
`*` (any peer). The pattern grammar has no other wildcard: `*` is a whole peer segment (`/*/...`), a trailing `/*`
(subtree), or bare `*` (core §5.4 `matches_pattern`). **There is no wildcard inside a segment**; `host/f*` is a literal
string and matches nothing.

## 2. Where a grant is judged

Core §1.4 names three classes of dispatch, and they ask different questions of the same entry.

1. **Inbound** — an EXECUTE arriving over the wire. A uri naming another peer's namespace is refused **as an address**
   (`400`, core §6.5) before the capability is read. **By the time any grant is checked, the target is this peer.** The
   presented chain must root at this peer (core §5.5 root trust: a single-signature root whose granter is this peer, or
   a multi-signature root this peer signed). The `peers` dimension is unreachable on this path.
2. **Internal, outbound** — a handler on this peer sub-dispatches to a uri on another peer. **This peer gates the send**
   on the handler's own grant, all four dimensions, with `peers` doing its work here: a handler with no `peers` scope
   naming the target cannot send. The target then judges whatever credential is presented, as an inbound request, in
   its own frame, under its own rules. A credential the target minted relaxes only the sender's `peers` check
   (core §1.4).
3. **Path check** — a handler checks a path in this peer's own tree (`check_path_permission`, core §6.3). The peer
   under test is this peer.

**So a grant never reaches a peer that did not issue it.** On every class, the peer whose state is touched decides,
on a chain rooted at itself. A `*` in a resource's peer segment widens what a pattern *could* match; it does not make
any other peer honour the chain.

## 3. The peer segment at a host extension, case by case

A host extension's handler binds at its own prefix (`host/filesystem`, `host/process`) on its own peer. Take peer `A`
with the filesystem extension installed and a root named `photos`.

| case | what happens | does the peer segment of a resource pattern matter to the extension's rule? |
|---|---|---|
| **(a) A request to `A`'s extension** | The path is `/{A}/host/filesystem/photos/...` (anything else is refused at the address gate). The chain roots at `A`. | **No.** `host/filesystem/photos/*`, `/{A}/host/filesystem/photos/*` and `/*/host/filesystem/photos/*` admit exactly the same requests at `A`. Nothing else reaches the check. |
| **(b) A handler on `B` calls `A`'s extension** | `B` gates the send on its handler's grant (`peers` names `A`; `resources` is `/{A}/host/filesystem/...` or `/*/host/filesystem/...`). `A` judges the presented credential, rooted at `A`, as case (a). | **Not to the extension's rule.** It matters to `B`'s ordinary outbound gate, which is core's and `B`'s, not the extension's. |
| **(c) A multi-signature root** | The chain is honoured at each peer that signed it. A `/*/host/filesystem/photos/*` entry reaches the extension at each signer, and each signer signed. | **No.** Every peer it reaches consented by signing. |
| **(d) `B`'s files held in `A`'s tree** | `A` may hold synced entries at `/{B}/host/filesystem/...` (core §1.4, the universal address space). Inbound requests for them are refused at `A`'s address gate. `A`'s extension does not serve them, and its reverse write subscribes at `A`'s own prefix (`EXTENSION-HOST-FILESYSTEM` §5.1), so they never reach `A`'s disk. | **No.** They are tree data. A grant to the tree handler over `/*/host/filesystem/*` reads them like any other synced data. That is not the host extension's authority and is not what its rule governs. |
| **(e) A write to `A`'s own prefix through the tree** | A `system/tree` `put` at `/{A}/host/filesystem/photos/x` is turned into a disk write by the reverse write. A wildcard tree grant reaches it. | **No**, and the rule here does not close it. This is a separate, open defect: the consent rule binds the extension's own operations, and the reverse write is not one of them. It is worked on its own track. |

**In no case does the peer segment decide whether the extension was consented to.** In (a) it is inert by
construction; in (b) it belongs to a different gate; in (c) each reached peer signed; in (d) and (e) the extension's own
operations are not what is reached.

## 4. What the rule is for, and what it must say

**The reason is consent:** a grant issued before the extension was installed could not have meant it, so a pattern
that covers the extension without naming it does not admit it. **What carries consent is that the entry names the
extension.** Which peers it names is already bounded by the root check (§2).

**The rule, stated once:** an entry admits the extension's operations only when, by itself:

- its `handlers` names the extension's handler (`host/filesystem`), and
- its `resources` names the extension's namespace: **after the peer segment, the pattern is `host/filesystem` or begins
  `host/filesystem/`**. The peer segment may be peer-relative, a specific peer id, or `*`. What follows the namespace
  may be a trailing `/*`. A pattern for a root configured later is the owner's choice and is already admitted
  (`host/filesystem/*`), and
- its `operations` names the operation.

**A wildcard is a pattern that covers the namespace without naming it:** `*`, `/*/*`, `/{peer}/*`, `host/*`,
`/*/host/*`, and the handler or operation `*`. These are refused. The `peers` dimension is not part of the rule; on
the inbound path it is unreachable (core §1.4).

The rule is checked at every link of the presented chain, as both texts already require.

**What the wrong reading costs.** Refusing a `*` peer segment protects nothing (case (a)), and it refuses legitimate
forms: a multi-signature root meant for each of its signers (case (c)), and any chain whose author wrote the explicit
cross-peer form core §5.5a asks for when a grant is meant beyond one namespace. It also makes the two host extensions
answer the same question differently, which is how this was found.

## 5. Where the text went wrong

The process proposal's every-link amendment described the entry as naming *"a resource under `/{this peer}/host/process/`,
all literally"*. `{this peer}` there says where the extension lives; it was not meant as a constraint on the pattern's
peer segment, and implementations read it that way. When the filesystem extension was folded, the sentence was carried
across as *"under a literal peer"*, which does constrain it. No document states a reason for the constraint, and §3
finds none.

The lesson is about the rule's statement, not its substance: **state the rule in terms of the core's dimensions and
pattern grammar, and use the same sentence in both extensions.** §6 does that.

## 6. Edits, verbatim

### 6.1 `EXTENSION-HOST-FILESYSTEM` §7.1, first paragraph

Replace:

> **Its operations are admitted only by a grant entry that names the handler `host/filesystem`, a resource at
> `host/filesystem` or beneath it under a literal peer, and the operation, all literally.** A wildcard handler, resource
> or operation scope (`*`, `/*/*`, `/{peer}/*`) does not admit them, and the handler checks which entries authorized
> the request.

with:

> **Its operations are admitted only by a grant entry that names the extension: its `handlers` names `host/filesystem`,
> its `operations` names the operation, and its `resources` holds a pattern that, after the peer segment, is
> `host/filesystem` or begins `host/filesystem/`.** The peer segment may be peer-relative, a specific peer, or `*`
> (`ENTITY-CORE-PROTOCOL.md` §5.5a): a request reaches this extension only at its own peer, on a chain that peer
> roots (§5.5), so the peer segment selects nothing here. A scope that covers the namespace without naming it (`*`,
> `/*/*`, `/{peer}/*`, `host/*`, `/*/host/*`, a handler or operation `*`) does not admit them, and the handler checks
> which entries authorized the request.

### 6.2 `EXTENSION-HOST-FILESYSTEM` §7.2, the `resources` row

Replace `Path patterns under a root, with a literal peer (e.g., \`host/filesystem/shared/*\`)` with
`Path patterns under a root (e.g., \`host/filesystem/shared/*\`, \`/*/host/filesystem/shared/*\`)`.

### 6.3 `EXTENSION-HOST-FILESYSTEM` §4.5 — `watch` is judged at the root it acts on

`watch` names its root in `params` and is judged at the bare namespace, so no entry can admit `watch` on one root
without admitting it on every root, including roots the holder cannot `read`. Every other operation is judged at a path
under its root. Replace the request's resource with `resource: {targets: ["host/filesystem/" + root_name]}`, and add
after the request:

> **The resource names the root `[MUST]`.** `resource.targets` is `host/filesystem/{root_name}`, the same root as
> `params.root_name`; a request whose two disagree is `400 invalid_request`. A grant admits `watch` on the roots its
> `resources` names, as for every other operation.

### 6.4 `EXTENSION-HOST-FILESYSTEM` §8.1 — another peer's paths are tree data

Add after the paragraph following `find_root_mapping`:

> **Only this peer's namespace has roots.** A path under another peer's `host/filesystem/` in this peer's tree (synced
> data, `ENTITY-CORE-PROTOCOL.md` §1.4) is tree data: this extension does not serve it, map it, or write it to disk, and
> a grant reaching it reaches no root.

### 6.5 The process proposal, §15.1 item 1

Replace *"it names the handler `host/process`, the operation, and a resource under `/{this peer}/host/process/`, all
literally (§4.1);"* with:

> it names the extension (§4.1): its `handlers` names `host/process`, its `operations` names the operation, and its
> `resources` holds a pattern that, after the peer segment, is `host/process` or begins `host/process/`. The peer
> segment may be peer-relative, a specific peer, or `*`;

## 7. Checks

- **`HFS-2` stands** (a `*` handler, `/*/*` resource, `*` operation does not admit `read`; a literal leaf under a
  wildcard parent does not).
- **`HFS-8`, new:** at peer `A`, three entries that differ only in the resource's peer segment
  (`host/filesystem/photos/*`, `/{A}/host/filesystem/photos/*`, `/*/host/filesystem/photos/*`) each admit `read` at
  `host/filesystem/photos/x`. *Control:* `/*/host/*` and `host/*` do not.
- **`HFS-9`, new:** an entry whose `resources` is `host/filesystem/photos` admits `watch` on `photos` and is refused
  `watch` on another root.
- The process extension's every-link rows gain the same three-form case.

## 8. Open

1. **One home for the shared rule.** The two host extensions state the same rule in two documents. This proposal makes
   the sentences identical; whether the rule should instead be stated once, in the bridge-extension guide or a host-kind
   section of the architecture, and cited, is left for the process extension's fold.
2. **Case (e)** is not addressed here (§3).
